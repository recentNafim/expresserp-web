//
// import 'dart:typed_data';
//
// import 'package:flutter/cupertino.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
//
// class CylinderQrPdfPrintService {
//   static Future<void> printCylinderQr(CylinderQrPrintData cylinderData) async {
//     final pdfData = await _createCylinderQrPdf(cylinderData);
//
//     await Printing.layoutPdf(
//       name: 'Cylinder_QR_${cylinderData.cylinderItemCode}',
//       onLayout: (_) async => pdfData,
//     );
//   }
//
//   static Future<Uint8List> _createCylinderQrPdf(
//       CylinderQrPrintData cylinderData,
//       ) async {
//     debugPrint(
//       "++++++++++++ Cylinder PDF creating : ${cylinderData.toQrText()} +++++++++++++++++++++++++++",
//     );
//
//     final pdf = pw.Document();
//
//     const double tableQrHeight = 80;
//
//     pdf.addPage(
//       pw.Page(
//         orientation: pw.PageOrientation.landscape,
//
//         pageFormat: PdfPageFormat.standard.copyWith(
//           height: 5.6 * PdfPageFormat.cm,
//           width: 10.41 * PdfPageFormat.cm,
//           marginBottom: 0.05 * PdfPageFormat.cm,
//           marginLeft: 0.05 * PdfPageFormat.cm,
//           marginRight: 0.05 * PdfPageFormat.cm,
//
//           /// Top theke 10 pixel er moto margin
//           marginTop: 10,
//         ),
//
//         build: (pw.Context context) {
//           return pw.Container(
//             alignment: pw.Alignment.topLeft,
//             padding: const pw.EdgeInsets.only(
//               right: 9,
//               left: 9,
//               top: 0,
//               bottom: 3,
//             ),
//             child: pw.Column(
//               mainAxisAlignment: pw.MainAxisAlignment.start,
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.Row(
//                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                   children: [
//                     pw.Expanded(
//                       flex: 1,
//                       child: pw.Container(
//                         height: tableQrHeight,
//                         padding: const pw.EdgeInsets.symmetric(
//                           horizontal: 5,
//                           vertical: 4,
//                         ),
//                         decoration: const pw.BoxDecoration(
//                           border: pw.Border(
//                             left: pw.BorderSide(color: PdfColors.black),
//                             right: pw.BorderSide(color: PdfColors.black),
//                             top: pw.BorderSide(color: PdfColors.black),
//                             bottom: pw.BorderSide(color: PdfColors.black),
//                           ),
//                           color: PdfColors.white,
//                         ),
//                         child: pw.Column(
//                           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                           crossAxisAlignment: pw.CrossAxisAlignment.start,
//                           children: [
//                             pw.Text(
//                               _dash(cylinderData.name),
//                               textAlign: pw.TextAlign.left,
//                               maxLines: 2,
//                               style: const pw.TextStyle(
//                                 fontSize: 8,
//                                 color: PdfColors.black,
//                               ),
//                             ),
//
//                             _divider(),
//
//                             pw.Text(
//                               "ID: ${_dash(cylinderData.id)}",
//                               textAlign: pw.TextAlign.left,
//                               maxLines: 1,
//                               style: const pw.TextStyle(
//                                 fontSize: 8,
//                                 color: PdfColors.black,
//                               ),
//                             ),
//
//                             _divider(),
//
//                             pw.Text(
//                               "Cylinder Item Code: ${_dash(cylinderData.cylinderItemCode)}",
//                               textAlign: pw.TextAlign.left,
//                               maxLines: 1,
//                               style: const pw.TextStyle(
//                                 fontSize: 8,
//                                 color: PdfColors.black,
//                               ),
//                             ),
//
//                             _divider(),
//
//                             pw.Row(
//                               children: [
//                                 pw.Expanded(
//                                   flex: 2,
//                                   child: pw.Text(
//                                     "Base Code: ${_dash(cylinderData.baseCode)}",
//                                     textAlign: pw.TextAlign.left,
//                                     maxLines: 1,
//                                     style: const pw.TextStyle(
//                                       fontSize: 8,
//                                       color: PdfColors.black,
//                                     ),
//                                   ),
//                                 ),
//                                 pw.SizedBox(width: 10),
//                                 pw.Expanded(
//                                   child: pw.Text(
//                                     "BU: ${_dash(cylinderData.bu)}",
//                                     textAlign: pw.TextAlign.right,
//                                     maxLines: 1,
//                                     style: const pw.TextStyle(
//                                       fontSize: 8,
//                                       color: PdfColors.black,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//
//                     pw.SizedBox(width: 7),
//
//                     pw.BarcodeWidget(
//                       color: PdfColors.black,
//                       barcode: pw.Barcode.qrCode(),
//
//                       /// QR code table er height er shoman
//                       width: tableQrHeight,
//                       height: tableQrHeight,
//
//                       data: cylinderData.toQrText(),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//
//     Uint8List data = await pdf.save();
//     return data;
//   }
//
//   static pw.Widget _divider() {
//     return pw.Divider(
//       color: PdfColors.black,
//       height: 3,
//       indent: 0,
//       endIndent: 0,
//     );
//   }
//
//   static String _dash(String value) {
//     final text = value.trim();
//     if (text.isEmpty) return "-";
//     return text;
//   }
// }
//
// class CylinderQrPrintData {
//   final String name;
//   final String id;
//   final String cylinderItemCode;
//   final String baseCode;
//   final String bu;
//
//   CylinderQrPrintData({
//     required this.name,
//     required this.id,
//     required this.cylinderItemCode,
//     required this.baseCode,
//     required this.bu,
//   });
//
//   String toQrText() {
//     return "Naam: ${_clean(name)}\n"
//         "ID: ${_clean(id)}\n"
//         "Cylinder Item Code: ${_clean(cylinderItemCode)}\n"
//         "Base Code: ${_clean(baseCode)}\n"
//         "BU: ${_clean(bu)}";
//   }
//
//   static String _clean(String value) {
//     final text = value.trim();
//     if (text.isEmpty) return "-";
//     return text;
//   }
// }






import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CylinderQrPdfPrintService {
  static Future<void> printCylinderQr(CylinderQrPrintData cylinderData) async {
    final pdfData = await _createCylinderQrPdf(cylinderData);

    await Printing.layoutPdf(
      name: 'Cylinder_QR_${cylinderData.baseCode}',
      onLayout: (_) async => pdfData,
    );
  }

  static Future<Uint8List> _createCylinderQrPdf(
      CylinderQrPrintData cylinderData,
      ) async {
    debugPrint(
      "++++++++++++ Cylinder PDF creating : ${cylinderData.toQrText()} +++++++++++++++++++++++++++",
    );

    final pdf = pw.Document();

    const double tableQrHeight = 80;

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,
          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,

          /// Top theke 10 pixel er moto margin
          marginTop: 10,
        ),
        build: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.topLeft,
            padding: const pw.EdgeInsets.only(
              right: 9,
              left: 9,
              top: 0,
              bottom: 3,
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.start,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      flex: 1,
                      child: pw.Container(
                        height: tableQrHeight,
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 4,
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
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            _textLine(
                              "Item Name: ${_dash(cylinderData.itemName)}",
                              maxLines: 2,
                            ),

                            _divider(),

                            _textLine(
                              "Cylinder Item Code: ${_dash(cylinderData.cylinderItemCode)}",
                              maxLines: 2,
                            ),

                            _divider(),

                            _textLine(
                              "Base Code: ${_dash(cylinderData.baseCode)}",
                              maxLines: 1,
                            ),

                            _divider(),

                            pw.Row(
                              children: [
                                pw.Expanded(
                                  child: _textLine(
                                    "BU: ${_dash(cylinderData.bu)}",
                                    maxLines: 1,
                                  ),
                                ),
                                pw.SizedBox(width: 8),
                                pw.Expanded(
                                  flex: 2,
                                  child: pw.Text(
                                    "Arrival Date: ${_dash(cylinderData.arrivalDate)}",
                                    textAlign: pw.TextAlign.right,
                                    maxLines: 1,
                                    style: const pw.TextStyle(
                                      fontSize: 8,
                                      color: PdfColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    pw.SizedBox(width: 7),

                    pw.BarcodeWidget(
                      color: PdfColors.black,
                      barcode: pw.Barcode.qrCode(),

                      /// QR code table er height er shoman
                      width: tableQrHeight,
                      height: tableQrHeight,

                      data: cylinderData.toQrText(),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    Uint8List data = await pdf.save();
    return data;
  }

  static pw.Widget _textLine(
      String text, {
        int maxLines = 1,
      }) {
    return pw.Text(
      text,
      textAlign: pw.TextAlign.left,
      maxLines: maxLines,
      style: const pw.TextStyle(
        fontSize: 8,
        color: PdfColors.black,
      ),
    );
  }

  static pw.Widget _divider() {
    return pw.Divider(
      color: PdfColors.black,
      height: 3,
      indent: 0,
      endIndent: 0,
    );
  }

  static String _dash(String value) {
    final text = value.trim();
    if (text.isEmpty) return "-";
    return text;
  }
}

class CylinderQrPrintData {
  final String itemName;
  final String cylinderItemCode;
  final String baseCode;
  final String bu;
  final String arrivalDate;

  CylinderQrPrintData({
    required this.itemName,
    required this.cylinderItemCode,
    required this.baseCode,
    required this.bu,
    required this.arrivalDate,
  });

  String toQrText() {
    return "Name: ${_clean(itemName)}\n"
        "Cylinder Item Name: ${_clean(cylinderItemCode)}\n"
        "Base Code: ${_clean(baseCode)}\n"
        "BU: ${_clean(bu)}\n"
        "Arrival Date: ${_clean(arrivalDate)}";
  }

  static String _clean(String value) {
    final text = value.trim();
    if (text.isEmpty) return "-";
    return text;
  }
}