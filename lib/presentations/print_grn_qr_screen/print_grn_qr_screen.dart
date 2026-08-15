//
//
//
//
//
// import 'dart:developer';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pdfrx/pdfrx.dart' as pdfview;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';
//
// import 'package:printing/printing.dart';
//
// class PrintGrnQrScreen extends StatelessWidget {
//   const PrintGrnQrScreen({
//     super.key,
//     required this.grnQrData,
//     required this.grnQrPrintBlocCtx,
//   });
//   static const String routePath = "/print-grn-qr-screen";
//   static const String routeName = "print-grn-qr-screen";
//   final GrnQr grnQrData;
//   final BuildContext grnQrPrintBlocCtx;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => QrGenerateCubit()),
//         BlocProvider(create: (context) => ProdQrPrintStatusBloc(getService())),
//         BlocProvider.value(
//           value: BlocProvider.of<GrnQrListBloc>(grnQrPrintBlocCtx),
//         ),
//       ],
//       child: PrintQrScreenBody(
//         grnQrData: grnQrData,
//         grnQrPrintBlocCtx: grnQrPrintBlocCtx,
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
//   });
//   final GrnQr grnQrData;
//   final BuildContext grnQrPrintBlocCtx;
//
//   @override
//   State<PrintQrScreenBody> createState() => _PrintQrScreenBodyState();
// }
//
// class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
//   late UserInfoModel loggedUser;
//   @override
//   void initState() {
//     context.read<QrGenerateCubit>().generatGrnQr(widget.grnQrData);
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//
//
//
//     return Scaffold(
//       appBar: const CommonAppBar(appBartitle: "Print Qr Code"),
//       body: Column(
//         children: [
//           // Text('+++++Receiving data: ${widget.grnQrData.toJson()}'),
//
//
//
//
//           BlocBuilder<QrGenerateCubit, Uint8List?>(
//             builder: (context, state) {
//               if (state != null) {
//                 return Container(
//                   margin: const EdgeInsets.all(10),
//                   height: 190,
//                   child: pdfview.PdfViewer.data(
//                     state,
//                     sourceName: "",
//                     params: pdfview.PdfViewerParams(
//                       backgroundColor: Colors.transparent,
//                       margin: 0,
//                       maxScale: 20,
//                       loadingBannerBuilder:
//                           (context, bytesDownloaded, totalBytes) => Center(
//                             child: CircularProgressIndicator(
//                               value: totalBytes != null
//                                   ? bytesDownloaded / totalBytes
//                                   : null,
//                               backgroundColor: appTheme.primary,
//                             ),
//                           ),
//                     ),
//                   ),
//                 );
//               }
//               return Container(height: 190);
//             },
//           ),
//
//
//
//
//
//
//           ElevatedButton(
//             onPressed: () async {
//               // Request permissions
//               Map<Permission, PermissionStatus> statuses = await [
//                 Permission.location,
//                 Permission.bluetooth,
//                 Permission.bluetoothConnect,
//                 Permission.bluetoothScan,
//               ].request();
//
//               // Use context to select the device after checking mounted state
//               if (!context.mounted) return;
//               try {
//                 var status = await Printing.layoutPdf(
//                   onLayout: (format) =>
//                       PdfService.createGrnQrPdf(widget.grnQrData),
//                 );
//                 if (!context.mounted) return;
//                 if (status) {
//                   context.read<ProdQrPrintStatusBloc>().add(
//                     GrnQrPrintStatusUpdate(
//                       trnId: widget.grnQrData.lotNumber ?? "",
//                     ),
//                   );
//                   widget.grnQrPrintBlocCtx.read<GrnQrListBloc>().add(
//                     GrnQrListGet(
//                       userId: loggedUser.userId,
//                       qrType: widget.grnQrData.qrType ?? "",
//                     ),
//                   );
//                 }
//               } catch (e) {
//                 log(e.toString());
//               }
//             },
//             child: Text(
//               "Print Qr",
//               style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//             ),
//           ),
//         ],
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

import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';

class PrintGrnQrScreen extends StatelessWidget {
  const PrintGrnQrScreen({
    super.key,
    required this.grnQrData,
    required this.grnQrPrintBlocCtx,
    required this.poNo,
    required this.grnNo,
  });

  static const String routePath = "/print-grn-qr-screen";
  static const String routeName = "print-grn-qr-screen";

  final GrnQr grnQrData;
  final BuildContext grnQrPrintBlocCtx;

  final String poNo;
  final String grnNo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProdQrPrintStatusBloc(
            getService(),
          ),
        ),
        BlocProvider.value(
          value: BlocProvider.of<GrnQrListBloc>(
            grnQrPrintBlocCtx,
          ),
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
  State<PrintQrScreenBody> createState() =>
      _PrintQrScreenBodyState();
}

class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
  late UserInfoModel loggedUser;

  late Future<Uint8List> _previewPdfFuture;

  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();

    loggedUser = context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    debugPrint(
      "========== PRINT GRN QR DATA ==========",
    );
    debugPrint("PO No       : ${widget.poNo}");
    debugPrint("GRN No      : ${widget.grnNo}");
    debugPrint(
      "Item Code   : ${widget.grnQrData.itemCode}",
    );
    debugPrint(
      "Item Name   : ${widget.grnQrData.itemName}",
    );
    debugPrint(
      "Lot Number  : ${widget.grnQrData.lotNumber}",
    );
    debugPrint(
      "Job Order   : ${widget.grnQrData.jobOrderNo}",
    );
    debugPrint(
      "Locator     : ${widget.grnQrData.locatorDesc}",
    );
    debugPrint(
      "Qty         : ${widget.grnQrData.qty}",
    );
    debugPrint(
      "=======================================",
    );

    _previewPdfFuture = _generatePdf();
  }

  // ============================================================
  // PDF GENERATE
  // ============================================================
  Future<Uint8List> _generatePdf() async {
    return await PdfService.createGrnQrPdf(
      widget.grnQrData,
      poNo: widget.poNo,
      grnNo: widget.grnNo,
    );
  }

  // ============================================================
  // PRINT
  // ============================================================
  Future<void> _printPdf() async {
    if (_isPrinting) return;

    setState(() {
      _isPrinting = true;
    });

    try {
      await [
        Permission.location,
        Permission.bluetooth,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
      ].request();

      if (!mounted) return;

      debugPrint(
        "========== FINAL PRINT DATA ==========",
      );
      debugPrint("PO No  : ${widget.poNo}");
      debugPrint("GRN No : ${widget.grnNo}");
      debugPrint(
        "Lot    : ${widget.grnQrData.lotNumber}",
      );
      debugPrint(
        "======================================",
      );

      final bool printStatus =
      await Printing.layoutPdf(
        onLayout: (_) async {
          return await PdfService.createGrnQrPdf(
            widget.grnQrData,
            poNo: widget.poNo,
            grnNo: widget.grnNo,
          );
        },
      );

      if (!mounted) return;

      if (printStatus) {
        // ======================================================
        // UPDATE PRINT STATUS
        // ======================================================
        context
            .read<ProdQrPrintStatusBloc>()
            .add(
          GrnQrPrintStatusUpdate(
            trnId:
            widget.grnQrData.lotNumber ?? "",
          ),
        );

        // ======================================================
        // REFRESH PREVIOUS GRN QR LIST
        // ======================================================
        widget.grnQrPrintBlocCtx
            .read<GrnQrListBloc>()
            .add(
          GrnQrListGet(
            userId: loggedUser.userId,
            qrType:
            widget.grnQrData.qrType ?? "",
          ),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: const Text(
              "Print Successful",
            ),
            backgroundColor:
            appTheme.primary,
          ),
        );
      }
    } catch (e, stackTrace) {
      log(
        "GRN QR Print Error: $e",
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Print failed: $e",
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPrinting = false;
        });
      }
    }
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        appBartitle: "Print Qr Code",
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ==================================================
            // PDF PREVIEW
            // ==================================================
            FutureBuilder<Uint8List>(
              future: _previewPdfFuture,
              builder: (
                  context,
                  snapshot,
                  ) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Container(
                    margin:
                    const EdgeInsets.all(10),
                    height: 190,
                    alignment: Alignment.center,
                    child:
                    CircularProgressIndicator(
                      backgroundColor:
                      appTheme.primary,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Container(
                    margin:
                    const EdgeInsets.all(10),
                    height: 190,
                    alignment: Alignment.center,
                    child: Text(
                      "PDF Preview Error\n"
                          "${snapshot.error}",
                      textAlign:
                      TextAlign.center,
                      style:
                      const TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 190,
                  );
                }

                return Container(
                  margin:
                  const EdgeInsets.all(10),
                  height: 190,
                  child:
                  pdfview.PdfViewer.data(
                    snapshot.data!,
                    sourceName: "",
                    params:
                    pdfview.PdfViewerParams(
                      backgroundColor:
                      Colors.transparent,
                      margin: 0,
                      maxScale: 20,
                      loadingBannerBuilder: (
                          context,
                          bytesDownloaded,
                          totalBytes,
                          ) {
                        return Center(
                          child:
                          CircularProgressIndicator(
                            value:
                            totalBytes != null
                                ? bytesDownloaded /
                                totalBytes
                                : null,
                            backgroundColor:
                            appTheme.primary,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),

            // ==================================================
            // PO + GRN INFO
            // ==================================================
            // Container(
            //   margin:
            //   const EdgeInsets.symmetric(
            //     horizontal: 10,
            //   ),
            //   padding:
            //   const EdgeInsets.symmetric(
            //     horizontal: 12,
            //     vertical: 10,
            //   ),
            //   decoration: BoxDecoration(
            //     color: Colors.grey.shade100,
            //     borderRadius:
            //     BorderRadius.circular(8),
            //   ),
            //   child: Row(
            //     children: [
            //       Expanded(
            //         child: Column(
            //           crossAxisAlignment:
            //           CrossAxisAlignment
            //               .start,
            //           children: [
            //             Text(
            //               "PO No",
            //               style: textTheme
            //                   .bodySmall!
            //                   .copyWith(
            //                 fontWeight:
            //                 FontWeight.bold,
            //               ),
            //             ),
            //             const SizedBox(
            //               height: 4,
            //             ),
            //             Text(
            //               widget.poNo
            //                   .trim()
            //                   .isNotEmpty
            //                   ? widget.poNo
            //                   : "N/A",
            //               style:
            //               textTheme.bodySmall,
            //             ),
            //           ],
            //         ),
            //       ),
            //
            //       const SizedBox(width: 10),
            //
            //       Expanded(
            //         child: Column(
            //           crossAxisAlignment:
            //           CrossAxisAlignment.end,
            //           children: [
            //             Text(
            //               "GRN No",
            //               style: textTheme
            //                   .bodySmall!
            //                   .copyWith(
            //                 fontWeight:
            //                 FontWeight.bold,
            //               ),
            //             ),
            //             const SizedBox(
            //               height: 4,
            //             ),
            //             Text(
            //               widget.grnNo
            //                   .trim()
            //                   .isNotEmpty
            //                   ? widget.grnNo
            //                   : "N/A",
            //               textAlign:
            //               TextAlign.right,
            //               style:
            //               textTheme.bodySmall,
            //             ),
            //           ],
            //         ),
            //       ),
            //     ],
            //   ),
            // ),

            const SizedBox(height: 15),

            // ==================================================
            // PRINT BUTTON
            // ==================================================
            ElevatedButton(
              onPressed:
              _isPrinting
                  ? null
                  : _printPdf,
              child: _isPrinting
                  ? Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                      color:
                      appTheme.white,
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Text(
                    "Printing...",
                    style: textTheme
                        .bodyMedium!
                        .copyWith(
                      color:
                      appTheme.white,
                    ),
                  ),
                ],
              )
                  : Text(
                "Print Qr",
                style: textTheme
                    .bodyMedium!
                    .copyWith(
                  color:
                  appTheme.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}