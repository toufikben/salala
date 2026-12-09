/// One year's money, per currency — the yearly finance report's arithmetic.
///
/// The kennel statistics screen already totals handovers over all time; this
/// is the same money cut by calendar year, with vet costs on the other side of
/// the ledger, because "what did the kennel earn and spend in 2026" is the
/// question a breeder takes to an accountant, not the all-time sum.
///
/// The kennel stats rules carry over unchanged: a year is a calendar year of
/// local dates, money is never summed across currencies, and a price nobody
/// typed is not a zero pretending to be a price.
library;

import '../../data/models/placement.dart';
import '../../data/models/vet_visit.dart';

/// One currency's year: what came in, what went out, and the difference.
class CurrencyFinance {
  const CurrencyFinance({
    required this.currency,
    required this.income,
    required this.incomeCount,
    required this.expenses,
    required this.expenseCount,
  });

  /// Upper-cased, or the empty string when no currency was typed. Kept empty
  /// for the same reason the statistics screen keeps it: a bare amount is a
  /// number whose unit nobody wrote down.
  final String currency;
  final double income;
  final int incomeCount;
  final double expenses;
  final int expenseCount;

  /// Income minus expenses, in this currency only.
  double get net => income - expenses;
}

/// One calendar year's money, per currency.
class FinanceYearReport {
  const FinanceYearReport({required this.year, required this.rows});

  final int year;

  /// Biggest income first, currency code as the tiebreak — the statistics
  /// screen's ordering, so the report and the page agree.
  final List<CurrencyFinance> rows;

  bool get isEmpty => rows.isEmpty || rows.every((r) => r.incomeCount == 0 && r.expenseCount == 0);
}

String _currencyKey(String? currency) =>
    (currency ?? '').trim().toUpperCase();

bool _inYear(int? ms, int year) =>
    ms != null && DateTime.fromMillisecondsSinceEpoch(ms).year == year;

/// The years a report can be drawn for, newest first: every year holding at
/// least one priced handover or one costed visit. An undated or unpriced row
/// dates nothing, exactly as it counts for nothing.
List<int> availableFinanceYears({
  required List<Placement> placements,
  required List<VetVisit> visits,
}) {
  final years = <int>{
    for (final p in placements)
      if (p.price != null && p.placedDate != null)
        DateTime.fromMillisecondsSinceEpoch(p.placedDate!).year,
    for (final v in visits)
      if (v.cost != null)
        DateTime.fromMillisecondsSinceEpoch(v.visitDate).year,
  };
  return years.toList()..sort((a, b) => b.compareTo(a));
}

/// [year]'s income and expenses, one row per currency.
///
/// A handover belongs to the year it was placed and a visit to the year it
/// happened — the days the money existed, not the day this report is drawn.
FinanceYearReport yearlyFinance({
  required int year,
  required List<Placement> placements,
  required List<VetVisit> visits,
}) {
  final byCurrency = <String, (double, int, double, int)>{};

  void add(String currency, double income, double expenses) {
    final current = byCurrency[currency];
    byCurrency[currency] = (
      (current?.$1 ?? 0) + income,
      (current?.$2 ?? 0) + (income != 0 ? 1 : 0),
      (current?.$3 ?? 0) + expenses,
      (current?.$4 ?? 0) + (expenses != 0 ? 1 : 0),
    );
  }

  for (final placement in placements) {
    final price = placement.price;
    if (price == null || !_inYear(placement.placedDate, year)) continue;
    add(_currencyKey(placement.currency), price, 0);
  }
  for (final visit in visits) {
    final cost = visit.cost;
    if (cost == null || !_inYear(visit.visitDate, year)) continue;
    add(_currencyKey(visit.currency), 0, cost);
  }

  final rows = <CurrencyFinance>[
    for (final entry in byCurrency.entries)
      CurrencyFinance(
        currency: entry.key,
        income: entry.value.$1,
        incomeCount: entry.value.$2,
        expenses: entry.value.$3,
        expenseCount: entry.value.$4,
      ),
  ]..sort((a, b) {
    final byIncome = b.income.compareTo(a.income);
    return byIncome != 0 ? byIncome : a.currency.compareTo(b.currency);
  });

  return FinanceYearReport(year: year, rows: rows);
}
