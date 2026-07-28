import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../models/expense_model.dart';

class ReceiptService {
  ReceiptService._();

  static const PdfColor _brand = PdfColor.fromInt(0xFF6D5DF6);
  static const PdfColor _brandDark = PdfColor.fromInt(0xFF4338CA);
  // PdfColors.transparent n'existe pas dans toutes les versions du package
  // `pdf` (absent en 3.12.0) : on la définit nous-mêmes (blanc, alpha 0).
  static const PdfColor _transparent = PdfColor(1, 1, 1, 0);

  static Future<void> printReceipt(
      {required ExpenseModel expense, required String companyName}) async {
    final doc = _buildDocument(expense: expense, companyName: companyName);
    await Printing.layoutPdf(
        onLayout: (format) async => doc.save(), name: 'Recu_${expense.id}.pdf');
  }

  static pw.Widget _dashedLine() {
    return pw.Row(
      children: List.generate(
          60,
          (i) => pw.Expanded(
              child: pw.Container(
                  height: 1,
                  color:
                      i.isEven ? PdfColors.grey400 : _transparent))),
    );
  }

  static pw.Document _buildDocument(
      {required ExpenseModel expense, required String companyName}) {
    final doc = pw.Document();
    final currency =
        NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
    final now = DateTime.now();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) {
          return pw.Column(
            children: [
              // ---- Bandeau coloré façon relevé bancaire ----
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.fromLTRB(40, 36, 40, 30),
                decoration: pw.BoxDecoration(
                    gradient: pw.LinearGradient(
                        colors: [_brand, _brandDark],
                        begin: pw.Alignment.topLeft,
                        end: pw.Alignment.bottomRight)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Row(children: [
                          pw.Container(
                            width: 32,
                            height: 32,
                            decoration: pw.BoxDecoration(
                                color: PdfColors.white,
                                borderRadius: pw.BorderRadius.circular(8)),
                            alignment: pw.Alignment.center,
                            child: pw.Text('FH',
                                style: pw.TextStyle(
                                    color: _brandDark,
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 13)),
                          ),
                          pw.SizedBox(width: 10),
                          pw.Text('FinancialHub',
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 16)),
                        ]),
                        pw.Text('REÇU OFFICIEL',
                            style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 10,
                                letterSpacing: 2)),
                      ],
                    ),
                    pw.SizedBox(height: 26),
                    pw.Text('Montant validé',
                        style: pw.TextStyle(
                            color: PdfColors.white.shade(0.15), fontSize: 10)),
                    pw.SizedBox(height: 4),
                    pw.Text(currency.format(expense.amount),
                        style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 34,
                            fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),

              // ---- Corps du reçu (coins arrondis remontant sur le bandeau, effet "ticket") ----
              pw.Expanded(
                child: pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.fromLTRB(40, 30, 40, 30),
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.only(
                        topLeft: pw.Radius.circular(24),
                        topRight: pw.Radius.circular(24)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Expanded(
                              child: pw.Text(expense.title,
                                  style: pw.TextStyle(
                                      fontSize: 18,
                                      fontWeight: pw.FontWeight.bold))),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: pw.BoxDecoration(
                                color: PdfColors.green50,
                                borderRadius: pw.BorderRadius.circular(20)),
                            child: pw.Text('VALIDÉE',
                                style: pw.TextStyle(
                                    color: PdfColors.green800,
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold)),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 24),
                      _row('Catégorie', expense.category),
                      _row('Date de la dépense',
                          dateFormat.format(expense.date)),
                      _row('Déclaré par', expense.employeeName),
                      _row('Entreprise', companyName),
                      _row('Référence', expense.id, mono: true),
                      pw.SizedBox(height: 20),
                      pw.Text('Description',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 11,
                              color: PdfColors.grey700)),
                      pw.SizedBox(height: 6),
                      pw.Text(expense.description,
                          style: const pw.TextStyle(
                              fontSize: 10.5,
                              color: PdfColors.grey800,
                              lineSpacing: 2)),
                      pw.Spacer(),
                      pw.SizedBox(height: 20),
                      _dashedLine(),
                      pw.SizedBox(height: 20),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('Document généré automatiquement',
                                  style: const pw.TextStyle(
                                      fontSize: 8.5, color: PdfColors.grey500)),
                              pw.Text('le ${dateFormat.format(now)}',
                                  style: const pw.TextStyle(
                                      fontSize: 8.5, color: PdfColors.grey500)),
                              pw.SizedBox(height: 6),
                              pw.Text('Vérifié par FinancialHub',
                                  style: pw.TextStyle(
                                      fontSize: 9,
                                      color: _brandDark,
                                      fontWeight: pw.FontWeight.bold)),
                            ],
                          ),
                          pw.BarcodeWidget(
                            barcode: pw.Barcode.qrCode(),
                            data:
                                'FH-RECEIPT|${expense.id}|${expense.amount}|${dateFormat.format(expense.date)}',
                            width: 76,
                            height: 76,
                            color: _brandDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    return doc;
  }

  static pw.Widget _row(String label, String value, {bool mono = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 7),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style:
                  const pw.TextStyle(fontSize: 10.5, color: PdfColors.grey600)),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 10.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey900)),
        ],
      ),
    );
  }
}
