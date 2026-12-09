import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/l10n/app_localizations.dart';
import '../core/utils/finance_report.dart';
import '../core/utils/money.dart';
import 'pdf_layout.dart';

/// The yearly money page: the statistics screen's sums, on paper.
///
/// Built apart from the screen for the same reason the animal pack is: the
/// rows are already worked out by [yearlyFinance], and this file only
/// arranges them. One line per currency, never a summed total across
/// currencies — the document must not invent an exchange rate the screen
/// refused to invent.
Future<Uint8List> yearlyFinancePdf({
  required FinanceYearReport report,
  required AppLocalizations l10n,
  required ByteData baseFont,
  DateTime? now,
}) async {
  final localeTag = l10n.localeName;
  final direction = localeTag.startsWith('ar')
      ? pw.TextDirection.rtl
      : pw.TextDirection.ltr;
  final generatedAt = now ?? DateTime.now();
  final generatedLine = DateFormat(
    'd MMMM yyyy',
    localeTag,
  ).format(generatedAt);

  String amount(double value, String currency) => formatPriceWithCurrency(
    value,
    currency.isEmpty ? null : currency,
    unknown: formatPrice(value),
  );

  final document = pw.Document();
  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      textDirection: direction,
      theme: pw.ThemeData.withFont(base: pw.Font.ttf(baseFont)),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          ...pdfMasthead(
            name: l10n.financePdfTitle(report.year),
            kind: l10n.statsMoneyGroup,
            generatedLine: generatedLine,
          ),
          ...pdfTable(
            l10n,
            l10n.financePdfTitle(report.year),
            <String>[
              l10n.financeCurrency,
              l10n.financeIncome,
              l10n.financeExpenses,
              l10n.financeNet,
            ],
            <List<String>>[
              for (final row in report.rows)
                <String>[
                  row.currency.isEmpty
                      ? l10n.statsUnnamedCurrency
                      : row.currency,
                  '${amount(row.income, row.currency)} '
                      '(${l10n.financeCount(row.incomeCount)})',
                  '${amount(row.expenses, row.currency)} '
                      '(${l10n.financeCount(row.expenseCount)})',
                  amount(row.net, row.currency),
                ],
            ],
          ),
          pw.Spacer(),
          pdfFooter(l10n.financePdfTitle(report.year)),
        ],
      ),
    ),
  );
  return document.save();
}
