import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/presentation/screens/settings_screen.dart';

import '../helpers/pump_app.dart';

Animal animal(String name) => Animal(
  id: name.toLowerCase(),
  name: name,
  species: 'dog',
  sex: Sex.male,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

Future<void> goToSettings(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
  await settleRealIo(tester);
}

/// Opens the Appearance menu the way the language menu is opened: the row is
/// below the fold on a phone viewport until the lazy list is scrolled.
Future<void> openAppearanceMenu(WidgetTester tester) async {
  final tile = find.text('Appearance');
  await tester.scrollUntilVisible(
    tile,
    180,
    scrollable: find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pump();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

ThemeMode appThemeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode ??
    ThemeMode.system;

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  // The pair exists because the refusal test's "still system" means nothing
  // unless the happy path shows the same tap does move the app when the phone
  // accepts the row — the language tests' shape, for the same reason.
  testWidgets('a stored appearance changes the whole app', (tester) async {
    await pumpApp(tester, seed: <Animal>[animal('Atlas')]);
    await goToSettings(tester);
    expect(appThemeMode(tester), ThemeMode.system);

    await openAppearanceMenu(tester);
    await tester.tap(find.text('Dark'));
    await settleUntil(
      tester,
      () => appThemeMode(tester) == ThemeMode.dark,
    );

    expect(appThemeMode(tester), ThemeMode.dark);
    expect(find.text('Dark'), findsWidgets);
  });

  testWidgets('an appearance the phone will not store is not shown as chosen', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: <Animal>[animal('Atlas')],
      beforeLaunch: refuseWritesTo('user_settings'),
    );
    await goToSettings(tester);

    await openAppearanceMenu(tester);
    await tester.tap(find.text('Dark'));
    await settleRefusal(tester, waitingFor: themeRefusalSentence);

    expect(find.text(themeRefusalSentence), findsOneWidget);
    expect(appThemeMode(tester), ThemeMode.system);
  });

  testWidgets('a stored dark choice is the launch appearance', (tester) async {
    // What main() overrides initialThemeModeProvider with after reading the
    // row before the first frame: the app must open dark, not open light and
    // repaint.
    await pumpApp(
      tester,
      seed: <Animal>[animal('Atlas')],
      themeMode: ThemeMode.dark,
    );

    expect(appThemeMode(tester), ThemeMode.dark);
  });
}
