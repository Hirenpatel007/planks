import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/invoice_item.dart';
import '../models/matrix_entry.dart';

class PdfGenerator {
  static Future<Uint8List> generateInvoicePdf({
    required String companyName,
    required String subTitle,
    required DateTime date,
    required List<InvoiceItem> items,
    required double taxPercent,
    required double advance,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd-MMM-yyyy');

    double totalQty = 0;
    double totalCFT = 0;
    double subTotal = 0;

    for (var item in items) {
      totalQty += item.quantity;
      totalCFT += item.cft;
      subTotal += item.amount;
    }

    double taxAmount = subTotal * (taxPercent / 100);
    double grandTotal = subTotal + taxAmount;
    double balance = grandTotal - advance;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          companyName,
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          subTitle,
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Date: ${dateFormat.format(date)}'),
                        pw.Text(
                          'W x T x L / 144',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: [
                  '#',
                  'Width (In)',
                  'Thick (In)',
                  'Length (Ft)',
                  'Qty',
                  'CFT',
                  'Rate',
                  'Amount',
                ],
                data: List<List<String>>.generate(items.length, (index) {
                  final item = items[index];
                  return [
                    (index + 1).toString(),
                    item.width.toString(),
                    item.thickness.toString(),
                    item.length.toString(),
                    item.quantity.toString(),
                    item.cft.toStringAsFixed(3),
                    item.rate.toString(),
                    item.amount.toStringAsFixed(2),
                  ];
                }),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                cellAlignments: {
                  0: pw.Alignment.center,
                  1: pw.Alignment.center,
                  2: pw.Alignment.center,
                  3: pw.Alignment.center,
                  4: pw.Alignment.center,
                  5: pw.Alignment.centerRight,
                  6: pw.Alignment.centerRight,
                  7: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 200,
                    child: pw.Column(
                      children: [
                        _buildSummaryRow(
                          'Total Items:',
                          totalQty.toStringAsFixed(0),
                        ),
                        _buildSummaryRow(
                          'Total CFT:',
                          totalCFT.toStringAsFixed(3),
                          isBold: true,
                        ),
                        pw.Divider(),
                        _buildSummaryRow(
                          'Subtotal:',
                          subTotal.toStringAsFixed(2),
                        ),
                        _buildSummaryRow(
                          'Tax (${taxPercent.toStringAsFixed(1)}%):',
                          taxAmount.toStringAsFixed(2),
                        ),
                        pw.Divider(),
                        _buildSummaryRow(
                          'Grand Total:',
                          grandTotal.toStringAsFixed(2),
                          isBold: true,
                          bgColor: PdfColors.grey300,
                        ),
                        _buildSummaryRow(
                          'Advance:',
                          advance.toStringAsFixed(2),
                        ),
                        _buildSummaryRow(
                          'Balance:',
                          balance.toStringAsFixed(2),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 100,
                        height: 1,
                        color: PdfColors.black,
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text('Checked By'),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(
                        width: 100,
                        height: 1,
                        color: PdfColors.black,
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text('Authorized Signature'),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Row _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    PdfColor? bgColor,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(2),
          color: bgColor,
          child: pw.Text(
            label,
            style: isBold ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null,
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.all(2),
          color: bgColor,
          child: pw.Text(
            value,
            style: isBold ? pw.TextStyle(fontWeight: pw.FontWeight.bold) : null,
          ),
        ),
      ],
    );
  }

  static Future<Uint8List> generateMatrixReportPdf(
    List<MatrixEntry> entries,
  ) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd-MMM-yyyy');
    double grandTotalCFT = entries.fold(0, (sum, item) => sum + item.totalCFT);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Wood Volume Matrix Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text('Date: ${dateFormat.format(DateTime.now())}'),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['No.', 'Name/Type', 'Thickness', 'CFT', 'Date'],
                data: List<List<String>>.generate(entries.length, (index) {
                  final entry = entries[index];
                  return [
                    (index + 1).toString(),
                    entry.name,
                    '${entry.thickness}"',
                    entry.totalCFT.toStringAsFixed(2),
                    dateFormat.format(entry.date),
                  ];
                }),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text(
                    'Grand Total CFT: ${grandTotalCFT.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
