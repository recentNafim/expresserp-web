//
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/foundation.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
//
// import '../models/inv_c15_label_data.dart';
//
// class InvC15PdfService {
//   static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
//     final pdf = pw.Document();
//
//     debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");
//
//     const double qrSize = 80; // ✅ QR height/width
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
//         build: (pw.Context context) {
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
//                 // ===== Left info box (height = qrSize) =====
//                 pw.Expanded(
//                   child: pw.Container(
//                     height: qrSize, // ✅ same as QR height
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
//                       mainAxisAlignment:
//                       pw.MainAxisAlignment.spaceBetween, // ✅ fit inside fixed height
//                       children: [
//                         pw.Text(
//                           "${_safe(data.itemCode)} - ${_safe(data.itemName)}",
//                           style: pw.TextStyle(
//                             fontSize: 7,
//                             fontWeight: pw.FontWeight.bold,
//                             color: PdfColors.black,
//                           ),
//                           maxLines: 2,
//                         ),
//                         _kv("Price", data.perUnitPrice),
//                         _kv("UOM", data.uom),
//                         _kv("Weight", data.weight),
//                         _kv("FOB", data.fob),
//                         _kv("CVM/Dim", data.dimension),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 pw.SizedBox(width: 7),
//
//                 // ===== QR (fixed height = qrSize) =====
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
//     log("INV-C15 createInvC15Pdf() => ${bytes.length} bytes");
//     return bytes;
//   }
//
//   static String _safe(String v) {
//     final s = v.trim();
//     return s.isEmpty ? "-" : s;
//   }
//
//   static String _fileSafe(String v) {
//     // filename safe: keep it simple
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
//           width: 30,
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
//   /// ✅ Fix-1: bytes আগে generate + try/catch + detailed logs
//   /// - যদি layoutPdf এ ঢুকার আগেই exception হয়, log এ ধরা পড়বে
//   /// - যদি print UI না আসে, fallback হিসেবে sharePdf খুলবে
//   static Future<void> previewAndPrint(InvC15LabelData data) async {
//     final fileName = "INV-C15-${_fileSafe(data.itemCode)}.pdf";
//
//     try {
//       log("INV-C15 PRINT: start => itemCode=${data.itemCode}");
//       final bytes = await createInvC15Pdf(data);
//       log("INV-C15 PRINT: bytes ready => ${bytes.length}");
//
//       await Printing.layoutPdf(
//         name: fileName,
//         onLayout: (PdfPageFormat format) async {
//           log(
//             "INV-C15 PRINT: onLayout format => ${format.width} x ${format.height}",
//           );
//           return bytes;
//         },
//       );
//
//       log("INV-C15 PRINT: layoutPdf finished");
//     } catch (e, st) {
//       log("INV-C15 PRINT ERROR => $e", stackTrace: st);
//       debugPrint("INV-C15 PRINT ERROR => $e");
//
//       // ✅ fallback: at least share/download dialog open হবে
//       try {
//         final bytes = await createInvC15Pdf(data);
//         await Printing.sharePdf(bytes: bytes, filename: fileName);
//         log("INV-C15 PRINT: fallback sharePdf opened");
//       } catch (e2, st2) {
//         log("INV-C15 SHARE fallback failed => $e2", stackTrace: st2);
//       }
//     }
//   }
// }
//
//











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
    height: 5.6 * PdfPageFormat.cm,
    width: 10.41 * PdfPageFormat.cm,
    marginBottom: 0.05 * PdfPageFormat.cm,
    marginLeft: 0.05 * PdfPageFormat.cm,
    marginRight: 0.05 * PdfPageFormat.cm,
    marginTop: 0.05 * PdfPageFormat.cm,
  );

  static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
    final pdf = pw.Document();

    debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");

    const double qrSize = 80;

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: _pageFormat,
        build: (pw.Context context) {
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
                // ===== Left info box =====
                pw.Expanded(
                  child: pw.Container(
                    height: qrSize,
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
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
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

                // ===== QR =====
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
    log("INV-C15 createInvC15Pdf() => ${bytes.length} bytes");
    return bytes;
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

  /// ✅ OpmC26 er same print settings
  static Future<void> previewAndPrint(InvC15LabelData data) async {
    final fileName = "INV-C15-${_fileSafe(data.itemCode)}.pdf";

    try {
      log("INV-C15 PRINT: start => itemCode=${data.itemCode}");
      final bytes = await createInvC15Pdf(data);
      log("INV-C15 PRINT: bytes ready => ${bytes.length}");

      await Printing.layoutPdf(
        name: fileName,
        format: _pageFormat,
        dynamicLayout: false,
        usePrinterSettings: false,
        forceCustomPrintPaper: true,
        onLayout: (_) async => bytes,
      );

      log("INV-C15 PRINT: layoutPdf finished");
    } catch (e, st) {
      log("INV-C15 PRINT ERROR => $e", stackTrace: st);
      debugPrint("INV-C15 PRINT ERROR => $e");

      try {
        final bytes = await createInvC15Pdf(data);
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        log("INV-C15 PRINT: fallback sharePdf opened");
      } catch (e2, st2) {
        log("INV-C15 SHARE fallback failed => $e2", stackTrace: st2);
      }
    }
  }
}





