// Chrome DevTools Protocol probe for the web build.
//
// Launches headless Chrome (--remote-debugging-port), attaches over CDP with
// the platform WebSocket/fetch (Node >= 22, no dependencies), navigates to the
// Flutter web build served by the workflow, and records what a DevTools
// session would show: console messages, uncaught exceptions, failed requests,
// the rendered DOM text, performance metrics when available, and a PNG
// screenshot. Output is one JSON file; findings live in it, so the script
// exits 0 whenever Chrome itself ran — the workflow decides what is a defect.
//
// Companion targets Android (sqflite, path_provider, dart:io file services),
// so the web build is expected to be limited. That limit is a recorded
// finding, not a probe failure: see qa/00-coverage-ledger.md.

import { spawn } from 'node:child_process';
import { writeFileSync, mkdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const args = process.argv.slice(2);
function arg(name, fallback) {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : fallback;
}
const url = arg('--url', 'http://127.0.0.1:8931/');
const outDir = arg('--out', 'qa-artifacts/chrome');
const chromeBin =
  process.env.CHROME_BIN || arg('--chrome', '') || 'google-chrome';
const PORT = 9223;

mkdirSync(outDir, { recursive: true });

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function waitForPageTarget(deadlineMs) {
  const end = Date.now() + deadlineMs;
  while (Date.now() < end) {
    try {
      const res = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const targets = await res.json();
      const page = targets.find((t) => t.type === 'page');
      if (page?.webSocketDebuggerUrl) return page.webSocketDebuggerUrl;
    } catch {
      // Chrome not up yet.
    }
    await sleep(250);
  }
  throw new Error('Chrome DevTools endpoint never came up');
}

const chrome = spawn(
  chromeBin,
  [
    '--headless=new',
    '--no-sandbox',
    '--disable-gpu',
    `--remote-debugging-port=${PORT}`,
    `--user-data-dir=${join(tmpdir(), 'salala-chrome-probe')}`,
    'about:blank',
  ],
  { stdio: ['ignore', 'pipe', 'pipe'] },
);
let chromeLog = '';
chrome.stderr.on('data', (d) => (chromeLog += d.toString()));

const report = {
  url,
  chromeBin,
  startedAt: new Date().toISOString(),
  console: [],
  exceptions: [],
  failedRequests: [],
  title: null,
  domTextExcerpt: null,
  performance: null,
  screenshot: null,
  error: null,
};

try {
  const wsUrl = await waitForPageTarget(20000);
  const ws = new WebSocket(wsUrl);
  await new Promise((resolve, reject) => {
    ws.onopen = resolve;
    ws.onerror = reject;
  });

  let nextId = 0;
  const pending = new Map();
  const send = (method, params = {}) =>
    new Promise((resolve) => {
      const id = ++nextId;
      pending.set(id, resolve);
      ws.send(JSON.stringify({ id, method, params }));
    });

  let loaded = false;
  ws.onmessage = (event) => {
    const msg = JSON.parse(event.data);
    if (msg.id && pending.has(msg.id)) {
      pending.get(msg.id)(msg.result ?? msg.error);
      pending.delete(msg.id);
      return;
    }
    const { method, params } = msg;
    if (method === 'Page.loadEventFired') loaded = true;
    if (method === 'Runtime.consoleAPICalled') {
      report.console.push({
        type: params.type,
        text: (params.args || [])
          .map((a) => a.value ?? a.description ?? a.type)
          .join(' ')
          .slice(0, 500),
      });
    }
    if (method === 'Runtime.exceptionThrown') {
      report.exceptions.push(
        params.exceptionDetails?.exception?.description?.slice(0, 1000) ??
          params.exceptionDetails?.text ??
          'unknown exception',
      );
    }
    if (method === 'Network.loadingFailed') {
      report.failedRequests.push({
        requestId: params.requestId,
        errorText: params.errorText,
      });
    }
    if (method === 'Log.entryAdded' && params.entry?.level === 'error') {
      report.console.push({ type: 'log-error', text: params.entry.text?.slice(0, 500) });
    }
  };

  await send('Page.enable');
  await send('Runtime.enable');
  await send('Network.enable');
  await send('Log.enable');
  await send('Page.navigate', { url });

  const end = Date.now() + 45000;
  while (!loaded && Date.now() < end) await sleep(250);
  // Flutter web boots async (engine, canvaskit/wasm fetch); give it a grace
  // window after load before reading the DOM.
  await sleep(8000);

  const evalResult = await send('Runtime.evaluate', {
    expression:
      '({title: document.title, text: (document.body ? document.body.innerText : "").slice(0, 2000)})',
    returnByValue: true,
  });
  report.title = evalResult?.result?.value?.title ?? null;
  report.domTextExcerpt = evalResult?.result?.value?.text ?? null;

  const metrics = await send('Performance.getMetrics');
  if (Array.isArray(metrics)) {
    report.performance = Object.fromEntries(
      metrics.map((m) => [m.name, m.value]),
    );
  }

  const shot = await send('Page.captureScreenshot', { format: 'png' });
  if (shot?.data) {
    writeFileSync(join(outDir, 'chrome.png'), Buffer.from(shot.data, 'base64'));
    report.screenshot = 'chrome.png';
  }

  ws.close();
} catch (error) {
  report.error = String(error);
} finally {
  chrome.kill('SIGTERM');
}

report.chromeLogTail = chromeLog.slice(-2000);
writeFileSync(join(outDir, 'chrome-report.json'), JSON.stringify(report, null, 2));
console.log(JSON.stringify({
  title: report.title,
  exceptions: report.exceptions.length,
  consoleErrors: report.console.filter((c) => c.type === 'error').length,
  failedRequests: report.failedRequests.length,
  screenshot: report.screenshot,
  error: report.error,
}));
process.exit(report.error ? 2 : 0);
