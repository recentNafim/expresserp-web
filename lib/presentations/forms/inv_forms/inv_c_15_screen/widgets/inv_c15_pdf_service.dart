



import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/inv_c15_label_data.dart';

class InvC15PdfService {
  static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    const double qrSize = 80; // ✅ QR height/width

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,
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
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // ===== Left info box (height = qrSize) =====
                pw.Expanded(
                  child: pw.Container(
                    height: qrSize, // ✅ same as QR height
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 4,
                    ),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black, width: 1),
                      color: PdfColors.white,
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, // ✅ fit inside fixed height
                      children: [
                        pw.Text(
                          "${_safe(data.itemCode)} - ${_safe(data.itemName)}",
                          style: pw.TextStyle(
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 2,
                        ),

                        _kv("Price", data.perUnitPrice),
                        _kv("UOM", data.uom),
                        _kv("Weight", data.weight),
                        _kv("FOB", data.fob),
                        _kv("CVM/Dim", data.dimension),
                      ],
                    ),
                  ),
                ),

                pw.SizedBox(width: 7),

                // ===== QR (fixed height = qrSize) =====
                pw.Container(
                  height: qrSize, // ✅ QR container height
                  width: qrSize,
                  alignment: pw.Alignment.topCenter,
                  child: pw.BarcodeWidget(
                    color: PdfColors.black,
                    barcode: pw.Barcode.qrCode(),
                    width: qrSize,
                    height: qrSize, // ✅ QR height
                    data: data.toQrPayload(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static String _safe(String v) {
    final s = v.trim();
    return s.isEmpty ? "-" : s;
  }

  static pw.Widget _kv(String k, String v) {
    final value = _safe(v);
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 30,
          child: pw.Text(
            "$k:",
            style: const pw.TextStyle(fontSize: 6.5),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 6.5),
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  static Future<void> previewAndPrint(InvC15LabelData data) async {
    await Printing.layoutPdf(
      onLayout: (format) async => createInvC15Pdf(data),
    );
  }
}
