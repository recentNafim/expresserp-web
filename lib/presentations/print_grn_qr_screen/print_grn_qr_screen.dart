//
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pdfrx/pdfrx.dart' as pdfview;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:printing/printing.dart';
//
// import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
//
// class PrintGrnQrScreen extends StatelessWidget {
//   const PrintGrnQrScreen({
//     super.key,
//     required this.grnQrData,
//     required this.grnQrPrintBlocCtx,
//     required this.poNo,
//     required this.grnNo,
//   });
//
//   static const String routePath = "/print-grn-qr-screen";
//   static const String routeName = "print-grn-qr-screen";
//
//   final GrnQr grnQrData;
//   final BuildContext grnQrPrintBlocCtx;
//
//   final String poNo;
//   final String grnNo;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (_) => ProdQrPrintStatusBloc(
//             getService(),
//           ),
//         ),
//         BlocProvider.value(
//           value: BlocProvider.of<GrnQrListBloc>(
//             grnQrPrintBlocCtx,
//           ),
//         ),
//       ],
//       child: PrintQrScreenBody(
//         grnQrData: grnQrData,
//         grnQrPrintBlocCtx: grnQrPrintBlocCtx,
//         poNo: poNo,
//         grnNo: grnNo,
//       ),
//     );
//   }
// }
//
// class PrintQrScreenBody extends StatefulWidget {
//   const PrintQrScreenBody({
//     super.key,
//     required this.grnQrData,
//     required this.grnQrPrintBlocCtx,
//     required this.poNo,
//     required this.grnNo,
//   });
//
//   final GrnQr grnQrData;
//   final BuildContext grnQrPrintBlocCtx;
//
//   final String poNo;
//   final String grnNo;
//
//   @override
//   State<PrintQrScreenBody> createState() =>
//       _PrintQrScreenBodyState();
// }
//
// class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
//   late UserInfoModel loggedUser;
//
//   late Future<Uint8List> _previewPdfFuture;
//
//   bool _isPrinting = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context
//         .read<LoggedUserInfoCubit>()
//         .state
//         .userInfoModel!;
//
//     debugPrint(
//       "========== PRINT GRN QR DATA ==========",
//     );
//     debugPrint("PO No       : ${widget.poNo}");
//     debugPrint("GRN No      : ${widget.grnNo}");
//     debugPrint(
//       "Item Code   : ${widget.grnQrData.itemCode}",
//     );
//     debugPrint(
//       "Item Name   : ${widget.grnQrData.itemName}",
//     );
//     debugPrint(
//       "Lot Number  : ${widget.grnQrData.lotNumber}",
//     );
//     debugPrint(
//       "Job Order   : ${widget.grnQrData.jobOrderNo}",
//     );
//     debugPrint(
//       "Locator     : ${widget.grnQrData.locatorDesc}",
//     );
//     debugPrint(
//       "Qty         : ${widget.grnQrData.qty}",
//     );
//     debugPrint(
//       "=======================================",
//     );
//
//     _previewPdfFuture = _generatePdf();
//   }
//
//   // ============================================================
//   // PDF GENERATE
//   // ============================================================
//   Future<Uint8List> _generatePdf() async {
//     return await PdfService.createGrnQrPdf(
//       widget.grnQrData,
//       poNo: widget.poNo,
//       grnNo: widget.grnNo,
//     );
//   }
//
//   // ============================================================
//   // PRINT
//   // ============================================================
//   Future<void> _printPdf() async {
//     if (_isPrinting) return;
//
//     setState(() {
//       _isPrinting = true;
//     });
//
//     try {
//       await [
//         Permission.location,
//         Permission.bluetooth,
//         Permission.bluetoothConnect,
//         Permission.bluetoothScan,
//       ].request();
//
//       if (!mounted) return;
//
//       debugPrint(
//         "========== FINAL PRINT DATA ==========",
//       );
//       debugPrint("PO No  : ${widget.poNo}");
//       debugPrint("GRN No : ${widget.grnNo}");
//       debugPrint(
//         "Lot    : ${widget.grnQrData.lotNumber}",
//       );
//       debugPrint(
//         "======================================",
//       );
//
//       final bool printStatus =
//       await Printing.layoutPdf(
//         onLayout: (_) async {
//           return await PdfService.createGrnQrPdf(
//             widget.grnQrData,
//             poNo: widget.poNo,
//             grnNo: widget.grnNo,
//           );
//         },
//       );
//
//       if (!mounted) return;
//
//       if (printStatus) {
//         // ======================================================
//         // UPDATE PRINT STATUS
//         // ======================================================
//         context
//             .read<ProdQrPrintStatusBloc>()
//             .add(
//           GrnQrPrintStatusUpdate(
//             trnId:
//             widget.grnQrData.lotNumber ?? "",
//           ),
//         );
//
//         // ======================================================
//         // REFRESH PREVIOUS GRN QR LIST
//         // ======================================================
//         widget.grnQrPrintBlocCtx
//             .read<GrnQrListBloc>()
//             .add(
//           GrnQrListGet(
//             userId: loggedUser.userId,
//             qrType:
//             widget.grnQrData.qrType ?? "",
//           ),
//         );
//
//         if (!mounted) return;
//
//         ScaffoldMessenger.of(context)
//             .showSnackBar(
//           SnackBar(
//             content: const Text(
//               "Print Successful",
//             ),
//             backgroundColor:
//             appTheme.primary,
//           ),
//         );
//       }
//     } catch (e, stackTrace) {
//       log(
//         "GRN QR Print Error: $e",
//         stackTrace: stackTrace,
//       );
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context)
//           .showSnackBar(
//         SnackBar(
//           content: Text(
//             "Print failed: $e",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isPrinting = false;
//         });
//       }
//     }
//   }
//
//   // ============================================================
//   // UI
//   // ============================================================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: const CommonAppBar(
//         appBartitle: "Print Qr Code",
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // ==================================================
//             // PDF PREVIEW
//             // ==================================================
//             FutureBuilder<Uint8List>(
//               future: _previewPdfFuture,
//               builder: (
//                   context,
//                   snapshot,
//                   ) {
//                 if (snapshot.connectionState ==
//                     ConnectionState.waiting) {
//                   return Container(
//                     margin:
//                     const EdgeInsets.all(10),
//                     height: 190,
//                     alignment: Alignment.center,
//                     child:
//                     CircularProgressIndicator(
//                       backgroundColor:
//                       appTheme.primary,
//                     ),
//                   );
//                 }
//
//                 if (snapshot.hasError) {
//                   return Container(
//                     margin:
//                     const EdgeInsets.all(10),
//                     height: 190,
//                     alignment: Alignment.center,
//                     child: Text(
//                       "PDF Preview Error\n"
//                           "${snapshot.error}",
//                       textAlign:
//                       TextAlign.center,
//                       style:
//                       const TextStyle(
//                         color: Colors.red,
//                       ),
//                     ),
//                   );
//                 }
//
//                 if (!snapshot.hasData) {
//                   return const SizedBox(
//                     height: 190,
//                   );
//                 }
//
//                 return Container(
//                   margin:
//                   const EdgeInsets.all(10),
//                   height: 190,
//                   child:
//                   pdfview.PdfViewer.data(
//                     snapshot.data!,
//                     sourceName: "",
//                     params:
//                     pdfview.PdfViewerParams(
//                       backgroundColor:
//                       Colors.transparent,
//                       margin: 0,
//                       maxScale: 20,
//                       loadingBannerBuilder: (
//                           context,
//                           bytesDownloaded,
//                           totalBytes,
//                           ) {
//                         return Center(
//                           child:
//                           CircularProgressIndicator(
//                             value:
//                             totalBytes != null
//                                 ? bytesDownloaded /
//                                 totalBytes
//                                 : null,
//                             backgroundColor:
//                             appTheme.primary,
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 );
//               },
//             ),
//
//             // ==================================================
//             // PO + GRN INFO
//             // ==================================================
//             // Container(
//             //   margin:
//             //   const EdgeInsets.symmetric(
//             //     horizontal: 10,
//             //   ),
//             //   padding:
//             //   const EdgeInsets.symmetric(
//             //     horizontal: 12,
//             //     vertical: 10,
//             //   ),
//             //   decoration: BoxDecoration(
//             //     color: Colors.grey.shade100,
//             //     borderRadius:
//             //     BorderRadius.circular(8),
//             //   ),
//             //   child: Row(
//             //     children: [
//             //       Expanded(
//             //         child: Column(
//             //           crossAxisAlignment:
//             //           CrossAxisAlignment
//             //               .start,
//             //           children: [
//             //             Text(
//             //               "PO No",
//             //               style: textTheme
//             //                   .bodySmall!
//             //                   .copyWith(
//             //                 fontWeight:
//             //                 FontWeight.bold,
//             //               ),
//             //             ),
//             //             const SizedBox(
//             //               height: 4,
//             //             ),
//             //             Text(
//             //               widget.poNo
//             //                   .trim()
//             //                   .isNotEmpty
//             //                   ? widget.poNo
//             //                   : "N/A",
//             //               style:
//             //               textTheme.bodySmall,
//             //             ),
//             //           ],
//             //         ),
//             //       ),
//             //
//             //       const SizedBox(width: 10),
//             //
//             //       Expanded(
//             //         child: Column(
//             //           crossAxisAlignment:
//             //           CrossAxisAlignment.end,
//             //           children: [
//             //             Text(
//             //               "GRN No",
//             //               style: textTheme
//             //                   .bodySmall!
//             //                   .copyWith(
//             //                 fontWeight:
//             //                 FontWeight.bold,
//             //               ),
//             //             ),
//             //             const SizedBox(
//             //               height: 4,
//             //             ),
//             //             Text(
//             //               widget.grnNo
//             //                   .trim()
//             //                   .isNotEmpty
//             //                   ? widget.grnNo
//             //                   : "N/A",
//             //               textAlign:
//             //               TextAlign.right,
//             //               style:
//             //               textTheme.bodySmall,
//             //             ),
//             //           ],
//             //         ),
//             //       ),
//             //     ],
//             //   ),
//             // ),
//
//             const SizedBox(height: 15),
//
//             // ==================================================
//             // PRINT BUTTON
//             // ==================================================
//             ElevatedButton(
//               onPressed:
//               _isPrinting
//                   ? null
//                   : _printPdf,
//               child: _isPrinting
//                   ? Row(
//                 mainAxisSize:
//                 MainAxisSize.min,
//                 children: [
//                   SizedBox(
//                     width: 18,
//                     height: 18,
//                     child:
//                     CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color:
//                       appTheme.white,
//                     ),
//                   ),
//                   const SizedBox(
//                     width: 8,
//                   ),
//                   Text(
//                     "Printing...",
//                     style: textTheme
//                         .bodyMedium!
//                         .copyWith(
//                       color:
//                       appTheme.white,
//                     ),
//                   ),
//                 ],
//               )
//                   : Text(
//                 "Print Qr",
//                 style: textTheme
//                     .bodyMedium!
//                     .copyWith(
//                   color:
//                   appTheme.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }





import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfrx/pdfrx.dart' as pdfview;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'package:xprinter_flutter/xprinter_flutter.dart';

import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';

/// GRN QR PDF preview, system printing, and XP-365B Bluetooth direct printing.
class PrintGrnQrScreen extends StatelessWidget {
  const PrintGrnQrScreen({
    super.key,
    required this.grnQrData,
    required this.grnQrPrintBlocCtx,
    required this.poNo,
    required this.grnNo,
  });

  static const String routePath = '/print-grn-qr-screen';
  static const String routeName = 'print-grn-qr-screen';

  final GrnQr grnQrData;
  final BuildContext grnQrPrintBlocCtx;
  final String poNo;
  final String grnNo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProdQrPrintStatusBloc(getService()),
        ),
        BlocProvider.value(
          value: BlocProvider.of<GrnQrListBloc>(grnQrPrintBlocCtx),
        ),
      ],
      child: PrintQrScreenBody(
        grnQrData: grnQrData,
        grnQrPrintBlocCtx: grnQrPrintBlocCtx,
        poNo: poNo,
        grnNo: grnNo,
      ),
    );
  }
}

// Retain the existing public widget name for compatibility.
class PrintQrScreenBody extends StatefulWidget {
  const PrintQrScreenBody({
    super.key,
    required this.grnQrData,
    required this.grnQrPrintBlocCtx,
    required this.poNo,
    required this.grnNo,
  });

  final GrnQr grnQrData;
  final BuildContext grnQrPrintBlocCtx;
  final String poNo;
  final String grnNo;

  @override
  State<PrintQrScreenBody> createState() => _PrintQrScreenBodyState();
}

class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
  late final UserInfoModel loggedUser;
  late final Future<Uint8List> _previewPdfFuture;

  // One busy flag prevents two print requests from running together.
  bool _isPrinting = false;
  final XPrinterFlutter _xPrinter = XPrinterFlutter.instance;
  String? _connectedPrinterName;

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    debugPrint('========== PRINT GRN QR DATA ==========');
    debugPrint('PO No       : ${widget.poNo}');
    debugPrint('GRN No      : ${widget.grnNo}');
    debugPrint('Item Code   : ${widget.grnQrData.itemCode}');
    debugPrint('Item Name   : ${widget.grnQrData.itemName}');
    debugPrint('Lot Number  : ${widget.grnQrData.lotNumber}');
    debugPrint('Job Order   : ${widget.grnQrData.jobOrderNo}');
    debugPrint('Locator     : ${widget.grnQrData.locatorDesc}');
    debugPrint('Qty         : ${widget.grnQrData.qty}');
    debugPrint('=======================================');

    // Reuse these exact same PDF bytes for preview + both printing options.
    _previewPdfFuture = _generatePdf();
  }

  Future<Uint8List> _generatePdf() {
    return PdfService.createGrnQrPdf(
      widget.grnQrData,
      poNo: widget.poNo,
      grnNo: widget.grnNo,
    );
  }

  /// Preserves the existing GRN-specific status event and list refresh flow.
  /// Called only after the print API reports that the job was submitted.
  void _onPrintSubmitted(String message) {
    if (!mounted) return;

    context.read<ProdQrPrintStatusBloc>().add(
      GrnQrPrintStatusUpdate(
        trnId: widget.grnQrData.lotNumber ?? '',
      ),
    );

    if (widget.grnQrPrintBlocCtx.mounted) {
      widget.grnQrPrintBlocCtx.read<GrnQrListBloc>().add(
        GrnQrListGet(
          userId: loggedUser.userId,
          qrType: widget.grnQrData.qrType ?? '',
        ),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: appTheme.primary),
    );
  }

  // ============================================================
  // XP-365B: same Bluetooth selection + pixel-level TSPL conversion
  // as the working PrintQrScreen. Intentionally leaves printer's
  // stored SIZE/GAP/OFFSET/SPEED/DENSITY settings untouched.
  // ============================================================

  Future<XPrinterDevice?> _selectXpPrinter(
      List<XPrinterDevice> devices,
      ) async {
    if (!mounted || devices.isEmpty) {
      return null;
    }

    if (devices.length == 1) {
      return devices.first;
    }

    return showModalBottomSheet<XPrinterDevice>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              20,
            ),
            itemCount: devices.length,
            separatorBuilder: (_, __) =>
            const Divider(height: 1),
            itemBuilder: (context, index) {
              final device = devices[index];

              return ListTile(
                leading: const Icon(
                  Icons.print_rounded,
                ),
                title: Text(
                  device.name.trim().isEmpty
                      ? "Bluetooth Printer"
                      : device.name,
                ),
                subtitle: Text(
                  device.address,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop(
                    device,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<bool> _ensureXp365bConnected() async {
    try {
      final bool alreadyConnected =
      await _xPrinter.isConnected();

      if (alreadyConnected) {
        return true;
      }

      final bool permissionGranted =
      await _xPrinter.requestBluetoothPermissions();

      if (!permissionGranted) {
        if (!mounted) return false;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Bluetooth permission denied.",
            ),
          ),
        );

        return false;
      }

      final List<XPrinterDevice> devices =
      await _xPrinter.getBondedBluetoothDevices();

      if (!mounted) return false;

      if (devices.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "No paired printer found. Pair XP-365B from Android Bluetooth settings first.",
            ),
          ),
        );

        return false;
      }

      final XPrinterDevice? selectedDevice =
      await _selectXpPrinter(
        devices,
      );

      if (selectedDevice == null) {
        return false;
      }

      await _xPrinter.connectBluetooth(
        selectedDevice.address,
      );

      final bool connected =
      await _xPrinter.isConnected();

      if (!mounted) return false;

      if (!connected) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "XP-365B connection failed.",
            ),
          ),
        );

        return false;
      }

      setState(() {
        _connectedPrinterName =
        selectedDevice.name.trim().isEmpty
            ? selectedDevice.address
            : selectedDevice.name;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Connected: ${_connectedPrinterName ?? selectedDevice.address}",
          ),
        ),
      );

      return true;
    } catch (e, stackTrace) {
      log(
        "XP-365B CONNECTION ERROR",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Printer connection failed: $e",
          ),
        ),
      );

      return false;
    }
  }

  Uint8List _buildTsplBitmapFromRgba({
    required Uint8List rgba,
    required int sourceWidth,
    required int sourceHeight,
  }) {
    // ============================================================
    // XP-365B FULL PDF MODE
    //
    // Sticker: 75 mm x 100 mm
    // Printer: 203 DPI
    //
    // 75 mm  ~= 600 dots
    // 100 mm ~= 800 dots
    //
    // IMPORTANT:
    // - Print the COMPLETE PDF page
    // - No content crop
    // - Auto choose normal or 90° rotation
    // - Safe stored-printer-settings mode
    // ============================================================

    const int stickerWidthDots = 600;
    const int stickerHeightDots = 800;

    // 600 dots / 8 = 75 bytes exactly.
    const int widthBytes = 75;

    final Uint8List bitmap =
    Uint8List(
      widthBytes * stickerHeightDots,
    );

    // Confirmed polarity for this XP-365B setup:
    // 0xFF gives white background.
    bitmap.fillRange(
      0,
      bitmap.length,
      0xFF,
    );

    // ------------------------------------------------------------
    // 1. Compare COMPLETE PAGE fit:
    //    normal vs 90-degree rotated.
    // ------------------------------------------------------------

    final double normalScaleX =
        stickerWidthDots / sourceWidth;

    final double normalScaleY =
        stickerHeightDots / sourceHeight;

    final double normalScale =
    normalScaleX < normalScaleY
        ? normalScaleX
        : normalScaleY;

    final double rotatedScaleX =
        stickerWidthDots / sourceHeight;

    final double rotatedScaleY =
        stickerHeightDots / sourceWidth;

    final double rotatedScale =
    rotatedScaleX < rotatedScaleY
        ? rotatedScaleX
        : rotatedScaleY;

    final bool rotate90 =
        rotatedScale > normalScale;

    final double selectedScale =
    rotate90
        ? rotatedScale
        : normalScale;

    final int logicalWidth =
    rotate90
        ? sourceHeight
        : sourceWidth;

    final int logicalHeight =
    rotate90
        ? sourceWidth
        : sourceHeight;

    final int renderedWidth =
    (logicalWidth * selectedScale)
        .round()
        .clamp(
      1,
      stickerWidthDots,
    )
        .toInt();

    final int renderedHeight =
    (logicalHeight * selectedScale)
        .round()
        .clamp(
      1,
      stickerHeightDots,
    )
        .toInt();

    // Only unavoidable aspect-ratio leftover is centered.
    // No artificial margin.
    final int offsetX =
        (stickerWidthDots -
            renderedWidth) ~/
            2;

    final int offsetY =
        (stickerHeightDots -
            renderedHeight) ~/
            2;

    final double renderW =
    renderedWidth <= 1
        ? 1
        : renderedWidth.toDouble();

    final double renderH =
    renderedHeight <= 1
        ? 1
        : renderedHeight.toDouble();

    // ------------------------------------------------------------
    // 2. Render COMPLETE PDF page to the sticker.
    // ------------------------------------------------------------

    for (int y = 0;
    y < renderedHeight;
    y++) {
      for (int x = 0;
      x < renderedWidth;
      x++) {
        late final int sourceX;
        late final int sourceY;

        if (!rotate90) {
          sourceX =
              ((x / renderW) *
                  sourceWidth)
                  .floor()
                  .clamp(
                0,
                sourceWidth - 1,
              )
                  .toInt();

          sourceY =
              ((y / renderH) *
                  sourceHeight)
                  .floor()
                  .clamp(
                0,
                sourceHeight - 1,
              )
                  .toInt();
        } else {
          // Rotate the COMPLETE PDF page 90 degrees clockwise.
          sourceX =
              ((y / renderH) *
                  sourceWidth)
                  .floor()
                  .clamp(
                0,
                sourceWidth - 1,
              )
                  .toInt();

          sourceY =
              sourceHeight -
                  1 -
                  ((x / renderW) *
                      sourceHeight)
                      .floor()
                      .clamp(
                    0,
                    sourceHeight - 1,
                  )
                      .toInt();
        }

        final int index =
            ((sourceY * sourceWidth) +
                sourceX) *
                4;

        final int r = rgba[index];
        final int g = rgba[index + 1];
        final int b = rgba[index + 2];
        final int a = rgba[index + 3];

        final int luminance =
            ((r * 299) +
                (g * 587) +
                (b * 114)) ~/
                1000;

        final bool isDarkContent =
            a > 20 &&
                luminance < 185;

        if (!isDarkContent) {
          continue;
        }

        final int canvasX =
            offsetX + x;

        final int canvasY =
            offsetY + y;

        // Keep the device-specific 180° correction
        // that already produced readable output.
        final int finalX =
            (stickerWidthDots - 1) -
                canvasX;

        final int finalY =
            (stickerHeightDots - 1) -
                canvasY;

        final int byteIndex =
            (finalY * widthBytes) +
                (finalX ~/ 8);

        final int bitMask =
            0x80 >>
                (finalX % 8);

        // Dark pixel = clear bit for this printer.
        bitmap[byteIndex] &=
        (0xFF ^ bitMask);
      }
    }

    // ============================================================
    // 3. SAFE XP-365B STORED-SETTINGS PRINT
    //
    // Exact bitmap: 600 x 800 dots
    //
    // Deliberately NO:
    // SIZE / GAP / OFFSET / SPEED /
    // DENSITY / DIRECTION / REFERENCE
    // ============================================================

    final List<int> command =
    <int>[];

    command.addAll(
      'CLS\r\n'
          'BITMAP 0,0,'
          '$widthBytes,$stickerHeightDots,0,'
          .codeUnits,
    );

    command.addAll(
      bitmap,
    );

    command.addAll(
      '\r\nPRINT 1,1\r\n'
          .codeUnits,
    );

    return Uint8List.fromList(
      command,
    );
  }

  // ============================================================
  // Direct XP-365B: same PDF shown in GRN preview -> 203-DPI pixels
  // -> 600x800 TSPL bitmap -> Bluetooth raw print.
  // ============================================================
  Future<void> _directPrintXp365b() async {
    if (_isPrinting) return;
    setState(() => _isPrinting = true);

    try {
      final Uint8List pdfBytes = await _previewPdfFuture;
      if (!mounted) return;
      if (pdfBytes.isEmpty) {
        throw StateError('GRN QR PDF is empty.');
      }

      final bool connected = await _ensureXp365bConnected();
      if (!connected || !mounted) return;

      final rasterStream = Printing.raster(
        pdfBytes,
        pages: const [0],
        dpi: 203,
      );

      PdfRaster? firstPage;
      await for (final page in rasterStream) {
        firstPage = page;
        break;
      }
      if (firstPage == null) {
        throw StateError('Unable to rasterize GRN QR PDF.');
      }

      final Uint8List rawTspl = _buildTsplBitmapFromRgba(
        rgba: firstPage.pixels,
        sourceWidth: firstPage.width,
        sourceHeight: firstPage.height,
      );

      // TSPL BITMAP has binary payload; printRaw is essential here.
      await _xPrinter.printRaw(rawTspl);
      if (!mounted) return;

      log('XP-365B GRN LABEL PRINT COMMAND SENT: '
          'lot=${widget.grnQrData.lotNumber}, '
          'printer=${_connectedPrinterName ?? "connected"}');
      _onPrintSubmitted('GRN label print command sent to XP-365B.');
    } catch (e, stackTrace) {
      log('XP-365B GRN DIRECT PRINT ERROR', error: e, stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Direct print failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  // Existing system-dialog printing option is preserved.
  Future<void> _printPdf() async {
    if (_isPrinting) return;
    setState(() => _isPrinting = true);

    try {
      // Preserve existing permission flow for this button.
      await [
        Permission.location,
        Permission.bluetooth,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
      ].request();
      if (!mounted) return;

      final bool printStatus = await Printing.layoutPdf(
        onLayout: (_) => _previewPdfFuture,
      );
      if (!mounted) return;
      if (printStatus) {
        _onPrintSubmitted('GRN QR print job submitted.');
      }
    } catch (e, stackTrace) {
      log('GRN QR PRINT ERROR', error: e, stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Print failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(appBartitle: 'Print Qr Code'),
      body: SafeArea(
        child: Column(
          children: [
            // Existing 190px GRN PDF preview.
            FutureBuilder<Uint8List>(
              future: _previewPdfFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    margin: const EdgeInsets.all(10),
                    height: 190,
                    alignment: Alignment.center,
                    child: CircularProgressIndicator(
                      backgroundColor: appTheme.primary,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Container(
                    margin: const EdgeInsets.all(10),
                    height: 190,
                    alignment: Alignment.center,
                    child: Text(
                      'PDF Preview Error\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const SizedBox(height: 190);
                }

                return Container(
                  margin: const EdgeInsets.all(10),
                  height: 190,
                  child: pdfview.PdfViewer.data(
                    snapshot.data!,
                    sourceName: '',
                    params: pdfview.PdfViewerParams(
                      backgroundColor: Colors.transparent,
                      margin: 0,
                      maxScale: 20,
                      loadingBannerBuilder: (context, bytesDownloaded, totalBytes) {
                        return Center(
                          child: CircularProgressIndicator(
                            value: totalBytes != null && totalBytes > 0
                                ? bytesDownloaded / totalBytes
                                : null,
                            backgroundColor: appTheme.primary,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),

            // New: direct XP-365B printing without system dialog.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isPrinting ? null : _directPrintXp365b,
                  icon: _isPrinting
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.print_rounded),
                  label: Text(
                    _isPrinting ? 'Printing...' : 'Direct Print (XPrinter 75x100)',
                    style: textTheme.bodyMedium?.copyWith(color: appTheme.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Original system print-dialog option.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _isPrinting ? null : _printPdf,
                  child: const Text('Print QR (System Dialog)'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
