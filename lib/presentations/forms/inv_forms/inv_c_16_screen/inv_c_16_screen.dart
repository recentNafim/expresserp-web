//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:http/http.dart' as http;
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
//   // ✅ GET API (Product fetch)
//   static const String _displayRoomApi =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room/Display_Room";
//
//   // ✅ POST API (Bucket submit)
//   static const String _displayBucketApi =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room/Display_Bucket";
//
//   @override
//   void dispose() {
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
//     // 1) JSON payload হলে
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
//     // 2) "ITEM_CODE: 123..." টাইপ হলে
//     try {
//       final m1 = RegExp(
//         r'item[_\s]*code\s*[:=]\s*([A-Za-z0-9_-]+)',
//         caseSensitive: false,
//       ).firstMatch(s);
//       if (m1 != null) return (m1.group(1) ?? '').trim();
//     } catch (_) {}
//
//     // 3) সাধারণত প্রথম token-ই item_code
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
//     // duplicate check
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
//
//       if (!mounted) return;
//
//       // duplicate safety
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
//       "p_item_code": itemCode.trim(),
//     });
//
//     final resp = await http.get(
//       uri,
//       headers: const {
//         "Accept": "application/json",
//       },
//     );
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
//     }
//
//     final decoded = jsonDecode(resp.body);
//     if (decoded is! Map) {
//       throw Exception("Invalid JSON (not a map)");
//     }
//
//     final data = decoded["data"];
//     if (data is! List || data.isEmpty) {
//       throw Exception("No data found for item_code=$itemCode");
//     }
//
//     final first = data.first;
//     if (first is! Map) {
//       throw Exception("Invalid data[0] (not a map)");
//     }
//
//     return InvC16Product.fromApi(first);
//   }
//
//   void _deleteAt(int index) {
//     if (index < 0 || index >= _products.length) return;
//     setState(() => _products.removeAt(index));
//   }
//
//   // ✅ products থেকে csv বানাবে
//   String _buildItemCodesCsv() {
//     final codes = <String>{}; // LinkedHashSet => order preserve
//     for (final p in _products) {
//       final c = p.itemCode.trim();
//       if (c.isNotEmpty) codes.add(c);
//     }
//     return codes.join(',');
//   }
//
//   Future<void> _submit() async {
//     final ok = _formKey.currentState?.validate() ?? false;
//     if (!ok) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill Buyer info"),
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
//     final itemCodesCsv = _buildItemCodesCsv();
//     if (itemCodesCsv.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Invalid item codes"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       await _sendToServer(
//         itemCodesCsv: itemCodesCsv,
//         customerName: _buyerNameController.text.trim(),
//         customerEmail: _buyerEmailController.text.trim(),
//       );
//
//       if (!mounted) return;
//
//       // ✅ success হলে clear (তুমি চাইলে বাদ দিতে পারো)
//       setState(() => _products.clear());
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
//   // ✅ এখানে POST যাবে ঠিক তোমার curl-এর মতো
//
//
//
//
//
//   Future<void> _sendToServer({
//     required String itemCodesCsv,
//     required String customerName,
//     required String customerEmail,
//   }) async {
//     final uri = Uri.parse(_displayBucketApi).replace(queryParameters: {
//       "P_ITEM_CODE": itemCodesCsv,
//       "p_customer_name": customerName,
//       "p_customer_email": customerEmail,
//     });
//
//     // ✅ ORDS JSON body expects { or [
//     const bodyJson = "{}"; // চাইলে "[]" দিতে পারো
//
//     final resp = await http
//         .post(
//       uri,
//       headers: const {
//         "Accept": "application/json",
//         "Content-Type": "application/json",
//       },
//       body: bodyJson,
//     )
//         .timeout(const Duration(seconds: 25));
//
//     debugPrint("✅ INV-C16 POST => $uri");
//     debugPrint("POST HTTP ${resp.statusCode} => ${resp.body}");
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
//     }
//   }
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
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "INV-C16 ${widget.fromName}"),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               const SizedBox(height: 10),
//
//               // Buyer fields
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
//               // Scan button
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
//                         padding:
//                         const EdgeInsets.symmetric(horizontal: 16),
//                         decoration: BoxDecoration(
//                           color: Colors.red,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const Row(
//                           children: [
//                             Icon(Icons.delete, color: Colors.white),
//                             SizedBox(width: 8),
//                             Text(
//                               "Delete",
//                               style: TextStyle(color: Colors.white),
//                             ),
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
//                             const Icon(Icons.qr_code_2, size: 26),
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
//                                       fontWeight: FontWeight.w700,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Text(
//                                     "Price: ${p.perUnitPrice}  |  UOM: ${p.uom}",
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.grey.shade700,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     "CVM: ${p.cvm}  |  Weight: ${p.weight}  |  FOB: ${p.fob}",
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
//               // SEND button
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
//     if (parts.length >= 1) return parts;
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
//   final double perUnitPrice;
//   final String uom;
//   final String cvm;
//   final double weight;
//   final double fob;
//
//   final int pictureLen;
//   final String pictureUrl;
//
//   InvC16Product({
//     required this.id,
//     required this.itemCode,
//     required this.itemName,
//     required this.perUnitPrice,
//     required this.uom,
//     required this.cvm,
//     required this.weight,
//     required this.fob,
//     required this.pictureLen,
//     required this.pictureUrl,
//   });
//
//   Map<String, dynamic> toJson() => {
//     "ITEM_CODE": itemCode,
//     "ITEM_NAME": itemName,
//     "PERUNIT_PRICE": perUnitPrice,
//     "UOM": uom,
//     "CVM": cvm,
//     "WEIGHT": weight,
//     "FOB": fob,
//     "PICTURE_LEN": pictureLen,
//     "PICTURE_URL": pictureUrl,
//   };
//
//   factory InvC16Product.fromApi(Map data) {
//     double _toD(dynamic v) {
//       if (v == null) return 0;
//       if (v is num) return v.toDouble();
//       return double.tryParse(v.toString()) ?? 0;
//     }
//
//     int _toI(dynamic v) {
//       if (v == null) return 0;
//       if (v is int) return v;
//       if (v is num) return v.toInt();
//       return int.tryParse(v.toString()) ?? 0;
//     }
//
//     final itemCode = (data["item_code"] ?? data["ITEM_CODE"] ?? "").toString();
//     return InvC16Product(
//       id: "${itemCode}_${DateTime.now().microsecondsSinceEpoch}",
//       itemCode: itemCode,
//       itemName: (data["item_name"] ?? data["ITEM_NAME"] ?? "").toString(),
//       perUnitPrice: _toD(data["perunit_price"] ?? data["PERUNIT_PRICE"]),
//       uom: (data["uom"] ?? data["UOM"] ?? "").toString(),
//       cvm: (data["cvm"] ?? data["CVM"] ?? "").toString(),
//       weight: _toD(data["weight"] ?? data["WEIGHT"]),
//       fob: _toD(data["fob"] ?? data["FOB"]),
//       pictureLen: _toI(data["picture_len"] ?? data["PICTURE_LEN"]),
//       pictureUrl: (data["picture_url"] ?? data["PICTURE_URL"] ?? "").toString(),
//     );
//   }
// }









import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import '../../../../core/utils/healper_functions.dart';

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

  final MobileScannerController _scannerController = MobileScannerController();

  final List<InvC16Product> _products = [];

  bool _isSubmitting = false;
  bool _isFetchingProduct = false;

  // ✅ GET API (Product fetch)
  static const String _displayRoomApi =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room/Display_Room";

  // ✅ POST API (Bucket submit)
  static const String _displayBucketApi =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room/Display_Bucket";

  @override
  void dispose() {
    _buyerNameController.dispose();
    _buyerEmailController.dispose();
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

    // 1) JSON payload হলে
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

    // 2) "ITEM_CODE: 123..." টাইপ হলে
    try {
      final m1 = RegExp(
        r'item[_\s]*code\s*[:=]\s*([A-Za-z0-9_-]+)',
        caseSensitive: false,
      ).firstMatch(s);
      if (m1 != null) return (m1.group(1) ?? '').trim();
    } catch (_) {}

    // 3) সাধারণত প্রথম token-ই item_code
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

    // duplicate check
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

      // duplicate safety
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
      "p_item_code": itemCode.trim(),
    });

    final resp = await http.get(
      uri,
      headers: const {"Accept": "application/json"},
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
    }

    final decoded = jsonDecode(resp.body);
    if (decoded is! Map) {
      throw Exception("Invalid JSON (not a map)");
    }

    final data = decoded["data"];
    if (data is! List || data.isEmpty) {
      throw Exception("No data found for item_code=$itemCode");
    }

    final first = data.first;
    if (first is! Map) {
      throw Exception("Invalid data[0] (not a map)");
    }

    return InvC16Product.fromApi(first);
  }

  void _deleteAt(int index) {
    if (index < 0 || index >= _products.length) return;
    setState(() => _products.removeAt(index));
  }

  // ✅ products থেকে csv বানাবে
  String _buildItemCodesCsv() {
    final codes = <String>{}; // LinkedHashSet => order preserve
    for (final p in _products) {
      final c = p.itemCode.trim();
      if (c.isNotEmpty) codes.add(c);
    }
    return codes.join(',');
  }

  Future<void> _submit() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill Buyer info"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please scan at least 1 product"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final itemCodesCsv = _buildItemCodesCsv();
    if (itemCodesCsv.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid item codes"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _sendToServer(
        itemCodesCsv: itemCodesCsv,
        customerName: _buyerNameController.text.trim(),
        customerEmail: _buyerEmailController.text.trim(),
      );

      if (!mounted) return;

      // ✅ success হলে clear
      setState(() => _products.clear());
      _buyerNameController.clear();
      _buyerEmailController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Data sent successfully"),
          backgroundColor: appTheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Send failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _sendToServer({
    required String itemCodesCsv,
    required String customerName,
    required String customerEmail,
  }) async {
    final uri = Uri.parse(_displayBucketApi).replace(queryParameters: {
      "P_ITEM_CODE": itemCodesCsv,
      "p_customer_name": customerName,
      "p_customer_email": customerEmail,
    });

    // ✅ ORDS JSON body expects { or [
    const bodyJson = "{}"; // চাইলে "[]" দিতে পারো

    final resp = await http
        .post(
      uri,
      headers: const {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      body: bodyJson,
    )
        .timeout(const Duration(seconds: 25));

    debugPrint("✅ INV-C16 POST => $uri");
    debugPrint("POST HTTP ${resp.statusCode} => ${resp.body}");

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "INV-C16 ${widget.fromName}"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Buyer fields
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  children: [
                    CommonTextFieldWidget(
                      controller: _buyerNameController,
                      hintText: "Buyer Name",
                      validator: (v) {
                        if ((v ?? '').trim().isEmpty) return "Name required";
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    CommonTextFieldWidget(
                      controller: _buyerEmailController,
                      hintText: "Buyer Email",
                      validator: _emailValidator,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Scan button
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

              Expanded(
                child: _products.isEmpty
                    ? const Center(child: Text("No products scanned yet"))
                    : ListView.separated(
                  itemCount: _products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final p = _products[index];

                    return Dismissible(
                      key: ValueKey(p.id),
                      direction: DismissDirection.startToEnd,
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.delete, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              "Delete",
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      onDismissed: (_) => _deleteAt(index),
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
                                  // চাইলে headers দিতে পারো
                                  // headers: const {"Accept": "image/*"},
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
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${p.itemName} (${p.itemCode})",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Price: ${p.perUnitPrice}  |  UOM: ${p.uom}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "CVM: ${p.cvm}  |  Weight: ${p.weight}  |  FOB: ${p.fob}  |  SL: ${p.sl}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "File: ${p.fileUrl}",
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
                ),
              ),

              const SizedBox(height: 10),

              // SEND button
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
                  onPressed: _isSubmitting ? null : _submit,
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

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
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
  final double perUnitPrice;
  final String uom;
  final String cvm;
  final double weight;
  final double fob;

  // ✅ NEW (API changed)
  final String fileUrl;
  final int sl;

  InvC16Product({
    required this.id,
    required this.itemCode,
    required this.itemName,
    required this.perUnitPrice,
    required this.uom,
    required this.cvm,
    required this.weight,
    required this.fob,
    required this.fileUrl,
    required this.sl,
  });


  static const String _imageBaseUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/image_service/get/";

  String get imageUrl {
    final f = fileUrl.trim();
    if (f.isEmpty) return "";
    return _imageBaseUrl + Uri.encodeComponent(f);
  }




  Map<String, dynamic> toJson() => {
    "ITEM_CODE": itemCode,
    "ITEM_NAME": itemName,
    "PERUNIT_PRICE": perUnitPrice,
    "UOM": uom,
    "CVM": cvm,
    "WEIGHT": weight,
    "FOB": fob,
    "FILE_URL": fileUrl,
    "SL": sl,
  };

  factory InvC16Product.fromApi(Map data) {
    double _toD(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    int _toI(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    final itemCode = (data["item_code"] ?? data["ITEM_CODE"] ?? "").toString();

    return InvC16Product(
      id: "${itemCode}_${DateTime.now().microsecondsSinceEpoch}",
      itemCode: itemCode,
      itemName: (data["item_name"] ?? data["ITEM_NAME"] ?? "").toString(),
      perUnitPrice: _toD(data["perunit_price"] ?? data["PERUNIT_PRICE"]),
      uom: (data["uom"] ?? data["UOM"] ?? "").toString(),
      cvm: (data["cvm"] ?? data["CVM"] ?? "").toString(),
      weight: _toD(data["weight"] ?? data["WEIGHT"]),
      fob: _toD(data["fob"] ?? data["FOB"]),
      fileUrl: (data["file_url"] ?? data["FILE_URL"] ?? "").toString(),
      sl: _toI(data["sl"] ?? data["SL"]),
    );
  }
}
