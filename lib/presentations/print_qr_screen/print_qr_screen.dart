// //
// // import 'dart:developer';
// // import 'dart:typed_data';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// //
// // import 'package:pdfrx/pdfrx.dart' as pdfview;
// // import 'package:permission_handler/permission_handler.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';
// // import 'package:printing/printing.dart';
// //
// // class PrintQrScreen extends StatelessWidget {
// //   const PrintQrScreen({
// //     super.key,
// //     required this.userBatchQrData,
// //     required this.userQrPrintBlocCtx,
// //     required this.userOrg, required this.type,
// //   });
// //
// //   static const String routePath = "/printQr-screen";
// //   static const String routeName = "printQr-screen";
// //
// //   final UserBatchQrData userBatchQrData;
// //   final BuildContext userQrPrintBlocCtx;
// //   final UserOrg userOrg;
// //   final String type;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MultiBlocProvider(
// //       providers: [
// //         BlocProvider(
// //           create: (context) => QrGenerateCubit(),
// //         ),
// //         BlocProvider(
// //           create: (context) => ProdQrPrintStatusBloc(
// //             getService(),
// //           ),
// //         ),
// //
// //         // Parent page-er existing UserQrPrintBloc same vabei use hobe.
// //         BlocProvider.value(
// //           value: BlocProvider.of<UserQrPrintBloc>(
// //             userQrPrintBlocCtx,
// //           ),
// //         ),
// //       ],
// //       child: PrintQrScreenBody(
// //         userBatchQrData: userBatchQrData,
// //         userQrPrintBlocCtx: userQrPrintBlocCtx,
// //         userOrg: userOrg, type: type,
// //       ),
// //     );
// //   }
// // }
// //
// // class PrintQrScreenBody extends StatefulWidget {
// //   const PrintQrScreenBody({
// //     super.key,
// //     required this.userBatchQrData,
// //     required this.userQrPrintBlocCtx,
// //     required this.userOrg, required this.type,
// //   });
// //
// //   final UserBatchQrData userBatchQrData;
// //   final BuildContext userQrPrintBlocCtx;
// //   final UserOrg userOrg;
// //   final String type;
// //
// //   @override
// //   State<PrintQrScreenBody> createState() => _PrintQrScreenBodyState();
// // }
// //
// // class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
// //   late UserInfoModel loggedUser;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     loggedUser =
// //     context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //
// //     context.read<QrGenerateCubit>().generateQr(
// //       widget.userBatchQrData,
// //     );
// //   }
// //
// //   double _responsiveFont(
// //       BuildContext context,
// //       double baseSize,
// //       ) {
// //     final size = MediaQuery.sizeOf(context);
// //     final shortestSide = size.shortestSide;
// //
// //     final bool isTablet = shortestSide >= 600;
// //
// //     final double scale = isTablet
// //         ? (shortestSide / 600).clamp(1.10, 1.35).toDouble()
// //         : (shortestSide / 390).clamp(0.94, 1.08).toDouble();
// //
// //     return baseSize * scale;
// //   }
// //
// //   double _responsiveSize(
// //       BuildContext context,
// //       double baseSize,
// //       ) {
// //     final size = MediaQuery.sizeOf(context);
// //     final shortestSide = size.shortestSide;
// //
// //     final bool isTablet = shortestSide >= 600;
// //
// //     final double scale = isTablet
// //         ? (shortestSide / 600).clamp(1.05, 1.28).toDouble()
// //         : (shortestSide / 390).clamp(0.94, 1.06).toDouble();
// //
// //     return baseSize * scale;
// //   }
// //
// //   Future<void> _printQr() async {
// //     await [
// //       Permission.location,
// //       Permission.bluetooth,
// //       Permission.bluetoothConnect,
// //       Permission.bluetoothScan,
// //     ].request();
// //
// //     if (!mounted) return;
// //
// //     try {
// //       final bool printStatus = await Printing.layoutPdf(
// //         onLayout: (format) => PdfService.createBatchQrPdf(
// //           widget.userBatchQrData,
// //         ),
// //       );
// //
// //       if (!mounted) return;
// //
// //       if (printStatus) {
// //         final String? lotNo = widget.userBatchQrData.lotno;
// //
// //         if (lotNo == null || lotNo.trim().isEmpty) {
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             SnackBar(
// //               content: Text(
// //                 "Lot no not found. Print status not updated.",
// //                 style: TextStyle(
// //                   fontSize: _responsiveFont(
// //                     context,
// //                     13,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           );
// //
// //           return;
// //         }
// //
// //         // Print success hole status update API call hobe.
// //         context.read<ProdQrPrintStatusBloc>().add(
// //           ProdQrPrintStatusUpdate(
// //             trnlotno: lotNo,
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       log(e.toString());
// //
// //       if (!mounted) return;
// //
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text(
// //             "Print failed: $e",
// //             style: TextStyle(
// //               fontSize: _responsiveFont(
// //                 context,
// //                 13,
// //               ),
// //             ),
// //           ),
// //         ),
// //       );
// //     }
// //   }
// //
// //   Widget _buildPdfPreview() {
// //     final double margin = _responsiveSize(
// //       context,
// //       10,
// //     );
// //
// //     return BlocBuilder<QrGenerateCubit, Uint8List?>(
// //       builder: (context, state) {
// //         if (state == null) {
// //           return Center(
// //             child: SizedBox(
// //               height: _responsiveSize(
// //                 context,
// //                 34,
// //               ),
// //               width: _responsiveSize(
// //                 context,
// //                 34,
// //               ),
// //               child: CircularProgressIndicator(
// //                 strokeWidth: _responsiveSize(
// //                   context,
// //                   3,
// //                 ),
// //                 color: appTheme.primary,
// //               ),
// //             ),
// //           );
// //         }
// //
// //         return LayoutBuilder(
// //           builder: (context, constraints) {
// //             return Padding(
// //               padding: EdgeInsets.all(
// //                 margin,
// //               ),
// //               child: ClipRRect(
// //                 borderRadius: BorderRadius.circular(
// //                   _responsiveSize(
// //                     context,
// //                     8,
// //                   ),
// //                 ),
// //                 child: ClipRect(
// //                   child: SizedBox(
// //                     width: constraints.maxWidth,
// //                     height: constraints.maxHeight,
// //                     child: pdfview.PdfViewer.data(
// //                       state,
// //                       sourceName: "",
// //                       params: pdfview.PdfViewerParams(
// //                         backgroundColor: Colors.transparent,
// //                         margin: 0,
// //                         maxScale: 20,
// //                         loadingBannerBuilder:
// //                             (
// //                             context,
// //                             bytesDownloaded,
// //                             totalBytes,
// //                             ) {
// //                           return Center(
// //                             child: CircularProgressIndicator(
// //                               value: totalBytes != null &&
// //                                   totalBytes > 0
// //                                   ? bytesDownloaded / totalBytes
// //                                   : null,
// //                               color: appTheme.primary,
// //                               backgroundColor:
// //                               appTheme.primary.withOpacity(0.12),
// //                             ),
// //                           );
// //                         },
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }
// //
// //   Widget _buildPrintButton() {
// //     return BlocBuilder<
// //         ProdQrPrintStatusBloc,
// //         ProdQrPrintStatusState>(
// //       builder: (context, state) {
// //         final bool isLoading =
// //         state is ProdPrintStatusLoading;
// //
// //         final double horizontalPadding =
// //         _responsiveSize(
// //           context,
// //           16,
// //         );
// //
// //         final double verticalPadding =
// //         _responsiveSize(
// //           context,
// //           10,
// //         );
// //
// //         return SafeArea(
// //           top: false,
// //           child: Padding(
// //             padding: EdgeInsets.fromLTRB(
// //               horizontalPadding,
// //               verticalPadding,
// //               horizontalPadding,
// //               verticalPadding,
// //             ),
// //             child: SizedBox(
// //               width: double.infinity,
// //               height: _responsiveSize(
// //                 context,
// //                 48,
// //               ),
// //               child: ElevatedButton(
// //                 onPressed:
// //                 isLoading ? null : _printQr,
// //                 child: isLoading
// //                     ? Row(
// //                   mainAxisAlignment:
// //                   MainAxisAlignment.center,
// //                   mainAxisSize:
// //                   MainAxisSize.min,
// //                   children: [
// //                     SizedBox(
// //                       height: _responsiveSize(
// //                         context,
// //                         20,
// //                       ),
// //                       width: _responsiveSize(
// //                         context,
// //                         20,
// //                       ),
// //                       child:
// //                       CircularProgressIndicator(
// //                         strokeWidth:
// //                         _responsiveSize(
// //                           context,
// //                           2,
// //                         ),
// //                         color: appTheme.white,
// //                       ),
// //                     ),
// //                     SizedBox(
// //                       width: _responsiveSize(
// //                         context,
// //                         10,
// //                       ),
// //                     ),
// //                     Text(
// //                       "Updating...",
// //                       style: textTheme
// //                           .bodyMedium!
// //                           .copyWith(
// //                         fontSize:
// //                         _responsiveFont(
// //                           context,
// //                           14,
// //                         ),
// //                         color:
// //                         appTheme.white,
// //                         fontWeight:
// //                         FontWeight.w700,
// //                       ),
// //                     ),
// //                   ],
// //                 )
// //                     : Text(
// //                   "Print Qr",
// //                   style: textTheme
// //                       .bodyMedium!
// //                       .copyWith(
// //                     fontSize:
// //                     _responsiveFont(
// //                       context,
// //                       14,
// //                     ),
// //                     color: appTheme.white,
// //                     fontWeight:
// //                     FontWeight.w700,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocListener<
// //         ProdQrPrintStatusBloc,
// //         ProdQrPrintStatusState>(
// //       listener: (context, state) {
// //         if (state is ProdPrintStatusSuccess) {
// //           // Print status update API success howar por
// //           // parent list reload hobe.
// //           context.read<UserQrPrintBloc>().add(
// //             GetUserQrPrintData(
// //               userid: loggedUser.userId,
// //               orgid: widget
// //                   .userOrg.organizationId
// //                   .toString(), type: widget.type,
// //             ),
// //           );
// //
// //           ScaffoldMessenger.of(context)
// //               .showSnackBar(
// //             SnackBar(
// //               content: Text(
// //                 "Print status updated successfully",
// //                 style: TextStyle(
// //                   fontSize: _responsiveFont(
// //                     context,
// //                     13,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           );
// //
// //           // Parent page-e fire jabe.
// //           Navigator.of(context).pop(true);
// //         }
// //
// //         if (state is ProdPrintStatusError) {
// //           ScaffoldMessenger.of(context)
// //               .showSnackBar(
// //             SnackBar(
// //               content: Text(
// //                 "Print status update failed: ${state.error}",
// //                 style: TextStyle(
// //                   fontSize: _responsiveFont(
// //                     context,
// //                     13,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           );
// //         }
// //       },
// //       child: Scaffold(
// //         appBar: const CommonAppBar(
// //           appBartitle: "Print Qr Code",
// //         ),
// //
// //         // =======================================================
// //         // PDF PREVIEW
// //         // =======================================================
// //         // Fixed 190 height remove kora hoyeche.
// //         // Ekhon viewer available body space puro use korbe.
// //         body: SafeArea(
// //           top: false,
// //           bottom: false,
// //           child: SizedBox.expand(
// //             child: _buildPdfPreview(),
// //           ),
// //         ),
// //
// //         // =======================================================
// //         // PRINT BUTTON
// //         // =======================================================
// //         // Button PDF viewer-er same Column-e nei.
// //         // Tai overlap/overflow hobe na.
// //         bottomNavigationBar: _buildPrintButton(),
// //       ),
// //     );
// //   }
// // }
// //
//
//
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import 'package:pdfrx/pdfrx.dart' as pdfview;
// import 'package:permission_handler/permission_handler.dart';
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
//
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
//
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
//
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
//
// import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
//
// import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';
//
// import 'package:printing/printing.dart';
//
// class PrintQrScreen extends StatelessWidget {
//   const PrintQrScreen({
//     super.key,
//     required this.userBatchQrData,
//     required this.userQrPrintBlocCtx,
//     required this.userOrg,
//     required this.type,
//   });
//
//   static const String routePath = "/printQr-screen";
//   static const String routeName = "printQr-screen";
//
//   final UserBatchQrData userBatchQrData;
//   final BuildContext userQrPrintBlocCtx;
//   final UserOrg userOrg;
//
//   // ============================================================
//   // LOT / NO_LOT
//   // ============================================================
//   final String type;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => QrGenerateCubit(),
//         ),
//
//         BlocProvider(
//           create: (context) => ProdQrPrintStatusBloc(
//             getService(),
//           ),
//         ),
//
//         // Parent page-er existing UserQrPrintBloc reuse
//         BlocProvider.value(
//           value: BlocProvider.of<UserQrPrintBloc>(
//             userQrPrintBlocCtx,
//           ),
//         ),
//       ],
//
//       child: PrintQrScreenBody(
//         userBatchQrData: userBatchQrData,
//         userQrPrintBlocCtx: userQrPrintBlocCtx,
//         userOrg: userOrg,
//         type: type,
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
//     required this.userOrg,
//     required this.type,
//   });
//
//   final UserBatchQrData userBatchQrData;
//   final BuildContext userQrPrintBlocCtx;
//   final UserOrg userOrg;
//   final String type;
//
//   @override
//   State<PrintQrScreenBody> createState() =>
//       _PrintQrScreenBodyState();
// }
//
// class _PrintQrScreenBodyState
//     extends State<PrintQrScreenBody> {
//   late UserInfoModel loggedUser;
//
//   // ============================================================
//   // TYPE CHECK
//   // ============================================================
//
//   bool get _isNoLot =>
//       widget.type.trim().toUpperCase() == "NO_LOT";
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser =
//     context
//         .read<LoggedUserInfoCubit>()
//         .state
//         .userInfoModel!;
//
//     // ============================================================
//     // PDF PREVIEW GENERATE
//     //
//     // NO_LOT => New Design
//     // Others => Old Design
//     // ============================================================
//
//     context.read<QrGenerateCubit>().generateQr(
//       widget.userBatchQrData,
//       type: widget.type,
//     );
//   }
//
//   // ============================================================
//   // RESPONSIVE FONT
//   // ============================================================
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
//         ? (shortestSide / 600)
//         .clamp(1.10, 1.35)
//         .toDouble()
//         : (shortestSide / 390)
//         .clamp(0.94, 1.08)
//         .toDouble();
//
//     return baseSize * scale;
//   }
//
//   // ============================================================
//   // RESPONSIVE SIZE
//   // ============================================================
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
//         ? (shortestSide / 600)
//         .clamp(1.05, 1.28)
//         .toDouble()
//         : (shortestSide / 390)
//         .clamp(0.94, 1.06)
//         .toDouble();
//
//     return baseSize * scale;
//   }
//
//   // ============================================================
//   // PRINT QR
//   // ============================================================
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
//       // ==========================================================
//       // ACTUAL PRINT
//       //
//       // NO_LOT => createBatchQrPdfNoLot()
//       // Normal => createBatchQrPdf()
//       // ==========================================================
//
//       final bool printStatus =
//       await Printing.layoutPdf(
//         onLayout: (format) {
//           if (_isNoLot) {
//             return PdfService.createBatchQrPdfNoLot(
//               widget.userBatchQrData,
//             );
//           }
//
//           // Existing/old design unchanged
//           return PdfService.createBatchQrPdf(
//             widget.userBatchQrData,
//           );
//         },
//       );
//
//       if (!mounted) return;
//
//       if (!printStatus) {
//         return;
//       }
//
//       // ==========================================================
//       // PRINT STATUS REFERENCE
//       //
//       // NORMAL:
//       // LOTNO
//       //
//       // NO_LOT:
//       // TRNID
//       //
//       // Example:
//       // W562610043100
//       // ==========================================================
//
//       final String? printReference = _isNoLot
//           ? widget.userBatchQrData.trnid
//           : widget.userBatchQrData.lotno;
//
//       if (printReference == null ||
//           printReference.trim().isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               _isNoLot
//                   ? "TRNID not found. Print status not updated."
//                   : "Lot no not found. Print status not updated.",
//               style: TextStyle(
//                 fontSize: _responsiveFont(
//                   context,
//                   13,
//                 ),
//               ),
//             ),
//           ),
//         );
//
//         return;
//       }
//
//       log(
//         "==========================================",
//       );
//
//       log(
//         "PRINT TYPE: ${widget.type}",
//       );
//
//       log(
//         "PRINT REFERENCE: $printReference",
//       );
//
//       log(
//         "==========================================",
//       );
//
//       // ==========================================================
//       // PRINT STATUS UPDATE API
//       // ==========================================================
//
//       context.read<ProdQrPrintStatusBloc>().add(
//         ProdQrPrintStatusUpdate(
//           trnlotno: printReference,
//         ),
//       );
//     } catch (e, stackTrace) {
//       log(
//         "PRINT QR ERROR",
//         error: e,
//         stackTrace: stackTrace,
//       );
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
//   // ============================================================
//   // PDF PREVIEW
//   // ============================================================
//
//   Widget _buildPdfPreview() {
//     final double margin = _responsiveSize(
//       context,
//       10,
//     );
//
//     return BlocBuilder<
//         QrGenerateCubit,
//         Uint8List?>(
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
//               child:
//               CircularProgressIndicator(
//                 strokeWidth:
//                 _responsiveSize(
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
//           builder: (
//               context,
//               constraints,
//               ) {
//             return Padding(
//               padding: EdgeInsets.all(
//                 margin,
//               ),
//               child: ClipRRect(
//                 borderRadius:
//                 BorderRadius.circular(
//                   _responsiveSize(
//                     context,
//                     8,
//                   ),
//                 ),
//                 child: ClipRect(
//                   child: SizedBox(
//                     width:
//                     constraints.maxWidth,
//                     height:
//                     constraints.maxHeight,
//                     child:
//                     pdfview.PdfViewer.data(
//                       state,
//                       sourceName: "",
//                       params:
//                       pdfview
//                           .PdfViewerParams(
//                         backgroundColor:
//                         Colors.transparent,
//
//                         margin: 0,
//
//                         maxScale: 20,
//
//                         loadingBannerBuilder:
//                             (
//                             context,
//                             bytesDownloaded,
//                             totalBytes,
//                             ) {
//                           return Center(
//                             child:
//                             CircularProgressIndicator(
//                               value:
//                               totalBytes !=
//                                   null &&
//                                   totalBytes >
//                                       0
//                                   ? bytesDownloaded /
//                                   totalBytes
//                                   : null,
//
//                               color:
//                               appTheme
//                                   .primary,
//
//                               backgroundColor:
//                               appTheme
//                                   .primary
//                                   .withOpacity(
//                                 0.12,
//                               ),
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
//   // ============================================================
//   // PRINT BUTTON
//   // ============================================================
//
//   Widget _buildPrintButton() {
//     return BlocBuilder<
//         ProdQrPrintStatusBloc,
//         ProdQrPrintStatusState>(
//       builder: (context, state) {
//         final bool isLoading =
//         state
//         is ProdPrintStatusLoading;
//
//         final double
//         horizontalPadding =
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
//
//           child: Padding(
//             padding: EdgeInsets.fromLTRB(
//               horizontalPadding,
//               verticalPadding,
//               horizontalPadding,
//               verticalPadding,
//             ),
//
//             child: SizedBox(
//               width: double.infinity,
//
//               height: _responsiveSize(
//                 context,
//                 48,
//               ),
//
//               child: ElevatedButton(
//                 onPressed:
//                 isLoading
//                     ? null
//                     : _printQr,
//
//                 child: isLoading
//                     ? Row(
//                   mainAxisAlignment:
//                   MainAxisAlignment
//                       .center,
//
//                   mainAxisSize:
//                   MainAxisSize
//                       .min,
//
//                   children: [
//                     SizedBox(
//                       height:
//                       _responsiveSize(
//                         context,
//                         20,
//                       ),
//
//                       width:
//                       _responsiveSize(
//                         context,
//                         20,
//                       ),
//
//                       child:
//                       CircularProgressIndicator(
//                         strokeWidth:
//                         _responsiveSize(
//                           context,
//                           2,
//                         ),
//
//                         color:
//                         appTheme
//                             .white,
//                       ),
//                     ),
//
//                     SizedBox(
//                       width:
//                       _responsiveSize(
//                         context,
//                         10,
//                       ),
//                     ),
//
//                     Text(
//                       "Updating...",
//                       style:
//                       textTheme
//                           .bodyMedium!
//                           .copyWith(
//                         fontSize:
//                         _responsiveFont(
//                           context,
//                           14,
//                         ),
//
//                         color:
//                         appTheme
//                             .white,
//
//                         fontWeight:
//                         FontWeight
//                             .w700,
//                       ),
//                     ),
//                   ],
//                 )
//                     : Text(
//                   "Print Qr",
//                   style:
//                   textTheme
//                       .bodyMedium!
//                       .copyWith(
//                     fontSize:
//                     _responsiveFont(
//                       context,
//                       14,
//                     ),
//
//                     color:
//                     appTheme
//                         .white,
//
//                     fontWeight:
//                     FontWeight
//                         .w700,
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
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<
//         ProdQrPrintStatusBloc,
//         ProdQrPrintStatusState>(
//       listener: (context, state) {
//         // ========================================================
//         // PRINT STATUS SUCCESS
//         // ========================================================
//
//         if (state
//         is ProdPrintStatusSuccess) {
//           // Fresh list load.
//           //
//           // NO_LOT hole abar:
//           //
//           // type = NO_LOT
//           //
//           // pathano hobe.
//
//           context
//               .read<UserQrPrintBloc>()
//               .add(
//             GetUserQrPrintData(
//               userid:
//               loggedUser.userId,
//
//               orgid: widget
//                   .userOrg
//                   .organizationId
//                   .toString(),
//
//               type: widget.type,
//             ),
//           );
//
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(
//             SnackBar(
//               content: Text(
//                 "Print status updated successfully",
//                 style: TextStyle(
//                   fontSize:
//                   _responsiveFont(
//                     context,
//                     13,
//                   ),
//                 ),
//               ),
//             ),
//           );
//
//           // Parent page-e ফিরে যাবে
//           Navigator.of(
//             context,
//           ).pop(
//             true,
//           );
//         }
//
//         // ========================================================
//         // PRINT STATUS ERROR
//         // ========================================================
//
//         if (state
//         is ProdPrintStatusError) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(
//             SnackBar(
//               content: Text(
//                 "Print status update failed: "
//                     "${state.error}",
//                 style: TextStyle(
//                   fontSize:
//                   _responsiveFont(
//                     context,
//                     13,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }
//       },
//
//       child: Scaffold(
//         appBar:
//         const CommonAppBar(
//           appBartitle:
//           "Print Qr Code",
//         ),
//
//         // ========================================================
//         // PDF PREVIEW
//         // ========================================================
//
//         body: SafeArea(
//           top: false,
//           bottom: false,
//
//           child: SizedBox.expand(
//             child:
//             _buildPdfPreview(),
//           ),
//         ),
//
//         // ========================================================
//         // PRINT BUTTON
//         // ========================================================
//
//         bottomNavigationBar:
//         _buildPrintButton(),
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
import 'package:xprinter_flutter/xprinter_flutter.dart';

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

  // XP-365B direct printer
  final XPrinterFlutter _xPrinter = XPrinterFlutter.instance;
  bool _isDirectPrinting = false;
  String? _connectedPrinterName;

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
  // XP-365B DIRECT PRINT - SAFE STORED SETTINGS MODE
  //
  // IMPORTANT:
  // Do NOT send SIZE / GAP / OFFSET / SPEED / DENSITY /
  // DIRECTION / REFERENCE to XP-365B here.
  //
  // Our device test confirmed that the printer works correctly when
  // its stored settings are left untouched.
  // ============================================================

  String _safeTsplValue(String value) {
    return value
        .replaceAll('"', "'")
        .replaceAll('\r', ' ')
        .replaceAll('\n', ' ')
        .trim();
  }

  String? get _currentPrintReference {
    return _isNoLot
        ? widget.userBatchQrData.trnid
        : widget.userBatchQrData.lotno;
  }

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

  Future<void> _directPrintXp365b() async {
    if (_isDirectPrinting) {
      return;
    }

    final String? rawReference =
        _currentPrintReference;

    if (rawReference == null ||
        rawReference.trim().isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isNoLot
                ? "TRNID not found. Direct print cancelled."
                : "Lot no not found. Direct print cancelled.",
          ),
        ),
      );

      return;
    }

    // Same PDF bytes that are currently shown in the preview.
    final Uint8List? pdfBytes =
        context.read<QrGenerateCubit>().state;

    if (pdfBytes == null ||
        pdfBytes.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "QR preview is not ready yet.",
          ),
        ),
      );

      return;
    }

    final bool connected =
    await _ensureXp365bConnected();

    if (!connected || !mounted) {
      return;
    }

    try {
      setState(() {
        _isDirectPrinting = true;
      });

      // Rasterize ONLY the first PDF page.
      //
      // 203 DPI matches XP-365B's common thermal resolution.
      final rasterStream =
      Printing.raster(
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
        throw StateError(
          "Unable to rasterize QR preview.",
        );
      }

      final Uint8List rawTspl =
      _buildTsplBitmapFromRgba(
        rgba: firstPage.pixels,
        sourceWidth: firstPage.width,
        sourceHeight: firstPage.height,
      );

      // Raw bytes are required because TSPL BITMAP contains binary data.
      await _xPrinter.printRaw(
        rawTspl,
      );

      if (!mounted) return;

      final String printReference =
      _safeTsplValue(
        rawReference,
      );

      log(
        "==========================================",
      );
      log(
        "DIRECT XP-365B PDF/IMAGE PRINT SUCCESS",
      );
      log(
        "PRINT TYPE: ${widget.type}",
      );
      log(
        "PRINT REFERENCE: $printReference",
      );
      log(
        "PRINTER: ${_connectedPrinterName ?? "Connected XP-365B"}",
      );
      log(
        "==========================================",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Full label direct print sent to XP-365B.",
          ),
        ),
      );

      // Existing business flow stays unchanged.
      context.read<ProdQrPrintStatusBloc>().add(
        ProdQrPrintStatusUpdate(
          trnlotno: printReference,
        ),
      );
    } catch (e, stackTrace) {
      log(
        "DIRECT XP-365B PRINT ERROR",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Direct print failed: $e",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDirectPrinting = false;
        });
      }
    }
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
        state is ProdPrintStatusLoading;

        final bool disableButtons =
            isLoading || _isDirectPrinting;

        final double horizontalPadding =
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: _responsiveSize(
                    context,
                    48,
                  ),
                  child: ElevatedButton.icon(
                    onPressed: disableButtons
                        ? null
                        : _directPrintXp365b,
                    icon: _isDirectPrinting
                        ? SizedBox(
                      width: _responsiveSize(
                        context,
                        20,
                      ),
                      height: _responsiveSize(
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
                        color: appTheme.white,
                      ),
                    )
                        : const Icon(
                      Icons.print_rounded,
                    ),
                    label: Text(
                      _isDirectPrinting
                          ? "Printing..."
                          : "Direct Print Full PDF 75x100",
                      style: textTheme
                          .bodyMedium!
                          .copyWith(
                        fontSize:
                        _responsiveFont(
                          context,
                          14,
                        ),
                        color: appTheme.white,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: _responsiveSize(
                    context,
                    8,
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: _responsiveSize(
                    context,
                    48,
                  ),
                  child: OutlinedButton(
                    onPressed: disableButtons
                        ? null
                        : _printQr,
                    child: isLoading
                        ? Row(
                      mainAxisAlignment:
                      MainAxisAlignment
                          .center,
                      mainAxisSize:
                      MainAxisSize.min,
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
                          style: textTheme
                              .bodyMedium!
                              .copyWith(
                            fontSize:
                            _responsiveFont(
                              context,
                              14,
                            ),
                            fontWeight:
                            FontWeight
                                .w700,
                          ),
                        ),
                      ],
                    )
                        : Text(
                      "Print Qr (System Dialog)",
                      style: textTheme
                          .bodyMedium!
                          .copyWith(
                        fontSize:
                        _responsiveFont(
                          context,
                          14,
                        ),
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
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
