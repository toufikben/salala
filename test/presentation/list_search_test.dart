import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/data/models/buyer.dart';
import 'package:companion/data/models/litter.dart';

import '../helpers/pump_app.dart';

Animal _animal(String id, String name) => Animal(
  id: id,
  name: name,
  species: 'dog',
  sex: Sex.female,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

Buyer _buyer(String name, {String? phone}) => Buyer(
  id: name.toLowerCase(),
  name: name,
  phone: phone,
  createdAt: 0,
  updatedAt: 0,
);

Litter _litter(String name, String damId) => Litter(
  id: name.toLowerCase(),
  name: name,
  damId: damId,
  createdAt: 0,
  updatedAt: 0,
);

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await settleRealIo(tester);
}

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  testWidgets('buyers filter by name and by phone', (tester) async {
    await pumpApp(
      tester,
      seedBuyers: <Buyer>[
        _buyer('Nadia Haddad', phone: '+212 600 111 222'),
        _buyer('Omar'), 
      ],
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Buyers'));
    await settleRealIo(tester);

    await _search(tester, 'nadia');
    expect(find.text('Nadia Haddad'), findsOneWidget);
    expect(find.text('Omar'), findsNothing);

    await _search(tester, '600111');
    expect(find.text('Nadia Haddad'), findsOneWidget);
    expect(find.text('Omar'), findsNothing);

    await _search(tester, 'zzz');
    expect(find.text('Nothing matches this search.'), findsOneWidget);
  });

  testWidgets('litters filter by their own name and by the dam', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: <Animal>[_animal('nala', 'Nala'), _animal('bella', 'Bella')],
      seedLitters: <Litter>[
        _litter('Spring litter', 'nala'),
        _litter('Winter litter', 'bella'),
      ],
    );
    await tester.tap(find.widgetWithText(NavigationDestination, 'Litters'));
    await settleRealIo(tester);

    await _search(tester, 'winter');
    expect(find.text('Winter litter'), findsOneWidget);
    expect(find.text('Spring litter'), findsNothing);

    await _search(tester, 'Nala');
    expect(find.text('Spring litter'), findsOneWidget);
    expect(find.text('Winter litter'), findsNothing);
  });
}
