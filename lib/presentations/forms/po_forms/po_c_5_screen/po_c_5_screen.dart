// //
// // import 'dart:convert';
// // import 'dart:developer';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:mobile_scanner/mobile_scanner.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// // import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// //
// // import '../../../../app_data/models/user_info_model.dart';
// // import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
// //
// // class PoC5Screen extends StatelessWidget {
// //   const PoC5Screen({super.key, required this.fromName});
// //
// //   static const String routeName = "PO-C-5-SCREEN";
// //   static const String routePath = "/PO-C-5-SCREEN";
// //
// //   final String fromName;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return POC5ScreenBody(fromName: fromName);
// //   }
// // }
// //
// // class POC5ScreenBody extends StatefulWidget {
// //   const POC5ScreenBody({super.key, required this.fromName});
// //
// //   final String fromName;
// //
// //   @override
// //   State<POC5ScreenBody> createState() => _POC5ScreenBodyState();
// // }
// //
// // class _POC5ScreenBodyState extends State<POC5ScreenBody> {
// //   final MobileScannerController controller = MobileScannerController();
// //
// //   List<String> itemQrData = [];
// //   bool _isReceiving = false;
// //
// //   late UserInfoModel loggedUser;
// //
// //   @override
// //   void initState() {
// //     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //     super.initState();
// //   }
// //
// //   @override
// //   void dispose() {
// //     controller.dispose();
// //     super.dispose();
// //   }
// //
// //   List<String> _normalizeQrData(dynamic data) {
// //     if (data == null) return [];
// //
// //     if (data is List) {
// //       return data.map((e) => e.toString().trim()).toList();
// //     }
// //
// //     final raw = data.toString().trim();
// //     if (raw.isEmpty) return [];
// //
// //     return raw.split('\n').map((e) => e.trim()).toList();
// //   }
// //
// //   String _valueAt(List<String> data, int index) {
// //     if (index < 0 || index >= data.length) return '';
// //     return data[index].trim();
// //   }
// //
// //   Map<String, String> _parseGrnQr(List<String> data) {
// //     return {
// //       "lot": _valueAt(data, 0),
// //       "organizationId": _valueAt(data, 1),
// //       "qty": _valueAt(data, 2),
// //       "inventoryItemId": _valueAt(data, 3),
// //       "itemDesc": _valueAt(data, 4),
// //       "subInventoryCode": _valueAt(data, 5),
// //       "locatorDesc": _valueAt(data, 6),
// //       "locatorId": _valueAt(data, 7),
// //       "poHeaderId": _valueAt(data, 8),
// //       "poLineId": _valueAt(data, 9),
// //       "poDistributionId": _valueAt(data, 10),
// //     };
// //   }
// //
// //   String _showValue(String? value) {
// //     final v = (value ?? '').trim();
// //     return v.isEmpty ? '-' : v;
// //   }
// //
// //   Future<void> _scanItemQr() async {
// //     try {
// //       final data = await buildScanner(context, controller);
// //       if (!mounted) return;
// //
// //       setState(() {
// //         itemQrData = _normalizeQrData(data);
// //       });
// //     } catch (e) {
// //       log("Item QR Scan Error: $e");
// //     }
// //   }
// //
// //   void _showSnack(String message, {bool isError = false}) {
// //     if (!mounted) return;
// //
// //     ScaffoldMessenger.of(context)
// //       ..clearSnackBars()
// //       ..showSnackBar(
// //         SnackBar(
// //           content: Text(message),
// //           backgroundColor: isError ? Colors.red : null,
// //         ),
// //       );
// //   }
// //
// //   Widget _infoRow(String title, String value) {
// //     return Padding(
// //       padding: const EdgeInsets.only(bottom: 6),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           SizedBox(
// //             width: 125,
// //             child: Text(
// //               "$title:",
// //               style: textTheme.bodyMedium?.copyWith(
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //           ),
// //           Expanded(
// //             child: Text(
// //               _showValue(value),
// //               style: textTheme.bodyMedium,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildFormattedQrCard(List<String> data) {
// //     if (data.isEmpty) return const SizedBox.shrink();
// //
// //     final qr = _parseGrnQr(data);
// //
// //     return Container(
// //       width: double.infinity,
// //       margin: const EdgeInsets.only(top: 12),
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         borderRadius: BorderRadius.circular(10),
// //         color: appTheme.primary.withOpacity(0.10),
// //         border: Border.all(
// //           color: appTheme.primary.withOpacity(0.35),
// //         ),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             "Item QR Data",
// //             style: textTheme.titleMedium?.copyWith(
// //               fontWeight: FontWeight.w700,
// //               color: appTheme.primary,
// //             ),
// //           ),
// //           const SizedBox(height: 10),
// //           _infoRow("Lot", qr["lot"] ?? ""),
// //           _infoRow("Qty", qr["qty"] ?? ""),
// //           _infoRow("Item/Desc", qr["itemDesc"] ?? ""),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Future<void> _onReceived() async {
// //     if (_isReceiving) return;
// //
// //     final qr = _parseGrnQr(itemQrData);
// //
// //     final poHeaderId = (qr["poHeaderId"] ?? "").trim();
// //     final organizationId = (qr["organizationId"] ?? "").trim();
// //     final lotNumber = (qr["lot"] ?? "").trim();
// //     final qty = (qr["qty"] ?? "").trim();
// //     final userName = loggedUser.userId.toString().trim();
// //
// //     if (poHeaderId.isEmpty ||
// //         organizationId.isEmpty ||
// //         lotNumber.isEmpty ||
// //         qty.isEmpty ||
// //         userName.isEmpty) {
// //       _showSnack(
// //         "Required QR/User data missing. Please scan valid QR first.",
// //         isError: true,
// //       );
// //       return;
// //     }
// //
// //     final uri = Uri.parse(
// //       "https://ego.rflgroupbd.com:8077/ords/rpro/po/PO_GRN_STEP_BY_STEP",
// //     ).replace(
// //       queryParameters: {
// //         "p_po_header_id": poHeaderId,
// //         "p_organization_id": organizationId,
// //         "p_lot_number": lotNumber,
// //         "p_user_name": userName,
// //         "p_qty": qty,
// //         "p_get_seril_no":"",
// //         "p_dele_challan_no":""
// //       },
// //     );
// //
// //     log("GRN API URI => $uri");
// //     log("GRN API PARAMS => "
// //         "poHeaderId=$poHeaderId, "
// //         "organizationId=$organizationId, "
// //         "lotNumber=$lotNumber, "
// //         "userName=$userName, "
// //         "qty=$qty");
// //
// //     setState(() {
// //       _isReceiving = true;
// //     });
// //
// //     try {
// //       final response = await http.get(
// //         uri,
// //         headers: const {
// //           "Accept": "application/json",
// //         },
// //       );
// //
// //       log("GRN STATUS => ${response.statusCode}");
// //       log("GRN BODY => ${response.body}");
// //
// //       String message = "Received successfully";
// //
// //       try {
// //         final decoded = jsonDecode(response.body);
// //         if (decoded is Map<String, dynamic>) {
// //           final msg = decoded["message"] ??
// //               decoded["msg"] ??
// //               decoded["errmsg"] ??
// //               decoded["error"] ??
// //               decoded["status"];
// //           if (msg != null && msg.toString().trim().isNotEmpty) {
// //             message = msg.toString();
// //           }
// //         }
// //       } catch (_) {
// //         if (response.body.trim().isNotEmpty) {
// //           message = response.body.trim();
// //         }
// //       }
// //
// //       if (!mounted) return;
// //
// //       if (response.statusCode >= 200 && response.statusCode < 300) {
// //         _showSnack(message);
// //       } else {
// //         _showSnack(message, isError: true);
// //       }
// //     } catch (e) {
// //       log("GRN API ERROR => $e");
// //       _showSnack("Failed to hit GRN API: $e", isError: true);
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isReceiving = false;
// //         });
// //       }
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: CommonAppBar(appBartitle: "PO5${widget.fromName}"),
// //       body: Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 15),
// //         child: SingleChildScrollView(
// //           child: Column(
// //             children: [
// //               const SizedBox(height: 5),
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: ReadQrWidget(
// //                       qrType: "Item QR",
// //                       onPressed: _scanItemQr,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               _buildFormattedQrCard(itemQrData),
// //               if (itemQrData.isNotEmpty) ...[
// //                 const SizedBox(height: 12),
// //                 SizedBox(
// //                   width: double.infinity,
// //                   height: 48,
// //                   child: ElevatedButton(
// //                     onPressed: _isReceiving ? null : _onReceived,
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: appTheme.primary,
// //                       foregroundColor: Colors.white,
// //                       disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
// //                       disabledForegroundColor: Colors.white,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(10),
// //                       ),
// //                     ),
// //                     child: _isReceiving
// //                         ? const SizedBox(
// //                       height: 20,
// //                       width: 20,
// //                       child: CircularProgressIndicator(
// //                         strokeWidth: 2.2,
// //                         color: Colors.white,
// //                       ),
// //                     )
// //                         : const Text(
// //                       "Received",
// //                       style: TextStyle(
// //                         fontSize: 15,
// //                         fontWeight: FontWeight.w600,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //               const SizedBox(height: 12),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
//
//
//
//
//
// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
//
// import '../../../../app_data/models/user_info_model.dart';
// import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
//
// class PoC5Screen extends StatelessWidget {
//   const PoC5Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-5-SCREEN";
//   static const String routePath = "/PO-C-5-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return POC5ScreenBody(fromName: fromName);
//   }
// }
//
// class POC5ScreenBody extends StatefulWidget {
//   const POC5ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC5ScreenBody> createState() => _POC5ScreenBodyState();
// }
//
// class _POC5ScreenBodyState extends State<POC5ScreenBody> {
//   final MobileScannerController controller = MobileScannerController();
//
//   final TextEditingController _getSerialNoController = TextEditingController();
//   final TextEditingController _deliveryChallanNoController =
//   TextEditingController();
//
//   List<String> itemQrData = [];
//   bool _isReceiving = false;
//
//   late UserInfoModel loggedUser;
//
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     controller.dispose();
//     _getSerialNoController.dispose();
//     _deliveryChallanNoController.dispose();
//     super.dispose();
//   }
//
//   List<String> _normalizeQrData(dynamic data) {
//     if (data == null) return [];
//
//     if (data is List) {
//       return data.map((e) => e.toString().trim()).toList();
//     }
//
//     final raw = data.toString().trim();
//     if (raw.isEmpty) return [];
//
//     return raw.split('\n').map((e) => e.trim()).toList();
//   }
//
//   String _valueAt(List<String> data, int index) {
//     if (index < 0 || index >= data.length) return '';
//     return data[index].trim();
//   }
//
//   Map<String, String> _parseGrnQr(List<String> data) {
//     return {
//       "lot": _valueAt(data, 0),
//       "organizationId": _valueAt(data, 1),
//       "qty": _valueAt(data, 2),
//       "inventoryItemId": _valueAt(data, 3),
//       "itemDesc": _valueAt(data, 4),
//       "subInventoryCode": _valueAt(data, 5),
//       "locatorDesc": _valueAt(data, 6),
//       "locatorId": _valueAt(data, 7),
//       "poHeaderId": _valueAt(data, 8),
//       "poLineId": _valueAt(data, 9),
//       "poDistributionId": _valueAt(data, 10),
//     };
//   }
//
//   String _showValue(String? value) {
//     final v = (value ?? '').trim();
//     return v.isEmpty ? '-' : v;
//   }
//
//   Future<void> _scanItemQr() async {
//     try {
//       final data = await buildScanner(context, controller);
//       if (!mounted) return;
//
//       setState(() {
//         itemQrData = _normalizeQrData(data);
//       });
//     } catch (e) {
//       log("Item QR Scan Error: $e");
//     }
//   }
//
//   Map<String, dynamic> _decodeResponseBody(String body) {
//     try {
//       final decoded = jsonDecode(body);
//
//       if (decoded is Map<String, dynamic>) {
//         return decoded;
//       }
//     } catch (_) {}
//
//     return {};
//   }
//
//   Future<void> _showReceiveSuccessDialog({
//     required String receiptNum,
//     required String message,
//     String? requestId,
//     String? requestStatus,
//   }) async {
//     if (!mounted) return;
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: const Text("GRN Received Successfully"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Text(message),
//               // const SizedBox(height: 12),
//
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "GRN No: ",
//                     style: TextStyle(fontWeight: FontWeight.w700),
//                   ),
//                   Expanded(
//                     child: SelectableText(
//                       receiptNum.isEmpty ? "-" : receiptNum,
//                       style: const TextStyle(fontWeight: FontWeight.w700),
//                     ),
//                   ),
//                 ],
//               ),
//
//               // if (requestId != null && requestId.trim().isNotEmpty) ...[
//               //   const SizedBox(height: 6),
//               //   Text("Request ID: $requestId"),
//               // ],
//
//               // if (requestStatus != null && requestStatus.trim().isNotEmpty) ...[
//               //   const SizedBox(height: 6),
//               //   Text("Request Status: $requestStatus"),
//               // ],
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(dialogContext).pop();
//               },
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _showSnack(String message, {bool isError = false}) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context)
//       ..clearSnackBars()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: isError ? Colors.red : null,
//         ),
//       );
//   }
//
//   Widget _infoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 125,
//             child: Text(
//               "$title:",
//               style: textTheme.bodyMedium?.copyWith(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               _showValue(value),
//               style: textTheme.bodyMedium,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _inputField({
//     required String label,
//     required TextEditingController controller,
//     TextInputType keyboardType = TextInputType.text,
//     TextInputAction textInputAction = TextInputAction.next,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: TextField(
//         controller: controller,
//         keyboardType: keyboardType,
//         textInputAction: textInputAction,
//         decoration: InputDecoration(
//           labelText: label,
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 12,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide(
//               color: appTheme.primary.withOpacity(0.35),
//             ),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide(
//               color: appTheme.primary,
//               width: 1.4,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFormattedQrCard(List<String> data) {
//     if (data.isEmpty) return const SizedBox.shrink();
//
//     final qr = _parseGrnQr(data);
//
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(top: 12),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: appTheme.primary.withOpacity(0.10),
//         border: Border.all(
//           color: appTheme.primary.withOpacity(0.35),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Item QR Data",
//             style: textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.w700,
//               color: appTheme.primary,
//             ),
//           ),
//           const SizedBox(height: 10),
//           _infoRow("Lot", qr["lot"] ?? ""),
//           _infoRow("Qty", qr["qty"] ?? ""),
//           _infoRow("Item/Desc", qr["itemDesc"] ?? ""),
//         ],
//       ),
//     );
//   }
//
//   String _getResponseMessage({
//     required int statusCode,
//     required String body,
//   }) {
//     String message = statusCode >= 200 && statusCode < 300
//         ? "Received successfully"
//         : "Failed to receive";
//
//     try {
//       final decoded = jsonDecode(body);
//
//       if (decoded is Map<String, dynamic>) {
//         final msg = decoded["message"] ??
//             decoded["msg"] ??
//             decoded["errmsg"] ??
//             decoded["error_message"] ??
//             decoded["error"] ??
//             decoded["status"];
//
//         if (msg != null && msg.toString().trim().isNotEmpty) {
//           message = msg.toString().trim();
//         }
//       }
//     } catch (_) {
//       if (body.trim().isNotEmpty) {
//         message = body.trim();
//       }
//     }
//
//     return message;
//   }
//
//   bool _isApiSuccess({
//     required int httpStatusCode,
//     required String body,
//   }) {
//     if (httpStatusCode < 200 || httpStatusCode >= 300) {
//       return false;
//     }
//
//     try {
//       final decoded = jsonDecode(body);
//
//       if (decoded is Map<String, dynamic>) {
//         final bodyStatusCode = decoded["status_code"] ?? decoded["statusCode"];
//
//         if (bodyStatusCode != null) {
//           final parsedCode = int.tryParse(bodyStatusCode.toString());
//           if (parsedCode != null && parsedCode != 200) {
//             return false;
//           }
//         }
//
//         final errorMessage = decoded["error_message"] ??
//             decoded["errmsg"] ??
//             decoded["error"];
//
//         if (errorMessage != null &&
//             errorMessage.toString().trim().isNotEmpty) {
//           return false;
//         }
//       }
//     } catch (_) {}
//
//     return true;
//   }
//
//   Future<void> _onReceived() async {
//     if (_isReceiving) return;
//
//     final qr = _parseGrnQr(itemQrData);
//
//     final poHeaderId = (qr["poHeaderId"] ?? "").trim();
//     final organizationId = (qr["organizationId"] ?? "").trim();
//     final lotNumber = (qr["lot"] ?? "").trim();
//     final qty = (qr["qty"] ?? "").trim();
//     final userName = loggedUser.userId.toString().trim();
//
//     final getSerialNo = _getSerialNoController.text.trim();
//     final deliveryChallanNo = _deliveryChallanNoController.text.trim();
//
//     if (poHeaderId.isEmpty ||
//         organizationId.isEmpty ||
//         lotNumber.isEmpty ||
//         qty.isEmpty ||
//         userName.isEmpty) {
//       _showSnack(
//         "Required QR/User data missing. Please scan valid QR first.",
//         isError: true,
//       );
//       return;
//     }
//
//     if (getSerialNo.isEmpty) {
//       _showSnack(
//         "Serial No is required.",
//         isError: true,
//       );
//       return;
//     }
//
//     if (deliveryChallanNo.isEmpty) {
//       _showSnack(
//         "Delivery Challan No is required.",
//         isError: true,
//       );
//       return;
//     }
//
//     final uri = Uri.parse(
//       "https://ego.rflgroupbd.com:8077/ords/rpro/po/PO_GRN_STEP_BY_STEP",
//     ).replace(
//       queryParameters: {
//         "p_po_header_id": poHeaderId,
//         "p_organization_id": organizationId,
//         "p_lot_number": lotNumber,
//         "p_user_name": userName,
//         "p_qty": qty,
//         "p_get_seril_no": getSerialNo,
//         "p_dele_challan_no": deliveryChallanNo,
//       },
//     );
//
//     log("GRN API URI => $uri");
//     log("GRN API PARAMS => "
//         "poHeaderId=$poHeaderId, "
//         "organizationId=$organizationId, "
//         "lotNumber=$lotNumber, "
//         "userName=$userName, "
//         "qty=$qty, "
//         "getSerialNo=$getSerialNo, "
//         "deliveryChallanNo=$deliveryChallanNo");
//
//     setState(() {
//       _isReceiving = true;
//     });
//
//     try {
//       final response = await http.get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       );
//
//       log("GRN STATUS => ${response.statusCode}");
//       log("GRN BODY => ${response.body}");
//
//       final message = _getResponseMessage(
//         statusCode: response.statusCode,
//         body: response.body,
//       );
//
//       final isSuccess = _isApiSuccess(
//         httpStatusCode: response.statusCode,
//         body: response.body,
//       );
//
//       if (!mounted) return;
//
//       // if (isSuccess) {
//       //   _showSnack(message);
//       //
//       //   _getSerialNoController.clear();
//       //   _deliveryChallanNoController.clear();
//       // } else {
//       //   _showSnack(message, isError: true);
//       // }
//
//
//       if (isSuccess) {
//         final decodedBody = _decodeResponseBody(response.body);
//
//         final receiptNum = decodedBody["receipt_num"]?.toString().trim() ?? "";
//         final requestId = decodedBody["request_id"]?.toString().trim();
//         final requestStatus = decodedBody["request_status"]?.toString().trim();
//
//         _getSerialNoController.clear();
//         _deliveryChallanNoController.clear();
//
//         await _showReceiveSuccessDialog(
//           receiptNum: receiptNum,
//           message: message,
//           requestId: requestId,
//           requestStatus: requestStatus,
//         );
//       } else {
//         _showSnack(message, isError: true);
//       }
//
//
//
//
//
//     } catch (e) {
//       log("GRN API ERROR => $e");
//       _showSnack("Failed to hit GRN API: $e", isError: true);
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isReceiving = false;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "PO5${widget.fromName}"),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               const SizedBox(height: 5),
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
//               _buildFormattedQrCard(itemQrData),
//
//               if (itemQrData.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//
//                 _inputField(
//                   label: "Serial No",
//                   controller: _getSerialNoController,
//                 ),
//
//                 _inputField(
//                   label: "Delivery Challan No",
//                   controller: _deliveryChallanNoController,
//                   textInputAction: TextInputAction.done,
//                 ),
//
//                 const SizedBox(height: 4),
//
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     onPressed: _isReceiving ? null : _onReceived,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: appTheme.primary,
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
//                       disabledForegroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: _isReceiving
//                         ? const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2.2,
//                         color: Colors.white,
//                       ),
//                     )
//                         : const Text(
//                       "Received",
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//
//               const SizedBox(height: 12),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }









import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';

import '../../../../app_data/models/user_info_model.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class PoC5Screen extends StatelessWidget {
  const PoC5Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-5-SCREEN";
  static const String routePath = "/PO-C-5-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return POC5ScreenBody(fromName: fromName);
  }
}

class POC5ScreenBody extends StatefulWidget {
  const POC5ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC5ScreenBody> createState() => _POC5ScreenBodyState();
}

class _POC5ScreenBodyState extends State<POC5ScreenBody> {
  final MobileScannerController controller = MobileScannerController();

  final TextEditingController _getSerialNoController = TextEditingController();
  final TextEditingController _deliveryChallanNoController =
  TextEditingController();

  List<String> itemQrData = [];
  bool _isReceiving = false;

  late UserInfoModel loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    log("🌐 BASE URL => $_baseUrl");
    log("🌐 REQUEST URI => $uri");

    if (query == null) return uri;

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    log("✅ PO-C-5 FINAL BASE URL FROM CONFIG => $_baseUrl");
  }

  @override
  void dispose() {
    controller.dispose();
    _getSerialNoController.dispose();
    _deliveryChallanNoController.dispose();
    super.dispose();
  }

  List<String> _normalizeQrData(dynamic data) {
    if (data == null) return [];

    if (data is List) {
      return data.map((e) => e.toString().trim()).toList();
    }

    final raw = data.toString().trim();
    if (raw.isEmpty) return [];

    return raw.split('\n').map((e) => e.trim()).toList();
  }

  String _valueAt(List<String> data, int index) {
    if (index < 0 || index >= data.length) return '';
    return data[index].trim();
  }

  Map<String, String> _parseGrnQr(List<String> data) {
    return {
      "lot": _valueAt(data, 0),
      "organizationId": _valueAt(data, 1),
      "qty": _valueAt(data, 2),
      "inventoryItemId": _valueAt(data, 3),
      "itemDesc": _valueAt(data, 4),
      "subInventoryCode": _valueAt(data, 5),
      "locatorDesc": _valueAt(data, 6),
      "locatorId": _valueAt(data, 7),
      "poHeaderId": _valueAt(data, 8),
      "poLineId": _valueAt(data, 9),
      "poDistributionId": _valueAt(data, 10),
    };
  }

  String _showValue(String? value) {
    final v = (value ?? '').trim();
    return v.isEmpty ? '-' : v;
  }

  Future<void> _scanItemQr() async {
    try {
      final data = await buildScanner(context, controller);
      if (!mounted) return;

      setState(() {
        itemQrData = _normalizeQrData(data);
      });
    } catch (e) {
      log("Item QR Scan Error: $e");
    }
  }

  Map<String, dynamic> _decodeResponseBody(String body) {
    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}

    return {};
  }

  Future<void> _showReceiveSuccessDialog({
    required String receiptNum,
    required String message,
    String? requestId,
    String? requestStatus,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("GRN Received Successfully"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "GRN No: ",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Expanded(
                    child: SelectableText(
                      receiptNum.isEmpty ? "-" : receiptNum,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : null,
        ),
      );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              "$title:",
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              _showValue(value),
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: appTheme.primary.withOpacity(0.35),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: appTheme.primary,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormattedQrCard(List<String> data) {
    if (data.isEmpty) return const SizedBox.shrink();

    final qr = _parseGrnQr(data);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: appTheme.primary.withOpacity(0.10),
        border: Border.all(
          color: appTheme.primary.withOpacity(0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Item QR Data",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: appTheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          _infoRow("Lot", qr["lot"] ?? ""),
          _infoRow("Qty", qr["qty"] ?? ""),
          _infoRow("Item/Desc", qr["itemDesc"] ?? ""),
        ],
      ),
    );
  }

  String _getResponseMessage({
    required int statusCode,
    required String body,
  }) {
    String message = statusCode >= 200 && statusCode < 300
        ? "Received successfully"
        : "Failed to receive";

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        final msg = decoded["message"] ??
            decoded["msg"] ??
            decoded["errmsg"] ??
            decoded["error_message"] ??
            decoded["error"] ??
            decoded["status"];

        if (msg != null && msg.toString().trim().isNotEmpty) {
          message = msg.toString().trim();
        }
      }
    } catch (_) {
      if (body.trim().isNotEmpty) {
        message = body.trim();
      }
    }

    return message;
  }

  bool _isApiSuccess({
    required int httpStatusCode,
    required String body,
  }) {
    if (httpStatusCode < 200 || httpStatusCode >= 300) {
      return false;
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        final bodyStatusCode = decoded["status_code"] ?? decoded["statusCode"];

        if (bodyStatusCode != null) {
          final parsedCode = int.tryParse(bodyStatusCode.toString());
          if (parsedCode != null && parsedCode != 200) {
            return false;
          }
        }

        final errorMessage =
            decoded["error_message"] ?? decoded["errmsg"] ?? decoded["error"];

        if (errorMessage != null &&
            errorMessage.toString().trim().isNotEmpty) {
          return false;
        }
      }
    } catch (_) {}

    return true;
  }

  Future<void> _onReceived() async {
    if (_isReceiving) return;

    final qr = _parseGrnQr(itemQrData);

    final poHeaderId = (qr["poHeaderId"] ?? "").trim();
    final organizationId = (qr["organizationId"] ?? "").trim();
    final lotNumber = (qr["lot"] ?? "").trim();
    final qty = (qr["qty"] ?? "").trim();
    final userName = loggedUser.userId.toString().trim();

    final getSerialNo = _getSerialNoController.text.trim();
    final deliveryChallanNo = _deliveryChallanNoController.text.trim();

    if (poHeaderId.isEmpty ||
        organizationId.isEmpty ||
        lotNumber.isEmpty ||
        qty.isEmpty ||
        userName.isEmpty) {
      _showSnack(
        "Required QR/User data missing. Please scan valid QR first.",
        isError: true,
      );
      return;
    }

    if (getSerialNo.isEmpty) {
      _showSnack(
        "Serial No is required.",
        isError: true,
      );
      return;
    }

    if (deliveryChallanNo.isEmpty) {
      _showSnack(
        "Delivery Challan No is required.",
        isError: true,
      );
      return;
    }

    final uri = _u(
      '/ords/rpro/po/PO_GRN_STEP_BY_STEP',
      query: {
        "p_po_header_id": poHeaderId,
        "p_organization_id": organizationId,
        "p_lot_number": lotNumber,
        "p_user_name": userName,
        "p_qty": qty,
        "p_get_seril_no": getSerialNo,
        "p_dele_challan_no": deliveryChallanNo,
      },
    );

    log("========== PO-C-5 GRN API HIT ==========");
    log("METHOD => GET");
    log("BASE URL => $_baseUrl");
    log("GRN API URI => $uri");
    log("GRN API PARAMS => "
        "poHeaderId=$poHeaderId, "
        "organizationId=$organizationId, "
        "lotNumber=$lotNumber, "
        "userName=$userName, "
        "qty=$qty, "
        "getSerialNo=$getSerialNo, "
        "deliveryChallanNo=$deliveryChallanNo");
    log("========================================");

    setState(() {
      _isReceiving = true;
    });

    try {
      final response = await http.get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      );

      log("GRN STATUS => ${response.statusCode}");
      log("GRN BODY => ${response.body}");

      final message = _getResponseMessage(
        statusCode: response.statusCode,
        body: response.body,
      );

      final isSuccess = _isApiSuccess(
        httpStatusCode: response.statusCode,
        body: response.body,
      );

      if (!mounted) return;

      if (isSuccess) {
        final decodedBody = _decodeResponseBody(response.body);

        final receiptNum = decodedBody["receipt_num"]?.toString().trim() ?? "";
        final requestId = decodedBody["request_id"]?.toString().trim();
        final requestStatus = decodedBody["request_status"]?.toString().trim();

        _getSerialNoController.clear();
        _deliveryChallanNoController.clear();

        await _showReceiveSuccessDialog(
          receiptNum: receiptNum,
          message: message,
          requestId: requestId,
          requestStatus: requestStatus,
        );
      } else {
        _showSnack(message, isError: true);
      }
    } catch (e) {
      log("GRN API ERROR => $e");
      _showSnack("Failed to hit GRN API: $e", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isReceiving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "PO5${widget.fromName}"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SingleChildScrollView(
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
              _buildFormattedQrCard(itemQrData),
              if (itemQrData.isNotEmpty) ...[
                const SizedBox(height: 12),
                _inputField(
                  label: "Serial No",
                  controller: _getSerialNoController,
                ),
                _inputField(
                  label: "Delivery Challan No",
                  controller: _deliveryChallanNoController,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isReceiving ? null : _onReceived,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isReceiving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      "Received",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}