// //
// // import 'dart:convert';
// // import 'dart:typed_data';
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pw;
// // import 'package:printing/printing.dart';
// //
// // /// ---------------------------
// // /// MODELS
// // /// ---------------------------
// // class ShipmentItem {
// //   final int sl;
// //   final String name;
// //   final num qty;
// //   final String uom;
// //
// //   ShipmentItem({
// //     required this.sl,
// //     required this.name,
// //     required this.qty,
// //     required this.uom,
// //   });
// // }
// //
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
// //   // ✅ Trip Info
// //   final String? tripNo;
// //   final String? tripName;
// //   final String? driverId;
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
// //     this.tripNo,
// //     this.tripName,
// //     this.driverId,
// //   });
// // }
// //
// // enum PrintTarget { a4, pos80 }
// //
// // /// ---------------------------
// // /// Trip helpers
// // /// ---------------------------
// // String _tStr(String? v) => (v ?? "").toString().trim();
// //
// // String _tripText(ShipmentReport r) {
// //   final no = _tStr(r.tripNo);
// //   final name = _tStr(r.tripName);
// //
// //   if (no.isEmpty && name.isEmpty) return "";
// //   if (no.isNotEmpty && name.isNotEmpty) {
// //     // avoid duplicate like same value
// //     if (no == name) return no;
// //     return name;
// //   }
// //   return no.isNotEmpty ? no : name;
// // }
// //
// // String _driverText(ShipmentReport r) => _tStr(r.driverId);
// //
// // /// ---------------------------
// // /// QR DATA BUILDER (JSON)  ✅ Trip added
// // /// ---------------------------
// // String buildShipmentQrData(ShipmentReport r) {
// //   final map = <String, dynamic>{
// //     "printedOn": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.printedOn),
// //     "org": r.org,
// //     "customer": r.customer,
// //     "delNo": r.delNo,
// //     "delDate": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.delDate),
// //     "copyText": r.copyText,
// //   };
// //
// //   final trip = _tripText(r);
// //   final driver = _driverText(r);
// //
// //   if (trip.isNotEmpty) map["trip"] = trip;
// //   if (driver.isNotEmpty) map["driverId"] = driver;
// //
// //   return jsonEncode(map);
// // }
// //
// // /// ---------------------------
// // /// Helpers: wrap line count (approx but tight)
// // /// ---------------------------
// // int _wrapLineCount(String text, int maxCharsPerLine) {
// //   final parts = text
// //       .replaceAll('\r', '')
// //       .split('\n')
// //       .map((e) => e.trim())
// //       .where((e) => e.isNotEmpty)
// //       .toList();
// //
// //   if (parts.isEmpty) return 1;
// //
// //   int totalLines = 0;
// //
// //   for (final p in parts) {
// //     final words = p.split(RegExp(r'\s+'));
// //     int cur = 0;
// //     int lines = 0;
// //
// //     for (final w in words) {
// //       final wl = w.length;
// //       if (cur == 0) {
// //         cur = wl;
// //       } else if (cur + 1 + wl <= maxCharsPerLine) {
// //         cur += 1 + wl;
// //       } else {
// //         lines++;
// //         cur = wl;
// //       }
// //     }
// //     if (cur > 0) lines++;
// //     totalLines += lines == 0 ? 1 : lines;
// //   }
// //
// //   return totalLines == 0 ? 1 : totalLines;
// // }
// //
// // /// ---------------------------
// // /// POS custom pageFormat (SAFE WIDTH + TIGHT HEIGHT) ✅ Trip height added
// // /// ---------------------------
// // PdfPageFormat _pos80FormatFor(ShipmentReport report) {
// //   // ✅ Most 80mm printers printable width ~72-76mm.
// //   // Using 70mm avoids right-side clipping.
// //   final width = 70 * PdfPageFormat.mm;
// //
// //   // ✅ Slightly bigger margin => safer
// //   const margin = 8.0;
// //
// //   // Font sizes used in POS build
// //   const titleSize = 10.0;
// //   const bodySize = 8.0;
// //   const totalsSize = 9.0;
// //
// //   // line heights (tight)
// //   final titleLH = titleSize * 1.25;
// //   final bodyLH = bodySize * 1.25;
// //   final totalsLH = totalsSize * 1.25;
// //
// //   // printable width
// //   final printableWidth = width - (margin * 2);
// //
// //   // character width approximation for Helvetica
// //   double charW(double fontSize) => fontSize * 0.55;
// //
// //   final bodyCharsPerLine =
// //   (printableWidth / charW(bodySize)).floor().clamp(16, 75);
// //
// //   // ✅ item row column widths (must match POS build below)
// //   const slW = 14.0;
// //   const qtyW = 36.0;
// //   const uomW = 22.0;
// //   final nameColW = (printableWidth - slW - qtyW - uomW).clamp(55.0, 9999.0);
// //
// //   final nameCharsPerLine =
// //   (nameColW / charW(bodySize)).floor().clamp(10, 75);
// //
// //   // customer wrapped lines
// //   final customerLines = _wrapLineCount(report.customer, bodyCharsPerLine);
// //
// //   // ✅ trip & driver wrapped lines (because we print them)
// //   final tripLine = "Trip: ${_tripText(report).isEmpty ? '-' : _tripText(report)}";
// //   final driverLine =
// //       "Driver: ${_driverText(report).isEmpty ? '-' : _driverText(report)}";
// //
// //   final tripLines = _wrapLineCount(tripLine, bodyCharsPerLine);
// //   final driverLines = _wrapLineCount(driverLine, bodyCharsPerLine);
// //
// //   // items wrapped lines
// //   double itemsHeight = 0;
// //   for (final it in report.items) {
// //     final nameLines = _wrapLineCount(it.name, nameCharsPerLine);
// //     itemsHeight += (bodyLH * nameLines) + 4;
// //   }
// //
// //   // Now compute total content height (tight)
// //   double h = 0;
// //
// //   // title + divider + small gaps
// //   h += titleLH;
// //   h += 4;
// //   h += 3;
// //
// //   // printed/org lines
// //   h += bodyLH * 2;
// //
// //   // customer label + wrapped customer
// //   h += 2;
// //   h += bodyLH; // "To ORG:" label
// //   h += bodyLH * customerLines;
// //
// //   // ✅ trip + driver lines (after To ORG)
// //   h += 2;
// //   h += bodyLH * tripLines;
// //   h += bodyLH * driverLines;
// //
// //   // del no / date / copy
// //   h += 4;
// //   h += bodyLH * 3;
// //
// //   // divider
// //   h += 3;
// //
// //   // header row + divider
// //   h += bodyLH;
// //   h += 3;
// //
// //   // items
// //   h += itemsHeight;
// //
// //   // divider + totals
// //   h += 3;
// //   h += totalsLH * 2;
// //
// //   // QR block space (tight)
// //   h += 4;
// //   h += 30 * PdfPageFormat.mm; // QR size estimate
// //   h += 6;
// //
// //   // gap + signature row + bottom gap
// //   h += 8;
// //   h += bodyLH;
// //   h += 6;
// //
// //   // add margins top+bottom
// //   h += margin * 2;
// //
// //   // clamp
// //   h = h.clamp(160 * PdfPageFormat.mm, 1200 * PdfPageFormat.mm);
// //
// //   return PdfPageFormat(width, h, marginAll: 0);
// // }
// //
// // /// ---------------------------
// // /// PDF BUILDER (A4 + POS80 + QR) ✅ Trip printed in A4 & POS
// // /// ---------------------------
// // Future<Uint8List> buildIsoShipmentPdf(
// //     ShipmentReport report, {
// //       required PrintTarget target,
// //     }) async {
// //   final doc = pw.Document();
// //
// //   pw.TextStyle t(double size, {bool bold = false}) => pw.TextStyle(
// //     fontSize: size,
// //     font: bold ? pw.Font.helveticaBold() : pw.Font.helvetica(),
// //   );
// //
// //   num totalQty = 0;
// //   for (final it in report.items) {
// //     totalQty += it.qty;
// //   }
// //
// //   final printedFmt =
// //   DateFormat("dd/MM/yy 'at' hh:mm:ss a").format(report.printedOn);
// //   final delDateFmt =
// //   DateFormat("dd-MMM-yyyy HH:mm:ss").format(report.delDate).toUpperCase();
// //
// //   final qrData = buildShipmentQrData(report);
// //
// //   final tripTxt = _tripText(report);
// //   final driverTxt = _driverText(report);
// //
// //   if (target == PrintTarget.a4) {
// //     /// ---------------- A4 ----------------
// //     doc.addPage(
// //       pw.MultiPage(
// //         pageFormat: PdfPageFormat.a4,
// //         margin: const pw.EdgeInsets.all(18),
// //         footer: (ctx) => pw.Align(
// //           alignment: pw.Alignment.center,
// //           child: pw.Text(
// //             "page ${ctx.pageNumber} of ${ctx.pagesCount}",
// //             style: t(9),
// //           ),
// //         ),
// //         build: (ctx) => [
// //           pw.Row(
// //             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //             children: [
// //               pw.Text(report.printedId, style: t(10, bold: true)),
// //               pw.Text("Printed On $printedFmt", style: t(10)),
// //             ],
// //           ),
// //           pw.SizedBox(height: 6),
// //           pw.Center(
// //             child: pw.Text("Intransit Shipment Print", style: t(12, bold: true)),
// //           ),
// //           pw.SizedBox(height: 10),
// //
// //           pw.Text("From ORG : ${report.org}", style: t(10)),
// //           pw.SizedBox(height: 4),
// //           pw.Text("To ORG : ${report.customer}", style: t(10)),
// //
// //           // ✅ Trip info (A4)
// //           pw.SizedBox(height: 6),
// //           pw.Text("Trip : ${tripTxt.isEmpty ? '-' : tripTxt}", style: t(10)),
// //           // pw.SizedBox(height: 4),
// //           // pw.Text("Driver : ${driverTxt.isEmpty ? '-' : driverTxt}", style: t(10)),
// //
// //           pw.SizedBox(height: 10),
// //           pw.Table(
// //             columnWidths: const {
// //               0: pw.FixedColumnWidth(60),
// //               1: pw.FixedColumnWidth(10),
// //               2: pw.FlexColumnWidth(),
// //             },
// //             children: [
// //               pw.TableRow(children: [
// //                 pw.Text("Shipment No", style: t(10)),
// //                 pw.Text(":", style: t(10)),
// //                 pw.Text(report.delNo, style: t(10)),
// //               ]),
// //               pw.TableRow(children: [
// //                 pw.Padding(
// //                   padding: const pw.EdgeInsets.only(top: 2),
// //                   child: pw.Text("Shipment Date", style: t(10)),
// //                 ),
// //                 pw.Padding(
// //                   padding: const pw.EdgeInsets.only(top: 2),
// //                   child: pw.Text(":", style: t(10)),
// //                 ),
// //                 pw.Padding(
// //                   padding: const pw.EdgeInsets.only(top: 2),
// //                   child: pw.Text(delDateFmt, style: t(10)),
// //                 ),
// //               ]),
// //             ],
// //           ),
// //           pw.SizedBox(height: 6),
// //           pw.Text("Copy : ${report.copyText}", style: t(10)),
// //           pw.SizedBox(height: 10),
// //           pw.Table(
// //             border: pw.TableBorder.symmetric(
// //               inside: const pw.BorderSide(width: 0.5),
// //               outside: const pw.BorderSide(width: 0.8),
// //             ),
// //             columnWidths: const {
// //               0: pw.FixedColumnWidth(25),
// //               1: pw.FlexColumnWidth(),
// //               2: pw.FixedColumnWidth(55),
// //               3: pw.FixedColumnWidth(45),
// //             },
// //             children: [
// //               pw.TableRow(
// //                 decoration: const pw.BoxDecoration(color: PdfColors.grey200),
// //                 children: [
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Text("SL", style: t(10, bold: true)),
// //                   ),
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Text("ITEM_NAME", style: t(10, bold: true)),
// //                   ),
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Align(
// //                       alignment: pw.Alignment.centerRight,
// //                       child: pw.Text("QTY ", style: t(10, bold: true)),
// //                     ),
// //                   ),
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Text("UOM", style: t(10, bold: true)),
// //                   ),
// //                 ],
// //               ),
// //               ...report.items.map((it) {
// //                 return pw.TableRow(children: [
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Text("${it.sl}", style: t(10)),
// //                   ),
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Text(it.name, style: t(10)),
// //                   ),
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Align(
// //                       alignment: pw.Alignment.centerRight,
// //                       child: pw.Text("${it.qty} ", style: t(10)),
// //                     ),
// //                   ),
// //                   pw.Padding(
// //                     padding: const pw.EdgeInsets.all(4),
// //                     child: pw.Text(it.uom, style: t(10)),
// //                   ),
// //                 ]);
// //               }),
// //             ],
// //           ),
// //           pw.SizedBox(height: 6),
// //           pw.Text(
// //             "T.Qty: $totalQty",
// //             style: t(10),
// //           ),
// //           pw.SizedBox(height: 18),
// //           pw.Row(
// //             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //             children: [
// //               pw.Text("Check By", style: t(10)),
// //               pw.Text("Approve By", style: t(10)),
// //             ],
// //           ),
// //
// //           // ✅ QR at the very end (A4)
// //           pw.SizedBox(height: 16),
// //           pw.Center(
// //             child: pw.BarcodeWidget(
// //               barcode: pw.Barcode.qrCode(),
// //               data: qrData,
// //               width: 38 * PdfPageFormat.mm,
// //               height: 38 * PdfPageFormat.mm,
// //             ),
// //           ),
// //           pw.SizedBox(height: 6),
// //           pw.Center(child: pw.Text("Scan QR", style: t(9))),
// //         ],
// //       ),
// //     );
// //
// //     return doc.save();
// //   }
// //
// //   /// ---------------- POS (SAFE WIDTH + QR) ----------------
// //   final posFormat = _pos80FormatFor(report);
// //
// //   doc.addPage(
// //     pw.MultiPage(
// //       pageFormat: posFormat,
// //       margin: const pw.EdgeInsets.all(8),
// //       build: (ctx) => [
// //         pw.Center(
// //           child: pw.Text("Intransit Shipment Print", style: t(10, bold: true)),
// //         ),
// //         pw.SizedBox(height: 4),
// //         pw.Divider(thickness: 0.7),
// //
// //         pw.Text("Printed: $printedFmt", style: t(8)),
// //         pw.Text("From ORG: ${report.org}", style: t(8)),
// //         pw.SizedBox(height: 2),
// //
// //         pw.Text("To ORG:", style: t(8, bold: true)),
// //         pw.Text(report.customer, style: t(8)),
// //
// //         // ✅ Trip info (POS)
// //         pw.SizedBox(height: 2),
// //         pw.Text("Trip: ${tripTxt.isEmpty ? '-' : tripTxt}", style: t(8)),
// //         // pw.Text("Driver: ${driverTxt.isEmpty ? '-' : driverTxt}", style: t(8)),
// //
// //         pw.SizedBox(height: 4),
// //         pw.Text("Shipment No: ${report.delNo}", style: t(8)),
// //         pw.Text("Shipment Date  : $delDateFmt", style: t(8)),
// //         pw.Text("Copy  : ${report.copyText}", style: t(8)),
// //         pw.Divider(thickness: 0.7),
// //
// //         // Header row (must match widths used in format calc)
// //         pw.Row(
// //           children: [
// //             pw.SizedBox(
// //                 width: 14, child: pw.Text("SL", style: t(8, bold: true))),
// //             pw.Expanded(child: pw.Text("ITEM", style: t(8, bold: true))),
// //             pw.SizedBox(
// //               width: 36,
// //               child: pw.Align(
// //                 alignment: pw.Alignment.centerRight,
// //                 child: pw.Text("QTY ", style: t(8, bold: true)),
// //               ),
// //             ),
// //             pw.SizedBox(
// //                 width: 22, child: pw.Text("UOM", style: t(8, bold: true))),
// //           ],
// //         ),
// //         pw.SizedBox(height: 2),
// //         pw.Divider(thickness: 0.5),
// //
// //         // Items
// //         ...report.items.map((it) {
// //           return pw.Padding(
// //             padding: const pw.EdgeInsets.only(bottom: 4),
// //             child: pw.Row(
// //               crossAxisAlignment: pw.CrossAxisAlignment.start,
// //               children: [
// //                 pw.SizedBox(width: 14, child: pw.Text("${it.sl}", style: t(8))),
// //                 pw.Expanded(
// //                   child: pw.Text(it.name, style: t(8), softWrap: true),
// //                 ),
// //                 pw.SizedBox(
// //                   width: 36,
// //                   child: pw.Align(
// //                     alignment: pw.Alignment.topRight,
// //                     child: pw.Text("${it.qty} ", style: t(8)),
// //                   ),
// //                 ),
// //                 pw.SizedBox(width: 22, child: pw.Text(it.uom, style: t(8))),
// //               ],
// //             ),
// //           );
// //         }),
// //
// //         pw.Divider(thickness: 0.7),
// //         pw.Text("Total Qty: $totalQty", style: t(9, bold: true)),
// //         pw.SizedBox(height: 6),
// //
// //         // ✅ QR at the very end (POS)
// //         pw.Center(
// //           child: pw.BarcodeWidget(
// //             barcode: pw.Barcode.qrCode(),
// //             data: qrData,
// //             width: 28 * PdfPageFormat.mm,
// //             height: 28 * PdfPageFormat.mm,
// //           ),
// //         ),
// //         pw.SizedBox(height: 4),
// //         pw.Center(child: pw.Text("Scan QR", style: t(7))),
// //
// //         pw.SizedBox(height: 8),
// //         pw.Row(
// //           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //           children: [
// //             pw.Text("Check By", style: t(8)),
// //             pw.Text("Approve By", style: t(8)),
// //           ],
// //         ),
// //       ],
// //     ),
// //   );
// //
// //   return doc.save();
// // }
// //
// // /// ---------------------------
// // /// PAGE: A4/POS selector + Preview + Print/Share
// // /// ---------------------------
// //
// //
// //
// //
// //
// //
// //
// //
// // class IsoShipmentPdfPage extends StatefulWidget {
// //   const IsoShipmentPdfPage({
// //     super.key,
// //     required this.report,
// //     this.initialTarget = PrintTarget.a4,
// //   });
// //
// //   final ShipmentReport report;
// //   final PrintTarget initialTarget;
// //
// //   @override
// //   State<IsoShipmentPdfPage> createState() => _IsoShipmentPdfPageState();
// // }
// //
// // class _IsoShipmentPdfPageState extends State<IsoShipmentPdfPage> {
// //   late PrintTarget _target;
// //   late Future<Uint8List> _pdfFuture;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _target = widget.initialTarget;
// //     _pdfFuture = _generatePdf();
// //   }
// //
// //   Future<Uint8List> _generatePdf() async {
// //     try {
// //       debugPrint("PDF generate start => target=$_target");
// //       debugPrint("PDF items count => ${widget.report.items.length}");
// //       debugPrint("PDF delNo => ${widget.report.delNo}");
// //       debugPrint("PDF org => ${widget.report.org}");
// //       debugPrint("PDF customer => ${widget.report.customer}");
// //
// //       final bytes = await buildIsoShipmentPdf(
// //         widget.report,
// //         target: _target,
// //       );
// //
// //       debugPrint("PDF generate success => bytes=${bytes.length}");
// //       return bytes;
// //     } catch (e, st) {
// //       debugPrint("PDF generate error => $e");
// //       debugPrint("$st");
// //       rethrow;
// //     }
// //   }
// //
// //   void _reloadPdf() {
// //     setState(() {
// //       _pdfFuture = _generatePdf();
// //     });
// //   }
// //
// //   String get _targetLabel =>
// //       _target == PrintTarget.a4 ? "A4" : "POS (Safe Width + QR)";
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text("IoT Shipment PDF - $_targetLabel"),
// //         actions: [
// //           PopupMenuButton<PrintTarget>(
// //             tooltip: "Select Print Type",
// //             icon: const Icon(Icons.tune),
// //             onSelected: (v) {
// //               setState(() {
// //                 _target = v;
// //                 _pdfFuture = _generatePdf();
// //               });
// //             },
// //             itemBuilder: (ctx) => const [
// //               PopupMenuItem(
// //                 value: PrintTarget.a4,
// //                 child: Text("A4 Page"),
// //               ),
// //               PopupMenuItem(
// //                 value: PrintTarget.pos80,
// //                 child: Text("POS 80mm (Safe Width + QR)"),
// //               ),
// //             ],
// //           ),
// //           IconButton(
// //             tooltip: "Reload",
// //             icon: const Icon(Icons.refresh),
// //             onPressed: _reloadPdf,
// //           ),
// //         ],
// //       ),
// //       body: FutureBuilder<Uint8List>(
// //         future: _pdfFuture,
// //         builder: (context, snapshot) {
// //           if (snapshot.connectionState == ConnectionState.waiting) {
// //             return const Center(
// //               child: CircularProgressIndicator(),
// //             );
// //           }
// //
// //           if (snapshot.hasError) {
// //             return Center(
// //               child: Padding(
// //                 padding: const EdgeInsets.all(16),
// //                 child: Text(
// //                   "PDF generate failed:\n${snapshot.error}",
// //                   textAlign: TextAlign.center,
// //                   style: const TextStyle(
// //                     color: Colors.red,
// //                     fontSize: 14,
// //                     fontWeight: FontWeight.w600,
// //                   ),
// //                 ),
// //               ),
// //             );
// //           }
// //
// //           final bytes = snapshot.data!;
// //           return PdfPreview(
// //             build: (format) async => bytes,
// //             canChangePageFormat: _target == PrintTarget.a4,
// //             canChangeOrientation: false,
// //             allowPrinting: true,
// //             allowSharing: true,
// //             onPrinted: (context) {
// //               debugPrint("PDF printed");
// //             },
// //             onShared: (context) {
// //               debugPrint("PDF shared");
// //             },
// //             actions: [
// //               PdfPreviewAction(
// //                 icon: const Icon(Icons.print),
// //                 onPressed: (context, build, pageFormat) async {
// //                   await Printing.layoutPdf(
// //                     onLayout: (_) async => bytes,
// //                   );
// //                 },
// //               ),
// //               PdfPreviewAction(
// //                 icon: const Icon(Icons.share),
// //                 onPressed: (context, build, pageFormat) async {
// //                   await Printing.sharePdf(
// //                     bytes: bytes,
// //                     filename: _target == PrintTarget.a4
// //                         ? "iso_shipment_a4_qr.pdf"
// //                         : "iso_shipment_pos80_qr.pdf",
// //                   );
// //                 },
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }
//
//
//
//
//
//
//
//
//
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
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
//   // ✅ Trip Info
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
//     this.tripNo,
//     this.tripName,
//     this.driverId,
//   });
// }
//
// enum PrintTarget { a4, pos80 }
//
// /// ---------------------------
// /// Trip helpers
// /// ---------------------------
// String _tStr(String? v) => (v ?? "").toString().trim();
//
// String _tripText(ShipmentReport r) {
//   final no = _tStr(r.tripNo);
//   final name = _tStr(r.tripName);
//
//   if (no.isEmpty && name.isEmpty) return "";
//   if (no.isNotEmpty && name.isNotEmpty) {
//     // avoid duplicate like same value
//     if (no == name) return no;
//     return name;
//   }
//   return no.isNotEmpty ? no : name;
// }
//
// String _driverText(ShipmentReport r) => _tStr(r.driverId);
//
// /// ---------------------------
// /// QR DATA BUILDER (JSON)  ✅ Trip added
// /// ---------------------------
// String buildShipmentQrData(ShipmentReport r) {
//   final map = <String, dynamic>{
//     "printedOn": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.printedOn),
//     "org": r.org,
//     "customer": r.customer,
//     "delNo": r.delNo,
//     "delDate": DateFormat("yyyy-MM-dd HH:mm:ss").format(r.delDate),
//     "copyText": r.copyText,
//   };
//
//   final trip = _tripText(r);
//   final driver = _driverText(r);
//
//   if (trip.isNotEmpty) map["trip"] = trip;
//   if (driver.isNotEmpty) map["driverId"] = driver;
//
//   return jsonEncode(map);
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
// /// POS custom pageFormat (SAFE WIDTH + TIGHT HEIGHT) ✅ Trip height added
// /// ---------------------------
// PdfPageFormat _pos80FormatFor(ShipmentReport report) {
//   // ✅ Most 80mm printers printable width ~72-76mm.
//   // Using 70mm avoids right-side clipping.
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
//   const qtyW = 36.0;
//   const uomW = 22.0;
//   final nameColW = (printableWidth - slW - qtyW - uomW).clamp(55.0, 9999.0);
//
//   final nameCharsPerLine =
//   (nameColW / charW(bodySize)).floor().clamp(10, 75);
//
//   // customer wrapped lines
//   final customerLines = _wrapLineCount(report.customer, bodyCharsPerLine);
//
//   // ✅ trip & driver wrapped lines (because we print them)
//   final tripLine = "Trip: ${_tripText(report).isEmpty ? '-' : _tripText(report)}";
//   final driverLine =
//       "Driver: ${_driverText(report).isEmpty ? '-' : _driverText(report)}";
//
//   final tripLines = _wrapLineCount(tripLine, bodyCharsPerLine);
//   final driverLines = _wrapLineCount(driverLine, bodyCharsPerLine);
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
//   h += bodyLH; // "To ORG:" label
//   h += bodyLH * customerLines;
//
//   // ✅ trip + driver lines (after To ORG)
//   h += 2;
//   h += bodyLH * tripLines;
//   h += bodyLH * driverLines;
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
// /// PDF BUILDER (A4 + POS80 + QR) ✅ Trip printed in A4 & POS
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
//   final tripTxt = _tripText(report);
//   final driverTxt = _driverText(report);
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
//             child: pw.Text("Intransit Shipment Print", style: t(12, bold: true)),
//           ),
//           pw.SizedBox(height: 10),
//
//           pw.Text("From ORG : ${report.org}", style: t(10)),
//           pw.SizedBox(height: 4),
//           pw.Text("To ORG : ${report.customer}", style: t(10)),
//
//           // ✅ Trip info (A4)
//           pw.SizedBox(height: 6),
//           pw.Text("Trip : ${tripTxt.isEmpty ? '-' : tripTxt}", style: t(10)),
//           // pw.SizedBox(height: 4),
//           // pw.Text("Driver : ${driverTxt.isEmpty ? '-' : driverTxt}", style: t(10)),
//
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
//           child: pw.Text("Intransit Shipment Print", style: t(10, bold: true)),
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
//         // ✅ Trip info (POS)
//         pw.SizedBox(height: 2),
//         pw.Text("Trip: ${tripTxt.isEmpty ? '-' : tripTxt}", style: t(8)),
//         // pw.Text("Driver: ${driverTxt.isEmpty ? '-' : driverTxt}", style: t(8)),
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
//             pw.SizedBox(
//                 width: 14, child: pw.Text("SL", style: t(8, bold: true))),
//             pw.Expanded(child: pw.Text("ITEM", style: t(8, bold: true))),
//             pw.SizedBox(
//               width: 36,
//               child: pw.Align(
//                 alignment: pw.Alignment.centerRight,
//                 child: pw.Text("QTY ", style: t(8, bold: true)),
//               ),
//             ),
//             pw.SizedBox(
//                 width: 22, child: pw.Text("UOM", style: t(8, bold: true))),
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
//         pw.Text("Total Qty: $totalQty", style: t(9, bold: true)),
//         pw.SizedBox(height: 6),
//
//         // ✅ QR at the very end (POS)
//         pw.Center(
//           child: pw.BarcodeWidget(
//             barcode: pw.Barcode.qrCode(),
//             data: qrData,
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
// /// API HELPERS
// /// ---------------------------
//
// String _apiNormKey(String value) =>
//     value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
//
// String? _apiReadAnyKey(
//     Map<dynamic, dynamic> map,
//     List<String> candidates,
//     ) {
//   final normalizedCandidates = candidates.map(_apiNormKey).toSet();
//
//   for (final entry in map.entries) {
//     final normalizedKey = _apiNormKey(entry.key.toString());
//
//     if (!normalizedCandidates.contains(normalizedKey)) {
//       continue;
//     }
//
//     final value = entry.value;
//     if (value == null) continue;
//
//     final text = value.toString().trim();
//     if (text.isEmpty || text.toLowerCase() == 'null') continue;
//
//     return text;
//   }
//
//   return null;
// }
//
// dynamic _apiSafeJsonDecode(String body) {
//   final trimmed = body.trim();
//
//   if (trimmed.isEmpty) {
//     throw const FormatException("Empty response");
//   }
//
//   final lower = trimmed.toLowerCase();
//
//   if (lower.startsWith('<!doctype') ||
//       lower.startsWith('<html') ||
//       lower.contains('<html')) {
//     throw const FormatException(
//       "Server returned HTML instead of JSON",
//     );
//   }
//
//   try {
//     return jsonDecode(trimmed);
//   } catch (_) {}
//
//   final objectStart = trimmed.indexOf('{');
//   final objectEnd = trimmed.lastIndexOf('}');
//
//   if (objectStart != -1 &&
//       objectEnd != -1 &&
//       objectEnd > objectStart) {
//     try {
//       return jsonDecode(
//         trimmed.substring(objectStart, objectEnd + 1),
//       );
//     } catch (_) {}
//   }
//
//   final arrayStart = trimmed.indexOf('[');
//   final arrayEnd = trimmed.lastIndexOf(']');
//
//   if (arrayStart != -1 &&
//       arrayEnd != -1 &&
//       arrayEnd > arrayStart) {
//     return jsonDecode(
//       trimmed.substring(arrayStart, arrayEnd + 1),
//     );
//   }
//
//   throw FormatException(
//     "Invalid JSON response: "
//         "${trimmed.substring(0, trimmed.length > 160 ? 160 : trimmed.length)}",
//   );
// }
//
// List<Map<String, dynamic>> _apiCollectMaps(dynamic value) {
//   final result = <Map<String, dynamic>>[];
//
//   void walk(dynamic node) {
//     if (node is Map) {
//       final converted = Map<String, dynamic>.from(node);
//       result.add(converted);
//
//       for (final child in converted.values) {
//         if (child is Map || child is List) {
//           walk(child);
//         }
//       }
//       return;
//     }
//
//     if (node is List) {
//       for (final child in node) {
//         walk(child);
//       }
//     }
//   }
//
//   walk(value);
//   return result;
// }
//
// String _apiFirstText(
//     Iterable<Map<String, dynamic>> maps,
//     List<String> keys,
//     ) {
//   for (final map in maps) {
//     final value = _apiReadAnyKey(map, keys);
//
//     if (value != null && value.trim().isNotEmpty) {
//       return value.trim();
//     }
//   }
//
//   return "";
// }
//
// num _apiReadNum(
//     Map<String, dynamic> map,
//     List<String> keys,
//     ) {
//   final value = _apiReadAnyKey(map, keys);
//
//   if (value == null || value.trim().isEmpty) {
//     return 0;
//   }
//
//   return num.tryParse(value.replaceAll(',', '').trim()) ?? 0;
// }
//
// DateTime _apiParseDate(String? value) {
//   if (value == null || value.trim().isEmpty) {
//     return DateTime.now();
//   }
//
//   final text = value.trim();
//
//   final direct = DateTime.tryParse(text);
//   if (direct != null) return direct;
//
//   final normalized = text.replaceFirst(' ', 'T');
//   final normalizedDate = DateTime.tryParse(normalized);
//   if (normalizedDate != null) return normalizedDate;
//
//   const formats = <String>[
//     'dd-MMM-yyyy HH:mm:ss',
//     'dd-MMM-yyyy hh:mm:ss a',
//     'dd/MM/yyyy HH:mm:ss',
//     'dd/MM/yyyy',
//     'yyyy-MM-dd HH:mm:ss',
//     'yyyy-MM-dd',
//   ];
//
//   for (final pattern in formats) {
//     try {
//       return DateFormat(pattern).parse(text);
//     } catch (_) {}
//   }
//
//   return DateTime.now();
// }
//
// String _apiJoinCodeName(
//     String code,
//     String name,
//     ) {
//   final c = code.trim();
//   final n = name.trim();
//
//   if (c.isNotEmpty && n.isNotEmpty) {
//     if (c == n) return c;
//
//     final normalizedName = n.toUpperCase();
//     final normalizedCode = c.toUpperCase();
//
//     if (normalizedName.startsWith('$normalizedCode-') ||
//         normalizedName.startsWith('$normalizedCode -') ||
//         normalizedName.startsWith('$normalizedCode ')) {
//       return n;
//     }
//
//     return "$c - $n";
//   }
//
//   if (c.isNotEmpty) return c;
//   if (n.isNotEmpty) return n;
//
//   return "-";
// }
//
// /// ---------------------------
// /// PAGE: API -> ShipmentReport -> A4/POS Preview
// /// ---------------------------
// class IsoShipmentPdfPage extends StatefulWidget {
//   const IsoShipmentPdfPage({
//     super.key,
//     required this.userId,
//     required this.shipmentNo,
//     this.initialTarget = PrintTarget.a4,
//   });
//
//   /// Logged-in user id.
//   /// Example: 506618
//   final String userId;
//
//   /// Current successfully transected shipment number.
//   /// The print API currently accepts userid only, so this value is used
//   /// to select the correct shipment if the API returns multiple shipments.
//   final int shipmentNo;
//
//   final PrintTarget initialTarget;
//
//   @override
//   State<IsoShipmentPdfPage> createState() =>
//       _IsoShipmentPdfPageState();
// }
//
// class _IsoShipmentPdfPageState
//     extends State<IsoShipmentPdfPage> {
//   late PrintTarget _target;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   late Future<ShipmentReport> _reportFuture;
//
//   // Prevent duplicate print-status POST calls for the same PDF page.
//   bool _isUpdatingPrintStatus = false;
//   bool _printStatusUpdated = false;
//
//   static const List<String> _shipmentKeys = [
//     'SHIPMENT_NO',
//     'shipment_no',
//     'SHIPMENT_NUMBER',
//     'shipment_number',
//     'Shipment No',
//     'DEL_NO',
//     'del_no',
//   ];
//
//   static const List<String> _itemCodeKeys = [
//     'ITEM_CODE',
//     'item_code',
//     'ITEMCODE',
//     'itemcode',
//     'SEGMENT1',
//   ];
//
//   static const List<String> _itemNameKeys = [
//     'ITEM_NAME',
//     'item_name',
//     'ITEM_DESCRIPTION',
//     'item_description',
//     'DESCRIPTION',
//     'description',
//     'ITEM',
//     'item',
//   ];
//
//   static const List<String> _qtyKeys = [
//     'SHIPMENT_QTY',
//     'shipment_qty',
//     'QTY',
//     'qty',
//     'QUANTITY',
//     'quantity',
//     'DELIVER_QTY',
//     'deliver_qty',
//     'TRANSACTION_QUANTITY',
//     'transaction_quantity',
//     'GOOD_QTY',
//     'good_qty',
//   ];
//
//   static const List<String> _uomKeys = [
//     'UOM',
//     'uom',
//     'UOM_CODE',
//     'uom_code',
//     'PRIMARY_UOM_CODE',
//     'primary_uom_code',
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//
//     _target = widget.initialTarget;
//
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//
//     _baseUrl = _config.baseUrl.replaceAll(
//       RegExp(r'/$'),
//       '',
//     );
//
//     debugPrint(
//       "✅ PDF PAGE DYNAMIC BASE URL => $_baseUrl",
//     );
//
//     _reportFuture = _fetchShipmentReportWithRetry();
//   }
//
//   Uri _u(
//       String path, {
//         Map<String, dynamic>? query,
//       }) {
//     final safePath =
//     path.startsWith('/') ? path : '/$path';
//
//     final uri = Uri.parse(
//       "$_baseUrl$safePath",
//     );
//
//     if (query == null) {
//       return uri;
//     }
//
//     return uri.replace(
//       queryParameters: query.map(
//             (key, value) => MapEntry(
//           key,
//           value.toString(),
//         ),
//       ),
//     );
//   }
//
//   Future<ShipmentReport>
//   _fetchShipmentReportWithRetry() async {
//     Object? lastError;
//
//     for (int attempt = 1; attempt <= 3; attempt++) {
//       try {
//         debugPrint(
//           "🖨️ SHIPMENT PRINT API ATTEMPT => $attempt",
//         );
//
//         return await _fetchShipmentReport();
//       } catch (e) {
//         lastError = e;
//
//         debugPrint(
//           "❌ SHIPMENT PRINT ATTEMPT $attempt FAILED => $e",
//         );
//
//         if (attempt < 3) {
//           await Future.delayed(
//             Duration(
//               milliseconds: 600 * attempt,
//             ),
//           );
//         }
//       }
//     }
//
//     throw Exception(
//       "Unable to load shipment print data. "
//           "${lastError ?? ''}",
//     );
//   }
//
//   Future<ShipmentReport> _fetchShipmentReport() async {
//     final userId = widget.userId.trim();
//     final expectedShipmentNo = widget.shipmentNo.toString().trim();
//
//     if (userId.isEmpty) {
//       throw Exception(
//         "User ID is empty. Unable to load print data.",
//       );
//     }
//
//     final uri = _u(
//       '/ords/rpro/invtran/userqr_shipment_print',
//       query: {
//         'userid': userId,
//       },
//     );
//
//     debugPrint("==========================================");
//     debugPrint("🖨️ SHIPMENT PRINT API START");
//     debugPrint("METHOD      => GET");
//     debugPrint("BASE URL    => $_baseUrl");
//     debugPrint("URL         => $uri");
//     debugPrint("USER ID     => $userId");
//     debugPrint("SHIPMENT NO => $expectedShipmentNo");
//     debugPrint("==========================================");
//
//     final response = await http.get(
//       uri,
//       headers: const {
//         'Accept': 'application/json',
//       },
//     );
//
//     final body = utf8.decode(response.bodyBytes).trim();
//
//     debugPrint("==========================================");
//     debugPrint("🖨️ SHIPMENT PRINT API RESPONSE");
//     debugPrint("HTTP STATUS => ${response.statusCode}");
//     debugPrint(
//       "BODY        => "
//           "${body.length > 5000 ? body.substring(0, 5000) : body}",
//     );
//     debugPrint("==========================================");
//
//     if (response.statusCode < 200 ||
//         response.statusCode >= 300) {
//       throw Exception(
//         "Shipment print API failed: "
//             "HTTP ${response.statusCode} => $body",
//       );
//     }
//
//     final decoded = _apiSafeJsonDecode(body);
//
//     if (decoded is! Map) {
//       throw Exception(
//         "Invalid shipment print response format.",
//       );
//     }
//
//     final root = Map<String, dynamic>.from(decoded);
//
//     // ========================================================
//     // API RESPONSE:
//     // {
//     //   "status_code": 200,
//     //   "message": "Successfully fetched.",
//     //   "user_shipment_data": [...]
//     // }
//     // ========================================================
//     final statusCodeRaw = root['status_code'];
//
//     final statusCode = statusCodeRaw is int
//         ? statusCodeRaw
//         : int.tryParse(statusCodeRaw?.toString() ?? '');
//
//     final message =
//     (root['message'] ?? '').toString().trim();
//
//     if (statusCode != null && statusCode != 200) {
//       throw Exception(
//         message.isNotEmpty
//             ? message
//             : "Shipment print API returned status_code=$statusCode",
//       );
//     }
//
//     final rawShipmentData = root['user_shipment_data'];
//
//     if (rawShipmentData is! List) {
//       throw Exception(
//         "user_shipment_data not found in shipment print response.",
//       );
//     }
//
//     final allRows = rawShipmentData
//         .whereType<Map>()
//         .map(
//           (e) => Map<String, dynamic>.from(e),
//     )
//         .toList();
//
//     if (allRows.isEmpty) {
//       throw Exception(
//         "No shipment data found for user $userId.",
//       );
//     }
//
//     // ========================================================
//     // API returns multiple shipments for the same user.
//     // Only the shipment that was just transected must be printed.
//     // ========================================================
//     final shipmentRows = allRows.where((row) {
//       final apiShipmentNo =
//       (row['SHIPMENT_NUMBER'] ?? '')
//           .toString()
//           .trim();
//
//       return apiShipmentNo == expectedShipmentNo;
//     }).toList();
//
//     if (shipmentRows.isEmpty) {
//       final availableShipmentNos = allRows
//           .map(
//             (row) =>
//             (row['SHIPMENT_NUMBER'] ?? '')
//                 .toString()
//                 .trim(),
//       )
//           .where((e) => e.isNotEmpty)
//           .toSet()
//           .join(', ');
//
//       throw Exception(
//         "Print data for Shipment $expectedShipmentNo "
//             "was not found."
//             "${availableShipmentNos.isNotEmpty ? " Available: $availableShipmentNos" : ""}",
//       );
//     }
//
//     final first = shipmentRows.first;
//
//     final shipmentNo =
//     (first['SHIPMENT_NUMBER'] ?? expectedShipmentNo)
//         .toString()
//         .trim();
//
//     final fromOrg =
//     (first['FROM_ORG_CODE'] ?? '-')
//         .toString()
//         .trim();
//
//     final toOrg =
//     (first['TO_ORG_CODE'] ?? '-')
//         .toString()
//         .trim();
//
//     final transactionDate =
//     (first['TRANSACTION_DATE'] ?? '')
//         .toString()
//         .trim();
//
//     final items = <ShipmentItem>[];
//
//     for (int i = 0; i < shipmentRows.length; i++) {
//       final row = shipmentRows[i];
//
//       final itemCode =
//       (row['ITEM_CODE'] ?? '')
//           .toString()
//           .trim();
//
//       final itemDescription =
//       (row['ITEM_DESCRIPTION'] ?? '')
//           .toString()
//           .trim();
//
//       final apiItemName =
//       (row['ITEM_NAME'] ?? '')
//           .toString()
//           .trim();
//
//       // ITEM_NAME in your API already contains:
//       // "751521 - Proton M56S wireless mouse"
//       String displayName;
//
//       if (apiItemName.isNotEmpty) {
//         displayName = apiItemName;
//       } else if (itemCode.isNotEmpty &&
//           itemDescription.isNotEmpty) {
//         displayName = "$itemCode - $itemDescription";
//       } else if (itemDescription.isNotEmpty) {
//         displayName = itemDescription;
//       } else if (itemCode.isNotEmpty) {
//         displayName = itemCode;
//       } else {
//         displayName = "-";
//       }
//
//       // IMPORTANT:
//       // Quantity key from actual API response is SHIPMENT_QTY.
//       final qtyRaw = row['SHIPMENT_QTY'];
//
//       final num qty = qtyRaw is num
//           ? qtyRaw
//           : num.tryParse(
//         qtyRaw?.toString().trim() ?? '',
//       ) ??
//           0;
//
//       final uom =
//       (row['UOM_CODE'] ?? '-')
//           .toString()
//           .trim();
//
//       items.add(
//         ShipmentItem(
//           sl: i + 1,
//           name: displayName,
//           qty: qty,
//           uom: uom.isNotEmpty ? uom : "-",
//         ),
//       );
//     }
//
//     if (items.isEmpty) {
//       throw Exception(
//         "No shipment item found for Shipment $shipmentNo.",
//       );
//     }
//
//     final report = ShipmentReport(
//       printedId: "Shipment No: $shipmentNo",
//       printedOn: DateTime.now(),
//       org: fromOrg.isNotEmpty ? fromOrg : "-",
//       customer: toOrg.isNotEmpty ? toOrg : "-",
//       delNo: shipmentNo,
//       delDate: _apiParseDate(transactionDate),
//       copyText: "ORIGINAL",
//       items: items,
//
//       // These fields are not present in the current API response.
//       tripNo: null,
//       tripName: null,
//       driverId: null,
//     );
//
//     debugPrint("==========================================");
//     debugPrint("✅ PRINT REPORT CREATED FROM EXACT API");
//     debugPrint("SHIPMENT => ${report.delNo}");
//     debugPrint("FROM     => ${report.org}");
//     debugPrint("TO       => ${report.customer}");
//     debugPrint("DATE     => $transactionDate");
//     debugPrint("ITEMS    => ${report.items.length}");
//
//     for (final item in report.items) {
//       debugPrint(
//         "ITEM => ${item.sl} | ${item.name} | "
//             "QTY=${item.qty} | UOM=${item.uom}",
//       );
//     }
//
//     debugPrint("==========================================");
//
//     return report;
//   }
//
//
//   // ============================================================
//   // PRINT SUCCESS STATUS API
//   //
//   // Called ONLY after Printing.layoutPdf reports success or
//   // PdfPreview's built-in print callback reports onPrinted.
//   //
//   // POST:
//   // /ords/rpro/invtran/userqr_shipment_print
//   //   ?P_SHIPMENT_NUMBER=<current shipment>
//   // ============================================================
//   Future<void> _updatePrintStatusAfterSuccess({
//     required String shipmentNo,
//   }) async {
//     final sn = shipmentNo.trim();
//
//     if (sn.isEmpty) {
//       debugPrint("❌ PRINT STATUS POST skipped: shipment number is empty");
//       return;
//     }
//
//     // Once the server has been updated successfully for this page,
//     // do not hit the same POST endpoint again.
//     if (_printStatusUpdated || _isUpdatingPrintStatus) {
//       debugPrint(
//         "ℹ️ PRINT STATUS POST skipped => "
//             "updated=$_printStatusUpdated, updating=$_isUpdatingPrintStatus",
//       );
//       return;
//     }
//
//     _isUpdatingPrintStatus = true;
//
//     try {
//       final uri = _u(
//         '/ords/rpro/invtran/userqr_shipment_print',
//         query: {
//           'P_SHIPMENT_NUMBER': sn,
//         },
//       );
//
//       debugPrint("==========================================");
//       debugPrint("🖨️ PRINT SUCCESS STATUS API");
//       debugPrint("METHOD      => POST");
//       debugPrint("URL         => $uri");
//       debugPrint("SHIPMENT NO => $sn");
//       debugPrint("==========================================");
//
//       final response = await http.post(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       final body = utf8.decode(response.bodyBytes).trim();
//
//       debugPrint("==========================================");
//       debugPrint("🖨️ PRINT STATUS API RESPONSE");
//       debugPrint("HTTP STATUS => ${response.statusCode}");
//       debugPrint(
//         "BODY        => "
//             "${body.length > 2000 ? body.substring(0, 2000) : body}",
//       );
//       debugPrint("==========================================");
//
//       if (response.statusCode < 200 ||
//           response.statusCode >= 300) {
//         throw Exception(
//           "Print status update failed: "
//               "HTTP ${response.statusCode}"
//               "${body.isNotEmpty ? " => $body" : ""}",
//         );
//       }
//
//       // If server returns JSON and explicitly reports failure,
//       // respect that response. Empty body is also accepted as success.
//       if (body.isNotEmpty) {
//         try {
//           final decoded = _apiSafeJsonDecode(body);
//
//           if (decoded is Map) {
//             final map = Map<String, dynamic>.from(decoded);
//
//             final statusCodeRaw =
//                 map['status_code'] ?? map['STATUS_CODE'];
//
//             final int? statusCode = statusCodeRaw is int
//                 ? statusCodeRaw
//                 : int.tryParse(
//               statusCodeRaw?.toString() ?? '',
//             );
//
//             final status =
//             (map['status'] ?? map['STATUS'] ?? '')
//                 .toString()
//                 .trim()
//                 .toUpperCase();
//
//             final message =
//             (map['message'] ??
//                 map['MESSAGE'] ??
//                 map['error_message'] ??
//                 map['ERROR_MESSAGE'] ??
//                 '')
//                 .toString()
//                 .trim();
//
//             if (statusCode != null && statusCode != 200) {
//               throw Exception(
//                 message.isNotEmpty
//                     ? message
//                     : "Print status update returned status_code=$statusCode",
//               );
//             }
//
//             if (status == 'ERROR' ||
//                 status == 'FAILED' ||
//                 status == 'FAIL') {
//               throw Exception(
//                 message.isNotEmpty
//                     ? message
//                     : "Print status update failed.",
//               );
//             }
//           }
//         } on FormatException {
//           // Some ORDS handlers return plain text/empty-style responses.
//           // A 2xx HTTP code is sufficient in that case.
//         }
//       }
//
//       _printStatusUpdated = true;
//
//       debugPrint(
//         "✅ PRINT STATUS UPDATED SUCCESSFULLY => Shipment $sn",
//       );
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               "Shipment $sn print status updated successfully.",
//             ),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e, st) {
//       debugPrint("❌ PRINT STATUS UPDATE FAILED => $e");
//       debugPrint("$st");
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               "PDF printed, but print status update failed.\n"
//                   "${e.toString().replaceFirst("Exception: ", "")}",
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       _isUpdatingPrintStatus = false;
//     }
//   }
//
//   void _reloadFromServer() {
//     setState(() {
//       _reportFuture =
//           _fetchShipmentReportWithRetry();
//     });
//   }
//
//   String get _targetLabel =>
//       _target == PrintTarget.a4
//           ? "A4"
//           : "POS 80mm";
//
//   Future<Uint8List> _buildBytes(
//       ShipmentReport report,
//       ) {
//     return buildIsoShipmentPdf(
//       report,
//       target: _target,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Intransit Shipment PDF - $_targetLabel",
//         ),
//         actions: [
//           PopupMenuButton<PrintTarget>(
//             tooltip: "Select Print Type",
//             icon: const Icon(Icons.tune),
//             onSelected: (value) {
//               if (value == _target) return;
//
//               setState(() {
//                 _target = value;
//               });
//             },
//             itemBuilder: (context) =>
//             const [
//               PopupMenuItem(
//                 value: PrintTarget.a4,
//                 child: Text("A4 Page"),
//               ),
//               PopupMenuItem(
//                 value: PrintTarget.pos80,
//                 child: Text("POS 80mm"),
//               ),
//             ],
//           ),
//           IconButton(
//             tooltip: "Reload from server",
//             icon:
//             const Icon(Icons.refresh),
//             onPressed: _reloadFromServer,
//           ),
//         ],
//       ),
//       body: FutureBuilder<ShipmentReport>(
//         future: _reportFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState ==
//               ConnectionState.waiting) {
//             return const Center(
//               child: Column(
//                 mainAxisSize:
//                 MainAxisSize.min,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 12),
//                   Text(
//                     "Loading shipment print data...",
//                   ),
//                 ],
//               ),
//             );
//           }
//
//           if (snapshot.hasError) {
//             return Center(
//               child: SingleChildScrollView(
//                 padding:
//                 const EdgeInsets.all(20),
//                 child: Column(
//                   mainAxisSize:
//                   MainAxisSize.min,
//                   children: [
//                     const Icon(
//                       Icons.error_outline,
//                       size: 52,
//                       color: Colors.red,
//                     ),
//                     const SizedBox(
//                       height: 12,
//                     ),
//                     const Text(
//                       "Unable to load shipment print data",
//                       textAlign:
//                       TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight:
//                         FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(
//                       height: 8,
//                     ),
//                     Text(
//                       snapshot.error
//                           .toString()
//                           .replaceFirst(
//                         "Exception: ",
//                         "",
//                       ),
//                       textAlign:
//                       TextAlign.center,
//                       style:
//                       const TextStyle(
//                         color:
//                         Colors.red,
//                       ),
//                     ),
//                     const SizedBox(
//                       height: 18,
//                     ),
//                     ElevatedButton.icon(
//                       onPressed:
//                       _reloadFromServer,
//                       icon: const Icon(
//                         Icons.refresh,
//                       ),
//                       label: const Text(
//                         "Retry",
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }
//
//           final report = snapshot.data;
//
//           if (report == null) {
//             return const Center(
//               child: Text(
//                 "No shipment print data found.",
//               ),
//             );
//           }
//
//           return PdfPreview(
//             key: ValueKey(
//               "${report.delNo}_${_target.name}",
//             ),
//             build: (format) async {
//               return _buildBytes(report);
//             },
//             canChangePageFormat:
//             _target == PrintTarget.a4,
//             canChangeOrientation: false,
//             allowPrinting: true,
//             allowSharing: true,
//             onPrinted: (previewContext) async {
//               debugPrint(
//                 "✅ PDF printed: ${report.delNo}",
//               );
//
//               await _updatePrintStatusAfterSuccess(
//                 shipmentNo: report.delNo,
//               );
//             },
//             onShared: (context) {
//               debugPrint(
//                 "✅ PDF shared: ${report.delNo}",
//               );
//             },
//             actions: [
//               PdfPreviewAction(
//                 icon:
//                 const Icon(Icons.print),
//                 onPressed: (
//                     context,
//                     build,
//                     pageFormat,
//                     ) async {
//                   final bytes =
//                   await _buildBytes(
//                     report,
//                   );
//
//                   final bool printSuccess =
//                   await Printing.layoutPdf(
//                     onLayout: (_) async => bytes,
//                   );
//
//                   debugPrint(
//                     "🖨️ CUSTOM PRINT RESULT => $printSuccess",
//                   );
//
//                   if (printSuccess) {
//                     await _updatePrintStatusAfterSuccess(
//                       shipmentNo: report.delNo,
//                     );
//                   }
//                 },
//               ),
//               PdfPreviewAction(
//                 icon:
//                 const Icon(Icons.share),
//                 onPressed: (
//                     context,
//                     build,
//                     pageFormat,
//                     ) async {
//                   final bytes =
//                   await _buildBytes(
//                     report,
//                   );
//
//                   await Printing.sharePdf(
//                     bytes: bytes,
//                     filename:
//                     _target ==
//                         PrintTarget
//                             .a4
//                         ? "intransit_shipment_${report.delNo}_a4.pdf"
//                         : "intransit_shipment_${report.delNo}_pos80.pdf",
//                   );
//                 },
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }




import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';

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

// Original print modes stay unchanged. The two new modes only hide the
// product list; total quantity, shipment details, QR and signatures remain.
enum PrintTarget { a4, pos80, a4NoProducts, pos80NoProducts }

extension PrintTargetLayout on PrintTarget {
  bool get isA4 =>
      this == PrintTarget.a4 || this == PrintTarget.a4NoProducts;

  bool get includeProducts =>
      this == PrintTarget.a4 || this == PrintTarget.pos80;

  String get label {
    switch (this) {
      case PrintTarget.a4:
        return 'A4';
      case PrintTarget.pos80:
        return 'POS 80mm';
      case PrintTarget.a4NoProducts:
        return 'A4 (No Product List)';
      case PrintTarget.pos80NoProducts:
        return 'POS 80mm (No Product List)';
    }
  }

  String get fileSuffix {
    switch (this) {
      case PrintTarget.a4:
        return 'a4';
      case PrintTarget.pos80:
        return 'pos80';
      case PrintTarget.a4NoProducts:
        return 'a4_no_products';
      case PrintTarget.pos80NoProducts:
        return 'pos80_no_products';
    }
  }
}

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
PdfPageFormat _pos80FormatFor(
    ShipmentReport report, {
      required bool includeProducts,
    }) {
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

  // Only the full-detail POS print needs space for the product rows.
  double itemsHeight = 0;
  if (includeProducts) {
    for (final it in report.items) {
      final nameLines = _wrapLineCount(it.name, nameCharsPerLine);
      itemsHeight += (bodyLH * nameLines) + 4;
    }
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

  if (includeProducts) {
    // Table header, separator and item rows.
    h += bodyLH;
    h += 3;
    h += itemsHeight;
  }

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
  h = h.clamp(
    (includeProducts ? 160 : 105) * PdfPageFormat.mm,
    1200 * PdfPageFormat.mm,
  );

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
  final includeProducts = target.includeProducts;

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

  if (target.isA4) {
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
          // Hide the complete product table (including its header) in
          // the no-product-list print mode.
          if (includeProducts) ...[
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
          ],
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
  final posFormat = _pos80FormatFor(
    report,
    includeProducts: includeProducts,
  );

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
        // The item section is optional; total quantity below is retained.
        if (includeProducts) ...[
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
        ],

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
/// API HELPERS
/// ---------------------------

String _apiNormKey(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

String? _apiReadAnyKey(
    Map<dynamic, dynamic> map,
    List<String> candidates,
    ) {
  final normalizedCandidates = candidates.map(_apiNormKey).toSet();

  for (final entry in map.entries) {
    final normalizedKey = _apiNormKey(entry.key.toString());

    if (!normalizedCandidates.contains(normalizedKey)) {
      continue;
    }

    final value = entry.value;
    if (value == null) continue;

    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') continue;

    return text;
  }

  return null;
}

dynamic _apiSafeJsonDecode(String body) {
  final trimmed = body.trim();

  if (trimmed.isEmpty) {
    throw const FormatException("Empty response");
  }

  final lower = trimmed.toLowerCase();

  if (lower.startsWith('<!doctype') ||
      lower.startsWith('<html') ||
      lower.contains('<html')) {
    throw const FormatException(
      "Server returned HTML instead of JSON",
    );
  }

  try {
    return jsonDecode(trimmed);
  } catch (_) {}

  final objectStart = trimmed.indexOf('{');
  final objectEnd = trimmed.lastIndexOf('}');

  if (objectStart != -1 &&
      objectEnd != -1 &&
      objectEnd > objectStart) {
    try {
      return jsonDecode(
        trimmed.substring(objectStart, objectEnd + 1),
      );
    } catch (_) {}
  }

  final arrayStart = trimmed.indexOf('[');
  final arrayEnd = trimmed.lastIndexOf(']');

  if (arrayStart != -1 &&
      arrayEnd != -1 &&
      arrayEnd > arrayStart) {
    return jsonDecode(
      trimmed.substring(arrayStart, arrayEnd + 1),
    );
  }

  throw FormatException(
    "Invalid JSON response: "
        "${trimmed.substring(0, trimmed.length > 160 ? 160 : trimmed.length)}",
  );
}

List<Map<String, dynamic>> _apiCollectMaps(dynamic value) {
  final result = <Map<String, dynamic>>[];

  void walk(dynamic node) {
    if (node is Map) {
      final converted = Map<String, dynamic>.from(node);
      result.add(converted);

      for (final child in converted.values) {
        if (child is Map || child is List) {
          walk(child);
        }
      }
      return;
    }

    if (node is List) {
      for (final child in node) {
        walk(child);
      }
    }
  }

  walk(value);
  return result;
}

String _apiFirstText(
    Iterable<Map<String, dynamic>> maps,
    List<String> keys,
    ) {
  for (final map in maps) {
    final value = _apiReadAnyKey(map, keys);

    if (value != null && value.trim().isNotEmpty) {
      return value.trim();
    }
  }

  return "";
}

num _apiReadNum(
    Map<String, dynamic> map,
    List<String> keys,
    ) {
  final value = _apiReadAnyKey(map, keys);

  if (value == null || value.trim().isEmpty) {
    return 0;
  }

  return num.tryParse(value.replaceAll(',', '').trim()) ?? 0;
}

DateTime _apiParseDate(String? value) {
  if (value == null || value.trim().isEmpty) {
    return DateTime.now();
  }

  final text = value.trim();

  final direct = DateTime.tryParse(text);
  if (direct != null) return direct;

  final normalized = text.replaceFirst(' ', 'T');
  final normalizedDate = DateTime.tryParse(normalized);
  if (normalizedDate != null) return normalizedDate;

  const formats = <String>[
    'dd-MMM-yyyy HH:mm:ss',
    'dd-MMM-yyyy hh:mm:ss a',
    'dd/MM/yyyy HH:mm:ss',
    'dd/MM/yyyy',
    'yyyy-MM-dd HH:mm:ss',
    'yyyy-MM-dd',
  ];

  for (final pattern in formats) {
    try {
      return DateFormat(pattern).parse(text);
    } catch (_) {}
  }

  return DateTime.now();
}

String _apiJoinCodeName(
    String code,
    String name,
    ) {
  final c = code.trim();
  final n = name.trim();

  if (c.isNotEmpty && n.isNotEmpty) {
    if (c == n) return c;

    final normalizedName = n.toUpperCase();
    final normalizedCode = c.toUpperCase();

    if (normalizedName.startsWith('$normalizedCode-') ||
        normalizedName.startsWith('$normalizedCode -') ||
        normalizedName.startsWith('$normalizedCode ')) {
      return n;
    }

    return "$c - $n";
  }

  if (c.isNotEmpty) return c;
  if (n.isNotEmpty) return n;

  return "-";
}

/// ---------------------------
/// PAGE: API -> ShipmentReport -> A4/POS Preview
/// ---------------------------
class IsoShipmentPdfPage extends StatefulWidget {
  const IsoShipmentPdfPage({
    super.key,
    required this.userId,
    required this.shipmentNo,
    this.initialTarget = PrintTarget.a4,
  });

  /// Logged-in user id.
  /// Example: 506618
  final String userId;

  /// Current successfully transected shipment number.
  /// The print API currently accepts userid only, so this value is used
  /// to select the correct shipment if the API returns multiple shipments.
  final int shipmentNo;

  final PrintTarget initialTarget;

  @override
  State<IsoShipmentPdfPage> createState() =>
      _IsoShipmentPdfPageState();
}

class _IsoShipmentPdfPageState
    extends State<IsoShipmentPdfPage> {
  late PrintTarget _target;

  late final AppConfig _config;
  late final String _baseUrl;

  late Future<ShipmentReport> _reportFuture;

  // Prevent duplicate print-status POST calls for the same PDF page.
  bool _isUpdatingPrintStatus = false;
  bool _printStatusUpdated = false;

  static const List<String> _shipmentKeys = [
    'SHIPMENT_NO',
    'shipment_no',
    'SHIPMENT_NUMBER',
    'shipment_number',
    'Shipment No',
    'DEL_NO',
    'del_no',
  ];

  static const List<String> _itemCodeKeys = [
    'ITEM_CODE',
    'item_code',
    'ITEMCODE',
    'itemcode',
    'SEGMENT1',
  ];

  static const List<String> _itemNameKeys = [
    'ITEM_NAME',
    'item_name',
    'ITEM_DESCRIPTION',
    'item_description',
    'DESCRIPTION',
    'description',
    'ITEM',
    'item',
  ];

  static const List<String> _qtyKeys = [
    'SHIPMENT_QTY',
    'shipment_qty',
    'QTY',
    'qty',
    'QUANTITY',
    'quantity',
    'DELIVER_QTY',
    'deliver_qty',
    'TRANSACTION_QUANTITY',
    'transaction_quantity',
    'GOOD_QTY',
    'good_qty',
  ];

  static const List<String> _uomKeys = [
    'UOM',
    'uom',
    'UOM_CODE',
    'uom_code',
    'PRIMARY_UOM_CODE',
    'primary_uom_code',
  ];

  @override
  void initState() {
    super.initState();

    _target = widget.initialTarget;

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(
      RegExp(r'/$'),
      '',
    );

    debugPrint(
      "✅ PDF PAGE DYNAMIC BASE URL => $_baseUrl",
    );

    _reportFuture = _fetchShipmentReportWithRetry();
  }

  Uri _u(
      String path, {
        Map<String, dynamic>? query,
      }) {
    final safePath =
    path.startsWith('/') ? path : '/$path';

    final uri = Uri.parse(
      "$_baseUrl$safePath",
    );

    if (query == null) {
      return uri;
    }

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(
          key,
          value.toString(),
        ),
      ),
    );
  }

  Future<ShipmentReport>
  _fetchShipmentReportWithRetry() async {
    Object? lastError;

    for (int attempt = 1; attempt <= 3; attempt++) {
      try {
        debugPrint(
          "🖨️ SHIPMENT PRINT API ATTEMPT => $attempt",
        );

        return await _fetchShipmentReport();
      } catch (e) {
        lastError = e;

        debugPrint(
          "❌ SHIPMENT PRINT ATTEMPT $attempt FAILED => $e",
        );

        if (attempt < 3) {
          await Future.delayed(
            Duration(
              milliseconds: 600 * attempt,
            ),
          );
        }
      }
    }

    throw Exception(
      "Unable to load shipment print data. "
          "${lastError ?? ''}",
    );
  }

  Future<ShipmentReport> _fetchShipmentReport() async {
    final userId = widget.userId.trim();
    final expectedShipmentNo = widget.shipmentNo.toString().trim();

    if (userId.isEmpty) {
      throw Exception(
        "User ID is empty. Unable to load print data.",
      );
    }

    final uri = _u(
      '/ords/rpro/invtran/userqr_shipment_print',
      query: {
        'userid': userId,
      },
    );

    debugPrint("==========================================");
    debugPrint("🖨️ SHIPMENT PRINT API START");
    debugPrint("METHOD      => GET");
    debugPrint("BASE URL    => $_baseUrl");
    debugPrint("URL         => $uri");
    debugPrint("USER ID     => $userId");
    debugPrint("SHIPMENT NO => $expectedShipmentNo");
    debugPrint("==========================================");

    final response = await http.get(
      uri,
      headers: const {
        'Accept': 'application/json',
      },
    );

    final body = utf8.decode(response.bodyBytes).trim();

    debugPrint("==========================================");
    debugPrint("🖨️ SHIPMENT PRINT API RESPONSE");
    debugPrint("HTTP STATUS => ${response.statusCode}");
    debugPrint(
      "BODY        => "
          "${body.length > 5000 ? body.substring(0, 5000) : body}",
    );
    debugPrint("==========================================");

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        "Shipment print API failed: "
            "HTTP ${response.statusCode} => $body",
      );
    }

    final decoded = _apiSafeJsonDecode(body);

    if (decoded is! Map) {
      throw Exception(
        "Invalid shipment print response format.",
      );
    }

    final root = Map<String, dynamic>.from(decoded);

    // ========================================================
    // API RESPONSE:
    // {
    //   "status_code": 200,
    //   "message": "Successfully fetched.",
    //   "user_shipment_data": [...]
    // }
    // ========================================================
    final statusCodeRaw = root['status_code'];

    final statusCode = statusCodeRaw is int
        ? statusCodeRaw
        : int.tryParse(statusCodeRaw?.toString() ?? '');

    final message =
    (root['message'] ?? '').toString().trim();

    if (statusCode != null && statusCode != 200) {
      throw Exception(
        message.isNotEmpty
            ? message
            : "Shipment print API returned status_code=$statusCode",
      );
    }

    final rawShipmentData = root['user_shipment_data'];

    if (rawShipmentData is! List) {
      throw Exception(
        "user_shipment_data not found in shipment print response.",
      );
    }

    final allRows = rawShipmentData
        .whereType<Map>()
        .map(
          (e) => Map<String, dynamic>.from(e),
    )
        .toList();

    if (allRows.isEmpty) {
      throw Exception(
        "No shipment data found for user $userId.",
      );
    }

    // ========================================================
    // API returns multiple shipments for the same user.
    // Only the shipment that was just transected must be printed.
    // ========================================================
    final shipmentRows = allRows.where((row) {
      final apiShipmentNo =
      (row['SHIPMENT_NUMBER'] ?? '')
          .toString()
          .trim();

      return apiShipmentNo == expectedShipmentNo;
    }).toList();

    if (shipmentRows.isEmpty) {
      final availableShipmentNos = allRows
          .map(
            (row) =>
            (row['SHIPMENT_NUMBER'] ?? '')
                .toString()
                .trim(),
      )
          .where((e) => e.isNotEmpty)
          .toSet()
          .join(', ');

      throw Exception(
        "Print data for Shipment $expectedShipmentNo "
            "was not found."
            "${availableShipmentNos.isNotEmpty ? " Available: $availableShipmentNos" : ""}",
      );
    }

    final first = shipmentRows.first;

    final shipmentNo =
    (first['SHIPMENT_NUMBER'] ?? expectedShipmentNo)
        .toString()
        .trim();

    final fromOrg =
    (first['FROM_ORG_CODE'] ?? '-')
        .toString()
        .trim();

    final toOrg =
    (first['TO_ORG_CODE'] ?? '-')
        .toString()
        .trim();

    final transactionDate =
    (first['TRANSACTION_DATE'] ?? '')
        .toString()
        .trim();

    final items = <ShipmentItem>[];

    for (int i = 0; i < shipmentRows.length; i++) {
      final row = shipmentRows[i];

      final itemCode =
      (row['ITEM_CODE'] ?? '')
          .toString()
          .trim();

      final itemDescription =
      (row['ITEM_DESCRIPTION'] ?? '')
          .toString()
          .trim();

      final apiItemName =
      (row['ITEM_NAME'] ?? '')
          .toString()
          .trim();

      // ITEM_NAME in your API already contains:
      // "751521 - Proton M56S wireless mouse"
      String displayName;

      if (apiItemName.isNotEmpty) {
        displayName = apiItemName;
      } else if (itemCode.isNotEmpty &&
          itemDescription.isNotEmpty) {
        displayName = "$itemCode - $itemDescription";
      } else if (itemDescription.isNotEmpty) {
        displayName = itemDescription;
      } else if (itemCode.isNotEmpty) {
        displayName = itemCode;
      } else {
        displayName = "-";
      }

      // IMPORTANT:
      // Quantity key from actual API response is SHIPMENT_QTY.
      final qtyRaw = row['SHIPMENT_QTY'];

      final num qty = qtyRaw is num
          ? qtyRaw
          : num.tryParse(
        qtyRaw?.toString().trim() ?? '',
      ) ??
          0;

      final uom =
      (row['UOM_CODE'] ?? '-')
          .toString()
          .trim();

      items.add(
        ShipmentItem(
          sl: i + 1,
          name: displayName,
          qty: qty,
          uom: uom.isNotEmpty ? uom : "-",
        ),
      );
    }

    if (items.isEmpty) {
      throw Exception(
        "No shipment item found for Shipment $shipmentNo.",
      );
    }

    final report = ShipmentReport(
      printedId: "Shipment No: $shipmentNo",
      printedOn: DateTime.now(),
      org: fromOrg.isNotEmpty ? fromOrg : "-",
      customer: toOrg.isNotEmpty ? toOrg : "-",
      delNo: shipmentNo,
      delDate: _apiParseDate(transactionDate),
      copyText: "ORIGINAL",
      items: items,

      // These fields are not present in the current API response.
      tripNo: null,
      tripName: null,
      driverId: null,
    );

    debugPrint("==========================================");
    debugPrint("✅ PRINT REPORT CREATED FROM EXACT API");
    debugPrint("SHIPMENT => ${report.delNo}");
    debugPrint("FROM     => ${report.org}");
    debugPrint("TO       => ${report.customer}");
    debugPrint("DATE     => $transactionDate");
    debugPrint("ITEMS    => ${report.items.length}");

    for (final item in report.items) {
      debugPrint(
        "ITEM => ${item.sl} | ${item.name} | "
            "QTY=${item.qty} | UOM=${item.uom}",
      );
    }

    debugPrint("==========================================");

    return report;
  }


  // ============================================================
  // PRINT SUCCESS STATUS API
  //
  // Called ONLY after Printing.layoutPdf reports success or
  // PdfPreview's built-in print callback reports onPrinted.
  //
  // POST:
  // /ords/rpro/invtran/userqr_shipment_print
  //   ?P_SHIPMENT_NUMBER=<current shipment>
  // ============================================================
  Future<void> _updatePrintStatusAfterSuccess({
    required String shipmentNo,
  }) async {
    final sn = shipmentNo.trim();

    if (sn.isEmpty) {
      debugPrint("❌ PRINT STATUS POST skipped: shipment number is empty");
      return;
    }

    // Once the server has been updated successfully for this page,
    // do not hit the same POST endpoint again.
    if (_printStatusUpdated || _isUpdatingPrintStatus) {
      debugPrint(
        "ℹ️ PRINT STATUS POST skipped => "
            "updated=$_printStatusUpdated, updating=$_isUpdatingPrintStatus",
      );
      return;
    }

    _isUpdatingPrintStatus = true;

    try {
      final uri = _u(
        '/ords/rpro/invtran/userqr_shipment_print',
        query: {
          'P_SHIPMENT_NUMBER': sn,
        },
      );

      debugPrint("==========================================");
      debugPrint("🖨️ PRINT SUCCESS STATUS API");
      debugPrint("METHOD      => POST");
      debugPrint("URL         => $uri");
      debugPrint("SHIPMENT NO => $sn");
      debugPrint("==========================================");

      final response = await http.post(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      final body = utf8.decode(response.bodyBytes).trim();

      debugPrint("==========================================");
      debugPrint("🖨️ PRINT STATUS API RESPONSE");
      debugPrint("HTTP STATUS => ${response.statusCode}");
      debugPrint(
        "BODY        => "
            "${body.length > 2000 ? body.substring(0, 2000) : body}",
      );
      debugPrint("==========================================");

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          "Print status update failed: "
              "HTTP ${response.statusCode}"
              "${body.isNotEmpty ? " => $body" : ""}",
        );
      }

      // If server returns JSON and explicitly reports failure,
      // respect that response. Empty body is also accepted as success.
      if (body.isNotEmpty) {
        try {
          final decoded = _apiSafeJsonDecode(body);

          if (decoded is Map) {
            final map = Map<String, dynamic>.from(decoded);

            final statusCodeRaw =
                map['status_code'] ?? map['STATUS_CODE'];

            final int? statusCode = statusCodeRaw is int
                ? statusCodeRaw
                : int.tryParse(
              statusCodeRaw?.toString() ?? '',
            );

            final status =
            (map['status'] ?? map['STATUS'] ?? '')
                .toString()
                .trim()
                .toUpperCase();

            final message =
            (map['message'] ??
                map['MESSAGE'] ??
                map['error_message'] ??
                map['ERROR_MESSAGE'] ??
                '')
                .toString()
                .trim();

            if (statusCode != null && statusCode != 200) {
              throw Exception(
                message.isNotEmpty
                    ? message
                    : "Print status update returned status_code=$statusCode",
              );
            }

            if (status == 'ERROR' ||
                status == 'FAILED' ||
                status == 'FAIL') {
              throw Exception(
                message.isNotEmpty
                    ? message
                    : "Print status update failed.",
              );
            }
          }
        } on FormatException {
          // Some ORDS handlers return plain text/empty-style responses.
          // A 2xx HTTP code is sufficient in that case.
        }
      }

      _printStatusUpdated = true;

      debugPrint(
        "✅ PRINT STATUS UPDATED SUCCESSFULLY => Shipment $sn",
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Shipment $sn print status updated successfully.",
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, st) {
      debugPrint("❌ PRINT STATUS UPDATE FAILED => $e");
      debugPrint("$st");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "PDF printed, but print status update failed.\n"
                  "${e.toString().replaceFirst("Exception: ", "")}",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isUpdatingPrintStatus = false;
    }
  }

  void _reloadFromServer() {
    setState(() {
      _reportFuture =
          _fetchShipmentReportWithRetry();
    });
  }

  String get _targetLabel => _target.label;

  Future<Uint8List> _buildBytes(
      ShipmentReport report,
      ) {
    return buildIsoShipmentPdf(
      report,
      target: _target,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Intransit Shipment PDF - $_targetLabel",
        ),
        actions: [
          PopupMenuButton<PrintTarget>(
            tooltip: "Select Print Type",
            icon: const Icon(Icons.tune),
            onSelected: (value) {
              if (value == _target) return;

              setState(() {
                _target = value;
              });
            },
            itemBuilder: (context) =>
            const [
              PopupMenuItem(
                value: PrintTarget.a4,
                child: Text("A4 Page"),
              ),
              PopupMenuItem(
                value: PrintTarget.pos80,
                child: Text("POS 80mm"),
              ),
              PopupMenuDivider(),
              PopupMenuItem(
                value: PrintTarget.a4NoProducts,
                child: Text("A4 Page (Without Product List)"),
              ),
              PopupMenuItem(
                value: PrintTarget.pos80NoProducts,
                child: Text("POS 80mm (Without Product List)"),
              ),
            ],
          ),
          IconButton(
            tooltip: "Reload from server",
            icon:
            const Icon(Icons.refresh),
            onPressed: _reloadFromServer,
          ),
        ],
      ),
      body: FutureBuilder<ShipmentReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text(
                    "Loading shipment print data...",
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 52,
                      color: Colors.red,
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    const Text(
                      "Unable to load shipment print data",
                      textAlign:
                      TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(
                      snapshot.error
                          .toString()
                          .replaceFirst(
                        "Exception: ",
                        "",
                      ),
                      textAlign:
                      TextAlign.center,
                      style:
                      const TextStyle(
                        color:
                        Colors.red,
                      ),
                    ),
                    const SizedBox(
                      height: 18,
                    ),
                    ElevatedButton.icon(
                      onPressed:
                      _reloadFromServer,
                      icon: const Icon(
                        Icons.refresh,
                      ),
                      label: const Text(
                        "Retry",
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final report = snapshot.data;

          if (report == null) {
            return const Center(
              child: Text(
                "No shipment print data found.",
              ),
            );
          }

          return PdfPreview(
            key: ValueKey(
              "${report.delNo}_${_target.name}",
            ),
            build: (format) async {
              return _buildBytes(report);
            },
            canChangePageFormat:
            _target.isA4,
            canChangeOrientation: false,
            allowPrinting: true,
            allowSharing: true,
            onPrinted: (previewContext) async {
              debugPrint(
                "✅ PDF printed: ${report.delNo}",
              );

              await _updatePrintStatusAfterSuccess(
                shipmentNo: report.delNo,
              );
            },
            onShared: (context) {
              debugPrint(
                "✅ PDF shared: ${report.delNo}",
              );
            },
            actions: [
              PdfPreviewAction(
                icon:
                const Icon(Icons.print),
                onPressed: (
                    context,
                    build,
                    pageFormat,
                    ) async {
                  final bytes =
                  await _buildBytes(
                    report,
                  );

                  final bool printSuccess =
                  await Printing.layoutPdf(
                    onLayout: (_) async => bytes,
                  );

                  debugPrint(
                    "🖨️ CUSTOM PRINT RESULT => $printSuccess",
                  );

                  if (printSuccess) {
                    await _updatePrintStatusAfterSuccess(
                      shipmentNo: report.delNo,
                    );
                  }
                },
              ),
              PdfPreviewAction(
                icon:
                const Icon(Icons.share),
                onPressed: (
                    context,
                    build,
                    pageFormat,
                    ) async {
                  final bytes =
                  await _buildBytes(
                    report,
                  );

                  await Printing.sharePdf(
                    bytes: bytes,
                    filename:
                    "intransit_shipment_${report.delNo}_${_target.fileSuffix}.pdf",
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

