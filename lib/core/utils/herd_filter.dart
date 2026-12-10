/// Narrowing and ordering the herd by what an animal *is*, as `herd_search`
/// narrows it by what a breeder remembers typing.
///
/// Search answers "which one is it"; this answers "show me the females I breed
/// from, youngest first". The two compose in the screen — search narrows, then
/// this filters and orders — and both stay pure functions over the list already
/// in memory, so a keystroke never becomes a database read (D27).
library;

import '../../data/models/animal.dart';
import 'herd_search.dart';

/// How the herd is ordered when the breeder has chosen an order.
///
/// `ledger` is no order at all: the list as the database returns it, grouped by
/// breeding stock on screen. Naming it keeps "chosen nothing" a value the
/// filter menu can show as selected rather than a null compared in three
/// places.
enum HerdSort { ledger, nameAsc, youngest, oldest, newestAdded }

/// One narrowing of the herd. Every field is optional and the empty filter
/// matches everything, so the screen can hold one value and ask it two
/// questions: does it hide the agenda/groups, and what does it keep.
class HerdFilter {
  const HerdFilter({
    this.species,
    this.breedingOnly = false,
    this.sex,
    this.status,
  });

  /// Normalised species word (`dog`, `cat`), free-form on the animal itself.
  final String? species;

  final bool breedingOnly;
  final Sex? sex;
  final AnimalStatus? status;

  bool get isActive =>
      species != null || breedingOnly || sex != null || status != null;

  const HerdFilter.none()
    : species = null,
      breedingOnly = false,
      sex = null,
      status = null;
}

bool _matches(Animal animal, HerdFilter filter) {
  if (filter.breedingOnly && !animal.isBreedingStock) return false;
  if (filter.sex != null && animal.sex != filter.sex) return false;
  if (filter.status != null && animal.status != filter.status) return false;
  final species = filter.species;
  if (species != null &&
      normalizeForSearch(animal.species) != normalizeForSearch(species)) {
    return false;
  }
  return true;
}

/// Birth-date comparison with the dateless last in both directions: an animal
/// whose birth was never entered is not the oldest by default, and sorting the
/// herd "youngest first" must not bury her at the top either.
int _byBirth(int? a, int? b, {required bool ascending}) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return ascending ? a.compareTo(b) : b.compareTo(a);
}

/// [animals] narrowed by [filter] and ordered by [sort], stably.
///
/// Stability is the search's rule reused: `List.sort` is not stable, and a
/// list that swaps two same-named dogs between rebuilds looks broken. The
/// original index rides along as the tiebreak, exactly as in `searchHerd`.
List<Animal> applyHerdFilterSort(
  List<Animal> animals,
  HerdFilter filter,
  HerdSort sort,
) {
  final kept = <(int, Animal)>[
    for (var i = 0; i < animals.length; i++)
      if (_matches(animals[i], filter)) (i, animals[i]),
  ];
  if (sort == HerdSort.ledger) {
    return kept.map(((int, Animal) e) => e.$2).toList();
  }
  int compare((int, Animal) a, (int, Animal) b) {
    var by = switch (sort) {
      HerdSort.nameAsc => normalizeForSearch(
        a.$2.name,
      ).compareTo(normalizeForSearch(b.$2.name)),
      HerdSort.youngest => _byBirth(
        a.$2.birthDate,
        b.$2.birthDate,
        ascending: false,
      ),
      HerdSort.oldest => _byBirth(
        a.$2.birthDate,
        b.$2.birthDate,
        ascending: true,
      ),
      HerdSort.newestAdded => b.$2.createdAt.compareTo(a.$2.createdAt),
      HerdSort.ledger => 0,
    };
    if (by == 0) by = a.$1.compareTo(b.$1);
    return by;
  }

  kept.sort(compare);
  return kept.map(((int, Animal) e) => e.$2).toList();
}
