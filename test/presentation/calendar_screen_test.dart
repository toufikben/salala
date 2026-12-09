import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/data/models/vaccination.dart';
import 'package:companion/presentation/screens/calendar_screen.dart';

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

  testWidgets('today lists its due dose; next month turns the page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final todayMs = DateTime(now.year, now.month, now.day)
        .millisecondsSinceEpoch;
    await pumpApp(
      tester,
      seed: <Animal>[_nala()],
      seedVaccinations: <Vaccination>[
        Vaccination(
          id: 'dose-1',
          animalId: 'nala',
          vaccineName: 'DHPP',
          dateAdministered: todayMs - 365 * 86400000,
          nextDueDate: todayMs,
          createdAt: 0,
          updatedAt: 0,
        ),
      ],
    );

    await tester.tap(find.byTooltip('Calendar'));
    await settleRealIo(tester);
    expect(find.byType(CalendarScreen), findsOneWidget);

    // The selected day opens on today, and its list is today's events.
    expect(find.text('Nala'), findsWidgets);
    expect(find.textContaining('DHPP'), findsWidgets);
    expect(find.textContaining('Dose due'), findsOneWidget);

    final nextMonth = DateTime(now.year, now.month + 1);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(
      find.text(DateFormat('MMMM yyyy').format(nextMonth)),
      findsOneWidget,
    );
    // The dose's day is left behind: today's list is another day's now.
    expect(find.textContaining('Dose due'), findsNothing);
  });
}
