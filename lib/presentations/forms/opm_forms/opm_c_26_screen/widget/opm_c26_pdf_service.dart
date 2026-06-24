//
//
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
//   /// Printer paper size: 75mm x 100mm
//   /// Portrait setup:
//   /// Width  = 75mm
//   /// Height = 100mm
//   static PdfPageFormat get _pageFormat => PdfPageFormat.standard.copyWith(
//     width: 7.5 * PdfPageFormat.cm,
//     height: 10.0 * PdfPageFormat.cm,
//     marginBottom: 0.05 * PdfPageFormat.cm,
//     marginLeft: 0.05 * PdfPageFormat.cm,
//     marginRight: 0.05 * PdfPageFormat.cm,
//     marginTop: 0.05 * PdfPageFormat.cm,
//   );
//
//   static Future<Uint8List> createOpmC26Pdf(OpmC26LabelData data) async {
//     final pdf = pw.Document();
//
//     debugPrint("++++++++++ OPM-C26 PDF DATA ++++++ ${data.toJson()} ++++++++++");
//
//     const double qrSize = 80;
//
//     pdf.addPage(
//       pw.Page(
//         orientation: pw.PageOrientation.portrait,
//         pageFormat: _pageFormat,
//         build: (_) {
//           return pw.Container(
//             padding: const pw.EdgeInsets.only(
//               right: 9,
//               left: 9,
//               top: 7,
//               bottom: 3,
//             ),
//             child: pw.Row(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.Expanded(
//                   child: pw.Container(
//                     padding: const pw.EdgeInsets.symmetric(
//                       horizontal: 5,
//                       vertical: 4,
//                     ),
//                     decoration: pw.BoxDecoration(
//                       border: pw.Border.all(
//                         color: PdfColors.black,
//                         width: 1,
//                       ),
//                       color: PdfColors.white,
//                     ),
//                     child: pw.Column(
//                       crossAxisAlignment: pw.CrossAxisAlignment.start,
//                       mainAxisSize: pw.MainAxisSize.min,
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
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("SKU", data.itemCode),
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("Wt", data.weight),
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("Dim", data.dimension),
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("Qty", "${_safe(data.qty)} ${_safe(data.uom)}"),
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("Pack", data.packaging),
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("Retailer", data.retailer),
//                         pw.Divider(
//                           color: PdfColors.black,
//                           height: 4,
//                           indent: 0,
//                           endIndent: 0,
//                         ),
//                         _kv("Date", data.receivedDate),
//                       ],
//                     ),
//                   ),
//                 ),
//                 pw.SizedBox(width: 7),
//                 pw.Container(
//                   width: qrSize,
//                   height: qrSize,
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
//   static Future<void> previewAndPrint(OpmC26LabelData data) async {
//     final fileName = "OPM-C26-${_fileSafe(data.itemCode)}.pdf";
//
//     try {
//       log("OPM-C26 PRINT: start => sku=${data.itemCode}");
//
//       final bytes = await createOpmC26Pdf(data);
//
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
//
//         await Printing.sharePdf(
//           bytes: bytes,
//           filename: fileName,
//         );
//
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
//
//     if (s.isEmpty) return "NA";
//
//     return s.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), "_");
//   }
//
//   static pw.Widget _kv(String k, String v) {
//     final value = _safe(v);
//
//     return pw.Row(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         pw.SizedBox(
//           width: 38,
//           child: pw.Text(
//             "$k:",
//             style: pw.TextStyle(
//               fontSize: 6.5,
//               fontWeight: pw.FontWeight.bold,
//               color: PdfColors.black,
//             ),
//           ),
//         ),
//         pw.Expanded(
//           child: pw.Text(
//             value,
//             style: const pw.TextStyle(
//               fontSize: 6.5,
//               color: PdfColors.black,
//             ),
//             maxLines: 1,
//           ),
//         ),
//       ],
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
  /// Printer paper size: 75mm x 100mm
  /// Portrait setup:
  /// Width  = 75mm
  /// Height = 100mm
  static PdfPageFormat get _pageFormat => PdfPageFormat.standard.copyWith(
    width: 7.5 * PdfPageFormat.cm,
    height: 10.0 * PdfPageFormat.cm,
    marginBottom: 0.05 * PdfPageFormat.cm,
    marginLeft: 0.05 * PdfPageFormat.cm,
    marginRight: 0.05 * PdfPageFormat.cm,
    marginTop: 0.05 * PdfPageFormat.cm,
  );

  static Future<Uint8List> createOpmC26Pdf(OpmC26LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ OPM-C26 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    /// QR size same as sample QR page
    const double qrSize = 60;

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.portrait,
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
                          "${_safe(data.detailId)} - ${_safe(data.itemName)}",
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
                          indent: 0,
                          endIndent: 0,
                        ),

                        _kv("SKU", data.itemCode),

                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                          indent: 0,
                          endIndent: 0,
                        ),

                        /// Qty and Weight same row
                        pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Expanded(
                              child: _kvSmall(
                                "Qty",
                                "${_safe(data.qty)} ${_safe(data.uom)}",
                              ),
                            ),
                            pw.SizedBox(width: 5),
                            pw.Expanded(
                              child: _kvSmall(
                                "Wt",
                                data.weight,
                              ),
                            ),
                          ],
                        ),

                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                          indent: 0,
                          endIndent: 0,
                        ),

                        _kv("Dim", data.dimension),

                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                          indent: 0,
                          endIndent: 0,
                        ),

                        _kv("Pack", data.packaging),

                        pw.Divider(
                          color: PdfColors.black,
                          height: 4,
                          indent: 0,
                          endIndent: 0,
                        ),

                        _kv("Retailer", data.retailer),

                        /// Date removed from visible PDF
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

        await Printing.sharePdf(
          bytes: bytes,
          filename: fileName,
        );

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

  static pw.Widget _kvSmall(String k, String v) {
    final value = _safe(v);

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 22,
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