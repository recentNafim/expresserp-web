//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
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
//   // ✅ তোমার পুরোনো routeName/routePath রাখা হলো
//   static const String routeName = "INV-C-16-SCREEN";
//   static const String routePath = "/INV-C-16-SCREEN";
//
//   final String fromName;
//
//   @override
//   State<InvC16Screen> createState() =>
//       _InvC16Screen();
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
//   final List<InvC15ScannedProduct> _products = [];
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
//   Future<void> _scanAndAddProduct() async {
//     final scanned = await buildScanner(context, _scannerController);
//     if (!mounted) return;
//
//     final raw = (scanned ?? '').toString().trim();
//     if (raw.isEmpty) return;
//
//     final product = InvC15ScannedProduct.fromInvC15Qr(raw);
//
//     // ✅ invalid qr guard
//     if (product.itemCode.isEmpty && product.itemName.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Invalid QR payload"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     // duplicate prevent: itemCode + locator
//     final exists = _products.any(
//           (e) => e.itemCode == product.itemCode && e.locator == product.locator,
//     );
//     if (exists) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text("Already added"),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _products.insert(0, product));
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: const Text("Product added"),
//         backgroundColor: appTheme.primary,
//       ),
//     );
//   }
//
//   void _deleteAt(int index) {
//     if (index < 0 || index >= _products.length) return;
//     setState(() => _products.removeAt(index));
//   }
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
//                       qrType: "Product QR",
//                       onPressed: _scanAndAddProduct,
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
//                                     "Per Unit Price: ${p.perUnitPrice}",
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.grey.shade700,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     "Units/Box: ${p.unitsPerBox}  |  Locator: ${p.locator}",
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
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }
//
// class InvC15ScannedProduct {
//   final String id;
//   final String raw;
//
//   final String itemCode;
//   final String itemName;
//   final String unitsPerBox;
//   final String perUnitPrice;
//   final String dimension;
//   final String locator;
//
//   InvC15ScannedProduct({
//     required this.id,
//     required this.raw,
//     required this.itemCode,
//     required this.itemName,
//     required this.unitsPerBox,
//     required this.perUnitPrice,
//     required this.dimension,
//     required this.locator,
//   });
//
//   factory InvC15ScannedProduct.fromInvC15Qr(String raw) {
//     String itemCode = '';
//     String itemName = '';
//     String unitsPerBox = '';
//     String perUnitPrice = '';
//     String dimension = '';
//     String locator = '';
//
//     // 1) JSON support
//     final trimmed = raw.trim();
//     if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
//       try {
//         final decoded = jsonDecode(trimmed);
//         if (decoded is Map) {
//           itemCode =
//               (decoded['ITEM_CODE'] ?? decoded['itemCode'] ?? '').toString();
//           itemName =
//               (decoded['ITEM_NAME'] ?? decoded['itemName'] ?? '').toString();
//           unitsPerBox = (decoded['UNITS_PER_BOX'] ??
//               decoded['unitsPerBox'] ??
//               '')
//               .toString();
//           perUnitPrice = (decoded['PER_UNIT_PRICE'] ??
//               decoded['perUnitPrice'] ??
//               '')
//               .toString();
//           dimension =
//               (decoded['DIMENSION'] ?? decoded['dimension'] ?? '').toString();
//           locator =
//               (decoded['LOCATOR'] ?? decoded['locator'] ?? '').toString();
//
//           return InvC15ScannedProduct(
//             id: DateTime.now().microsecondsSinceEpoch.toString(),
//             raw: raw,
//             itemCode: itemCode,
//             itemName: itemName,
//             unitsPerBox: unitsPerBox,
//             perUnitPrice: perUnitPrice,
//             dimension: dimension,
//             locator: locator,
//           );
//         }
//       } catch (_) {}
//     }
//
//     // 2) Smart split
//     final parts = _smartSplit(raw);
//
//     if (parts.isNotEmpty) itemCode = parts[0];
//     if (parts.length > 1) itemName = parts[1];
//     if (parts.length > 2) unitsPerBox = parts[2];
//     if (parts.length > 3) perUnitPrice = parts[3];
//     if (parts.length > 4) dimension = parts[4];
//     if (parts.length > 5) locator = parts[5];
//
//     return InvC15ScannedProduct(
//       id: DateTime.now().microsecondsSinceEpoch.toString(),
//       raw: raw,
//       itemCode: itemCode,
//       itemName: itemName,
//       unitsPerBox: unitsPerBox,
//       perUnitPrice: perUnitPrice,
//       dimension: dimension,
//       locator: locator,
//     );
//   }
//
//   static List<String> _smartSplit(String input) {
//     var s = input.replaceAll('\r', '').trim();
//
//     // literal "\n" => newline
//     s = s.replaceAll(r'\n', '\n');
//
//     // ASCII separators => newline
//     s = s
//         .replaceAll(String.fromCharCode(29), '\n')
//         .replaceAll(String.fromCharCode(30), '\n')
//         .replaceAll(String.fromCharCode(31), '\n');
//
//     // newline split
//     List<String> parts = s
//         .split('\n')
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//
//     if (parts.length >= 2) return parts;
//
//     // fallbacks
//     if (s.contains('|')) {
//       parts = s
//           .split(RegExp(r'\s*\|\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.length >= 2) return parts;
//     }
//
//     if (s.contains('\t')) {
//       parts = s
//           .split(RegExp(r'\s*\t\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.length >= 2) return parts;
//     }
//
//     if (s.contains(';')) {
//       parts = s
//           .split(RegExp(r'\s*;\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.length >= 2) return parts;
//     }
//
//     if (s.contains(',')) {
//       parts = s
//           .split(RegExp(r'\s*,\s*'))
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//       if (parts.length >= 2) return parts;
//     }
//
//     return parts.isEmpty ? [s] : parts;
//   }
// }
//
//
//
//
//
//
//










import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
// ✅ যদি সত্যিই সার্ভারে POST করো, এটা add করো:
// import 'package:http/http.dart' as http;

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

  final List<InvC15ScannedProduct> _products = [];

  bool _isSubmitting = false;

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

  Future<void> _scanAndAddProduct() async {
    final scanned = await buildScanner(context, _scannerController);
    if (!mounted) return;

    final raw = (scanned ?? '').toString().trim();
    if (raw.isEmpty) return;

    final product = InvC15ScannedProduct.fromInvC15Qr(raw);

    if (product.itemCode.isEmpty && product.itemName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid QR payload"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final exists = _products.any(
          (e) => e.itemCode == product.itemCode && e.locator == product.locator,
    );
    if (exists) {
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
        content: const Text("Product added"),
        backgroundColor: appTheme.primary,
      ),
    );
  }

  void _deleteAt(int index) {
    if (index < 0 || index >= _products.length) return;
    setState(() => _products.removeAt(index));
  }

  Future<void> _submit() async {
    // ✅ validation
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

    final payload = {
      "FROM_NAME": widget.fromName,
      "BUYER_NAME": _buyerNameController.text.trim(),
      "BUYER_EMAIL": _buyerEmailController.text.trim(),
      "PRODUCTS": _products.map((e) => e.toJson()).toList(),
    };

    setState(() => _isSubmitting = true);

    try {
      await _sendToServer(payload);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Data sent successfully"),
          backgroundColor: appTheme.primary,
        ),
      );

      // ✅ optional: clear after success
      // _buyerNameController.clear();
      // _buyerEmailController.clear();
      // setState(() => _products.clear());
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

  /// ✅ এখানে তোমার actual API call বসাবে
  Future<void> _sendToServer(Map<String, dynamic> payload) async {
    // এখন demo হিসেবে শুধু print
    debugPrint("INV-C16 SUBMIT PAYLOAD => ${jsonEncode(payload)}");

    // ✅ Example POST (যদি server endpoint থাকে)
    // final uri = Uri.parse("https://your-domain.com/api/inv-c16/submit");
    // final resp = await http.post(
    //   uri,
    //   headers: {"Content-Type": "application/json"},
    //   body: jsonEncode(payload),
    // );
    // if (resp.statusCode < 200 || resp.statusCode >= 300) {
    //   throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
    // }

    await Future.delayed(const Duration(milliseconds: 300));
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
                      qrType: "Product QR",
                      onPressed: _scanAndAddProduct,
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
                            const Icon(Icons.qr_code_2, size: 26),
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
                                    "Per Unit Price: ${p.perUnitPrice}",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Units/Box: ${p.unitsPerBox}  |  Locator: ${p.locator}",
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

              // ✅ SEND button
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
}

class InvC15ScannedProduct {
  final String id;
  final String raw;

  final String itemCode;
  final String itemName;
  final String unitsPerBox;
  final String perUnitPrice;
  final String dimension;
  final String locator;

  InvC15ScannedProduct({
    required this.id,
    required this.raw,
    required this.itemCode,
    required this.itemName,
    required this.unitsPerBox,
    required this.perUnitPrice,
    required this.dimension,
    required this.locator,
  });

  Map<String, dynamic> toJson() => {
    "ITEM_CODE": itemCode,
    "ITEM_NAME": itemName,
    "UNITS_PER_BOX": unitsPerBox,
    "PER_UNIT_PRICE": perUnitPrice,
    "DIMENSION": dimension,
    "LOCATOR": locator,
    "RAW": raw,
  };

  factory InvC15ScannedProduct.fromInvC15Qr(String raw) {
    String itemCode = '';
    String itemName = '';
    String unitsPerBox = '';
    String perUnitPrice = '';
    String dimension = '';
    String locator = '';

    final trimmed = raw.trim();
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          itemCode =
              (decoded['ITEM_CODE'] ?? decoded['itemCode'] ?? '').toString();
          itemName =
              (decoded['ITEM_NAME'] ?? decoded['itemName'] ?? '').toString();
          unitsPerBox =
              (decoded['UNITS_PER_BOX'] ?? decoded['unitsPerBox'] ?? '')
                  .toString();
          perUnitPrice =
              (decoded['PER_UNIT_PRICE'] ?? decoded['perUnitPrice'] ?? '')
                  .toString();
          dimension =
              (decoded['DIMENSION'] ?? decoded['dimension'] ?? '').toString();
          locator =
              (decoded['LOCATOR'] ?? decoded['locator'] ?? '').toString();

          return InvC15ScannedProduct(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            raw: raw,
            itemCode: itemCode,
            itemName: itemName,
            unitsPerBox: unitsPerBox,
            perUnitPrice: perUnitPrice,
            dimension: dimension,
            locator: locator,
          );
        }
      } catch (_) {}
    }

    final parts = _smartSplit(raw);

    if (parts.isNotEmpty) itemCode = parts[0];
    if (parts.length > 1) itemName = parts[1];
    if (parts.length > 2) unitsPerBox = parts[2];
    if (parts.length > 3) perUnitPrice = parts[3];
    if (parts.length > 4) dimension = parts[4];
    if (parts.length > 5) locator = parts[5];

    return InvC15ScannedProduct(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      raw: raw,
      itemCode: itemCode,
      itemName: itemName,
      unitsPerBox: unitsPerBox,
      perUnitPrice: perUnitPrice,
      dimension: dimension,
      locator: locator,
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

    if (parts.length >= 2) return parts;

    if (s.contains('|')) {
      parts = s
          .split(RegExp(r'\s*\|\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 2) return parts;
    }

    if (s.contains('\t')) {
      parts = s
          .split(RegExp(r'\s*\t\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 2) return parts;
    }

    if (s.contains(';')) {
      parts = s
          .split(RegExp(r'\s*;\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 2) return parts;
    }

    if (s.contains(',')) {
      parts = s
          .split(RegExp(r'\s*,\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 2) return parts;
    }

    return parts.isEmpty ? [s] : parts;
  }
}
