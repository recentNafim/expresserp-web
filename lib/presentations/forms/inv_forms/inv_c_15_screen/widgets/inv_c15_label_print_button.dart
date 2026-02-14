




import 'dart:convert';
import 'dart:typed_data';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfrx/pdfrx.dart' as pdfview;
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

/// =======================
/// 1) DATA MODEL
/// =======================
class InvC15LabelData {
  final String itemName;
  final String itemCode;
  final String unitsPerBox;
  final String perUnitWeight;
  final String dimension; // optional
  final String locator;

  const InvC15LabelData({
    required this.itemName,
    required this.itemCode,
    required this.unitsPerBox,
    required this.perUnitWeight,
    required this.dimension,
    required this.locator,
  });

  Map<String, dynamic> toJson() => {
    "itemName": itemName,
    "itemCode": itemCode,
    "unitsPerBox": unitsPerBox,
    "perUnitWeight": perUnitWeight,
    "dimension": dimension,
    "locator": locator,
    "printedOn": DateTime.now().toIso8601String(),
  };
}

/// =======================
/// 2) PDF SERVICE (AUTO HEIGHT + QR RIGHT SIDE, HEIGHT MATCH)
/// =======================
class InvC15LabelPdfService {
  static const double _labelWidthMm = 110;
  static const double _marginMm = 2;
  static const double _gapMm = 2.5;

  static double _calcTableHeightPt(InvC15LabelData d) {
    final hasDim = d.dimension.trim().isNotEmpty;

    // compact tune (pt)
    const double font = 11;
    const double lineH = 1.15;
    const double rowPadV = 1.5;
    const double dividerH = 5;
    const double tablePadV = 5;

    // header (2 lines) + unit/box + weight + locator (+ optional dim)
    final int otherRows = hasDim ? 4 : 3;
    final int dividerCount = hasDim ? 4 : 3;

    final double headerPt = (2 * font * lineH) + (2 * rowPadV);
    final double oneRowPt = (1 * font * lineH) + (2 * rowPadV);

    final double rowsPt = headerPt + (otherRows * oneRowPt);
    final double dividersPt = dividerCount * dividerH;
    final double paddingPt = 2 * tablePadV;

    return rowsPt + dividersPt + paddingPt;
  }

  static PdfPageFormat autoFormat(InvC15LabelData d) {
    final tableHpt = _calcTableHeightPt(d);
    final tableHmm = tableHpt / PdfPageFormat.mm;
    final pageHmm = tableHmm + (_marginMm * 2);

    // clamp friendly (change if needed)
    final finalHmm = pageHmm.clamp(28.0, 65.0);

    return PdfPageFormat(
      _labelWidthMm * PdfPageFormat.mm,
      finalHmm * PdfPageFormat.mm,
      marginAll: _marginMm * PdfPageFormat.mm,
    );
  }

  static Future<Uint8List> createPdf(
      InvC15LabelData d, {
        PdfPageFormat? pageFormat,
      }) async {
    final fmt = pageFormat ?? autoFormat(d);

    final doc = pw.Document();
    final qrData = jsonEncode(d.toJson());

    final double contentW = fmt.width - fmt.marginLeft - fmt.marginRight;
    final double tableH = fmt.height - fmt.marginTop - fmt.marginBottom;

    final double gap = _gapMm * PdfPageFormat.mm;
    final double rightW = (contentW - gap) * (3 / 10);
    final double qrSize = (rightW < tableH) ? rightW : tableH;

    pw.TextStyle t(double s, {bool bold = false}) => pw.TextStyle(
      fontSize: s,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );

    pw.Widget rowText(String text, {bool bold = false, int maxLines = 1}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
          child: pw.Text(text, style: t(11, bold: bold), maxLines: maxLines),
        );

    pw.Widget div() => pw.Divider(thickness: 1.5, height: 5);

    final hasDim = d.dimension.trim().isNotEmpty;

    doc.addPage(
      pw.Page(
        pageFormat: fmt,
        build: (_) {
          return pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // LEFT TABLE
              pw.Expanded(
                flex: 7,
                child: pw.Container(
                  height: tableH,
                  padding:
                  const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 2),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      rowText('${d.itemCode} ${d.itemName}',
                          bold: true, maxLines: 2),
                      div(),
                      rowText('Unit/Box: ${d.unitsPerBox}'),
                      div(),
                      rowText('Per Unit Wt: ${d.perUnitWeight}'),
                      div(),
                      if (hasDim) ...[
                        rowText('Dimension: ${d.dimension}'),
                        div(),
                      ],
                      rowText('Locator: ${d.locator}'),
                    ],
                  ),
                ),
              ),

              pw.SizedBox(width: gap),

              // RIGHT QR (HEIGHT MATCH)
              pw.Expanded(
                flex: 3,
                child: pw.Container(
                  height: tableH,
                  alignment: pw.Alignment.topCenter,
                  child: pw.SizedBox(
                    width: qrSize,
                    height: qrSize,
                    child: pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: qrData,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }
}

/// =======================
/// 3) CUBIT (GENERATE PDF BYTES FOR PREVIEW)
/// =======================
class InvC15LabelPdfCubit extends Cubit<Uint8List?> {
  InvC15LabelPdfCubit() : super(null);

  Future<void> generate(InvC15LabelData d) async {
    final fmt = InvC15LabelPdfService.autoFormat(d);
    final bytes = await InvC15LabelPdfService.createPdf(d, pageFormat: fmt);
    emit(bytes);
  }
}

/// =======================
/// 4) SCREEN (PREVIEW + PRINT) like PrintGrnQrScreen
/// =======================
class PrintInvC15LabelScreen extends StatelessWidget {
  const PrintInvC15LabelScreen({
    super.key,
    required this.labelData,
    this.onPrinted,
  });

  static const String routeName = "print-inv-c15-label";
  static const String routePath = "/print-inv-c15-label";

  final InvC15LabelData labelData;
  final VoidCallback? onPrinted;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InvC15LabelPdfCubit()..generate(labelData),
      child: _PrintInvC15LabelBody(labelData: labelData, onPrinted: onPrinted),
    );
  }
}

class _PrintInvC15LabelBody extends StatefulWidget {
  const _PrintInvC15LabelBody({
    required this.labelData,
    this.onPrinted,
  });

  final InvC15LabelData labelData;
  final VoidCallback? onPrinted;

  @override
  State<_PrintInvC15LabelBody> createState() => _PrintInvC15LabelBodyState();
}

class _PrintInvC15LabelBodyState extends State<_PrintInvC15LabelBody> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(appBartitle: "Print Label"),
      body: Column(
        children: [
          // ===== PDF Preview (like your page) =====
          BlocBuilder<InvC15LabelPdfCubit, Uint8List?>(
            builder: (context, state) {
              if (state != null) {
                return Container(
                  margin: const EdgeInsets.all(10),
                  height: 190,
                  child: pdfview.PdfViewer.data(
                    state,
                    sourceName: "",
                    params: pdfview.PdfViewerParams(
                      backgroundColor: Colors.transparent,
                      margin: 0,
                      maxScale: 20,
                      loadingBannerBuilder:
                          (context, bytesDownloaded, totalBytes) => Center(
                        child: CircularProgressIndicator(
                          value: totalBytes != null
                              ? bytesDownloaded / totalBytes
                              : null,
                          backgroundColor: appTheme.primary,
                        ),
                      ),
                    ),
                  ),
                );
              }
              return Container(height: 190);
            },
          ),

          const SizedBox(height: 8),

          // ===== Print Button =====
          ElevatedButton(
            onPressed: () async {
              // Request permissions (same as your PrintGrnQrScreen)
              await [
                Permission.location,
                Permission.bluetooth,
                Permission.bluetoothConnect,
                Permission.bluetoothScan,
              ].request();

              if (!context.mounted) return;

              try {
                final fmt = InvC15LabelPdfService.autoFormat(widget.labelData);

                final ok = await Printing.layoutPdf(
                  name: "INV-C-15 Label",
                  format: fmt,
                  onLayout: (_) => InvC15LabelPdfService.createPdf(
                    widget.labelData,
                    pageFormat: fmt,
                  ),
                );

                if (!context.mounted) return;

                if (ok) {
                  widget.onPrinted?.call();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text("Printed Successfully"),
                      backgroundColor: appTheme.primary,
                    ),
                  );
                }
              } catch (e) {
                log(e.toString());
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Print failed: $e"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(
              "Print Label",
              style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
            ),
          ),
        ],
      ),
    );
  }
}
