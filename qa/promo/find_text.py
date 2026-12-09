"""Print the center of the UI node whose text/content-desc matches, or nothing.

The capture script taps by this instead of by guessed coordinates: a tap
coordinate that was not read off the current UI tree is a tap on whatever
happens to be there (the QA ledger's no-blind-taps rule, applied to filming).
"""

import re
import sys
import xml.etree.ElementTree as ET

path, needle = sys.argv[1], sys.argv[2]

if needle.startswith("--edit"):
    # The Nth editable field's center. Flutter field labels do not reliably
    # surface as node text (the label rides the editable node's semantics),
    # but the fields themselves are nodes in tree order — Name before
    # Species before Breed — which is the order a reader meets them too.
    index = int(needle.split()[1])
    try:
        root = ET.parse(path).getroot()
        nodes = [n for n in root.iter("node") if "EditText" in (n.get("class") or "")]
    except Exception:
        nodes = []
    if 0 <= index < len(nodes):
        match = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", nodes[index].get("bounds") or "")
        if match:
            x1, y1, x2, y2 = (int(match.group(i)) for i in range(1, 5))
            print(f"{(x1 + x2) // 2} {(y1 + y2) // 2}")
    sys.exit(0)

if needle == "--list":
    try:
        root = ET.parse(path).getroot()
        texts = [
            (n.get("text") or n.get("content-desc") or "").strip()
            for n in root.iter("node")
        ]
    except Exception:
        texts = re.findall(r'(?:text|content-desc)="([^"]*)"', open(path, encoding="utf-8", errors="replace").read())
    print(" | ".join(t for t in texts if t)[:3000])
    sys.exit(0)

try:
    root = ET.parse(path).getroot()
    nodes = list(root.iter("node"))
except Exception:
    # A dump with a stray unescaped character must not blind the capture:
    # fall back to reading the attributes straight off the text.
    raw = open(path, encoding="utf-8", errors="replace").read()
    for text, desc, bounds in re.findall(
        r'text="([^"]*)"[^>]*content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', raw
    ):
        pass
    for m in re.finditer(r'(?:text|content-desc)="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', raw):
        if m.group(1) == needle:
            x1, y1, x2, y2 = (int(m.group(i)) for i in range(2, 6))
            print(f"{(x1 + x2) // 2} {(y1 + y2) // 2}")
            break
    sys.exit(0)

for node in nodes:
    if node.get("text") == needle or node.get("content-desc") == needle:
        match = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.get("bounds") or "")
        if match:
            x1, y1, x2, y2 = (int(match.group(i)) for i in range(1, 5))
            print(f"{(x1 + x2) // 2} {(y1 + y2) // 2}")
        break
