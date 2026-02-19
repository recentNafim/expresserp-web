//
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
//
// /// ---------------------------
// /// MODELS
// /// ---------------------------
// class ShipmentItem {
//   final int sl;
//   final String name;
//   final num qty;
//   final String uom;
//
//   ShipmentItem({
//     required this.sl,
//     required this.name,
//     required this.qty,
//     required this.uom,
//   });
// }
//
// // class ShipmentReport {
// //   final String printedId;
// //   final DateTime printedOn;
// //   final String org;
// //   final String customer;
// //   final String delNo;
// //   final DateTime delDate;
// //   final String copyText;
// //   final List<ShipmentItem> items;
// //
// //   ShipmentReport({
// //     required this.printedId,
// //     required this.printedOn,
// //     required this.org,
// //     required this.customer,
// //     required this.delNo,
// //     required this.delDate,
// //     required this.copyText,
// //     required this.items,
// //   });
// // }
//
//
// class ShipmentReport {
//   final String printedId;
//   final DateTime printedOn;
//   final String org;
//   final String customer;
//   final String delNo;
//   final DateTime delDate;
//   final String copyText;
//   final List<ShipmentItem> items;
//
//   // ✅ NEW
//   final String? tripNo;
//   final String? tripName;
//   final String? driverId;
//
//   ShipmentReport({
//     required this.printedId,
//     required this.printedOn,
//     required this.org,
//     required this.customer,
//     required this.delNo,
//     required this.delDate,
//     required this.copyText,
//     required this.items,
//
//     this.tripNo,
//     this.tripName,
//     this.driverId,
//   });
// }
//
//
// enum PrintTarget { a4, pos80 }
//
// /// ---------------------------
// /// QR DATA BUILDER (JSON)
// /// ---------------------------
// String buildShipmentQrData(ShipmentReport r) {
//   return jsonEncode({
//     "printedOn": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.printedOn),
//     "org": r.org,
//     "customer": r.customer,
//     "delNo": r.delNo,
//     "delDate": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.delDate),
//     "copyText": r.copyText,
//   });
// }
//
// /// ---------------------------
// /// Helpers: wrap line count (approx but tight)
// /// ---------------------------
// int _wrapLineCount(String text, int maxCharsPerLine) {
//   final parts = text
//       .replaceAll('\r', '')
//       .split('\n')
//       .map((e) => e.trim())
//       .where((e) => e.isNotEmpty)
//       .toList();
//
//   if (parts.isEmpty) return 1;
//
//   int totalLines = 0;
//
//   for (final p in parts) {
//     final words = p.split(RegExp(r'\s+'));
//     int cur = 0;
//     int lines = 0;
//
//     for (final w in words) {
//       final wl = w.length;
//       if (cur == 0) {
//         cur = wl;
//       } else if (cur + 1 + wl <= maxCharsPerLine) {
//         cur += 1 + wl;
//       } else {
//         lines++;
//         cur = wl;
//       }
//     }
//     if (cur > 0) lines++;
//     totalLines += lines == 0 ? 1 : lines;
//   }
//
//   return totalLines == 0 ? 1 : totalLines;
// }
//
// /// ---------------------------
// /// POS custom pageFormat (SAFE WIDTH + TIGHT HEIGHT)
// /// ---------------------------
// PdfPageFormat _pos80FormatFor(ShipmentReport report) {
//   // ✅ Most 80mm printers printable width ~72-76mm.
//   // Using 72mm avoids right-side clipping.
//   final width = 70 * PdfPageFormat.mm;
//
//   // ✅ Slightly bigger margin => safer
//   const margin = 8.0;
//
//   // Font sizes used in POS build
//   const titleSize = 10.0;
//   const bodySize = 8.0;
//   const totalsSize = 9.0;
//
//   // line heights (tight)
//   final titleLH = titleSize * 1.25;
//   final bodyLH = bodySize * 1.25;
//   final totalsLH = totalsSize * 1.25;
//
//   // printable width
//   final printableWidth = width - (margin * 2);
//
//   // character width approximation for Helvetica
//   double charW(double fontSize) => fontSize * 0.55;
//
//   final bodyCharsPerLine =
//   (printableWidth / charW(bodySize)).floor().clamp(16, 75);
//
//   // ✅ item row column widths (must match POS build below)
//   const slW = 14.0;
//   const qtyW = 36.0; // reduced
//   const uomW = 22.0; // reduced
//   final nameColW = (printableWidth - slW - qtyW - uomW).clamp(55.0, 9999.0);
//
//   final nameCharsPerLine =
//   (nameColW / charW(bodySize)).floor().clamp(10, 75);
//
//   // customer wrapped lines
//   final customerLines = _wrapLineCount(report.customer, bodyCharsPerLine);
//
//   // items wrapped lines
//   double itemsHeight = 0;
//   for (final it in report.items) {
//     final nameLines = _wrapLineCount(it.name, nameCharsPerLine);
//     itemsHeight += (bodyLH * nameLines) + 4;
//   }
//
//   // Now compute total content height (tight)
//   double h = 0;
//
//   // title + divider + small gaps
//   h += titleLH;
//   h += 4;
//   h += 3;
//
//   // printed/org lines
//   h += bodyLH * 2;
//
//   // customer label + wrapped customer
//   h += 2;
//   h += bodyLH;
//   h += bodyLH * customerLines;
//
//   // del no / date / copy
//   h += 4;
//   h += bodyLH * 3;
//
//   // divider
//   h += 3;
//
//   // header row + divider
//   h += bodyLH;
//   h += 3;
//
//   // items
//   h += itemsHeight;
//
//   // divider + totals
//   h += 3;
//   h += totalsLH * 2;
//
//   // QR block space (tight)
//   h += 4;
//   h += 30 * PdfPageFormat.mm; // QR size estimate
//   h += 6;
//
//   // gap + signature row + bottom gap
//   h += 8;
//   h += bodyLH;
//   h += 6;
//
//   // add margins top+bottom
//   h += margin * 2;
//
//   // clamp
//   h = h.clamp(160 * PdfPageFormat.mm, 1200 * PdfPageFormat.mm);
//
//   return PdfPageFormat(width, h, marginAll: 0);
// }
//
// /// ---------------------------
// /// PDF BUILDER (A4 + POS80 + QR)
// /// ---------------------------
// Future<Uint8List> buildIsoShipmentPdf(
//     ShipmentReport report, {
//       required PrintTarget target,
//     }) async {
//   final doc = pw.Document();
//
//   pw.TextStyle t(double size, {bool bold = false}) => pw.TextStyle(
//     fontSize: size,
//     font: bold ? pw.Font.helveticaBold() : pw.Font.helvetica(),
//   );
//
//   num totalQty = 0;
//   for (final it in report.items) {
//     totalQty += it.qty;
//   }
//
//   final printedFmt =
//   DateFormat("dd/MM/yy 'at' hh:mm:ss a").format(report.printedOn);
//   final delDateFmt =
//   DateFormat("dd-MMM-yyyy HH:mm:ss").format(report.delDate).toUpperCase();
//
//   final qrData = buildShipmentQrData(report);
//
//   if (target == PrintTarget.a4) {
//     /// ---------------- A4 ----------------
//     doc.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.all(18),
//         footer: (ctx) => pw.Align(
//           alignment: pw.Alignment.center,
//           child: pw.Text(
//             "page ${ctx.pageNumber} of ${ctx.pagesCount}",
//             style: t(9),
//           ),
//         ),
//         build: (ctx) => [
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text(report.printedId, style: t(10, bold: true)),
//               pw.Text("Printed On $printedFmt", style: t(10)),
//             ],
//           ),
//           pw.SizedBox(height: 6),
//           pw.Center(
//             child: pw.Text("ISO Shipment Print Rpt", style: t(12, bold: true)),
//           ),
//           pw.SizedBox(height: 10),
//           pw.Text("From ORG : ${report.org}", style: t(10)),
//           pw.SizedBox(height: 4),
//           pw.Text("To ORG : ${report.customer}", style: t(10)),
//           pw.SizedBox(height: 10),
//           pw.Table(
//             columnWidths: const {
//               0: pw.FixedColumnWidth(60),
//               1: pw.FixedColumnWidth(10),
//               2: pw.FlexColumnWidth(),
//             },
//             children: [
//               pw.TableRow(children: [
//                 pw.Text("Shipment No", style: t(10)),
//                 pw.Text(":", style: t(10)),
//                 pw.Text(report.delNo, style: t(10)),
//               ]),
//               pw.TableRow(children: [
//                 pw.Padding(
//                   padding: const pw.EdgeInsets.only(top: 2),
//                   child: pw.Text("Shipment Date", style: t(10)),
//                 ),
//                 pw.Padding(
//                   padding: const pw.EdgeInsets.only(top: 2),
//                   child: pw.Text(":", style: t(10)),
//                 ),
//                 pw.Padding(
//                   padding: const pw.EdgeInsets.only(top: 2),
//                   child: pw.Text(delDateFmt, style: t(10)),
//                 ),
//               ]),
//             ],
//           ),
//           pw.SizedBox(height: 6),
//           pw.Text("Copy : ${report.copyText}", style: t(10)),
//           pw.SizedBox(height: 10),
//           pw.Table(
//             border: pw.TableBorder.symmetric(
//               inside: const pw.BorderSide(width: 0.5),
//               outside: const pw.BorderSide(width: 0.8),
//             ),
//             columnWidths: const {
//               0: pw.FixedColumnWidth(25),
//               1: pw.FlexColumnWidth(),
//               2: pw.FixedColumnWidth(55),
//               3: pw.FixedColumnWidth(45),
//             },
//             children: [
//               pw.TableRow(
//                 decoration: const pw.BoxDecoration(color: PdfColors.grey200),
//                 children: [
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Text("SL", style: t(10, bold: true)),
//                   ),
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Text("ITEM_NAME", style: t(10, bold: true)),
//                   ),
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Align(
//                       alignment: pw.Alignment.centerRight,
//                       child: pw.Text("QTY ", style: t(10, bold: true)),
//                     ),
//                   ),
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Text("UOM", style: t(10, bold: true)),
//                   ),
//                 ],
//               ),
//               ...report.items.map((it) {
//                 return pw.TableRow(children: [
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Text("${it.sl}", style: t(10)),
//                   ),
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Text(it.name, style: t(10)),
//                   ),
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Align(
//                       alignment: pw.Alignment.centerRight,
//                       child: pw.Text("${it.qty} ", style: t(10)),
//                     ),
//                   ),
//                   pw.Padding(
//                     padding: const pw.EdgeInsets.all(4),
//                     child: pw.Text(it.uom, style: t(10)),
//                   ),
//                 ]);
//               }),
//             ],
//           ),
//           pw.SizedBox(height: 6),
//           pw.Text(
//             "T.Qty: $totalQty",
//             style: t(10),
//           ),
//           pw.SizedBox(height: 18),
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text("Check By", style: t(10)),
//               pw.Text("Approve By", style: t(10)),
//             ],
//           ),
//
//           // ✅ QR at the very end (A4)
//           pw.SizedBox(height: 16),
//           pw.Center(
//             child: pw.BarcodeWidget(
//               barcode: pw.Barcode.qrCode(),
//               data: qrData,
//               width: 38 * PdfPageFormat.mm,
//               height: 38 * PdfPageFormat.mm,
//             ),
//           ),
//           pw.SizedBox(height: 6),
//           pw.Center(child: pw.Text("Scan QR", style: t(9))),
//         ],
//       ),
//     );
//
//     return doc.save();
//   }
//
//   /// ---------------- POS (SAFE WIDTH + QR) ----------------
//   final posFormat = _pos80FormatFor(report);
//
//   doc.addPage(
//     pw.MultiPage(
//       pageFormat: posFormat,
//       margin: const pw.EdgeInsets.all(8),
//       build: (ctx) => [
//         pw.Center(
//           child: pw.Text("ISO Shipment Print Rpt", style: t(10, bold: true)),
//         ),
//         pw.SizedBox(height: 4),
//         pw.Divider(thickness: 0.7),
//
//         pw.Text("Printed: $printedFmt", style: t(8)),
//         pw.Text("From ORG: ${report.org}", style: t(8)),
//         pw.SizedBox(height: 2),
//
//         pw.Text("To ORG:", style: t(8, bold: true)),
//         pw.Text(report.customer, style: t(8)),
//
//         pw.SizedBox(height: 4),
//         pw.Text("Shipment No: ${report.delNo}", style: t(8)),
//         pw.Text("Shipment Date  : $delDateFmt", style: t(8)),
//         pw.Text("Copy  : ${report.copyText}", style: t(8)),
//         pw.Divider(thickness: 0.7),
//
//         // Header row (must match widths used in format calc)
//         pw.Row(
//           children: [
//             pw.SizedBox(width: 14, child: pw.Text("SL", style: t(8, bold: true))),
//             pw.Expanded(child: pw.Text("ITEM", style: t(8, bold: true))),
//             pw.SizedBox(
//               width: 36,
//               child: pw.Align(
//                 alignment: pw.Alignment.centerRight,
//                 child: pw.Text("QTY ", style: t(8, bold: true)),
//               ),
//             ),
//             pw.SizedBox(width: 22, child: pw.Text("UOM", style: t(8, bold: true))),
//           ],
//         ),
//         pw.SizedBox(height: 2),
//         pw.Divider(thickness: 0.5),
//
//         // Items
//         ...report.items.map((it) {
//           return pw.Padding(
//             padding: const pw.EdgeInsets.only(bottom: 4),
//             child: pw.Row(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.SizedBox(width: 14, child: pw.Text("${it.sl}", style: t(8))),
//                 pw.Expanded(
//                   child: pw.Text(it.name, style: t(8), softWrap: true),
//                 ),
//                 pw.SizedBox(
//                   width: 36,
//                   child: pw.Align(
//                     alignment: pw.Alignment.topRight,
//                     child: pw.Text("${it.qty} ", style: t(8)),
//                   ),
//                 ),
//                 pw.SizedBox(width: 22, child: pw.Text(it.uom, style: t(8))),
//               ],
//             ),
//           );
//         }),
//
//         pw.Divider(thickness: 0.7),
//         // pw.Text("Lines: ${report.items.length}", style: t(9, bold: true)),
//         pw.Text("Total Qty: $totalQty", style: t(9, bold: true)),
//         pw.SizedBox(height: 6),
//
//         // ✅ QR at the very end (POS)
//         pw.Center(
//           child: pw.BarcodeWidget(
//             barcode: pw.Barcode.qrCode(),
//             data: qrData,
//             // safe size for 72mm width + margins
//             width: 28 * PdfPageFormat.mm,
//             height: 28 * PdfPageFormat.mm,
//           ),
//         ),
//         pw.SizedBox(height: 4),
//         pw.Center(child: pw.Text("Scan QR", style: t(7))),
//
//         pw.SizedBox(height: 8),
//         pw.Row(
//           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//           children: [
//             pw.Text("Check By", style: t(8)),
//             pw.Text("Approve By", style: t(8)),
//           ],
//         ),
//       ],
//     ),
//   );
//
//   return doc.save();
// }
//
// /// ---------------------------
// /// PAGE: A4/POS selector + Preview + Print/Share
// /// ---------------------------
// class IsoShipmentPdfPage extends StatefulWidget {
//   const IsoShipmentPdfPage({
//     super.key,
//     required this.report,
//     this.initialTarget = PrintTarget.a4,
//   });
//
//   final ShipmentReport report;
//   final PrintTarget initialTarget;
//
//   @override
//   State<IsoShipmentPdfPage> createState() => _IsoShipmentPdfPageState();
// }
//
// class _IsoShipmentPdfPageState extends State<IsoShipmentPdfPage> {
//   late PrintTarget _target = widget.initialTarget;
//
//   Future<Uint8List> _bytes() {
//     return buildIsoShipmentPdf(widget.report, target: _target);
//   }
//
//   String get _targetLabel =>
//       _target == PrintTarget.a4 ? "A4" : "POS (Safe Width + QR)";
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("ISO Shipment PDF - $_targetLabel"),
//         actions: [
//           PopupMenuButton<PrintTarget>(
//             tooltip: "Select Print Type",
//             icon: const Icon(Icons.tune),
//             onSelected: (v) => setState(() => _target = v),
//             itemBuilder: (ctx) => const [
//               PopupMenuItem(value: PrintTarget.a4, child: Text("A4 Page")),
//               PopupMenuItem(value: PrintTarget.pos80, child: Text("POS 80mm (Safe Width + QR)")),
//             ],
//           ),
//           IconButton(
//             tooltip: "Print",
//             icon: const Icon(Icons.print),
//             onPressed: () async {
//               final bytes = await _bytes();
//               await Printing.layoutPdf(onLayout: (_) async => bytes);
//             },
//           ),
//           IconButton(
//             tooltip: "Share",
//             icon: const Icon(Icons.share),
//             onPressed: () async {
//               final bytes = await _bytes();
//               await Printing.sharePdf(
//                 bytes: bytes,
//                 filename: _target == PrintTarget.a4
//                     ? "iso_shipment_a4_qr.pdf"
//                     : "iso_shipment_pos80_qr.pdf",
//               );
//             },
//           ),
//         ],
//       ),
//       body: PdfPreview(
//         build: (_) async => _bytes(),
//         canChangePageFormat: _target == PrintTarget.a4,
//         canChangeOrientation: false,
//         allowPrinting: true,
//         allowSharing: true,
//       ),
//     );
//   }
// }
//
//



import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// ---------------------------
/// MODELS
/// ---------------------------
class ShipmentItem {
  final int sl;
  final String name;
  final num qty;
  final String uom;

  ShipmentItem({
    required this.sl,
    required this.name,
    required this.qty,
    required this.uom,
  });
}

class ShipmentReport {
  final String printedId;
  final DateTime printedOn;
  final String org;
  final String customer;
  final String delNo;
  final DateTime delDate;
  final String copyText;
  final List<ShipmentItem> items;

  // ✅ Trip Info
  final String? tripNo;
  final String? tripName;
  final String? driverId;

  ShipmentReport({
    required this.printedId,
    required this.printedOn,
    required this.org,
    required this.customer,
    required this.delNo,
    required this.delDate,
    required this.copyText,
    required this.items,
    this.tripNo,
    this.tripName,
    this.driverId,
  });
}

enum PrintTarget { a4, pos80 }

/// ---------------------------
/// Trip helpers
/// ---------------------------
String _tStr(String? v) => (v ?? "").toString().trim();

String _tripText(ShipmentReport r) {
  final no = _tStr(r.tripNo);
  final name = _tStr(r.tripName);

  if (no.isEmpty && name.isEmpty) return "";
  if (no.isNotEmpty && name.isNotEmpty) {
    // avoid duplicate like same value
    if (no == name) return no;
    return name;
  }
  return no.isNotEmpty ? no : name;
}

String _driverText(ShipmentReport r) => _tStr(r.driverId);

/// ---------------------------
/// QR DATA BUILDER (JSON)  ✅ Trip added
/// ---------------------------
String buildShipmentQrData(ShipmentReport r) {
  final map = <String, dynamic>{
    "printedOn": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.printedOn),
    "org": r.org,
    "customer": r.customer,
    "delNo": r.delNo,
    "delDate": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.delDate),
    "copyText": r.copyText,
  };

  final trip = _tripText(r);
  final driver = _driverText(r);

  if (trip.isNotEmpty) map["trip"] = trip;
  if (driver.isNotEmpty) map["driverId"] = driver;

  return jsonEncode(map);
}

/// ---------------------------
/// Helpers: wrap line count (approx but tight)
/// ---------------------------
int _wrapLineCount(String text, int maxCharsPerLine) {
  final parts = text
      .replaceAll('\r', '')
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  if (parts.isEmpty) return 1;

  int totalLines = 0;

  for (final p in parts) {
    final words = p.split(RegExp(r'\s+'));
    int cur = 0;
    int lines = 0;

    for (final w in words) {
      final wl = w.length;
      if (cur == 0) {
        cur = wl;
      } else if (cur + 1 + wl <= maxCharsPerLine) {
        cur += 1 + wl;
      } else {
        lines++;
        cur = wl;
      }
    }
    if (cur > 0) lines++;
    totalLines += lines == 0 ? 1 : lines;
  }

  return totalLines == 0 ? 1 : totalLines;
}

/// ---------------------------
/// POS custom pageFormat (SAFE WIDTH + TIGHT HEIGHT) ✅ Trip height added
/// ---------------------------
PdfPageFormat _pos80FormatFor(ShipmentReport report) {
  // ✅ Most 80mm printers printable width ~72-76mm.
  // Using 70mm avoids right-side clipping.
  final width = 70 * PdfPageFormat.mm;

  // ✅ Slightly bigger margin => safer
  const margin = 8.0;

  // Font sizes used in POS build
  const titleSize = 10.0;
  const bodySize = 8.0;
  const totalsSize = 9.0;

  // line heights (tight)
  final titleLH = titleSize * 1.25;
  final bodyLH = bodySize * 1.25;
  final totalsLH = totalsSize * 1.25;

  // printable width
  final printableWidth = width - (margin * 2);

  // character width approximation for Helvetica
  double charW(double fontSize) => fontSize * 0.55;

  final bodyCharsPerLine =
  (printableWidth / charW(bodySize)).floor().clamp(16, 75);

  // ✅ item row column widths (must match POS build below)
  const slW = 14.0;
  const qtyW = 36.0;
  const uomW = 22.0;
  final nameColW = (printableWidth - slW - qtyW - uomW).clamp(55.0, 9999.0);

  final nameCharsPerLine =
  (nameColW / charW(bodySize)).floor().clamp(10, 75);

  // customer wrapped lines
  final customerLines = _wrapLineCount(report.customer, bodyCharsPerLine);

  // ✅ trip & driver wrapped lines (because we print them)
  final tripLine = "Trip: ${_tripText(report).isEmpty ? '-' : _tripText(report)}";
  final driverLine =
      "Driver: ${_driverText(report).isEmpty ? '-' : _driverText(report)}";

  final tripLines = _wrapLineCount(tripLine, bodyCharsPerLine);
  final driverLines = _wrapLineCount(driverLine, bodyCharsPerLine);

  // items wrapped lines
  double itemsHeight = 0;
  for (final it in report.items) {
    final nameLines = _wrapLineCount(it.name, nameCharsPerLine);
    itemsHeight += (bodyLH * nameLines) + 4;
  }

  // Now compute total content height (tight)
  double h = 0;

  // title + divider + small gaps
  h += titleLH;
  h += 4;
  h += 3;

  // printed/org lines
  h += bodyLH * 2;

  // customer label + wrapped customer
  h += 2;
  h += bodyLH; // "To ORG:" label
  h += bodyLH * customerLines;

  // ✅ trip + driver lines (after To ORG)
  h += 2;
  h += bodyLH * tripLines;
  h += bodyLH * driverLines;

  // del no / date / copy
  h += 4;
  h += bodyLH * 3;

  // divider
  h += 3;

  // header row + divider
  h += bodyLH;
  h += 3;

  // items
  h += itemsHeight;

  // divider + totals
  h += 3;
  h += totalsLH * 2;

  // QR block space (tight)
  h += 4;
  h += 30 * PdfPageFormat.mm; // QR size estimate
  h += 6;

  // gap + signature row + bottom gap
  h += 8;
  h += bodyLH;
  h += 6;

  // add margins top+bottom
  h += margin * 2;

  // clamp
  h = h.clamp(160 * PdfPageFormat.mm, 1200 * PdfPageFormat.mm);

  return PdfPageFormat(width, h, marginAll: 0);
}

/// ---------------------------
/// PDF BUILDER (A4 + POS80 + QR) ✅ Trip printed in A4 & POS
/// ---------------------------
Future<Uint8List> buildIsoShipmentPdf(
    ShipmentReport report, {
      required PrintTarget target,
    }) async {
  final doc = pw.Document();

  pw.TextStyle t(double size, {bool bold = false}) => pw.TextStyle(
    fontSize: size,
    font: bold ? pw.Font.helveticaBold() : pw.Font.helvetica(),
  );

  num totalQty = 0;
  for (final it in report.items) {
    totalQty += it.qty;
  }

  final printedFmt =
  DateFormat("dd/MM/yy 'at' hh:mm:ss a").format(report.printedOn);
  final delDateFmt =
  DateFormat("dd-MMM-yyyy HH:mm:ss").format(report.delDate).toUpperCase();

  final qrData = buildShipmentQrData(report);

  final tripTxt = _tripText(report);
  final driverTxt = _driverText(report);

  if (target == PrintTarget.a4) {
    /// ---------------- A4 ----------------
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(18),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.center,
          child: pw.Text(
            "page ${ctx.pageNumber} of ${ctx.pagesCount}",
            style: t(9),
          ),
        ),
        build: (ctx) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(report.printedId, style: t(10, bold: true)),
              pw.Text("Printed On $printedFmt", style: t(10)),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Center(
            child: pw.Text("Intransit Shipment Print", style: t(12, bold: true)),
          ),
          pw.SizedBox(height: 10),

          pw.Text("From ORG : ${report.org}", style: t(10)),
          pw.SizedBox(height: 4),
          pw.Text("To ORG : ${report.customer}", style: t(10)),

          // ✅ Trip info (A4)
          pw.SizedBox(height: 6),
          pw.Text("Trip : ${tripTxt.isEmpty ? '-' : tripTxt}", style: t(10)),
          // pw.SizedBox(height: 4),
          // pw.Text("Driver : ${driverTxt.isEmpty ? '-' : driverTxt}", style: t(10)),

          pw.SizedBox(height: 10),
          pw.Table(
            columnWidths: const {
              0: pw.FixedColumnWidth(60),
              1: pw.FixedColumnWidth(10),
              2: pw.FlexColumnWidth(),
            },
            children: [
              pw.TableRow(children: [
                pw.Text("Shipment No", style: t(10)),
                pw.Text(":", style: t(10)),
                pw.Text(report.delNo, style: t(10)),
              ]),
              pw.TableRow(children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text("Shipment Date", style: t(10)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text(":", style: t(10)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text(delDateFmt, style: t(10)),
                ),
              ]),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text("Copy : ${report.copyText}", style: t(10)),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.symmetric(
              inside: const pw.BorderSide(width: 0.5),
              outside: const pw.BorderSide(width: 0.8),
            ),
            columnWidths: const {
              0: pw.FixedColumnWidth(25),
              1: pw.FlexColumnWidth(),
              2: pw.FixedColumnWidth(55),
              3: pw.FixedColumnWidth(45),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text("SL", style: t(10, bold: true)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text("ITEM_NAME", style: t(10, bold: true)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Align(
                      alignment: pw.Alignment.centerRight,
                      child: pw.Text("QTY ", style: t(10, bold: true)),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text("UOM", style: t(10, bold: true)),
                  ),
                ],
              ),
              ...report.items.map((it) {
                return pw.TableRow(children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text("${it.sl}", style: t(10)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(it.name, style: t(10)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Align(
                      alignment: pw.Alignment.centerRight,
                      child: pw.Text("${it.qty} ", style: t(10)),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(it.uom, style: t(10)),
                  ),
                ]);
              }),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            "T.Qty: $totalQty",
            style: t(10),
          ),
          pw.SizedBox(height: 18),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text("Check By", style: t(10)),
              pw.Text("Approve By", style: t(10)),
            ],
          ),

          // ✅ QR at the very end (A4)
          pw.SizedBox(height: 16),
          pw.Center(
            child: pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: qrData,
              width: 38 * PdfPageFormat.mm,
              height: 38 * PdfPageFormat.mm,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Center(child: pw.Text("Scan QR", style: t(9))),
        ],
      ),
    );

    return doc.save();
  }

  /// ---------------- POS (SAFE WIDTH + QR) ----------------
  final posFormat = _pos80FormatFor(report);

  doc.addPage(
    pw.MultiPage(
      pageFormat: posFormat,
      margin: const pw.EdgeInsets.all(8),
      build: (ctx) => [
        pw.Center(
          child: pw.Text("Intransit Shipment Print", style: t(10, bold: true)),
        ),
        pw.SizedBox(height: 4),
        pw.Divider(thickness: 0.7),

        pw.Text("Printed: $printedFmt", style: t(8)),
        pw.Text("From ORG: ${report.org}", style: t(8)),
        pw.SizedBox(height: 2),

        pw.Text("To ORG:", style: t(8, bold: true)),
        pw.Text(report.customer, style: t(8)),

        // ✅ Trip info (POS)
        pw.SizedBox(height: 2),
        pw.Text("Trip: ${tripTxt.isEmpty ? '-' : tripTxt}", style: t(8)),
        // pw.Text("Driver: ${driverTxt.isEmpty ? '-' : driverTxt}", style: t(8)),

        pw.SizedBox(height: 4),
        pw.Text("Shipment No: ${report.delNo}", style: t(8)),
        pw.Text("Shipment Date  : $delDateFmt", style: t(8)),
        pw.Text("Copy  : ${report.copyText}", style: t(8)),
        pw.Divider(thickness: 0.7),

        // Header row (must match widths used in format calc)
        pw.Row(
          children: [
            pw.SizedBox(
                width: 14, child: pw.Text("SL", style: t(8, bold: true))),
            pw.Expanded(child: pw.Text("ITEM", style: t(8, bold: true))),
            pw.SizedBox(
              width: 36,
              child: pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text("QTY ", style: t(8, bold: true)),
              ),
            ),
            pw.SizedBox(
                width: 22, child: pw.Text("UOM", style: t(8, bold: true))),
          ],
        ),
        pw.SizedBox(height: 2),
        pw.Divider(thickness: 0.5),

        // Items
        ...report.items.map((it) {
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 14, child: pw.Text("${it.sl}", style: t(8))),
                pw.Expanded(
                  child: pw.Text(it.name, style: t(8), softWrap: true),
                ),
                pw.SizedBox(
                  width: 36,
                  child: pw.Align(
                    alignment: pw.Alignment.topRight,
                    child: pw.Text("${it.qty} ", style: t(8)),
                  ),
                ),
                pw.SizedBox(width: 22, child: pw.Text(it.uom, style: t(8))),
              ],
            ),
          );
        }),

        pw.Divider(thickness: 0.7),
        pw.Text("Total Qty: $totalQty", style: t(9, bold: true)),
        pw.SizedBox(height: 6),

        // ✅ QR at the very end (POS)
        pw.Center(
          child: pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: qrData,
            width: 28 * PdfPageFormat.mm,
            height: 28 * PdfPageFormat.mm,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(child: pw.Text("Scan QR", style: t(7))),

        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("Check By", style: t(8)),
            pw.Text("Approve By", style: t(8)),
          ],
        ),
      ],
    ),
  );

  return doc.save();
}

/// ---------------------------
/// PAGE: A4/POS selector + Preview + Print/Share
/// ---------------------------
class IsoShipmentPdfPage extends StatefulWidget {
  const IsoShipmentPdfPage({
    super.key,
    required this.report,
    this.initialTarget = PrintTarget.a4,
  });

  final ShipmentReport report;
  final PrintTarget initialTarget;

  @override
  State<IsoShipmentPdfPage> createState() => _IsoShipmentPdfPageState();
}

class _IsoShipmentPdfPageState extends State<IsoShipmentPdfPage> {
  late PrintTarget _target = widget.initialTarget;

  Future<Uint8List> _bytes() {
    return buildIsoShipmentPdf(widget.report, target: _target);
  }

  String get _targetLabel =>
      _target == PrintTarget.a4 ? "A4" : "POS (Safe Width + QR)";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ISO Shipment PDF - $_targetLabel"),
        actions: [
          PopupMenuButton<PrintTarget>(
            tooltip: "Select Print Type",
            icon: const Icon(Icons.tune),
            onSelected: (v) => setState(() => _target = v),
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: PrintTarget.a4, child: Text("A4 Page")),
              PopupMenuItem(
                value: PrintTarget.pos80,
                child: Text("POS 80mm (Safe Width + QR)"),
              ),
            ],
          ),
          IconButton(
            tooltip: "Print",
            icon: const Icon(Icons.print),
            onPressed: () async {
              final bytes = await _bytes();
              await Printing.layoutPdf(onLayout: (_) async => bytes);
            },
          ),
          IconButton(
            tooltip: "Share",
            icon: const Icon(Icons.share),
            onPressed: () async {
              final bytes = await _bytes();
              await Printing.sharePdf(
                bytes: bytes,
                filename: _target == PrintTarget.a4
                    ? "iso_shipment_a4_qr.pdf"
                    : "iso_shipment_pos80_qr.pdf",
              );
            },
          ),
        ],
      ),
      body: PdfPreview(
        build: (_) async => _bytes(),
        canChangePageFormat: _target == PrintTarget.a4,
        canChangeOrientation: false,
        allowPrinting: true,
        allowSharing: true,
      ),
    );
  }
}
