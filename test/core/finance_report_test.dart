import 'package:flutter_test/flutter_test.dart';
import 'package:companion/core/utils/finance_report.dart';
import 'package:companion/data/models/placement.dart';
import 'package:companion/data/models/vet_visit.dart';

int _ms(int y) => DateTime(y, 6, 15).millisecondsSinceEpoch;

Placement _sale(String id, int year, double? price, String? currency) =>
    Placement(
      id: id,
      animalId: 'a-$id',
      placedDate: _ms(year),
      price: price,
      currency: currency,
      createdAt: 0,
      updatedAt: 0,
    );

VetVisit _visit(String id, int year, double? cost, String? currency) =>
    VetVisit(
      id: id,
      animalId: 'a-$id',
      visitDate: _ms(year),
      cost: cost,
      currency: currency,
      createdAt: 0,
      updatedAt: 0,
    );

void main() {
  group('yearlyFinance', () {
    test('groups by currency and never sums across them', () {
      final report = yearlyFinance(
        year: 2026,
        placements: <Placement>[
          _sale('s1', 2026, 2000, 'MAD'),
          _sale('s2', 2026, 500, 'mad'),
          _sale('s3', 2026, 300, 'EUR'),
        ],
        visits: <VetVisit>[_visit('v1', 2026, 450, 'MAD')],
      );

      expect(report.rows, hasLength(2));
      final mad = report.rows.firstWhere((r) => r.currency == 'MAD');
      expect(mad.income, 2500);
      expect(mad.incomeCount, 2);
      expect(mad.expenses, 450);
      expect(mad.net, 2050);
      final eur = report.rows.firstWhere((r) => r.currency == 'EUR');
      expect(eur.income, 300);
      expect(eur.expenses, 0);
      expect(eur.net, 300);
    });

    test('another year and unpriced rows contribute nothing', () {
      final report = yearlyFinance(
        year: 2026,
        placements: <Placement>[
          _sale('old', 2025, 9999, 'MAD'),
          _sale('free', 2026, null, 'MAD'),
          const Placement(
            id: 'undated',
            animalId: 'a-undated',
            price: 700,
            currency: 'MAD',
            createdAt: 0,
            updatedAt: 0,
          ),
        ],
        visits: <VetVisit>[_visit('v-free', 2026, null, 'MAD')],
      );

      // A price in another year, no price in this one, and a price with no
      // day to belong to: none of them is this year's money.
      expect(report.isEmpty, isTrue);
    });

    test('a missing currency stays its own unnamed row', () {
      final report = yearlyFinance(
        year: 2026,
        placements: <Placement>[_sale('s1', 2026, 100, null)],
        visits: const <VetVisit>[],
      );

      expect(report.rows.single.currency, isEmpty);
      expect(report.rows.single.net, 100);
    });
  });

  group('availableFinanceYears', () {
    test('lists only years holding priced or costed rows, newest first', () {
      final years = availableFinanceYears(
        placements: <Placement>[
          _sale('s1', 2024, 100, 'MAD'),
          _sale('s2', 2026, 100, 'MAD'),
          _sale('s3', 2026, null, 'MAD'),
        ],
        visits: <VetVisit>[_visit('v1', 2025, 50, 'MAD')],
      );

      expect(years, <int>[2026, 2025, 2024]);
    });

    test('empty when nothing carries a price', () {
      expect(
        availableFinanceYears(
          placements: <Placement>[_sale('s1', 2026, null, 'MAD')],
          visits: const <VetVisit>[],
        ),
        isEmpty,
      );
    });
  });
}
