import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'files.dart';
import 'format.dart';

/// Exports a titled table as a PDF, in the panel's language. Arabic, Dari
/// and Pashto pages run right to left with the shop's Noto Sans Arabic.
Future<void> exportPdf({
  required String fileName,
  required String title,
  required String subtitle,
  required List<(String, List<String>, List<List<String>>)> tables,
  required bool rtl,
}) async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Inter-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Inter-SemiBold.ttf'),
  );
  final arabic = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'),
  );
  final arabicBold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/NotoSansArabic-SemiBold.ttf'),
  );
  final theme = pw.ThemeData.withFont(
    base: rtl ? arabic : regular,
    bold: rtl ? arabicBold : bold,
    fontFallback: [regular, arabic],
  );
  final coral = PdfColor.fromHex('#D63A24');
  final doc = pw.Document(theme: theme, title: title, author: 'OnePress');
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      margin: const pw.EdgeInsets.all(32),
      header: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('OnePress', style: pw.TextStyle(color: coral, fontSize: 11)),
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            subtitle,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 12),
        ],
      ),
      build: (_) => [
        for (final (heading, headers, rows) in tables) ...[
          pw.SizedBox(height: 10),
          pw.Text(
            heading,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            cellAlignment: rtl
                ? pw.Alignment.centerRight
                : pw.Alignment.centerLeft,
          ),
        ],
      ],
    ),
  );
  await downloadBytes(
    '$fileName-${dayKey(DateTime.now())}.pdf',
    await doc.save(),
    'application/pdf',
  );
}
