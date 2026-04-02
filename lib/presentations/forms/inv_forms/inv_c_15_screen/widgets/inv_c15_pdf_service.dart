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
//   /// ✅ OpmC26PdfService er same page size
//   static PdfPageFormat get _pageFormat => PdfPageFormat.standard.copyWith(
//     height: 5.6 * PdfPageFormat.cm,
//     width: 10.41 * PdfPageFormat.cm,
//     marginBottom: 0.05 * PdfPageFormat.cm,
//     marginLeft: 0.05 * PdfPageFormat.cm,
//     marginRight: 0.05 * PdfPageFormat.cm,
//     marginTop: 0.05 * PdfPageFormat.cm,
//   );
//
//   static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
//     final pdf = pw.Document();
//
//     debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");
//
//     const double qrSize = 74;
//
//     final leftItems = <pw.Widget?>[
//       _kvOrEmpty("Price", data.perUnitPrice),
//       _kvOrEmpty("UOM", data.uom),
//       _kvOrEmpty("Weight", data.weight),
//       _kvOrEmpty("FOB", data.fob),
//       _kvOrEmpty("CBM", data.cvm),
//     ].whereType<pw.Widget>().toList();
//
//     final rightItems = <pw.Widget?>[
//       _kvOrEmpty("Color", data.color),
//       _kvOrEmpty("Upper", data.ftUpper),
//       _kvOrEmpty("Linning", data.linning),
//       _kvOrEmpty("Sole", data.sole),
//     ].whereType<pw.Widget>().toList();
//
//     final titleText = _buildTitle(data.itemCode, data.itemName);
//
//     pdf.addPage(
//       pw.Page(
//         orientation: pw.PageOrientation.landscape,
//         pageFormat: _pageFormat,
//         build: (pw.Context context) {
//           return pw.Container(
//             padding: const pw.EdgeInsets.only(
//               right: 8,
//               left: 8,
//               top: 6,
//               bottom: 3,
//             ),
//             child: pw.Row(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 /// ===== Left info box =====
//                 pw.Expanded(
//                   child: pw.Container(
//                     height: qrSize,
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
//                       children: [
//                         if (titleText.isNotEmpty)
//                           pw.Text(
//                             titleText,
//                             style: pw.TextStyle(
//                               fontSize: 6.6,
//                               fontWeight: pw.FontWeight.bold,
//                               color: PdfColors.black,
//                             ),
//                             maxLines: 2,
//                           ),
//                         if (titleText.isNotEmpty) pw.SizedBox(height: 2),
//                         if (titleText.isNotEmpty)
//                           pw.Container(
//                             height: 0.6,
//                             color: PdfColors.grey700,
//                           ),
//                         if (titleText.isNotEmpty) pw.SizedBox(height: 2),
//
//                         pw.Expanded(
//                           child: pw.Row(
//                             crossAxisAlignment: pw.CrossAxisAlignment.start,
//                             children: [
//                               pw.Expanded(
//                                 child: pw.Column(
//                                   crossAxisAlignment:
//                                   pw.CrossAxisAlignment.start,
//                                   children: _withSpacing(leftItems, 1.5),
//                                 ),
//                               ),
//                               if (leftItems.isNotEmpty && rightItems.isNotEmpty)
//                                 pw.SizedBox(width: 5),
//                               pw.Expanded(
//                                 child: pw.Column(
//                                   crossAxisAlignment:
//                                   pw.CrossAxisAlignment.start,
//                                   children: _withSpacing(rightItems, 1.5),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 pw.SizedBox(width: 6),
//
//                 /// ===== QR =====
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
//   static String _normalize(String v) {
//     return v.trim().replaceAll(RegExp(r'\s+'), ' ');
//   }
//
//   static bool _isBlank(String? v) {
//     return v == null || _normalize(v).isEmpty;
//   }
//
//   static String _buildTitle(String itemCode, String itemName) {
//     final code = _normalize(itemCode);
//     final name = _normalize(itemName);
//
//     if (code.isNotEmpty && name.isNotEmpty) {
//       return "$code - $name";
//     }
//     if (code.isNotEmpty) return code;
//     if (name.isNotEmpty) return name;
//     return "";
//   }
//
//   static List<pw.Widget> _withSpacing(List<pw.Widget> items, double gap) {
//     final result = <pw.Widget>[];
//     for (int i = 0; i < items.length; i++) {
//       result.add(items[i]);
//       if (i != items.length - 1) {
//         result.add(pw.SizedBox(height: gap));
//       }
//     }
//     return result;
//   }
//
//   static String _fileSafe(String v) {
//     final s = v.trim();
//     if (s.isEmpty) return "NA";
//     return s.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), "_");
//   }
//
//   static pw.Widget? _kvOrEmpty(String k, String? v) {
//     if (_isBlank(v)) return null;
//
//     final value = _normalize(v!);
//
//     return pw.Row(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         pw.SizedBox(
//           width: 24,
//           child: pw.Text(
//             "$k:",
//             style: const pw.TextStyle(fontSize: 5.4),
//             maxLines: 1,
//           ),
//         ),
//         pw.Expanded(
//           child: pw.Text(
//             value,
//             style: const pw.TextStyle(fontSize: 5.4),
//             maxLines: 1,
//           ),
//         ),
//       ],
//     );
//   }
//
//   /// ✅ OpmC26 er same print settings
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
//         format: _pageFormat,
//         dynamicLayout: false,
//         usePrinterSettings: false,
//         forceCustomPrintPaper: true,
//         onLayout: (_) async => bytes,
//       );
//
//       log("INV-C15 PRINT: layoutPdf finished");
//     } catch (e, st) {
//       log("INV-C15 PRINT ERROR => $e", stackTrace: st);
//       debugPrint("INV-C15 PRINT ERROR => $e");
//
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





  // static Future<Uint8List> createInvC15Pdf(InvC15LabelData data) async {
  //   final pdf = pw.Document();
  //
  //   debugPrint("++++++++++ INV-C15 PDF DATA ++++++ ${data.toJson()} ++++++++++");
  //
  //   const double qrSize = 64;
  //   const double oldQrGap = 80; // old QR er জায়গা খালি রাখার জন্য
  //
  //   final allItems = <pw.Widget?>[
  //     // _kvOrEmpty("Price", data.perUnitPrice),
  //     _kvOrEmpty("UOM", data.uom),
  //     _kvOrEmpty("Weight", data.weight),
  //     // _kvOrEmpty("FOB", data.fob),
  //     _kvOrEmpty("CBM", data.cvm),
  //     _kvOrEmpty("Color", data.color),
  //     _kvOrEmpty("Upper", data.ftUpper),
  //     _kvOrEmpty("Linning", data.linning),
  //     _kvOrEmpty("Sole", data.sole),
  //   ].whereType<pw.Widget>().toList();
  //
  //   final titleText = _buildTitle(data.itemCode, data.itemName);
  //
  //   pdf.addPage(
  //     pw.Page(
  //       orientation: pw.PageOrientation.landscape,
  //       pageFormat: _pageFormat,
  //       build: (pw.Context context) {
  //         return pw.Container(
  //           padding: const pw.EdgeInsets.only(
  //             right: 8,
  //             left: 8,
  //             top: 6,
  //             bottom: 3,
  //           ),
  //           child: pw.Row(
  //             crossAxisAlignment: pw.CrossAxisAlignment.start,
  //             children: [
  //               /// ===== Left bordered table only =====
  //               pw.Expanded(
  //                 child: pw.Container(
  //                   padding: const pw.EdgeInsets.symmetric(
  //                     horizontal: 5,
  //                     vertical: 4,
  //                   ),
  //                   decoration: pw.BoxDecoration(
  //                     border: pw.Border.all(
  //                       color: PdfColors.black,
  //                       width: 1,
  //                     ),
  //                     color: PdfColors.white,
  //                   ),
  //                   child: pw.Stack(
  //                     children: [
  //                       /// Main text content
  //                       pw.Padding(
  //                         /// QR now inside box, so reserve space inside the box
  //                         padding: const pw.EdgeInsets.only(right: 120),
  //                         child: pw.Column(
  //                           mainAxisSize: pw.MainAxisSize.min,
  //                           crossAxisAlignment: pw.CrossAxisAlignment.start,
  //                           children: [
  //                             if (titleText.isNotEmpty)
  //                               pw.Text(
  //                                 titleText,
  //                                 style: pw.TextStyle(
  //                                   fontSize: 6.6,
  //                                   fontWeight: pw.FontWeight.bold,
  //                                   color: PdfColors.black,
  //                                 ),
  //                                 maxLines: 2,
  //                               ),
  //                             if (titleText.isNotEmpty) pw.SizedBox(height: 2),
  //                             if (titleText.isNotEmpty)
  //                               pw.Container(
  //                                 height: 0.6,
  //                                 color: PdfColors.grey700,
  //                               ),
  //                             if (titleText.isNotEmpty) pw.SizedBox(height: 2),
  //
  //                             ..._withSpacing(allItems, 1.5),
  //                           ],
  //                         ),
  //                       ),
  //
  //                       /// ===== QR moved inside bordered box =====
  //                       pw.Positioned(
  //                         top: 16,
  //                         right: 12,
  //                         child: pw.Container(
  //                           height: qrSize,
  //                           width: qrSize,
  //                           alignment: pw.Alignment.center,
  //                           child: pw.BarcodeWidget(
  //                             color: PdfColors.black,
  //                             barcode: pw.Barcode.qrCode(),
  //                             width: qrSize,
  //                             height: qrSize,
  //                             data: data.toQrPayload(),
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //
  //               /// ===== Old QR জায়গা খালি থাকবে =====
  //               pw.SizedBox(width: oldQrGap),
  //             ],
  //           ),
  //         );
  //       },
  //     ),
  //   );
  //
  //   final bytes = await pdf.save();
  //   log("INV-C15 createInvC15Pdf() => ${bytes.length} bytes");
  //   return bytes;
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
      _kvOrEmpty("Weight", data.weight),
      _kvOrEmpty("CBM", data.cvm),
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
              right: 8,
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