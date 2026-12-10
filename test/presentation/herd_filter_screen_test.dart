import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/presentation/screens/animal_list_screen.dart';
import 'package:companion/presentation/widgets/animal_card.dart';

import '../helpers/pump_app.dart';

Animal _animal(
  String id,
  String name, {
  String species = 'dog',
  Sex sex = Sex.female,
  bool breeding = false,
}) => Animal(
  id: id,
  name: name,
  species: species,
  sex: sex,
  status: AnimalStatus.active,
  isBreedingStock: breeding,
  createdAt: 0,
  updatedAt: 0,
);

List<String> cardNames(WidgetTester tester) => tester
    .widgetList<AnimalCard>(find.byType(AnimalCard))
    .map((card) => card.animal.name)
    .toList();

/// A phone-sized surface: the default 800x600 window leaves the third card
/// unbuilt in the lazy list, and an unbuilt card is indistinguishable from a
/// filtered-out one — which is how this suite first read its own failure.
void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('species and breeding chips narrow the herd', (tester) async {
    _usePhoneViewport(tester);
    await pumpApp(
      tester,
      seed: <Animal>[
        _animal('nala', 'Nala', breeding: true),
        _animal('milo', 'Milo', species: 'cat', sex: Sex.male),
        _animal('rex', 'Rex', sex: Sex.male),
      ],
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Dogs'));
    await settleRealIo(tester);
    expect(find.text('Milo'), findsNothing);
    expect(cardNames(tester), containsAll(<String>['Nala', 'Rex']));

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await settleRealIo(tester);
    // Milo's card is the last built one; scroll it into existence rather
    // than counting the lazy list's unbuilt tail as filtered out.
    await tester.scrollUntilVisible(
      find.text('Milo'),
      240,
      scrollable: find
          .descendant(
            of: find.byType(AnimalListScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    expect(find.text('Milo'), findsOneWidget);

    // The chip row scrolls horizontally and this chip starts off the right
    // edge on a phone width; bring it on screen before tapping it.
    final breedingChip = find.widgetWithText(FilterChip, 'Breeding only');
    await tester.ensureVisible(breedingChip);
    await tester.pumpAndSettle();
    await tester.tap(breedingChip);
    await settleRealIo(tester);
    expect(cardNames(tester), <String>['Nala']);
  });

  testWidgets('the sort menu orders the cards by name', (tester) async {
    _usePhoneViewport(tester);
    await pumpApp(
      tester,
      seed: <Animal>[
        _animal('rex', 'Rex', sex: Sex.male),
        _animal('nala', 'Nala'),
        _animal('milo', 'Milo', species: 'cat', sex: Sex.male),
      ],
    );

    await tester.tap(find.byTooltip('Sort and status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    await settleRealIo(tester);

    expect(cardNames(tester), <String>['Milo', 'Nala', 'Rex']);
  });
}
