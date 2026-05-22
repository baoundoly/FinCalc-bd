import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/calculation_result.dart';

class PdfReportService {
  Future<void> export(CalculationResult result) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(base: await PdfGoogleFonts.interRegular()),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('FinCalc BD', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
            pw.Text('Smart Financial Tools for Bangladesh'),
            pw.SizedBox(height: 8),
            pw.Text(DateFormat.yMMMd().add_jm().format(DateTime.now())),
            pw.SizedBox(height: 12),
            pw.Text(result.title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.Table.fromTextArray(
              headers: ['Item', 'Amount (BDT)'],
              data: result.values.entries.map((e) => [e.key, e.value.toStringAsFixed(2)]).toList(),
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              color: PdfColors.green50,
              child: pw.Text('Final Highlight: ${result.values.values.last.toStringAsFixed(2)} BDT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => doc.save());
  }
}
