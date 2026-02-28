// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// import '../../../../core/utils/healper_functions.dart';
//
// class InvC16Screen extends StatefulWidget {
//   const InvC16Screen({super.key, required this.fromName});
//
//   static const String routeName = "INV-C-16-SCREEN";
//   static const String routePath = "/INV-C-16-SCREEN";
//
//   final String fromName;
//
//   @override
//   State<InvC16Screen> createState() => _InvC16Screen();
// }
//
// class _InvC16Screen extends State<InvC16Screen> {
//   final _formKey = GlobalKey<FormState>();
//
//   final _roomNoController = TextEditingController();
//   final _buyerNameController = TextEditingController();
//   final _buyerEmailController = TextEditingController();
//
//   final MobileScannerController _scannerController = MobileScannerController();
//
//   final List<InvC16Product> _products = [];
//
//   bool _isSubmitting = false;
//   bool _isFetchingProduct = false;
//
//   late UserInfoModel loggedUser;
//
//   // ✅ GET API (Product fetch)
//   static const String _displayRoomApi =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Display_Room2";
//
//   // ✅ POST API (Buyer Bucket master+details)
//   static const String _bucketOrderApi =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Buyer_Bucket_Order";
//
//   static const int _defaultPsn = 101;
//
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     _roomNoController.dispose();
//     _buyerNameController.dispose();
//     _buyerEmailController.dispose();
//     _scannerController.dispose();
//     super.dispose();
//   }
//
//   String? _emailValidator(String? value) {
//     final v = (value ?? '').trim();
//     if (v.isEmpty) return "Email required";
//     final ok = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$").hasMatch(v);
//     if (!ok) return "Invalid email";
//     return null;
//   }
//
//   String _extractItemCodeFromQr(String raw) {
//     final s = raw.trim();
//     if (s.isEmpty) return "";
//
//     if (s.startsWith('{') && s.endsWith('}')) {
//       try {
//         final decoded = jsonDecode(s);
//         if (decoded is Map) {
//           final v = (decoded['ITEM_CODE'] ??
//               decoded['item_code'] ??
//               decoded['itemCode'] ??
//               decoded['itemcode'] ??
//               '')
//               .toString()
//               .trim();
//           if (v.isNotEmpty) return v;
//         }
//       } catch (_) {}
//     }
//
//     try {
//       final m1 = RegExp(
//         r'item[_\s]*code\s*[:=]\s*([A-Za-z0-9_-]+)',
//         caseSensitive: false,
//       ).firstMatch(s);
//       if (m1 != null) return (m1.group(1) ?? '').trim();
//     } catch (_) {}
//
//     final parts = _smartSplit(s);
//     if (parts.isNotEmpty) {
//       final first = parts.first.trim();
//       final m2 = RegExp(r'^([A-Za-z0-9_-]+)').firstMatch(first);
//       if (m2 != null) return (m2.group(1) ?? '').trim();
//       return first;
//     }
//
//     return s;
//   }
//
//   Future<void> _scanAndAddProduct() async {
//     if (_isFetchingProduct) return;
//
//     final scanned = await buildScanner(context, _scannerController);
//     if (!mounted) return;
//
//     final raw = (scanned ?? '').toString().trim();
//     if (raw.isEmpty) return;
//
//     final itemCode = _extractItemCodeFromQr(raw);
//     if (itemCode.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Item code not found in QR"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     final exists = _products.any((e) => e.itemCode == itemCode);
//     if (exists) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Already added"),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _isFetchingProduct = true);
//
//     try {
//       final product = await _fetchProductByItemCode(itemCode);
//       if (!mounted) return;
//
//       final exists2 = _products.any((e) => e.itemCode == product.itemCode);
//       if (exists2) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Already added"),
//             backgroundColor: Colors.orange,
//           ),
//         );
//         return;
//       }
//
//       setState(() => _products.insert(0, product));
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Added: ${product.itemName}"),
//           backgroundColor: appTheme.primary,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Fetch failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) setState(() => _isFetchingProduct = false);
//     }
//   }
//
//   Future<InvC16Product> _fetchProductByItemCode(String itemCode) async {
//     final uri = Uri.parse(_displayRoomApi).replace(queryParameters: {
//       "l_item_code": itemCode.trim(),
//     });
//
//     final resp = await http.get(
//       uri,
//       headers: const {"Accept": "application/json"},
//     );
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
//     }
//
//     final decoded = jsonDecode(resp.body);
//     if (decoded is! Map) throw Exception("Invalid JSON (not a map)");
//
//     final data = decoded["data"];
//     if (data is! List || data.isEmpty) {
//       throw Exception("No data found for l_item_code=$itemCode");
//     }
//
//     final first = data.first;
//     if (first is! Map) throw Exception("Invalid data[0] (not a map)");
//
//     return InvC16Product.fromApi(first);
//   }
//
//   void _deleteAt(int index) {
//     if (index < 0 || index >= _products.length) return;
//     setState(() => _products.removeAt(index));
//   }
//
//   Future<void> _submit() async {
//     final ok = _formKey.currentState?.validate() ?? false;
//     if (!ok) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill required fields"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (_products.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please scan at least 1 product"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     final roomNo = _roomNoController.text.trim();
//     if (roomNo.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please enter Display Room (ROOM_NO)"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       // ✅ INV-C-7 pattern অনুযায়ী
//       final int? deskOfficerStaffId =
//       int.tryParse(loggedUser.userId.toString());
//       final String createdBy = loggedUser.userId.toString();
//
//       await _sendBuyerBucketOrderUsingRequest(
//         products: _products,
//         buyerName: _buyerNameController.text.trim(),
//         buyerEmail: _buyerEmailController.text.trim(),
//         roomNo: roomNo,
//         buyerContact: "", // চাইলে UI add করবে
//         deskOfficerStaffId: deskOfficerStaffId ?? 0,
//         createdBy: createdBy,
//         psn: _defaultPsn,
//       );
//
//       if (!mounted) return;
//
//       setState(() => _products.clear());
//       _roomNoController.clear();
//       _buyerNameController.clear();
//       _buyerEmailController.clear();
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text("Data sent successfully"),
//           backgroundColor: appTheme.primary,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Send failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) setState(() => _isSubmitting = false);
//     }
//   }
//
//   /// ✅ তোমার দেয়া style অনুযায়ী http.Request + request.send()
//   Future<void> _sendBuyerBucketOrderUsingRequest({
//     required List<InvC16Product> products,
//     required String buyerName,
//     required String buyerEmail,
//     required String buyerContact,
//     required int deskOfficerStaffId,
//     required String createdBy,
//     required String roomNo,
//     required int psn,
//   }) async {
//     final headers = {
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//     };
//
//     final details = products
//         .where((p) => p.itemCode.trim().isNotEmpty)
//         .map((p) => p.toDetailsJson(psn: psn))
//         .toList();
//
//     if (details.isEmpty) {
//       throw Exception("No valid product details to send");
//     }
//
//     final payload = {
//       "buyer_name": buyerName,
//       "buyer_email": buyerEmail,
//       "buyer_contact": buyerContact,
//       "desk_officer_staff_id": deskOfficerStaffId,
//       "created_by": createdBy,
//       "room_no": roomNo,
//       "psn": psn,
//       "details": details,
//     };
//
//     final request = http.Request('POST', Uri.parse(_bucketOrderApi));
//     request.headers.addAll(headers);
//     request.body = jsonEncode(payload);
//
//     debugPrint("✅ INV-C16 POST => $_bucketOrderApi");
//     debugPrint("POST BODY => ${jsonEncode(payload)}");
//
//     final http.StreamedResponse response =
//     await request.send().timeout(const Duration(seconds: 25));
//
//     final bodyText = await response.stream.bytesToString();
//     debugPrint("POST HTTP ${response.statusCode} => $bodyText");
//
//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       throw Exception("HTTP ${response.statusCode}: $bodyText");
//     }
//
//     // ✅ ORDS JSON response এ status=ERROR থাকলে ধরবে
//     try {
//       final decoded = jsonDecode(bodyText);
//       if (decoded is Map) {
//         final status = (decoded["status"] ?? "").toString().toUpperCase();
//         if (status == "ERROR") {
//           throw Exception(decoded["message"]?.toString() ?? "Server error");
//         }
//       }
//     } catch (_) {}
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               const SizedBox(height: 10),
//
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.black12),
//                 ),
//                 child: Column(
//                   children: [
//                     CommonTextFieldWidget(
//                       controller: _roomNoController,
//                       hintText: "Display Room Example: DP_ROOM_237",
//                       validator: (v) {
//                         if ((v ?? '').trim().isEmpty) {
//                           return "Display Room required";
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 10),
//                     CommonTextFieldWidget(
//                       controller: _buyerNameController,
//                       hintText: "Buyer Name",
//                       validator: (v) {
//                         if ((v ?? '').trim().isEmpty) return "Name required";
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 10),
//                     CommonTextFieldWidget(
//                       controller: _buyerEmailController,
//                       hintText: "Buyer Email",
//                       validator: _emailValidator,
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//
//               Row(
//                 children: [
//                   Expanded(
//                     child: ReadQrWidget(
//                       qrType: _isFetchingProduct ? "Fetching..." : "Product QR",
//                       onPressed: _isFetchingProduct ? null : _scanAndAddProduct,
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 12),
//
//               Row(
//                 children: [
//                   Text(
//                     "Scanned Products (${_products.length})",
//                     style: const TextStyle(fontWeight: FontWeight.w600),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//
//               Expanded(
//                 child: _products.isEmpty
//                     ? const Center(child: Text("No products scanned yet"))
//                     : ListView.separated(
//                   itemCount: _products.length,
//                   separatorBuilder: (_, __) => const SizedBox(height: 8),
//                   itemBuilder: (context, index) {
//                     final p = _products[index];
//
//                     return Dismissible(
//                       key: ValueKey(p.id),
//                       direction: DismissDirection.startToEnd,
//                       background: Container(
//                         alignment: Alignment.centerLeft,
//                         padding: const EdgeInsets.symmetric(horizontal: 16),
//                         decoration: BoxDecoration(
//                           color: Colors.red,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const Row(
//                           children: [
//                             Icon(Icons.delete, color: Colors.white),
//                             SizedBox(width: 8),
//                             Text("Delete",
//                                 style: TextStyle(color: Colors.white)),
//                           ],
//                         ),
//                       ),
//                       onDismissed: (_) => _deleteAt(index),
//                       child: Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: Colors.black12),
//                         ),
//                         child: Row(
//                           children: [
//                             ClipRRect(
//                               borderRadius: BorderRadius.circular(8),
//                               child: SizedBox(
//                                 width: 44,
//                                 height: 44,
//                                 child: (p.imageUrl.isEmpty)
//                                     ? Container(
//                                   color: Colors.black12,
//                                   child: const Icon(
//                                       Icons.image_not_supported,
//                                       size: 22),
//                                 )
//                                     : Image.network(
//                                   p.imageUrl,
//                                   fit: BoxFit.cover,
//                                   loadingBuilder: (context, child,
//                                       loadingProgress) {
//                                     if (loadingProgress == null) {
//                                       return child;
//                                     }
//                                     return Container(
//                                       color: Colors.black12,
//                                       alignment: Alignment.center,
//                                       child: const SizedBox(
//                                         width: 18,
//                                         height: 18,
//                                         child:
//                                         CircularProgressIndicator(
//                                             strokeWidth: 2),
//                                       ),
//                                     );
//                                   },
//                                   errorBuilder: (context, error,
//                                       stackTrace) {
//                                     return Container(
//                                       color: Colors.black12,
//                                       alignment: Alignment.center,
//                                       child: const Icon(
//                                           Icons.broken_image,
//                                           size: 22),
//                                     );
//                                   },
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment:
//                                 CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     "${p.itemName} (${p.itemCode})",
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: const TextStyle(
//                                         fontWeight: FontWeight.w700),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     "M_SL: ${p.mSl}  |  SL: ${p.sl}  |  FILE: ${p.fileUrl}",
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: TextStyle(
//                                       fontSize: 11,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: appTheme.primary,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   onPressed: _isSubmitting ? null : _submit,
//                   child: _isSubmitting
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                       : const Text(
//                     "Send",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
//
//   static List<String> _smartSplit(String input) {
//     var s = input.replaceAll('\r', '').trim();
//     s = s.replaceAll(r'\n', '\n');
//
//     s = s
//         .replaceAll(String.fromCharCode(29), '\n')
//         .replaceAll(String.fromCharCode(30), '\n')
//         .replaceAll(String.fromCharCode(31), '\n');
//
//     List<String> parts = s
//         .split('\n')
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//
//     if (parts.isNotEmpty) return parts;
//
//     if (s.contains('|')) {
//       parts = s
//           .split(RegExp(r'\s*\|\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.isNotEmpty) return parts;
//     }
//
//     if (s.contains('\t')) {
//       parts = s
//           .split(RegExp(r'\s*\t\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.isNotEmpty) return parts;
//     }
//
//     if (s.contains(';')) {
//       parts = s
//           .split(RegExp(r'\s*;\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.isNotEmpty) return parts;
//     }
//
//     if (s.contains(',')) {
//       parts = s
//           .split(RegExp(r'\s*,\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.isNotEmpty) return parts;
//     }
//
//     return s.isEmpty ? [] : [s];
//   }
// }
//
// class InvC16Product {
//   final String id;
//
//   final String itemCode;
//   final String itemName;
//
//   final String fileUrl;
//   final int sl;
//   final int mSl;
//
//   InvC16Product({
//     required this.id,
//     required this.itemCode,
//     required this.itemName,
//     required this.fileUrl,
//     required this.sl,
//     required this.mSl,
//   });
//
//   static const String _imageBaseUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/image_service/get/";
//
//   String get imageUrl {
//     final f = fileUrl.trim();
//     if (f.isEmpty) return "";
//     return _imageBaseUrl + Uri.encodeComponent(f);
//   }
//
//   Map<String, dynamic> toDetailsJson({required int psn}) => {
//     "item_code": itemCode.trim(),
//     "item_name": itemName.trim(),
//     "psn": psn,
//   };
//
//   factory InvC16Product.fromApi(Map data) {
//     int _toI(dynamic v) {
//       if (v == null) return 0;
//       if (v is int) return v;
//       if (v is num) return v.toInt();
//       return int.tryParse(v.toString()) ?? 0;
//     }
//
//     final itemCode =
//     (data["item_code"] ?? data["ITEM_CODE"] ?? "").toString().trim();
//
//     return InvC16Product(
//       id: "${itemCode}_${DateTime.now().microsecondsSinceEpoch}",
//       itemCode: itemCode,
//       itemName: (data["item_name"] ?? data["ITEM_NAME"] ?? "").toString(),
//       fileUrl: (data["file_url"] ?? data["FILE_URL"] ?? "").toString(),
//       sl: _toI(data["sl"] ?? data["SL"]),
//       mSl: _toI(data["m_sl"] ?? data["M_SL"]),
//     );
//   }
// }














import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

// ✅ dropdown widget
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';

import '../../../../core/utils/healper_functions.dart';

/// =======================================================
///  DISPLAY ROOM MODEL + SERVICE + BLOC (InvC15 style)
/// =======================================================

class DisplayRoom {
  final String roomNo;
  final String roomName;
  final String? assignee;

  const DisplayRoom({
    required this.roomNo,
    required this.roomName,
    this.assignee,
  });

  factory DisplayRoom.fromJson(Map<String, dynamic> j) {
    return DisplayRoom(
      roomNo: '${j['ROOM_NO'] ?? ''}'.trim(),
      roomName: '${j['ROOM_NAME'] ?? ''}'.trim(),
      assignee: j['ASSIGNEE']?.toString(),
    );
  }

  @override
  String toString() => '$roomNo - $roomName';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is DisplayRoom && roomNo == other.roomNo;

  @override
  int get hashCode => roomNo.hashCode;
}

class DisplayRoomService {
  static const String roomUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/order';

  Future<List<DisplayRoom>> fetchRooms() async {
    final uri = Uri.parse(roomUrl);

    final resp = await http.get(uri, headers: const {
      "Accept": "application/json",
      "Content-Type": "application/json",
    }).timeout(const Duration(seconds: 60));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Display_Room2/order failed: HTTP ${resp.statusCode}");
    }

    final body = resp.body.trim();
    if (body.startsWith('<')) {
      throw Exception("Display_Room2/order returned HTML (ORDS error page).");
    }

    final decoded = jsonDecode(body);
    List<dynamic> rows = [];

    if (decoded is Map && decoded['data'] is List) {
      rows = decoded['data'];
    } else if (decoded is List) {
      rows = decoded;
    }

    return rows
        .whereType<Map>()
        .map((e) => DisplayRoom.fromJson(e.cast<String, dynamic>()))
        .where((r) => r.roomNo.isNotEmpty)
        .toList();
  }
}

abstract class DisplayRoomEvent {}

class DisplayRoomFetch extends DisplayRoomEvent {}

class DisplayRoomSelect extends DisplayRoomEvent {
  final DisplayRoom value;
  DisplayRoomSelect({required this.value});
}

class DisplayRoomClear extends DisplayRoomEvent {}

class DisplayRoomState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final List<DisplayRoom> rooms;
  final DisplayRoom? selected;

  const DisplayRoomState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.rooms = const [],
    this.selected,
  });

  DisplayRoomState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    List<DisplayRoom>? rooms,
    DisplayRoom? selected,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return DisplayRoomState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: clearError ? null : (error ?? this.error),
      rooms: rooms ?? this.rooms,
      selected: clearSelected ? null : (selected ?? this.selected),
    );
  }
}

class DisplayRoomBloc extends Bloc<DisplayRoomEvent, DisplayRoomState> {
  final DisplayRoomService service;

  DisplayRoomBloc(this.service) : super(const DisplayRoomState()) {
    on<DisplayRoomFetch>(_onFetch);
    on<DisplayRoomSelect>(_onSelect);
    on<DisplayRoomClear>(_onClear);
  }

  Future<void> _onFetch(
      DisplayRoomFetch event, Emitter<DisplayRoomState> emit) async {
    emit(state.copyWith(isLoading: true, isSuccess: false, clearError: true));
    try {
      final list = await service.fetchRooms();
      emit(state.copyWith(isLoading: false, isSuccess: true, rooms: list));
    } catch (e) {
      emit(state.copyWith(
          isLoading: false, isSuccess: false, error: e.toString()));
    }
  }

  void _onSelect(DisplayRoomSelect event, Emitter<DisplayRoomState> emit) {
    emit(state.copyWith(selected: event.value));
  }

  void _onClear(DisplayRoomClear event, Emitter<DisplayRoomState> emit) {
    emit(state.copyWith(clearSelected: true));
  }
}

/// =======================================================
///  SCREEN
/// =======================================================

class InvC16Screen extends StatefulWidget {
  const InvC16Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-16-SCREEN";
  static const String routePath = "/INV-C-16-SCREEN";

  final String fromName;

  @override
  State<InvC16Screen> createState() => _InvC16Screen();
}

class _InvC16Screen extends State<InvC16Screen> {
  final _formKey = GlobalKey<FormState>();

  final _buyerNameController = TextEditingController();
  final _buyerEmailController = TextEditingController();
  final _buyerContactController = TextEditingController();
  final _deskOfficerController = TextEditingController();

  final MobileScannerController _scannerController = MobileScannerController();

  final List<InvC16Product> _products = [];

  bool _isSubmitting = false;
  bool _isFetchingProduct = false;

  late UserInfoModel loggedUser;

  // ✅ GET API (Product fetch)
  static const String _displayRoomApi =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Display_Room2";

  // ✅ POST API (Buyer Bucket master+details)
  static const String _bucketOrderApi =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room2/Buyer_Bucket_Order";

  static const int _defaultPsn = 101;

  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();
  }

  @override
  void dispose() {
    _buyerNameController.dispose();
    _buyerEmailController.dispose();
    _buyerContactController.dispose();
    _deskOfficerController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return "Email required";
    final ok = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$").hasMatch(v);
    if (!ok) return "Invalid email";
    return null;
  }

  String _extractItemCodeFromQr(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return "";

    if (s.startsWith('{') && s.endsWith('}')) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is Map) {
          final v = (decoded['ITEM_CODE'] ??
              decoded['item_code'] ??
              decoded['itemCode'] ??
              decoded['itemcode'] ??
              '')
              .toString()
              .trim();
          if (v.isNotEmpty) return v;
        }
      } catch (_) {}
    }

    try {
      final m1 = RegExp(
        r'item[_\s]*code\s*[:=]\s*([A-Za-z0-9_-]+)',
        caseSensitive: false,
      ).firstMatch(s);
      if (m1 != null) return (m1.group(1) ?? '').trim();
    } catch (_) {}

    final parts = _smartSplit(s);
    if (parts.isNotEmpty) {
      final first = parts.first.trim();
      final m2 = RegExp(r'^([A-Za-z0-9_-]+)').firstMatch(first);
      if (m2 != null) return (m2.group(1) ?? '').trim();
      return first;
    }

    return s;
  }

  Future<void> _scanAndAddProduct() async {
    if (_isFetchingProduct) return;

    final scanned = await buildScanner(context, _scannerController);
    if (!mounted) return;

    final raw = (scanned ?? '').toString().trim();
    if (raw.isEmpty) return;

    final itemCode = _extractItemCodeFromQr(raw);
    if (itemCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Item code not found in QR"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final exists = _products.any((e) => e.itemCode == itemCode);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Already added"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isFetchingProduct = true);

    try {
      final product = await _fetchProductByItemCode(itemCode);
      if (!mounted) return;

      final exists2 = _products.any((e) => e.itemCode == product.itemCode);
      if (exists2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Already added"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() => _products.insert(0, product));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Added: ${product.itemName}"),
          backgroundColor: appTheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Fetch failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isFetchingProduct = false);
    }
  }

  Future<InvC16Product> _fetchProductByItemCode(String itemCode) async {
    final uri = Uri.parse(_displayRoomApi).replace(queryParameters: {
      "l_item_code": itemCode.trim(),
    });

    final resp = await http.get(
      uri,
      headers: const {"Accept": "application/json"},
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
    }

    final decoded = jsonDecode(resp.body);
    if (decoded is! Map) throw Exception("Invalid JSON (not a map)");

    final data = decoded["data"];
    if (data is! List || data.isEmpty) {
      throw Exception("No data found for l_item_code=$itemCode");
    }

    final first = data.first;
    if (first is! Map) throw Exception("Invalid data[0] (not a map)");

    return InvC16Product.fromApi(first);
  }

  void _deleteAt(int index) {
    if (index < 0 || index >= _products.length) return;
    setState(() => _products.removeAt(index));
  }

  /// ✅ IMPORTANT: ctx must be UNDER BlocProvider<DisplayRoomBloc>
  Future<void> _submit(BuildContext ctx) async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text("Please fill required fields"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final roomState = ctx.read<DisplayRoomBloc>().state;
    final selectedRoom = roomState.selected;
    if (selectedRoom == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text("Please Select Display Room"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_products.isEmpty) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text("Please scan at least 1 product"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final int? deskOfficerStaffId = int.tryParse(_deskOfficerController.text.trim());//int.tryParse(loggedUser.userId.toString());
      final String createdBy = loggedUser.userId.toString();

      await _sendBuyerBucketOrderUsingRequest(
        products: _products,
        buyerName: _buyerNameController.text.trim(),
        buyerEmail: _buyerEmailController.text.trim(),
        roomNo: selectedRoom.roomNo,
        buyerContact: _buyerContactController.text.trim(),
        deskOfficerStaffId: deskOfficerStaffId ?? 0,
        createdBy: createdBy,
        psn: _defaultPsn,
      );

      if (!mounted) return;

      setState(() => _products.clear());
      _buyerNameController.clear();
      _buyerEmailController.clear();

      // ✅ clear dropdown selection
      ctx.read<DisplayRoomBloc>().add(DisplayRoomClear());

      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: const Text("Data sent successfully"),
          backgroundColor: appTheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text("Send failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// ✅ http.Request + request.send()
  Future<void> _sendBuyerBucketOrderUsingRequest({
    required List<InvC16Product> products,
    required String buyerName,
    required String buyerEmail,
    required String buyerContact,
    required int deskOfficerStaffId,
    required String createdBy,
    required String roomNo,
    required int psn,
  }) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final details = products
        .where((p) => p.itemCode.trim().isNotEmpty)
        .map((p) => p.toDetailsJson(psn: psn))
        .toList();

    if (details.isEmpty) {
      throw Exception("No valid product details to send");
    }


    debugPrint("++++++++++++++created By: $createdBy+++++++++++++++++");

    final payload = {
      "buyer_name": buyerName,
      "buyer_email": buyerEmail,
      "buyer_contact": buyerContact,
      "desk_officer_staff_id": deskOfficerStaffId,
      "created_by": createdBy,
      "room_no": roomNo,
      "psn": psn,
      "details": details,
    };

    final request = http.Request('POST', Uri.parse(_bucketOrderApi));
    request.headers.addAll(headers);
    request.body = jsonEncode(payload);

    debugPrint("✅ INV-C16 POST => $_bucketOrderApi");
    debugPrint("POST BODY => ${jsonEncode(payload)}");

    final http.StreamedResponse response =
    await request.send().timeout(const Duration(seconds: 25));

    final bodyText = await response.stream.bytesToString();
    debugPrint("POST HTTP ${response.statusCode} => $bodyText");

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception("HTTP ${response.statusCode}: $bodyText");
    }

    // ✅ ORDS JSON response এ status=ERROR থাকলে ধরবে
    try {
      final decoded = jsonDecode(bodyText);
      if (decoded is Map) {
        final status = (decoded["status"] ?? "").toString().toUpperCase();
        if (status == "ERROR") {
          throw Exception(decoded["message"]?.toString() ?? "Server error");
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DisplayRoomBloc(DisplayRoomService())..add(DisplayRoomFetch()),
      child: Builder(
        // ✅ ctx is under BlocProvider<DisplayRoomBloc>
        builder: (ctx) {
          return Scaffold(
            appBar: CommonAppBar(appBartitle: widget.fromName),
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.zero,
                      children: [
                        const SizedBox(height: 10),

                        // ---- Header Container (dropdown + fields) ----
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Column(
                            children: [
                              BlocBuilder<DisplayRoomBloc, DisplayRoomState>(
                                builder: (context, state) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomDropdownSearch<DisplayRoom>(
                                              hintText: "Select Display Room",
                                              value: state.selected,
                                              enabled: state.isSuccess &&
                                                  state.rooms.isNotEmpty &&
                                                  !state.isLoading &&
                                                  !_isSubmitting,
                                              items: state.rooms,
                                              validator: (value) =>
                                              value == null ? "Please Select Display Room" : null,
                                              onChanged: (value) {
                                                if (value != null) {
                                                  context.read<DisplayRoomBloc>().add(
                                                    DisplayRoomSelect(value: value),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            onPressed: _isSubmitting
                                                ? null
                                                : () => context.read<DisplayRoomBloc>().add(DisplayRoomFetch()),
                                            icon: const Icon(Icons.refresh),
                                            tooltip: "Reload Rooms",
                                          ),
                                        ],
                                      ),
                                      if (state.isLoading)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            "Loading rooms...",
                                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                          ),
                                        ),
                                      if (state.error != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            state.error!,
                                            style: const TextStyle(fontSize: 12, color: Colors.red),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),

                              const SizedBox(height: 10),

                              CommonTextFieldWidget(
                                controller: _buyerNameController,
                                hintText: "Buyer Name",
                                validator: (v) => (v ?? '').trim().isEmpty ? "Name required" : null,
                              ),
                              const SizedBox(height: 10),

                              CommonTextFieldWidget(
                                controller: _buyerEmailController,
                                hintText: "Buyer Email",
                                validator: _emailValidator,
                              ),

                              const SizedBox(height: 10),

                              // ✅ Buyer Contact field (new)
                              CommonTextFieldWidget(
                                controller: _buyerContactController,
                                hintText: "Buyer Contact",
                                keyboardType: TextInputType.phone,
                                validator: (v) {
                                  final s = (v ?? '').trim();
                                  if (s.isEmpty) return "Contact required";
                                  if (s.length < 8) return "Invalid contact";
                                  return null;
                                },
                              ),

                              const SizedBox(height: 10),

                              CommonTextFieldWidget(
                                controller: _deskOfficerController,
                                hintText: "Desk Officer Stuff ID",
                                keyboardType: TextInputType.phone,
                                validator: (v) {
                                  final s = (v ?? '').trim();
                                  if (s.isEmpty) return "Staff ID Required";
                                  if (s.length < 4) return "Invalid Staff ID";
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: ReadQrWidget(
                                qrType: _isFetchingProduct ? "Fetching..." : "Product QR",
                                onPressed: _isFetchingProduct ? null : _scanAndAddProduct,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Text(
                              "Scanned Products (${_products.length})",
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // ✅ products list inside main ListView
                        _products.isEmpty
                            ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text("No products scanned yet")),
                        )
                            : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _products.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),


                          itemBuilder: (context, index) {
                            final p = _products[index];

                            return Dismissible(
                              key: ValueKey(p.id),
                              direction: DismissDirection.startToEnd,
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text("Delete", style: TextStyle(color: Colors.white)),
                                  ],
                                ),
                              ),
                              onDismissed: (_) => _deleteAt(index),

                              // ✅ এখানেই ছিল Container() — এটা full tile করো
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.black12),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox(
                                        width: 44,
                                        height: 44,
                                        child: (p.imageUrl.isEmpty)
                                            ? Container(
                                          color: Colors.black12,
                                          child: const Icon(Icons.image_not_supported, size: 22),
                                        )
                                            : Image.network(
                                          p.imageUrl,
                                          fit: BoxFit.cover,
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return Container(
                                              color: Colors.black12,
                                              alignment: Alignment.center,
                                              child: const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            );
                                          },
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.black12,
                                              alignment: Alignment.center,
                                              child: const Icon(Icons.broken_image, size: 22),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${p.itemName} (${p.itemCode})",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.w700),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            "M_SL: ${p.mSl}  |  SL: ${p.sl}  |  FILE: ${p.fileUrl}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },



                          // itemBuilder: (context, index) {
                          //   final p = _products[index];
                          //   return Dismissible(
                          //     key: ValueKey(p.id),
                          //     direction: DismissDirection.startToEnd,
                          //     background: Container(
                          //       alignment: Alignment.centerLeft,
                          //       padding: const EdgeInsets.symmetric(horizontal: 16),
                          //       decoration: BoxDecoration(
                          //         color: Colors.red,
                          //         borderRadius: BorderRadius.circular(12),
                          //       ),
                          //       child: const Row(
                          //         children: [
                          //           Icon(Icons.delete, color: Colors.white),
                          //           SizedBox(width: 8),
                          //           Text("Delete", style: TextStyle(color: Colors.white)),
                          //         ],
                          //       ),
                          //     ),
                          //     onDismissed: (_) => _deleteAt(index),
                          //     child: /* তোমার existing product tile */ Container(),
                          //   );
                          // },
                        ),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),

                  // ✅ fixed bottom send button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : () => _submit(ctx),
                      child: _isSubmitting
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text(
                        "Send",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),
                ],
              ),
            ),





            ),
            bottomNavigationBar: const UserDetailsWidget(),
          );
        },
      ),
    );
  }

  static List<String> _smartSplit(String input) {
    var s = input.replaceAll('\r', '').trim();
    s = s.replaceAll(r'\n', '\n');

    s = s
        .replaceAll(String.fromCharCode(29), '\n')
        .replaceAll(String.fromCharCode(30), '\n')
        .replaceAll(String.fromCharCode(31), '\n');

    List<String> parts = s
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (parts.isNotEmpty) return parts;

    if (s.contains('|')) {
      parts = s
          .split(RegExp(r'\s*\|\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts;
    }

    if (s.contains('\t')) {
      parts = s
          .split(RegExp(r'\s*\t\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts;
    }

    if (s.contains(';')) {
      parts = s
          .split(RegExp(r'\s*;\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts;
    }

    if (s.contains(',')) {
      parts = s
          .split(RegExp(r'\s*,\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts;
    }

    return s.isEmpty ? [] : [s];
  }
}

class InvC16Product {
  final String id;

  final String itemCode;
  final String itemName;

  final String fileUrl;
  final int sl;
  final int mSl;

  InvC16Product({
    required this.id,
    required this.itemCode,
    required this.itemName,
    required this.fileUrl,
    required this.sl,
    required this.mSl,
  });

  static const String _imageBaseUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/image_service/get/";

  String get imageUrl {
    final f = fileUrl.trim();
    if (f.isEmpty) return "";
    return _imageBaseUrl + Uri.encodeComponent(f);
  }

  Map<String, dynamic> toDetailsJson({required int psn}) => {
    "item_code": itemCode.trim(),
    "item_name": itemName.trim(),
    "psn": psn,
  };

  factory InvC16Product.fromApi(Map data) {
    int _toI(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final itemCode =
    (data["item_code"] ?? data["ITEM_CODE"] ?? "").toString().trim();

    return InvC16Product(
      id: "${itemCode}_${DateTime.now().microsecondsSinceEpoch}",
      itemCode: itemCode,
      itemName: (data["item_name"] ?? data["ITEM_NAME"] ?? "").toString(),
      fileUrl: (data["file_url"] ?? data["FILE_URL"] ?? "").toString(),
      sl: _toI(data["sl"] ?? data["SL"]),
      mSl: _toI(data["m_sl"] ?? data["M_SL"]),
    );
  }
}


