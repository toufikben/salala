import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/presentation/screens/animal_list_screen.dart';
import 'package:companion/services/app_lock_service.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/fake_biometric_service.dart';
import '../helpers/pump_app.dart';

Animal _atlas() => Animal(
  id: 'atlas',
  name: 'Atlas',
  species: 'dog',
  sex: Sex.male,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

void _phoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// The stored choice the way Settings writes it, seeded before the first
/// frame: the offer reads this row, not the switch that wrote it.
Future<void> Function(Database) _biometricOn() => (db) async {
  await db.insert('user_settings', <String, Object?>{
    'key': 'biometric_enabled',
    'value': '1',
    'updated_at': 1,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
};

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('a fingerprint the phone accepts opens the gate', (
    tester,
  ) async {
    _phoneViewport(tester);
    final biometric = FakeBiometricService(
      available: true,
      enrolled: true,
      answer: true,
    );
    await pumpApp(
      tester,
      hasPin: true,
      biometric: biometric,
      seed: <Animal>[_atlas()],
      beforeLaunch: _biometricOn(),
    );

    final offer = find.widgetWithText(FilledButton, 'Unlock with fingerprint');
    expect(offer, findsOneWidget);
    await tester.tap(offer);
    await settleRealIo(tester);
    await settleRealIo(tester);

    expect(biometric.requests, 1);
    expect(biometric.lastReason, 'Unlock Companion');
    expect(find.byType(AnimalListScreen), findsOneWidget);
  });

  testWidgets('a rejected fingerprint leaves the PIN box asking', (
    tester,
  ) async {
    _phoneViewport(tester);
    final biometric = FakeBiometricService(
      available: true,
      enrolled: true,
      answer: false,
    );
    await pumpApp(
      tester,
      hasPin: true,
      biometric: biometric,
      beforeLaunch: _biometricOn(),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Unlock with fingerprint'));
    await settleRealIo(tester);

    expect(biometric.requests, 1);
    // Still at the gate, and the PIN door is still the way in.
    expect(find.text('Enter your PIN'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Unlock'), findsOneWidget);
  });

  testWidgets('no offer without the stored choice, enrolled or not', (
    tester,
  ) async {
    _phoneViewport(tester);
    await pumpApp(
      tester,
      hasPin: true,
      biometric: FakeBiometricService(available: true, enrolled: true),
    );

    expect(
      find.widgetWithText(FilledButton, 'Unlock with fingerprint'),
      findsNothing,
    );
  });

  testWidgets('the settings switch stores the choice it shows', (
    tester,
  ) async {
    _phoneViewport(tester);
    final storage = await pumpApp(
      tester,
      hasPin: true,
      biometric: FakeBiometricService(available: true, enrolled: true),
      seed: <Animal>[_atlas()],
    );
    // Through the gate by PIN first: the tile lives behind it, and a digest
    // written by the service itself is what the field is checked against.
    await AppLockService(storage: storage).enable('1234');
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Unlock'));
    await settleRealIo(tester);
    await settleRealIo(tester);
    expect(find.byType(AnimalListScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await settleRealIo(tester);

    final tile = find.widgetWithText(SwitchListTile, 'Fingerprint unlock');
    await tester.scrollUntilVisible(
      tile,
      180,
      scrollable: find
          .descendant(
            of: find.byType(MaterialApp),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    expect(
      tester.widget<SwitchListTile>(tile).value,
      isFalse,
      reason: 'nothing stored yet, so the switch must not wear an offer',
    );

    await tester.tap(tile);
    await settleRealIo(tester);
    await settleRealIo(tester);

    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
  });
}
