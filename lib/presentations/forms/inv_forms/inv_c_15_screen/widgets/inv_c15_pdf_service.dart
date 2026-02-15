
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'dart:typed_data';

import '../models/inv_c15_label_data.dart';




class InvC15PdfService {







  static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,   // ✅ same as your GrnQrPdf
          width: 10.41 * PdfPageFormat.cm,  // ✅ same as your GrnQrPdf
          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,
          marginTop: 0.05 * PdfPageFormat.cm,
        ),
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(
              right: 9,
              left: 9,
              top: 3,
              bottom: 3,
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start, // ✅ QR top align
                  children: [
                    // ===== Left info box =====
                    pw.Expanded(
                      flex: 1,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(
                            left: pw.BorderSide(color: PdfColors.black),
                            right: pw.BorderSide(color: PdfColors.black),
                            top: pw.BorderSide(color: PdfColors.black),
                            bottom: pw.BorderSide(color: PdfColors.black),
                          ),
                          color: PdfColors.white,
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              "${data.itemCode}-${data.itemName}",
                              textAlign: pw.TextAlign.left,
                              style: const pw.TextStyle(
                                fontSize: 8,
                                color: PdfColors.black,
                              ),
                              maxLines: 2,
                            ),
                            _divider(),

                            // pw.Text(
                            //   "Units/Box: ${data.unitsPerBox}",
                            //   style: const pw.TextStyle(fontSize: 8),
                            // ),
                            // _divider(),

                            pw.Text(
                              "Per Unit Price: ${data.perUnitPrice}",
                              style: const pw.TextStyle(fontSize: 8),
                            ),
                            _divider(),

                            pw.Text(
                              "Dimension: ${data.dimension.isEmpty ? '-' : data.dimension}",
                              style: const pw.TextStyle(fontSize: 8),
                              maxLines: 1,
                            ),
                            // _divider(),

                            // pw.Text(
                            //   "Locator: ${data.locator}",
                            //   style: const pw.TextStyle(fontSize: 8),
                            //   maxLines: 1,
                            // ),
                          ],
                        ),
                      ),
                    ),

                    pw.SizedBox(width: 7),

                    // ===== QR (TOP) =====
                    pw.Align(
                      alignment: pw.Alignment.topCenter, // ✅ ensure top
                      child: pw.BarcodeWidget(
                        color: PdfColors.black,
                        barcode: pw.Barcode.qrCode(),
                        width: 80,
                        height: 80,
                        data: data.toQrPayload(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }


  static pw.Widget _divider() => pw.Divider(
    color: PdfColors.black,
    height: 5,
    indent: 0,
    endIndent: 0,
  );

  /// ✅ Option B: Print/Preview (No save, No open_filex)
  static Future<void> previewAndPrint(InvC15LabelData data) async {
    await Printing.layoutPdf(
      onLayout: (format) async => createInvC15Pdf(data),
    );
  }
}
