import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/pump_app.dart';

Animal _animal(String name) => Animal(
  id: name.toLowerCase(),
  name: name,
  species: 'dog',
  sex: Sex.male,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

/// Seeds the last-export row the way Settings writes it, before the first
/// frame — the banner's whole input is that one timestamp.
Future<void> Function(Database) _backupAt(int ms) => (db) async {
  await db.insert('user_settings', <String, Object?>{
    'key': 'last_pack_exported_at',
    'value': '$ms',
    'updated_at': ms,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
};

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('a phone that never backed up says so on the herd', (
    tester,
  ) async {
    // The harness seeds a just-now backup by default; this case is the row
    // absent, so it removes what the harness planted.
    await pumpApp(
      tester,
      seed: <Animal>[_animal('Atlas')],
      beforeLaunch: clearLastBackup(),
    );

    expect(find.text('No backup has left this phone yet'), findsOneWidget);
    expect(find.text('Export records'), findsOneWidget);
  });

  testWidgets('a backup older than the threshold counts its days', (
    tester,
  ) async {
    final stale = DateTime.now()
        .subtract(const Duration(days: 45))
        .millisecondsSinceEpoch;
    await pumpApp(
      tester,
      seed: <Animal>[_animal('Atlas')],
      beforeLaunch: _backupAt(stale),
    );

    expect(find.textContaining('45 days since your last backup'), findsOneWidget);
  });

  testWidgets('a recent backup keeps the herd quiet', (tester) async {
    final fresh = DateTime.now().millisecondsSinceEpoch;
    await pumpApp(
      tester,
      seed: <Animal>[_animal('Atlas')],
      beforeLaunch: _backupAt(fresh),
    );

    expect(find.textContaining('since your last backup'), findsNothing);
    expect(find.text('No backup has left this phone yet'), findsNothing);
  });
}
