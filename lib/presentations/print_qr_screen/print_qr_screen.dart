//
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import 'package:pdfrx/pdfrx.dart' as pdfview;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';
// import 'package:printing/printing.dart';
//
// class PrintQrScreen extends StatelessWidget {
//   const PrintQrScreen({
//     super.key,
//     required this.userBatchQrData,
//     required this.userQrPrintBlocCtx,
//     required this.userOrg, required this.type,
//   });
//
//   static const String routePath = "/printQr-screen";
//   static const String routeName = "printQr-screen";
//
//   final UserBatchQrData userBatchQrData;
//   final BuildContext userQrPrintBlocCtx;
//   final UserOrg userOrg;
//   final String type;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => QrGenerateCubit(),
//         ),
//         BlocProvider(
//           create: (context) => ProdQrPrintStatusBloc(
//             getService(),
//           ),
//         ),
//
//         // Parent page-er existing UserQrPrintBloc same vabei use hobe.
//         BlocProvider.value(
//           value: BlocProvider.of<UserQrPrintBloc>(
//             userQrPrintBlocCtx,
//           ),
//         ),
//       ],
//       child: PrintQrScreenBody(
//         userBatchQrData: userBatchQrData,
//         userQrPrintBlocCtx: userQrPrintBlocCtx,
//         userOrg: userOrg, type: type,
//       ),
//     );
//   }
// }
//
// class PrintQrScreenBody extends StatefulWidget {
//   const PrintQrScreenBody({
//     super.key,
//     required this.userBatchQrData,
//     required this.userQrPrintBlocCtx,
//     required this.userOrg, required this.type,
//   });
//
//   final UserBatchQrData userBatchQrData;
//   final BuildContext userQrPrintBlocCtx;
//   final UserOrg userOrg;
//   final String type;
//
//   @override
//   State<PrintQrScreenBody> createState() => _PrintQrScreenBodyState();
// }
//
// class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
//   late UserInfoModel loggedUser;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser =
//     context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     context.read<QrGenerateCubit>().generateQr(
//       widget.userBatchQrData,
//     );
//   }
//
//   double _responsiveFont(
//       BuildContext context,
//       double baseSize,
//       ) {
//     final size = MediaQuery.sizeOf(context);
//     final shortestSide = size.shortestSide;
//
//     final bool isTablet = shortestSide >= 600;
//
//     final double scale = isTablet
//         ? (shortestSide / 600).clamp(1.10, 1.35).toDouble()
//         : (shortestSide / 390).clamp(0.94, 1.08).toDouble();
//
//     return baseSize * scale;
//   }
//
//   double _responsiveSize(
//       BuildContext context,
//       double baseSize,
//       ) {
//     final size = MediaQuery.sizeOf(context);
//     final shortestSide = size.shortestSide;
//
//     final bool isTablet = shortestSide >= 600;
//
//     final double scale = isTablet
//         ? (shortestSide / 600).clamp(1.05, 1.28).toDouble()
//         : (shortestSide / 390).clamp(0.94, 1.06).toDouble();
//
//     return baseSize * scale;
//   }
//
//   Future<void> _printQr() async {
//     await [
//       Permission.location,
//       Permission.bluetooth,
//       Permission.bluetoothConnect,
//       Permission.bluetoothScan,
//     ].request();
//
//     if (!mounted) return;
//
//     try {
//       final bool printStatus = await Printing.layoutPdf(
//         onLayout: (format) => PdfService.createBatchQrPdf(
//           widget.userBatchQrData,
//         ),
//       );
//
//       if (!mounted) return;
//
//       if (printStatus) {
//         final String? lotNo = widget.userBatchQrData.lotno;
//
//         if (lotNo == null || lotNo.trim().isEmpty) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(
//                 "Lot no not found. Print status not updated.",
//                 style: TextStyle(
//                   fontSize: _responsiveFont(
//                     context,
//                     13,
//                   ),
//                 ),
//               ),
//             ),
//           );
//
//           return;
//         }
//
//         // Print success hole status update API call hobe.
//         context.read<ProdQrPrintStatusBloc>().add(
//           ProdQrPrintStatusUpdate(
//             trnlotno: lotNo,
//           ),
//         );
//       }
//     } catch (e) {
//       log(e.toString());
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             "Print failed: $e",
//             style: TextStyle(
//               fontSize: _responsiveFont(
//                 context,
//                 13,
//               ),
//             ),
//           ),
//         ),
//       );
//     }
//   }
//
//   Widget _buildPdfPreview() {
//     final double margin = _responsiveSize(
//       context,
//       10,
//     );
//
//     return BlocBuilder<QrGenerateCubit, Uint8List?>(
//       builder: (context, state) {
//         if (state == null) {
//           return Center(
//             child: SizedBox(
//               height: _responsiveSize(
//                 context,
//                 34,
//               ),
//               width: _responsiveSize(
//                 context,
//                 34,
//               ),
//               child: CircularProgressIndicator(
//                 strokeWidth: _responsiveSize(
//                   context,
//                   3,
//                 ),
//                 color: appTheme.primary,
//               ),
//             ),
//           );
//         }
//
//         return LayoutBuilder(
//           builder: (context, constraints) {
//             return Padding(
//               padding: EdgeInsets.all(
//                 margin,
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(
//                   _responsiveSize(
//                     context,
//                     8,
//                   ),
//                 ),
//                 child: ClipRect(
//                   child: SizedBox(
//                     width: constraints.maxWidth,
//                     height: constraints.maxHeight,
//                     child: pdfview.PdfViewer.data(
//                       state,
//                       sourceName: "",
//                       params: pdfview.PdfViewerParams(
//                         backgroundColor: Colors.transparent,
//                         margin: 0,
//                         maxScale: 20,
//                         loadingBannerBuilder:
//                             (
//                             context,
//                             bytesDownloaded,
//                             totalBytes,
//                             ) {
//                           return Center(
//                             child: CircularProgressIndicator(
//                               value: totalBytes != null &&
//                                   totalBytes > 0
//                                   ? bytesDownloaded / totalBytes
//                                   : null,
//                               color: appTheme.primary,
//                               backgroundColor:
//                               appTheme.primary.withOpacity(0.12),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildPrintButton() {
//     return BlocBuilder<
//         ProdQrPrintStatusBloc,
//         ProdQrPrintStatusState>(
//       builder: (context, state) {
//         final bool isLoading =
//         state is ProdPrintStatusLoading;
//
//         final double horizontalPadding =
//         _responsiveSize(
//           context,
//           16,
//         );
//
//         final double verticalPadding =
//         _responsiveSize(
//           context,
//           10,
//         );
//
//         return SafeArea(
//           top: false,
//           child: Padding(
//             padding: EdgeInsets.fromLTRB(
//               horizontalPadding,
//               verticalPadding,
//               horizontalPadding,
//               verticalPadding,
//             ),
//             child: SizedBox(
//               width: double.infinity,
//               height: _responsiveSize(
//                 context,
//                 48,
//               ),
//               child: ElevatedButton(
//                 onPressed:
//                 isLoading ? null : _printQr,
//                 child: isLoading
//                     ? Row(
//                   mainAxisAlignment:
//                   MainAxisAlignment.center,
//                   mainAxisSize:
//                   MainAxisSize.min,
//                   children: [
//                     SizedBox(
//                       height: _responsiveSize(
//                         context,
//                         20,
//                       ),
//                       width: _responsiveSize(
//                         context,
//                         20,
//                       ),
//                       child:
//                       CircularProgressIndicator(
//                         strokeWidth:
//                         _responsiveSize(
//                           context,
//                           2,
//                         ),
//                         color: appTheme.white,
//                       ),
//                     ),
//                     SizedBox(
//                       width: _responsiveSize(
//                         context,
//                         10,
//                       ),
//                     ),
//                     Text(
//                       "Updating...",
//                       style: textTheme
//                           .bodyMedium!
//                           .copyWith(
//                         fontSize:
//                         _responsiveFont(
//                           context,
//                           14,
//                         ),
//                         color:
//                         appTheme.white,
//                         fontWeight:
//                         FontWeight.w700,
//                       ),
//                     ),
//                   ],
//                 )
//                     : Text(
//                   "Print Qr",
//                   style: textTheme
//                       .bodyMedium!
//                       .copyWith(
//                     fontSize:
//                     _responsiveFont(
//                       context,
//                       14,
//                     ),
//                     color: appTheme.white,
//                     fontWeight:
//                     FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<
//         ProdQrPrintStatusBloc,
//         ProdQrPrintStatusState>(
//       listener: (context, state) {
//         if (state is ProdPrintStatusSuccess) {
//           // Print status update API success howar por
//           // parent list reload hobe.
//           context.read<UserQrPrintBloc>().add(
//             GetUserQrPrintData(
//               userid: loggedUser.userId,
//               orgid: widget
//                   .userOrg.organizationId
//                   .toString(), type: widget.type,
//             ),
//           );
//
//           ScaffoldMessenger.of(context)
//               .showSnackBar(
//             SnackBar(
//               content: Text(
//                 "Print status updated successfully",
//                 style: TextStyle(
//                   fontSize: _responsiveFont(
//                     context,
//                     13,
//                   ),
//                 ),
//               ),
//             ),
//           );
//
//           // Parent page-e fire jabe.
//           Navigator.of(context).pop(true);
//         }
//
//         if (state is ProdPrintStatusError) {
//           ScaffoldMessenger.of(context)
//               .showSnackBar(
//             SnackBar(
//               content: Text(
//                 "Print status update failed: ${state.error}",
//                 style: TextStyle(
//                   fontSize: _responsiveFont(
//                     context,
//                     13,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }
//       },
//       child: Scaffold(
//         appBar: const CommonAppBar(
//           appBartitle: "Print Qr Code",
//         ),
//
//         // =======================================================
//         // PDF PREVIEW
//         // =======================================================
//         // Fixed 190 height remove kora hoyeche.
//         // Ekhon viewer available body space puro use korbe.
//         body: SafeArea(
//           top: false,
//           bottom: false,
//           child: SizedBox.expand(
//             child: _buildPdfPreview(),
//           ),
//         ),
//
//         // =======================================================
//         // PRINT BUTTON
//         // =======================================================
//         // Button PDF viewer-er same Column-e nei.
//         // Tai overlap/overflow hobe na.
//         bottomNavigationBar: _buildPrintButton(),
//       ),
//     );
//   }
// }
//


import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pdfrx/pdfrx.dart' as pdfview;
import 'package:permission_handler/permission_handler.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/pdf_service.dart';

import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';

import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';

import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';

import 'package:printing/printing.dart';

class PrintQrScreen extends StatelessWidget {
  const PrintQrScreen({
    super.key,
    required this.userBatchQrData,
    required this.userQrPrintBlocCtx,
    required this.userOrg,
    required this.type,
  });

  static const String routePath = "/printQr-screen";
  static const String routeName = "printQr-screen";

  final UserBatchQrData userBatchQrData;
  final BuildContext userQrPrintBlocCtx;
  final UserOrg userOrg;

  // ============================================================
  // LOT / NO_LOT
  // ============================================================
  final String type;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => QrGenerateCubit(),
        ),

        BlocProvider(
          create: (context) => ProdQrPrintStatusBloc(
            getService(),
          ),
        ),

        // Parent page-er existing UserQrPrintBloc reuse
        BlocProvider.value(
          value: BlocProvider.of<UserQrPrintBloc>(
            userQrPrintBlocCtx,
          ),
        ),
      ],

      child: PrintQrScreenBody(
        userBatchQrData: userBatchQrData,
        userQrPrintBlocCtx: userQrPrintBlocCtx,
        userOrg: userOrg,
        type: type,
      ),
    );
  }
}

class PrintQrScreenBody extends StatefulWidget {
  const PrintQrScreenBody({
    super.key,
    required this.userBatchQrData,
    required this.userQrPrintBlocCtx,
    required this.userOrg,
    required this.type,
  });

  final UserBatchQrData userBatchQrData;
  final BuildContext userQrPrintBlocCtx;
  final UserOrg userOrg;
  final String type;

  @override
  State<PrintQrScreenBody> createState() =>
      _PrintQrScreenBodyState();
}

class _PrintQrScreenBodyState
    extends State<PrintQrScreenBody> {
  late UserInfoModel loggedUser;

  // ============================================================
  // TYPE CHECK
  // ============================================================

  bool get _isNoLot =>
      widget.type.trim().toUpperCase() == "NO_LOT";

  @override
  void initState() {
    super.initState();

    loggedUser =
    context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    // ============================================================
    // PDF PREVIEW GENERATE
    //
    // NO_LOT => New Design
    // Others => Old Design
    // ============================================================

    context.read<QrGenerateCubit>().generateQr(
      widget.userBatchQrData,
      type: widget.type,
    );
  }

  // ============================================================
  // RESPONSIVE FONT
  // ============================================================

  double _responsiveFont(
      BuildContext context,
      double baseSize,
      ) {
    final size = MediaQuery.sizeOf(context);
    final shortestSide = size.shortestSide;

    final bool isTablet = shortestSide >= 600;

    final double scale = isTablet
        ? (shortestSide / 600)
        .clamp(1.10, 1.35)
        .toDouble()
        : (shortestSide / 390)
        .clamp(0.94, 1.08)
        .toDouble();

    return baseSize * scale;
  }

  // ============================================================
  // RESPONSIVE SIZE
  // ============================================================

  double _responsiveSize(
      BuildContext context,
      double baseSize,
      ) {
    final size = MediaQuery.sizeOf(context);
    final shortestSide = size.shortestSide;

    final bool isTablet = shortestSide >= 600;

    final double scale = isTablet
        ? (shortestSide / 600)
        .clamp(1.05, 1.28)
        .toDouble()
        : (shortestSide / 390)
        .clamp(0.94, 1.06)
        .toDouble();

    return baseSize * scale;
  }

  // ============================================================
  // PRINT QR
  // ============================================================

  Future<void> _printQr() async {
    await [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();

    if (!mounted) return;

    try {
      // ==========================================================
      // ACTUAL PRINT
      //
      // NO_LOT => createBatchQrPdfNoLot()
      // Normal => createBatchQrPdf()
      // ==========================================================

      final bool printStatus =
      await Printing.layoutPdf(
        onLayout: (format) {
          if (_isNoLot) {
            return PdfService.createBatchQrPdfNoLot(
              widget.userBatchQrData,
            );
          }

          // Existing/old design unchanged
          return PdfService.createBatchQrPdf(
            widget.userBatchQrData,
          );
        },
      );

      if (!mounted) return;

      if (!printStatus) {
        return;
      }

      // ==========================================================
      // PRINT STATUS REFERENCE
      //
      // NORMAL:
      // LOTNO
      //
      // NO_LOT:
      // TRNID
      //
      // Example:
      // W562610043100
      // ==========================================================

      final String? printReference = _isNoLot
          ? widget.userBatchQrData.trnid
          : widget.userBatchQrData.lotno;

      if (printReference == null ||
          printReference.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isNoLot
                  ? "TRNID not found. Print status not updated."
                  : "Lot no not found. Print status not updated.",
              style: TextStyle(
                fontSize: _responsiveFont(
                  context,
                  13,
                ),
              ),
            ),
          ),
        );

        return;
      }

      log(
        "==========================================",
      );

      log(
        "PRINT TYPE: ${widget.type}",
      );

      log(
        "PRINT REFERENCE: $printReference",
      );

      log(
        "==========================================",
      );

      // ==========================================================
      // PRINT STATUS UPDATE API
      // ==========================================================

      context.read<ProdQrPrintStatusBloc>().add(
        ProdQrPrintStatusUpdate(
          trnlotno: printReference,
        ),
      );
    } catch (e, stackTrace) {
      log(
        "PRINT QR ERROR",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Print failed: $e",
            style: TextStyle(
              fontSize: _responsiveFont(
                context,
                13,
              ),
            ),
          ),
        ),
      );
    }
  }

  // ============================================================
  // PDF PREVIEW
  // ============================================================

  Widget _buildPdfPreview() {
    final double margin = _responsiveSize(
      context,
      10,
    );

    return BlocBuilder<
        QrGenerateCubit,
        Uint8List?>(
      builder: (context, state) {
        if (state == null) {
          return Center(
            child: SizedBox(
              height: _responsiveSize(
                context,
                34,
              ),
              width: _responsiveSize(
                context,
                34,
              ),
              child:
              CircularProgressIndicator(
                strokeWidth:
                _responsiveSize(
                  context,
                  3,
                ),
                color: appTheme.primary,
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (
              context,
              constraints,
              ) {
            return Padding(
              padding: EdgeInsets.all(
                margin,
              ),
              child: ClipRRect(
                borderRadius:
                BorderRadius.circular(
                  _responsiveSize(
                    context,
                    8,
                  ),
                ),
                child: ClipRect(
                  child: SizedBox(
                    width:
                    constraints.maxWidth,
                    height:
                    constraints.maxHeight,
                    child:
                    pdfview.PdfViewer.data(
                      state,
                      sourceName: "",
                      params:
                      pdfview
                          .PdfViewerParams(
                        backgroundColor:
                        Colors.transparent,

                        margin: 0,

                        maxScale: 20,

                        loadingBannerBuilder:
                            (
                            context,
                            bytesDownloaded,
                            totalBytes,
                            ) {
                          return Center(
                            child:
                            CircularProgressIndicator(
                              value:
                              totalBytes !=
                                  null &&
                                  totalBytes >
                                      0
                                  ? bytesDownloaded /
                                  totalBytes
                                  : null,

                              color:
                              appTheme
                                  .primary,

                              backgroundColor:
                              appTheme
                                  .primary
                                  .withOpacity(
                                0.12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // PRINT BUTTON
  // ============================================================

  Widget _buildPrintButton() {
    return BlocBuilder<
        ProdQrPrintStatusBloc,
        ProdQrPrintStatusState>(
      builder: (context, state) {
        final bool isLoading =
        state
        is ProdPrintStatusLoading;

        final double
        horizontalPadding =
        _responsiveSize(
          context,
          16,
        );

        final double verticalPadding =
        _responsiveSize(
          context,
          10,
        );

        return SafeArea(
          top: false,

          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              verticalPadding,
              horizontalPadding,
              verticalPadding,
            ),

            child: SizedBox(
              width: double.infinity,

              height: _responsiveSize(
                context,
                48,
              ),

              child: ElevatedButton(
                onPressed:
                isLoading
                    ? null
                    : _printQr,

                child: isLoading
                    ? Row(
                  mainAxisAlignment:
                  MainAxisAlignment
                      .center,

                  mainAxisSize:
                  MainAxisSize
                      .min,

                  children: [
                    SizedBox(
                      height:
                      _responsiveSize(
                        context,
                        20,
                      ),

                      width:
                      _responsiveSize(
                        context,
                        20,
                      ),

                      child:
                      CircularProgressIndicator(
                        strokeWidth:
                        _responsiveSize(
                          context,
                          2,
                        ),

                        color:
                        appTheme
                            .white,
                      ),
                    ),

                    SizedBox(
                      width:
                      _responsiveSize(
                        context,
                        10,
                      ),
                    ),

                    Text(
                      "Updating...",
                      style:
                      textTheme
                          .bodyMedium!
                          .copyWith(
                        fontSize:
                        _responsiveFont(
                          context,
                          14,
                        ),

                        color:
                        appTheme
                            .white,

                        fontWeight:
                        FontWeight
                            .w700,
                      ),
                    ),
                  ],
                )
                    : Text(
                  "Print Qr",
                  style:
                  textTheme
                      .bodyMedium!
                      .copyWith(
                    fontSize:
                    _responsiveFont(
                      context,
                      14,
                    ),

                    color:
                    appTheme
                        .white,

                    fontWeight:
                    FontWeight
                        .w700,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        ProdQrPrintStatusBloc,
        ProdQrPrintStatusState>(
      listener: (context, state) {
        // ========================================================
        // PRINT STATUS SUCCESS
        // ========================================================

        if (state
        is ProdPrintStatusSuccess) {
          // Fresh list load.
          //
          // NO_LOT hole abar:
          //
          // type = NO_LOT
          //
          // pathano hobe.

          context
              .read<UserQrPrintBloc>()
              .add(
            GetUserQrPrintData(
              userid:
              loggedUser.userId,

              orgid: widget
                  .userOrg
                  .organizationId
                  .toString(),

              type: widget.type,
            ),
          );

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            SnackBar(
              content: Text(
                "Print status updated successfully",
                style: TextStyle(
                  fontSize:
                  _responsiveFont(
                    context,
                    13,
                  ),
                ),
              ),
            ),
          );

          // Parent page-e ফিরে যাবে
          Navigator.of(
            context,
          ).pop(
            true,
          );
        }

        // ========================================================
        // PRINT STATUS ERROR
        // ========================================================

        if (state
        is ProdPrintStatusError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            SnackBar(
              content: Text(
                "Print status update failed: "
                    "${state.error}",
                style: TextStyle(
                  fontSize:
                  _responsiveFont(
                    context,
                    13,
                  ),
                ),
              ),
            ),
          );
        }
      },

      child: Scaffold(
        appBar:
        const CommonAppBar(
          appBartitle:
          "Print Qr Code",
        ),

        // ========================================================
        // PDF PREVIEW
        // ========================================================

        body: SafeArea(
          top: false,
          bottom: false,

          child: SizedBox.expand(
            child:
            _buildPdfPreview(),
          ),
        ),

        // ========================================================
        // PRINT BUTTON
        // ========================================================

        bottomNavigationBar:
        _buildPrintButton(),
      ),
    );
  }
}