import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class PdfService {
  static Future<void> printInvoice({
    required String invoiceNumber,
    required String customerName,
    required String date,
    required double total,
    required List<Map<String, dynamic>> items,
  }) async {
    final pdf = pw.Document();

    // ✅ تحميل الخط
    final fontData = await rootBundle.load('fonts/Cairo-Regular.ttf');
    final ttf = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('فاتورة بيع',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(font: ttf, fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('رقم الفاتورة: $invoiceNumber',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(font: ttf, fontSize: 14)),
              pw.Text('العميل: $customerName',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(font: ttf, fontSize: 14)),
              pw.Text('التاريخ: $date',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(font: ttf, fontSize: 14)),
              pw.SizedBox(height: 20),
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(children: [
                    _cell('المنتج', ttf, true),
                    _cell('الكمية', ttf, true),
                    _cell('السعر', ttf, true),
                    _cell('الإجمالي', ttf, true),
                  ]),
                  ...items.map((item) => pw.TableRow(children: [
                    _cell('${item['product_name']}', ttf),
                    _cell('${item['quantity']}', ttf),
                    _cell('${item['unit_price']}', ttf),
                    _cell('${item['subtotal']}', ttf),
                  ])),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text('الإجمالي: $total ريال',
                  textDirection: pw.TextDirection.rtl,
                  style: pw.TextStyle(font: ttf, fontSize: 16, fontWeight: pw.FontWeight.bold)),
            ],
          ),
        ),
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/فاتورة_$invoiceNumber.pdf');
    await file.writeAsBytes(await pdf.save());
    await OpenFile.open(file.path);
  }

  static pw.Widget _cell(String text, pw.Font font, [bool isHeader = false]) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(text,
          textDirection: pw.TextDirection.rtl,
          style: pw.TextStyle(font: font, fontSize: isHeader ? 14 : 12)),
    );
  }
}