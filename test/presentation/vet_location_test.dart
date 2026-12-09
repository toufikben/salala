import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/data/models/vet_visit.dart';
import 'package:companion/presentation/screens/vet_visit_form_screen.dart';
import 'package:companion/presentation/widgets/animal_card.dart';

import '../helpers/pump_app.dart';
import '../helpers/section_finder.dart';

Animal _atlas() => Animal(
  id: 'atlas',
  name: 'Atlas',
  species: 'dog',
  sex: Sex.male,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

VetVisit _visit() => VetVisit(
  id: 'visit-1',
  animalId: 'atlas',
  visitDate: DateTime(2026, 1, 5).millisecondsSinceEpoch,
  clinicName: 'City Vet',
  location: 'Main Avenue 12',
  reason: 'Checkup',
  createdAt: 0,
  updatedAt: 0,
);

Future<void> _openAtlas(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AnimalCard),
      matching: find.text('Atlas'),
    ),
  );
  await settleRealIo(tester);
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('the visit row shows its place and offers the maps handoff', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: <Animal>[_atlas()],
      seedVisits: <VetVisit>[_visit()],
    );
    await _openAtlas(tester);

    // Section copy, not the timeline card's reading of the same visit.
    await tester.scrollUntilVisible(
      sectionText('Checkup'),
      240,
      scrollable: find
          .descendant(
            of: find.byType(MaterialApp),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await settleRealIo(tester);
    expect(
      find.descendant(
        of: find.byTooltip('Open in Maps'),
        matching: find.byIcon(Icons.place_outlined),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byTooltip('Open in Maps'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open in Maps'));
    // No maps app on a test runner: the button says so instead of dying.
    await settleUntil(
      tester,
      () => find.text('No maps app answered on this phone.').evaluate().isNotEmpty,
    );
    expect(find.text('No maps app answered on this phone.'), findsOneWidget);
  });

  testWidgets('the edit form opens holding the stored location', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: <Animal>[_atlas()],
      seedVisits: <VetVisit>[_visit()],
    );
    await _openAtlas(tester);

    final row = sectionText('Checkup');
    if (row.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        row,
        240,
        scrollable: find
            .descendant(
              of: find.byType(MaterialApp),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await settleRealIo(tester);
    }
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await settleRealIo(tester);

    expect(find.byType(VetVisitFormScreen), findsOneWidget);
    final location = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Location'),
    );
    expect(location.controller!.text, 'Main Avenue 12');
  });
}
