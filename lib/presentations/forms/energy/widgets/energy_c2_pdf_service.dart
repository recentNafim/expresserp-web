import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class EnergyC2LabelData {
  final String machineName;
  final String machineNo;
  final String type;
  final String capacity;
  final String unit;
  final String isApiEnabled;
  final String apiUrl;
  final String entryBy;
  final String printDate;

  const EnergyC2LabelData({
    required this.machineName,
    required this.machineNo,
    required this.type,
    required this.capacity,
    required this.unit,
    required this.isApiEnabled,
    required this.apiUrl,
    required this.entryBy,
    required this.printDate,
  });

  Map<String, dynamic> toJson() => {
    "machineName": machineName,
    "machineNo": machineNo,
    "type": type,
    "capacity": capacity,
    "unit": unit,
    "isApiEnabled": isApiEnabled,
    "apiUrl": apiUrl,
    "entryBy": entryBy,
    "printDate": printDate,
  };

  String toQrPayload() {
    return [
      _qrSafe(machineNo),
      _qrSafe(machineName),
      _qrSafe(type),
      _qrSafe(capacity),
      _qrSafe(unit),
      _qrSafe(isApiEnabled),
      _qrSafe(entryBy),
      _qrSafe(printDate),
    ].join('|');
  }

  static String _qrSafe(String v) => v.trim().replaceAll('|', '/');
}

class EnergyC2PdfService {
  /// same label size
  static PdfPageFormat get _pageFormat => PdfPageFormat.standard.copyWith(
    height: 5.6 * PdfPageFormat.cm,
    width: 10.41 * PdfPageFormat.cm,
    marginBottom: 0.05 * PdfPageFormat.cm,
    marginLeft: 0.05 * PdfPageFormat.cm,
    marginRight: 0.05 * PdfPageFormat.cm,
    marginTop: 0.05 * PdfPageFormat.cm,
  );

  static Future<Uint8List> createEnergyC2Pdf(EnergyC2LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ ENERGY-C2 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    const double qrSize = 80;

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: _pageFormat,
        build: (_) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(
              right: 9,
              left: 9,
              top: 7,
              bottom: 3,
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 4,
                    ),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(
                        color: PdfColors.black,
                        width: 1,
                      ),
                      color: PdfColors.white,
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        pw.Text(
                          "${_safe(data.machineNo)} - ${_safe(data.machineName)}",
                          style: pw.TextStyle(
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 2,
                        ),
                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                        ),
                        _kv("Type", data.type),
                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                        ),
                        _kv("Capacity", "${_safe(data.capacity)} ${_safe(data.unit)}"),
                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                        ),
                        _kv("API", data.isApiEnabled),
                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                        ),
                        _kv("URL", data.apiUrl),
                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                        ),
                        _kv("Entry By", data.entryBy),
                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                        ),
                        _kv("Date", data.printDate),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 7),
                pw.Container(
                  width: qrSize,
                  height: qrSize,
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
    log("ENERGY-C2 createEnergyC2Pdf() => ${bytes.length} bytes");
    return bytes;
  }

  static Future<void> previewAndPrint(EnergyC2LabelData data) async {
    final fileName = "ENERGY-C2-${_fileSafe(data.machineNo)}.pdf";

    try {
      log("ENERGY-C2 PRINT: start => machineNo=${data.machineNo}");
      final bytes = await createEnergyC2Pdf(data);
      log("ENERGY-C2 PRINT: bytes ready => ${bytes.length}");

      await Printing.layoutPdf(
        name: fileName,
        format: _pageFormat,
        dynamicLayout: false,
        usePrinterSettings: false,
        forceCustomPrintPaper: true,
        onLayout: (_) async => bytes,
      );

      log("ENERGY-C2 PRINT: layoutPdf finished");
    } catch (e, st) {
      log("ENERGY-C2 PRINT ERROR => $e", stackTrace: st);

      try {
        final bytes = await createEnergyC2Pdf(data);
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        log("ENERGY-C2 PRINT: fallback sharePdf opened");
      } catch (e2, st2) {
        log("ENERGY-C2 SHARE fallback failed => $e2", stackTrace: st2);
      }
    }
  }

  static String _safe(String v) {
    final s = v.trim().replaceAll(RegExp(r'\s+'), ' ');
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
          width: 38,
          child: pw.Text(
            "$k:",
            style: pw.TextStyle(
              fontSize: 6.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(
              fontSize: 6.5,
              color: PdfColors.black,
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}