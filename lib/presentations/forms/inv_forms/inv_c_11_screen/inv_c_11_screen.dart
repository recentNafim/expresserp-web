//
//
//
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/cubit/grn_item_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_on_hand_qty_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
//
// import '../../../../core/utils/healper_functions.dart';
//
// class InvC11Screen extends StatelessWidget {
//   const InvC11Screen({super.key, required this.fromName});
//
//   static const String routeName = "INV-C-11-SCREEN";
//   static const String routePath = "/INV-C-11-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => GrnRcvBloc(getService())),
//         BlocProvider(create: (context) => GrnOnHandQtyBloc(getService())),
//         BlocProvider(create: (context) => RackQrCubit()),
//         BlocProvider(create: (context) => GrnItemQrCubit()),
//       ],
//       child: InvC11ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class InvC11ScreenBody extends StatefulWidget {
//   const InvC11ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<InvC11ScreenBody> createState() => _InvC11ScreenBodyState();
// }
//
// class _InvC11ScreenBodyState extends State<InvC11ScreenBody> {
//   final TextEditingController lotNoController = TextEditingController();
//   final FocusNode lotNoFocusNode = FocusNode();
//
//   final MobileScannerController controller = MobileScannerController();
//
//   GrnQr? grnQr;
//   List<String> rackQrData = [];
//   late UserInfoModel loggedUser;
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//   }
//
//   @override
//   void dispose() {
//     lotNoController.dispose();
//     lotNoFocusNode.dispose();
//     controller.dispose();
//     super.dispose();
//   }
//
//   String _cleanQrText(dynamic value) {
//     return (value ?? "")
//         .toString()
//         .replaceAll('\u0000', '')
//         .replaceAll(RegExp(r'[\r\n\t]'), '')
//         .trim();
//   }
//
//   double _toDouble(dynamic value) {
//     return double.tryParse(_cleanQrText(value)) ?? 0;
//   }
//
//   void _showSnack(String message, Color color) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: color,
//       ),
//     );
//   }
//
//   Future<void> _scanItemQr() async {
//     try {
//       final data = await buildScanner(context, controller);
//
//       if (!mounted) return;
//
//       log("========== INV-C-11 RAW ITEM QR DATA ==========");
//       log("RAW DATA: $data");
//       log("==============================================");
//
//       context.read<GrnItemQrCubit>().setItemData(
//         grnItemQrData: data,
//       );
//     } catch (e) {
//       log("========== INV-C-11 ITEM QR SCAN ERROR ==========");
//       log("ERROR: $e");
//       log("================================================");
//
//       _showSnack("Item QR scan failed: $e", Colors.red);
//     }
//   }
//
//   Future<void> _scanRackQr() async {
//     try {
//       final data = await buildScanner(context, controller);
//
//       if (!mounted) return;
//
//       log("========== INV-C-11 RAW RACK QR DATA ==========");
//       log("RAW DATA: $data");
//       log("==============================================");
//
//       context.read<RackQrCubit>().setrackData(rackQrData: data);
//     } catch (e) {
//       log("========== INV-C-11 RACK QR SCAN ERROR ==========");
//       log("ERROR: $e");
//       log("================================================");
//
//       _showSnack("Rack QR scan failed: $e", Colors.red);
//     }
//   }
//
//   void _receive() {
//     if (grnQr == null) {
//       _showSnack("Please scan Item QR first", Colors.red);
//       return;
//     }
//
//     if (rackQrData.isEmpty) {
//       _showSnack("Please scan Rack QR first", Colors.red);
//       return;
//     }
//
//     final cleanLotNo = _cleanQrText(grnQr?.lotNumber);
//     final cleanRackId = _cleanQrText(rackQrData[0]);
//     final splitQty = _toDouble(lotNoController.text);
//
//     if (cleanLotNo.isEmpty) {
//       _showSnack("Invalid Item QR: Lot number not found", Colors.red);
//       return;
//     }
//
//     if (cleanRackId.isEmpty) {
//       _showSnack("Invalid Rack QR", Colors.red);
//       return;
//     }
//
//     if (grnQr?.organizationId == null) {
//       _showSnack("Invalid Item QR: Organization id not found", Colors.red);
//       return;
//     }
//
//     if (grnQr?.inventoryItemId == null) {
//       _showSnack("Invalid Item QR: Item id not found", Colors.red);
//       return;
//     }
//
//     if (splitQty <= 0) {
//       _showSnack(
//         "On Hand Qty is Zero for Lot: $cleanLotNo",
//         Colors.red,
//       );
//       return;
//     }
//
//     log("========== INV-C-11 RECEIVE SUBMIT ==========");
//     log("USER ID: ${loggedUser.userId}");
//     log("ORG ID: ${grnQr!.organizationId}");
//     log("ITEM ID: ${grnQr!.inventoryItemId}");
//     log("RACK ID: $cleanRackId");
//     log("LOT NO: $cleanLotNo");
//     log("QTY: $splitQty");
//     log("============================================");
//
//     context.read<GrnRcvBloc>().add(
//       GrnRcv(
//         userId: loggedUser.userId.toString(),
//         orgId: grnQr!.organizationId!,
//         itemId: grnQr!.inventoryItemId!,
//         locId: cleanRackId,
//         lotNo: cleanLotNo,
//         pQty: splitQty.toString(),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: "inv11${widget.fromName}"),
//       body: BlocListener<GrnRcvBloc, GrnRcvState>(
//         listener: (context, state) {
//           if (state.isSuccess) {
//             _showSnack("Receive Successful", appTheme.primary);
//
//             context.read<GrnOnHandQtyBloc>().add(GrnOnHandQtyReset());
//             context.read<GrnItemQrCubit>().resetItemData();
//             context.read<RackQrCubit>().resetRackData();
//
//             lotNoController.clear();
//             lotNoFocusNode.unfocus();
//
//             grnQr = null;
//             rackQrData.clear();
//           } else if (state.error != null) {
//             _showSnack(
//               "Receive Failed: ${state.error.toString()}",
//               Colors.red,
//             );
//           }
//         },
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 15),
//           child: Column(
//             children: [
//               const SizedBox(height: 5),
//
//               Row(
//                 children: [
//                   Expanded(
//                     child: ReadQrWidget(
//                       qrType: "Item QR",
//                       onPressed: _scanItemQr,
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 10),
//
//               BlocConsumer<GrnItemQrCubit, GrnItemQrState>(
//                 listener: (context, state) {
//                   if (state is GrnItemQrDataLoaded) {
//                     lotNoController.clear();
//
//                     final lotNo = _cleanQrText(state.grnQr.lotNumber);
//
//                     log("========== INV-C-11 ITEM QR PARSED ==========");
//                     log("LOT NO: $lotNo");
//                     log("ORG ID: ${state.grnQr.organizationId}");
//                     log("ITEM ID: ${state.grnQr.inventoryItemId}");
//                     log("QR QTY: ${state.grnQr.qty}");
//                     log("ITEM NAME: ${state.grnQr.itemName}");
//                     log("============================================");
//
//                     if (lotNo.isEmpty) {
//                       _showSnack(
//                         "Invalid Item QR: Lot number not found",
//                         Colors.red,
//                       );
//                       return;
//                     }
//
//                     context.read<GrnOnHandQtyBloc>().add(
//                       GrnOnHandQtyGet(lotNo: lotNo),
//                     );
//                   }
//                 },
//                 builder: (context, state) {
//                   if (state is GrnItemQrInitial) {
//                     grnQr = null;
//                     return const SizedBox.shrink();
//                   }
//
//                   if (state is GrnItemQrDataLoaded) {
//                     grnQr = state.grnQr;
//
//                     return Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: appTheme.primary.withOpacity(0.2),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "#Lot : ${_cleanQrText(grnQr?.lotNumber)}",
//                             style: textTheme.bodyMedium,
//                           ),
//                           Text(
//                             grnQr?.itemName ?? "",
//                             style: textTheme.bodyMedium,
//                           ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Flexible(
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text("Qty: ", style: textTheme.bodyMedium),
//                                     const SizedBox(width: 5),
//                                     Expanded(
//                                       child: Text(
//                                         grnQr?.qty.toString() ?? "",
//                                         textAlign: TextAlign.right,
//                                         style: textTheme.bodyMedium,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(width: 5),
//                               Flexible(
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text("Org: ", style: textTheme.bodyMedium),
//                                     const SizedBox(width: 5),
//                                     Expanded(
//                                       child: Text(
//                                         grnQr?.organizationId.toString() ?? "",
//                                         textAlign: TextAlign.right,
//                                         style: textTheme.bodyMedium,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     );
//                   }
//
//                   return const SizedBox.shrink();
//                 },
//               ),
//
//               const SizedBox(height: 15),
//
//               ReadQrWidget(
//                 qrType: "Rack QR",
//                 onPressed: _scanRackQr,
//               ),
//
//               const SizedBox(height: 10),
//
//               BlocBuilder<RackQrCubit, RackQrState>(
//                 builder: (context, state) {
//                   if (state is RackQrInitial) {
//                     rackQrData.clear();
//                     return const SizedBox.shrink();
//                   }
//
//                   if (state is RackQrDataLoaded) {
//                     rackQrData = state.rackQRDatalist;
//
//                     final rackId = rackQrData.isEmpty
//                         ? ""
//                         : _cleanQrText(rackQrData[0]);
//
//                     return Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: appTheme.primary.withOpacity(0.2),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text("Rack Id", style: textTheme.bodyMedium),
//                           const SizedBox(width: 10),
//                           Text(rackId, style: textTheme.bodyMedium),
//                         ],
//                       ),
//                     );
//                   }
//
//                   return const SizedBox.shrink();
//                 },
//               ),
//
//               BlocConsumer<GrnOnHandQtyBloc, GrnOnHandQtyState>(
//                 listenWhen: (previous, current) => true,
//                 listener: (context, state) {
//                   if (state.isLoading) {
//                     log("========== INV-C-11 ON HAND LOADING ==========");
//                   }
//
//                   if (state.error != null) {
//                     lotNoController.clear();
//
//                     log("========== INV-C-11 ON HAND ERROR ==========");
//                     log("ERROR: ${state.error}");
//                     log("LOT NO: ${_cleanQrText(grnQr?.lotNumber)}");
//                     log("============================================");
//
//                     _showSnack(
//                       "On Hand Qty Load Failed: ${state.error}",
//                       Colors.red,
//                     );
//                   }
//
//                   if (state.isSuccess) {
//                     final onHandQty = _toDouble(
//                       state.onHandQty?.qrOnHandQty,
//                     );
//
//                     log("========== INV-C-11 ON HAND RESPONSE ==========");
//                     log("ON HAND QTY: $onHandQty");
//                     log("LOT NO: ${_cleanQrText(grnQr?.lotNumber)}");
//                     log("ORG ID: ${grnQr?.organizationId}");
//                     log("ITEM ID: ${grnQr?.inventoryItemId}");
//                     log("==============================================");
//
//                     if (onHandQty > 0) {
//                       lotNoController.text = onHandQty.toString();
//                     } else {
//                       lotNoController.clear();
//
//                       _showSnack(
//                         "On Hand Qty is Zero for Lot: ${_cleanQrText(grnQr?.lotNumber)}",
//                         Colors.red,
//                       );
//                     }
//                   }
//                 },
//                 buildWhen: (previous, current) => true,
//                 builder: (context, state) {
//                   if (state.isLoading) {
//                     return Container(
//                       width: double.infinity,
//                       margin: const EdgeInsets.only(top: 15),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: appTheme.primary.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         "Loading on hand quantity...",
//                         style: textTheme.bodyMedium,
//                       ),
//                     );
//                   }
//
//                   if (state.error != null) {
//                     return Container(
//                       width: double.infinity,
//                       margin: const EdgeInsets.only(top: 15),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.12),
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.red),
//                       ),
//                       child: Text(
//                         "On Hand Qty Load Failed\nLot: ${_cleanQrText(grnQr?.lotNumber)}",
//                         style: textTheme.bodyMedium?.copyWith(
//                           color: Colors.red,
//                         ),
//                       ),
//                     );
//                   }
//
//                   if (state.isSuccess) {
//                     final onHandQty = _toDouble(
//                       state.onHandQty?.qrOnHandQty,
//                     );
//
//                     if (onHandQty <= 0) {
//                       return Container(
//                         width: double.infinity,
//                         margin: const EdgeInsets.only(top: 15),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.12),
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: Colors.red),
//                         ),
//                         child: Text(
//                           "On Hand Qty: 0\nLot: ${_cleanQrText(grnQr?.lotNumber)}",
//                           style: textTheme.bodyMedium?.copyWith(
//                             color: Colors.red,
//                           ),
//                         ),
//                       );
//                     }
//
//                     return Column(
//                       children: [
//                         const SizedBox(height: 15),
//                         CommonTextFieldWidget(
//                           controller: lotNoController,
//                           focusNode: lotNoFocusNode,
//                           labelText: "Split Quantity",
//                           inputFormatters: [
//                             FilteringTextInputFormatter.allow(
//                               RegExp(r'^\d*\.?\d*'),
//                             ),
//                             NumericalRangeFormatter(
//                               min: 1,
//                               max: onHandQty,
//                             ),
//                           ],
//                           keyboardType: TextInputType.number,
//                           onChanged: (value) {},
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return "Please enter quantity";
//                             }
//
//                             final inputQty = _toDouble(value);
//
//                             if (inputQty <= 0) {
//                               return "Quantity must be greater than zero";
//                             }
//
//                             if (inputQty > onHandQty) {
//                               return "Quantity cannot be greater than on hand qty";
//                             }
//
//                             return null;
//                           },
//                         ),
//                       ],
//                     );
//                   }
//
//                   return const SizedBox.shrink();
//                 },
//               ),
//
//               const SizedBox(height: 15),
//
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   Flexible(
//                     child: BlocBuilder<GrnRcvBloc, GrnRcvState>(
//                       builder: (context, state) {
//                         return ElevatedButton(
//                           onPressed: state.isLoading ? null : _receive,
//                           child: Text(
//                             state.isLoading ? "Receiving..." : "Receive",
//                             style: textTheme.bodyMedium!.copyWith(
//                               color: appTheme.white,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 15),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }





// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/cubit/grn_item_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_on_hand_qty_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
//
// import '../../../../core/utils/healper_functions.dart';
//
// class InvC11Screen extends StatelessWidget {
//   const InvC11Screen({super.key, required this.fromName});
//   static const String routeName = "INV-C-11-SCREEN";
//   static const String routePath = "/INV-C-11-SCREEN";
//   final String fromName;
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => GrnRcvBloc(getService())),
//         BlocProvider(create: (context) => GrnOnHandQtyBloc(getService())),
//         BlocProvider(create: (context) => RackQrCubit()),
//         BlocProvider(create: (context) => GrnItemQrCubit()),
//       ],
//       child: InvC11ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class InvC11ScreenBody extends StatefulWidget {
//   const InvC11ScreenBody({super.key, required this.fromName});
//   final String fromName;
//   @override
//   State<InvC11ScreenBody> createState() => _InvC11ScreenBodyState();
// }
//
// class _InvC11ScreenBodyState extends State<InvC11ScreenBody> {
//   TextEditingController lotNoController = TextEditingController();
//   FocusNode lotNoFocusNode = FocusNode();
//   GrnQr? grnQr;
//   MobileScannerController controller = MobileScannerController();
//
//
//
//
//   String _cleanQrText(dynamic value) {
//     return (value ?? "")
//         .toString()
//         .replaceAll('\u0000', '')
//         .replaceAll(RegExp(r'[\r\n\t]'), '')
//         .trim();
//   }
//
//   double _toDouble(dynamic value) {
//     return double.tryParse(_cleanQrText(value)) ?? 0;
//   }
//
//   void _showSnack(String message, Color color) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: color,
//       ),
//     );
//   }
//
//
//
//
//
//   List<String> rackQrData = [];
//   late UserInfoModel loggedUser;
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     lotNoController.dispose();
//     lotNoFocusNode.dispose();
//     super.dispose();
//   }
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle:  "inv11"+widget.fromName),
//       body: BlocListener<GrnRcvBloc, GrnRcvState>(
//         listener: (context, state) {
//           if (state.isSuccess) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: const Text("Receive Successful"),
//                 backgroundColor: appTheme.primary,
//               ),
//             );
//             context.read<GrnOnHandQtyBloc>().add(GrnOnHandQtyReset());
//             lotNoController.clear();
//             lotNoFocusNode.unfocus();
//
//             context.read<GrnItemQrCubit>().resetItemData();
//             context.read<RackQrCubit>().resetRackData();
//           } else if (state.error != null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text("Receive Failed: ${state.error.toString()}"),
//                 backgroundColor: Colors.red,
//               ),
//             );
//           }
//         },
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 15),
//           child: Column(
//             children: [
//               const SizedBox(height: 5),
//               Row(
//                 children: [
//                   Expanded(
//                     child: ReadQrWidget(
//                       qrType: "Item QR",
//                       onPressed: () async {
//                         var data = await buildScanner(context, controller);
//                         if (context.mounted) {
//                           context.read<GrnItemQrCubit>().setItemData(
//                             grnItemQrData: data,
//                           );
//                         }
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(width: 10),
//               BlocConsumer<GrnItemQrCubit, GrnItemQrState>(
//                 // listener: (context, state) {
//                 //   if (state is GrnItemQrDataLoaded) {
//                 //     if (state.grnQr.lotNumber != null) {
//                 //       context.read<GrnOnHandQtyBloc>().add(
//                 //         GrnOnHandQtyGet(lotNo: state.grnQr.lotNumber!),
//                 //       );
//                 //     }
//                 //   }
//                 // },
//
//
//
//                 listener: (context, state) {
//                   if (state is GrnItemQrDataLoaded) {
//                     lotNoController.clear();
//
//                     final lotNo = _cleanQrText(state.grnQr.lotNumber);
//
//                     log("========== INV-C-11 ITEM QR PARSED ==========");
//                     log("LOT NO: $lotNo");
//                     log("ORG ID: ${state.grnQr.organizationId}");
//                     log("ITEM ID: ${state.grnQr.inventoryItemId}");
//                     log("QR QTY: ${state.grnQr.qty}");
//                     log("============================================");
//
//                     if (lotNo.isEmpty) {
//                       _showSnack("Invalid Item QR: Lot number not found", Colors.red);
//                       return;
//                     }
//
//                     context.read<GrnOnHandQtyBloc>().add(
//                       GrnOnHandQtyGet(lotNo: lotNo),
//                     );
//                   }
//                 },
//
//
//
//
//                 builder: (context, state) {
//                   if (state is GrnItemQrInitial) {
//                     grnQr = null;
//                   }
//                   if (state is GrnItemQrDataLoaded) {
//                     grnQr = state.grnQr;
//                     return Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: appTheme.primary.withOpacity(0.2),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "#Lot :${grnQr?.lotNumber?.toString() ?? ""}",
//                             style: textTheme.bodyMedium,
//                           ),
//                           Text(
//                             grnQr?.itemName ?? "",
//                             style: textTheme.bodyMedium,
//                           ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Flexible(
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text("Qty: ", style: textTheme.bodyMedium),
//                                     const SizedBox(width: 5),
//                                     Expanded(
//                                       child: Text(
//                                         grnQr?.qty.toString() ?? "",
//                                         textAlign: TextAlign.right,
//                                         style: textTheme.bodyMedium,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(width: 5),
//                               Flexible(
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text("Org: ", style: textTheme.bodyMedium),
//                                     const SizedBox(width: 5),
//                                     Expanded(
//                                       child: Text(
//                                         grnQr?.organizationId.toString() ?? "",
//                                         textAlign: TextAlign.right,
//                                         style: textTheme.bodyMedium,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     );
//                   }
//                   return Container();
//                 },
//               ),
//               const SizedBox(height: 15),
//               ReadQrWidget(
//                 qrType: "Rack QR",
//                 onPressed: () async {
//                   try {
//                     var data = await buildScanner(context, controller);
//                     if (context.mounted) {
//                       context.read<RackQrCubit>().setrackData(rackQrData: data);
//                     }
//                   } catch (e) {
//                     log(e.toString());
//                   }
//                 },
//               ),
//               BlocBuilder<RackQrCubit, RackQrState>(
//                 builder: (context, state) {
//                   if (state is RackQrInitial) {
//                     rackQrData.clear();
//                   }
//                   if (state is RackQrDataLoaded) {
//                     rackQrData = state.rackQRDatalist;
//                     return Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 10,
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: appTheme.primary.withOpacity(0.2),
//                       ),
//                       child: Column(
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text("Rack Id", style: textTheme.bodyMedium),
//                               const SizedBox(width: 10),
//                               Text(rackQrData[0], style: textTheme.bodyMedium),
//                             ],
//                           ),
//                         ],
//                       ),
//                     );
//                   }
//                   return Container();
//                 },
//               ),
//               BlocConsumer<GrnOnHandQtyBloc, GrnOnHandQtyState>(
//                 listenWhen: (previous, current) {
//                   final preQty = previous.onHandQty?.qrOnHandQty;
//                   final currQty = current.onHandQty?.qrOnHandQty;
//                   if (currQty == null || currQty == 0) return false;
//                   if (preQty == currQty) return false;
//                   return true;
//                 },
//                 listener: (context, state) {
//                   if (state.isSuccess) {
//                     lotNoController.text =
//                         state.onHandQty?.qrOnHandQty.toString() ?? "";
//                   }
//                 },
//                 buildWhen: (previous, current) {
//                   final preQty = previous.onHandQty?.qrOnHandQty;
//                   final currQty = current.onHandQty?.qrOnHandQty;
//                   if (currQty == null || currQty == 0) return false;
//                   if (preQty == currQty) return false;
//                   return true;
//                 },
//
//                 builder: (context, state) {
//                   if (state.isSuccess) {
//                     return Column(
//                       children: [
//                         const SizedBox(height: 15),
//                         CommonTextFieldWidget(
//                           controller: lotNoController,
//                           focusNode: lotNoFocusNode,
//                           labelText: "Split Quantity",
//                           inputFormatters: [
//                             FilteringTextInputFormatter.allow(
//                               RegExp(r'^\d*\.?\d*'),
//                             ),
//                             NumericalRangeFormatter(
//                               min: 1,
//                               max: state.onHandQty?.qrOnHandQty ?? 0,
//                             ),
//                           ],
//                           keyboardType: TextInputType.number,
//                           onChanged: (value) {},
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return "Please enter an quantity";
//                             }
//                             return null;
//                           },
//                         ),
//                       ],
//                     );
//                   }
//                   return const SizedBox.shrink();
//                 },
//               ),
//               const SizedBox(height: 15),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   Flexible(
//                     child: BlocBuilder<GrnRcvBloc, GrnRcvState>(
//                       builder: (context, state) {
//                         return ElevatedButton(
//                           onPressed: () {
//                             if (grnQr == null) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text("Please scan Item QR first"),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                               return;
//                             }
//                             if (rackQrData.isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text("Please scan Rack QR first"),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                               return;
//                             }
//                             if (lotNoController.text.isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text("On Hand Qty is Zero"),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                               return;
//                             }
//                             context.read<GrnRcvBloc>().add(
//                               GrnRcv(
//                                 userId: loggedUser.userId.toString(),
//                                 orgId: grnQr!.organizationId!,
//                                 itemId: grnQr!.inventoryItemId!,
//                                 locId: rackQrData[0],
//                                 lotNo: grnQr!.lotNumber!,
//                                 pQty: lotNoController.text.isEmpty
//                                     ? "0"
//                                     : lotNoController.text,
//                               ),
//                             );
//                           },
//                           child: Text(
//                             state.isLoading ? "Receiving..." : "Receive",
//                             style: textTheme.bodyMedium!.copyWith(
//                               color: appTheme.white,
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 15),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }





import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/cubit/grn_item_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_on_hand_qty_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';

import '../../../../core/utils/healper_functions.dart';

class InvC11Screen extends StatelessWidget {
  const InvC11Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-11-SCREEN";
  static const String routePath = "/INV-C-11-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GrnRcvBloc(getService())),
        BlocProvider(create: (context) => GrnOnHandQtyBloc(getService())),
        BlocProvider(create: (context) => RackQrCubit()),
        BlocProvider(create: (context) => GrnItemQrCubit()),
      ],
      child: InvC11ScreenBody(fromName: fromName),
    );
  }
}

class InvC11ScreenBody extends StatefulWidget {
  const InvC11ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<InvC11ScreenBody> createState() => _InvC11ScreenBodyState();
}

class _InvC11ScreenBodyState extends State<InvC11ScreenBody> {
  final TextEditingController lotNoController = TextEditingController();
  final FocusNode lotNoFocusNode = FocusNode();

  final MobileScannerController controller = MobileScannerController();

  GrnQr? grnQr;
  List<String> rackQrData = [];
  late UserInfoModel loggedUser;

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
  }

  @override
  void dispose() {
    lotNoController.dispose();
    lotNoFocusNode.dispose();
    controller.dispose();
    super.dispose();
  }

  String _cleanQrText(dynamic value) {
    return (value ?? "")
        .toString()
        .replaceAll('\u0000', '')
        .replaceAll(RegExp(r'[\r\n\t]'), '')
        .trim();
  }

  double _toDouble(dynamic value) {
    return double.tryParse(_cleanQrText(value)) ?? 0;
  }

  void _showSnack(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  Future<void> _scanItemQr() async {
    try {
      final data = await buildScanner(context, controller);

      if (!mounted) return;

      log("========== INV-C-11 RAW ITEM QR DATA ==========");
      log("RAW DATA: $data");
      log("==============================================");

      context.read<GrnItemQrCubit>().setItemData(
        grnItemQrData: data,
      );
    } catch (e) {
      log("========== INV-C-11 ITEM QR SCAN ERROR ==========");
      log("ERROR: $e");
      log("================================================");

      _showSnack("Item QR scan failed: $e", Colors.red);
    }
  }

  Future<void> _scanRackQr() async {
    try {
      final data = await buildScanner(context, controller);

      if (!mounted) return;

      log("========== INV-C-11 RAW RACK QR DATA ==========");
      log("RAW DATA: $data");
      log("==============================================");

      context.read<RackQrCubit>().setrackData(rackQrData: data);
    } catch (e) {
      log("========== INV-C-11 RACK QR SCAN ERROR ==========");
      log("ERROR: $e");
      log("================================================");

      _showSnack("Rack QR scan failed: $e", Colors.red);
    }
  }

  void _receive() {
    if (grnQr == null) {
      _showSnack("Please scan Item QR first", Colors.red);
      return;
    }

    if (rackQrData.isEmpty) {
      _showSnack("Please scan Rack QR first", Colors.red);
      return;
    }

    final cleanLotNo = _cleanQrText(grnQr?.lotNumber);
    final cleanRackId = _cleanQrText(rackQrData[0]);
    final splitQty = _toDouble(lotNoController.text);

    if (cleanLotNo.isEmpty) {
      _showSnack("Invalid Item QR: Lot number not found", Colors.red);
      return;
    }

    if (cleanRackId.isEmpty) {
      _showSnack("Invalid Rack QR", Colors.red);
      return;
    }

    if (grnQr?.organizationId == null) {
      _showSnack("Invalid Item QR: Organization id not found", Colors.red);
      return;
    }

    if (grnQr?.inventoryItemId == null) {
      _showSnack("Invalid Item QR: Item id not found", Colors.red);
      return;
    }

    if (splitQty <= 0) {
      _showSnack(
        "On Hand Qty is Zero for Lot: $cleanLotNo",
        Colors.red,
      );
      return;
    }

    log("========== INV-C-11 RECEIVE SUBMIT ==========");
    log("USER ID: ${loggedUser.userId}");
    log("ORG ID: ${grnQr!.organizationId}");
    log("ITEM ID: ${grnQr!.inventoryItemId}");
    log("RACK ID: $cleanRackId");
    log("LOT NO: $cleanLotNo");
    log("QTY: $splitQty");
    log("============================================");

    context.read<GrnRcvBloc>().add(
      GrnRcv(
        userId: loggedUser.userId.toString(),
        orgId: grnQr!.organizationId!,
        itemId: grnQr!.inventoryItemId!,
        locId: cleanRackId,
        lotNo: cleanLotNo,
        pQty: splitQty.toString(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "inv11${widget.fromName}"),
      body: BlocListener<GrnRcvBloc, GrnRcvState>(
        listener: (context, state) {
          if (state.isSuccess) {
            _showSnack("Receive Successful", appTheme.primary);

            context.read<GrnOnHandQtyBloc>().add(GrnOnHandQtyReset());
            context.read<GrnItemQrCubit>().resetItemData();
            context.read<RackQrCubit>().resetRackData();

            lotNoController.clear();
            lotNoFocusNode.unfocus();

            grnQr = null;
            rackQrData.clear();
          } else if (state.error != null) {
            _showSnack(
              "Receive Failed: ${state.error.toString()}",
              Colors.red,
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              const SizedBox(height: 5),

              Row(
                children: [
                  Expanded(
                    child: ReadQrWidget(
                      qrType: "Item QR",
                      onPressed: _scanItemQr,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              BlocConsumer<GrnItemQrCubit, GrnItemQrState>(
                listener: (context, state) {
                  if (state is GrnItemQrDataLoaded) {
                    lotNoController.clear();

                    final lotNo = _cleanQrText(state.grnQr.lotNumber);

                    log("========== INV-C-11 ITEM QR PARSED ==========");
                    log("LOT NO: $lotNo");
                    log("ORG ID: ${state.grnQr.organizationId}");
                    log("ITEM ID: ${state.grnQr.inventoryItemId}");
                    log("QR QTY: ${state.grnQr.qty}");
                    log("ITEM NAME: ${state.grnQr.itemName}");
                    log("============================================");

                    if (lotNo.isEmpty) {
                      _showSnack(
                        "Invalid Item QR: Lot number not found",
                        Colors.red,
                      );
                      return;
                    }

                    context.read<GrnOnHandQtyBloc>().add(
                      GrnOnHandQtyGet(lotNo: lotNo),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is GrnItemQrInitial) {
                    grnQr = null;
                    return const SizedBox.shrink();
                  }

                  if (state is GrnItemQrDataLoaded) {
                    grnQr = state.grnQr;

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: appTheme.primary.withOpacity(0.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "#Lot : ${_cleanQrText(grnQr?.lotNumber)}",
                            style: textTheme.bodyMedium,
                          ),
                          Text(
                            grnQr?.itemName ?? "",
                            style: textTheme.bodyMedium,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Qty: ", style: textTheme.bodyMedium),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        grnQr?.qty.toString() ?? "",
                                        textAlign: TextAlign.right,
                                        style: textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Org: ", style: textTheme.bodyMedium),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        grnQr?.organizationId.toString() ?? "",
                                        textAlign: TextAlign.right,
                                        style: textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),

              const SizedBox(height: 15),

              ReadQrWidget(
                qrType: "Rack QR",
                onPressed: _scanRackQr,
              ),

              const SizedBox(height: 10),

              BlocBuilder<RackQrCubit, RackQrState>(
                builder: (context, state) {
                  if (state is RackQrInitial) {
                    rackQrData.clear();
                    return const SizedBox.shrink();
                  }

                  if (state is RackQrDataLoaded) {
                    rackQrData = state.rackQRDatalist;

                    final rackId = rackQrData.isEmpty
                        ? ""
                        : _cleanQrText(rackQrData[0]);

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: appTheme.primary.withOpacity(0.2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Rack Id", style: textTheme.bodyMedium),
                          const SizedBox(width: 10),
                          Text(rackId, style: textTheme.bodyMedium),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),

              BlocConsumer<GrnOnHandQtyBloc, GrnOnHandQtyState>(
                listenWhen: (previous, current) => true,
                listener: (context, state) {
                  if (state.isLoading) {
                    log("========== INV-C-11 ON HAND LOADING ==========");
                  }

                  if (state.error != null) {
                    lotNoController.clear();

                    log("========== INV-C-11 ON HAND ERROR ==========");
                    log("ERROR: ${state.error}");
                    log("LOT NO: ${_cleanQrText(grnQr?.lotNumber)}");
                    log("============================================");

                    _showSnack(
                      "On Hand Qty Load Failed: ${state.error}",
                      Colors.red,
                    );
                  }

                  if (state.isSuccess) {
                    final onHandQty = _toDouble(
                      state.onHandQty?.qrOnHandQty,
                    );

                    log("========== INV-C-11 ON HAND RESPONSE ==========");
                    log("ON HAND QTY: $onHandQty");
                    log("LOT NO: ${_cleanQrText(grnQr?.lotNumber)}");
                    log("ORG ID: ${grnQr?.organizationId}");
                    log("ITEM ID: ${grnQr?.inventoryItemId}");
                    log("==============================================");

                    if (onHandQty > 0) {
                      lotNoController.text = onHandQty.toString();
                    } else {
                      lotNoController.clear();

                      _showSnack(
                        "On Hand Qty is Zero for Lot: ${_cleanQrText(grnQr?.lotNumber)}",
                        Colors.red,
                      );
                    }
                  }
                },
                buildWhen: (previous, current) => true,
                builder: (context, state) {
                  if (state.isLoading) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 15),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: appTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "Loading on hand quantity...",
                        style: textTheme.bodyMedium,
                      ),
                    );
                  }

                  if (state.error != null) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 15),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Text(
                        "On Hand Qty Load Failed\nLot: ${_cleanQrText(grnQr?.lotNumber)}",
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.red,
                        ),
                      ),
                    );
                  }

                  if (state.isSuccess) {
                    final onHandQty = _toDouble(
                      state.onHandQty?.qrOnHandQty,
                    );

                    if (onHandQty <= 0) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 15),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Text(
                          "On Hand Qty: 0\nLot: ${_cleanQrText(grnQr?.lotNumber)}",
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.red,
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        const SizedBox(height: 15),
                        CommonTextFieldWidget(
                          controller: lotNoController,
                          focusNode: lotNoFocusNode,
                          labelText: "Split Quantity",
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*'),
                            ),
                            NumericalRangeFormatter(
                              min: 1,
                              max: onHandQty,
                            ),
                          ],
                          keyboardType: TextInputType.number,
                          onChanged: (value) {},
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter quantity";
                            }

                            final inputQty = _toDouble(value);

                            if (inputQty <= 0) {
                              return "Quantity must be greater than zero";
                            }

                            if (inputQty > onHandQty) {
                              return "Quantity cannot be greater than on hand qty";
                            }

                            return null;
                          },
                        ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),

              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: BlocBuilder<GrnRcvBloc, GrnRcvState>(
                      builder: (context, state) {
                        return ElevatedButton(
                          onPressed: state.isLoading ? null : _receive,
                          child: Text(
                            state.isLoading ? "Receiving..." : "Receive",
                            style: textTheme.bodyMedium!.copyWith(
                              color: appTheme.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

