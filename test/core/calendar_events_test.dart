import 'package:flutter_test/flutter_test.dart';
import 'package:companion/core/utils/calendar_events.dart';
import 'package:companion/data/models/animal.dart';
import 'package:companion/data/models/health_test.dart';
import 'package:companion/data/models/litter.dart';
import 'package:companion/data/models/vaccination.dart';
import 'package:companion/data/models/vet_visit.dart';

Animal _animal(String id, String name) => Animal(
  id: id,
  name: name,
  species: 'dog',
  sex: Sex.female,
  status: AnimalStatus.active,
  createdAt: 0,
  updatedAt: 0,
);

int _ms(int y, int m, int d) => DateTime(y, m, d).millisecondsSinceEpoch;

void main() {
  group('buildCalendarEvents', () {
    test('dates every kind the ledger can date, soonest first', () {
      final events = buildCalendarEvents(
        animals: <Animal>[_animal('nala', 'Nala')],
        litters: <Litter>[
          Litter(
            id: 'l1',
            name: 'Spring litter',
            damId: 'nala',
            matingDate: _ms(2026, 1, 1),
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        vaccinations: <Vaccination>[
          Vaccination(
            id: 'd1',
            animalId: 'nala',
            vaccineName: 'DHPP',
            dateAdministered: _ms(2026, 1, 3),
            nextDueDate: _ms(2026, 1, 20),
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        healthTests: <HealthTest>[
          HealthTest(
            id: 't1',
            animalId: 'nala',
            testType: 'OFA hips',
            result: 'Good',
            testDate: _ms(2025, 1, 3),
            validUntil: _ms(2026, 1, 25),
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        visits: <VetVisit>[
          VetVisit(
            id: 'v1',
            animalId: 'nala',
            visitDate: _ms(2026, 1, 10),
            reason: 'Checkup',
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
      );

      expect(
        events.map((e) => e.kind).toList(),
        <CalendarEventKind>[
          CalendarEventKind.mating,
          CalendarEventKind.doseGiven,
          CalendarEventKind.visit,
          CalendarEventKind.doseDue,
          CalendarEventKind.testExpiry,
          // Dog gestation from Jan 1 is Mar 5 (63 days).
          CalendarEventKind.expectedWhelping,
        ],
      );
      expect(events.first.title, 'Spring litter');
      expect(events.first.litterId, 'l1');
      final due = events.firstWhere((e) => e.kind == CalendarEventKind.doseDue);
      expect(due.title, 'Nala');
      expect(due.detail, 'DHPP');
      expect(due.animalId, 'nala');
      expect(due.day, DateTime(2026, 1, 20));
    });

    test('an actual whelping replaces the expectation, not adds to it', () {
      final events = buildCalendarEvents(
        animals: <Animal>[_animal('nala', 'Nala')],
        litters: <Litter>[
          Litter(
            id: 'l1',
            name: 'Spring litter',
            damId: 'nala',
            matingDate: _ms(2026, 1, 1),
            whelpingDate: _ms(2026, 3, 3),
            weaningDate: _ms(2026, 4, 14),
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        vaccinations: const <Vaccination>[],
        healthTests: const <HealthTest>[],
        visits: const <VetVisit>[],
      );

      expect(
        events.map((e) => e.kind).toList(),
        <CalendarEventKind>[
          CalendarEventKind.mating,
          CalendarEventKind.whelping,
          CalendarEventKind.weaning,
        ],
      );
    });

    test('an undated dose and a dateless screening date nothing', () {
      final events = buildCalendarEvents(
        animals: <Animal>[_animal('nala', 'Nala')],
        litters: const <Litter>[],
        vaccinations: <Vaccination>[
          Vaccination(
            id: 'd1',
            animalId: 'nala',
            vaccineName: 'DHPP',
            dateAdministered: _ms(2026, 1, 3),
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        healthTests: <HealthTest>[
          HealthTest(
            id: 't1',
            animalId: 'nala',
            testType: 'OFA hips',
            result: 'Good',
            testDate: _ms(2026, 1, 3),
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        visits: const <VetVisit>[],
      );

      expect(events.map((e) => e.kind).toList(), <CalendarEventKind>[
        CalendarEventKind.doseGiven,
      ]);
    });

    test('grouping keys by the local day', () {
      final byDay = calendarEventsByDay(
        buildCalendarEvents(
          animals: <Animal>[_animal('nala', 'Nala')],
          litters: const <Litter>[],
          vaccinations: <Vaccination>[
            Vaccination(
              id: 'd1',
              animalId: 'nala',
              vaccineName: 'DHPP',
              dateAdministered: _ms(2026, 2, 2),
              nextDueDate: _ms(2026, 2, 2),
              createdAt: 0,
              updatedAt: 0,
            ),
          ],
          healthTests: const <HealthTest>[],
          visits: const <VetVisit>[],
        ),
      );

      expect(byDay[DateTime(2026, 2, 2)], hasLength(2));
    });
  });
}
