//
//
// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:http/http.dart' as http;
//
// import '../../../../app_data/models/user_info_model.dart';
// import '../../../../app_dependency/di_container.dart';
// import '../../../../common_widgets/common_app_bar_widget.dart';
// import '../../../../common_widgets/read_qr_widget.dart';
// import '../../../../common_widgets/user_details_widget.dart';
// import '../../../../config/app_config.dart';
// import '../../../../core/theme/app_theme.dart';
// import '../../../../core/utils/healper_functions.dart';
// import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
//
// class InvC39Screen extends StatefulWidget {
//   const InvC39Screen({super.key, required this.fromName});
//
//   static const String routeName = "INV-C-39-SCREEN";
//   static const String routePath = "/INV-C-39-SCREEN";
//
//   final String fromName;
//
//   @override
//   State<InvC39Screen> createState() => _InvC39ScreenState();
// }
//
// class _InvC39ScreenState extends State<InvC39Screen> {
//   final MobileScannerController controller = MobileScannerController();
//
//   String rawQrText = "";
//   String delNo = "";
//   String customer = "";
//
//   bool isLoading = false;
//   String errorMessage = "";
//
//   List<IntransitShipmentItem> shipmentList = [];
//
//   final Map<String, String> locatorByItemKey = {};
//   final Map<String, String> lotNoByItemKey = {};
//   final Map<String, String> receiveMessageByItemKey = {};
//
//   final Set<String> receivingItemKeys = {};
//   final Set<String> receivedItemKeys = {};
//
//   final Map<String, TextEditingController> qtyControllerByItemKey = {};
//
//   late UserInfoModel loggedUser;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final safePath = path.startsWith('/') ? path : '/$path';
//     final uri = Uri.parse("$_baseUrl$safePath");
//
//     debugPrint("🌐 INV-C-39 BASE URL => $_baseUrl");
//     debugPrint("🌐 INV-C-39 REQUEST URI => $uri");
//
//     if (query == null) return uri;
//
//     return uri.replace(
//       queryParameters: query.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     _config = getService<AppConfig>();
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     debugPrint("✅ INV-C-39 FINAL DYNAMIC BASE URL FROM CONFIG => $_baseUrl");
//   }
//
//   @override
//   void dispose() {
//     _disposeQtyControllers();
//     controller.dispose();
//     super.dispose();
//   }
//
//   Future<void> _scanQrCode() async {
//     try {
//       final String data = await buildScanner(context, controller);
//
//       if (!mounted) return;
//
//       final parsedDelNo = _extractDelNo(data);
//       final parsedCustomer = _extractCustomer(data);
//
//       _disposeQtyControllers();
//
//       setState(() {
//         rawQrText = data;
//         delNo = parsedDelNo;
//         customer = parsedCustomer;
//         shipmentList.clear();
//         locatorByItemKey.clear();
//         lotNoByItemKey.clear();
//         receiveMessageByItemKey.clear();
//         receivingItemKeys.clear();
//         receivedItemKeys.clear();
//         errorMessage = "";
//       });
//
//       if (parsedDelNo.isEmpty || parsedCustomer.isEmpty) {
//         _showSnack(
//           message: "Del No or Customer not found in QR",
//           color: Colors.red,
//         );
//         return;
//       }
//
//       await _getIntransitReceiveData(
//         organizationCode: parsedCustomer,
//         shipmentNumber: parsedDelNo,
//       );
//     } catch (e) {
//       log(e.toString());
//
//       if (!mounted) return;
//
//       _showSnack(
//         message: "QR scan failed: $e",
//         color: Colors.red,
//       );
//     }
//   }
//
//   Future<void> _getIntransitReceiveData({
//     required String organizationCode,
//     required String shipmentNumber,
//   }) async {
//     _disposeQtyControllers();
//
//     setState(() {
//       isLoading = true;
//       errorMessage = "";
//       shipmentList.clear();
//       locatorByItemKey.clear();
//       lotNoByItemKey.clear();
//       receiveMessageByItemKey.clear();
//       receivingItemKeys.clear();
//       receivedItemKeys.clear();
//     });
//
//     try {
//       final uri = _u(
//         '/ords/rpro/invtran/Intransit_receive',
//         query: {
//           'p_organization_code': organizationCode,
//           'p_shipment_number': shipmentNumber,
//         },
//       );
//
//       log("Intransit Receive List API: $uri");
//
//       final response = await http.get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       );
//
//       log("List Status Code: ${response.statusCode}");
//       log("List Response Body: ${response.body}");
//
//       if (!mounted) return;
//
//       if (response.statusCode == 200) {
//         final decoded = jsonDecode(response.body);
//
//         final List<dynamic> list =
//         decoded is Map<String, dynamic> &&
//             decoded["Intransit_shipment"] is List
//             ? decoded["Intransit_shipment"] as List<dynamic>
//             : [];
//
//         final items = list
//             .whereType<Map>()
//             .map(
//               (e) => IntransitShipmentItem.fromJson(
//             Map<String, dynamic>.from(e),
//           ),
//         )
//             .toList();
//
//         setState(() {
//           shipmentList = items;
//           isLoading = false;
//         });
//
//         if (items.isEmpty) {
//           _showSnack(
//             message: "No shipment data found",
//             color: Colors.orange,
//           );
//         }
//       } else {
//         setState(() {
//           isLoading = false;
//           errorMessage =
//           "API failed. Status Code: ${response.statusCode}";
//         });
//       }
//     } catch (e) {
//       log(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         isLoading = false;
//         errorMessage = e.toString();
//       });
//     }
//   }
//
//   Future<void> _scanLocatorQr(IntransitShipmentItem item) async {
//     try {
//       final String data = await buildScanner(context, controller);
//
//       if (!mounted) return;
//
//       final locatorId = _extractLocatorNumber(data);
//       final key = _itemKey(item);
//
//       setState(() {
//         locatorByItemKey[key] = locatorId;
//         receiveMessageByItemKey.remove(key);
//         receivedItemKeys.remove(key);
//       });
//
//       if (locatorId.isEmpty) {
//         _showSnack(
//           message: "Locator ID not found from QR",
//           color: Colors.red,
//         );
//       } else {
//         _showSnack(
//           message: "Locator ID $locatorId scanned",
//           color: Colors.green,
//         );
//       }
//     } catch (e) {
//       log(e.toString());
//
//       if (!mounted) return;
//
//       _showSnack(
//         message: "Locator QR scan failed: $e",
//         color: Colors.red,
//       );
//     }
//   }
//
//   Future<void> _scanLotQr(IntransitShipmentItem item) async {
//     try {
//       final String data = await buildScanner(context, controller);
//
//       if (!mounted) return;
//
//       final lotNumber = _extractLotNumber(data);
//       final key = _itemKey(item);
//
//       setState(() {
//         lotNoByItemKey[key] = lotNumber;
//         receiveMessageByItemKey.remove(key);
//         receivedItemKeys.remove(key);
//       });
//
//       if (lotNumber.isEmpty) {
//         _showSnack(
//           message: "Lot number not found",
//           color: Colors.red,
//         );
//       } else {
//         _showSnack(
//           message: "Lot scanned successfully",
//           color: Colors.green,
//         );
//       }
//     } catch (e) {
//       log(e.toString());
//
//       if (!mounted) return;
//
//       _showSnack(
//         message: "Lot QR scan failed: $e",
//         color: Colors.red,
//       );
//     }
//   }
//
//   Future<void> _receiveIntransitItem(IntransitShipmentItem item) async {
//     final key = _itemKey(item);
//     final locatorId = locatorByItemKey[key]?.trim() ?? "";
//     final lotNo = lotNoByItemKey[key]?.trim() ?? "";
//
//     final receiveQty = _getReceiveQty(item);
//
//     if (receiveQty <= 0) {
//       _showSnack(
//         message: "Qty 0 er beshi dite hobe",
//         color: Colors.red,
//       );
//       return;
//     }
//
//     if (receiveQty > item.quantity) {
//       _showSnack(
//         message:
//         "Qty ${_formatQty(item.quantity)} ${item.uomCode} er beshi hote parbe na",
//         color: Colors.red,
//       );
//       return;
//     }
//
//     if (item.toOrganizationId <= 0) {
//       _showSnack(message: "Receiving Org ID missing", color: Colors.red);
//       return;
//     }
//
//     if (item.inventoryItemId <= 0) {
//       _showSnack(message: "Inventory Item ID missing", color: Colors.red);
//       return;
//     }
//
//     if (locatorId.isEmpty || int.tryParse(locatorId) == null) {
//       _showSnack(message: "Valid Locator ID not found", color: Colors.red);
//       return;
//     }
//
//     // if (item.lotControlCode == 2 && lotNo.isEmpty) {
//     //   _showSnack(
//     //     message: "Lot QR scan required for this item",
//     //     color: Colors.red,
//     //   );
//     //   return;
//     // }
//
//     setState(() {
//       receivingItemKeys.add(key);
//       receiveMessageByItemKey.remove(key);
//     });
//
//     try {
//       final uri = _u('/ords/rpro/invtran/Intransit_receive');
//
//       final headers = {
//         "Content-Type": "application/x-www-form-urlencoded",
//         "Accept": "application/json",
//       };
//
//       final body = <String, String>{
//         "p_shipment_number": item.shipmentNumber,
//         "p_receiving_org_id": item.toOrganizationId.toString(),
//         "p_locator_id": locatorId,
//         "p_user_name": loggedUser.userId.toString(),
//         "p_inventory_item_id": item.inventoryItemId.toString(),
//         "p_qty": _formatQty(receiveQty),
//         "p_receipt_source_code": "",
//         "p_source_document_code": "",
//       };
//
//       final encodedBody = Uri(queryParameters: body).query;
//
//       _debugPrintLong("========== INTRANSIT RECEIVE POST REQUEST ==========");
//       _debugPrintLong("POST URL: $uri");
//       _debugPrintLong("METHOD: POST");
//       _debugPrintLong("BASE URL: $_baseUrl");
//       _debugPrintLong("HEADERS: ${jsonEncode(headers)}");
//       _debugPrintLong("BODY MAP: ${jsonEncode(body)}");
//       _debugPrintLong("BODY ENCODED: $encodedBody");
//       _debugPrintLong("====================================================");
//
//       final response = await http.post(
//         uri,
//         headers: headers,
//         body: body,
//       );
//
//       _debugPrintLong("========== INTRANSIT RECEIVE POST RESPONSE ==========");
//       _debugPrintLong("HTTP STATUS CODE: ${response.statusCode}");
//       _debugPrintLong("RESPONSE HEADERS: ${jsonEncode(response.headers)}");
//       _debugPrintLong("RAW BODY: ${response.body}");
//
//       Map<String, dynamic>? decodedMap;
//
//       try {
//         final decoded = jsonDecode(response.body);
//
//         if (decoded is Map<String, dynamic>) {
//           decodedMap = decoded;
//         } else if (decoded is Map) {
//           decodedMap = decoded.map(
//                 (key, value) => MapEntry(key.toString(), value),
//           );
//         }
//
//         if (decodedMap != null) {
//           const encoder = JsonEncoder.withIndent("  ");
//           _debugPrintLong("DECODED JSON:");
//           _debugPrintLong(encoder.convert(decodedMap));
//         }
//       } catch (_) {
//         _debugPrintLong("RESPONSE BODY IS NOT VALID JSON");
//       }
//
//       _debugPrintLong("=====================================================");
//
//       if (!mounted) return;
//
//       final apiSuccess = _isReceiveApiSuccess(
//         httpStatusCode: response.statusCode,
//         decodedMap: decodedMap,
//         rawBody: response.body,
//       );
//
//       final message = _getReceiveApiMessage(
//         decodedMap: decodedMap,
//         rawBody: response.body,
//         defaultSuccessMessage: "Intransit receive completed successfully",
//         defaultErrorMessage: "Intransit receive failed",
//       );
//
//       setState(() {
//         receivingItemKeys.remove(key);
//         receiveMessageByItemKey[key] = message;
//
//         if (apiSuccess) {
//           receivedItemKeys.add(key);
//         }
//       });
//
//       _showSnack(
//         message: message,
//         color: apiSuccess ? Colors.green : Colors.red,
//       );
//
//       if (apiSuccess) {
//         await _getIntransitReceiveData(
//           organizationCode: customer.isNotEmpty ? customer : item.toOrg,
//           shipmentNumber: item.shipmentNumber,
//         );
//       }
//     } catch (e, stackTrace) {
//       _debugPrintLong("========== INTRANSIT RECEIVE POST ERROR ==========");
//       _debugPrintLong("ERROR: $e");
//       _debugPrintLong("STACKTRACE: $stackTrace");
//       _debugPrintLong("==================================================");
//
//       if (!mounted) return;
//
//       setState(() {
//         receivingItemKeys.remove(key);
//         receiveMessageByItemKey[key] = e.toString();
//       });
//
//       _showSnack(
//         message: "Receive failed: $e",
//         color: Colors.red,
//       );
//     }
//   }
//
//   bool _isReceiveApiSuccess({
//     required int httpStatusCode,
//     required Map<String, dynamic>? decodedMap,
//     required String rawBody,
//   }) {
//     if (httpStatusCode < 200 || httpStatusCode >= 300) {
//       return false;
//     }
//
//     if (rawBody.trim().isEmpty) {
//       return false;
//     }
//
//     if (decodedMap == null) {
//       return false;
//     }
//
//     final dynamic statusCodeValue =
//         decodedMap["status_code"] ??
//             decodedMap["statusCode"] ??
//             decodedMap["code"];
//
//     final int? statusCode = statusCodeValue is int
//         ? statusCodeValue
//         : int.tryParse(statusCodeValue?.toString() ?? "");
//
//     if (statusCode == null) {
//       return false;
//     }
//
//     if (statusCode != 200) {
//       return false;
//     }
//
//     final dynamic statusValue = decodedMap["status"] ?? decodedMap["success"];
//
//     if (statusValue is bool) {
//       return statusValue;
//     }
//
//     if (statusValue != null) {
//       final statusText = statusValue.toString().trim().toLowerCase();
//
//       if (statusText == "true" ||
//           statusText == "success" ||
//           statusText == "succeeded") {
//         return true;
//       }
//
//       if (statusText == "false" ||
//           statusText == "error" ||
//           statusText == "failed" ||
//           statusText == "fail") {
//         return false;
//       }
//     }
//
//     final errorMessage =
//         decodedMap["error_message"] ??
//             decodedMap["errorMessage"] ??
//             decodedMap["error"];
//
//     if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
//       return false;
//     }
//
//     return true;
//   }
//
//   String _getReceiveApiMessage({
//     required Map<String, dynamic>? decodedMap,
//     required String rawBody,
//     required String defaultSuccessMessage,
//     required String defaultErrorMessage,
//   }) {
//     if (decodedMap == null) {
//       if (rawBody.trim().isEmpty) {
//         return "Empty response from server";
//       }
//
//       return rawBody.length > 250 ? rawBody.substring(0, 250) : rawBody;
//     }
//
//     final errorMessage =
//         decodedMap["error_message"] ??
//             decodedMap["errorMessage"] ??
//             decodedMap["error"];
//
//     if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
//       return errorMessage.toString().trim();
//     }
//
//     final message =
//         decodedMap["message"] ??
//             decodedMap["MESSAGE"] ??
//             decodedMap["success_message"] ??
//             decodedMap["successMessage"];
//
//     if (message != null && message.toString().trim().isNotEmpty) {
//       return message.toString().trim();
//     }
//
//     final dynamic statusCodeValue =
//         decodedMap["status_code"] ??
//             decodedMap["statusCode"] ??
//             decodedMap["code"];
//
//     final int? statusCode = statusCodeValue is int
//         ? statusCodeValue
//         : int.tryParse(statusCodeValue?.toString() ?? "");
//
//     if (statusCode == 200) {
//       return defaultSuccessMessage;
//     }
//
//     return defaultErrorMessage;
//   }
//
//   void _debugPrintLong(String text) {
//     const int chunkSize = 800;
//
//     if (text.length <= chunkSize) {
//       debugPrint(text);
//       return;
//     }
//
//     for (int i = 0; i < text.length; i += chunkSize) {
//       final end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
//       debugPrint(text.substring(i, end));
//     }
//   }
//
//   String _itemKey(IntransitShipmentItem item) {
//     return "${item.shipmentNumber}_${item.inventoryItemId}_${item.itemCode}_${item.fromOrg}_${item.toOrg}";
//   }
//
//   String _extractLocatorNumber(String data) {
//     final decodedData = _safeDecode(data).trim();
//
//     final lines = decodedData
//         .split(RegExp(r'[\r\n]+'))
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//
//     for (final line in lines) {
//       if (RegExp(r'^[0-9]+$').hasMatch(line)) {
//         return line;
//       }
//     }
//
//     for (final line in lines) {
//       final uri = Uri.tryParse(line);
//
//       if (uri != null) {
//         final rrbId =
//             uri.queryParameters["RRB_ID"] ??
//                 uri.queryParameters["rrb_id"] ??
//                 uri.queryParameters["p_locator_id"] ??
//                 uri.queryParameters["locator_id"] ??
//                 uri.queryParameters["LOCATOR_ID"] ??
//                 uri.queryParameters["locatorId"] ??
//                 uri.queryParameters["loc_id"] ??
//                 uri.queryParameters["location_id"] ??
//                 uri.queryParameters["inventory_location_id"] ??
//                 uri.queryParameters["rack_locator_id"];
//
//         if (rrbId != null && rrbId.trim().isNotEmpty) {
//           final number = _extractFirstNumber(rrbId);
//           if (number.isNotEmpty) return number;
//         }
//       }
//     }
//
//     final idRegex = RegExp(
//       r'(RRB_ID|rrb_id|p_locator_id|locator_id|LOCATOR_ID|locatorId|loc_id|location_id|inventory_location_id|rack_locator_id)\s*(=|:)\s*([0-9]+)',
//       caseSensitive: false,
//     );
//
//     final idMatch = idRegex.firstMatch(decodedData);
//     if (idMatch != null) {
//       return idMatch.group(3)?.trim() ?? "";
//     }
//
//     final jsonMap = _tryDecodeJson(decodedData);
//
//     if (jsonMap != null) {
//       final value = _getMapValue(jsonMap, [
//         "RRB_ID",
//         "rrb_id",
//         "p_locator_id",
//         "locator_id",
//         "LOCATOR_ID",
//         "locatorId",
//         "locatorID",
//         "loc_id",
//         "locId",
//         "location_id",
//         "LOCATION_ID",
//         "inventory_location_id",
//         "INVENTORY_LOCATION_ID",
//         "rack_locator_id",
//         "RACK_LOCATOR_ID",
//       ]);
//
//       if (value.isNotEmpty) {
//         return _extractFirstNumber(value);
//       }
//     }
//
//     return "";
//   }
//
//   String _extractDelNo(String data) {
//     final jsonMap = _tryDecodeJson(data);
//
//     if (jsonMap != null) {
//       final value = _getMapValue(jsonMap, [
//         "delNo",
//         "del_no",
//         "DEL_NO",
//         "deliveryNo",
//         "delivery_no",
//         "shipmentNo",
//         "shipment_no",
//         "shipment_number",
//       ]);
//
//       if (value.isNotEmpty) {
//         return value.trim();
//       }
//     }
//
//     final delNoRegex = RegExp(
//       r'"?(delNo|del_no|DEL_NO|deliveryNo|delivery_no|shipmentNo|shipment_no|shipment_number)"?\s*:\s*"?([^",}\r\n]+)"?',
//       caseSensitive: false,
//     );
//
//     final match = delNoRegex.firstMatch(data);
//     if (match != null) {
//       return match.group(2)?.trim() ?? "";
//     }
//
//     final shipmentRegex = RegExp(
//       r'Shipment\s*No\s*:\s*([^\r\n]+)',
//       caseSensitive: false,
//     );
//
//     final shipmentMatch = shipmentRegex.firstMatch(data);
//     if (shipmentMatch != null) {
//       return shipmentMatch.group(1)?.trim() ?? "";
//     }
//
//     return "";
//   }
//
//   String _extractCustomer(String data) {
//     final jsonMap = _tryDecodeJson(data);
//
//     if (jsonMap != null) {
//       final value = _getMapValue(jsonMap, [
//         "customer",
//         "Customer",
//         "CUSTOMER",
//         "toOrg",
//         "to_org",
//         "TO_ORG",
//         "toOrganization",
//         "to_organization",
//         "organization_code",
//       ]);
//
//       if (value.isNotEmpty) {
//         return _getFirstPartBeforeDash(value);
//       }
//     }
//
//     final customerRegex = RegExp(
//       r'"?(customer|toOrg|to_org|TO_ORG|toOrganization|to_organization|organization_code)"?\s*:\s*"?([^",}\r\n]+)"?',
//       caseSensitive: false,
//     );
//
//     final customerMatch = customerRegex.firstMatch(data);
//     if (customerMatch != null) {
//       final value = customerMatch.group(2)?.trim() ?? "";
//       return _getFirstPartBeforeDash(value);
//     }
//
//     final lines = _makeCleanLines(data);
//
//     for (int i = 0; i < lines.length; i++) {
//       final lowerLine = lines[i].toLowerCase();
//
//       if (lowerLine.contains("to org") ||
//           lowerLine.contains("customer") ||
//           lowerLine.contains("cust")) {
//         final value = _getValueFromLineOrNext(lines, i);
//
//         if (value.isNotEmpty) {
//           return _getFirstPartBeforeDash(value);
//         }
//       }
//     }
//
//     final orgPattern = RegExp(r'^[A-Za-z0-9]+\s*-\s*.+');
//
//     for (final line in lines) {
//       if (orgPattern.hasMatch(line)) {
//         return _getFirstPartBeforeDash(line);
//       }
//     }
//
//     return "";
//   }
//
//   String _extractLotNumber(String data) {
//     final jsonMap = _tryDecodeJson(data);
//
//     if (jsonMap != null) {
//       final value = _getMapValue(jsonMap, [
//         "lot",
//         "LOT",
//         "lotNo",
//         "lot_no",
//         "lotNumber",
//         "lot_number",
//         "LOT_NUMBER",
//       ]);
//
//       if (value.isNotEmpty) {
//         return value.trim();
//       }
//     }
//
//     final lines = _makeCleanLines(data);
//
//     for (int i = 0; i < lines.length; i++) {
//       final line = lines[i];
//
//       final lotMatch = RegExp(
//         r'\bLOT\b\s*[:=]\s*([A-Za-z0-9\-_\/]+)',
//         caseSensitive: false,
//       ).firstMatch(line);
//
//       if (lotMatch != null) {
//         String value = lotMatch.group(1)?.trim() ?? "";
//
//         if (i + 1 < lines.length) {
//           final nextLine = lines[i + 1].trim();
//
//           final nextLineHasLabel = nextLine.contains(":");
//           final nextLineLooksLikeContinuation =
//           RegExp(r'^[A-Za-z0-9]+$').hasMatch(nextLine);
//
//           if (value.isNotEmpty &&
//               !nextLineHasLabel &&
//               nextLineLooksLikeContinuation) {
//             value = "$value$nextLine";
//           }
//         }
//
//         if (value.isNotEmpty) {
//           return value;
//         }
//       }
//     }
//
//     final lotRegex = RegExp(
//       r'"?(lot|LOT|lotNo|lot_no|lotNumber|lot_number|LOT_NUMBER)"?\s*[:=]\s*"?([^",}\r\n]+)"?',
//       caseSensitive: false,
//     );
//
//     final match = lotRegex.firstMatch(data);
//     if (match != null) {
//       return match.group(2)?.trim() ?? "";
//     }
//
//     return "";
//   }
//
//   Map<String, dynamic>? _tryDecodeJson(String data) {
//     try {
//       final decoded = jsonDecode(data);
//
//       if (decoded is Map<String, dynamic>) {
//         return decoded;
//       }
//
//       if (decoded is Map) {
//         return decoded.map(
//               (key, value) => MapEntry(key.toString(), value),
//         );
//       }
//     } catch (_) {
//       return null;
//     }
//
//     return null;
//   }
//
//   String _getMapValue(Map<String, dynamic> map, List<String> keys) {
//     for (final requestedKey in keys) {
//       for (final entry in map.entries) {
//         final mapKey = entry.key.toString().trim().toLowerCase();
//         final searchKey = requestedKey.trim().toLowerCase();
//
//         if (mapKey == searchKey && entry.value != null) {
//           return entry.value.toString();
//         }
//       }
//     }
//
//     return "";
//   }
//
//   String _safeDecode(String value) {
//     try {
//       return Uri.decodeFull(value);
//     } catch (_) {
//       return value;
//     }
//   }
//
//   String _extractFirstNumber(String value) {
//     final match = RegExp(r'[0-9]+').firstMatch(value);
//     return match?.group(0)?.trim() ?? "";
//   }
//
//   List<String> _makeCleanLines(String data) {
//     return data
//         .split(RegExp(r'[\r\n]+'))
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//   }
//
//   String _getValueFromLineOrNext(List<String> lines, int index) {
//     final currentLine = lines[index];
//
//     if (currentLine.contains(":")) {
//       final value = currentLine.substring(currentLine.indexOf(":") + 1).trim();
//
//       if (value.isNotEmpty) {
//         return value;
//       }
//     }
//
//     if (index + 1 < lines.length) {
//       return lines[index + 1].trim();
//     }
//
//     return "";
//   }
//
//   String _getFirstPartBeforeDash(String value) {
//     if (value.contains("-")) {
//       return value.split("-").first.trim();
//     }
//
//     return value.trim();
//   }
//
//   String _formatQty(double value) {
//     if (value == value.toInt()) {
//       return value.toInt().toString();
//     }
//
//     return value.toString();
//   }
//
//   bool _isApiBodySuccess(String body) {
//     if (body.trim().isEmpty) return true;
//
//     try {
//       final decoded = jsonDecode(body);
//
//       if (decoded is Map<String, dynamic>) {
//         final dynamic statusCodeValue =
//             decoded["status_code"] ??
//                 decoded["statusCode"] ??
//                 decoded["code"];
//
//         final int? statusCode = statusCodeValue is int
//             ? statusCodeValue
//             : int.tryParse(statusCodeValue?.toString() ?? "");
//
//         if (statusCode != null && statusCode >= 400) {
//           return false;
//         }
//
//         final dynamic statusValue = decoded["status"] ?? decoded["success"];
//
//         if (statusValue is bool) {
//           return statusValue;
//         }
//
//         if (statusValue != null) {
//           final statusText = statusValue.toString().toLowerCase();
//
//           if (statusText.contains("error") ||
//               statusText.contains("fail") ||
//               statusText == "false") {
//             return false;
//           }
//         }
//
//         final errorMessage =
//             decoded["error_message"] ??
//                 decoded["errorMessage"] ??
//                 decoded["error"];
//
//         if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
//           return false;
//         }
//       }
//     } catch (_) {
//       return true;
//     }
//
//     return true;
//   }
//
//   TextEditingController _qtyControllerForItem(IntransitShipmentItem item) {
//     final key = _itemKey(item);
//
//     return qtyControllerByItemKey.putIfAbsent(
//       key,
//           () => TextEditingController(text: _formatQty(item.quantity)),
//     );
//   }
//
//   void _disposeQtyControllers() {
//     for (final controller in qtyControllerByItemKey.values) {
//       controller.dispose();
//     }
//     qtyControllerByItemKey.clear();
//   }
//
//   double _getReceiveQty(IntransitShipmentItem item) {
//     final controller = _qtyControllerForItem(item);
//     return double.tryParse(controller.text.trim()) ?? 0;
//   }
//
//   void _onQtyChanged(IntransitShipmentItem item, String value) {
//     final key = _itemKey(item);
//     final controller = qtyControllerByItemKey[key];
//
//     final enteredQty = double.tryParse(value.trim());
//
//     setState(() {
//       receiveMessageByItemKey.remove(key);
//       receivedItemKeys.remove(key);
//     });
//
//     if (value.trim().isEmpty || enteredQty == null) return;
//
//     if (enteredQty > item.quantity) {
//       final maxQtyText = _formatQty(item.quantity);
//
//       controller?.value = TextEditingValue(
//         text: maxQtyText,
//         selection: TextSelection.collapsed(offset: maxQtyText.length),
//       );
//
//       _showSnack(
//         message:
//         "Qty ${_formatQty(item.quantity)} ${item.uomCode} er beshi hote parbe na",
//         color: Colors.red,
//       );
//     }
//   }
//
//   Widget _editableQtyRow({
//     required IntransitShipmentItem item,
//     required bool enabled,
//   }) {
//     final qtyController = _qtyControllerForItem(item);
//
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: 95,
//           child: Text(
//             "Qty:",
//             style: textTheme.bodyMedium?.copyWith(
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         SizedBox(
//           width: 110,
//           height: 40,
//           child: TextFormField(
//             controller: qtyController,
//             enabled: enabled,
//             keyboardType: const TextInputType.numberWithOptions(
//               decimal: true,
//             ),
//             inputFormatters: [
//               TextInputFormatter.withFunction(
//                     (oldValue, newValue) {
//                   final text = newValue.text.trim();
//
//                   if (text.isEmpty) return newValue;
//
//                   final validNumber = RegExp(r'^\d*\.?\d*$').hasMatch(text);
//
//                   if (!validNumber) return oldValue;
//
//                   return newValue;
//                 },
//               ),
//             ],
//             decoration: InputDecoration(
//               isDense: true,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 8,
//                 vertical: 8,
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(6),
//               ),
//             ),
//             onChanged: (value) => _onQtyChanged(item, value),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Text(
//           item.uomCode.isEmpty ? "-" : item.uomCode,
//           style: textTheme.bodyMedium?.copyWith(
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             "Max: ${_formatQty(item.quantity)} ${item.uomCode}",
//             overflow: TextOverflow.ellipsis,
//             style: textTheme.bodySmall?.copyWith(
//               color: Colors.grey.shade700,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   String _extractApiMessage(String body, String defaultMessage) {
//     if (body.trim().isEmpty) return defaultMessage;
//
//     try {
//       final decoded = jsonDecode(body);
//
//       if (decoded is Map<String, dynamic>) {
//         final message =
//             decoded["message"] ??
//                 decoded["MESSAGE"] ??
//                 decoded["success_message"] ??
//                 decoded["error_message"] ??
//                 decoded["errorMessage"] ??
//                 decoded["error"];
//
//         if (message != null && message.toString().trim().isNotEmpty) {
//           return message.toString().trim();
//         }
//       }
//     } catch (_) {
//       return body.length > 250 ? body.substring(0, 250) : body;
//     }
//
//     return defaultMessage;
//   }
//
//   void _clearData() {
//     _disposeQtyControllers();
//
//     setState(() {
//       rawQrText = "";
//       delNo = "";
//       customer = "";
//       shipmentList.clear();
//       locatorByItemKey.clear();
//       lotNoByItemKey.clear();
//       receiveMessageByItemKey.clear();
//       receivingItemKeys.clear();
//       receivedItemKeys.clear();
//       errorMessage = "";
//       isLoading = false;
//     });
//   }
//
//   // bool _isReceiveReady(IntransitShipmentItem item) {
//   //   final key = _itemKey(item);
//   //   final locatorId = locatorByItemKey[key] ?? "";
//   //   final lotNo = lotNoByItemKey[key] ?? "";
//   //
//   //   if (locatorId.isEmpty) return false;
//   //
//   //   if (item.lotControlCode == 2) {
//   //     return lotNo.isNotEmpty;
//   //   }
//   //
//   //   return true;
//   // }
//
//
//
//
//   bool _isReceiveReady(IntransitShipmentItem item) {
//     final key = _itemKey(item);
//     final locatorId = locatorByItemKey[key] ?? "";
//
//     // Lot scan optional.
//     // Receive button enable hobe sudhu locator scan thaklei.
//     return locatorId.trim().isNotEmpty;
//   }
//
//
//
//
//
//
//   void _showSnack({
//     required String message,
//     required Color color,
//   }) {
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
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "inv39"+widget.fromName),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         child: Column(
//           children: [
//             const SizedBox(height: 12),
//             ReadQrWidget(
//               qrType: "Scan QR",
//               onPressed: _scanQrCode,
//             ),
//             const SizedBox(height: 10),
//             if (rawQrText.isNotEmpty)
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton.icon(
//                   onPressed: _clearData,
//                   icon: const Icon(Icons.clear),
//                   label: const Text("Clear"),
//                 ),
//               ),
//             if (isLoading)
//               const Padding(
//                 padding: EdgeInsets.only(top: 20),
//                 child: CircularProgressIndicator(),
//               ),
//             if (errorMessage.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(top: 12),
//                 child: Text(
//                   errorMessage,
//                   style: const TextStyle(
//                     color: Colors.red,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             const SizedBox(height: 8),
//             Expanded(
//               child: shipmentList.isEmpty
//                   ? Center(
//                 child: Text(
//                   isLoading ? "" : "No Data Found",
//                   style: textTheme.bodyMedium,
//                 ),
//               )
//                   : ListView.separated(
//                 itemCount: shipmentList.length,
//                 separatorBuilder: (context, index) =>
//                 const SizedBox(height: 8),
//                 itemBuilder: (context, index) {
//                   final item = shipmentList[index];
//
//                   final key = _itemKey(item);
//                   final locatorId = locatorByItemKey[key] ?? "";
//                   final lotNo = lotNoByItemKey[key] ?? "";
//                   final receiveMessage =
//                       receiveMessageByItemKey[key] ?? "";
//
//                   final locatorScanned = locatorId.isNotEmpty;
//                   final receiveReady = _isReceiveReady(item);
//                   final isReceiving = receivingItemKeys.contains(key);
//                   final isReceived = receivedItemKeys.contains(key);
//
//                   return Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(8),
//                       color: Colors.white,
//                       border: Border.all(
//                         color: Colors.grey.withOpacity(0.3),
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.05),
//                           blurRadius: 5,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "${item.itemCode}-${item.itemDescription}",
//                           style: textTheme.bodyMedium?.copyWith(
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         _infoRow(
//                           title: "Shipment",
//                           value: item.shipmentNumber,
//                         ),
//                         const SizedBox(height: 6),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: _inlineInfo(
//                                 title: "From Org",
//                                 value: item.fromOrg,
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: _inlineInfo(
//                                 title: "To Org",
//                                 value: item.toOrg,
//                               ),
//                             ),
//                           ],
//                         ),
//
//
//
//                         // const SizedBox(height: 6),
//                         // _infoRow(
//                         //   title: "Org ID",
//                         //   value: item.toOrganizationId.toString(),
//                         // ),
//                         // const SizedBox(height: 6),
//                         // _infoRow(
//                         //   title: "Item ID",
//                         //   value: item.inventoryItemId.toString(),
//                         // ),
//
//
//
//                         const SizedBox(height: 6),
//                         _editableQtyRow(
//                           item: item,
//                           enabled: !isReceiving && !isReceived,
//                         ),
//                         if (locatorScanned) ...[
//                           const SizedBox(height: 8),
//                           _infoRow(
//                             title: "Locator ID",
//                             value: locatorId,
//                           ),
//                         ],
//
//
//
//                         // if (item.lotControlCode == 2) ...[
//                         //   const SizedBox(height: 8),
//                         //   _infoRow(
//                         //     title: "Lot No",
//                         //     value: lotNo,
//                         //   ),
//                         // ],
//
//                         if (item.lotControlCode == 2) ...[
//                           const SizedBox(height: 8),
//                           _infoRow(
//                             title: "Lot No Optional",
//                             value: lotNo,
//                           ),
//                         ],
//
//
//
//
//                         if (receiveMessage.isNotEmpty) ...[
//                           const SizedBox(height: 8),
//                           Text(
//                             receiveMessage,
//                             style: textTheme.bodyMedium?.copyWith(
//                               color: isReceived
//                                   ? Colors.green
//                                   : Colors.red,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                         const SizedBox(height: 12),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: ElevatedButton.icon(
//                                 onPressed: () => _scanLocatorQr(item),
//                                 icon: const Icon(
//                                   Icons.qr_code_scanner,
//                                   size: 18,
//                                   color: Colors.green,
//                                 ),
//                                 label: Text(
//                                   locatorScanned
//                                       ? "Rescan Locator"
//                                       : "Scan Locator",
//                                 ),
//                                 style: ElevatedButton.styleFrom(
//                                   foregroundColor: Colors.green,
//                                   backgroundColor: Colors.white,
//                                   side: const BorderSide(
//                                     color: Colors.green,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             if (item.lotControlCode == 2) ...[
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: ElevatedButton.icon(
//                                   onPressed: () => _scanLotQr(item),
//                                   icon: const Icon(
//                                     Icons.qr_code_2,
//                                     size: 18,
//                                     color: Colors.green,
//                                   ),
//                                   label: Text(
//                                     lotNo.isEmpty
//                                         ? "Scan Lot"
//                                         : "Rescan Lot",
//                                   ),
//                                   style: ElevatedButton.styleFrom(
//                                     foregroundColor: Colors.green,
//                                     backgroundColor: Colors.white,
//                                     side: const BorderSide(
//                                       color: Colors.green,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                         if (locatorScanned) ...[
//                           const SizedBox(height: 10),
//                           SizedBox(
//                             width: double.infinity,
//                             child: ElevatedButton.icon(
//                               onPressed:
//                               isReceiving ||
//                                   isReceived ||
//                                   !receiveReady
//                                   ? null
//                                   : () => _receiveIntransitItem(item),
//                               icon: isReceiving
//                                   ? const SizedBox(
//                                 height: 18,
//                                 width: 18,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                   color: Colors.white,
//                                 ),
//                               )
//                                   : Icon(
//                                 isReceived
//                                     ? Icons.check_circle
//                                     : Icons.done_all,
//                               ),
//                               label: Text(
//                                 isReceiving
//                                     ? "Receiving..."
//                                     : isReceived
//                                     ? "Received"
//                                     : "Receive",
//                               ),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: isReceived
//                                     ? Colors.grey
//                                     : Colors.green,
//                                 foregroundColor: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
//
//   Widget _infoRow({
//     required String title,
//     required String value,
//   }) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 95,
//           child: Text(
//             "$title:",
//             style: textTheme.bodyMedium?.copyWith(
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//         Expanded(
//           child: Text(
//             value.isEmpty ? "-" : value,
//             style: textTheme.bodyMedium,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _inlineInfo({
//     required String title,
//     required String value,
//   }) {
//     return RichText(
//       text: TextSpan(
//         style: textTheme.bodyMedium?.copyWith(
//           color: Colors.black,
//         ),
//         children: [
//           TextSpan(
//             text: "$title: ",
//             style: textTheme.bodyMedium?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: Colors.black,
//             ),
//           ),
//           TextSpan(
//             text: value.isEmpty ? "-" : value,
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class IntransitShipmentItem {
//   final int toOrganizationId;
//   final int inventoryItemId;
//   final String fromOrg;
//   final String toOrg;
//   final String shipmentNumber;
//   final String itemCode;
//   final String itemDescription;
//   final String uomCode;
//   final double quantity;
//   final int lotControlCode;
//
//   IntransitShipmentItem({
//     required this.toOrganizationId,
//     required this.inventoryItemId,
//     required this.fromOrg,
//     required this.toOrg,
//     required this.shipmentNumber,
//     required this.itemCode,
//     required this.itemDescription,
//     required this.uomCode,
//     required this.quantity,
//     required this.lotControlCode,
//   });
//
//   factory IntransitShipmentItem.fromJson(Map<String, dynamic> json) {
//     return IntransitShipmentItem(
//       toOrganizationId: _toInt(
//         json["to_organization_id"] ??
//             json["to_organization_id,"] ??
//             json["TO_ORGANIZATION_ID"],
//       ),
//       inventoryItemId: _toInt(
//         json["inventory_item_id"] ??
//             json["inventory_item_id,"] ??
//             json["INVENTORY_ITEM_ID"],
//       ),
//       fromOrg: json["from_org"]?.toString() ?? "",
//       toOrg: json["to_org"]?.toString() ?? "",
//       shipmentNumber: json["shipment_number"]?.toString() ?? "",
//       itemCode: json["item_code"]?.toString() ?? "",
//       itemDescription: json["item_description"]?.toString() ?? "",
//       uomCode: json["uom_code"]?.toString() ?? "",
//       quantity: _toDouble(json["Quantity"] ?? json["quantity"]),
//       lotControlCode: _toInt(
//         json["lot_control_code"] ?? json["LOT_CONTROL_CODE"],
//       ),
//
//     );
//   }
//
//   static double _toDouble(dynamic value) {
//     if (value == null) return 0;
//     if (value is num) return value.toDouble();
//     return double.tryParse(value.toString()) ?? 0;
//   }
//
//   static int _toInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
// }





import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

import '../../../../app_data/models/user_info_model.dart';
import '../../../../app_dependency/di_container.dart';
import '../../../../common_widgets/common_app_bar_widget.dart';
import '../../../../common_widgets/read_qr_widget.dart';
import '../../../../common_widgets/user_details_widget.dart';
import '../../../../config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/healper_functions.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class InvC39Screen extends StatefulWidget {
  const InvC39Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-39-SCREEN";
  static const String routePath = "/INV-C-39-SCREEN";

  final String fromName;

  @override
  State<InvC39Screen> createState() => _InvC39ScreenState();
}

class _InvC39ScreenState extends State<InvC39Screen> {
  final MobileScannerController controller = MobileScannerController();

  String rawQrText = "";
  String delNo = "";
  String customer = "";

  bool isLoading = false;
  String errorMessage = "";

  List<IntransitShipmentItem> shipmentList = [];

  final Map<String, String> locatorByItemKey = {};
  final Map<String, String> lotNoByItemKey = {};
  final Map<String, String> receiveMessageByItemKey = {};

  final Set<String> receivingItemKeys = {};
  final Set<String> receivedItemKeys = {};

  final Map<String, TextEditingController> qtyControllerByItemKey = {};

  late UserInfoModel loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    debugPrint("🌐 INV-C-39 BASE URL => $_baseUrl");
    debugPrint("🌐 INV-C-39 REQUEST URI => $uri");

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

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    debugPrint("✅ INV-C-39 FINAL DYNAMIC BASE URL FROM CONFIG => $_baseUrl");
  }

  @override
  void dispose() {
    _disposeQtyControllers();
    controller.dispose();
    super.dispose();
  }

  Future<void> _scanQrCode() async {
    try {
      final String data = await buildScanner(context, controller);

      if (!mounted) return;

      final parsedDelNo = _extractDelNo(data);
      final parsedCustomer = _extractCustomer(data);

      _disposeQtyControllers();

      setState(() {
        rawQrText = data;
        delNo = parsedDelNo;
        customer = parsedCustomer;
        shipmentList.clear();
        locatorByItemKey.clear();
        lotNoByItemKey.clear();
        receiveMessageByItemKey.clear();
        receivingItemKeys.clear();
        receivedItemKeys.clear();
        errorMessage = "";
      });

      if (parsedDelNo.isEmpty || parsedCustomer.isEmpty) {
        _showSnack(
          message: "Del No or Customer not found in QR",
          color: Colors.red,
        );
        return;
      }

      await _getIntransitReceiveData(
        organizationCode: parsedCustomer,
        shipmentNumber: parsedDelNo,
      );
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      _showSnack(
        message: "QR scan failed: $e",
        color: Colors.red,
      );
    }
  }

  Future<void> _showShipmentNoDialog() async {
    String typedShipmentNo = delNo;
    bool isClosingDialog = false;

    final String? shipmentNo = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Enter Del No / Shipment No",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextFormField(
            initialValue: delNo,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: "Del No / Shipment No",
              hintText: "Enter shipment number",
              prefixIcon: Icon(Icons.local_shipping_outlined),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              typedShipmentNo = value;
            },
            onFieldSubmitted: (value) async {
              if (isClosingDialog) return;

              final submittedValue = value.trim();
              if (submittedValue.isEmpty) return;

              isClosingDialog = true;

              // Close keyboard first. This avoids Flutter text-input/dialog
              // teardown assertions such as _dependents.isEmpty.
              FocusScope.of(dialogContext).unfocus();
              await Future<void>.delayed(const Duration(milliseconds: 80));

              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop(submittedValue);
            },
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (isClosingDialog) return;
                isClosingDialog = true;

                FocusScope.of(dialogContext).unfocus();
                await Future<void>.delayed(const Duration(milliseconds: 80));

                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                if (isClosingDialog) return;

                final submittedValue = typedShipmentNo.trim();

                if (submittedValue.isEmpty) {
                  return;
                }

                isClosingDialog = true;

                // Important: remove focus/keyboard before popping dialog.
                FocusScope.of(dialogContext).unfocus();
                await Future<void>.delayed(const Duration(milliseconds: 80));

                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop(submittedValue);
              },
              icon: const Icon(Icons.search),
              label: const Text("Submit"),
            ),
          ],
        );
      },
    );

    if (!mounted || shipmentNo == null || shipmentNo.trim().isEmpty) {
      return;
    }

    final enteredShipmentNo = shipmentNo.trim();

    // Let the dialog route fully finish its reverse transition before the
    // page rebuilds with the shipment list.
    await Future<void>.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    _disposeQtyControllers();

    setState(() {
      rawQrText = enteredShipmentNo;
      delNo = enteredShipmentNo;
      customer = "";
      shipmentList.clear();
      locatorByItemKey.clear();
      lotNoByItemKey.clear();
      receiveMessageByItemKey.clear();
      receivingItemKeys.clear();
      receivedItemKeys.clear();
      errorMessage = "";
    });

    await _getIntransitReceiveData(
      shipmentNumber: enteredShipmentNo,
    );
  }

  Future<void> _getIntransitReceiveData({
    String organizationCode = "",
    required String shipmentNumber,
  }) async {
    _disposeQtyControllers();

    setState(() {
      isLoading = true;
      errorMessage = "";
      shipmentList.clear();
      locatorByItemKey.clear();
      lotNoByItemKey.clear();
      receiveMessageByItemKey.clear();
      receivingItemKeys.clear();
      receivedItemKeys.clear();
    });

    try {
      final queryParameters = <String, dynamic>{
        'p_shipment_number': shipmentNumber.trim(),
      };

      if (organizationCode.trim().isNotEmpty) {
        queryParameters['p_organization_code'] = organizationCode.trim();
      }

      final uri = _u(
        '/ords/rpro/invtran/Intransit_receive',
        query: queryParameters,
      );

      log("Intransit Receive List API: $uri");

      final response = await http.get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      );

      log("List Status Code: ${response.statusCode}");
      log("List Response Body: ${response.body}");

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final List<dynamic> list =
        decoded is Map<String, dynamic> &&
            decoded["Intransit_shipment"] is List
            ? decoded["Intransit_shipment"] as List<dynamic>
            : [];

        final items = list
            .whereType<Map>()
            .map(
              (e) => IntransitShipmentItem.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
            .toList();

        setState(() {
          shipmentList = items;
          isLoading = false;
        });

        if (items.isEmpty) {
          _showSnack(
            message: "No shipment data found",
            color: Colors.orange,
          );
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage =
          "API failed. Status Code: ${response.statusCode}";
        });
      }
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> _scanLocatorQr(IntransitShipmentItem item) async {
    try {
      final String data = await buildScanner(context, controller);

      if (!mounted) return;

      final locatorId = _extractLocatorNumber(data);
      final key = _itemKey(item);

      setState(() {
        locatorByItemKey[key] = locatorId;
        receiveMessageByItemKey.remove(key);
        receivedItemKeys.remove(key);
      });

      if (locatorId.isEmpty) {
        _showSnack(
          message: "Locator ID not found from QR",
          color: Colors.red,
        );
      } else {
        _showSnack(
          message: "Locator ID $locatorId scanned",
          color: Colors.green,
        );
      }
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      _showSnack(
        message: "Locator QR scan failed: $e",
        color: Colors.red,
      );
    }
  }

  Future<void> _scanLotQr(IntransitShipmentItem item) async {
    try {
      final String data = await buildScanner(context, controller);

      if (!mounted) return;

      final lotNumber = _extractLotNumber(data);
      final key = _itemKey(item);

      setState(() {
        lotNoByItemKey[key] = lotNumber;
        receiveMessageByItemKey.remove(key);
        receivedItemKeys.remove(key);
      });

      if (lotNumber.isEmpty) {
        _showSnack(
          message: "Lot number not found",
          color: Colors.red,
        );
      } else {
        _showSnack(
          message: "Lot scanned successfully",
          color: Colors.green,
        );
      }
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      _showSnack(
        message: "Lot QR scan failed: $e",
        color: Colors.red,
      );
    }
  }

  Future<void> _receiveIntransitItem(IntransitShipmentItem item) async {
    final key = _itemKey(item);
    final locatorId = locatorByItemKey[key]?.trim() ?? "";
    final lotNo = lotNoByItemKey[key]?.trim() ?? "";

    final receiveQty = _getReceiveQty(item);

    if (receiveQty <= 0) {
      _showSnack(
        message: "Qty 0 er beshi dite hobe",
        color: Colors.red,
      );
      return;
    }

    if (receiveQty > item.quantity) {
      _showSnack(
        message:
        "Qty ${_formatQty(item.quantity)} ${item.uomCode} er beshi hote parbe na",
        color: Colors.red,
      );
      return;
    }

    if (item.toOrganizationId <= 0) {
      _showSnack(message: "Receiving Org ID missing", color: Colors.red);
      return;
    }

    if (item.inventoryItemId <= 0) {
      _showSnack(message: "Inventory Item ID missing", color: Colors.red);
      return;
    }

    if (locatorId.isEmpty || int.tryParse(locatorId) == null) {
      _showSnack(message: "Valid Locator ID not found", color: Colors.red);
      return;
    }

    // if (item.lotControlCode == 2 && lotNo.isEmpty) {
    //   _showSnack(
    //     message: "Lot QR scan required for this item",
    //     color: Colors.red,
    //   );
    //   return;
    // }

    setState(() {
      receivingItemKeys.add(key);
      receiveMessageByItemKey.remove(key);
    });

    try {
      final uri = _u('/ords/rpro/invtran/Intransit_receive');

      final headers = {
        "Content-Type": "application/x-www-form-urlencoded",
        "Accept": "application/json",
      };

      final body = <String, String>{
        "p_shipment_number": item.shipmentNumber,
        "p_receiving_org_id": item.toOrganizationId.toString(),
        "p_locator_id": locatorId,
        "p_user_name": loggedUser.userId.toString(),
        "p_inventory_item_id": item.inventoryItemId.toString(),
        "p_qty": _formatQty(receiveQty),
        "p_receipt_source_code": "",
        "p_source_document_code": "",
      };

      final encodedBody = Uri(queryParameters: body).query;

      _debugPrintLong("========== INTRANSIT RECEIVE POST REQUEST ==========");
      _debugPrintLong("POST URL: $uri");
      _debugPrintLong("METHOD: POST");
      _debugPrintLong("BASE URL: $_baseUrl");
      _debugPrintLong("HEADERS: ${jsonEncode(headers)}");
      _debugPrintLong("BODY MAP: ${jsonEncode(body)}");
      _debugPrintLong("BODY ENCODED: $encodedBody");
      _debugPrintLong("====================================================");

      final response = await http.post(
        uri,
        headers: headers,
        body: body,
      );

      _debugPrintLong("========== INTRANSIT RECEIVE POST RESPONSE ==========");
      _debugPrintLong("HTTP STATUS CODE: ${response.statusCode}");
      _debugPrintLong("RESPONSE HEADERS: ${jsonEncode(response.headers)}");
      _debugPrintLong("RAW BODY: ${response.body}");

      Map<String, dynamic>? decodedMap;

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          decodedMap = decoded;
        } else if (decoded is Map) {
          decodedMap = decoded.map(
                (key, value) => MapEntry(key.toString(), value),
          );
        }

        if (decodedMap != null) {
          const encoder = JsonEncoder.withIndent("  ");
          _debugPrintLong("DECODED JSON:");
          _debugPrintLong(encoder.convert(decodedMap));
        }
      } catch (_) {
        _debugPrintLong("RESPONSE BODY IS NOT VALID JSON");
      }

      _debugPrintLong("=====================================================");

      if (!mounted) return;

      final apiSuccess = _isReceiveApiSuccess(
        httpStatusCode: response.statusCode,
        decodedMap: decodedMap,
        rawBody: response.body,
      );

      final message = _getReceiveApiMessage(
        decodedMap: decodedMap,
        rawBody: response.body,
        defaultSuccessMessage: "Intransit receive completed successfully",
        defaultErrorMessage: "Intransit receive failed",
      );

      setState(() {
        receivingItemKeys.remove(key);
        receiveMessageByItemKey[key] = message;

        if (apiSuccess) {
          receivedItemKeys.add(key);
        }
      });

      _showSnack(
        message: message,
        color: apiSuccess ? Colors.green : Colors.red,
      );

      if (apiSuccess) {
        await _getIntransitReceiveData(
          organizationCode: customer.isNotEmpty ? customer : item.toOrg,
          shipmentNumber: item.shipmentNumber,
        );
      }
    } catch (e, stackTrace) {
      _debugPrintLong("========== INTRANSIT RECEIVE POST ERROR ==========");
      _debugPrintLong("ERROR: $e");
      _debugPrintLong("STACKTRACE: $stackTrace");
      _debugPrintLong("==================================================");

      if (!mounted) return;

      setState(() {
        receivingItemKeys.remove(key);
        receiveMessageByItemKey[key] = e.toString();
      });

      _showSnack(
        message: "Receive failed: $e",
        color: Colors.red,
      );
    }
  }

  bool _isReceiveApiSuccess({
    required int httpStatusCode,
    required Map<String, dynamic>? decodedMap,
    required String rawBody,
  }) {
    if (httpStatusCode < 200 || httpStatusCode >= 300) {
      return false;
    }

    if (rawBody.trim().isEmpty) {
      return false;
    }

    if (decodedMap == null) {
      return false;
    }

    final dynamic statusCodeValue =
        decodedMap["status_code"] ??
            decodedMap["statusCode"] ??
            decodedMap["code"];

    final int? statusCode = statusCodeValue is int
        ? statusCodeValue
        : int.tryParse(statusCodeValue?.toString() ?? "");

    if (statusCode == null) {
      return false;
    }

    if (statusCode != 200) {
      return false;
    }

    final dynamic statusValue = decodedMap["status"] ?? decodedMap["success"];

    if (statusValue is bool) {
      return statusValue;
    }

    if (statusValue != null) {
      final statusText = statusValue.toString().trim().toLowerCase();

      if (statusText == "true" ||
          statusText == "success" ||
          statusText == "succeeded") {
        return true;
      }

      if (statusText == "false" ||
          statusText == "error" ||
          statusText == "failed" ||
          statusText == "fail") {
        return false;
      }
    }

    final errorMessage =
        decodedMap["error_message"] ??
            decodedMap["errorMessage"] ??
            decodedMap["error"];

    if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
      return false;
    }

    return true;
  }

  String _getReceiveApiMessage({
    required Map<String, dynamic>? decodedMap,
    required String rawBody,
    required String defaultSuccessMessage,
    required String defaultErrorMessage,
  }) {
    if (decodedMap == null) {
      if (rawBody.trim().isEmpty) {
        return "Empty response from server";
      }

      return rawBody.length > 250 ? rawBody.substring(0, 250) : rawBody;
    }

    final errorMessage =
        decodedMap["error_message"] ??
            decodedMap["errorMessage"] ??
            decodedMap["error"];

    if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
      return errorMessage.toString().trim();
    }

    final message =
        decodedMap["message"] ??
            decodedMap["MESSAGE"] ??
            decodedMap["success_message"] ??
            decodedMap["successMessage"];

    if (message != null && message.toString().trim().isNotEmpty) {
      return message.toString().trim();
    }

    final dynamic statusCodeValue =
        decodedMap["status_code"] ??
            decodedMap["statusCode"] ??
            decodedMap["code"];

    final int? statusCode = statusCodeValue is int
        ? statusCodeValue
        : int.tryParse(statusCodeValue?.toString() ?? "");

    if (statusCode == 200) {
      return defaultSuccessMessage;
    }

    return defaultErrorMessage;
  }

  void _debugPrintLong(String text) {
    const int chunkSize = 800;

    if (text.length <= chunkSize) {
      debugPrint(text);
      return;
    }

    for (int i = 0; i < text.length; i += chunkSize) {
      final end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
      debugPrint(text.substring(i, end));
    }
  }

  String _itemKey(IntransitShipmentItem item) {
    return "${item.shipmentNumber}_${item.inventoryItemId}_${item.itemCode}_${item.fromOrg}_${item.toOrg}";
  }

  String _extractLocatorNumber(String data) {
    final decodedData = _safeDecode(data).trim();

    final lines = decodedData
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    for (final line in lines) {
      if (RegExp(r'^[0-9]+$').hasMatch(line)) {
        return line;
      }
    }

    for (final line in lines) {
      final uri = Uri.tryParse(line);

      if (uri != null) {
        final rrbId =
            uri.queryParameters["RRB_ID"] ??
                uri.queryParameters["rrb_id"] ??
                uri.queryParameters["p_locator_id"] ??
                uri.queryParameters["locator_id"] ??
                uri.queryParameters["LOCATOR_ID"] ??
                uri.queryParameters["locatorId"] ??
                uri.queryParameters["loc_id"] ??
                uri.queryParameters["location_id"] ??
                uri.queryParameters["inventory_location_id"] ??
                uri.queryParameters["rack_locator_id"];

        if (rrbId != null && rrbId.trim().isNotEmpty) {
          final number = _extractFirstNumber(rrbId);
          if (number.isNotEmpty) return number;
        }
      }
    }

    final idRegex = RegExp(
      r'(RRB_ID|rrb_id|p_locator_id|locator_id|LOCATOR_ID|locatorId|loc_id|location_id|inventory_location_id|rack_locator_id)\s*(=|:)\s*([0-9]+)',
      caseSensitive: false,
    );

    final idMatch = idRegex.firstMatch(decodedData);
    if (idMatch != null) {
      return idMatch.group(3)?.trim() ?? "";
    }

    final jsonMap = _tryDecodeJson(decodedData);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "RRB_ID",
        "rrb_id",
        "p_locator_id",
        "locator_id",
        "LOCATOR_ID",
        "locatorId",
        "locatorID",
        "loc_id",
        "locId",
        "location_id",
        "LOCATION_ID",
        "inventory_location_id",
        "INVENTORY_LOCATION_ID",
        "rack_locator_id",
        "RACK_LOCATOR_ID",
      ]);

      if (value.isNotEmpty) {
        return _extractFirstNumber(value);
      }
    }

    return "";
  }

  String _extractDelNo(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "delNo",
        "del_no",
        "DEL_NO",
        "deliveryNo",
        "delivery_no",
        "shipmentNo",
        "shipment_no",
        "shipment_number",
      ]);

      if (value.isNotEmpty) {
        return value.trim();
      }
    }

    final delNoRegex = RegExp(
      r'"?(delNo|del_no|DEL_NO|deliveryNo|delivery_no|shipmentNo|shipment_no|shipment_number)"?\s*:\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final match = delNoRegex.firstMatch(data);
    if (match != null) {
      return match.group(2)?.trim() ?? "";
    }

    final shipmentRegex = RegExp(
      r'Shipment\s*No\s*:\s*([^\r\n]+)',
      caseSensitive: false,
    );

    final shipmentMatch = shipmentRegex.firstMatch(data);
    if (shipmentMatch != null) {
      return shipmentMatch.group(1)?.trim() ?? "";
    }

    return "";
  }

  String _extractCustomer(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "customer",
        "Customer",
        "CUSTOMER",
        "toOrg",
        "to_org",
        "TO_ORG",
        "toOrganization",
        "to_organization",
        "organization_code",
      ]);

      if (value.isNotEmpty) {
        return _getFirstPartBeforeDash(value);
      }
    }

    final customerRegex = RegExp(
      r'"?(customer|toOrg|to_org|TO_ORG|toOrganization|to_organization|organization_code)"?\s*:\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final customerMatch = customerRegex.firstMatch(data);
    if (customerMatch != null) {
      final value = customerMatch.group(2)?.trim() ?? "";
      return _getFirstPartBeforeDash(value);
    }

    final lines = _makeCleanLines(data);

    for (int i = 0; i < lines.length; i++) {
      final lowerLine = lines[i].toLowerCase();

      if (lowerLine.contains("to org") ||
          lowerLine.contains("customer") ||
          lowerLine.contains("cust")) {
        final value = _getValueFromLineOrNext(lines, i);

        if (value.isNotEmpty) {
          return _getFirstPartBeforeDash(value);
        }
      }
    }

    final orgPattern = RegExp(r'^[A-Za-z0-9]+\s*-\s*.+');

    for (final line in lines) {
      if (orgPattern.hasMatch(line)) {
        return _getFirstPartBeforeDash(line);
      }
    }

    return "";
  }

  String _extractLotNumber(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "lot",
        "LOT",
        "lotNo",
        "lot_no",
        "lotNumber",
        "lot_number",
        "LOT_NUMBER",
      ]);

      if (value.isNotEmpty) {
        return value.trim();
      }
    }

    final lines = _makeCleanLines(data);

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      final lotMatch = RegExp(
        r'\bLOT\b\s*[:=]\s*([A-Za-z0-9\-_\/]+)',
        caseSensitive: false,
      ).firstMatch(line);

      if (lotMatch != null) {
        String value = lotMatch.group(1)?.trim() ?? "";

        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();

          final nextLineHasLabel = nextLine.contains(":");
          final nextLineLooksLikeContinuation =
          RegExp(r'^[A-Za-z0-9]+$').hasMatch(nextLine);

          if (value.isNotEmpty &&
              !nextLineHasLabel &&
              nextLineLooksLikeContinuation) {
            value = "$value$nextLine";
          }
        }

        if (value.isNotEmpty) {
          return value;
        }
      }
    }

    final lotRegex = RegExp(
      r'"?(lot|LOT|lotNo|lot_no|lotNumber|lot_number|LOT_NUMBER)"?\s*[:=]\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final match = lotRegex.firstMatch(data);
    if (match != null) {
      return match.group(2)?.trim() ?? "";
    }

    return "";
  }

  Map<String, dynamic>? _tryDecodeJson(String data) {
    try {
      final decoded = jsonDecode(data);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return decoded.map(
              (key, value) => MapEntry(key.toString(), value),
        );
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  String _getMapValue(Map<String, dynamic> map, List<String> keys) {
    for (final requestedKey in keys) {
      for (final entry in map.entries) {
        final mapKey = entry.key.toString().trim().toLowerCase();
        final searchKey = requestedKey.trim().toLowerCase();

        if (mapKey == searchKey && entry.value != null) {
          return entry.value.toString();
        }
      }
    }

    return "";
  }

  String _safeDecode(String value) {
    try {
      return Uri.decodeFull(value);
    } catch (_) {
      return value;
    }
  }

  String _extractFirstNumber(String value) {
    final match = RegExp(r'[0-9]+').firstMatch(value);
    return match?.group(0)?.trim() ?? "";
  }

  List<String> _makeCleanLines(String data) {
    return data
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _getValueFromLineOrNext(List<String> lines, int index) {
    final currentLine = lines[index];

    if (currentLine.contains(":")) {
      final value = currentLine.substring(currentLine.indexOf(":") + 1).trim();

      if (value.isNotEmpty) {
        return value;
      }
    }

    if (index + 1 < lines.length) {
      return lines[index + 1].trim();
    }

    return "";
  }

  String _getFirstPartBeforeDash(String value) {
    if (value.contains("-")) {
      return value.split("-").first.trim();
    }

    return value.trim();
  }

  String _formatQty(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  bool _isApiBodySuccess(String body) {
    if (body.trim().isEmpty) return true;

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        final dynamic statusCodeValue =
            decoded["status_code"] ??
                decoded["statusCode"] ??
                decoded["code"];

        final int? statusCode = statusCodeValue is int
            ? statusCodeValue
            : int.tryParse(statusCodeValue?.toString() ?? "");

        if (statusCode != null && statusCode >= 400) {
          return false;
        }

        final dynamic statusValue = decoded["status"] ?? decoded["success"];

        if (statusValue is bool) {
          return statusValue;
        }

        if (statusValue != null) {
          final statusText = statusValue.toString().toLowerCase();

          if (statusText.contains("error") ||
              statusText.contains("fail") ||
              statusText == "false") {
            return false;
          }
        }

        final errorMessage =
            decoded["error_message"] ??
                decoded["errorMessage"] ??
                decoded["error"];

        if (errorMessage != null && errorMessage.toString().trim().isNotEmpty) {
          return false;
        }
      }
    } catch (_) {
      return true;
    }

    return true;
  }

  TextEditingController _qtyControllerForItem(IntransitShipmentItem item) {
    final key = _itemKey(item);

    return qtyControllerByItemKey.putIfAbsent(
      key,
          () => TextEditingController(text: _formatQty(item.quantity)),
    );
  }

  void _disposeQtyControllers() {
    for (final controller in qtyControllerByItemKey.values) {
      controller.dispose();
    }
    qtyControllerByItemKey.clear();
  }

  double _getReceiveQty(IntransitShipmentItem item) {
    final controller = _qtyControllerForItem(item);
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  void _onQtyChanged(IntransitShipmentItem item, String value) {
    final key = _itemKey(item);
    final controller = qtyControllerByItemKey[key];

    final enteredQty = double.tryParse(value.trim());

    setState(() {
      receiveMessageByItemKey.remove(key);
      receivedItemKeys.remove(key);
    });

    if (value.trim().isEmpty || enteredQty == null) return;

    if (enteredQty > item.quantity) {
      final maxQtyText = _formatQty(item.quantity);

      controller?.value = TextEditingValue(
        text: maxQtyText,
        selection: TextSelection.collapsed(offset: maxQtyText.length),
      );

      _showSnack(
        message:
        "Qty ${_formatQty(item.quantity)} ${item.uomCode} er beshi hote parbe na",
        color: Colors.red,
      );
    }
  }

  Widget _editableQtyRow({
    required IntransitShipmentItem item,
    required bool enabled,
  }) {
    final qtyController = _qtyControllerForItem(item);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            "Qty:",
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          width: 110,
          height: 40,
          child: TextFormField(
            controller: qtyController,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            inputFormatters: [
              TextInputFormatter.withFunction(
                    (oldValue, newValue) {
                  final text = newValue.text.trim();

                  if (text.isEmpty) return newValue;

                  final validNumber = RegExp(r'^\d*\.?\d*$').hasMatch(text);

                  if (!validNumber) return oldValue;

                  return newValue;
                },
              ),
            ],
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onChanged: (value) => _onQtyChanged(item, value),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          item.uomCode.isEmpty ? "-" : item.uomCode,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            "Max: ${_formatQty(item.quantity)} ${item.uomCode}",
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }

  String _extractApiMessage(String body, String defaultMessage) {
    if (body.trim().isEmpty) return defaultMessage;

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        final message =
            decoded["message"] ??
                decoded["MESSAGE"] ??
                decoded["success_message"] ??
                decoded["error_message"] ??
                decoded["errorMessage"] ??
                decoded["error"];

        if (message != null && message.toString().trim().isNotEmpty) {
          return message.toString().trim();
        }
      }
    } catch (_) {
      return body.length > 250 ? body.substring(0, 250) : body;
    }

    return defaultMessage;
  }

  void _clearData() {
    _disposeQtyControllers();

    setState(() {
      rawQrText = "";
      delNo = "";
      customer = "";
      shipmentList.clear();
      locatorByItemKey.clear();
      lotNoByItemKey.clear();
      receiveMessageByItemKey.clear();
      receivingItemKeys.clear();
      receivedItemKeys.clear();
      errorMessage = "";
      isLoading = false;
    });
  }

  // bool _isReceiveReady(IntransitShipmentItem item) {
  //   final key = _itemKey(item);
  //   final locatorId = locatorByItemKey[key] ?? "";
  //   final lotNo = lotNoByItemKey[key] ?? "";
  //
  //   if (locatorId.isEmpty) return false;
  //
  //   if (item.lotControlCode == 2) {
  //     return lotNo.isNotEmpty;
  //   }
  //
  //   return true;
  // }




  bool _isReceiveReady(IntransitShipmentItem item) {
    final key = _itemKey(item);
    final locatorId = locatorByItemKey[key] ?? "";

    // Lot scan optional.
    // Receive button enable hobe sudhu locator scan thaklei.
    return locatorId.trim().isNotEmpty;
  }






  void _showSnack({
    required String message,
    required Color color,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "inv39"+widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Stack(
              alignment: Alignment.center,
              children: [
                // Original widget stays exactly as before.
                // Its icon / normal tap action still opens the QR scanner.
                ReadQrWidget(
                  qrType: "Scan QR",
                  onPressed: _scanQrCode,
                ),

                // Only the visible "Scan QR" text area is intercepted here.
                // Tapping this text opens the manual Shipment/Del No dialog.
                Align(
                  alignment: Alignment.center,
                  child: Transform.translate(
                    // In an icon + text button the label sits slightly to the
                    // right of center. This keeps the scanner icon uncovered.
                    offset: const Offset(28, 0),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _showShipmentNoDialog,
                      child: const SizedBox(
                        width: 82,
                        height: 42,
                        child: Center(
                          child: Text(
                            "Scan QR",
                            style: TextStyle(
                              color: Colors.transparent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (rawQrText.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _clearData,
                  icon: const Icon(Icons.clear),
                  label: const Text("Clear"),
                ),
              ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(),
              ),
            if (errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  errorMessage,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: shipmentList.isEmpty
                  ? Center(
                child: Text(
                  isLoading ? "" : "No Data Found",
                  style: textTheme.bodyMedium,
                ),
              )
                  : ListView.separated(
                itemCount: shipmentList.length,
                separatorBuilder: (context, index) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = shipmentList[index];

                  final key = _itemKey(item);
                  final locatorId = locatorByItemKey[key] ?? "";
                  final lotNo = lotNoByItemKey[key] ?? "";
                  final receiveMessage =
                      receiveMessageByItemKey[key] ?? "";

                  final locatorScanned = locatorId.isNotEmpty;
                  final receiveReady = _isReceiveReady(item);
                  final isReceiving = receivingItemKeys.contains(key);
                  final isReceived = receivedItemKeys.contains(key);

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${item.itemCode}-${item.itemDescription}",
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _infoRow(
                          title: "Shipment",
                          value: item.shipmentNumber,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _inlineInfo(
                                title: "From Org",
                                value: item.fromOrg,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _inlineInfo(
                                title: "To Org",
                                value: item.toOrg,
                              ),
                            ),
                          ],
                        ),



                        // const SizedBox(height: 6),
                        // _infoRow(
                        //   title: "Org ID",
                        //   value: item.toOrganizationId.toString(),
                        // ),
                        // const SizedBox(height: 6),
                        // _infoRow(
                        //   title: "Item ID",
                        //   value: item.inventoryItemId.toString(),
                        // ),



                        const SizedBox(height: 6),
                        _editableQtyRow(
                          item: item,
                          enabled: !isReceiving && !isReceived,
                        ),
                        if (locatorScanned) ...[
                          const SizedBox(height: 8),
                          _infoRow(
                            title: "Locator ID",
                            value: locatorId,
                          ),
                        ],



                        // if (item.lotControlCode == 2) ...[
                        //   const SizedBox(height: 8),
                        //   _infoRow(
                        //     title: "Lot No",
                        //     value: lotNo,
                        //   ),
                        // ],

                        if (item.lotControlCode == 2) ...[
                          const SizedBox(height: 8),
                          _infoRow(
                            title: "Lot No Optional",
                            value: lotNo,
                          ),
                        ],




                        if (receiveMessage.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            receiveMessage,
                            style: textTheme.bodyMedium?.copyWith(
                              color: isReceived
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _scanLocatorQr(item),
                                icon: const Icon(
                                  Icons.qr_code_scanner,
                                  size: 18,
                                  color: Colors.green,
                                ),
                                label: Text(
                                  locatorScanned
                                      ? "Rescan Locator"
                                      : "Scan Locator",
                                ),
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.green,
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                            ),
                            if (item.lotControlCode == 2) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _scanLotQr(item),
                                  icon: const Icon(
                                    Icons.qr_code_2,
                                    size: 18,
                                    color: Colors.green,
                                  ),
                                  label: Text(
                                    lotNo.isEmpty
                                        ? "Scan Lot"
                                        : "Rescan Lot",
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.green,
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (locatorScanned) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed:
                              isReceiving ||
                                  isReceived ||
                                  !receiveReady
                                  ? null
                                  : () => _receiveIntransitItem(item),
                              icon: isReceiving
                                  ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : Icon(
                                isReceived
                                    ? Icons.check_circle
                                    : Icons.done_all,
                              ),
                              label: Text(
                                isReceiving
                                    ? "Receiving..."
                                    : isReceived
                                    ? "Received"
                                    : "Receive",
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isReceived
                                    ? Colors.grey
                                    : Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }

  Widget _infoRow({
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            "$title:",
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? "-" : value,
            style: textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _inlineInfo({
    required String title,
    required String value,
  }) {
    return RichText(
      text: TextSpan(
        style: textTheme.bodyMedium?.copyWith(
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: "$title: ",
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          TextSpan(
            text: value.isEmpty ? "-" : value,
          ),
        ],
      ),
    );
  }
}

class IntransitShipmentItem {
  final int toOrganizationId;
  final int inventoryItemId;
  final String fromOrg;
  final String toOrg;
  final String shipmentNumber;
  final String itemCode;
  final String itemDescription;
  final String uomCode;
  final double quantity;
  final int lotControlCode;

  IntransitShipmentItem({
    required this.toOrganizationId,
    required this.inventoryItemId,
    required this.fromOrg,
    required this.toOrg,
    required this.shipmentNumber,
    required this.itemCode,
    required this.itemDescription,
    required this.uomCode,
    required this.quantity,
    required this.lotControlCode,
  });

  factory IntransitShipmentItem.fromJson(Map<String, dynamic> json) {
    return IntransitShipmentItem(
      toOrganizationId: _toInt(
        json["to_organization_id"] ??
            json["to_organization_id,"] ??
            json["TO_ORGANIZATION_ID"],
      ),
      inventoryItemId: _toInt(
        json["inventory_item_id"] ??
            json["inventory_item_id,"] ??
            json["INVENTORY_ITEM_ID"],
      ),
      fromOrg: json["from_org"]?.toString() ?? "",
      toOrg: json["to_org"]?.toString() ?? "",
      shipmentNumber: json["shipment_number"]?.toString() ?? "",
      itemCode: json["item_code"]?.toString() ?? "",
      itemDescription: json["item_description"]?.toString() ?? "",
      uomCode: json["uom_code"]?.toString() ?? "",
      quantity: _toDouble(json["Quantity"] ?? json["quantity"]),
      lotControlCode: _toInt(
        json["lot_control_code"] ?? json["LOT_CONTROL_CODE"],
      ),

    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
