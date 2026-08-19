//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// class ManualItemQrEntryData {
//   final String organizationId;
//   final String itemCode;
//   final String itemName;
//   final String lotNumber;
//
//   const ManualItemQrEntryData({
//     required this.organizationId,
//     required this.itemCode,
//     required this.itemName,
//     required this.lotNumber,
//   });
//
//   String get rawQrData {
//     final org = organizationId.trim();
//     final item = itemCode.trim();
//     final name = itemName.trim();
//     final lot = lotNumber.trim();
//
//     return """
// $item-$name
// organization_id: $org
// organizationId: $org
// ORGANIZATION_ID: $org
//
// item_code: $item
// itemCode: $item
// ITEM_CODE: $item
//
// item_name: $name
// itemName: $name
// ITEM_NAME: $name
// Item_Name: $name
//
// lot: $lot
// Lot: $lot
// lot_no: $lot
// Lot_No: $lot
// LOT_NO: $lot
// lot_number: $lot
// Lot_Number: $lot
// LOT_NUMBER: $lot
// Lor_Number: $lot
// LOR_NUMBER: $lot
// """;
//   }
// }
//
// class IndependentItemQrWidget extends StatelessWidget {
//   const IndependentItemQrWidget({
//     super.key,
//     required this.qrType,
//     required this.onManualSubmit,
//     required this.onScanPressed,
//     this.defaultOrganizationId,
//     this.enabled = true,
//   });
//
//   final String qrType;
//   final String? defaultOrganizationId;
//   final bool enabled;
//   final Future<void> Function(ManualItemQrEntryData data) onManualSubmit;
//   final Future<void> Function()? onScanPressed;
//
//   Future<void> _openManualEntryDialog(BuildContext context) async {
//     debugPrint("========== MANUAL ITEM QR TAP ==========");
//     debugPrint("enabled: $enabled");
//     debugPrint("defaultOrganizationId: $defaultOrganizationId");
//
//     if (!enabled) return;
//
//     final String organizationId = defaultOrganizationId?.trim() ?? "";
//     final int? orgId = int.tryParse(organizationId);
//
//     final result = await showDialog<ManualItemQrEntryData>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return _ManualItemQrEntryDialog(
//           organizationId: organizationId,
//           orgId: orgId,
//         );
//       },
//     );
//
//     if (result == null) {
//       debugPrint("Manual Item QR Dialog cancelled");
//       return;
//     }
//
//     debugPrint("========== MANUAL ITEM QR SUBMITTED ==========");
//     debugPrint(result.rawQrData);
//
//     await onManualSubmit(result);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: InkWell(
//             onTap: enabled ? () => _openManualEntryDialog(context) : null,
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(20),
//               bottomRight: Radius.circular(20),
//             ),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: enabled
//                     ? appTheme.primary
//                     : appTheme.primary.withOpacity(0.45),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(20),
//                   bottomRight: Radius.circular(20),
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   qrType,
//                   style: textTheme.bodyMedium!.copyWith(
//                     color: appTheme.white,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 10),
//         IconButton.filled(
//           onPressed: enabled ? onScanPressed : null,
//           icon: Icon(
//             Icons.qr_code_scanner_rounded,
//             color: appTheme.white,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _ManualItemQrEntryDialog extends StatefulWidget {
//   const _ManualItemQrEntryDialog({
//     required this.organizationId,
//     required this.orgId,
//   });
//
//   final String organizationId;
//   final int? orgId;
//
//   @override
//   State<_ManualItemQrEntryDialog> createState() =>
//       _ManualItemQrEntryDialogState();
// }
//
// class _ManualItemQrEntryDialogState extends State<_ManualItemQrEntryDialog> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   bool _isLoadingItem = false;
//   Object? _itemError;
//
//   bool _isLoadingLot = false;
//   Object? _lotError;
//
//   bool _isDuplicateAlertShowing = false;
//
//   List<_LocalStockItem> _itemList = [];
//   _LocalStockItem? _selectedItem;
//
//   /// Dropdown assertion fix:
//   /// Dropdown value will be unique String key, not _LocalStockItem object.
//   String? _selectedItemDropdownKey;
//
//   List<_LocalLotItem> _lotList = [];
//   _LocalLotItem? _selectedLot;
//
//   String _lotNumber = "";
//
//   @override
//   void initState() {
//     super.initState();
//
//     debugPrint("========== MANUAL ITEM QR DIALOG OPENED ==========");
//     debugPrint("organizationId: ${widget.organizationId}");
//     debugPrint("orgId: ${widget.orgId}");
//
//     if (widget.organizationId.isNotEmpty && widget.orgId != null) {
//       _loadOrgWiseStockItemList();
//     }
//   }
//
//   String _itemDropdownKey(int index) {
//     return "item_$index";
//   }
//
//   int _itemIndexFromDropdownKey(String? key) {
//     if (key == null || key.trim().isEmpty) return -1;
//
//     final text = key.trim();
//     if (!text.startsWith("item_")) return -1;
//
//     final indexText = text.replaceFirst("item_", "");
//     return int.tryParse(indexText) ?? -1;
//   }
//
//   String _itemDuplicateKey(_LocalStockItem item) {
//     return [
//       item.itemCode.trim().toLowerCase(),
//       item.itemName.trim().toLowerCase(),
//       item.inventoryItemId?.toString() ?? "",
//     ].join("|");
//   }
//
//   int _itemSameValueCount(_LocalStockItem item) {
//     final key = _itemDuplicateKey(item);
//     return _itemList.where((e) => _itemDuplicateKey(e) == key).length;
//   }
//
//   bool _hasItemDuplicateProblem(_LocalStockItem? item) {
//     if (item == null) return false;
//     return _itemSameValueCount(item) != 1;
//   }
//
//   String _duplicateItemMessage(_LocalStockItem item) {
//     final count = _itemSameValueCount(item);
//
//     if (count == 0) {
//       return "Selected item is not available in item list.\n\n"
//           "Please select item again.";
//     }
//
//     return "Duplicate item found.\n\n"
//         "This item exists $count times in the item list:\n\n"
//         "${item.label}\n\n"
//         "You can't proceed with duplicate item. Please contact admin or use unique item code/id.";
//   }
//
//   Future<void> _showDuplicateItemAlert(_LocalStockItem item) async {
//     if (!mounted) return;
//     if (_isDuplicateAlertShowing) return;
//
//     _isDuplicateAlertShowing = true;
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AlertDialog(
//         title: const Text("Duplicate Item Found"),
//         content: Text(_duplicateItemMessage(item)),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text("OK"),
//           ),
//         ],
//       ),
//     );
//
//     _isDuplicateAlertShowing = false;
//   }
//
//   Future<void> _showNormalAlert({
//     required String title,
//     required String message,
//   }) async {
//     if (!mounted) return;
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AlertDialog(
//         title: Text(title),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text("OK"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _clearItemAndLotSelection() {
//     _selectedItem = null;
//     _selectedItemDropdownKey = null;
//
//     _isLoadingLot = false;
//     _lotError = null;
//     _lotList = [];
//     _selectedLot = null;
//     _lotNumber = "";
//   }
//
//   Future<void> _loadOrgWiseStockItemList() async {
//     if (widget.orgId == null) return;
//
//     setState(() {
//       _isLoadingItem = true;
//       _itemError = null;
//       _itemList = [];
//       _selectedItem = null;
//       _selectedItemDropdownKey = null;
//
//       _isLoadingLot = false;
//       _lotError = null;
//       _lotList = [];
//       _selectedLot = null;
//       _lotNumber = "";
//     });
//
//     final uri = Uri.parse(
//       "https://ego.rflgroupbd.com:8077/ords/rpro/invtran/OrgWiseStock",
//     ).replace(
//       queryParameters: {
//         "orgId": widget.orgId.toString(),
//       },
//     );
//
//     debugPrint("========== LOCAL ORG WISE STOCK ITEM API START ==========");
//     debugPrint("METHOD: POST");
//     debugPrint("URL: $uri");
//     debugPrint("orgId: ${widget.orgId}");
//
//     try {
//       final request = http.Request("POST", uri);
//
//       request.headers.addAll({
//         "Accept": "application/json",
//       });
//
//       final streamedResponse = await request.send();
//       final body = await streamedResponse.stream.bytesToString();
//       final statusCode = streamedResponse.statusCode;
//
//       debugPrint("STATUS CODE: $statusCode");
//       debugPrint("RESPONSE BODY: $body");
//       debugPrint("========== LOCAL ORG WISE STOCK ITEM API END ==========");
//
//       if (body.trim().isEmpty) {
//         throw Exception("Empty response from server. Please check item API.");
//       }
//
//       if (_looksLikeHtml(body)) {
//         throw Exception(
//           "Server returned HTML error. HTTP $statusCode. Please check item API.",
//         );
//       }
//
//       final decoded = _safeJsonDecode(body);
//
//       if (statusCode < 200 || statusCode >= 300) {
//         throw Exception(_extractApiMessage(decoded, body));
//       }
//
//       if (decoded is Map<String, dynamic>) {
//         final apiStatusCode = int.tryParse(
//           decoded["status_code"]?.toString() ?? "",
//         );
//
//         if (apiStatusCode != null && apiStatusCode != 200) {
//           throw Exception(_extractApiMessage(decoded, body));
//         }
//       }
//
//       final list = _parseItemList(decoded);
//
//       debugPrint("LOCAL ITEM LIST LENGTH: ${list.length}");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingItem = false;
//         _itemError = null;
//         _itemList = list;
//         _selectedItem = null;
//         _selectedItemDropdownKey = null;
//       });
//     } catch (e) {
//       debugPrint("========== LOCAL ORG WISE STOCK ITEM API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingItem = false;
//         _itemError = e;
//         _itemList = [];
//         _selectedItem = null;
//         _selectedItemDropdownKey = null;
//
//         _isLoadingLot = false;
//         _lotError = null;
//         _lotList = [];
//         _selectedLot = null;
//         _lotNumber = "";
//       });
//     }
//   }
//
//   Future<void> _loadLotListByItem(_LocalStockItem item) async {
//     if (widget.orgId == null) return;
//
//     final inventoryItemId = item.inventoryItemId;
//
//     if (inventoryItemId == null) {
//       setState(() {
//         _isLoadingLot = false;
//         _lotError = Exception("Inventory Item ID not found for selected item.");
//         _lotList = [];
//         _selectedLot = null;
//         _lotNumber = "";
//       });
//       return;
//     }
//
//     setState(() {
//       _isLoadingLot = true;
//       _lotError = null;
//       _lotList = [];
//       _selectedLot = null;
//       _lotNumber = "";
//     });
//
//     final uri = Uri.parse(
//       "https://ego.rflgroupbd.com:8077/ords/rpro/invtran/OrgWiseStock",
//     ).replace(
//       queryParameters: {
//         "orgId": widget.orgId.toString(),
//         "P_INVENTORY_ITEM_ID": inventoryItemId.toString(),
//       },
//     );
//
//     debugPrint("========== LOCAL ORG WISE STOCK LOT API START ==========");
//     debugPrint("METHOD: PUT");
//     debugPrint("URL: $uri");
//     debugPrint("orgId: ${widget.orgId}");
//     debugPrint("P_INVENTORY_ITEM_ID: $inventoryItemId");
//     debugPrint("Selected itemCode: ${item.itemCode}");
//     debugPrint("Selected itemName: ${item.itemName}");
//
//     try {
//       final request = http.Request("PUT", uri);
//
//       request.headers.addAll({
//         "Accept": "application/json",
//       });
//
//       final streamedResponse = await request.send();
//       final body = await streamedResponse.stream.bytesToString();
//       final statusCode = streamedResponse.statusCode;
//
//       debugPrint("STATUS CODE: $statusCode");
//       debugPrint("RESPONSE BODY: $body");
//       debugPrint("========== LOCAL ORG WISE STOCK LOT API END ==========");
//
//       if (body.trim().isEmpty) {
//         throw Exception("Empty response from server. Please check lot API.");
//       }
//
//       if (_looksLikeHtml(body)) {
//         throw Exception(
//           "Server returned HTML error. HTTP $statusCode. Please check lot API.",
//         );
//       }
//
//       final decoded = _safeJsonDecode(body);
//
//       if (statusCode < 200 || statusCode >= 300) {
//         throw Exception(_extractApiMessage(decoded, body));
//       }
//
//       if (decoded is Map<String, dynamic>) {
//         final apiStatusCode = int.tryParse(
//           decoded["status_code"]?.toString() ?? "",
//         );
//
//         if (apiStatusCode != null && apiStatusCode != 200) {
//           throw Exception(_extractApiMessage(decoded, body));
//         }
//       }
//
//       final list = _parseLotList(decoded);
//
//       debugPrint("LOCAL LOT LIST LENGTH: ${list.length}");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingLot = false;
//         _lotError = null;
//         _lotList = list;
//       });
//     } catch (e) {
//       debugPrint("========== LOCAL ORG WISE STOCK LOT API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingLot = false;
//         _lotError = e;
//         _lotList = [];
//         _selectedLot = null;
//         _lotNumber = "";
//       });
//     }
//   }
//
//   dynamic _safeJsonDecode(String body) {
//     try {
//       return jsonDecode(body);
//     } catch (e) {
//       throw Exception("Invalid JSON response: $e");
//     }
//   }
//
//   bool _looksLikeHtml(String body) {
//     final text = body.trimLeft().toLowerCase();
//     return text.startsWith("<!doctype") ||
//         text.startsWith("<html") ||
//         text.startsWith("<head") ||
//         text.startsWith("<body");
//   }
//
//   String _extractApiMessage(dynamic decoded, String body) {
//     if (decoded is Map<String, dynamic>) {
//       return decoded["error_message"]?.toString() ??
//           decoded["message"]?.toString() ??
//           decoded["error"]?.toString() ??
//           "Failed to load data";
//     }
//
//     return body.length > 300 ? body.substring(0, 300) : body;
//   }
//
//   List<_LocalStockItem> _parseItemList(dynamic decoded) {
//     dynamic rawList;
//
//     if (decoded is List) {
//       rawList = decoded;
//     } else if (decoded is Map<String, dynamic>) {
//       rawList = decoded["item_stock"] ??
//           decoded["itemStock"] ??
//           decoded["item_stock_list"] ??
//           decoded["itemStockList"] ??
//           decoded["stock_list"] ??
//           decoded["Stock_List"] ??
//           decoded["ORG_WISE_STOCK"] ??
//           decoded["org_wise_stock"] ??
//           decoded["items"] ??
//           decoded["data"] ??
//           decoded["rows"] ??
//           decoded["result"];
//
//       rawList ??= _findFirstMapList(decoded);
//     }
//
//     if (rawList is! List) {
//       debugPrint("Item list key not found in response.");
//       debugPrint("Decoded response: $decoded");
//       return [];
//     }
//
//     final list = rawList
//         .whereType<Map>()
//         .map((e) => _LocalStockItem.fromJson(Map<String, dynamic>.from(e)))
//         .where((e) => e.itemCode.trim().isNotEmpty)
//         .toList();
//
//     list.sort(
//           (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
//     );
//
//     return list;
//   }
//
//   List<_LocalLotItem> _parseLotList(dynamic decoded) {
//     dynamic rawList;
//
//     if (decoded is List) {
//       rawList = decoded;
//     } else if (decoded is Map<String, dynamic>) {
//       rawList = decoded["lot_list"] ??
//           decoded["lotList"] ??
//           decoded["lots"] ??
//           decoded["LOTS"] ??
//           decoded["lot_stock"] ??
//           decoded["lotStock"] ??
//           decoded["item_stock"] ??
//           decoded["itemStock"] ??
//           decoded["item_stock_list"] ??
//           decoded["itemStockList"] ??
//           decoded["stock_list"] ??
//           decoded["Stock_List"] ??
//           decoded["ORG_WISE_STOCK"] ??
//           decoded["org_wise_stock"] ??
//           decoded["items"] ??
//           decoded["data"] ??
//           decoded["rows"] ??
//           decoded["result"];
//
//       rawList ??= _findFirstMapList(decoded);
//     }
//
//     if (rawList is! List) {
//       debugPrint("Lot list key not found in response.");
//       debugPrint("Decoded response: $decoded");
//       return [];
//     }
//
//     final list = rawList
//         .whereType<Map>()
//         .map((e) => _LocalLotItem.fromJson(Map<String, dynamic>.from(e)))
//         .where((e) => e.lotNumber.trim().isNotEmpty)
//         .toList();
//
//     double toDoubleQty(String value) {
//       final cleanValue = value
//           .trim()
//           .replaceAll(",", "")
//           .replaceAll(" ", "");
//
//       if (cleanValue.isEmpty) return 0.0;
//
//       return double.tryParse(cleanValue) ?? 0.0;
//     }
//
//     String fmtQty(double value) {
//       if ((value - value.roundToDouble()).abs() < 0.000001) {
//         return value.round().toString();
//       }
//
//       return value
//           .toStringAsFixed(4)
//           .replaceFirst(RegExp(r'\.?0+$'), '');
//     }
//
//     final groupedMap = <String, _LocalLotItem>{};
//
//     for (final lot in list) {
//       final lotNo = lot.lotNumber.trim();
//       if (lotNo.isEmpty) continue;
//
//       final lotKey = lotNo.toUpperCase();
//       final oldLot = groupedMap[lotKey];
//
//       if (oldLot == null) {
//         final qty = toDoubleQty(lot.quantity);
//
//         final rawData = Map<String, dynamic>.from(lot.rawData);
//         rawData["qty"] = fmtQty(qty);
//         rawData["QTY"] = fmtQty(qty);
//         rawData["quantity"] = fmtQty(qty);
//         rawData["QUANTITY"] = fmtQty(qty);
//
//         groupedMap[lotKey] = _LocalLotItem(
//           rawData: rawData,
//           lotNumber: lotNo,
//           quantity: fmtQty(qty),
//         );
//       } else {
//         final oldQty = toDoubleQty(oldLot.quantity);
//         final newQty = toDoubleQty(lot.quantity);
//         final totalQty = oldQty + newQty;
//
//         final mergedRawData = Map<String, dynamic>.from(oldLot.rawData);
//         mergedRawData["qty"] = fmtQty(totalQty);
//         mergedRawData["QTY"] = fmtQty(totalQty);
//         mergedRawData["quantity"] = fmtQty(totalQty);
//         mergedRawData["QUANTITY"] = fmtQty(totalQty);
//
//         groupedMap[lotKey] = _LocalLotItem(
//           rawData: mergedRawData,
//           lotNumber: oldLot.lotNumber,
//           quantity: fmtQty(totalQty),
//         );
//       }
//     }
//
//     final uniqueList = groupedMap.values.toList();
//
//     uniqueList.sort(
//           (a, b) => a.lotNumber.toLowerCase().compareTo(
//         b.lotNumber.toLowerCase(),
//       ),
//     );
//
//     debugPrint("GROUPED LOT LIST LENGTH: ${uniqueList.length}");
//     for (final lot in uniqueList) {
//       debugPrint("LOT => ${lot.lotNumber}, TOTAL QTY => ${lot.quantity}");
//     }
//
//     return uniqueList;
//   }
//
//   dynamic _findFirstMapList(dynamic value) {
//     if (value is List && value.isNotEmpty && value.first is Map) {
//       return value;
//     }
//
//     if (value is Map) {
//       for (final entry in value.entries) {
//         final found = _findFirstMapList(entry.value);
//         if (found is List) return found;
//       }
//     }
//
//     return null;
//   }
//
//   Widget _buildErrorDialog(String message) {
//     return AlertDialog(
//       title: const Text("Manual Item QR Entry"),
//       content: Text(
//         message,
//         style: const TextStyle(
//           color: Colors.red,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text("Close"),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (widget.organizationId.isEmpty || widget.orgId == null) {
//       return _buildErrorDialog(
//         "From Organization ID not found. Please select From Organization first.",
//       );
//     }
//
//     return AlertDialog(
//       title: const Text("Manual Item QR Entry"),
//       content: Form(
//         key: _formKey,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _buildItemDropdownSection(),
//               const SizedBox(height: 12),
//               _buildLotDropdownSection(),
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text("Cancel"),
//         ),
//         ElevatedButton(
//           onPressed: (_isLoadingItem || _isLoadingLot)
//               ? null
//               : () async {
//             final selectedItem = _selectedItem;
//
//             if (selectedItem != null &&
//                 _hasItemDuplicateProblem(selectedItem)) {
//               await _showDuplicateItemAlert(selectedItem);
//               return;
//             }
//
//             final isValid = _formKey.currentState?.validate() ?? false;
//             if (!isValid) return;
//
//             _formKey.currentState?.save();
//
//             final selectedLot = _selectedLot;
//
//             if (selectedItem == null || selectedLot == null) {
//               await _showNormalAlert(
//                 title: "Required",
//                 message: "Please select item and lot number.",
//               );
//               return;
//             }
//
//             if (_hasItemDuplicateProblem(selectedItem)) {
//               await _showDuplicateItemAlert(selectedItem);
//               return;
//             }
//
//             Navigator.pop(
//               context,
//               ManualItemQrEntryData(
//                 organizationId: widget.organizationId,
//                 itemCode: selectedItem.itemCode,
//                 itemName: selectedItem.itemName,
//                 lotNumber: selectedLot.lotNumber,
//               ),
//             );
//           },
//           child: const Text(
//             "Submit",
//             style: TextStyle(color: Colors.white),
//           ),
//         ),
//       ],
//     );
//   }
//
//
//   final TextEditingController _itemSearchController = TextEditingController();
//   String _itemSearchText = "";
//
//
//   @override
//   void dispose() {
//     _itemSearchController.dispose();
//     super.dispose();
//   }
//
//
//
//   Future<String?> _openItemSelectionDialog() async {
//     String searchText = "";
//
//     return showDialog<String>(
//       context: context,
//       barrierDismissible: true,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             final filteredIndexes = <int>[];
//
//             for (int i = 0; i < _itemList.length; i++) {
//               final item = _itemList[i];
//
//               final searchableText = [
//                 item.itemCode,
//                 item.itemName,
//                 item.inventoryItemId?.toString() ?? "",
//                 item.label,
//               ].join(" ").toLowerCase();
//
//               if (searchText.trim().isEmpty ||
//                   searchableText.contains(searchText.trim().toLowerCase())) {
//                 filteredIndexes.add(i);
//               }
//             }
//
//             return AlertDialog(
//               title: const Text("Select Item"),
//               content: SizedBox(
//                 width: double.maxFinite,
//                 height: 420,
//                 child: Column(
//                   children: [
//                     TextField(
//                       autofocus: true,
//                       textInputAction: TextInputAction.search,
//                       decoration: const InputDecoration(
//                         labelText: "Search Item",
//                         hintText: "Search by item code or item name",
//                         border: OutlineInputBorder(),
//                         isDense: true,
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                       onChanged: (value) {
//                         setDialogState(() {
//                           searchText = value;
//                         });
//                       },
//                     ),
//
//                     const SizedBox(height: 10),
//
//                     Align(
//                       alignment: Alignment.centerLeft,
//                       child: Text(
//                         "Showing ${filteredIndexes.length} of ${_itemList.length} items",
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey.shade700,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 8),
//
//                     Expanded(
//                       child: filteredIndexes.isEmpty
//                           ? const Center(
//                         child: Text(
//                           "No matching item found",
//                           style: TextStyle(color: Colors.red),
//                         ),
//                       )
//                           : ListView.builder(
//                         itemCount: filteredIndexes.length,
//                         itemBuilder: (context, listIndex) {
//                           final itemIndex = filteredIndexes[listIndex];
//                           final item = _itemList[itemIndex];
//                           final key = _itemDropdownKey(itemIndex);
//                           final bool isSelected =
//                               key == _selectedItemDropdownKey;
//                           final bool isDuplicate =
//                               _itemSameValueCount(item) > 1;
//
//                           return ListTile(
//                             dense: true,
//                             selected: isSelected,
//                             contentPadding: EdgeInsets.zero,
//                             title: Text(
//                               item.label,
//                               maxLines: 2,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(fontSize: 13),
//                             ),
//                             trailing: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 if (isDuplicate)
//                                   const Icon(
//                                     Icons.warning_amber_rounded,
//                                     size: 18,
//                                     color: Colors.orange,
//                                   ),
//                                 if (isSelected) ...[
//                                   const SizedBox(width: 6),
//                                   const Icon(
//                                     Icons.check_circle,
//                                     size: 18,
//                                     color: Colors.green,
//                                   ),
//                                 ],
//                               ],
//                             ),
//                             onTap: () {
//                               Navigator.pop(dialogContext, key);
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext),
//                   child: const Text("Close"),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _handleItemSelection(String value) async {
//     final index = _itemIndexFromDropdownKey(value);
//
//     if (index < 0 || index >= _itemList.length) {
//       setState(() {
//         _clearItemAndLotSelection();
//       });
//
//       await _showNormalAlert(
//         title: "Item Error",
//         message: "Selected item not found. Please reload item list.",
//       );
//       return;
//     }
//
//     final selected = _itemList[index];
//
//     if (_hasItemDuplicateProblem(selected)) {
//       setState(() {
//         _clearItemAndLotSelection();
//       });
//
//       await _showDuplicateItemAlert(selected);
//       return;
//     }
//
//     setState(() {
//       _selectedItemDropdownKey = value;
//       _selectedItem = selected;
//
//       _isLoadingLot = false;
//       _lotError = null;
//       _lotList = [];
//       _selectedLot = null;
//       _lotNumber = "";
//     });
//
//     debugPrint("========== LOCAL ITEM SELECTED ==========");
//     debugPrint("itemCode: ${selected.itemCode}");
//     debugPrint("itemName: ${selected.itemName}");
//     debugPrint("inventoryItemId: ${selected.inventoryItemId}");
//     debugPrint("rawData: ${selected.rawData}");
//
//     await _loadLotListByItem(selected);
//   }
//
//
//
//
//   Widget _buildItemDropdownSection() {
//     if (_isLoadingItem) {
//       return const Padding(
//         padding: EdgeInsets.symmetric(vertical: 12),
//         child: Row(
//           children: [
//             SizedBox(
//               height: 22,
//               width: 22,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: Text("Loading item list..."),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_itemError != null) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             _itemError.toString(),
//             style: const TextStyle(
//               color: Colors.red,
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 8),
//           OutlinedButton.icon(
//             onPressed: _loadOrgWiseStockItemList,
//             icon: const Icon(Icons.refresh),
//             label: const Text("Retry"),
//           ),
//         ],
//       );
//     }
//
//     if (_itemList.isEmpty) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "No item found for this organization",
//             style: TextStyle(color: Colors.red),
//           ),
//           const SizedBox(height: 8),
//           OutlinedButton.icon(
//             onPressed: _loadOrgWiseStockItemList,
//             icon: const Icon(Icons.refresh),
//             label: const Text("Reload"),
//           ),
//         ],
//       );
//     }
//
//     final selectedKey = _selectedItemDropdownKey;
//     final selectedIndex = _itemIndexFromDropdownKey(selectedKey);
//
//     final bool safeKeyAvailable =
//         selectedKey != null && selectedIndex >= 0 && selectedIndex < _itemList.length;
//
//     final String? safeValue = safeKeyAvailable ? selectedKey : null;
//
//     if (selectedKey != null && !safeKeyAvailable) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (!mounted) return;
//         setState(() {
//           _clearItemAndLotSelection();
//         });
//       });
//     }
//
//     return FormField<String>(
//       initialValue: safeValue,
//       validator: (_) {
//         final value = _selectedItemDropdownKey;
//
//         if (value == null || value.trim().isEmpty) {
//           return "Item is required";
//         }
//
//         final index = _itemIndexFromDropdownKey(value);
//
//         if (index < 0 || index >= _itemList.length) {
//           return "Selected item not found";
//         }
//
//         final item = _itemList[index];
//
//         if (item.itemCode.trim().isEmpty) {
//           return "Item code not found";
//         }
//
//         if (item.inventoryItemId == null) {
//           return "Inventory Item ID not found";
//         }
//
//         if (_hasItemDuplicateProblem(item)) {
//           return "Duplicate item found. Can't proceed.";
//         }
//
//         return null;
//       },
//       builder: (field) {
//         final selectedItem = _selectedItem;
//
//         return InkWell(
//           onTap: () async {
//             final selectedValue = await _openItemSelectionDialog();
//
//             if (selectedValue == null) return;
//
//             field.didChange(selectedValue);
//             await _handleItemSelection(selectedValue);
//           },
//           borderRadius: BorderRadius.circular(4),
//           child: InputDecorator(
//             decoration: InputDecoration(
//               labelText: "Item",
//               hintText: "Tap to select item",
//               border: const OutlineInputBorder(),
//               isDense: true,
//               errorText: field.errorText,
//               suffixIcon: const Icon(Icons.arrow_drop_down),
//             ),
//             child: Text(
//               selectedItem?.label ?? "Select item",
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(
//                 color: selectedItem == null ? Colors.grey.shade700 : Colors.black,
//                 fontSize: 14,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//
//
//
//
//
//
//
//   Widget _buildLotDropdownSection() {
//     if (_selectedItem == null) {
//       return DropdownButtonFormField<_LocalLotItem>(
//         value: null,
//         isExpanded: true,
//         decoration: const InputDecoration(
//           labelText: "Lot Number",
//           hintText: "Select item first",
//           border: OutlineInputBorder(),
//           isDense: true,
//         ),
//         items: const [],
//         validator: (_) {
//           return "Select item first";
//         },
//         onChanged: null,
//       );
//     }
//
//     if (_isLoadingLot) {
//       return const Padding(
//         padding: EdgeInsets.symmetric(vertical: 12),
//         child: Row(
//           children: [
//             SizedBox(
//               height: 22,
//               width: 22,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: Text("Loading lot list..."),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_lotError != null) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             _lotError.toString(),
//             style: const TextStyle(
//               color: Colors.red,
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 8),
//           OutlinedButton.icon(
//             onPressed: () {
//               final item = _selectedItem;
//               if (item != null) {
//                 _loadLotListByItem(item);
//               }
//             },
//             icon: const Icon(Icons.refresh),
//             label: const Text("Retry Lot"),
//           ),
//         ],
//       );
//     }
//
//     if (_lotList.isEmpty) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "No lot found for this item",
//             style: TextStyle(color: Colors.red),
//           ),
//           const SizedBox(height: 8),
//           OutlinedButton.icon(
//             onPressed: () {
//               final item = _selectedItem;
//               if (item != null) {
//                 _loadLotListByItem(item);
//               }
//             },
//             icon: const Icon(Icons.refresh),
//             label: const Text("Reload Lot"),
//           ),
//         ],
//       );
//     }
//
//     final bool selectedLotStillAvailable =
//         _selectedLot == null || _lotList.any((lot) => identical(lot, _selectedLot));
//
//     final _LocalLotItem? safeSelectedLot =
//     selectedLotStillAvailable ? _selectedLot : null;
//
//     if (_selectedLot != null && !selectedLotStillAvailable) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (!mounted) return;
//         setState(() {
//           _selectedLot = null;
//           _lotNumber = "";
//         });
//       });
//     }
//
//     return DropdownButtonFormField<_LocalLotItem>(
//       value: safeSelectedLot,
//       isExpanded: true,
//       decoration: const InputDecoration(
//         labelText: "Lot Number",
//         hintText: "Select lot number",
//         border: OutlineInputBorder(),
//         isDense: true,
//       ),
//       items: _lotList.map((lot) {
//         return DropdownMenuItem<_LocalLotItem>(
//           value: lot,
//           child: Text(
//             lot.label,
//             overflow: TextOverflow.ellipsis,
//           ),
//         );
//       }).toList(),
//       validator: (value) {
//         if (value == null) {
//           return "Lot Number is required";
//         }
//
//         if (value.lotNumber.trim().isEmpty) {
//           return "Lot Number not found";
//         }
//
//         return null;
//       },
//       onChanged: (value) {
//         setState(() {
//           _selectedLot = value;
//           _lotNumber = value?.lotNumber ?? "";
//         });
//
//         if (value != null) {
//           debugPrint("========== LOCAL LOT SELECTED ==========");
//           debugPrint("lotNumber: ${value.lotNumber}");
//           debugPrint("quantity: ${value.quantity}");
//           debugPrint("rawData: ${value.rawData}");
//         }
//       },
//       onSaved: (value) {
//         _lotNumber = value?.lotNumber ?? "";
//       },
//     );
//   }
// }
//
// class _LocalStockItem {
//   final Map<String, dynamic> rawData;
//   final String itemCode;
//   final String itemName;
//   final int? inventoryItemId;
//
//   const _LocalStockItem({
//     required this.rawData,
//     required this.itemCode,
//     required this.itemName,
//     required this.inventoryItemId,
//   });
//
//   factory _LocalStockItem.fromJson(Map<String, dynamic> json) {
//     final itemCode = _readValue(json, [
//       "itemCode",
//       "ITEM_CODE",
//       "item_code",
//       "segment1",
//       "SEGMENT1",
//       "item",
//       "ITEM",
//       "ITEM_NUMBER",
//       "item_number",
//     ]);
//
//     final itemName = _readValue(json, [
//       "itemName",
//       "ITEM_NAME",
//       "item_name",
//       "itemDescription",
//       "ITEM_DESCRIPTION",
//       "item_description",
//       "description",
//       "DESCRIPTION",
//       "ITEM_DESC",
//       "item_desc",
//     ]);
//
//     final inventoryItemIdText = _readValue(json, [
//       "inventoryItemId",
//       "INVENTORY_ITEM_ID",
//       "inventory_item_id",
//       "itemId",
//       "ITEM_ID",
//       "item_id",
//       "P_INVENTORY_ITEM_ID",
//       "p_inventory_item_id",
//     ]);
//
//     return _LocalStockItem(
//       rawData: json,
//       itemCode: itemCode,
//       itemName: itemName,
//       inventoryItemId: int.tryParse(inventoryItemIdText),
//     );
//   }
//
//   String get label {
//     if (itemCode.isNotEmpty && itemName.isNotEmpty) {
//       return "$itemCode - $itemName";
//     }
//
//     if (itemCode.isNotEmpty) return itemCode;
//     if (itemName.isNotEmpty) return itemName;
//
//     return rawData.toString();
//   }
//
//   static String _readValue(Map<String, dynamic> json, List<String> keys) {
//     final normalizedMap = <String, dynamic>{};
//
//     for (final entry in json.entries) {
//       normalizedMap[_normalizeKey(entry.key)] = entry.value;
//     }
//
//     for (final key in keys) {
//       final value = normalizedMap[_normalizeKey(key)];
//
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString().trim();
//       }
//     }
//
//     return "";
//   }
//
//   static String _normalizeKey(String key) {
//     return key.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");
//   }
//
//   @override
//   String toString() => label;
// }
//
// class _LocalLotItem {
//   final Map<String, dynamic> rawData;
//   final String lotNumber;
//   final String quantity;
//
//   const _LocalLotItem({
//     required this.rawData,
//     required this.lotNumber,
//     required this.quantity,
//   });
//
//   factory _LocalLotItem.fromJson(Map<String, dynamic> json) {
//     debugPrint("========== LOT RAW JSON ==========");
//     debugPrint(json.toString());
//
//     final lotNumber = _readValue(json, [
//       "lotNumber",
//       "LOT_NUMBER",
//       "lot_number",
//       "Lot_Number",
//       "Lot_number",
//       "Lor_Number",
//       "LOR_NUMBER",
//       "lor_number",
//       "lotNo",
//       "LOT_NO",
//       "lot_no",
//       "lot",
//       "LOT",
//       "batchNo",
//       "BATCH_NO",
//       "batch_no",
//       "batch",
//       "BATCH",
//     ]);
//
//     final quantity = _readValue(json, [
//       "quantity",
//       "QUANTITY",
//       "qty",
//       "QTY",
//       "Qty",
//       "onhandQty",
//       "ONHAND_QTY",
//       "onhand_qty",
//       "availableQty",
//       "AVAILABLE_QTY",
//       "available_qty",
//       "primaryQuantity",
//       "PRIMARY_QUANTITY",
//       "primary_quantity",
//     ]);
//
//     debugPrint("Parsed lotNumber: $lotNumber");
//     debugPrint("Parsed quantity: $quantity");
//
//     return _LocalLotItem(
//       rawData: json,
//       lotNumber: lotNumber,
//       quantity: quantity,
//     );
//   }
//
//   String get label {
//     if (quantity.trim().isNotEmpty) {
//       return "$lotNumber - Qty: $quantity";
//     }
//
//     return lotNumber;
//   }
//
//   static String _readValue(Map<String, dynamic> json, List<String> keys) {
//     final normalizedMap = <String, dynamic>{};
//
//     for (final entry in json.entries) {
//       normalizedMap[_normalizeKey(entry.key)] = entry.value;
//     }
//
//     for (final key in keys) {
//       final value = normalizedMap[_normalizeKey(key)];
//
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString().trim();
//       }
//     }
//
//     return "";
//   }
//
//   static String _normalizeKey(String key) {
//     return key.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");
//   }
//
//   @override
//   String toString() => label;
// }





import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class ManualItemQrEntryData {
  final String organizationId;
  final String itemCode;
  final String itemName;
  final String lotNumber;

  const ManualItemQrEntryData({
    required this.organizationId,
    required this.itemCode,
    required this.itemName,
    required this.lotNumber,
  });

  String get rawQrData {
    final org = organizationId.trim();
    final item = itemCode.trim();
    final name = itemName.trim();
    final lot = lotNumber.trim();

    return """
$item-$name
organization_id: $org
organizationId: $org
ORGANIZATION_ID: $org

item_code: $item
itemCode: $item
ITEM_CODE: $item

item_name: $name
itemName: $name
ITEM_NAME: $name
Item_Name: $name

lot: $lot
Lot: $lot
lot_no: $lot
Lot_No: $lot
LOT_NO: $lot
lot_number: $lot
Lot_Number: $lot
LOT_NUMBER: $lot
Lor_Number: $lot
LOR_NUMBER: $lot
""";
  }
}

class IndependentItemQrWidget extends StatelessWidget {
  const IndependentItemQrWidget({
    super.key,
    required this.qrType,
    required this.onManualSubmit,
    required this.onScanPressed,
    this.defaultOrganizationId,
    this.enabled = true,
  });

  final String qrType;
  final String? defaultOrganizationId;
  final bool enabled;
  final Future<void> Function(ManualItemQrEntryData data) onManualSubmit;
  final Future<void> Function()? onScanPressed;

  Future<void> _openManualEntryDialog(BuildContext context) async {
    debugPrint("========== MANUAL ITEM QR TAP ==========");
    debugPrint("enabled: $enabled");
    debugPrint("defaultOrganizationId: $defaultOrganizationId");

    if (!enabled) return;

    final String organizationId = defaultOrganizationId?.trim() ?? "";
    final int? orgId = int.tryParse(organizationId);

    final result = await showDialog<ManualItemQrEntryData>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _ManualItemQrEntryDialog(
          organizationId: organizationId,
          orgId: orgId,
        );
      },
    );

    if (result == null) {
      debugPrint("Manual Item QR Dialog cancelled");
      return;
    }

    debugPrint("========== MANUAL ITEM QR SUBMITTED ==========");
    debugPrint(result.rawQrData);

    await onManualSubmit(result);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: enabled ? () => _openManualEntryDialog(context) : null,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: enabled
                    ? appTheme.primary
                    : appTheme.primary.withOpacity(0.45),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Center(
                child: Text(
                  qrType,
                  style: textTheme.bodyMedium!.copyWith(
                    color: appTheme.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filled(
          onPressed: enabled ? onScanPressed : null,
          icon: Icon(
            Icons.qr_code_scanner_rounded,
            color: appTheme.white,
          ),
        ),
      ],
    );
  }
}

class _ManualItemQrEntryDialog extends StatefulWidget {
  const _ManualItemQrEntryDialog({
    required this.organizationId,
    required this.orgId,
  });

  final String organizationId;
  final int? orgId;

  @override
  State<_ManualItemQrEntryDialog> createState() =>
      _ManualItemQrEntryDialogState();
}

class _ManualItemQrEntryDialogState extends State<_ManualItemQrEntryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    debugPrint("🌐 BASE URL => $_baseUrl");
    debugPrint("🌐 REQUEST URI => $uri");

    if (query == null) return uri;

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  bool _isLoadingItem = false;
  Object? _itemError;

  bool _isLoadingLot = false;
  Object? _lotError;

  bool _isDuplicateAlertShowing = false;

  List<_LocalStockItem> _itemList = [];
  _LocalStockItem? _selectedItem;

  /// Dropdown assertion fix:
  /// Dropdown value will be unique String key, not _LocalStockItem object.
  String? _selectedItemDropdownKey;

  List<_LocalLotItem> _lotList = [];
  _LocalLotItem? _selectedLot;

  String _lotNumber = "";

  @override
  void initState() {
    super.initState();

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
    debugPrint("✅ FINAL BASE URL FROM CONFIG => $_baseUrl");

    debugPrint("========== MANUAL ITEM QR DIALOG OPENED ==========");
    debugPrint("organizationId: ${widget.organizationId}");
    debugPrint("orgId: ${widget.orgId}");

    if (widget.organizationId.isNotEmpty && widget.orgId != null) {
      _loadOrgWiseStockItemList();
    }
  }

  String _itemDropdownKey(int index) {
    return "item_$index";
  }

  int _itemIndexFromDropdownKey(String? key) {
    if (key == null || key.trim().isEmpty) return -1;

    final text = key.trim();
    if (!text.startsWith("item_")) return -1;

    final indexText = text.replaceFirst("item_", "");
    return int.tryParse(indexText) ?? -1;
  }

  String _itemDuplicateKey(_LocalStockItem item) {
    return [
      item.itemCode.trim().toLowerCase(),
      item.itemName.trim().toLowerCase(),
      item.inventoryItemId?.toString() ?? "",
    ].join("|");
  }

  int _itemSameValueCount(_LocalStockItem item) {
    final key = _itemDuplicateKey(item);
    return _itemList.where((e) => _itemDuplicateKey(e) == key).length;
  }

  bool _hasItemDuplicateProblem(_LocalStockItem? item) {
    if (item == null) return false;
    return _itemSameValueCount(item) != 1;
  }

  String _duplicateItemMessage(_LocalStockItem item) {
    final count = _itemSameValueCount(item);

    if (count == 0) {
      return "Selected item is not available in item list.\n\n"
          "Please select item again.";
    }

    return "Duplicate item found.\n\n"
        "This item exists $count times in the item list:\n\n"
        "${item.label}\n\n"
        "You can't proceed with duplicate item. Please contact admin or use unique item code/id.";
  }

  Future<void> _showDuplicateItemAlert(_LocalStockItem item) async {
    if (!mounted) return;
    if (_isDuplicateAlertShowing) return;

    _isDuplicateAlertShowing = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("Duplicate Item Found"),
        content: Text(_duplicateItemMessage(item)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );

    _isDuplicateAlertShowing = false;
  }

  Future<void> _showNormalAlert({
    required String title,
    required String message,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _clearItemAndLotSelection() {
    _selectedItem = null;
    _selectedItemDropdownKey = null;

    _isLoadingLot = false;
    _lotError = null;
    _lotList = [];
    _selectedLot = null;
    _lotNumber = "";
  }

  Future<void> _loadOrgWiseStockItemList() async {
    if (widget.orgId == null) return;

    setState(() {
      _isLoadingItem = true;
      _itemError = null;
      _itemList = [];
      _selectedItem = null;
      _selectedItemDropdownKey = null;

      _isLoadingLot = false;
      _lotError = null;
      _lotList = [];
      _selectedLot = null;
      _lotNumber = "";
    });

    final uri = _u(
      '/ords/rpro/invtran/OrgWiseStock',
      query: {
        'orgId': widget.orgId.toString(),
      },
    );

    debugPrint("========== LOCAL ORG WISE STOCK ITEM API START ==========");
    debugPrint("METHOD: POST");
    debugPrint("URL: $uri");
    debugPrint("orgId: ${widget.orgId}");

    try {
      final request = http.Request("POST", uri);

      request.headers.addAll({
        "Accept": "application/json",
      });

      final streamedResponse = await request.send();
      final body = await streamedResponse.stream.bytesToString();
      final statusCode = streamedResponse.statusCode;

      debugPrint("STATUS CODE: $statusCode");
      debugPrint("RESPONSE BODY: $body");
      debugPrint("========== LOCAL ORG WISE STOCK ITEM API END ==========");

      if (body.trim().isEmpty) {
        throw Exception("Empty response from server. Please check item API.");
      }

      if (_looksLikeHtml(body)) {
        throw Exception(
          "Server returned HTML error. HTTP $statusCode. Please check item API.",
        );
      }

      final decoded = _safeJsonDecode(body);

      if (statusCode < 200 || statusCode >= 300) {
        throw Exception(_extractApiMessage(decoded, body));
      }

      if (decoded is Map<String, dynamic>) {
        final apiStatusCode = int.tryParse(
          decoded["status_code"]?.toString() ?? "",
        );

        if (apiStatusCode != null && apiStatusCode != 200) {
          throw Exception(_extractApiMessage(decoded, body));
        }
      }

      final list = _parseItemList(decoded);

      debugPrint("LOCAL ITEM LIST LENGTH: ${list.length}");

      if (!mounted) return;

      setState(() {
        _isLoadingItem = false;
        _itemError = null;
        _itemList = list;
        _selectedItem = null;
        _selectedItemDropdownKey = null;
      });
    } catch (e) {
      debugPrint("========== LOCAL ORG WISE STOCK ITEM API ERROR ==========");
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        _isLoadingItem = false;
        _itemError = e;
        _itemList = [];
        _selectedItem = null;
        _selectedItemDropdownKey = null;

        _isLoadingLot = false;
        _lotError = null;
        _lotList = [];
        _selectedLot = null;
        _lotNumber = "";
      });
    }
  }

  Future<void> _loadLotListByItem(_LocalStockItem item) async {
    if (widget.orgId == null) return;

    final inventoryItemId = item.inventoryItemId;

    if (inventoryItemId == null) {
      setState(() {
        _isLoadingLot = false;
        _lotError = Exception("Inventory Item ID not found for selected item.");
        _lotList = [];
        _selectedLot = null;
        _lotNumber = "";
      });
      return;
    }

    setState(() {
      _isLoadingLot = true;
      _lotError = null;
      _lotList = [];
      _selectedLot = null;
      _lotNumber = "";
    });

    final uri = _u(
      '/ords/rpro/invtran/OrgWiseStock',
      query: {
        'orgId': widget.orgId.toString(),
        'P_INVENTORY_ITEM_ID': inventoryItemId.toString(),
      },
    );

    debugPrint("========== LOCAL ORG WISE STOCK LOT API START ==========");
    debugPrint("METHOD: PUT");
    debugPrint("URL: $uri");
    debugPrint("orgId: ${widget.orgId}");
    debugPrint("P_INVENTORY_ITEM_ID: $inventoryItemId");
    debugPrint("Selected itemCode: ${item.itemCode}");
    debugPrint("Selected itemName: ${item.itemName}");

    try {
      final request = http.Request("PUT", uri);

      request.headers.addAll({
        "Accept": "application/json",
      });

      final streamedResponse = await request.send();
      final body = await streamedResponse.stream.bytesToString();
      final statusCode = streamedResponse.statusCode;

      debugPrint("STATUS CODE: $statusCode");
      debugPrint("RESPONSE BODY: $body");
      debugPrint("========== LOCAL ORG WISE STOCK LOT API END ==========");

      if (body.trim().isEmpty) {
        throw Exception("Empty response from server. Please check lot API.");
      }

      if (_looksLikeHtml(body)) {
        throw Exception(
          "Server returned HTML error. HTTP $statusCode. Please check lot API.",
        );
      }

      final decoded = _safeJsonDecode(body);

      if (statusCode < 200 || statusCode >= 300) {
        throw Exception(_extractApiMessage(decoded, body));
      }

      if (decoded is Map<String, dynamic>) {
        final apiStatusCode = int.tryParse(
          decoded["status_code"]?.toString() ?? "",
        );

        if (apiStatusCode != null && apiStatusCode != 200) {
          throw Exception(_extractApiMessage(decoded, body));
        }
      }

      final list = _parseLotList(decoded);

      debugPrint("LOCAL LOT LIST LENGTH: ${list.length}");

      if (!mounted) return;

      setState(() {
        _isLoadingLot = false;
        _lotError = null;
        _lotList = list;
      });
    } catch (e) {
      debugPrint("========== LOCAL ORG WISE STOCK LOT API ERROR ==========");
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        _isLoadingLot = false;
        _lotError = e;
        _lotList = [];
        _selectedLot = null;
        _lotNumber = "";
      });
    }
  }

  dynamic _safeJsonDecode(String body) {
    try {
      return jsonDecode(body);
    } catch (e) {
      throw Exception("Invalid JSON response: $e");
    }
  }

  bool _looksLikeHtml(String body) {
    final text = body.trimLeft().toLowerCase();
    return text.startsWith("<!doctype") ||
        text.startsWith("<html") ||
        text.startsWith("<head") ||
        text.startsWith("<body");
  }

  String _extractApiMessage(dynamic decoded, String body) {
    if (decoded is Map<String, dynamic>) {
      return decoded["error_message"]?.toString() ??
          decoded["message"]?.toString() ??
          decoded["error"]?.toString() ??
          "Failed to load data";
    }

    return body.length > 300 ? body.substring(0, 300) : body;
  }

  List<_LocalStockItem> _parseItemList(dynamic decoded) {
    dynamic rawList;

    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      rawList = decoded["item_stock"] ??
          decoded["itemStock"] ??
          decoded["item_stock_list"] ??
          decoded["itemStockList"] ??
          decoded["stock_list"] ??
          decoded["Stock_List"] ??
          decoded["ORG_WISE_STOCK"] ??
          decoded["org_wise_stock"] ??
          decoded["items"] ??
          decoded["data"] ??
          decoded["rows"] ??
          decoded["result"];

      rawList ??= _findFirstMapList(decoded);
    }

    if (rawList is! List) {
      debugPrint("Item list key not found in response.");
      debugPrint("Decoded response: $decoded");
      return [];
    }

    final list = rawList
        .whereType<Map>()
        .map((e) => _LocalStockItem.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.itemCode.trim().isNotEmpty)
        .toList();

    list.sort(
          (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()),
    );

    return list;
  }

  List<_LocalLotItem> _parseLotList(dynamic decoded) {
    dynamic rawList;

    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      rawList = decoded["lot_list"] ??
          decoded["lotList"] ??
          decoded["lots"] ??
          decoded["LOTS"] ??
          decoded["lot_stock"] ??
          decoded["lotStock"] ??
          decoded["item_stock"] ??
          decoded["itemStock"] ??
          decoded["item_stock_list"] ??
          decoded["itemStockList"] ??
          decoded["stock_list"] ??
          decoded["Stock_List"] ??
          decoded["ORG_WISE_STOCK"] ??
          decoded["org_wise_stock"] ??
          decoded["items"] ??
          decoded["data"] ??
          decoded["rows"] ??
          decoded["result"];

      rawList ??= _findFirstMapList(decoded);
    }

    if (rawList is! List) {
      debugPrint("Lot list key not found in response.");
      debugPrint("Decoded response: $decoded");
      return [];
    }

    final list = rawList
        .whereType<Map>()
        .map((e) => _LocalLotItem.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.lotNumber.trim().isNotEmpty)
        .toList();

    double toDoubleQty(String value) {
      final cleanValue = value
          .trim()
          .replaceAll(",", "")
          .replaceAll(" ", "");

      if (cleanValue.isEmpty) return 0.0;

      return double.tryParse(cleanValue) ?? 0.0;
    }

    String fmtQty(double value) {
      if ((value - value.roundToDouble()).abs() < 0.000001) {
        return value.round().toString();
      }

      return value
          .toStringAsFixed(4)
          .replaceFirst(RegExp(r'\.?0+$'), '');
    }

    final groupedMap = <String, _LocalLotItem>{};

    for (final lot in list) {
      final lotNo = lot.lotNumber.trim();
      if (lotNo.isEmpty) continue;

      final lotKey = lotNo.toUpperCase();
      final oldLot = groupedMap[lotKey];

      if (oldLot == null) {
        final qty = toDoubleQty(lot.quantity);

        final rawData = Map<String, dynamic>.from(lot.rawData);
        rawData["qty"] = fmtQty(qty);
        rawData["QTY"] = fmtQty(qty);
        rawData["quantity"] = fmtQty(qty);
        rawData["QUANTITY"] = fmtQty(qty);

        groupedMap[lotKey] = _LocalLotItem(
          rawData: rawData,
          lotNumber: lotNo,
          quantity: fmtQty(qty),
        );
      } else {
        final oldQty = toDoubleQty(oldLot.quantity);
        final newQty = toDoubleQty(lot.quantity);
        final totalQty = oldQty + newQty;

        final mergedRawData = Map<String, dynamic>.from(oldLot.rawData);
        mergedRawData["qty"] = fmtQty(totalQty);
        mergedRawData["QTY"] = fmtQty(totalQty);
        mergedRawData["quantity"] = fmtQty(totalQty);
        mergedRawData["QUANTITY"] = fmtQty(totalQty);

        groupedMap[lotKey] = _LocalLotItem(
          rawData: mergedRawData,
          lotNumber: oldLot.lotNumber,
          quantity: fmtQty(totalQty),
        );
      }
    }

    final uniqueList = groupedMap.values.toList();

    uniqueList.sort(
          (a, b) => a.lotNumber.toLowerCase().compareTo(
        b.lotNumber.toLowerCase(),
      ),
    );

    debugPrint("GROUPED LOT LIST LENGTH: ${uniqueList.length}");
    for (final lot in uniqueList) {
      debugPrint("LOT => ${lot.lotNumber}, TOTAL QTY => ${lot.quantity}");
    }

    return uniqueList;
  }

  dynamic _findFirstMapList(dynamic value) {
    if (value is List && value.isNotEmpty && value.first is Map) {
      return value;
    }

    if (value is Map) {
      for (final entry in value.entries) {
        final found = _findFirstMapList(entry.value);
        if (found is List) return found;
      }
    }

    return null;
  }

  Widget _buildErrorDialog(String message) {
    return AlertDialog(
      title: const Text("Manual Item QR Entry"),
      content: Text(
        message,
        style: const TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.organizationId.isEmpty || widget.orgId == null) {
      return _buildErrorDialog(
        "From Organization ID not found. Please select From Organization first.",
      );
    }

    return AlertDialog(
      title: const Text("Manual Item QR Entry"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildItemDropdownSection(),
              const SizedBox(height: 12),
              _buildLotDropdownSection(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: (_isLoadingItem || _isLoadingLot)
              ? null
              : () async {
            final selectedItem = _selectedItem;

            if (selectedItem != null &&
                _hasItemDuplicateProblem(selectedItem)) {
              await _showDuplicateItemAlert(selectedItem);
              return;
            }

            final isValid = _formKey.currentState?.validate() ?? false;
            if (!isValid) return;

            _formKey.currentState?.save();

            final selectedLot = _selectedLot;

            if (selectedItem == null || selectedLot == null) {
              await _showNormalAlert(
                title: "Required",
                message: "Please select item and lot number.",
              );
              return;
            }

            if (_hasItemDuplicateProblem(selectedItem)) {
              await _showDuplicateItemAlert(selectedItem);
              return;
            }

            Navigator.pop(
              context,
              ManualItemQrEntryData(
                organizationId: widget.organizationId,
                itemCode: selectedItem.itemCode,
                itemName: selectedItem.itemName,
                lotNumber: selectedLot.lotNumber,
              ),
            );
          },
          child: const Text(
            "Submit",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }


  final TextEditingController _itemSearchController = TextEditingController();
  String _itemSearchText = "";


  @override
  void dispose() {
    _itemSearchController.dispose();
    super.dispose();
  }



  Future<String?> _openItemSelectionDialog() async {
    String searchText = "";

    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filteredIndexes = <int>[];

            for (int i = 0; i < _itemList.length; i++) {
              final item = _itemList[i];

              final searchableText = [
                item.itemCode,
                item.itemName,
                item.inventoryItemId?.toString() ?? "",
                item.label,
              ].join(" ").toLowerCase();

              if (searchText.trim().isEmpty ||
                  searchableText.contains(searchText.trim().toLowerCase())) {
                filteredIndexes.add(i);
              }
            }

            return AlertDialog(
              title: const Text("Select Item"),
              content: SizedBox(
                width: double.maxFinite,
                height: 420,
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        labelText: "Search Item",
                        hintText: "Search by item code or item name",
                        border: OutlineInputBorder(),
                        isDense: true,
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          searchText = value;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Showing ${filteredIndexes.length} of ${_itemList.length} items",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Expanded(
                      child: filteredIndexes.isEmpty
                          ? const Center(
                        child: Text(
                          "No matching item found",
                          style: TextStyle(color: Colors.red),
                        ),
                      )
                          : ListView.builder(
                        itemCount: filteredIndexes.length,
                        itemBuilder: (context, listIndex) {
                          final itemIndex = filteredIndexes[listIndex];
                          final item = _itemList[itemIndex];
                          final key = _itemDropdownKey(itemIndex);
                          final bool isSelected =
                              key == _selectedItemDropdownKey;
                          final bool isDuplicate =
                              _itemSameValueCount(item) > 1;

                          return ListTile(
                            dense: true,
                            selected: isSelected,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              item.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isDuplicate)
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    size: 18,
                                    color: Colors.orange,
                                  ),
                                if (isSelected) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.check_circle,
                                    size: 18,
                                    color: Colors.green,
                                  ),
                                ],
                              ],
                            ),
                            onTap: () {
                              Navigator.pop(dialogContext, key);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Close"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleItemSelection(String value) async {
    final index = _itemIndexFromDropdownKey(value);

    if (index < 0 || index >= _itemList.length) {
      setState(() {
        _clearItemAndLotSelection();
      });

      await _showNormalAlert(
        title: "Item Error",
        message: "Selected item not found. Please reload item list.",
      );
      return;
    }

    final selected = _itemList[index];

    if (_hasItemDuplicateProblem(selected)) {
      setState(() {
        _clearItemAndLotSelection();
      });

      await _showDuplicateItemAlert(selected);
      return;
    }

    setState(() {
      _selectedItemDropdownKey = value;
      _selectedItem = selected;

      _isLoadingLot = false;
      _lotError = null;
      _lotList = [];
      _selectedLot = null;
      _lotNumber = "";
    });

    debugPrint("========== LOCAL ITEM SELECTED ==========");
    debugPrint("itemCode: ${selected.itemCode}");
    debugPrint("itemName: ${selected.itemName}");
    debugPrint("inventoryItemId: ${selected.inventoryItemId}");
    debugPrint("rawData: ${selected.rawData}");

    await _loadLotListByItem(selected);
  }




  Widget _buildItemDropdownSection() {
    if (_isLoadingItem) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text("Loading item list..."),
            ),
          ],
        ),
      );
    }

    if (_itemError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _itemError.toString(),
            style: const TextStyle(
              color: Colors.red,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loadOrgWiseStockItemList,
            icon: const Icon(Icons.refresh),
            label: const Text("Retry"),
          ),
        ],
      );
    }

    if (_itemList.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "No item found for this organization",
            style: TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loadOrgWiseStockItemList,
            icon: const Icon(Icons.refresh),
            label: const Text("Reload"),
          ),
        ],
      );
    }

    final selectedKey = _selectedItemDropdownKey;
    final selectedIndex = _itemIndexFromDropdownKey(selectedKey);

    final bool safeKeyAvailable =
        selectedKey != null && selectedIndex >= 0 && selectedIndex < _itemList.length;

    final String? safeValue = safeKeyAvailable ? selectedKey : null;

    if (selectedKey != null && !safeKeyAvailable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _clearItemAndLotSelection();
        });
      });
    }

    return FormField<String>(
      initialValue: safeValue,
      validator: (_) {
        final value = _selectedItemDropdownKey;

        if (value == null || value.trim().isEmpty) {
          return "Item is required";
        }

        final index = _itemIndexFromDropdownKey(value);

        if (index < 0 || index >= _itemList.length) {
          return "Selected item not found";
        }

        final item = _itemList[index];

        if (item.itemCode.trim().isEmpty) {
          return "Item code not found";
        }

        if (item.inventoryItemId == null) {
          return "Inventory Item ID not found";
        }

        if (_hasItemDuplicateProblem(item)) {
          return "Duplicate item found. Can't proceed.";
        }

        return null;
      },
      builder: (field) {
        final selectedItem = _selectedItem;

        return InkWell(
          onTap: () async {
            final selectedValue = await _openItemSelectionDialog();

            if (selectedValue == null) return;

            field.didChange(selectedValue);
            await _handleItemSelection(selectedValue);
          },
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: "Item",
              hintText: "Tap to select item",
              border: const OutlineInputBorder(),
              isDense: true,
              errorText: field.errorText,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              selectedItem?.label ?? "Select item",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selectedItem == null ? Colors.grey.shade700 : Colors.black,
                fontSize: 14,
              ),
            ),
          ),
        );
      },
    );
  }








  Widget _buildLotDropdownSection() {
    if (_selectedItem == null) {
      return DropdownButtonFormField<_LocalLotItem>(
        value: null,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: "Lot Number",
          hintText: "Select item first",
          border: OutlineInputBorder(),
          isDense: true,
        ),
        items: const [],
        validator: (_) {
          return "Select item first";
        },
        onChanged: null,
      );
    }

    if (_isLoadingLot) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text("Loading lot list..."),
            ),
          ],
        ),
      );
    }

    if (_lotError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _lotError.toString(),
            style: const TextStyle(
              color: Colors.red,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              final item = _selectedItem;
              if (item != null) {
                _loadLotListByItem(item);
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text("Retry Lot"),
          ),
        ],
      );
    }

    if (_lotList.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "No lot found for this item",
            style: TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              final item = _selectedItem;
              if (item != null) {
                _loadLotListByItem(item);
              }
            },
            icon: const Icon(Icons.refresh),
            label: const Text("Reload Lot"),
          ),
        ],
      );
    }

    final bool selectedLotStillAvailable =
        _selectedLot == null || _lotList.any((lot) => identical(lot, _selectedLot));

    final _LocalLotItem? safeSelectedLot =
    selectedLotStillAvailable ? _selectedLot : null;

    if (_selectedLot != null && !selectedLotStillAvailable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedLot = null;
          _lotNumber = "";
        });
      });
    }

    return DropdownButtonFormField<_LocalLotItem>(
      value: safeSelectedLot,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: "Lot Number",
        hintText: "Select lot number",
        border: OutlineInputBorder(),
        isDense: true,
      ),
      items: _lotList.map((lot) {
        return DropdownMenuItem<_LocalLotItem>(
          value: lot,
          child: Text(
            lot.label,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      validator: (value) {
        if (value == null) {
          return "Lot Number is required";
        }

        if (value.lotNumber.trim().isEmpty) {
          return "Lot Number not found";
        }

        return null;
      },
      onChanged: (value) {
        setState(() {
          _selectedLot = value;
          _lotNumber = value?.lotNumber ?? "";
        });

        if (value != null) {
          debugPrint("========== LOCAL LOT SELECTED ==========");
          debugPrint("lotNumber: ${value.lotNumber}");
          debugPrint("quantity: ${value.quantity}");
          debugPrint("rawData: ${value.rawData}");
        }
      },
      onSaved: (value) {
        _lotNumber = value?.lotNumber ?? "";
      },
    );
  }
}

class _LocalStockItem {
  final Map<String, dynamic> rawData;
  final String itemCode;
  final String itemName;
  final int? inventoryItemId;

  const _LocalStockItem({
    required this.rawData,
    required this.itemCode,
    required this.itemName,
    required this.inventoryItemId,
  });

  factory _LocalStockItem.fromJson(Map<String, dynamic> json) {
    final itemCode = _readValue(json, [
      "itemCode",
      "ITEM_CODE",
      "item_code",
      "segment1",
      "SEGMENT1",
      "item",
      "ITEM",
      "ITEM_NUMBER",
      "item_number",
    ]);

    final itemName = _readValue(json, [
      "itemName",
      "ITEM_NAME",
      "item_name",
      "itemDescription",
      "ITEM_DESCRIPTION",
      "item_description",
      "description",
      "DESCRIPTION",
      "ITEM_DESC",
      "item_desc",
    ]);

    final inventoryItemIdText = _readValue(json, [
      "inventoryItemId",
      "INVENTORY_ITEM_ID",
      "inventory_item_id",
      "itemId",
      "ITEM_ID",
      "item_id",
      "P_INVENTORY_ITEM_ID",
      "p_inventory_item_id",
    ]);

    return _LocalStockItem(
      rawData: json,
      itemCode: itemCode,
      itemName: itemName,
      inventoryItemId: int.tryParse(inventoryItemIdText),
    );
  }

  String get label {
    if (itemCode.isNotEmpty && itemName.isNotEmpty) {
      return "$itemCode - $itemName";
    }

    if (itemCode.isNotEmpty) return itemCode;
    if (itemName.isNotEmpty) return itemName;

    return rawData.toString();
  }

  static String _readValue(Map<String, dynamic> json, List<String> keys) {
    final normalizedMap = <String, dynamic>{};

    for (final entry in json.entries) {
      normalizedMap[_normalizeKey(entry.key)] = entry.value;
    }

    for (final key in keys) {
      final value = normalizedMap[_normalizeKey(key)];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return "";
  }

  static String _normalizeKey(String key) {
    return key.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");
  }

  @override
  String toString() => label;
}

class _LocalLotItem {
  final Map<String, dynamic> rawData;
  final String lotNumber;
  final String quantity;

  const _LocalLotItem({
    required this.rawData,
    required this.lotNumber,
    required this.quantity,
  });

  factory _LocalLotItem.fromJson(Map<String, dynamic> json) {
    debugPrint("========== LOT RAW JSON ==========");
    debugPrint(json.toString());

    final lotNumber = _readValue(json, [
      "lotNumber",
      "LOT_NUMBER",
      "lot_number",
      "Lot_Number",
      "Lot_number",
      "Lor_Number",
      "LOR_NUMBER",
      "lor_number",
      "lotNo",
      "LOT_NO",
      "lot_no",
      "lot",
      "LOT",
      "batchNo",
      "BATCH_NO",
      "batch_no",
      "batch",
      "BATCH",
    ]);

    final quantity = _readValue(json, [
      "quantity",
      "QUANTITY",
      "qty",
      "QTY",
      "Qty",
      "onhandQty",
      "ONHAND_QTY",
      "onhand_qty",
      "availableQty",
      "AVAILABLE_QTY",
      "available_qty",
      "primaryQuantity",
      "PRIMARY_QUANTITY",
      "primary_quantity",
    ]);

    debugPrint("Parsed lotNumber: $lotNumber");
    debugPrint("Parsed quantity: $quantity");

    return _LocalLotItem(
      rawData: json,
      lotNumber: lotNumber,
      quantity: quantity,
    );
  }

  String get label {
    if (quantity.trim().isNotEmpty) {
      return "$lotNumber - Qty: $quantity";
    }

    return lotNumber;
  }

  static String _readValue(Map<String, dynamic> json, List<String> keys) {
    final normalizedMap = <String, dynamic>{};

    for (final entry in json.entries) {
      normalizedMap[_normalizeKey(entry.key)] = entry.value;
    }

    for (final key in keys) {
      final value = normalizedMap[_normalizeKey(key)];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    return "";
  }

  static String _normalizeKey(String key) {
    return key.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");
  }

  @override
  String toString() => label;
}