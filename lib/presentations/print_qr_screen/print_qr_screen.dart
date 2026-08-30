// // import 'dart:developer';
// // import 'dart:typed_data';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// //
// // import 'package:pdfrx/pdfrx.dart' as pdfview;
// // import 'package:permission_handler/permission_handler.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// //
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
// //
// // import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';
// // import 'package:printing/printing.dart';
// //
// // class PrintQrScreen extends StatelessWidget {
// //   const PrintQrScreen({
// //     super.key,
// //     required this.userBatchQrData,
// //     required this.userQrPrintBlocCtx,
// //     required this.userOrg,
// //   });
// //   static const String routePath = "/printQr-screen";
// //   static const String routeName = "printQr-screen";
// //   final UserBatchQrData userBatchQrData;
// //   final BuildContext userQrPrintBlocCtx;
// //   final UserOrg userOrg;
// //   @override
// //   Widget build(BuildContext context) {
// //     return MultiBlocProvider(
// //       providers: [
// //         BlocProvider(create: (context) => QrGenerateCubit()),
// //         BlocProvider(create: (context) => ProdQrPrintStatusBloc(getService())),
// //         BlocProvider.value(
// //           value: BlocProvider.of<UserQrPrintBloc>(userQrPrintBlocCtx),
// //         ),
// //       ],
// //       child: PrintQrScreenBody(
// //         userBatchQrData: userBatchQrData,
// //         userQrPrintBlocCtx: userQrPrintBlocCtx,
// //         userOrg: userOrg,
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
// //     required this.userOrg,
// //   });
// //   final UserBatchQrData userBatchQrData;
// //   final BuildContext userQrPrintBlocCtx;
// //   final UserOrg userOrg;
// //   @override
// //   State<PrintQrScreenBody> createState() => _PrintQrScreenBodyState();
// // }
// //
// // class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
// //   late UserInfoModel loggedUser;
// //   @override
// //   void initState() {
// //     context.read<QrGenerateCubit>().generateQr(widget.userBatchQrData);
// //     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //     super.initState();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: const CommonAppBar(appBartitle: "Print Qr Code"),
// //       body: Column(
// //         children: [
// //           BlocBuilder<QrGenerateCubit, Uint8List?>(
// //             builder: (context, state) {
// //               if (state != null) {
// //                 return Container(
// //                   margin: const EdgeInsets.all(10),
// //                   height: 190,
// //                   child: pdfview.PdfViewer.data(
// //                     state,
// //                     sourceName: "",
// //                     params: pdfview.PdfViewerParams(
// //                       backgroundColor: Colors.transparent,
// //                       margin: 0,
// //                       maxScale: 20,
// //                       loadingBannerBuilder:
// //                           (context, bytesDownloaded, totalBytes) => Center(
// //                             child: CircularProgressIndicator(
// //                               value: totalBytes != null
// //                                   ? bytesDownloaded / totalBytes
// //                                   : null,
// //                               backgroundColor: appTheme.primary,
// //                             ),
// //                           ),
// //                     ),
// //                   ),
// //                 );
// //               }
// //               return Container(height: 190);
// //             },
// //           ),
// //           ElevatedButton(
// //             onPressed: () async {
// //               // Request permissions
// //               Map<Permission, PermissionStatus> statuses = await [
// //                 Permission.location,
// //                 Permission.bluetooth,
// //                 Permission.bluetoothConnect,
// //                 Permission.bluetoothScan,
// //               ].request();
// //
// //               // Use context to select the device after checking mounted state
// //               if (!context.mounted) return;
// //               try {
// //                 var status = await Printing.layoutPdf(
// //                   // format: PdfPageFormat.standard.copyWith(
// //                   //   height: 2.5 * PdfPageFormat.inch,
// //                   //   width: 4.15 * PdfPageFormat.inch,
// //                   //   marginBottom: 0.05 * PdfPageFormat.cm,
// //                   //   marginLeft: 0.05 * PdfPageFormat.cm,
// //                   //   marginRight: 0.05 * PdfPageFormat.cm,
// //                   //   marginTop: 0.05 * PdfPageFormat.cm,
// //                   // ),
// //                   // dynamicLayout: true,
// //                   // forceCustomPrintPaper: true,
// //                   // usePrinterSettings: true,
// //                   onLayout: (format) =>
// //                       PdfService.createBatchQrPdf(widget.userBatchQrData),
// //                 );
// //                 if (!context.mounted) return;
// //                 if (status) {
// //                   context.read<ProdQrPrintStatusBloc>().add(
// //                     ProdQrPrintStatusUpdate(
// //                       trnlotno: widget.userBatchQrData.lotno!,
// //                     ),
// //                   );
// //                   widget.userQrPrintBlocCtx.read<UserQrPrintBloc>().add(
// //                     GetUserQrPrintData(
// //                       userid: loggedUser.userId,
// //                       orgid: widget.userOrg.organizationId.toString(),
// //                     ),
// //                   );
// //                 }
// //               } catch (e) {
// //                 log(e.toString());
// //               }
// //             },
// //             child: Text(
// //               "Print Qr",
// //               style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // Future<void> requestPermission() async {
// //   //   final permission = Permission.bluetooth.status;
// //
// //   //   if (await permission.isDenied) {
// //
// //   //     log(statuses.toString());
// //   //   }
// //   // }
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
//
// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import 'package:pdfrx/pdfrx.dart' as pdfview;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/bloc/prod_qr_print_status_bloc.dart';
//
// import 'package:pran_rfl_erp/presentations/print_qr_screen/cubit/qr_generate_cubit.dart';
// import 'package:printing/printing.dart';
//
// class PrintQrScreen extends StatelessWidget {
//   const PrintQrScreen({
//     super.key,
//     required this.userBatchQrData,
//     required this.userQrPrintBlocCtx,
//     required this.userOrg,
//   });
//
//   static const String routePath = "/printQr-screen";
//   static const String routeName = "printQr-screen";
//
//   final UserBatchQrData userBatchQrData;
//   final BuildContext userQrPrintBlocCtx;
//   final UserOrg userOrg;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => QrGenerateCubit()),
//         BlocProvider(create: (context) => ProdQrPrintStatusBloc(getService())),
//
//         // Parent page-er same UserQrPrintBloc ei page-e provide kora holo
//         BlocProvider.value(
//           value: BlocProvider.of<UserQrPrintBloc>(userQrPrintBlocCtx),
//         ),
//       ],
//       child: PrintQrScreenBody(
//         userBatchQrData: userBatchQrData,
//         userQrPrintBlocCtx: userQrPrintBlocCtx,
//         userOrg: userOrg,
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
//   });
//
//   final UserBatchQrData userBatchQrData;
//   final BuildContext userQrPrintBlocCtx;
//   final UserOrg userOrg;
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
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<QrGenerateCubit>().generateQr(widget.userBatchQrData);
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
//             const SnackBar(
//               content: Text("Lot no not found. Print status not updated."),
//             ),
//           );
//           return;
//         }
//
//         // Only status update event call hobe.
//         // List refresh ekhane hobe na.
//         // List refresh hobe ProdPrintStatusSuccess state ashar por.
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
//           content: Text("Print failed: $e"),
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<ProdQrPrintStatusBloc, ProdQrPrintStatusState>(
//       listener: (context, state) {
//         if (state is ProdPrintStatusSuccess) {
//           // Print status update API success howar por list reload hobe
//           context.read<UserQrPrintBloc>().add(
//             GetUserQrPrintData(
//               userid: loggedUser.userId,
//               orgid: widget.userOrg.organizationId.toString(),
//             ),
//           );
//
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text("Print status updated successfully"),
//             ),
//           );
//
//           // Print page close kore parent page-e fire jabe.
//           // Parent page-er BlocBuilder automatically updated list pabe.
//           Navigator.of(context).pop(true);
//         }
//
//         if (state is ProdPrintStatusError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text("Print status update failed: ${state.error}"),
//             ),
//           );
//         }
//       },
//       child: Scaffold(
//         appBar: const CommonAppBar(appBartitle: "Print Qr Code"),
//         body: Column(
//           children: [
//             BlocBuilder<QrGenerateCubit, Uint8List?>(
//               builder: (context, state) {
//                 if (state != null) {
//                   return Container(
//                     margin: const EdgeInsets.all(10),
//                     height: 190,
//                     child: pdfview.PdfViewer.data(
//                       state,
//                       sourceName: "",
//                       params: pdfview.PdfViewerParams(
//                         backgroundColor: Colors.transparent,
//                         margin: 0,
//                         maxScale: 20,
//                         loadingBannerBuilder:
//                             (context, bytesDownloaded, totalBytes) => Center(
//                           child: CircularProgressIndicator(
//                             value: totalBytes != null
//                                 ? bytesDownloaded / totalBytes
//                                 : null,
//                             backgroundColor: appTheme.primary,
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 }
//
//                 return Container(height: 190);
//               },
//             ),
//
//             BlocBuilder<ProdQrPrintStatusBloc, ProdQrPrintStatusState>(
//               builder: (context, state) {
//                 final bool isLoading = state is ProdPrintStatusLoading;
//
//                 return ElevatedButton(
//                   onPressed: isLoading ? null : _printQr,
//                   child: Text(
//                     isLoading ? "Updating..." : "Print Qr",
//                     style: textTheme.bodyMedium!.copyWith(
//                       color: appTheme.white,
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//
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
  });

  static const String routePath = "/printQr-screen";
  static const String routeName = "printQr-screen";

  final UserBatchQrData userBatchQrData;
  final BuildContext userQrPrintBlocCtx;
  final UserOrg userOrg;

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

        // Parent page-er existing UserQrPrintBloc same vabei use hobe.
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
  });

  final UserBatchQrData userBatchQrData;
  final BuildContext userQrPrintBlocCtx;
  final UserOrg userOrg;

  @override
  State<PrintQrScreenBody> createState() => _PrintQrScreenBodyState();
}

class _PrintQrScreenBodyState extends State<PrintQrScreenBody> {
  late UserInfoModel loggedUser;

  @override
  void initState() {
    super.initState();

    loggedUser =
    context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    context.read<QrGenerateCubit>().generateQr(
      widget.userBatchQrData,
    );
  }

  double _responsiveFont(
      BuildContext context,
      double baseSize,
      ) {
    final size = MediaQuery.sizeOf(context);
    final shortestSide = size.shortestSide;

    final bool isTablet = shortestSide >= 600;

    final double scale = isTablet
        ? (shortestSide / 600).clamp(1.10, 1.35).toDouble()
        : (shortestSide / 390).clamp(0.94, 1.08).toDouble();

    return baseSize * scale;
  }

  double _responsiveSize(
      BuildContext context,
      double baseSize,
      ) {
    final size = MediaQuery.sizeOf(context);
    final shortestSide = size.shortestSide;

    final bool isTablet = shortestSide >= 600;

    final double scale = isTablet
        ? (shortestSide / 600).clamp(1.05, 1.28).toDouble()
        : (shortestSide / 390).clamp(0.94, 1.06).toDouble();

    return baseSize * scale;
  }

  Future<void> _printQr() async {
    await [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();

    if (!mounted) return;

    try {
      final bool printStatus = await Printing.layoutPdf(
        onLayout: (format) => PdfService.createBatchQrPdf(
          widget.userBatchQrData,
        ),
      );

      if (!mounted) return;

      if (printStatus) {
        final String? lotNo = widget.userBatchQrData.lotno;

        if (lotNo == null || lotNo.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Lot no not found. Print status not updated.",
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

        // Print success hole status update API call hobe.
        context.read<ProdQrPrintStatusBloc>().add(
          ProdQrPrintStatusUpdate(
            trnlotno: lotNo,
          ),
        );
      }
    } catch (e) {
      log(e.toString());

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

  Widget _buildPdfPreview() {
    final double margin = _responsiveSize(
      context,
      10,
    );

    return BlocBuilder<QrGenerateCubit, Uint8List?>(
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
              child: CircularProgressIndicator(
                strokeWidth: _responsiveSize(
                  context,
                  3,
                ),
                color: appTheme.primary,
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: EdgeInsets.all(
                margin,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  _responsiveSize(
                    context,
                    8,
                  ),
                ),
                child: ClipRect(
                  child: SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: pdfview.PdfViewer.data(
                      state,
                      sourceName: "",
                      params: pdfview.PdfViewerParams(
                        backgroundColor: Colors.transparent,
                        margin: 0,
                        maxScale: 20,
                        loadingBannerBuilder:
                            (
                            context,
                            bytesDownloaded,
                            totalBytes,
                            ) {
                          return Center(
                            child: CircularProgressIndicator(
                              value: totalBytes != null &&
                                  totalBytes > 0
                                  ? bytesDownloaded / totalBytes
                                  : null,
                              color: appTheme.primary,
                              backgroundColor:
                              appTheme.primary.withOpacity(0.12),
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

  Widget _buildPrintButton() {
    return BlocBuilder<
        ProdQrPrintStatusBloc,
        ProdQrPrintStatusState>(
      builder: (context, state) {
        final bool isLoading =
        state is ProdPrintStatusLoading;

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
            child: SizedBox(
              width: double.infinity,
              height: _responsiveSize(
                context,
                48,
              ),
              child: ElevatedButton(
                onPressed:
                isLoading ? null : _printQr,
                child: isLoading
                    ? Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  mainAxisSize:
                  MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: _responsiveSize(
                        context,
                        20,
                      ),
                      width: _responsiveSize(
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
                    ),
                    SizedBox(
                      width: _responsiveSize(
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
                        color:
                        appTheme.white,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ],
                )
                    : Text(
                  "Print Qr",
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
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
        ProdQrPrintStatusBloc,
        ProdQrPrintStatusState>(
      listener: (context, state) {
        if (state is ProdPrintStatusSuccess) {
          // Print status update API success howar por
          // parent list reload hobe.
          context.read<UserQrPrintBloc>().add(
            GetUserQrPrintData(
              userid: loggedUser.userId,
              orgid: widget
                  .userOrg.organizationId
                  .toString(),
            ),
          );

          ScaffoldMessenger.of(context)
              .showSnackBar(
            SnackBar(
              content: Text(
                "Print status updated successfully",
                style: TextStyle(
                  fontSize: _responsiveFont(
                    context,
                    13,
                  ),
                ),
              ),
            ),
          );

          // Parent page-e fire jabe.
          Navigator.of(context).pop(true);
        }

        if (state is ProdPrintStatusError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            SnackBar(
              content: Text(
                "Print status update failed: ${state.error}",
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
      },
      child: Scaffold(
        appBar: const CommonAppBar(
          appBartitle: "Print Qr Code",
        ),

        // =======================================================
        // PDF PREVIEW
        // =======================================================
        // Fixed 190 height remove kora hoyeche.
        // Ekhon viewer available body space puro use korbe.
        body: SafeArea(
          top: false,
          bottom: false,
          child: SizedBox.expand(
            child: _buildPdfPreview(),
          ),
        ),

        // =======================================================
        // PRINT BUTTON
        // =======================================================
        // Button PDF viewer-er same Column-e nei.
        // Tai overlap/overflow hobe na.
        bottomNavigationBar: _buildPrintButton(),
      ),
    );
  }
}

