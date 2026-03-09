// import 'dart:convert';
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/foundation.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
//
// class OpmC26LabelData {
//   final String itemCode;
//   final String itemName;
//
//   final String retailer;
//   final String receivedDate;
//
//   final String qty;
//   final String uom;
//
//   final String weight;
//   final String dimension;
//
//   final String packaging;
//   final String headerId;
//   final String detailId;
//
//   const OpmC26LabelData({
//     required this.itemCode,
//     required this.itemName,
//     required this.retailer,
//     required this.receivedDate,
//     required this.qty,
//     required this.uom,
//     required this.weight,
//     required this.dimension,
//     required this.packaging,
//     required this.headerId,
//     required this.detailId,
//   });
//
//   Map<String, dynamic> toJson() => {
//     "itemCode": itemCode,
//     "itemName": itemName,
//     "retailer": retailer,
//     "receivedDate": receivedDate,
//     "qty": qty,
//     "uom": uom,
//     "weight": weight,
//     "dimension": dimension,
//     "packaging": packaging,
//     "headerId": headerId,
//     "detailId": detailId,
//   };
//
//   /// QR data (compact JSON)
//   String toQrPayload() {
//     return jsonEncode({
//       "hdr": headerId,
//       "dtl": detailId,
//       "sku": itemCode,
//       "qty": qty,
//       "uom": uom,
//       "ret": retailer,
//       "dt": receivedDate,
//     });
//     // চাইলে pipe-format:
//     // return "$headerId|$detailId|$itemCode|$qty|$uom";
//   }
// }
//
// class OpmC26PdfService {
//   static Future<Uint8List> createOpmC26Pdf(OpmC26LabelData data) async {
//     final pdf = pw.Document();
//     debugPrint("++++++++++ OPM-C26 PDF DATA ++++++ ${data.toJson()} ++++++++++");
//
//     const double qrSize = 80;
//
//     pdf.addPage(
//       pw.Page(
//         orientation: pw.PageOrientation.landscape,
//         pageFormat: PdfPageFormat.standard.copyWith(
//           height: 5.6 * PdfPageFormat.cm,
//           width: 10.41 * PdfPageFormat.cm,
//           marginBottom: 0.05 * PdfPageFormat.cm,
//           marginLeft: 0.05 * PdfPageFormat.cm,
//           marginRight: 0.05 * PdfPageFormat.cm,
//           marginTop: 0.05 * PdfPageFormat.cm,
//         ),
//         build: (_) {
//           return pw.Container(
//             padding: const pw.EdgeInsets.only(
//               right: 9,
//               left: 9,
//               top: 3,
//               bottom: 3,
//             ),
//             child: pw.Row(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.Expanded(
//                   child: pw.Container(
//                     height: qrSize,
//                     padding: const pw.EdgeInsets.symmetric(
//                       horizontal: 5,
//                       vertical: 4,
//                     ),
//                     decoration: pw.BoxDecoration(
//                       border: pw.Border.all(color: PdfColors.black, width: 1),
//                       color: PdfColors.white,
//                     ),
//                     child: pw.Column(
//                       crossAxisAlignment: pw.CrossAxisAlignment.start,
//                       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                       children: [
//                         pw.Text(
//                           "${_safe(data.detailId)} - ${_safe(data.itemName)}",
//                           style: pw.TextStyle(
//                             fontSize: 7,
//                             fontWeight: pw.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                           maxLines: 2,
//                         ),
//
//                         _kv("Weight", data.weight),
//                         _kv("Dim", data.dimension),
//                         _kv("Qty", "${data.qty} ${data.uom}"),
//                         _kv("Pack", data.packaging),
//                         _kv("Retailer", data.retailer),
//                         _kv("Date", data.receivedDate),
//
//                       ],
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: 7),
//                 pw.Container(
//                   height: qrSize,
//                   width: qrSize,
//                   alignment: pw.Alignment.topCenter,
//                   child: pw.BarcodeWidget(
//                     color: PdfColors.black,
//                     barcode: pw.Barcode.qrCode(),
//                     width: qrSize,
//                     height: qrSize,
//                     data: data.toQrPayload(),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//
//     final bytes = await pdf.save();
//     log("OPM-C26 createOpmC26Pdf() => ${bytes.length} bytes");
//     return bytes;
//   }
//
//   static String _safe(String v) {
//     final s = v.trim();
//     return s.isEmpty ? "-" : s;
//   }
//
//   static String _fileSafe(String v) {
//     final s = v.trim();
//     if (s.isEmpty) return "NA";
//     return s.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), "_");
//   }
//
//   static pw.Widget _kv(String k, String v) {
//     final value = _safe(v);
//     return pw.Row(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         pw.SizedBox(
//           width: 32,
//           child: pw.Text(
//             "$k:",
//             style: const pw.TextStyle(fontSize: 6.5),
//           ),
//         ),
//         pw.Expanded(
//           child: pw.Text(
//             value,
//             style: const pw.TextStyle(fontSize: 6.5),
//             maxLines: 1,
//           ),
//         ),
//       ],
//     );
//   }
//
//   static Future<void> previewAndPrint(OpmC26LabelData data) async {
//     final fileName = "OPM-C26-${_fileSafe(data.itemCode)}.pdf";
//
//     try {
//       log("OPM-C26 PRINT: start => sku=${data.itemCode}");
//       final bytes = await createOpmC26Pdf(data);
//       log("OPM-C26 PRINT: bytes ready => ${bytes.length}");
//
//       await Printing.layoutPdf(
//         name: fileName,
//         onLayout: (_) async => bytes,
//       );
//
//       log("OPM-C26 PRINT: layoutPdf finished");
//     } catch (e, st) {
//       log("OPM-C26 PRINT ERROR => $e", stackTrace: st);
//
//       // fallback share dialog
//       try {
//         final bytes = await createOpmC26Pdf(data);
//         await Printing.sharePdf(bytes: bytes, filename: fileName);
//         log("OPM-C26 PRINT: fallback sharePdf opened");
//       } catch (e2, st2) {
//         log("OPM-C26 SHARE fallback failed => $e2", stackTrace: st2);
//       }
//     }
//   }
// }



















// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/foundation.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
//
// class OpmC26LabelData {
//   final String itemCode;
//   final String itemName;
//   final String retailer;
//   final String receivedDate;
//   final String qty;
//   final String uom;
//   final String weight;
//   final String dimension;
//   final String packaging;
//   final String headerId;
//   final String detailId;
//
//   const OpmC26LabelData({
//     required this.itemCode,
//     required this.itemName,
//     required this.retailer,
//     required this.receivedDate,
//     required this.qty,
//     required this.uom,
//     required this.weight,
//     required this.dimension,
//     required this.packaging,
//     required this.headerId,
//     required this.detailId,
//   });
//
//   Map<String, dynamic> toJson() => {
//     "itemCode": itemCode,
//     "itemName": itemName,
//     "retailer": retailer,
//     "receivedDate": receivedDate,
//     "qty": qty,
//     "uom": uom,
//     "weight": weight,
//     "dimension": dimension,
//     "packaging": packaging,
//     "headerId": headerId,
//     "detailId": detailId,
//   };
//
//   /// Zebra label-এর জন্য compact payload.
//   /// JSON এর চেয়ে ছোট payload => QR density কম => scan better.
//   String toQrPayload() {
//     return [
//       _qrSafe(headerId),
//       _qrSafe(detailId),
//       _qrSafe(itemCode),
//       _qrSafe(qty),
//       _qrSafe(uom),
//       _qrSafe(retailer),
//       _qrSafe(receivedDate),
//     ].join('|');
//   }
//
//   static String _qrSafe(String v) => v.trim().replaceAll('|', '/');
// }
//
// class OpmC26PdfService {
//   /// =========================
//   /// ZEBRA LABEL SIZE
//   /// =========================
//   ///
//   /// ZT411 max print width = 104 mm
//   /// তাই exact 104.0mm রাখা হয়েছে
//   ///
//   /// যদি তোমার actual sticker size অন্যরকম হয়
//   /// শুধু নিচের দুইটা value change করলেই হবে.
//   static const double _labelWidthMm = 104.0;
//   static const double _labelHeightMm = 56.0;
//
//   /// Content safe area padding
//   static const double _outerPaddingMm = 1.2;
//   static const double _innerPaddingMm = 1.0;
//   static const double _gapMm = 2.0;
//   static const double _qrSizeMm = 23.0;
//
//   static PdfPageFormat get _pageFormat => PdfPageFormat(
//     _labelWidthMm * PdfPageFormat.mm,
//     _labelHeightMm * PdfPageFormat.mm,
//     marginAll: 0,
//   );
//
//   static Future<Uint8List> createOpmC26Pdf(OpmC26LabelData data) async {
//     final pdf = pw.Document();
//     debugPrint("++++++++++ OPM-C26 PDF DATA ++++++ ${data.toJson()} ++++++++++");
//
//     final qrSize = _qrSizeMm * PdfPageFormat.mm;
//     final outerPad = _outerPaddingMm * PdfPageFormat.mm;
//     final innerPad = _innerPaddingMm * PdfPageFormat.mm;
//     final gap = _gapMm * PdfPageFormat.mm;
//
//     pdf.addPage(
//       pw.Page(
//         pageFormat: _pageFormat,
//         margin: pw.EdgeInsets.zero,
//
//         build: (_) {
//           return pw.Container(
//             width: double.infinity,
//             height: double.infinity,
//             color: PdfColors.white,
//             padding: pw.EdgeInsets.all(outerPad),
//             child: pw.Row(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.Expanded(
//                   child: pw.Container(
//                     padding: pw.EdgeInsets.all(innerPad),
//                     decoration: pw.BoxDecoration(
//                       color: PdfColors.white,
//                       border: pw.Border.all(
//                         color: PdfColors.black,
//                         width: 0.8,
//                       ),
//                     ),
//                     child: pw.Column(
//                       crossAxisAlignment: pw.CrossAxisAlignment.start,
//                       mainAxisSize: pw.MainAxisSize.min,
//                       children: [
//                         pw.Text(
//                           _joinTitle(_safe(data.detailId), _safe(data.itemName)),
//                           style: pw.TextStyle(
//                             fontSize: 8.2,
//                             fontWeight: pw.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                           maxLines: 2,
//                         ),
//                         pw.SizedBox(height: 1.2 * PdfPageFormat.mm),
//                         _kv("SKU", data.itemCode, keyWidthMm: 11),
//                         _kv("Wt", data.weight, keyWidthMm: 11),
//                         _kv("Dim", data.dimension, keyWidthMm: 11),
//                         _kv("Qty", "${_safe(data.qty)} ${_safe(data.uom)}",
//                             keyWidthMm: 11),
//                         _kv("Pack", data.packaging, keyWidthMm: 11),
//                         _kv("Ret", data.retailer, keyWidthMm: 11),
//                         _kv("Date", data.receivedDate, keyWidthMm: 11),
//                       ],
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: gap),
//                 pw.Container(
//                   width: qrSize,
//                   height: qrSize,
//                   padding: pw.EdgeInsets.all(0.8 * PdfPageFormat.mm),
//                   decoration: pw.BoxDecoration(
//                     color: PdfColors.white,
//                     border: pw.Border.all(
//                       color: PdfColors.black,
//                       width: 0.8,
//                     ),
//                   ),
//                   child: pw.Center(
//                     child: pw.BarcodeWidget(
//                       barcode: pw.Barcode.qrCode(),
//                       data: data.toQrPayload(),
//                       width: qrSize,
//                       height: qrSize,
//                       color: PdfColors.black,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//
//       ),
//     );
//
//     final bytes = await pdf.save();
//     log("OPM-C26 createOpmC26Pdf() => ${bytes.length} bytes");
//     return bytes;
//   }
//
//   static Future<void> previewAndPrint(OpmC26LabelData data) async {
//     final fileName = "OPM-C26-${_fileSafe(data.itemCode)}.pdf";
//
//     try {
//       log("OPM-C26 PRINT: start => sku=${data.itemCode}");
//       final bytes = await createOpmC26Pdf(data);
//       log("OPM-C26 PRINT: bytes ready => ${bytes.length}");
//
//       await Printing.layoutPdf(
//         name: fileName,
//         format: _pageFormat,
//         dynamicLayout: false,
//         usePrinterSettings: false,
//         forceCustomPrintPaper: true,
//         onLayout: (_) async => bytes,
//       );
//
//       log("OPM-C26 PRINT: layoutPdf finished");
//     } catch (e, st) {
//       log("OPM-C26 PRINT ERROR => $e", stackTrace: st);
//
//       try {
//         final bytes = await createOpmC26Pdf(data);
//         await Printing.sharePdf(bytes: bytes, filename: fileName);
//         log("OPM-C26 PRINT: fallback sharePdf opened");
//       } catch (e2, st2) {
//         log("OPM-C26 SHARE fallback failed => $e2", stackTrace: st2);
//       }
//     }
//   }
//
//   static String _safe(String v) {
//     final s = v.trim().replaceAll(RegExp(r'\s+'), ' ');
//     return s.isEmpty ? "-" : s;
//   }
//
//   static String _fileSafe(String v) {
//     final s = v.trim();
//     if (s.isEmpty) return "NA";
//     return s.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), "_");
//   }
//
//   static String _joinTitle(String a, String b) {
//     if (a == "-" && b == "-") return "-";
//     if (a == "-") return b;
//     if (b == "-") return a;
//     return "$a - $b";
//   }
//
//   static pw.Widget _kv(
//       String k,
//       String v, {
//         double keyWidthMm = 12,
//       }) {
//     final value = _safe(v);
//
//     return pw.Padding(
//       padding: pw.EdgeInsets.only(bottom: 0.45 * PdfPageFormat.mm),
//       child: pw.Row(
//         crossAxisAlignment: pw.CrossAxisAlignment.start,
//         children: [
//           pw.SizedBox(
//             width: keyWidthMm * PdfPageFormat.mm,
//             child: pw.Text(
//               "$k:",
//               style: pw.TextStyle(
//                 fontSize: 6.8,
//                 fontWeight: pw.FontWeight.bold,
//                 color: PdfColors.black,
//               ),
//             ),
//           ),
//           pw.Expanded(
//             child: pw.Text(
//               value,
//               style: const pw.TextStyle(
//                 fontSize: 6.8,
//                 color: PdfColors.black,
//               ),
//               maxLines: 1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }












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

  /// Compact QR payload for Zebra label
  String toQrPayload() {
    return [
      _qrSafe(headerId),
      _qrSafe(detailId),
      _qrSafe(itemCode),
      _qrSafe(qty),
      _qrSafe(uom),
      _qrSafe(retailer),
      _qrSafe(receivedDate),
    ].join('|');
  }

  static String _qrSafe(String v) => v.trim().replaceAll('|', '/');
}

class OpmC26PdfService {
  /// Exact label size: 4 inch x 2 inch
  static const double _labelWidthInch = 4.0;
  static const double _labelHeightInch = 2.0;

  /// Layout tuning
  static const double _outerPaddingMm = 1.0;
  static const double _innerPaddingMm = 0.8;
  static const double _gapMm = 1.5;
  static const double _qrSizeMm = 21.0;

  static PdfPageFormat get _pageFormat => PdfPageFormat(
    _labelWidthInch * PdfPageFormat.inch,
    _labelHeightInch * PdfPageFormat.inch,
    marginAll: 0,
  );

  static Future<Uint8List> createOpmC26Pdf(OpmC26LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ OPM-C26 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    final outerPad = _outerPaddingMm * PdfPageFormat.mm;
    final innerPad = _innerPaddingMm * PdfPageFormat.mm;
    final gap = _gapMm * PdfPageFormat.mm;
    final qrSize = _qrSizeMm * PdfPageFormat.mm;

    pdf.addPage(
      pw.Page(
        pageFormat: _pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (_) {
          return pw.Container(
            color: PdfColors.white,
            padding: pw.EdgeInsets.all(outerPad),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: pw.EdgeInsets.all(innerPad),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      border: pw.Border.all(
                        color: PdfColors.black,
                        width: 0.8,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        pw.Text(
                          _joinTitle(_safe(data.detailId), _safe(data.itemName)),
                          style: pw.TextStyle(
                            fontSize: 7.6,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 2,
                        ),
                        pw.SizedBox(height: 0.8 * PdfPageFormat.mm),
                        _kv("SKU", data.itemCode, keyWidthMm: 10),
                        _kv("Wt", data.weight, keyWidthMm: 10),
                        _kv("Dim", data.dimension, keyWidthMm: 10),
                        _kv(
                          "Qty",
                          "${_safe(data.qty)} ${_safe(data.uom)}",
                          keyWidthMm: 10,
                        ),
                        _kv("Pack", data.packaging, keyWidthMm: 10),
                        _kv("Ret", data.retailer, keyWidthMm: 10),
                        _kv("Date", data.receivedDate, keyWidthMm: 10),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: gap),
                pw.Container(
                  width: qrSize,
                  height: qrSize,
                  padding: pw.EdgeInsets.all(0.6 * PdfPageFormat.mm),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    border: pw.Border.all(
                      color: PdfColors.black,
                      width: 0.8,
                    ),
                  ),
                  child: pw.Center(
                    child: pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: data.toQrPayload(),
                      width: qrSize,
                      height: qrSize,
                      color: PdfColors.black,
                    ),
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

  static Future<void> previewAndPrint(OpmC26LabelData data) async {
    final fileName = "OPM-C26-${_fileSafe(data.itemCode)}.pdf";

    try {
      log("OPM-C26 PRINT: start => sku=${data.itemCode}");
      final bytes = await createOpmC26Pdf(data);
      log("OPM-C26 PRINT: bytes ready => ${bytes.length}");

      await Printing.layoutPdf(
        name: fileName,
        format: _pageFormat,
        dynamicLayout: false,
        usePrinterSettings: false,
        forceCustomPrintPaper: true,
        onLayout: (_) async => bytes,
      );

      log("OPM-C26 PRINT: layoutPdf finished");
    } catch (e, st) {
      log("OPM-C26 PRINT ERROR => $e", stackTrace: st);

      try {
        final bytes = await createOpmC26Pdf(data);
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        log("OPM-C26 PRINT: fallback sharePdf opened");
      } catch (e2, st2) {
        log("OPM-C26 SHARE fallback failed => $e2", stackTrace: st2);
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

  static String _joinTitle(String a, String b) {
    if (a == "-" && b == "-") return "-";
    if (a == "-") return b;
    if (b == "-") return a;
    return "$a - $b";
  }

  static pw.Widget _kv(
      String k,
      String v, {
        double keyWidthMm = 10,
      }) {
    final value = _safe(v);

    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: 0.3 * PdfPageFormat.mm),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: keyWidthMm * PdfPageFormat.mm,
            child: pw.Text(
              "$k:",
              style: pw.TextStyle(
                fontSize: 6.2,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(
                fontSize: 6.2,
                color: PdfColors.black,
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}