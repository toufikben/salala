import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/core/contact.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/presentation/screens/settings_screen.dart';
import 'package:companion/presentation/screens/share_screen.dart';
import 'package:companion/presentation/widgets/qr_code_view.dart';

import '../helpers/pump_app.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  Animal animal(String name) => Animal(
        id: name.toLowerCase(),
        name: name,
        species: 'dog',
        sex: Sex.male,
        status: AnimalStatus.active,
        createdAt: 0,
        updatedAt: 0,
      );

  testWidgets('the share page shows the real listing and a scannable code', (
    tester,
  ) async {
    await pumpApp(tester, seed: <Animal>[animal('Atlas')]);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await settleRealIo(tester);

    final row = find.text('Share Companion');
    await tester.scrollUntilVisible(
      row,
      180,
      scrollable: find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(row);
    await settleRealIo(tester);

    expect(find.byType(ShareScreen), findsOneWidget);
    expect(find.byType(QrCodeView), findsOneWidget);
    // SelectableText, not Text: the link has to survive a refused clipboard.
    // `find.text` only matches `Text`, so the link is read off the widget.
    final linkText = tester.widget<SelectableText>(
      find.descendant(
        of: find.byType(ShareScreen),
        matching: find.byType(SelectableText),
      ),
    );
    expect(linkText.data, AppContact.playStoreUrl);
    expect(
      AppContact.playStoreUrl,
      contains(AppContact.androidPackage),
      reason: 'the link and the QR code share this string; a wrong package '
          'sends every scanner to an app that is not this one',
    );
  });
}
