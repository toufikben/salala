/// The month as the ledger already knows it: every dated thing a breeder
/// counts days to, gathered into one list of days.
///
/// Nothing here invents a date. A dose due, a mating, an expected whelping
/// (only while no actual whelping is recorded — after that the expectation is
/// history, not a second event), a weaning, a screening expiry and a visit are
/// all rows the ledger already holds; the calendar is a reading of them by
/// day, which is the one reading the per-animal ledgers cannot give.
library;

import '../../data/models/animal.dart';
import '../../data/models/health_test.dart';
import '../../data/models/litter.dart';
import '../../data/models/vaccination.dart';
import '../../data/models/vet_visit.dart';
import 'gestation.dart';

enum CalendarEventKind {
  doseGiven,
  doseDue,
  mating,
  expectedWhelping,
  whelping,
  weaning,
  testExpiry,
  visit,
}

class CalendarEvent {
  const CalendarEvent({
    required this.day,
    required this.kind,
    required this.title,
    this.detail,
    this.animalId,
    this.litterId,
  });

  /// The local calendar day, time stripped.
  final DateTime day;
  final CalendarEventKind kind;

  /// The animal's or litter's name — the word a breeder scans the day by.
  final String title;

  /// The second line: the vaccine, the parents, the reason.
  final String? detail;

  final String? animalId;
  final String? litterId;
}

/// The local calendar day a millisecond timestamp falls on.
DateTime calendarDayOf(int ms) {
  final day = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(day.year, day.month, day.day);
}

/// Every dated event the five reads can date, oldest day first.
///
/// Within one day the order is the enum's: what was given before what is due,
/// what is due before what was bred — a day a breeder reads top to bottom
/// should not open with the mating that caused the whelping below it.
List<CalendarEvent> buildCalendarEvents({
  required List<Animal> animals,
  required List<Litter> litters,
  required List<Vaccination> vaccinations,
  required List<HealthTest> healthTests,
  required List<VetVisit> visits,
}) {
  final events = <CalendarEvent>[];

  void animalEvent(
    CalendarEventKind kind,
    int? ms,
    Animal? animal,
    String? detail,
  ) {
    if (ms == null || animal == null) return;
    events.add(
      CalendarEvent(
        day: calendarDayOf(ms),
        kind: kind,
        title: animal.name,
        detail: detail,
        animalId: animal.id,
      ),
    );
  }

  for (final dose in vaccinations) {
    final animal = animalById(animals, dose.animalId);
    animalEvent(
      CalendarEventKind.doseGiven,
      dose.dateAdministered,
      animal,
      dose.vaccineName,
    );
    animalEvent(
      CalendarEventKind.doseDue,
      dose.nextDueDate,
      animal,
      dose.vaccineName,
    );
  }
  for (final test in healthTests) {
    animalEvent(
      CalendarEventKind.testExpiry,
      test.validUntil,
      animalById(animals, test.animalId),
      test.testType,
    );
  }
  for (final visit in visits) {
    animalEvent(
      CalendarEventKind.visit,
      visit.visitDate,
      animalById(animals, visit.animalId),
      visit.reason ?? visit.clinicName,
    );
  }
  for (final litter in litters) {
    final dam = animalById(animals, litter.damId);
    final sire = animalById(animals, litter.sireId);
    final parents = <String?>[
      dam?.name,
      sire?.name,
    ].whereType<String>().join(' × ');
    void litterEvent(CalendarEventKind kind, int? ms) {
      if (ms == null) return;
      events.add(
        CalendarEvent(
          day: calendarDayOf(ms),
          kind: kind,
          title: litter.name,
          detail: parents.isEmpty ? null : parents,
          animalId: dam?.id,
          litterId: litter.id,
        ),
      );
    }

    litterEvent(CalendarEventKind.mating, litter.matingDate);
    if (litter.whelpingDate == null) {
      litterEvent(
        CalendarEventKind.expectedWhelping,
        expectedWhelpingDate(
          species: dam?.species,
          matingDate: litter.matingDate,
        ),
      );
    }
    litterEvent(CalendarEventKind.whelping, litter.whelpingDate);
    litterEvent(CalendarEventKind.weaning, litter.weaningDate);
  }

  events.sort((a, b) {
    final byDay = a.day.compareTo(b.day);
    return byDay != 0 ? byDay : a.kind.index.compareTo(b.kind.index);
  });
  return events;
}

/// The same events keyed by their day, for the month grid's dots and the
/// selected day's list — one grouping, so the two never disagree about which
/// day an event belongs to.
Map<DateTime, List<CalendarEvent>> calendarEventsByDay(
  List<CalendarEvent> events,
) {
  final byDay = <DateTime, List<CalendarEvent>>{};
  for (final event in events) {
    byDay.putIfAbsent(event.day, () => <CalendarEvent>[]).add(event);
  }
  return byDay;
}
