import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/data/models/placement.dart';
import 'package:companion/presentation/screens/kennel_stats_screen.dart';

import '../helpers/pump_app.dart';

Animal _nala() => Animal(
  id: 'nala',
  name: 'Nala',
  species: 'dog',
  sex: Sex.female,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('the stats page offers the year its money offers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(
      tester,
      seed: <Animal>[_nala()],
      seedPlacements: <Placement>[
        Placement(
          id: 'sale-1',
          animalId: 'nala',
          placedDate: DateTime(2026, 3, 1).millisecondsSinceEpoch,
          price: 2500,
          currency: 'MAD',
          createdAt: 0,
          updatedAt: 0,
        ),
      ],
    );

    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await settleRealIo(tester);
    final row = find.text('The kennel in numbers');
    await tester.scrollUntilVisible(
      row,
      180,
      scrollable: find
          .descendant(
            of: find.byType(MaterialApp),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(row);
    await settleRealIo(tester);
    expect(find.byType(KennelStatsScreen), findsOneWidget);

    final button = find.text('Yearly finance report');
    await tester.scrollUntilVisible(
      button,
      180,
      scrollable: find
          .descendant(
            of: find.byType(KennelStatsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    // The picker offers the year the sale carries, and no other.
    expect(find.text('2026'), findsWidgets);
    expect(find.text('2025'), findsNothing);
  });

  testWidgets('no priced rows, no year to pick', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpApp(tester, seed: <Animal>[_nala()]);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Settings'));
    await settleRealIo(tester);
    final row = find.text('The kennel in numbers');
    await tester.scrollUntilVisible(
      row,
      180,
      scrollable: find
          .descendant(
            of: find.byType(MaterialApp),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(row);
    await settleRealIo(tester);

    final button = find.text('Yearly finance report');
    await tester.scrollUntilVisible(
      button,
      180,
      scrollable: find
          .descendant(
            of: find.byType(KennelStatsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(button);
    await settleRealIo(tester);

    expect(
      find.text('No priced handovers or vet costs are recorded yet.'),
      findsOneWidget,
    );
  });
}
