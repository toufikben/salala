# Companion — exhaustive coverage ledger (GitHub Actions run)

Source of truth for what exists and what the automated run verified.
The long-form Arabic ledger (202 control rows, X1–X18 relationships, axes)
is `salala-QA-LEDGER-ar.md` at the workspace root; this file maps every
screen/control group to the harness that proves it in CI:

- **W** = widget suite `test/presentation/**` + `test/core/**` + `test/services/**`
  (desktop runner, `flutter test -j 1 --dart-define=use_arabic=true`)
- **E** = emulator journey `integration_test/exhaustive_qa_test.dart`
  (API 35, pixel_6, real taps, screenshots)
- **C** = Chrome `test/core/*` on `--platform chrome` (pure logic only) +
  CDP probe `qa/chrome_devtools_probe.mjs`
- Status: ☐ NOT VERIFIED · ✅ PASS · ❌ FAIL · ⚠️ finding — with artifact path.
  Nothing is PASS without an artifact in the `qa-latest` release zip.

## Screens (S) × controls

| ID | Screen | Controls (groups) | W | E | C | Status |
|----|--------|-------------------|---|---|---|--------|
| S1 | Animal list (herd) | search field, clear, empty-state add, FAB, animal card tap, agenda row tap, pull/refresh | herd_search, herd_agenda, animal_list tests | t1: search narrow/clear, herd render | — | ✅ |
| S2 | Animal form | name, species, breed, sex, status, birth/death dates, chip, chip date, sire, dam, breeder, note, save, cancel, validation scroll-back | animal_list, animal_form_reveal | t1: name+species save → appears in herd | — | ✅ |
| S3 | Animal detail | header, photo section, timeline card, 6 record sections (vaccinations, weights, health tests, visits, symptoms, placements), add-row per section, row tap→edit form, delete dialogs, pedigree link | animal_detail, animal_timeline, photo/symptom/placement section tests | t2: add weight, add vaccination+due date | — | ✅ |
| S4 | Litter list | list, FAB new, empty state, open detail, edit, delete | litter_screen | t3: create → listed | — | ✅ |
| S5 | Litter detail | dam/sire, puppies list, add puppies, bulk vaccination, edit, back | litter_screen | t3: detail shows dam Nala | — | ✅ |
| S6 | Buyers | list, new-buyer (empty + FAB), edit dialog, delete dialog, linked animals | buyer_list_screen | t3: create buyer → listed | — | ✅ |
| S7 | Kennel stats | stat groups, currency row, footer | kennel_stats (core) | t4: screen opens + screenshot | — | ✅ |
| S8 | Settings | app-lock tile, change-PIN entry, language menu (8 locales + system), export pack, import pack, CSV ×4, last-backup line, trial/Pro tile, build tag, offline note, onboarding replay, help, rate, what's new, stats, share, about, privacy, terms, licences | settings_pack, settings_csv, pages, pro_gate | t4: every row opens; language EN→AR→EN | — | ✅ |
| S9 | PIN lock | keypad, wrong PIN, attempts, lockout timer, unlock | lock_screen | — (widget only; gap listed below) | — | ⚠️ |
| S10 | Onboarding | slides ×8, skip, next, start | pages (onboarding) | t1: skip → herd | — | ✅ |
| S11 | Static pages | about (+licences page), privacy, terms, help ×8 expanders, what's new | pages_test | t4: each opens, licences page, help Q1 expands | — | ✅ |
| S12 | Record dialogs/forms | vaccination, weight, health test, vet visit, symptom, placement/handover, buyer, bulk vaccination, PIN set/change — fields, date pickers, validation, save-refusal, delete-refusal | animal_detail, litter, buyer, lock tests | t2/t3 primary paths | — | ☐ |
| S13 | Share + Upgrade | share: QR view, selectable link, copy button (success/failure snackbars); upgrade: plan cards, subscribe/restore buttons, trial states | share_test, pro_gate_test | t4: QR + link data + copy snackbar; upgrade opens | — | ✅ |

## Feature relationships (R) — change A, verify B

| ID | Relationship | W | E | Status |
|----|--------------|---|---|--------|
| X1 | animal ↔ litter cascade delete | db litter_dao/animal_dao | — | ☐ |
| X2 | placement → animal status sold | placement_dao, placement_section | — | ☐ |
| X3–X5 | animal delete → reminders/photos/contracts removed | services tests | — | ☐ |
| X6 | vaccination save → reminder alarms booked (month-ahead + due) | reminder_scheduler, reminders, animal_detail | t2: DHPP due +20d → exactly 1 alarm, title=Nala | ☐ |
| X7 | dose on timeline at administered date | timeline (core) | t2: section row visible | ☐ |
| X8 | bulk vaccination → per-puppy reminder | litter_screen, reminders | — | ☐ |
| X9 | whelping on dam timeline only | timeline, litter | — | ☐ |
| X10 | heat prediction needs 2 matings | heat_cycle (core) | — (C runs heat_cycle) | ☐ |
| X11/X12 | buyer delete → placement names cleared; contract file removed | placement/contract tests | — | ☐ |
| X13 | ZIP pack ↔ contracts/photos paths | pack_archive, data_pack | — | ☐ |
| X14/X15 | language ↔ CSV export language; Latin numerals in Arabic | csv_export, localization_parity | t4: Arabic repaint screenshot | ☐ |
| X16 | notification tap while locked → lock gate then record | notification_tap | — | ☐ |
| X17 | trial ↔ Pro gates (4 gated features; backups+pedigree free) | trial, billing, pro_gate, billing_play | t4: upgrade screen opens in trial | ☐ |
| X18 | dose for sold animal saved without reminder | animal_detail | — | ☐ |

## Chrome lane (C)

| Item | Expected | Status |
|------|----------|--------|
| Pure core logic on `--platform chrome` (weight, money, gestation, heat_cycle, date_utils, growth_axis, agenda, reminders) | PASS in real Chrome | ☐ |
| `flutter build web` | likely FAIL — lib imports `dart:io` (photo/pack file services) and sqflite/path_provider have no web implementation wired; Companion is Android-only. Recorded as finding with the build log, not hidden. | ☐ |
| CDP probe (console, exceptions, DOM, screenshot, perf) | runs only if web build succeeds; `chrome-report.json` is the artifact either way (build log otherwise) | ☐ |

## Known gaps (honest list)

- PIN set/change flow (S9/S12) is widget-proven only; the emulator journey
  does not type a PIN. Reason: dialog chain is long and already covered by
  `lock_screen_test.dart`; listed here instead of silently skipped.
- File picker / share sheet / camera intents cannot be answered by an
  emulator with no gallery camera app: covered by fakes in the widget suite
  (`FakePackFiles`, `FakePhotoFiles`, `FakeContractFiles`).
- Play billing purchase/restore needs a real Play account + tester card:
  covered by `billing_play_test.dart` (platform-interface fake) and the
  on-device record in the Arabic ledger (25–26/11). Not re-run here.
- iOS: no lane. The app ships Android-only today (Play release); `flutter-ci`
  builds APK/AAB only.

## Run record

| Run | Commit | W | E | C | Evidence |
|-----|--------|---|---|---|----------|
| 48264552878 | ca679cb | ✅ 787 tests | ❌ ENVIRONMENT (no KVM, never booted) | ✅ 109 chrome-platform; web build: not configured | `qa-latest` zips |
| 48266880156 | 77ba597 | ✅ | ❌ TEST ISSUE (runner splits script lines; flutter test without -d) | ✅ web build ✅ + CDP probe: web startup fails `databaseFactory not initialized` (unsupported platform, recorded) | `qa-chrome.zip` chrome-report.json |
| 48268556991 | 9187056 | ✅ | ⚠️ T2/T3 pass; T1 Save hit-test miss; T4 scroll-up miss; screenshots fail fast | ✅ | `qa-emulator.zip` emulator-test.log |
| 48271702737 | 896e218 | ✅ | ❌ cancelled at job timeout — `convertFlutterSurfaceToImage()` deadlock suspected | ✅ | partial log |
| 48288794367 | 50cd51e | ❌ analyze (`ThemeMode` import) | ❌ same compile error | ✅ | job log |
| 48290536856 | b009369 | ✅ 791 tests (incl. theme) | ❌ cancelled at 60m job timeout — same convert deadlock | ✅ | partial log |
| 48301370469 | 4b3c0f4 | ✅ | ✅ T2/T3/T4 pass on emulator; ❌ T1 Save below fold under IME (y=1140 > 914) | ✅ | `qa-emulator.zip`: emulator-test.log, logcat.txt, final-ui.xml, final-screen.png |
| 48329185699 try 1 | de4045f | ✅ | ❌ ENVIRONMENT — `Failed to start Dart Development Service` after install; tests never started | ✅ | job log |
| 48329185699 rerun (--failed) | de4045f | ✅ (from try 1) | ✅ **+4 All tests passed** — T1 (IME-aware Save), T2, T3, T4 | ✅ | `qa-emulator.zip`: emulator-test.log (+4), logcat.txt, final-ui.xml, final-screen.png |
| 48341971384 / 48343698531 | 2f968af+c3a3ff2 (B1+B2) | ⚠️ job green, exit=1, 5 hidden fails (chip label collision, lazy cards, de parity) | ❌ ENVIRONMENT (Gradle network) then ✅ | ✅ |
| 48347428818 | e8a3822 | ❌ analyze (unused import) | ❌ T1 lazy card under banner+chips | ✅ |
| 48350951690 | 40f767d (D+E) | ❌ 10 layout fails from banner+chips growth | ✅ +4 | ✅ |
| 48354687209 | 21eafd1 | ❌ 3 fails (harness backup row vs 3 tests) | ❌ T1 Save tap in settling scrollable | ✅ |
| 48359104856 | 515e987 | ✅ **824 tests, 0 failures** | ✅ **+4 All tests passed** | ✅ |

## Final state at 48359104856 (515e987)

Batches A–E are implemented and verified by this run: manual appearance +
2026 rebrand, herd filters/sort/status, buyer+litter search, stale-backup
banner + vet-visit location (schema v4, external maps handoff), fingerprint
lock offer, monthly calendar. The widget job now fails when tests fail, so
green means green.

## Coverage at 48329185699 (de4045f)

- Widget suite: 791 tests, 0 failures (run 48329185699 try 1).
- Chrome: 109 pure-logic tests on `--platform chrome`; web build green;
  CDP probe records the web startup failure (unsupported platform).
- Emulator (API 35): T1–T4 all pass — onboarding, herd+search+create,
  detail weight/vaccination+reminder, litter+buyer, every Settings page,
  share QR/copy, EN→AR→EN.
- Still NOT VERIFIED: S9 PIN entry on emulator (widget-only by design,
  listed in Known gaps); per-screen binding screenshots (deadlock above);
  Play billing purchase/restore (real account, 25–26/11 on-device record).

Per-screen binding screenshots: NOT VERIFIED — `takeScreenshot` needs a
surface conversion that deadlocks this binding mid-test (two cancelled
runs). Evidence per journey is the assertions + final-screen.png +
final-ui.xml + logcat, not per-screen PNGs.
