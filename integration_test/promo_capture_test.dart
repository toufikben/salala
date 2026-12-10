// Promo capture: drive the real app on the CI emulator and photograph each
// function the promo clips narrate.
//
// The first capture version drove the UI with adb taps read off uiautomator
// dumps; three runs proved that path fragile here (a permission dialog, a
// frozen launcher, swipes that never scrolled). This version drives the
// same journey with widget finders — the harness the exhaustive journey
// already proves on this emulator — and writes each screenshot's bytes to
// the app's external files directory, where the workflow pulls them out.
// Nothing is rendered on a developer machine; the runner does all of it.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:companion/app.dart';
import 'package:companion/core/utils/triage.dart';
import 'package:companion/data/db/app_database.dart';
import 'package:companion/data/db/daos.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/data/models/buyer.dart';
import 'package:companion/presentation/providers/app_providers.dart';
import 'package:companion/presentation/providers/billing_providers.dart';
import 'package:companion/presentation/providers/triage_providers.dart';
import 'package:companion/presentation/screens/about_screen.dart';
import 'package:companion/presentation/screens/animal_detail_screen.dart';
import 'package:companion/presentation/screens/animal_form_screen.dart';
import 'package:companion/presentation/screens/animal_list_screen.dart';
import 'package:companion/presentation/screens/buyer_list_screen.dart';
import 'package:companion/presentation/screens/calendar_screen.dart';
import 'package:companion/presentation/screens/kennel_stats_screen.dart';
import 'package:companion/presentation/screens/litter_list_screen.dart';
import 'package:companion/presentation/screens/onboarding_screen.dart';
import 'package:companion/presentation/screens/settings_screen.dart';
import 'package:companion/presentation/screens/share_screen.dart';
import 'package:companion/presentation/widgets/animal_card.dart';
import 'package:companion/services/app_lock_service.dart';
import 'package:companion/services/billing.dart';
import 'package:companion/services/reminder_scheduler.dart';
import 'package:companion/services/trial.dart';

import '../test/helpers/fake_contract_files.dart';
import '../test/helpers/fake_notification_writer.dart';
import '../test/helpers/fake_pack_files.dart';
import '../test/helpers/fake_photo_files.dart';
import '../test/helpers/fake_secure_storage.dart';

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
  List<Buyer> seedBuyers = const <Buyer>[],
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
  final dbPath = p.join(await getDatabasesPath(), 'qa_promo.db');
  await tester.runAsync(() async {
    await deleteDatabase(dbPath);
    database = await AppDatabase.openAt(dbPath);
    final daos = Daos(database);
    var nowMs = 1;
    for (final animal in seed) {
      await daos.animals.create(animal, nowMs: nowMs++);
    }
    for (final buyer in seedBuyers) {
      await daos.buyers.create(buyer, nowMs: nowMs++);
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
        reminderSchedulerProvider.overrideWithValue(ReminderScheduler(writer)),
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

final IntegrationTestWidgetsFlutterBinding _binding =
    IntegrationTestWidgetsFlutterBinding.instance;

Future<void> _shot(WidgetTester tester, String name) async {
  try {
    final bytes = await _binding.takeScreenshot(name);
    // The write goes through runAsync: path_provider is a channel call, and
    // channel calls made straight from a test body never answer in the
    // fake-async zone (the reason pumpApp wraps its IO the same way).
    String path = '';
    await tester.runAsync(() async {
      final dir = Directory(
        p.join((await getExternalStorageDirectory())!.path, 'promo_shots'),
      );
      await dir.create(recursive: true);
      path = p.join(dir.path, '$name.png');
      await File(path).writeAsBytes(bytes, flush: true);
    });
    debugPrint('PROMO_SHOT $name bytes=${bytes.length} path=$path');
  } catch (error) {
    debugPrint('PROMO_SHOT_FAILED $name $error');
  }
}

Finder _scrollableIn(Type screen) => find.descendant(
  of: find.byType(screen),
  matching: find.byType(Scrollable),
);

Future<void> _save(WidgetTester tester) async {
  final save = find.widgetWithText(FilledButton, 'Save');
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  if (save.evaluate().isEmpty) return;
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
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
    if (save.evaluate().isEmpty) return;
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
  }
  for (var attempt = 0; attempt < 4; attempt++) {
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

Future<void> _back(WidgetTester tester) async {
  final backButton = find.byType(BackButton);
  if (backButton.evaluate().isNotEmpty) {
    await tester.tap(backButton.first);
  } else {
    await tester.pageBack();
  }
  await _settleRealIo(tester);
}

Future<void> _openSettingsRow(
  WidgetTester tester,
  String label,
  Type screen,
) async {
  final row = find.text(label);
  await tester.scrollUntilVisible(
    row,
    240,
    scrollable: _scrollableIn(SettingsScreen).first,
  );
  await tester.pump();
  await tester.tap(row);
  await _settleRealIo(tester);
  expect(find.byType(screen), findsOneWidget, reason: '$label opens');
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  WidgetController.hitTestWarningShouldBeFatal = true;

  setUpAll(() async {
    // Before any test body: converting mid-test deadlocked the binding twice
    // in the exhaustive journey (runs 48271702737, 48290536856). Here the
    // conversion happens in setUpAll's real-async zone instead.
    try {
      await _binding.convertFlutterSurfaceToImage();
      debugPrint('PROMO_SURFACE_CONVERTED');
    } catch (error) {
      debugPrint('PROMO_SURFACE_CONVERT_FAILED $error');
    }
  });

  testWidgets('promo journey', (tester) async {
    await _pumpEmulatorApp(
      tester,
      onboardingSeen: false,
      seed: <Animal>[_animal('nala', 'Nala', Sex.female)],
      seedBuyers: <Buyer>[
        Buyer(id: 'b1', name: 'Nadia Haddad', createdAt: 0, updatedAt: 0),
      ],
    );

    expect(find.byType(OnboardingScreen), findsOneWidget);
    await _shot(tester, '01_onboarding');
    await tester.tap(find.text('Skip'));
    await _settleRealIo(tester);
    expect(find.byType(AnimalListScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add animal'));
    await _settleRealIo(tester);
    expect(find.byType(AnimalFormScreen), findsOneWidget);
    await _shot(tester, '02_animal_form');
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Pup');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Species'),
      'dog',
    );
    await _save(tester);
    await _settleUntil(
      tester,
      () => find.byType(AnimalFormScreen).evaluate().isEmpty,
    );
    await _shot(tester, '03_animal_created');

    // Into the puppy's page through the search: one card, no scrolling hunt.
    await tester.enterText(find.byType(TextField), 'Pup');
    await _settleRealIo(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(AnimalCard),
        matching: find.text('Pup'),
      ),
    );
    await _settleRealIo(tester);
    expect(find.byType(AnimalDetailScreen), findsOneWidget);
    await _shot(tester, '04_detail');
    final addWeight = find.widgetWithText(TextButton, 'Add weight');
    if (addWeight.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        addWeight,
        240,
        scrollable: _scrollableIn(AnimalDetailScreen).first,
      );
      await _settleRealIo(tester);
    }
    await _shot(tester, '05_detail_scroll');
    await _back(tester);

    // Back on the herd (search still filtering to Pup): the calendar.
    await tester.tap(find.byTooltip('Calendar'));
    await _settleRealIo(tester);
    expect(find.byType(CalendarScreen), findsOneWidget);
    await _shot(tester, '06_calendar');
    await _back(tester);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Litters'));
    await _settleRealIo(tester);
    expect(find.byType(LitterListScreen), findsOneWidget);
    await _shot(tester, '07_litters');

    await tester.tap(find.widgetWithText(NavigationDestination, 'Buyers'));
    await _settleRealIo(tester);
    expect(find.byType(BuyerListScreen), findsOneWidget);
    await _shot(tester, '08_buyers');

    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await _settleRealIo(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await _shot(tester, '09_settings');

    await _openSettingsRow(tester, 'Share Companion', ShareScreen);
    await _shot(tester, '10_share_qr');
    await _back(tester);

    await _openSettingsRow(tester, 'About', AboutScreen);
    await _shot(tester, '11_about');
    await _back(tester);

    await _openSettingsRow(
      tester,
      'The kennel in numbers',
      KennelStatsScreen,
    );
    await _shot(tester, '12_stats');
    await _back(tester);

    // Hold the process open: `flutter test` uninstalls the app the moment
    // the suite ends, which deletes these screenshots before the runner can
    // pull them. The workflow polls the log for the last PROMO_SHOT line,
    // pulls during this window, then kills the tool before its cleanup.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 25)),
    );
  });
}
