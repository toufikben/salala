import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:companion/core/l10n/app_localizations.dart';
import 'package:companion/core/utils/finance_report.dart';
import 'package:companion/data/models/placement.dart';
import 'package:companion/data/models/vet_visit.dart';
import 'package:companion/services/finance_pdf.dart';

/// The face the APK actually ships, read off disk — the same reason the
/// animal pack's test insists on it (D24).
ByteData shippedFont() =>
    File('assets/fonts/Amiri-Regular.ttf').readAsBytesSync().buffer.asByteData();

void expectPdf(Uint8List bytes) {
  expect(bytes.length, greaterThan(1000));
  expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  expect(
    String.fromCharCodes(bytes.skip(bytes.length - 12)),
    contains('%%EOF'),
  );
}

Future<AppLocalizations> messages(String language) =>
    AppLocalizations.delegate.load(Locale(language));

void main() {
  // The document dates its masthead through intl, and a bare test body has
  // no locale tables until they are loaded — the app does it in main().
  setUpAll(() async {
    await initializeDateFormatting();
  });

  test('a year of money renders as a document', () async {
    final report = yearlyFinance(
      year: 2026,
      placements: <Placement>[
        Placement(
          id: 's1',
          animalId: 'a1',
          placedDate: DateTime(2026, 3, 1).millisecondsSinceEpoch,
          price: 2500,
          currency: 'MAD',
          createdAt: 0,
          updatedAt: 0,
        ),
      ],
      visits: <VetVisit>[
        VetVisit(
          id: 'v1',
          animalId: 'a1',
          visitDate: DateTime(2026, 2, 1).millisecondsSinceEpoch,
          cost: 450,
          currency: 'MAD',
          createdAt: 0,
          updatedAt: 0,
        ),
      ],
    );

    final bytes = await yearlyFinancePdf(
      report: report,
      l10n: await messages('en'),
      baseFont: shippedFont(),
      now: DateTime(2026, 12, 31),
    );
    expectPdf(bytes);
  });

  test('an Arabic year renders with the shipped font too', () async {
    final bytes = await yearlyFinancePdf(
      report: const FinanceYearReport(year: 2026, rows: <CurrencyFinance>[]),
      l10n: await messages('ar'),
      baseFont: shippedFont(),
      now: DateTime(2026, 12, 31),
    );
    expectPdf(bytes);
  });
}
