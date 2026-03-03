import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class MoldLabelData {
  final String moldId;        // DB generated id
  final String moldCode;      // Unique mold code/no
  final String moldName;      // Mold name / item name
  final String organization;  // e.g. "101" or "Plant 101"
  final String category;      // Bottle/Cap/Chair...
  final String cavity;        // 4
  final String tonnage;       // 120-180T
  final String location;      // Store/Line/Repair
  final String status;        // Active/In Repair
  final String createdBy;     // user name
  final String createdDate;   // yyyy-mm-dd (string)

  const MoldLabelData({
    required this.moldId,
    required this.moldCode,
    required this.moldName,
    required this.organization,
    required this.category,
    required this.cavity,
    required this.tonnage,
    required this.location,
    required this.status,
    required this.createdBy,
    required this.createdDate,
  });

  Map<String, dynamic> toJson() => {
    "moldId": moldId,
    "moldCode": moldCode,
    "moldName": moldName,
    "organization": organization,
    "category": category,
    "cavity": cavity,
    "tonnage": tonnage,
    "location": location,
    "status": status,
    "createdBy": createdBy,
    "createdDate": createdDate,
  };

  /// ✅ QR payload (compact JSON)
  /// QR scan করলে এই payload দিয়ে তোমার app/ords থেকে details fetch করতে পারবে
  String toQrPayload() {
    return jsonEncode({
      "mid": moldId,      // mold id
      "code": moldCode,   // mold code
      "org": organization,
    });
    // চাইলে full details:
    // return jsonEncode(toJson());
  }
}

class MoldPdfService {
  static Future<Uint8List> createMoldLabelPdf(MoldLabelData data) async {
    final pdf = pw.Document();
    debugPrint("++++++++++ MOLD PDF DATA ++++++ ${data.toJson()} ++++++++++");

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
                          "MOLD: ${_safe(data.moldCode)}",
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 1,
                        ),
                        pw.Text(
                          _safe(data.moldName),
                          style: pw.TextStyle(
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 2,
                        ),
                        _kv("ID", data.moldId),
                        _kv("Org", data.organization),
                        _kv("Cat", data.category),
                        _kv("Cavity", data.cavity),
                        _kv("Tonnage", data.tonnage),
                        _kv("Loc", data.location),
                        _kv("Status", data.status),
                        _kv("By", data.createdBy),
                        _kv("Date", data.createdDate),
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
    log("MOLD createMoldLabelPdf() => ${bytes.length} bytes");
    return bytes;
  }

  static Future<void> previewAndPrint(MoldLabelData data) async {
    final fileName = "MOLD-${_fileSafe(data.moldCode)}-${_fileSafe(data.moldId)}.pdf";

    try {
      log("MOLD PRINT: start => code=${data.moldCode}, id=${data.moldId}");
      final bytes = await createMoldLabelPdf(data);
      log("MOLD PRINT: bytes ready => ${bytes.length}");

      await Printing.layoutPdf(
        name: fileName,
        onLayout: (_) async => bytes,
      );

      log("MOLD PRINT: layoutPdf finished");
    } catch (e, st) {
      log("MOLD PRINT ERROR => $e", stackTrace: st);

      // fallback share dialog
      try {
        final bytes = await createMoldLabelPdf(data);
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        log("MOLD PRINT: fallback sharePdf opened");
      } catch (e2, st2) {
        log("MOLD SHARE fallback failed => $e2", stackTrace: st2);
      }
    }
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
          width: 34,
          child: pw.Text(
            "$k:",
            style: const pw.TextStyle(fontSize: 6.4),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 6.4),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}