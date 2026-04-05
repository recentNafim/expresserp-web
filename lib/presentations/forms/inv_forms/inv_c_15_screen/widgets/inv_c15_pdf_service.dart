

import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/inv_c15_label_data.dart';

class InvC15PdfService {
  /// ✅ OpmC26PdfService er same page size
  static PdfPageFormat get _pageFormat => PdfPageFormat.standard.copyWith(
    height: 2 * PdfPageFormat.inch,//5.6 * PdfPageFormat.cm,
    width: 4 * PdfPageFormat.inch,//10.41 * PdfPageFormat.cm,
    marginBottom: 0.05 * PdfPageFormat.cm,
    marginLeft: 0.05 * PdfPageFormat.cm,
    marginRight: 0.05 * PdfPageFormat.cm,
    marginTop: 0.05 * PdfPageFormat.cm,
  );






  static String? _buildWeightForPdf(String? rawWeight) {
    if (_isBlank(rawWeight)) return null;

    final grams = _weightToGram(rawWeight!);
    if (grams == null) return _normalize(rawWeight);

    final pounds = grams / 453.59237;

    final gramText = _formatWeightNumber(grams, isGram: true);
    final lbText = _formatWeightNumber(pounds, isGram: false);

    // no extra spaces -> one row te fit korar chance beshi
    return "${gramText}GM/${lbText}lb";
  }

  static String _formatWeightNumber(num value, {required bool isGram}) {
    if (isGram) {
      if (value == value.roundToDouble()) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(1).replaceFirst(RegExp(r'\.?0+$'), '');
    }

    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }



  static String? _buildCbmForPdf(String? rawCvm) {
    if (_isBlank(rawCvm)) return null;

    final parsed = _parseDimensionWithUnit(rawCvm!);
    if (parsed == null) return _normalize(rawCvm);

    final values = parsed.$1;
    final unit = parsed.$2;

    final cmValues = values.map((e) => _toCm(e, unit)).toList();
    final inchValues = cmValues.map((e) => e / 2.54).toList();

    final cmText = cmValues.map(_formatDimNumber).join('x');
    final inchText = inchValues.map(_formatDimNumber).join('x');

    return "${cmText}CM/\n${inchText}\\\"";
  }

  static (List<double>, String)? _parseDimensionWithUnit(String raw) {
    final cleaned = raw
        .trim()
        .toUpperCase()
        .replaceAll('×', 'X')
        .replaceAll('*', 'X')
        .replaceAll(' ', '');

    String unit = '';

    for (final u in ['INCH', 'IN', 'CM', 'MM', 'FT', 'M']) {
      if (cleaned.endsWith(u)) {
        unit = u;
        break;
      }
    }

    if (unit.isEmpty) return null;

    final dimensionPart = cleaned.substring(0, cleaned.length - unit.length);
    final parts = dimensionPart.split('X');
    if (parts.length != 3) return null;

    final values = parts
        .map((e) => double.tryParse(e.replaceAll(',', '.')))
        .toList();

    if (values.any((e) => e == null)) return null;

    return (values.cast<double>(), unit);
  }

  static double _toCm(double value, String unit) {
    switch (unit) {
      case 'CM':
        return value;
      case 'MM':
        return value / 10;
      case 'M':
        return value * 100;
      case 'IN':
      case 'INCH':
        return value * 2.54;
      case 'FT':
        return value * 30.48;
      default:
        return value;
    }
  }

  static String _formatDimNumber(num value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }



  static double? _weightToGram(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;

    final match = RegExp(
      r'^\s*([0-9]+(?:\.[0-9]+)?)\s*([a-zA-Z]+)?\s*$',
    ).firstMatch(cleaned);

    if (match == null) return null;

    final value = double.tryParse(match.group(1) ?? '');
    if (value == null) return null;

    final unit = (match.group(2) ?? 'GM').trim().toUpperCase();

    switch (unit) {
      case 'GM':
      case 'G':
      case 'GRAM':
      case 'GRAMS':
        return value;

      case 'KG':
      case 'KGS':
      case 'KILOGRAM':
      case 'KILOGRAMS':
        return value * 1000;

      case 'LB':
      case 'LBS':
      case 'POUND':
      case 'POUNDS':
        return value * 453.59237;

      default:
        return null;
    }
  }

  // static String _formatWeightNumber(num value) {
  //   if (value == value.roundToDouble()) {
  //     return value.toInt().toString();
  //   }
  //   return value.toStringAsFixed(3);
  // }




  static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    const double qrSize = 64;
    const double oldQrGap = 80;

    // QR যাতে কখনও কাটে না
    const double qrTop = 16;
    const double qrBottomSafe = 8;
    final double minTableHeight = qrTop + qrSize + qrBottomSafe;

    final allItems = <pw.Widget?>[
      _kvOrEmpty("UOM", data.uom),
      // _kvOrEmpty("Weight", data.weight),
      _kvOrEmpty("Weight", _buildWeightForPdf(data.weight)),
      // _kvOrEmpty("CBM", data.cvm),
      _kvOrEmpty("CBM", _buildCbmForPdf(data.cvm)),
      _kvOrEmpty("Color", data.color),
      _kvOrEmpty("Upper", data.ftUpper),
      _kvOrEmpty("Linning", data.linning),
      _kvOrEmpty("Sole", data.sole),
    ].whereType<pw.Widget>().toList();

    final titleText = _buildTitle(data.itemCode, data.itemName);

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: _pageFormat,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(
              right: 5,
              left: 8,
              top: 6,
              bottom: 3,
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    constraints: pw.BoxConstraints(
                      minHeight: minTableHeight,
                    ),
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
                    child: pw.Stack(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(right: 120),
                          child: pw.Column(
                            mainAxisSize: pw.MainAxisSize.min,
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              if (titleText.isNotEmpty)
                                pw.Text(
                                  titleText,
                                  style: pw.TextStyle(
                                    fontSize: 6.6,
                                    fontWeight: pw.FontWeight.bold,
                                    color: PdfColors.black,
                                  ),
                                  maxLines: 2,
                                ),
                              if (titleText.isNotEmpty) pw.SizedBox(height: 2),
                              if (titleText.isNotEmpty)
                                pw.Container(
                                  height: 0.6,
                                  color: PdfColors.grey700,
                                ),
                              if (titleText.isNotEmpty) pw.SizedBox(height: 2),
                              ..._withSpacing(allItems, 1.5),
                            ],
                          ),
                        ),

                        pw.Positioned(
                          top: qrTop,
                          right: 12,
                          child: pw.Container(
                            height: qrSize,
                            width: qrSize,
                            alignment: pw.Alignment.center,
                            child: pw.BarcodeWidget(
                              color: PdfColors.black,
                              barcode: pw.Barcode.qrCode(),
                              width: qrSize,
                              height: qrSize,
                              data: data.toQrPayload(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.SizedBox(width: oldQrGap),
              ],
            ),
          );
        },
      ),
    );

    final bytes = await pdf.save();
    log("INV-C15 createInvC15Pdf() => ${bytes.length} bytes");
    return bytes;
  }






  static String _normalize(String v) {
    return v.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool _isBlank(String? v) {
    return v == null || _normalize(v).isEmpty;
  }

  static String _buildTitle(String itemCode, String itemName) {
    final code = _normalize(itemCode);
    final name = _normalize(itemName);

    if (code.isNotEmpty && name.isNotEmpty) {
      return "$code - $name";
    }
    if (code.isNotEmpty) return code;
    if (name.isNotEmpty) return name;
    return "";
  }

  static List<pw.Widget> _withSpacing(List<pw.Widget> items, double gap) {
    final result = <pw.Widget>[];
    for (int i = 0; i < items.length; i++) {
      result.add(items[i]);
      if (i != items.length - 1) {
        result.add(pw.SizedBox(height: gap));
      }
    }
    return result;
  }

  static String _fileSafe(String v) {
    final s = v.trim();
    if (s.isEmpty) return "NA";
    return s.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), "_");
  }

  static pw.Widget? _kvOrEmpty(String k, String? v) {
    if (_isBlank(v)) return null;

    final value = _normalize(v!);

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 24,
          child: pw.Text(
            "$k:",
            style: const pw.TextStyle(fontSize: 5.4),
            maxLines: 1,
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 5.4),
            maxLines: 2,
          ),
        ),
      ],
    );
  }



  static Future<void> previewAndPrint(InvC15LabelData data) async {
    final fileName = "INV-C15-${_fileSafe(data.itemCode)}.pdf";

    try {
      log("INV-C15 PRINT: start => itemCode=${data.itemCode}");
      final bytes = await createInvC15Pdf(data);
      log("INV-C15 PRINT: bytes ready => ${bytes.length}");

      await Printing.layoutPdf(
        name: fileName,
        dynamicLayout: true,
        usePrinterSettings: true,
        forceCustomPrintPaper: false,
        onLayout: (format) async => bytes,
      );

      log("INV-C15 PRINT: layoutPdf finished");
    } catch (e, st) {
      log("INV-C15 PRINT ERROR => $e", stackTrace: st);
      debugPrint("INV-C15 PRINT ERROR => $e");
      rethrow;
    }
  }



}