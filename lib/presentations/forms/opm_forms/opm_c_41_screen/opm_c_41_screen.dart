//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
//
// class OpmC41Screen extends StatelessWidget {
//   const OpmC41Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-41-SCREEN";
//   static const String routePath = "/OPM-C-41-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC41Body(fromName: fromName);
//   }
// }
//
// class _OpmC41Body extends StatefulWidget {
//   const _OpmC41Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC41Body> createState() => _OpmC41BodyState();
// }
//
// class _OpmC41BodyState extends State<_OpmC41Body> {
//   static const String _marketShopListApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/market-list";
//
//   final List<MarketInfo> _marketList = [];
//
//   MarketInfo? _selectedMarket;
//
//   bool _isLoadingMarket = false;
//   String? _marketError;
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadMarketAndShopList();
//     });
//   }
//
//   Future<void> _loadMarketAndShopList() async {
//     if (_isLoadingMarket) return;
//
//     setState(() {
//       _isLoadingMarket = true;
//       _marketError = null;
//       _selectedMarket = null;
//       _marketList.clear();
//     });
//
//     try {
//       final Uri uri = Uri.parse(_marketShopListApiUrl);
//
//       debugPrint("========== MARKET SHOP LIST GET API START ==========");
//       debugPrint("GET URL: $uri");
//
//       final http.Response response = await http
//           .get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Market Shop List Status Code: ${response.statusCode}");
//       debugPrint("Market Shop List Response Body: ${response.body}");
//       debugPrint("========== MARKET SHOP LIST GET API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Market shop list API returned empty response.");
//       }
//
//       final String responseText = response.body.trim().toLowerCase();
//
//       if (responseText.startsWith("<!doctype html") ||
//           responseText.startsWith("<html")) {
//         throw Exception(
//           "Server returned HTML error page. Please check ORDS GET API.",
//         );
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid market shop list API response format.");
//       }
//
//       final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Market shop list load failed.",
//         );
//       }
//
//       final dynamic rawList = decoded["market_list"];
//
//       final List<MarketInfo> markets = rawList is List
//           ? rawList
//           .where((item) => item is Map)
//           .toList()
//           .asMap()
//           .entries
//           .map((entry) {
//         return MarketInfo.fromJson(
//           Map<String, dynamic>.from(entry.value as Map),
//           fallbackId: entry.key + 1,
//         );
//       })
//           .where((item) => item.marketName.trim().isNotEmpty)
//           .toList()
//           : <MarketInfo>[];
//
//       if (!mounted) return;
//
//       setState(() {
//         _marketList
//           ..clear()
//           ..addAll(markets);
//       });
//
//       debugPrint("Loaded Market Count: ${_marketList.length}");
//     } catch (e, s) {
//       debugPrint("MARKET SHOP LIST API ERROR => $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _marketError = e.toString();
//       });
//
//       _showSnackBar("Market list load failed: $e");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoadingMarket = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _openProductEntryBottomSheet(ShopInfo shop) async {
//     final MarketInfo? selectedMarket = _selectedMarket;
//
//     if (selectedMarket == null) {
//       _showSnackBar("Please select market first");
//       return;
//     }
//
//     final ProductEntryInput? result =
//     await showModalBottomSheet<ProductEntryInput>(
//       context: context,
//       isScrollControlled: true,
//       useSafeArea: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(20),
//         ),
//       ),
//       builder: (_) {
//         return ProductEntryBottomSheet(
//           selectedMarket: selectedMarket,
//           selectedShop: shop,
//         );
//       },
//     );
//
//     if (result == null || !mounted) return;
//
//     final Map<String, dynamic> entryData = {
//       "market_name": selectedMarket.marketName,
//       "market_detail": selectedMarket.fullAddress,
//       "shop_name": shop.shopName,
//       "shop_address": shop.address,
//       "owner_name": shop.ownerName,
//       "contact_number": shop.contactNumber,
//       "product_name": result.productName,
//       "company_name": result.companyName,
//       "market_size": result.marketSize,
//       "market_share": result.marketShare,
//     };
//
//     debugPrint("========== PRODUCT ENTRY DATA ==========");
//     debugPrint(const JsonEncoder.withIndent("  ").convert(entryData));
//     debugPrint("========== PRODUCT ENTRY DATA END ==========");
//
//     _showSnackBar("Product entry added successfully.");
//   }
//
//   void _showSnackBar(String message) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message)),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final List<ShopInfo> selectedShopList =
//         _selectedMarket?.shopList ?? <ShopInfo>[];
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: "opm 41${widget.fromName}"),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Column(
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: DropdownButtonFormField<MarketInfo>(
//                       value: _selectedMarket,
//                       isExpanded: true,
//                       decoration: _inputDecoration(
//                         label: "Select Market",
//                         hintText: _isLoadingMarket
//                             ? "Market loading..."
//                             : "select Market",
//                       ),
//                       items: _marketList.map((market) {
//                         return DropdownMenuItem<MarketInfo>(
//                           value: market,
//                           child: Text(
//                             market.marketTitle,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         );
//                       }).toList(),
//                       onChanged: (_isLoadingMarket || _marketList.isEmpty)
//                           ? null
//                           : (value) {
//                         setState(() {
//                           _selectedMarket = value;
//                         });
//                       },
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   IconButton.filled(
//                     tooltip: "Reload Market List",
//                     style: IconButton.styleFrom(
//                       foregroundColor: Colors.white,
//                     ),
//                     onPressed: _isLoadingMarket ? null : _loadMarketAndShopList,
//                     icon: _isLoadingMarket
//                         ? const SizedBox(
//                       height: 18,
//                       width: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                         : const Icon(Icons.refresh),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               if (_isLoadingMarket)
//                 const Expanded(
//                   child: Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         CircularProgressIndicator(strokeWidth: 2),
//                         SizedBox(height: 12),
//                         Text("Market list loading..."),
//                       ],
//                     ),
//                   ),
//                 )
//               else if (_marketError != null)
//                 Expanded(
//                   child: Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           Icons.error_outline,
//                           color: Colors.red,
//                           size: 36,
//                         ),
//                         SizedBox(height: 8),
//                         Padding(
//                           padding: EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             "Market load failed.",
//                             textAlign: TextAlign.center,
//                             style: TextStyle(color: Colors.red),
//                           ),
//                         ),
//                         SizedBox(height: 12),
//                       ],
//                     ),
//                   ),
//                 )
//               else if (_selectedMarket == null)
//                   Expanded(
//                     child: Center(
//                       child: Text(
//                         _marketList.isEmpty
//                             ? "No market found."
//                             : "Please select market.",
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(fontSize: 15),
//                       ),
//                     ),
//                   )
//                 else ...[
//                     _MarketDetailsCard(market: _selectedMarket!),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             "Shop List (${selectedShopList.length})",
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Expanded(
//                       child: selectedShopList.isEmpty
//                           ? const Center(
//                         child: Text(
//                           "No retailer is available in this market",
//                           textAlign: TextAlign.center,
//                         ),
//                       )
//                           : ListView.builder(
//                         keyboardDismissBehavior:
//                         ScrollViewKeyboardDismissBehavior.onDrag,
//                         itemCount: selectedShopList.length,
//                         itemBuilder: (context, index) {
//                           final ShopInfo shop = selectedShopList[index];
//
//                           return Card(
//                             margin: const EdgeInsets.only(bottom: 10),
//                             child: ListTile(
//                               onTap: () => _openProductEntryBottomSheet(shop),
//                               leading: CircleAvatar(
//                                 child: Text("${index + 1}"),
//                               ),
//                               title: Text(
//                                 shop.shopName,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                               subtitle: Padding(
//                                 padding: const EdgeInsets.only(top: 4),
//                                 child: Column(
//                                   crossAxisAlignment:
//                                   CrossAxisAlignment.start,
//                                   children: [
//                                     if (shop.ownerName.trim().isNotEmpty)
//                                       Text("Owner: ${shop.ownerName}"),
//                                     if (shop.contactNumber.trim().isNotEmpty)
//                                       Text("Contact: ${shop.contactNumber}"),
//                                     if (shop.address.trim().isNotEmpty)
//                                       Text("Address: ${shop.address}"),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       "Tap to add product market size",
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.green.shade700,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               trailing: const Icon(Icons.chevron_right),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   InputDecoration _inputDecoration({
//     required String label,
//     String? hintText,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       hintText: hintText,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       contentPadding: const EdgeInsets.symmetric(
//         horizontal: 12,
//         vertical: 12,
//       ),
//     );
//   }
// }
//
// class ProductEntryBottomSheet extends StatefulWidget {
//   const ProductEntryBottomSheet({
//     super.key,
//     required this.selectedMarket,
//     required this.selectedShop,
//   });
//
//   final MarketInfo selectedMarket;
//   final ShopInfo selectedShop;
//
//   @override
//   State<ProductEntryBottomSheet> createState() =>
//       _ProductEntryBottomSheetState();
// }
//
// class _ProductEntryBottomSheetState extends State<ProductEntryBottomSheet> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   late final TextEditingController _productNameController;
//   late final TextEditingController _companyNameController;
//   late final TextEditingController _marketSizeController;
//   late final TextEditingController _marketShareController;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _productNameController = TextEditingController();
//     _companyNameController = TextEditingController();
//     _marketSizeController = TextEditingController();
//     _marketShareController = TextEditingController();
//   }
//
//   @override
//   void dispose() {
//     _productNameController.dispose();
//     _companyNameController.dispose();
//     _marketSizeController.dispose();
//     _marketShareController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final MediaQueryData mediaQuery = MediaQuery.of(context);
//
//     final double keyboardBottom = mediaQuery.viewInsets.bottom;
//     final double systemBottom = mediaQuery.viewPadding.bottom;
//
//     final double bottomPadding = keyboardBottom > 0
//         ? keyboardBottom + 16
//         : systemBottom + 20;
//
//     return Padding(
//       padding: EdgeInsets.only(
//         left: 16,
//         right: 16,
//         top: 14,
//         bottom: bottomPadding,
//       ),
//       child: Form(
//         key: _formKey,
//         child: SingleChildScrollView(
//           keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Center(
//                 child: Container(
//                   height: 4,
//                   width: 42,
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade400,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       "Product Market Entry",
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () {
//                       FocusScope.of(context).unfocus();
//                       Navigator.pop(context);
//                     },
//                     icon: const Icon(Icons.close),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 "Market: ${widget.selectedMarket.marketName}",
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey.shade700,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               Text(
//                 "Shop: ${widget.selectedShop.shopName}",
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey.shade700,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _productNameController,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Product Name",
//                   hintText: "Example: RFL Chair",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _companyNameController,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Company Name",
//                   hintText: "Example: PRAN RFL",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _marketSizeController,
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Market Size",
//                   hintText: "Example: 1000",
//                 ),
//                 validator: _numberValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _marketShareController,
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 textInputAction: TextInputAction.done,
//                 decoration: _inputDecoration(
//                   label: "Market Share",
//                   hintText: "Example: 20",
//                 ),
//                 validator: _numberValidator,
//               ),
//               const SizedBox(height: 18),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () {
//                         FocusScope.of(context).unfocus();
//                         Navigator.pop(context);
//                       },
//                       child: const Text("Cancel"),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         foregroundColor: Colors.white,
//                         backgroundColor: Colors.green,
//                       ),
//                       onPressed: () {
//                         if (!(_formKey.currentState?.validate() ?? false)) {
//                           return;
//                         }
//
//                         FocusScope.of(context).unfocus();
//
//                         final ProductEntryInput input = ProductEntryInput(
//                           productName: _productNameController.text.trim(),
//                           companyName: _companyNameController.text.trim(),
//                           marketSize: _marketSizeController.text.trim(),
//                           marketShare: _marketShareController.text.trim(),
//                         );
//
//                         Navigator.pop(context, input);
//                       },
//                       icon: const Icon(Icons.save),
//                       label: const Text(
//                         "Save",
//                         style: TextStyle(
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   String? _requiredValidator(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return "This field is required";
//     }
//
//     return null;
//   }
//
//   String? _numberValidator(String? value) {
//     final String text = value?.trim() ?? "";
//
//     if (text.isEmpty) {
//       return "This field is required";
//     }
//
//     final double? number = double.tryParse(text.replaceAll(",", ""));
//
//     if (number == null) {
//       return "Enter valid number";
//     }
//
//     if (number < 0) {
//       return "Negative value not allowed";
//     }
//
//     return null;
//   }
//
//   InputDecoration _inputDecoration({
//     required String label,
//     String? hintText,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       hintText: hintText,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       contentPadding: const EdgeInsets.symmetric(
//         horizontal: 12,
//         vertical: 12,
//       ),
//     );
//   }
// }
//
// class _MarketDetailsCard extends StatelessWidget {
//   const _MarketDetailsCard({required this.market});
//
//   final MarketInfo market;
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           children: [
//             const Icon(Icons.location_on_outlined),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     market.marketName,
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                   if (market.fullAddress.trim().isNotEmpty) ...[
//                     const SizedBox(height: 4),
//                     Text("Market Detail: ${market.fullAddress}"),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class MarketInfo {
//   MarketInfo({
//     required this.id,
//     required this.marketName,
//     required this.fullAddress,
//     List<ShopInfo>? shopList,
//   }) : shopList = shopList ?? <ShopInfo>[];
//
//   final int id;
//   final String marketName;
//   final String fullAddress;
//   final List<ShopInfo> shopList;
//
//   String get marketTitle {
//     final List<String> parts = [];
//
//     if (marketName.trim().isNotEmpty) {
//       parts.add(marketName.trim());
//     }
//
//     if (fullAddress.trim().isNotEmpty) {
//       parts.add(fullAddress.trim());
//     }
//
//     return parts.join(" - ");
//   }
//
//   factory MarketInfo.fromJson(
//       Map<String, dynamic> json, {
//         int fallbackId = 0,
//       }) {
//     final dynamic rawShopList =
//         json["shop_list"] ?? json["shopList"] ?? json["shops"];
//
//     final List<ShopInfo> shops = rawShopList is List
//         ? rawShopList
//         .where((item) => item is Map)
//         .toList()
//         .asMap()
//         .entries
//         .map((entry) {
//       return ShopInfo.fromJson(
//         Map<String, dynamic>.from(entry.value as Map),
//         fallbackId: entry.key + 1,
//       );
//     })
//         .where((item) => item.shopName.trim().isNotEmpty)
//         .toList()
//         : <ShopInfo>[];
//
//     return MarketInfo(
//       id: int.tryParse(
//         json["market_id"]?.toString() ??
//             json["MARKET_ID"]?.toString() ??
//             json["id"]?.toString() ??
//             "",
//       ) ??
//           fallbackId,
//       marketName: json["market_name"]?.toString() ??
//           json["MARKET_NAME"]?.toString() ??
//           json["marketName"]?.toString() ??
//           "",
//       fullAddress: json["market_detail"]?.toString() ??
//           json["MARKET_DETAIL"]?.toString() ??
//           json["fullAddress"]?.toString() ??
//           "",
//       shopList: shops,
//     );
//   }
// }
//
// class ShopInfo {
//   const ShopInfo({
//     required this.id,
//     required this.marketId,
//     required this.shopName,
//     required this.ownerName,
//     required this.contactNumber,
//     required this.address,
//   });
//
//   final int id;
//   final int marketId;
//   final String shopName;
//   final String ownerName;
//   final String contactNumber;
//   final String address;
//
//   factory ShopInfo.fromJson(
//       Map<String, dynamic> json, {
//         int fallbackId = 0,
//       }) {
//     return ShopInfo(
//       id: int.tryParse(
//         json["id"]?.toString() ??
//             json["shop_id"]?.toString() ??
//             json["shopId"]?.toString() ??
//             json["SHOP_ID"]?.toString() ??
//             "",
//       ) ??
//           fallbackId,
//       marketId: int.tryParse(
//         json["market_id"]?.toString() ??
//             json["marketId"]?.toString() ??
//             json["MARKET_ID"]?.toString() ??
//             "",
//       ) ??
//           0,
//       shopName: json["shop_name"]?.toString() ??
//           json["shopName"]?.toString() ??
//           json["SHOP_NAME"]?.toString() ??
//           "",
//       ownerName: json["owner_name"]?.toString() ??
//           json["ownerName"]?.toString() ??
//           json["OWNER_NAME"]?.toString() ??
//           "",
//       contactNumber: json["contact_number"]?.toString() ??
//           json["contactNumber"]?.toString() ??
//           json["CONTACT_NUMBER"]?.toString() ??
//           "",
//       address: json["shop_address"]?.toString() ??
//           json["shopAddress"]?.toString() ??
//           json["address"]?.toString() ??
//           json["SHOP_ADDRESS"]?.toString() ??
//           "",
//     );
//   }
// }
//
// class ProductEntryInput {
//   const ProductEntryInput({
//     required this.productName,
//     required this.companyName,
//     required this.marketSize,
//     required this.marketShare,
//   });
//
//   final String productName;
//   final String companyName;
//   final String marketSize;
//   final String marketShare;
// }









import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

class OpmC41Screen extends StatelessWidget {
  const OpmC41Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-41-SCREEN";
  static const String routePath = "/OPM-C-41-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC41Body(fromName: fromName);
  }
}

class _OpmC41Body extends StatefulWidget {
  const _OpmC41Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC41Body> createState() => _OpmC41BodyState();
}

class _OpmC41BodyState extends State<_OpmC41Body> {
  static const String _marketShopListApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/market-list";

  static const String _shopProductSaveApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/shop";

  static const int _createdByUserId = 506618;

  final List<MarketInfo> _marketList = [];

  MarketInfo? _selectedMarket;

  bool _isLoadingMarket = false;
  bool _isSavingProduct = false;
  bool _isProgressDialogShowing = false;

  String? _marketError;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMarketAndShopList();
    });
  }

  Future<void> _loadMarketAndShopList() async {
    if (_isLoadingMarket) return;

    setState(() {
      _isLoadingMarket = true;
      _marketError = null;
      _selectedMarket = null;
      _marketList.clear();
    });

    try {
      final Uri uri = Uri.parse(_marketShopListApiUrl);

      debugPrint("========== MARKET SHOP LIST GET API START ==========");
      debugPrint("GET URL: $uri");

      final http.Response response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Market Shop List Status Code: ${response.statusCode}");
      debugPrint("Market Shop List Response Body: ${response.body}");
      debugPrint("========== MARKET SHOP LIST GET API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Market shop list API returned empty response.");
      }

      final String responseText = response.body.trim().toLowerCase();

      if (responseText.startsWith("<!doctype html") ||
          responseText.startsWith("<html")) {
        throw Exception(
          "Server returned HTML error page. Please check ORDS GET API.",
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid market shop list API response format.");
      }

      final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Market shop list load failed.",
        );
      }

      final dynamic rawList = decoded["market_list"];

      final List<MarketInfo> markets = rawList is List
          ? rawList
          .where((item) => item is Map)
          .toList()
          .asMap()
          .entries
          .map((entry) {
        return MarketInfo.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
          fallbackId: entry.key + 1,
        );
      })
          .where((item) => item.marketName.trim().isNotEmpty)
          .toList()
          : <MarketInfo>[];

      if (!mounted) return;

      setState(() {
        _marketList
          ..clear()
          ..addAll(markets);
      });

      debugPrint("Loaded Market Count: ${_marketList.length}");
    } catch (e, s) {
      debugPrint("MARKET SHOP LIST API ERROR => $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _marketError = e.toString();
      });

      _showSnackBar("Market list load failed: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMarket = false;
        });
      }
    }
  }

  Future<void> _openProductEntryBottomSheet(ShopInfo shop) async {
    final MarketInfo? selectedMarket = _selectedMarket;

    if (selectedMarket == null) {
      _showSnackBar("Please select market first");
      return;
    }

    final ProductEntryInput? result =
    await showModalBottomSheet<ProductEntryInput>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) {
        return ProductEntryBottomSheet(
          selectedMarket: selectedMarket,
          selectedShop: shop,
        );
      },
    );

    if (result == null || !mounted) return;

    await _saveShopProductData(
      selectedMarket: selectedMarket,
      shop: shop,
      input: result,
    );
  }

  Future<void> _saveShopProductData({
    required MarketInfo selectedMarket,
    required ShopInfo shop,
    required ProductEntryInput input,
  }) async {
    if (_isSavingProduct) return;

    if (shop.id <= 0) {
      _showSnackBar("Invalid shop id. Please reload market list.");
      return;
    }

    setState(() {
      _isSavingProduct = true;
    });

    _showProgressDialog("Product data saving...");

    try {
      final Uri uri = Uri.parse(_shopProductSaveApiUrl);

      final Map<String, dynamic> payload = {
        "shopId": shop.id,
        "productName": input.productName,
        "marketSize": _parseNumberForJson(input.marketSize),
        "marketShare": _parseNumberForJson(input.marketShare),
        "remarks": _buildRemarks(input),
        "activeFlag": "Y",
        "createdBy": _createdByUserId,
      };

      debugPrint("========== SHOP PRODUCT SAVE PUT API START ==========");
      debugPrint("PUT URL: $uri");
      debugPrint("PUT BODY:");
      debugPrint(const JsonEncoder.withIndent("  ").convert(payload));

      final http.Response response = await http
          .put(
        uri,
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Shop Product Save Status Code: ${response.statusCode}");
      debugPrint("Shop Product Save Response Body: ${response.body}");
      debugPrint("========== SHOP PRODUCT SAVE PUT API END ==========");

      _hideProgressDialog();

      if (response.body.trim().isEmpty) {
        throw Exception("Shop product save API returned empty response.");
      }

      final String responseText = response.body.trim().toLowerCase();

      if (responseText.startsWith("<!doctype html") ||
          responseText.startsWith("<html")) {
        throw Exception(
          "Server returned HTML error page. Please check ORDS PUT API.",
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final Map<String, dynamic> responseMap = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{
        "raw_response": decoded.toString(),
      };

      final String apiStatusCode =
          responseMap["status_code"]?.toString() ??
              responseMap["statusCode"]?.toString() ??
              "";

      final String returnStatus =
          responseMap["return_status"]?.toString().toUpperCase() ??
              responseMap["returnStatus"]?.toString().toUpperCase() ??
              "";

      final bool failedByHttp =
          response.statusCode < 200 || response.statusCode >= 300;

      final bool failedByApi =
          (apiStatusCode.isNotEmpty && apiStatusCode != "200") ||
              returnStatus == "E";

      if (failedByHttp || failedByApi) {
        throw Exception(
          responseMap["error_message"]?.toString() ??
              responseMap["message"]?.toString() ??
              "Shop product save failed.",
        );
      }

      if (!mounted) return;

      await _showApiResponseDialog(
        title: "Success",
        isSuccess: true,
        message: responseMap["message"]?.toString() ??
            "Product data saved successfully.",
        details: responseMap,
      );

      _showSnackBar("Product data saved successfully.");
    } catch (e, s) {
      debugPrint("SHOP PRODUCT SAVE API ERROR => $e");
      debugPrint("$s");

      _hideProgressDialog();

      if (!mounted) return;

      await _showApiResponseDialog(
        title: "Save Failed",
        isSuccess: false,
        message: e.toString().replaceFirst("Exception: ", ""),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingProduct = false;
        });
      }
    }
  }

  String _buildRemarks(ProductEntryInput input) {
    final List<String> parts = [];

    if (input.companyName.trim().isNotEmpty) {
      parts.add("Company: ${input.companyName.trim()}");
    }

    if (input.remarks.trim().isNotEmpty) {
      parts.add(input.remarks.trim());
    }

    return parts.join(" | ");
  }

  num _parseNumberForJson(String value) {
    final String cleanValue = value.trim().replaceAll(",", "");
    final double number = double.parse(cleanValue);

    if (number == number.truncateToDouble()) {
      return number.toInt();
    }

    return number;
  }

  void _showProgressDialog(String message) {
    if (!mounted || _isProgressDialogShowing) return;

    _isProgressDialogShowing = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            content: Row(
              children: [
                const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).then((_) {
      _isProgressDialogShowing = false;
    });
  }

  void _hideProgressDialog() {
    if (!mounted || !_isProgressDialogShowing) return;

    Navigator.of(context, rootNavigator: true).pop();
    _isProgressDialogShowing = false;
  }

  Future<void> _showApiResponseDialog({
    required String title,
    required bool isSuccess,
    required String message,
    Map<String, dynamic>? details,
  }) async {
    if (!mounted) return;

    final String detailsText = details == null
        ? ""
        : const JsonEncoder.withIndent("  ").convert(details);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                color: isSuccess ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                if (detailsText.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      detailsText,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: "monospace",
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ShopInfo> selectedShopList =
        _selectedMarket?.shopList ?? <ShopInfo>[];

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opm 41${widget.fromName}"),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<MarketInfo>(
                      value: _selectedMarket,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: "Select Market",
                        hintText: _isLoadingMarket
                            ? "Market loading..."
                            : "select Market",
                      ),
                      items: _marketList.map((market) {
                        return DropdownMenuItem<MarketInfo>(
                          value: market,
                          child: Text(
                            market.marketTitle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (_isLoadingMarket || _marketList.isEmpty)
                          ? null
                          : (value) {
                        setState(() {
                          _selectedMarket = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: "Reload Market List",
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _isLoadingMarket ? null : _loadMarketAndShopList,
                    icon: _isLoadingMarket
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (_isSavingProduct) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(minHeight: 2),
              ],
              const SizedBox(height: 12),
              if (_isLoadingMarket)
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(strokeWidth: 2),
                        SizedBox(height: 12),
                        Text("Market list loading..."),
                      ],
                    ),
                  ),
                )
              else if (_marketError != null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 36,
                        ),
                        SizedBox(height: 8),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            "Market load failed.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                        SizedBox(height: 12),
                      ],
                    ),
                  ),
                )
              else if (_selectedMarket == null)
                  Expanded(
                    child: Center(
                      child: Text(
                        _marketList.isEmpty
                            ? "No market found."
                            : "Please select market.",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  )
                else ...[
                    _MarketDetailsCard(market: _selectedMarket!),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Shop List (${selectedShopList.length})",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: selectedShopList.isEmpty
                          ? const Center(
                        child: Text(
                          "No retailer is available in this market",
                          textAlign: TextAlign.center,
                        ),
                      )
                          : ListView.builder(
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: selectedShopList.length,
                        itemBuilder: (context, index) {
                          final ShopInfo shop = selectedShopList[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              onTap: _isSavingProduct
                                  ? null
                                  : () => _openProductEntryBottomSheet(shop),
                              leading: CircleAvatar(
                                child: Text("${index + 1}"),
                              ),
                              title: Text(
                                shop.shopName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    if (shop.ownerName.trim().isNotEmpty)
                                      Text("Owner: ${shop.ownerName}"),
                                    if (shop.contactNumber.trim().isNotEmpty)
                                      Text("Contact: ${shop.contactNumber}"),
                                    if (shop.address.trim().isNotEmpty)
                                      Text("Address: ${shop.address}"),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Tap to add product market size",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
    );
  }
}

class ProductEntryBottomSheet extends StatefulWidget {
  const ProductEntryBottomSheet({
    super.key,
    required this.selectedMarket,
    required this.selectedShop,
  });

  final MarketInfo selectedMarket;
  final ShopInfo selectedShop;

  @override
  State<ProductEntryBottomSheet> createState() =>
      _ProductEntryBottomSheetState();
}

class _ProductEntryBottomSheetState extends State<ProductEntryBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _productNameController;
  late final TextEditingController _companyNameController;
  late final TextEditingController _marketSizeController;
  late final TextEditingController _marketShareController;
  late final TextEditingController _remarksController;

  @override
  void initState() {
    super.initState();

    _productNameController = TextEditingController();
    _companyNameController = TextEditingController();
    _marketSizeController = TextEditingController();
    _marketShareController = TextEditingController();
    _remarksController = TextEditingController();
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _companyNameController.dispose();
    _marketSizeController.dispose();
    _marketShareController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);

    final double keyboardBottom = mediaQuery.viewInsets.bottom;
    final double systemBottom = mediaQuery.viewPadding.bottom;

    final double bottomPadding =
    keyboardBottom > 0 ? keyboardBottom + 16 : systemBottom + 20;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 14,
        bottom: bottomPadding,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 42,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Product Market Entry",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Market: ${widget.selectedMarket.marketName}",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "Shop: ${widget.selectedShop.shopName}",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _productNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Product Name",
                  hintText: "Example: PRAN Milk",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _companyNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Company Name",
                  hintText: "Example: PRAN RFL",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _marketSizeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Market Size",
                  hintText: "Example: 120000",
                ),
                validator: _numberValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _marketShareController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Market Share",
                  hintText: "Example: 12000",
                ),
                validator: _numberValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration(
                  label: "Remarks",
                  hintText: "Example: Test entry",
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        Navigator.pop(context);
                      },
                      child: const Text("Cancel"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }

                        FocusScope.of(context).unfocus();

                        final ProductEntryInput input = ProductEntryInput(
                          productName: _productNameController.text.trim(),
                          companyName: _companyNameController.text.trim(),
                          marketSize: _marketSizeController.text.trim(),
                          marketShare: _marketShareController.text.trim(),
                          remarks: _remarksController.text.trim(),
                        );

                        Navigator.pop(context, input);
                      },
                      icon: const Icon(Icons.save),
                      label: const Text(
                        "Save",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "This field is required";
    }

    return null;
  }

  String? _numberValidator(String? value) {
    final String text = value?.trim() ?? "";

    if (text.isEmpty) {
      return "This field is required";
    }

    final double? number = double.tryParse(text.replaceAll(",", ""));

    if (number == null) {
      return "Enter valid number";
    }

    if (number < 0) {
      return "Negative value not allowed";
    }

    return null;
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
    );
  }
}

class _MarketDetailsCard extends StatelessWidget {
  const _MarketDetailsCard({required this.market});

  final MarketInfo market;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    market.marketName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (market.fullAddress.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text("Market Detail: ${market.fullAddress}"),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MarketInfo {
  MarketInfo({
    required this.id,
    required this.marketName,
    required this.fullAddress,
    List<ShopInfo>? shopList,
  }) : shopList = shopList ?? <ShopInfo>[];

  final int id;
  final String marketName;
  final String fullAddress;
  final List<ShopInfo> shopList;

  String get marketTitle {
    final List<String> parts = [];

    if (marketName.trim().isNotEmpty) {
      parts.add(marketName.trim());
    }

    if (fullAddress.trim().isNotEmpty) {
      parts.add(fullAddress.trim());
    }

    return parts.join(" - ");
  }

  factory MarketInfo.fromJson(
      Map<String, dynamic> json, {
        int fallbackId = 0,
      }) {
    final dynamic rawShopList =
        json["shop_list"] ?? json["shopList"] ?? json["shops"];

    final List<ShopInfo> shops = rawShopList is List
        ? rawShopList
        .where((item) => item is Map)
        .toList()
        .asMap()
        .entries
        .map((entry) {
      return ShopInfo.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
        fallbackId: entry.key + 1,
      );
    })
        .where((item) => item.shopName.trim().isNotEmpty)
        .toList()
        : <ShopInfo>[];

    return MarketInfo(
      id: int.tryParse(
        json["market_id"]?.toString() ??
            json["MARKET_ID"]?.toString() ??
            json["id"]?.toString() ??
            "",
      ) ??
          fallbackId,
      marketName: json["market_name"]?.toString() ??
          json["MARKET_NAME"]?.toString() ??
          json["marketName"]?.toString() ??
          "",
      fullAddress: json["market_detail"]?.toString() ??
          json["MARKET_DETAIL"]?.toString() ??
          json["fullAddress"]?.toString() ??
          "",
      shopList: shops,
    );
  }
}

class ShopInfo {
  const ShopInfo({
    required this.id,
    required this.marketId,
    required this.shopName,
    required this.ownerName,
    required this.contactNumber,
    required this.address,
  });

  final int id;
  final int marketId;
  final String shopName;
  final String ownerName;
  final String contactNumber;
  final String address;

  factory ShopInfo.fromJson(
      Map<String, dynamic> json, {
        int fallbackId = 0,
      }) {
    return ShopInfo(
      id: int.tryParse(
        json["id"]?.toString() ??
            json["shop_id"]?.toString() ??
            json["shopId"]?.toString() ??
            json["SHOP_ID"]?.toString() ??
            "",
      ) ??
          fallbackId,
      marketId: int.tryParse(
        json["market_id"]?.toString() ??
            json["marketId"]?.toString() ??
            json["MARKET_ID"]?.toString() ??
            "",
      ) ??
          0,
      shopName: json["shop_name"]?.toString() ??
          json["shopName"]?.toString() ??
          json["SHOP_NAME"]?.toString() ??
          "",
      ownerName: json["owner_name"]?.toString() ??
          json["ownerName"]?.toString() ??
          json["OWNER_NAME"]?.toString() ??
          "",
      contactNumber: json["contact_number"]?.toString() ??
          json["contactNumber"]?.toString() ??
          json["CONTACT_NUMBER"]?.toString() ??
          "",
      address: json["shop_address"]?.toString() ??
          json["shopAddress"]?.toString() ??
          json["address"]?.toString() ??
          json["SHOP_ADDRESS"]?.toString() ??
          "",
    );
  }
}

class ProductEntryInput {
  const ProductEntryInput({
    required this.productName,
    required this.companyName,
    required this.marketSize,
    required this.marketShare,
    required this.remarks,
  });

  final String productName;
  final String companyName;
  final String marketSize;
  final String marketShare;
  final String remarks;
}