import 'package:flutter_test/flutter_test.dart';
import 'package:companion/core/utils/herd_filter.dart';
import 'package:companion/data/models/animal.dart';

Animal animal(
  String id, {
  String species = 'dog',
  Sex sex = Sex.female,
  AnimalStatus status = AnimalStatus.active,
  bool breeding = false,
  int? birthDate,
  int createdAt = 0,
}) => Animal(
  id: id,
  name: id,
  species: species,
  sex: sex,
  status: status,
  isBreedingStock: breeding,
  birthDate: birthDate,
  createdAt: createdAt,
  updatedAt: createdAt,
);

List<String> ids(List<Animal> animals) => animals.map((a) => a.id).toList();

void main() {
  group('applyHerdFilterSort', () {
    test('no filter and ledger order return the list untouched', () {
      final herd = <Animal>[animal('b'), animal('a')];
      expect(const HerdFilter.none().isActive, isFalse);
      expect(
        ids(applyHerdFilterSort(herd, const HerdFilter(), HerdSort.ledger)),
        <String>['b', 'a'],
      );
    });

    test('species matches case-insensitively, as the form stores it', () {
      final herd = <Animal>[
        animal('dog1', species: 'Dog'),
        animal('cat1', species: 'cat'),
      ];
      final dogs = applyHerdFilterSort(
        herd,
        const HerdFilter(species: 'dog'),
        HerdSort.ledger,
      );
      expect(ids(dogs), <String>['dog1']);
    });

    test('breeding, sex and status narrow together', () {
      final herd = <Animal>[
        animal('keep', breeding: true),
        animal('notbreeding', breeding: false),
        animal('male', breeding: true, sex: Sex.male),
        animal('sold', breeding: true, status: AnimalStatus.sold),
      ];
      final kept = applyHerdFilterSort(
        herd,
        const HerdFilter(
          breedingOnly: true,
          sex: Sex.female,
          status: AnimalStatus.active,
        ),
        HerdSort.ledger,
      );
      expect(ids(kept), <String>['keep']);
    });

    test('name sort folds accents and keeps ties in ledger order', () {
      final herd = <Animal>[
        animal('Zoé'),
        Animal(
          id: 'zoe2',
          name: 'Zoe',
          species: 'dog',
          sex: Sex.female,
          status: AnimalStatus.active,
          createdAt: 0,
          updatedAt: 0,
        ),
        animal('alpha'),
      ];
      expect(
        ids(applyHerdFilterSort(herd, const HerdFilter(), HerdSort.nameAsc)),
        <String>['alpha', 'Zoé', 'zoe2'],
      );
    });

    test('youngest and oldest both leave the dateless last', () {
      final herd = <Animal>[
        animal('nodate'),
        animal('old', birthDate: 1000),
        animal('young', birthDate: 9000),
      ];
      expect(
        ids(applyHerdFilterSort(herd, const HerdFilter(), HerdSort.youngest)),
        <String>['young', 'old', 'nodate'],
      );
      expect(
        ids(applyHerdFilterSort(herd, const HerdFilter(), HerdSort.oldest)),
        <String>['old', 'young', 'nodate'],
      );
    });

    test('newest added sorts by creation, newest first', () {
      final herd = <Animal>[
        animal('first', createdAt: 10),
        animal('third', createdAt: 30),
        animal('second', createdAt: 20),
      ];
      expect(
        ids(
          applyHerdFilterSort(herd, const HerdFilter(), HerdSort.newestAdded),
        ),
        <String>['third', 'second', 'first'],
      );
    });
  });
}
