// Exhaustive button-by-button journey on a real Android emulator.
//
// The widget suite (test/presentation/) proves each control's logic against a
// fake-async harness; this file proves the same app, built by Flutter for an
// emulator and driven through real taps, survives the paths a breeder walks:
// onboarding -> herd -> search -> create -> detail (weight, vaccination with a
// due date that books a reminder) -> litter -> buyer -> every Settings page ->
// share (QR + copy) -> language switch to Arabic and back.
//
// `test/helpers/pump_app.dart` cannot be reused here: it reads the triage
// rules with `File(...)` and opens the database through sqflite_common_ffi,
// both desktop-only. This harness mirrors its provider overrides but reads the
// rules from `rootBundle` and opens a real sqflite file in the app's databases
// path — the same stack `main()` boots on a phone.
//
// Evidence: one screenshot per screen (`binding.takeScreenshot`), plus the
// notification writer's log for the reminder relationship. The workflow pulls
// the screenshots and `adb logcat` into the qa-latest release.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:companion/app.dart';
import 'package:companion/core/build_info.dart';
import 'package:companion/core/contact.dart';
import 'package:companion/core/utils/triage.dart';
import 'package:companion/data/db/app_database.dart';
import 'package:companion/data/db/daos.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/presentation/providers/app_providers.dart';
import 'package:companion/presentation/providers/billing_providers.dart';
import 'package:companion/presentation/providers/triage_providers.dart';
import 'package:companion/presentation/screens/about_screen.dart';
import 'package:companion/presentation/screens/animal_detail_screen.dart';
import 'package:companion/presentation/screens/animal_form_screen.dart';
import 'package:companion/presentation/screens/animal_list_screen.dart';
import 'package:companion/presentation/screens/help_screen.dart';
import 'package:companion/presentation/screens/kennel_stats_screen.dart';
import 'package:companion/presentation/screens/buyer_list_screen.dart';
import 'package:companion/presentation/screens/litter_list_screen.dart';
import 'package:companion/presentation/screens/onboarding_screen.dart';
import 'package:companion/presentation/screens/privacy_screen.dart';
import 'package:companion/presentation/screens/settings_screen.dart';
import 'package:companion/presentation/screens/share_screen.dart';
import 'package:companion/presentation/screens/terms_screen.dart';
import 'package:companion/presentation/screens/upgrade_screen.dart';
import 'package:companion/presentation/screens/vaccination_form_screen.dart';
import 'package:companion/presentation/screens/whats_new_screen.dart';
import 'package:companion/presentation/widgets/animal_card.dart';
import 'package:companion/presentation/widgets/date_tile.dart';
import 'package:companion/presentation/widgets/qr_code_view.dart';
import 'package:companion/services/app_lock_service.dart';
import 'package:companion/services/billing.dart';
import 'package:companion/services/reminder_scheduler.dart';
import 'package:companion/services/trial.dart';

import '../test/helpers/fake_contract_files.dart';
import '../test/helpers/fake_notification_writer.dart';
import '../test/helpers/fake_pack_files.dart';
import '../test/helpers/fake_photo_files.dart';
import '../test/helpers/fake_secure_storage.dart';
import '../test/helpers/section_finder.dart';

class _SeededHasPin extends HasPin {
  _SeededHasPin(this._value);
  final bool _value;
  @override
  bool build() => _value;
}

class _AlreadyResynced extends RemindersResynced {
  @override
  bool build() => true;
}

/// Same real-time settle as `test/helpers/pump_app.dart`: sqflite answers on
/// another isolate, so the wait hands real time to `runAsync` in rounds and
/// gives up loudly if a progress bar never leaves.
Future<void> _settleRealIo(WidgetTester tester) async {
  for (var round = 0; round < 10; round++) {
    await tester.pump(const Duration(milliseconds: 25));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
  }
  for (
    var round = 0;
    round < 120 && tester.any(find.bySubtype<ProgressIndicator>());
    round++
  ) {
    await tester.pump(const Duration(milliseconds: 25));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
  }
  if (tester.any(find.bySubtype<ProgressIndicator>())) {
    throw StateError('a database-backed widget never finished loading');
  }
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _settleUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  var waited = Duration.zero;
  const step = Duration(milliseconds: 25);
  const real = Duration(milliseconds: 20);
  while (!done() && waited < timeout) {
    await tester.pump(step);
    await tester.runAsync(() => Future<void>.delayed(real));
    waited += step + real;
  }
  await tester.pump();
}

Future<FakeNotificationWriter> _pumpEmulatorApp(
  WidgetTester tester, {
  bool onboardingSeen = true,
  List<Animal> seed = const <Animal>[],
}) async {
  final rulesSource = (await tester.runAsync(
    () => rootBundle.loadString(triageRulesAsset),
  ))!;
  await tester.runAsync(() async {
    await initializeDateFormatting();
  });
  tz_data.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('UTC'));

  late Database database;
  final dbPath = p.join(await getDatabasesPath(), 'qa_exhaustive.db');
  await tester.runAsync(() async {
    await deleteDatabase(dbPath);
    database = await AppDatabase.openAt(dbPath);
    final daos = Daos(database);
    var nowMs = 1;
    for (final animal in seed) {
      await daos.animals.create(animal, nowMs: nowMs++);
    }
  });
  addTearDown(() async {
    await database.close();
    await deleteDatabase(dbPath);
  });

  final writer = FakeNotificationWriter();
  final storage = FakeSecureStorage();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        triageRulesProvider.overrideWith(
          (ref) async => parseRules(rulesSource),
        ),
        appLockProvider.overrideWithValue(AppLockService(storage: storage)),
        hasPinProvider.overrideWith(() => _SeededHasPin(false)),
        reminderSchedulerProvider.overrideWithValue(
          ReminderScheduler(writer),
        ),
        packFilesProvider.overrideWithValue(FakePackFiles()),
        photoFilesProvider.overrideWithValue(FakePhotoFiles()),
        contractFilesProvider.overrideWithValue(FakeContractFiles()),
        purchaseGatewayProvider.overrideWithValue(const NoStoreGateway()),
        remindersResyncProvider.overrideWith(_AlreadyResynced.new),
        initialOnboardingSeenProvider.overrideWithValue(onboardingSeen),
        billingEnabledProvider.overrideWithValue(true),
        proAccessProvider.overrideWith(
          (ref) async => const ProAccess(
            billingEnabled: true,
            owned: Entitlement.none(),
            trial: TrialState(daysLeft: kTrialDays, expired: false),
          ),
        ),
      ],
      child: const CompanionApp(),
    ),
  );
  await _settleRealIo(tester);
  return writer;
}

Animal _animal(String id, String name, Sex sex) => Animal(
  id: id,
  name: name,
  species: 'dog',
  sex: sex,
  status: AnimalStatus.active,
  isBreedingStock: true,
  createdAt: 0,
  updatedAt: 0,
);

final IntegrationTestWidgetsFlutterBinding _binding =
    IntegrationTestWidgetsFlutterBinding.instance;

Future<void> _shot(String name) async {
  try {
    // No convertFlutterSurfaceToImage() here: calling it mid-test deadlocked
    // the binding on the CI emulator twice (runs 48271702737, 48290536856 —
    // both cancelled at the job timeout with the log frozen right after the
    // APK installed), while without it the shot fails fast and is caught.
    // Per-screen screenshots stay NOT VERIFIED until that is solved properly;
    // the workflow's final-screen.png + final-ui.xml are the captured state.
    final bytes = await _binding.takeScreenshot(name);
    debugPrint('QA_SCREENSHOT $name bytes=${bytes.length}');
  } catch (error) {
    debugPrint('QA_SCREENSHOT_FAILED $name $error');
  }
}

Finder _scrollableIn(Type screen) => find.descendant(
  of: find.byType(screen),
  matching: find.byType(Scrollable),
);

Future<void> _tapIn(
  WidgetTester tester,
  Finder finder, {
  required Type screen,
}) async {
  if (finder.evaluate().isEmpty) {
    // The row may sit ABOVE the current scroll position (returning from a
    // deep Settings row to one near the top). scrollUntilVisible only walks
    // down, so reveal upwards first or it exhausts with "No element"
    // (run 48268556991, 'Companion Pro' after Share).
    final scrollable = _scrollableIn(screen).first;
    for (var drag = 0; drag < 4 && finder.evaluate().isEmpty; drag++) {
      await tester.drag(scrollable, const Offset(0, 900));
      await tester.pump();
    }
    await _settleRealIo(tester);
  }
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      240,
      scrollable: _scrollableIn(screen).first,
    );
    await _settleRealIo(tester);
  }
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settleRealIo(tester);
}

Future<void> _back(WidgetTester tester) async {
  final back = find.byType(BackButton);
  if (back.evaluate().isNotEmpty) {
    await tester.tap(back.first);
  } else {
    await tester.pageBack();
  }
  await _settleRealIo(tester);
}

Future<void> _save(WidgetTester tester) async {
  final save = find.widgetWithText(FilledButton, 'Save');
  // Close the keyboard first: after enterText the IME covers the bottom of
  // the form and ensureVisible leaves Save below the fold (center y=1140 on
  // a 914-high screen, run 48301370469) however long it is given to settle.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  // Belt and braces for tall forms: drag the form's own scrollable until the
  // button's center is inside the root bounds, rather than trusting one
  // ensureVisible pass.
  final scrollable = find.ancestor(
    of: save,
    matching: find.byType(Scrollable),
  );
  final rootHeight =
      tester.view.physicalSize.height / tester.view.devicePixelRatio;
  for (var attempt = 0; attempt < 6; attempt++) {
    if (save.evaluate().isEmpty) return;
    final center = tester.getCenter(save);
    if (center.dy >= 0 && center.dy < rootHeight) break;
    await tester.drag(scrollable.first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
  }
  // The tap is retried, silently: on the emulator the button can sit inside
  // the scrollable's IgnorePointer while its settle finishes (run
  // 48354687209 — center on screen, hit path through the IgnorePointer, the
  // button's own listener absent). warnIfMissed is off because the retry is
  // the warning's replacement, and the callers still assert the form closed
  // and the row landed, so a tap that truly never arrived cannot pass here.
  for (var attempt = 0; attempt < 4; attempt++) {
    // A previous attempt may already have saved and popped the form; the
    // finder then matches nothing (or only the offstage route under the
    // pop animation), and tapping it would throw instead of reporting done.
    if (save.evaluate().isEmpty) break;
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();
    if (save.evaluate().isEmpty) break;
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
  }
  await _settleRealIo(tester);
  await _settleRealIo(tester);
}

String _usDay(int ms) {
  final day = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(day.month)}/${two(day.day)}/${day.year}';
}

/// The due-date tile (index 1, after the administered tile) through the
/// picker's input mode — copied from `test/helpers/pump_app.dart` because that
/// file's harness cannot run on the emulator (see the header).
Future<void> _typeDateIntoPicker(
  WidgetTester tester, {
  required Type scope,
  required int tile,
  required String usDay,
}) async {
  final field = find
      .descendant(of: find.byType(scope), matching: find.byType(DateTile))
      .at(tile);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byIcon(Icons.edit_outlined),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextFormField),
    ),
    usDay,
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.widgetWithText(TextButton, 'OK'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('S10+S1+S2 onboarding, herd, search, create animal', (
    tester,
  ) async {
    await _pumpEmulatorApp(
      tester,
      onboardingSeen: false,
      seed: <Animal>[
        _animal('qa-nala', 'Nala', Sex.female),
        _animal('qa-atlas', 'Atlas', Sex.male),
      ],
    );
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await _shot('s10_onboarding');

    await tester.tap(find.text('Skip'));
    await _settleRealIo(tester);
    expect(find.byType(AnimalListScreen), findsOneWidget);
    // The backup banner and the filter chips push the first card below the
    // fold, and the lazy list does not build what it cannot show — scroll
    // the card into existence before asking for it (run 48347428818).
    Future<void> herdShows(String name) async {
      await tester.scrollUntilVisible(
        find.text(name),
        240,
        scrollable: _scrollableIn(AnimalListScreen).first,
      );
      await _settleRealIo(tester);
      expect(find.text(name), findsWidgets);
    }

    await herdShows('Nala');
    await _shot('s1_herd');

    // Search narrows to nothing, then clearing brings the herd back.
    final search = find.byType(TextField);
    await tester.enterText(search, 'zzz-no-match');
    await _settleRealIo(tester);
    expect(find.text('Atlas'), findsNothing);
    await tester.enterText(search, '');
    await _settleRealIo(tester);
    await herdShows('Nala');
    await _shot('s1_search');

    // Create through the form a breeder actually uses.
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add animal'));
    await _settleRealIo(tester);
    expect(find.byType(AnimalFormScreen), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'QA Pup',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Species'),
      'dog',
    );
    await _save(tester);
    await _settleUntil(
      tester,
      () => find.byType(AnimalFormScreen).evaluate().isEmpty,
    );
    await tester.scrollUntilVisible(
      find.text('QA Pup'),
      240,
      scrollable: _scrollableIn(AnimalListScreen).first,
    );
    await _settleRealIo(tester);
    expect(find.text('QA Pup'), findsOneWidget);
    await _shot('s2_animal_created');
  });

  testWidgets('S3 detail: weight row + vaccination books its reminder', (
    tester,
  ) async {
    final notifications = await _pumpEmulatorApp(
      tester,
      seed: <Animal>[_animal('qa-nala', 'Nala', Sex.female)],
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AnimalCard),
        matching: find.text('Nala'),
      ),
    );
    await _settleRealIo(tester);
    expect(find.byType(AnimalDetailScreen), findsOneWidget);
    await _shot('s3_detail');

    await _tapIn(
      tester,
      find.widgetWithText(TextButton, 'Add weight'),
      screen: AnimalDetailScreen,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight (kg)'),
      '4.2',
    );
    await _save(tester);
    await _settleUntil(
      tester,
      () => sectionText('4.20 kg').evaluate().isNotEmpty,
    );
    expect(sectionText('4.20 kg'), findsOneWidget);
    await _shot('s3_weight_saved');

    // A dose due in 20 days: inside the month window, so exactly one alarm —
    // the due morning — may be booked (relationship X6).
    await _tapIn(
      tester,
      find.widgetWithText(TextButton, 'Add vaccination'),
      screen: AnimalDetailScreen,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Vaccine'),
      'DHPP',
    );
    final dueMs = DateTime.now()
        .add(const Duration(days: 20))
        .millisecondsSinceEpoch;
    await _typeDateIntoPicker(
      tester,
      scope: VaccinationFormScreen,
      tile: 1,
      usDay: _usDay(dueMs),
    );
    await _save(tester);
    await _settleUntil(
      tester,
      () => sectionText('DHPP').evaluate().isNotEmpty,
    );
    expect(sectionText('DHPP'), findsOneWidget);

    final clock = Stopwatch()..start();
    while (notifications.written.isEmpty &&
        clock.elapsed < const Duration(seconds: 15)) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    }
    expect(
      notifications.written,
      hasLength(1),
      reason: 'one due morning ahead means one booked alarm',
    );
    expect(notifications.written.single.title, 'Nala');
    expect(notifications.written.single.body, contains('DHPP'));
    await _shot('s3_vaccination_saved');
  });

  testWidgets('S4+S5+S6 litter from the dam, then a buyer', (tester) async {
    await _pumpEmulatorApp(
      tester,
      seed: <Animal>[
        _animal('qa-nala', 'Nala', Sex.female),
        _animal('qa-atlas', 'Atlas', Sex.male),
      ],
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Litters'));
    await _settleRealIo(tester);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'New litter'));
    await _settleRealIo(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Litter name'),
      'QA Litter',
    );
    Future<void> pick(Finder field, String option) async {
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      final item = find.text(option).last;
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await pick(find.byType(DropdownButtonFormField<String>), 'Nala');
    await pick(find.byType(DropdownButtonFormField<int>), '3');
    await _save(tester);
    await _settleUntil(
      tester,
      () => find.text('QA Litter').evaluate().isNotEmpty,
    );
    expect(find.text('QA Litter'), findsOneWidget);
    await _shot('s4_litter_list');

    await tester.tap(find.text('QA Litter'));
    await _settleRealIo(tester);
    expect(find.byType(LitterDetailScreen), findsOneWidget);
    expect(find.text('Nala'), findsWidgets);
    await _shot('s5_litter_detail');
    await _back(tester);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Buyers'));
    await _settleRealIo(tester);
    expect(find.byType(BuyerListScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'New buyer'));
    await _settleRealIo(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'QA Buyer',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '+1 555 0100',
    );
    await _save(tester);
    await _settleUntil(
      tester,
      () => find.text('QA Buyer').evaluate().isNotEmpty,
    );
    expect(find.text('QA Buyer'), findsOneWidget);
    await _shot('s6_buyer_created');
  });

  testWidgets('S8+S11+S13 settings pages, share, language round-trip', (
    tester,
  ) async {
    await _pumpEmulatorApp(
      tester,
      seed: <Animal>[_animal('qa-nala', 'Nala', Sex.female)],
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await _settleRealIo(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await _shot('s8_settings');

    Future<void> openRow(String label, Type screen) async {
      await _tapIn(tester, find.text(label), screen: SettingsScreen);
      expect(find.byType(screen), findsOneWidget, reason: '$label opens');
    }

    await openRow('About', AboutScreen);
    expect(find.text('Version $appVersion'), findsOneWidget);
    await tester.tap(find.text('Open-source licences'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    await _shot('s11_licenses');
    await _back(tester);
    await _back(tester);

    await openRow('Privacy', PrivacyScreen);
    await _shot('s11_privacy');
    await _back(tester);

    await openRow('Terms of use', TermsScreen);
    expect(find.text('Not veterinary advice'), findsOneWidget);
    await _back(tester);

    await openRow('Help', HelpScreen);
    await _tapIn(
      tester,
      find.text('I forgot my PIN'),
      screen: HelpScreen,
    );
    expect(find.textContaining('It cannot be recovered'), findsOneWidget);
    await _shot('s11_help');
    await _back(tester);

    await openRow("What's new", WhatsNewScreen);
    await _shot('s11_whatsnew');
    await _back(tester);

    await openRow('The kennel in numbers', KennelStatsScreen);
    await _shot('s7_stats');
    await _back(tester);

    // The 1.0.3 share page: QR painted from the same string as the link line,
    // and the copy button answering with its snackbar on a real clipboard.
    await openRow('Share Companion', ShareScreen);
    expect(find.byType(QrCodeView), findsOneWidget);
    final link = tester.widget<SelectableText>(
      find.descendant(
        of: find.byType(ShareScreen),
        matching: find.byType(SelectableText),
      ),
    );
    expect(link.data, AppContact.playStoreUrl);
    await tester.tap(find.widgetWithText(FilledButton, 'Copy link'));
    await _settleUntil(
      tester,
      () => find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.text('Link copied.'),
          )
          .evaluate()
          .isNotEmpty,
    );
    expect(find.text('Link copied.'), findsOneWidget);
    await _shot('s13_share');
    await _back(tester);

    await openRow('Companion Pro', UpgradeScreen);
    await _shot('s13_upgrade');
    await _back(tester);

    // Language: English -> Arabic (RTL, endonym menu) -> English.
    await _tapIn(tester, find.text('Language'), screen: SettingsScreen);
    await tester.tap(find.text('العربية'));
    await _settleRealIo(tester);
    await _settleRealIo(tester);
    expect(
      find.text('الإعدادات'),
      findsWidgets,
      reason: 'the settings destination repaints in Arabic',
    );
    await _shot('s8_settings_arabic');
    await _tapIn(tester, find.text('اللغة'), screen: SettingsScreen);
    await tester.tap(find.text('English'));
    await _settleRealIo(tester);
    await _settleRealIo(tester);
    expect(find.text('Settings'), findsWidgets);
    await _shot('s8_settings_back_en');
  });
}
