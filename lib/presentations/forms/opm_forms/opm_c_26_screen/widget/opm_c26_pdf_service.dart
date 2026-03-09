import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OpmC26LabelData {
  final String itemCode;
  final String itemName;

  final String retailer;
  final String receivedDate;

  final String qty;
  final String uom;

  final String weight;
  final String dimension;

  final String packaging;
  final String headerId;
  final String detailId;

  const OpmC26LabelData({
    required this.itemCode,
    required this.itemName,
    required this.retailer,
    required this.receivedDate,
    required this.qty,
    required this.uom,
    required this.weight,
    required this.dimension,
    required this.packaging,
    required this.headerId,
    required this.detailId,
  });

  Map<String, dynamic> toJson() => {
    "itemCode": itemCode,
    "itemName": itemName,
    "retailer": retailer,
    "receivedDate": receivedDate,
    "qty": qty,
    "uom": uom,
    "weight": weight,
    "dimension": dimension,
    "packaging": packaging,
    "headerId": headerId,
    "detailId": detailId,
  };

  /// QR data (compact JSON)
  String toQrPayload() {
    return jsonEncode({
      "hdr": headerId,
      "dtl": detailId,
      "sku": itemCode,
      "qty": qty,
      "uom": uom,
      "ret": retailer,
      "dt": receivedDate,
    });
    // চাইলে pipe-format:
    // return "$headerId|$detailId|$itemCode|$qty|$uom";
  }
}

class OpmC26PdfService {
  static Future<Uint8List> createOpmC26Pdf(OpmC26LabelData data) async {
    final pdf = pw.Document();
    debugPrint("++++++++++ OPM-C26 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    const double qrSize = 80;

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
        build: (_) {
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
                pw.Expanded(
                  child: pw.Container(
                    height: qrSize,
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
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          "${_safe(data.detailId)} - ${_safe(data.itemName)}",
                          style: pw.TextStyle(
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 2,
                        ),

                        _kv("Weight", data.weight),
                        _kv("Dim", data.dimension),
                        _kv("Qty", "${data.qty} ${data.uom}"),
                        _kv("Pack", data.packaging),
                        _kv("Retailer", data.retailer),
                        _kv("Date", data.receivedDate),

                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 7),
                pw.Container(
                  height: qrSize,
                  width: qrSize,
                  alignment: pw.Alignment.topCenter,
                  child: pw.BarcodeWidget(
                    color: PdfColors.black,
                    barcode: pw.Barcode.qrCode(),
                    width: qrSize,
                    height: qrSize,
                    data: data.toQrPayload(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final bytes = await pdf.save();
    log("OPM-C26 createOpmC26Pdf() => ${bytes.length} bytes");
    return bytes;
  }

  static String _safe(String v) {
    final s = v.trim();
    return s.isEmpty ? "-" : s;
  }

  static String _fileSafe(String v) {
    final s = v.trim();
    if (s.isEmpty) return "NA";
    return s.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), "_");
  }

  static pw.Widget _kv(String k, String v) {
    final value = _safe(v);
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 32,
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

  static Future<void> previewAndPrint(OpmC26LabelData data) async {
    final fileName = "OPM-C26-${_fileSafe(data.itemCode)}.pdf";

    try {
      log("OPM-C26 PRINT: start => sku=${data.itemCode}");
      final bytes = await createOpmC26Pdf(data);
      log("OPM-C26 PRINT: bytes ready => ${bytes.length}");

      await Printing.layoutPdf(
        name: fileName,
        onLayout: (_) async => bytes,
      );

      log("OPM-C26 PRINT: layoutPdf finished");
    } catch (e, st) {
      log("OPM-C26 PRINT ERROR => $e", stackTrace: st);

      // fallback share dialog
      try {
        final bytes = await createOpmC26Pdf(data);
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        log("OPM-C26 PRINT: fallback sharePdf opened");
      } catch (e2, st2) {
        log("OPM-C26 SHARE fallback failed => $e2", stackTrace: st2);
      }
    }
  }
}