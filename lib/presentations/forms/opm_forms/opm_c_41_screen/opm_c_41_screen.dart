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
//   static const String _shopProductSaveApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/shop";
//
//   static const int _createdByUserId = 506618;
//
//   final List<MarketInfo> _marketList = [];
//
//   MarketInfo? _selectedMarket;
//
//   bool _isLoadingMarket = false;
//   bool _isSavingProduct = false;
//   bool _isProgressDialogShowing = false;
//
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
//     await _saveShopProductData(
//       selectedMarket: selectedMarket,
//       shop: shop,
//       input: result,
//     );
//   }
//
//   Future<void> _saveShopProductData({
//     required MarketInfo selectedMarket,
//     required ShopInfo shop,
//     required ProductEntryInput input,
//   }) async {
//     if (_isSavingProduct) return;
//
//     if (shop.id <= 0) {
//       _showSnackBar("Invalid shop id. Please reload market list.");
//       return;
//     }
//
//     setState(() {
//       _isSavingProduct = true;
//     });
//
//     _showProgressDialog("Product data saving...");
//
//     try {
//       final Uri uri = Uri.parse(_shopProductSaveApiUrl);
//
//       final Map<String, dynamic> payload = {
//         "shopId": shop.id,
//         "productName": input.productName,
//         "marketSize": _parseNumberForJson(input.marketSize),
//         "marketShare": _parseNumberForJson(input.marketShare),
//         "remarks": _buildRemarks(input),
//         "activeFlag": "Y",
//         "createdBy": _createdByUserId,
//       };
//
//       debugPrint("========== SHOP PRODUCT SAVE PUT API START ==========");
//       debugPrint("PUT URL: $uri");
//       debugPrint("PUT BODY:");
//       debugPrint(const JsonEncoder.withIndent("  ").convert(payload));
//
//       final http.Response response = await http
//           .put(
//         uri,
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(payload),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Shop Product Save Status Code: ${response.statusCode}");
//       debugPrint("Shop Product Save Response Body: ${response.body}");
//       debugPrint("========== SHOP PRODUCT SAVE PUT API END ==========");
//
//       _hideProgressDialog();
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Shop product save API returned empty response.");
//       }
//
//       final String responseText = response.body.trim().toLowerCase();
//
//       if (responseText.startsWith("<!doctype html") ||
//           responseText.startsWith("<html")) {
//         throw Exception(
//           "Server returned HTML error page. Please check ORDS PUT API.",
//         );
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       final Map<String, dynamic> responseMap = decoded is Map
//           ? Map<String, dynamic>.from(decoded)
//           : <String, dynamic>{
//         "raw_response": decoded.toString(),
//       };
//
//       final String apiStatusCode =
//           responseMap["status_code"]?.toString() ??
//               responseMap["statusCode"]?.toString() ??
//               "";
//
//       final String returnStatus =
//           responseMap["return_status"]?.toString().toUpperCase() ??
//               responseMap["returnStatus"]?.toString().toUpperCase() ??
//               "";
//
//       final bool failedByHttp =
//           response.statusCode < 200 || response.statusCode >= 300;
//
//       final bool failedByApi =
//           (apiStatusCode.isNotEmpty && apiStatusCode != "200") ||
//               returnStatus == "E";
//
//       if (failedByHttp || failedByApi) {
//         throw Exception(
//           responseMap["error_message"]?.toString() ??
//               responseMap["message"]?.toString() ??
//               "Shop product save failed.",
//         );
//       }
//
//       if (!mounted) return;
//
//       await _showApiResponseDialog(
//         title: "Success",
//         isSuccess: true,
//         message: responseMap["message"]?.toString() ??
//             "Product data saved successfully.",
//         details: responseMap,
//       );
//
//       _showSnackBar("Product data saved successfully.");
//     } catch (e, s) {
//       debugPrint("SHOP PRODUCT SAVE API ERROR => $e");
//       debugPrint("$s");
//
//       _hideProgressDialog();
//
//       if (!mounted) return;
//
//       await _showApiResponseDialog(
//         title: "Save Failed",
//         isSuccess: false,
//         message: e.toString().replaceFirst("Exception: ", ""),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSavingProduct = false;
//         });
//       }
//     }
//   }
//
//   String _buildRemarks(ProductEntryInput input) {
//     final List<String> parts = [];
//
//     if (input.companyName.trim().isNotEmpty) {
//       parts.add("Company: ${input.companyName.trim()}");
//     }
//
//     if (input.remarks.trim().isNotEmpty) {
//       parts.add(input.remarks.trim());
//     }
//
//     return parts.join(" | ");
//   }
//
//   num _parseNumberForJson(String value) {
//     final String cleanValue = value.trim().replaceAll(",", "");
//     final double number = double.parse(cleanValue);
//
//     if (number == number.truncateToDouble()) {
//       return number.toInt();
//     }
//
//     return number;
//   }
//
//   void _showProgressDialog(String message) {
//     if (!mounted || _isProgressDialogShowing) return;
//
//     _isProgressDialogShowing = true;
//
//     showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) {
//         return WillPopScope(
//           onWillPop: () async => false,
//           child: AlertDialog(
//             content: Row(
//               children: [
//                 const SizedBox(
//                   height: 24,
//                   width: 24,
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Text(
//                     message,
//                     style: const TextStyle(fontWeight: FontWeight.w600),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     ).then((_) {
//       _isProgressDialogShowing = false;
//     });
//   }
//
//   void _hideProgressDialog() {
//     if (!mounted || !_isProgressDialogShowing) return;
//
//     Navigator.of(context, rootNavigator: true).pop();
//     _isProgressDialogShowing = false;
//   }
//
//   Future<void> _showApiResponseDialog({
//     required String title,
//     required bool isSuccess,
//     required String message,
//     Map<String, dynamic>? details,
//   }) async {
//     if (!mounted) return;
//
//     final String detailsText = details == null
//         ? ""
//         : const JsonEncoder.withIndent("  ").convert(details);
//
//     await showDialog<void>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               Icon(
//                 isSuccess ? Icons.check_circle_outline : Icons.error_outline,
//                 color: isSuccess ? Colors.green : Colors.red,
//               ),
//               const SizedBox(width: 8),
//               Expanded(child: Text(title)),
//             ],
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(message),
//                 if (detailsText.trim().isNotEmpty) ...[
//                   const SizedBox(height: 12),
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade100,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: Colors.grey.shade300),
//                     ),
//                     child: Text(
//                       detailsText,
//                       style: const TextStyle(
//                         fontSize: 12,
//                         fontFamily: "monospace",
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext),
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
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
//       appBar: CommonAppBar(appBartitle: "opm41"+widget.fromName),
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
//               if (_isSavingProduct) ...[
//                 const SizedBox(height: 8),
//                 const LinearProgressIndicator(minHeight: 2),
//               ],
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
//                       children: const [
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
//                               onTap: _isSavingProduct
//                                   ? null
//                                   : () => _openProductEntryBottomSheet(shop),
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
//   static const String _surveyTypeApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";
//
//   static const String _surveyTypeFieldApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";
//
//   static const String _lovItemPutApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";
//
//   /// Jodi specific survey type er under e Company/Product LOV field thake,
//   /// tahole ekhane oi SURVEY_TYPE_ID boshao.
//   /// Empty thakle first non-market survey type auto use korbe.
//   static const String _fixedSurveyTypeId = "";
//
//   static const _LovFieldConfig _productNameConfig = _LovFieldConfig(
//     key: "product_name",
//     labelName: "Product Name",
//     fieldName: "Product Name",
//     fieldType: "lov",
//     fieldApiName: "product_name",
//   );
//
//   static const _LovFieldConfig _companyNameConfig = _LovFieldConfig(
//     key: "company_name",
//     labelName: "Company Name",
//     fieldName: "Company Name",
//     fieldType: "lov",
//     fieldApiName: "company_name",
//   );
//
//   late final TextEditingController _marketSizeController;
//   late final TextEditingController _marketShareController;
//   late final TextEditingController _remarksController;
//   late final TextEditingController _addLovItemNameController;
//
//   _SurveyTypeField? _productNameField;
//   _SurveyTypeField? _companyNameField;
//
//   _LovItem? _selectedProductName;
//   _LovItem? _selectedCompanyName;
//
//   String? _selectedLovSurveyTypeId;
//
//   bool _isLoadingLov = false;
//   bool _isAddingLovItem = false;
//
//   String? _lovLoadError;
//
//   final Set<String> _createdLovFieldKeys = {};
//
//   bool get _isBottomSheetBusy {
//     return _isLoadingLov || _isAddingLovItem;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     _marketSizeController = TextEditingController();
//     _marketShareController = TextEditingController();
//     _remarksController = TextEditingController();
//     _addLovItemNameController = TextEditingController();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadCompanyAndProductLovData();
//     });
//   }
//
//   @override
//   void dispose() {
//     _marketSizeController.dispose();
//     _marketShareController.dispose();
//     _remarksController.dispose();
//     _addLovItemNameController.dispose();
//     super.dispose();
//   }
//
//   String _normalizeFieldKey(String value) {
//     return value
//         .trim()
//         .toLowerCase()
//         .replaceAll(RegExp(r'[^a-z0-9]'), '');
//   }
//
//   bool _isMarketSurveyType(_SurveyType surveyType) {
//     final String name = _normalizeFieldKey(surveyType.surveyTypeName);
//     final String description =
//     _normalizeFieldKey(surveyType.surveyTypeDescription);
//
//     return name.contains("marketsurvey") ||
//         name.contains("marketsurvay") ||
//         description.contains("marketsurvey") ||
//         description.contains("marketsurvay");
//   }
//
//   Future<void> _loadCompanyAndProductLovData() async {
//     if (_isLoadingLov) return;
//
//     setState(() {
//       _isLoadingLov = true;
//       _lovLoadError = null;
//     });
//
//     try {
//       final List<_SurveyType> surveyTypes = await _getSurveyTypeListFromApi();
//       final _SurveyType? selectedSurveyType = _findTargetSurveyType(surveyTypes);
//
//       if (selectedSurveyType == null) {
//         throw Exception("Company/Product survey type not found.");
//       }
//
//       List<_SurveyTypeField> fields = await _getSurveyTypeFieldListFromApi(
//         surveyTypeId: selectedSurveyType.surveyTypeId,
//       );
//
//       final bool createdAnyField = await _ensureRequiredLovFieldsExist(
//         surveyTypeId: selectedSurveyType.surveyTypeId,
//         existingFields: fields,
//       );
//
//       if (createdAnyField) {
//         fields = await _getSurveyTypeFieldListFromApi(
//           surveyTypeId: selectedSurveyType.surveyTypeId,
//         );
//       }
//
//       final _SurveyTypeField? productField = _findFieldForConfig(
//         fields,
//         _productNameConfig,
//       );
//       final _SurveyTypeField? companyField = _findFieldForConfig(
//         fields,
//         _companyNameConfig,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _selectedLovSurveyTypeId = selectedSurveyType.surveyTypeId;
//         _productNameField = productField;
//         _companyNameField = companyField;
//
//         _selectedProductName = _safeSelectedLov(
//           selectedLov: _selectedProductName,
//           items: productField?.lovList ?? <_LovItem>[],
//         );
//
//         _selectedCompanyName = _safeSelectedLov(
//           selectedLov: _selectedCompanyName,
//           items: companyField?.lovList ?? <_LovItem>[],
//         );
//
//         _isLoadingLov = false;
//       });
//
//       debugPrint(
//         "Company/Product LOV loaded. "
//             "Product item: ${_productNameField?.lovList.length ?? 0}, "
//             "Company item: ${_companyNameField?.lovList.length ?? 0}",
//       );
//     } catch (e, s) {
//       debugPrint("Company/Product LOV load error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _lovLoadError = e.toString().replaceFirst("Exception: ", "");
//         _isLoadingLov = false;
//       });
//     }
//   }
//
//   Future<List<_SurveyType>> _getSurveyTypeListFromApi() async {
//     final Uri uri = Uri.parse(_surveyTypeApiUrl);
//
//     debugPrint("========== SURVEY TYPE GET API START ==========");
//     debugPrint("GET URL: $uri");
//
//     final http.Response response = await http
//         .get(
//       uri,
//       headers: const {
//         "Accept": "application/json",
//       },
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("Survey Type Status Code: ${response.statusCode}");
//     debugPrint("Survey Type Response Body: ${response.body}");
//     debugPrint("========== SURVEY TYPE GET API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Survey type API returned empty response.");
//     }
//
//     final String responseText = response.body.trim().toLowerCase();
//
//     if (responseText.startsWith("<!doctype html") ||
//         responseText.startsWith("<html")) {
//       throw Exception(
//         "Server returned HTML error page. Please check survey type API.",
//       );
//     }
//
//     final dynamic decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid survey type API response format.");
//     }
//
//     final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey type load failed.",
//       );
//     }
//
//     final dynamic rawList = decoded["survey_type_list"];
//
//     final List<_SurveyType> surveyTypes = rawList is List
//         ? rawList
//         .where((item) => item is Map)
//         .map((item) {
//       return _SurveyType.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where(
//           (item) =>
//       item.surveyTypeId.trim().isNotEmpty &&
//           item.surveyTypeName.trim().isNotEmpty,
//     )
//         .where((item) => !_isMarketSurveyType(item))
//         .toList()
//         : <_SurveyType>[];
//
//     surveyTypes.sort(
//           (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
//     );
//
//     return surveyTypes;
//   }
//
//   _SurveyType? _findTargetSurveyType(List<_SurveyType> surveyTypes) {
//     if (surveyTypes.isEmpty) return null;
//
//     final String fixedId = _fixedSurveyTypeId.trim();
//
//     if (fixedId.isNotEmpty) {
//       for (final _SurveyType surveyType in surveyTypes) {
//         if (surveyType.surveyTypeId.trim() == fixedId) {
//           return surveyType;
//         }
//       }
//     }
//
//     return surveyTypes.first;
//   }
//
//   Future<List<_SurveyTypeField>> _getSurveyTypeFieldListFromApi({
//     required String surveyTypeId,
//   }) async {
//     final Map<String, dynamic> body = {
//       "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
//     };
//
//     debugPrint("========== SURVEY TYPE FIELD POST API START ==========");
//     debugPrint("POST URL: $_surveyTypeFieldApiUrl");
//     debugPrint("POST Body: ${jsonEncode(body)}");
//
//     final http.Response response = await http
//         .post(
//       Uri.parse(_surveyTypeFieldApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("Survey Field Status Code: ${response.statusCode}");
//     debugPrint("Survey Field Response Body: ${response.body}");
//     debugPrint("========== SURVEY TYPE FIELD POST API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Survey field API returned empty response.");
//     }
//
//     final String responseText = response.body.trim().toLowerCase();
//
//     if (responseText.startsWith("<!doctype html") ||
//         responseText.startsWith("<html")) {
//       throw Exception(
//         "Server returned HTML error page. Please check survey field API.",
//       );
//     }
//
//     final dynamic decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid survey field API response format.");
//     }
//
//     final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey field load failed.",
//       );
//     }
//
//     final dynamic rawList = decoded["survey_type_field_list"];
//
//     final List<_SurveyTypeField> fields = rawList is List
//         ? rawList
//         .where((item) => item is Map)
//         .map((item) {
//       return _SurveyTypeField.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where(
//           (item) =>
//       item.id.trim().isNotEmpty &&
//           item.labelName.trim().isNotEmpty &&
//           item.fieldName.trim().isNotEmpty,
//     )
//         .toList()
//         : <_SurveyTypeField>[];
//
//     fields.sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));
//
//     return fields;
//   }
//
//   Future<bool> _ensureRequiredLovFieldsExist({
//     required String surveyTypeId,
//     required List<_SurveyTypeField> existingFields,
//   }) async {
//     bool createdAnyField = false;
//
//     final List<_LovFieldConfig> configs = [
//       _productNameConfig,
//       _companyNameConfig,
//     ];
//
//     for (final _LovFieldConfig config in configs) {
//       final _SurveyTypeField? existingField = _findFieldForConfig(
//         existingFields,
//         config,
//       );
//
//       if (existingField != null) {
//         continue;
//       }
//
//       if (_createdLovFieldKeys.contains(config.key)) {
//         continue;
//       }
//
//       await _putSurveyTypeFieldData(
//         surveyTypeId: surveyTypeId,
//         labelName: config.labelName,
//         fieldName: config.fieldName,
//         fieldType: config.fieldType,
//         fieldApiName: config.fieldApiName,
//         active: "Y",
//       );
//
//       _createdLovFieldKeys.add(config.key);
//       createdAnyField = true;
//
//       debugPrint(
//         "Required LOV field created => "
//             "${config.labelName}, ${config.fieldApiName}",
//       );
//     }
//
//     return createdAnyField;
//   }
//
//   _SurveyTypeField? _findFieldForConfig(
//       List<_SurveyTypeField> fields,
//       _LovFieldConfig config,
//       ) {
//     final String configApiName = _normalizeFieldKey(config.fieldApiName);
//     final String configLabel = _normalizeFieldKey(config.labelName);
//     final String configFieldName = _normalizeFieldKey(config.fieldName);
//
//     final List<_SurveyTypeField> lovFields = fields.where((field) {
//       return field.isLov;
//     }).toList();
//
//     for (final _SurveyTypeField field in lovFields) {
//       final String fieldApiName = _normalizeFieldKey(field.fieldApiName);
//
//       if (fieldApiName.isNotEmpty && fieldApiName == configApiName) {
//         return field;
//       }
//     }
//
//     for (final _SurveyTypeField field in lovFields) {
//       final String labelName = _normalizeFieldKey(field.labelName);
//       final String fieldName = _normalizeFieldKey(field.fieldName);
//
//       if (labelName == configLabel || fieldName == configFieldName) {
//         return field;
//       }
//     }
//
//     return null;
//   }
//
//   Future<Map<String, dynamic>> _putSurveyTypeFieldData({
//     required String surveyTypeId,
//     required String labelName,
//     required String fieldName,
//     required String fieldType,
//     required String fieldApiName,
//     required String active,
//   }) async {
//     final Map<String, dynamic> body = {
//       "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
//       "LABEL_NAME": labelName,
//       "FIELD_NAME": fieldName,
//       "FIELD_TYPE": fieldType,
//       "FIELD_API_NAME": fieldApiName,
//       "ACTIVE": active,
//     };
//
//     debugPrint("========== SURVEY TYPE FIELD PUT API START ==========");
//     debugPrint("PUT URL: $_surveyTypeFieldApiUrl");
//     debugPrint("PUT Body: ${jsonEncode(body)}");
//
//     final http.Response response = await http
//         .put(
//       Uri.parse(_surveyTypeFieldApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("PUT Status Code: ${response.statusCode}");
//     debugPrint("PUT Response Body: ${response.body}");
//     debugPrint("========== SURVEY TYPE FIELD PUT API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Server returned an empty response.");
//     }
//
//     final dynamic decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid server response format.");
//     }
//
//     final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey field save failed.",
//       );
//     }
//
//     return decoded;
//   }
//
//   Future<Map<String, dynamic>> _putLovItemData({
//     required String fieldApiName,
//     required String lovItemName,
//     String active = "Y",
//   }) async {
//     final Map<String, dynamic> body = {
//       "FIELD_API_NAME": fieldApiName,
//       "LOV_ITEM_NAME": lovItemName,
//       "ACTIVE": active,
//     };
//
//     debugPrint("========== LOV ITEM PUT API START ==========");
//     debugPrint("PUT URL: $_lovItemPutApiUrl");
//     debugPrint("PUT Body: ${jsonEncode(body)}");
//
//     final http.Response response = await http
//         .put(
//       Uri.parse(_lovItemPutApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("LOV ITEM PUT Status Code: ${response.statusCode}");
//     debugPrint("LOV ITEM PUT Response Body: ${response.body}");
//     debugPrint("========== LOV ITEM PUT API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Server returned an empty response.");
//     }
//
//     final dynamic decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid server response format.");
//     }
//
//     final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "LOV item save failed.",
//       );
//     }
//
//     return decoded;
//   }
//
//   _LovItem? _safeSelectedLov({
//     required _LovItem? selectedLov,
//     required List<_LovItem> items,
//   }) {
//     if (selectedLov == null) return null;
//
//     for (final _LovItem item in items) {
//       if (item == selectedLov) {
//         return item;
//       }
//     }
//
//     return null;
//   }
//
//   _LovItem? _findLovByName({
//     required List<_LovItem> items,
//     required String lovItemName,
//   }) {
//     for (final _LovItem item in items) {
//       if (item.lovItemName.trim().toLowerCase() ==
//           lovItemName.trim().toLowerCase()) {
//         return item;
//       }
//     }
//
//     return null;
//   }
//
//   bool _containsLovNameIgnoreCase(List<_LovItem> items, String value) {
//     return items.any(
//           (item) =>
//       item.lovItemName.trim().toLowerCase() == value.trim().toLowerCase(),
//     );
//   }
//
//   Future<void> _showAddLovItemDialog({
//     required _LovFieldConfig config,
//     required _SurveyTypeField field,
//   }) async {
//     if (field.fieldApiName.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("${config.labelName} FIELD_API_NAME is empty."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     _addLovItemNameController.clear();
//
//     final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();
//     bool dialogIsOpen = true;
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text("Add ${config.labelName}"),
//               content: Form(
//                 key: dialogFormKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "FIELD_API_NAME: ${field.fieldApiName}",
//                         style: TextStyle(
//                           color: Colors.grey.shade700,
//                           fontSize: 12,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _addLovItemNameController,
//                         enabled: !_isAddingLovItem,
//                         textInputAction: TextInputAction.done,
//                         decoration: InputDecoration(
//                           labelText: config.labelName,
//                           hintText: "Example: New ${config.labelName}",
//                           border: const OutlineInputBorder(),
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         validator: (value) {
//                           final String text = value?.trim() ?? "";
//
//                           if (text.isEmpty) {
//                             return "${config.labelName} is required.";
//                           }
//
//                           if (_containsLovNameIgnoreCase(field.lovList, text)) {
//                             return "This item already exists.";
//                           }
//
//                           return null;
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: _isAddingLovItem
//                       ? null
//                       : () {
//                     dialogIsOpen = false;
//                     Navigator.pop(dialogContext);
//                   },
//                   child: const Text("Cancel"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _isAddingLovItem
//                       ? null
//                       : () async {
//                     if (!(dialogFormKey.currentState?.validate() ?? false)) {
//                       return;
//                     }
//
//                     final String lovItemName =
//                     _addLovItemNameController.text.trim();
//
//                     setState(() {
//                       _isAddingLovItem = true;
//                     });
//
//                     setDialogState(() {});
//
//                     try {
//                       final Map<String, dynamic> result = await _putLovItemData(
//                         fieldApiName: field.fieldApiName.trim(),
//                         lovItemName: lovItemName,
//                         active: "Y",
//                       );
//
//                       final String message = result["message"]?.toString() ??
//                           "${config.labelName} saved successfully.";
//
//                       if (!mounted) return;
//
//                       dialogIsOpen = false;
//                       Navigator.pop(dialogContext);
//
//                       await _loadCompanyAndProductLovData();
//
//                       final _SurveyTypeField? freshField =
//                       config.key == _productNameConfig.key
//                           ? _productNameField
//                           : _companyNameField;
//
//                       final _LovItem? freshLov = freshField == null
//                           ? null
//                           : _findLovByName(
//                         items: freshField.lovList,
//                         lovItemName: lovItemName,
//                       );
//
//                       if (!mounted) return;
//
//                       if (freshLov != null) {
//                         setState(() {
//                           if (config.key == _productNameConfig.key) {
//                             _selectedProductName = freshLov;
//                           } else {
//                             _selectedCompanyName = freshLov;
//                           }
//                         });
//                       }
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(message),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                     } catch (e, s) {
//                       debugPrint("Add ${config.labelName} LOV item error: $e");
//                       debugPrint("$s");
//
//                       if (!mounted) return;
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(
//                             "${config.labelName} add failed: "
//                                 "${e.toString().replaceFirst("Exception: ", "")}",
//                           ),
//                           backgroundColor: Colors.red,
//                         ),
//                       );
//                     } finally {
//                       if (mounted) {
//                         setState(() {
//                           _isAddingLovItem = false;
//                         });
//                       }
//
//                       if (dialogIsOpen) {
//                         setDialogState(() {});
//                       }
//                     }
//                   },
//                   icon: _isAddingLovItem
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                       : const Icon(Icons.add),
//                   label: Text(_isAddingLovItem ? "Adding..." : "Add"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildLovField({
//     required _LovFieldConfig config,
//     required _SurveyTypeField? field,
//     required _LovItem? selectedValue,
//     required ValueChanged<_LovItem?> onChanged,
//   }) {
//     final List<_LovItem> items = field?.lovList ?? <_LovItem>[];
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         DropdownButtonFormField<_LovItem>(
//           value: selectedValue,
//           isExpanded: true,
//           decoration: _inputDecoration(
//             label: config.labelName,
//             hintText: _isLoadingLov
//                 ? "${config.labelName} loading..."
//                 : items.isEmpty
//                 ? "No ${config.labelName} found"
//                 : "Select ${config.labelName}",
//           ),
//           items: items.map((lov) {
//             return DropdownMenuItem<_LovItem>(
//               value: lov,
//               child: Text(
//                 lov.lovItemName,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList(),
//           onChanged: (_isBottomSheetBusy || items.isEmpty)
//               ? null
//               : (value) {
//             if (value == null) return;
//             onChanged(value);
//           },
//           validator: (value) {
//             if (_isLoadingLov) {
//               return "${config.labelName} loading. Please wait.";
//             }
//
//             if (field == null) {
//               return "${config.labelName} field not ready.";
//             }
//
//             if (value == null) {
//               return "${config.labelName} is required.";
//             }
//
//             return null;
//           },
//         ),
//         const SizedBox(height: 8),
//         Align(
//           alignment: Alignment.centerRight,
//           child: OutlinedButton.icon(
//             onPressed: (_isBottomSheetBusy || field == null)
//                 ? null
//                 : () => _showAddLovItemDialog(
//               config: config,
//               field: field,
//             ),
//             icon: _isAddingLovItem
//                 ? const SizedBox(
//               height: 16,
//               width: 16,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             )
//                 : const Icon(Icons.add),
//             label: Text(
//               _isAddingLovItem
//                   ? "Adding..."
//                   : "Add ${config.labelName}",
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final MediaQueryData mediaQuery = MediaQuery.of(context);
//
//     final double keyboardBottom = mediaQuery.viewInsets.bottom;
//     final double systemBottom = mediaQuery.viewPadding.bottom;
//
//     final double bottomPadding =
//     keyboardBottom > 0 ? keyboardBottom + 16 : systemBottom + 20;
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
//                   const Expanded(
//                     child: Text(
//                       "Product Market Entry",
//                       style: TextStyle(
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
//               if (_isLoadingLov) ...[
//                 const LinearProgressIndicator(minHeight: 2),
//                 const SizedBox(height: 12),
//                 const Text(
//                   "Company/Product dropdown loading...",
//                   style: TextStyle(fontWeight: FontWeight.w600),
//                 ),
//                 const SizedBox(height: 12),
//               ],
//               if (_lovLoadError != null) ...[
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.red.shade200),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Icon(Icons.error_outline, color: Colors.red.shade700),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           _lovLoadError!,
//                           style: TextStyle(color: Colors.red.shade700),
//                         ),
//                       ),
//                       IconButton(
//                         tooltip: "Retry",
//                         onPressed: _isLoadingLov
//                             ? null
//                             : _loadCompanyAndProductLovData,
//                         icon: const Icon(Icons.refresh),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//               ],
//               _buildLovField(
//                 config: _productNameConfig,
//                 field: _productNameField,
//                 selectedValue: _selectedProductName,
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedProductName = value;
//                   });
//                 },
//               ),
//               const SizedBox(height: 12),
//               _buildLovField(
//                 config: _companyNameConfig,
//                 field: _companyNameField,
//                 selectedValue: _selectedCompanyName,
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedCompanyName = value;
//                   });
//                 },
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _marketSizeController,
//                 enabled: !_isBottomSheetBusy,
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Market Size",
//                   hintText: "Example: 120000",
//                 ),
//                 validator: _numberValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _marketShareController,
//                 enabled: !_isBottomSheetBusy,
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Market Share",
//                   hintText: "Example: 12000",
//                 ),
//                 validator: _numberValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _remarksController,
//                 enabled: !_isBottomSheetBusy,
//                 maxLines: 2,
//                 textInputAction: TextInputAction.done,
//                 decoration: _inputDecoration(
//                   label: "Remarks",
//                   hintText: "Example: Test entry",
//                 ),
//               ),
//               const SizedBox(height: 18),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: _isBottomSheetBusy
//                           ? null
//                           : () {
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
//                       onPressed: _isBottomSheetBusy
//                           ? null
//                           : () {
//                         if (!(_formKey.currentState?.validate() ?? false)) {
//                           return;
//                         }
//
//                         final _LovItem? selectedProduct = _selectedProductName;
//                         final _LovItem? selectedCompany = _selectedCompanyName;
//
//                         if (selectedProduct == null) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Product Name is required."),
//                             ),
//                           );
//                           return;
//                         }
//
//                         if (selectedCompany == null) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Company Name is required."),
//                             ),
//                           );
//                           return;
//                         }
//
//                         FocusScope.of(context).unfocus();
//
//                         final ProductEntryInput input = ProductEntryInput(
//                           productName: selectedProduct.lovItemName.trim(),
//                           companyName: selectedCompany.lovItemName.trim(),
//                           marketSize: _marketSizeController.text.trim(),
//                           marketShare: _marketShareController.text.trim(),
//                           remarks: _remarksController.text.trim(),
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
// class _LovFieldConfig {
//   final String key;
//   final String labelName;
//   final String fieldName;
//   final String fieldType;
//   final String fieldApiName;
//
//   const _LovFieldConfig({
//     required this.key,
//     required this.labelName,
//     required this.fieldName,
//     required this.fieldType,
//     required this.fieldApiName,
//   });
// }
//
// class _SurveyType {
//   final String surveyTypeId;
//   final String surveyTypeName;
//   final String surveyTypeDescription;
//   final String active;
//
//   const _SurveyType({
//     required this.surveyTypeId,
//     required this.surveyTypeName,
//     required this.surveyTypeDescription,
//     required this.active,
//   });
//
//   int get surveyTypeIdAsNumber {
//     return int.tryParse(surveyTypeId) ?? 0;
//   }
//
//   factory _SurveyType.fromJson(Map<String, dynamic> json) {
//     return _SurveyType(
//       surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
//           json["survey_type_id"]?.toString() ??
//           "",
//       surveyTypeName: json["SURVEY_TYPE_NAME"]?.toString() ??
//           json["survey_type_name"]?.toString() ??
//           "",
//       surveyTypeDescription: json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
//           json["survey_type_description"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//     );
//   }
// }
//
// class _SurveyTypeField {
//   final String id;
//   final String surveyTypeId;
//   final int sequenceNo;
//   final String labelName;
//   final String fieldName;
//   final String fieldType;
//   final String fieldApiName;
//   final String active;
//   final List<_LovItem> lovList;
//
//   const _SurveyTypeField({
//     required this.id,
//     required this.surveyTypeId,
//     required this.sequenceNo,
//     required this.labelName,
//     required this.fieldName,
//     required this.fieldType,
//     required this.fieldApiName,
//     required this.active,
//     required this.lovList,
//   });
//
//   bool get isLov {
//     return fieldType.trim().toLowerCase() == "lov";
//   }
//
//   factory _SurveyTypeField.fromJson(Map<String, dynamic> json) {
//     final String seqnNoText = json["SEQN_NO"]?.toString() ??
//         json["seqn_no"]?.toString() ??
//         "0";
//
//     final dynamic rawLovList = json["lov_list"] ?? json["LOV_LIST"];
//
//     final List<_LovItem> lovList = rawLovList is List
//         ? rawLovList
//         .where((item) => item is Map)
//         .map((item) {
//       return _LovItem.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where((item) => item.lovItemName.trim().isNotEmpty)
//         .toList()
//         : <_LovItem>[];
//
//     return _SurveyTypeField(
//       id: json["ID"]?.toString() ?? json["id"]?.toString() ?? "",
//       surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
//           json["survey_type_id"]?.toString() ??
//           "",
//       sequenceNo: int.tryParse(seqnNoText) ?? 0,
//       labelName: json["LABEL_NAME"]?.toString() ??
//           json["label_name"]?.toString() ??
//           "",
//       fieldName: json["FIELD_NAME"]?.toString() ??
//           json["field_name"]?.toString() ??
//           "",
//       fieldType: json["FIELD_TYPE"]?.toString() ??
//           json["field_type"]?.toString() ??
//           "text",
//       fieldApiName: json["FIELD_API_NAME"]?.toString() ??
//           json["field_api_name"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//       lovList: lovList,
//     );
//   }
// }
//
// class _LovItem {
//   final String lovId;
//   final String fieldApiName;
//   final String lovItemNo;
//   final String lovItemName;
//   final String active;
//
//   const _LovItem({
//     required this.lovId,
//     required this.fieldApiName,
//     required this.lovItemNo,
//     required this.lovItemName,
//     required this.active,
//   });
//
//   factory _LovItem.fromJson(Map<String, dynamic> json) {
//     return _LovItem(
//       lovId: json["LOV_ID"]?.toString() ??
//           json["lov_id"]?.toString() ??
//           "",
//       fieldApiName: json["FIELD_API_NAME"]?.toString() ??
//           json["field_api_name"]?.toString() ??
//           "",
//       lovItemNo: json["LOV_ITEM_NO"]?.toString() ??
//           json["lov_item_no"]?.toString() ??
//           "",
//       lovItemName: json["LOV_ITEM_NAME"]?.toString() ??
//           json["lov_item_name"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//     );
//   }
//
//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//
//     return other is _LovItem &&
//         other.lovId == lovId &&
//         other.fieldApiName == fieldApiName &&
//         other.lovItemNo == lovItemNo &&
//         other.lovItemName == lovItemName;
//   }
//
//   @override
//   int get hashCode {
//     return Object.hash(
//       lovId,
//       fieldApiName,
//       lovItemNo,
//       lovItemName,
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
//     required this.remarks,
//   });
//
//   final String productName;
//   final String companyName;
//   final String marketSize;
//   final String marketShare;
//   final String remarks;
// }






import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import '../../../../app_dependency/di_container.dart';
import '../../../../config/app_config.dart';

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
  late final UserInfoModel loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

    String get _userRoleApiUrl =>"$_baseUrl/ords/rpro/market-size/user-role";

  String get _marketShopListApiUrl =>
      "$_baseUrl/ords/rpro/market-size/market-list";

  String get _shopProductSaveApiUrl =>
      "$_baseUrl/ords/rpro/market-size/shop";


  final List<MarketInfo> _marketList = [];

  // API save successful hole ei list theke niche table build hobe.
  final List<SavedProductEntry> _savedProductEntries = [];

  MarketInfo? _selectedMarket;

  String? _roleCode;
  String? _roleError;

  bool _isLoadingUserRole = false;
  bool _isLoadingMarket = false;
  bool _isSavingProduct = false;
  bool _isProgressDialogShowing = false;

  String? _marketError;

  String get _loggedUserId => loggedUser.userId.toString().trim();

  String get _normalizedRole => (_roleCode ?? "").trim().toUpperCase();

  bool get _isAdmin => _normalizedRole == "ADMIN";

  bool get _isUser => _normalizedRole == "USER";

  bool get _hasValidRole => _isAdmin || _isUser;

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    debugPrint("OPM-C-47 DYNAMIC BASE URL => $_baseUrl");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshPageData();
    });
  }

  Future<void> _refreshPageData() async {
    await _getUserRole();

    if (!mounted || !_hasValidRole) return;

    await _loadMarketAndShopList();
  }

  Future<void> _getUserRole() async {
    if (_isLoadingUserRole) return;

    final String userId = _loggedUserId;

    if (userId.isEmpty || userId.toLowerCase() == "null") {
      if (!mounted) return;

      setState(() {
        _roleCode = null;
        _roleError = "Logged user ID not found.";
      });
      return;
    }

    setState(() {
      _isLoadingUserRole = true;
      _roleCode = null;
      _roleError = null;
    });

    final Uri uri = Uri.parse(_userRoleApiUrl).replace(
      queryParameters: {
        "P_USER_ID": userId,
      },
    );

    try {
      debugPrint("========== USER ROLE GET API START ==========");
      debugPrint("GET URL: $uri");
      debugPrint("USER ID FROM CUBIT: $userId");

      final http.Response response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("User Role Status Code: ${response.statusCode}");
      debugPrint("User Role Response Body: ${response.body}");
      debugPrint("========== USER ROLE GET API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("User role API returned empty response.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid user role API response format.");
      }

      final String apiStatusCode =
          decoded["status_code"]?.toString().trim() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "User role load failed.",
        );
      }

      final String roleCode =
          decoded["role_code"]?.toString().trim().toUpperCase() ??
              decoded["ROLE_CODE"]?.toString().trim().toUpperCase() ??
              "";

      if (roleCode != "ADMIN" && roleCode != "USER") {
        throw Exception("Invalid role received from API: $roleCode");
      }

      if (!mounted) return;

      setState(() {
        _roleCode = roleCode;
        _roleError = null;
      });
    } catch (e, s) {
      debugPrint("User role API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _roleCode = null;
        _roleError =
        "User role load failed: ${e.toString().replaceFirst("Exception: ", "")}";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingUserRole = false;
        });
      }
    }
  }

  Future<void> _loadMarketAndShopList() async {
    if (_isLoadingMarket || !_hasValidRole) return;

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

    await showModalBottomSheet<void>(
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
          isAdmin: _isAdmin,
          savedEntries: _savedProductEntries,
          onSave: (input) {
            return _saveShopProductData(
              selectedMarket: selectedMarket,
              shop: shop,
              input: input,
            );
          },
        );
      },
    );
  }

  Future<bool> _saveShopProductData({
    required MarketInfo selectedMarket,
    required ShopInfo shop,
    required ProductEntryInput input,
  }) async {
    if (_isSavingProduct) return false;

    if (!_hasValidRole) {
      _showSnackBar("Only an active ADMIN or USER can save product data.");
      return false;
    }

    if (shop.id <= 0) {
      _showSnackBar("Invalid shop id. Please reload market list.");
      return false;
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
        "createdBy": int.tryParse(_loggedUserId) ?? _loggedUserId,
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

      if (!mounted) return false;

      // Save successful: newest data table-er first row-te show korbe.
      setState(() {
        _savedProductEntries.insert(
          0,
          SavedProductEntry(
            marketId: selectedMarket.id,
            marketName: selectedMarket.marketName,
            shopId: shop.id,
            shopName: shop.shopName,
            companyName: input.companyName,
            productName: input.productName,
            marketSize: input.marketSize,
            marketShare: input.marketShare,
            remarks: input.remarks,
          ),
        );
      });

      await _showApiResponseDialog(
        title: "Success",
        isSuccess: true,
        message: responseMap["message"]?.toString() ??
            "Product data saved successfully.",
        details: responseMap,
      );

      _showSnackBar("Product data saved successfully.");
      return true;
    } catch (e, s) {
      debugPrint("SHOP PRODUCT SAVE API ERROR => $e");
      debugPrint("$s");

      _hideProgressDialog();

      if (!mounted) return false;

      await _showApiResponseDialog(
        title: "Save Failed",
        isSuccess: false,
        message: e.toString().replaceFirst("Exception: ", ""),
      );
      return false;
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
      appBar: CommonAppBar(appBartitle: "opm41"+widget.fromName),
      body: SafeArea(
        child: _isLoadingUserRole
            ? const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(strokeWidth: 2),
              SizedBox(height: 12),
              Text("User role loading..."),
            ],
          ),
        )
            : _roleError != null || !_hasValidRole
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  color: Colors.red,
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  _roleError ?? "You do not have permission to use this page.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _refreshPageData,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                ),
              ],
            ),
          ),
        )
            : Padding(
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
                    onPressed: _isLoadingMarket ? null : _refreshPageData,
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
    required this.isAdmin,
    required this.savedEntries,
    required this.onSave,
  });

  final MarketInfo selectedMarket;
  final ShopInfo selectedShop;
  final bool isAdmin;
  final List<SavedProductEntry> savedEntries;
  final Future<bool> Function(ProductEntryInput input) onSave;

  @override
  State<ProductEntryBottomSheet> createState() =>
      _ProductEntryBottomSheetState();
}

class _ProductEntryBottomSheetState extends State<ProductEntryBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const String _surveyTypeApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _surveyTypeFieldApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _lovItemPutApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  /// Jodi specific survey type er under e Company/Product LOV field thake,
  /// tahole ekhane oi SURVEY_TYPE_ID boshao.
  /// Empty thakle first non-market survey type auto use korbe.
  static const String _fixedSurveyTypeId = "";

  static const _LovFieldConfig _productNameConfig = _LovFieldConfig(
    key: "product_name",
    labelName: "Product Name",
    fieldName: "Product Name",
    fieldType: "lov",
    fieldApiName: "product_name",
  );

  static const _LovFieldConfig _companyNameConfig = _LovFieldConfig(
    key: "company_name",
    labelName: "Company Name",
    fieldName: "Company Name",
    fieldType: "lov",
    fieldApiName: "company_name",
  );

  late final TextEditingController _marketSizeController;
  late final TextEditingController _marketShareController;
  late final TextEditingController _remarksController;
  late final TextEditingController _addLovItemNameController;

  _SurveyTypeField? _productNameField;
  _SurveyTypeField? _companyNameField;

  _LovItem? _selectedProductName;
  _LovItem? _selectedCompanyName;

  String? _selectedLovSurveyTypeId;

  bool _isLoadingLov = false;
  bool _isAddingLovItem = false;
  bool _isSubmittingProduct = false;

  String? _lovLoadError;

  final Set<String> _createdLovFieldKeys = {};

  bool get _isBottomSheetBusy {
    return _isLoadingLov || _isAddingLovItem || _isSubmittingProduct;
  }

  @override
  void initState() {
    super.initState();

    _marketSizeController = TextEditingController();
    _marketShareController = TextEditingController();
    _remarksController = TextEditingController();
    _addLovItemNameController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCompanyAndProductLovData();
    });
  }

  @override
  void dispose() {
    _marketSizeController.dispose();
    _marketShareController.dispose();
    _remarksController.dispose();
    _addLovItemNameController.dispose();
    super.dispose();
  }

  String _normalizeFieldKey(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  bool _isMarketSurveyType(_SurveyType surveyType) {
    final String name = _normalizeFieldKey(surveyType.surveyTypeName);
    final String description =
    _normalizeFieldKey(surveyType.surveyTypeDescription);

    return name.contains("marketsurvey") ||
        name.contains("marketsurvay") ||
        description.contains("marketsurvey") ||
        description.contains("marketsurvay");
  }

  Future<void> _loadCompanyAndProductLovData() async {
    if (_isLoadingLov) return;

    setState(() {
      _isLoadingLov = true;
      _lovLoadError = null;
    });

    try {
      final List<_SurveyType> surveyTypes = await _getSurveyTypeListFromApi();
      final _SurveyType? selectedSurveyType = _findTargetSurveyType(surveyTypes);

      if (selectedSurveyType == null) {
        throw Exception("Company/Product survey type not found.");
      }

      List<_SurveyTypeField> fields = await _getSurveyTypeFieldListFromApi(
        surveyTypeId: selectedSurveyType.surveyTypeId,
      );

      // Dropdown list load/open/select ADMIN এবং USER—দুজনের জন্যই open।
      // শুধু missing dropdown field তৈরি করার permission ADMIN-এর।
      if (widget.isAdmin) {
        final bool createdAnyField = await _ensureRequiredLovFieldsExist(
          surveyTypeId: selectedSurveyType.surveyTypeId,
          existingFields: fields,
        );

        if (createdAnyField) {
          fields = await _getSurveyTypeFieldListFromApi(
            surveyTypeId: selectedSurveyType.surveyTypeId,
          );
        }
      }

      final _SurveyTypeField? productField = _findFieldForConfig(
        fields,
        _productNameConfig,
      );
      final _SurveyTypeField? companyField = _findFieldForConfig(
        fields,
        _companyNameConfig,
      );

      if (!mounted) return;

      setState(() {
        _selectedLovSurveyTypeId = selectedSurveyType.surveyTypeId;
        _productNameField = productField;
        _companyNameField = companyField;

        _selectedProductName = _safeSelectedLov(
          selectedLov: _selectedProductName,
          items: productField?.lovList ?? <_LovItem>[],
        );

        _selectedCompanyName = _safeSelectedLov(
          selectedLov: _selectedCompanyName,
          items: companyField?.lovList ?? <_LovItem>[],
        );

        _isLoadingLov = false;
      });

      debugPrint(
        "Company/Product LOV loaded. "
            "Product item: ${_productNameField?.lovList.length ?? 0}, "
            "Company item: ${_companyNameField?.lovList.length ?? 0}",
      );
    } catch (e, s) {
      debugPrint("Company/Product LOV load error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _lovLoadError = e.toString().replaceFirst("Exception: ", "");
        _isLoadingLov = false;
      });
    }
  }

  Future<List<_SurveyType>> _getSurveyTypeListFromApi() async {
    final Uri uri = Uri.parse(_surveyTypeApiUrl);

    debugPrint("========== SURVEY TYPE GET API START ==========");
    debugPrint("GET URL: $uri");

    final http.Response response = await http
        .get(
      uri,
      headers: const {
        "Accept": "application/json",
      },
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("Survey Type Status Code: ${response.statusCode}");
    debugPrint("Survey Type Response Body: ${response.body}");
    debugPrint("========== SURVEY TYPE GET API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Survey type API returned empty response.");
    }

    final String responseText = response.body.trim().toLowerCase();

    if (responseText.startsWith("<!doctype html") ||
        responseText.startsWith("<html")) {
      throw Exception(
        "Server returned HTML error page. Please check survey type API.",
      );
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid survey type API response format.");
    }

    final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey type load failed.",
      );
    }

    final dynamic rawList = decoded["survey_type_list"];

    final List<_SurveyType> surveyTypes = rawList is List
        ? rawList
        .where((item) => item is Map)
        .map((item) {
      return _SurveyType.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where(
          (item) =>
      item.surveyTypeId.trim().isNotEmpty &&
          item.surveyTypeName.trim().isNotEmpty,
    )
        .where((item) => !_isMarketSurveyType(item))
        .toList()
        : <_SurveyType>[];

    surveyTypes.sort(
          (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
    );

    return surveyTypes;
  }

  _SurveyType? _findTargetSurveyType(List<_SurveyType> surveyTypes) {
    if (surveyTypes.isEmpty) return null;

    final String fixedId = _fixedSurveyTypeId.trim();

    if (fixedId.isNotEmpty) {
      for (final _SurveyType surveyType in surveyTypes) {
        if (surveyType.surveyTypeId.trim() == fixedId) {
          return surveyType;
        }
      }
    }

    return surveyTypes.first;
  }

  Future<List<_SurveyTypeField>> _getSurveyTypeFieldListFromApi({
    required String surveyTypeId,
  }) async {
    // এটি শুধু dropdown field/list load করে।
    // তাই ADMIN এবং USER—উভয় role থেকেই API call করা যাবে।
    final Map<String, dynamic> body = {
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
    };

    debugPrint("========== SURVEY TYPE FIELD POST API START ==========");
    debugPrint("POST URL: $_surveyTypeFieldApiUrl");
    debugPrint("POST Body: ${jsonEncode(body)}");

    final http.Response response = await http
        .post(
      Uri.parse(_surveyTypeFieldApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("Survey Field Status Code: ${response.statusCode}");
    debugPrint("Survey Field Response Body: ${response.body}");
    debugPrint("========== SURVEY TYPE FIELD POST API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Survey field API returned empty response.");
    }

    final String responseText = response.body.trim().toLowerCase();

    if (responseText.startsWith("<!doctype html") ||
        responseText.startsWith("<html")) {
      throw Exception(
        "Server returned HTML error page. Please check survey field API.",
      );
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid survey field API response format.");
    }

    final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey field load failed.",
      );
    }

    final dynamic rawList = decoded["survey_type_field_list"];

    final List<_SurveyTypeField> fields = rawList is List
        ? rawList
        .where((item) => item is Map)
        .map((item) {
      return _SurveyTypeField.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where(
          (item) =>
      item.id.trim().isNotEmpty &&
          item.labelName.trim().isNotEmpty &&
          item.fieldName.trim().isNotEmpty,
    )
        .toList()
        : <_SurveyTypeField>[];

    fields.sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));

    return fields;
  }

  Future<bool> _ensureRequiredLovFieldsExist({
    required String surveyTypeId,
    required List<_SurveyTypeField> existingFields,
  }) async {
    // Missing dropdown field creation শুধুমাত্র ADMIN-এর setup action।
    if (!widget.isAdmin) {
      return false;
    }

    bool createdAnyField = false;

    final List<_LovFieldConfig> configs = [
      _productNameConfig,
      _companyNameConfig,
    ];

    for (final _LovFieldConfig config in configs) {
      final _SurveyTypeField? existingField = _findFieldForConfig(
        existingFields,
        config,
      );

      if (existingField != null) {
        continue;
      }

      if (_createdLovFieldKeys.contains(config.key)) {
        continue;
      }

      await _putSurveyTypeFieldData(
        surveyTypeId: surveyTypeId,
        labelName: config.labelName,
        fieldName: config.fieldName,
        fieldType: config.fieldType,
        fieldApiName: config.fieldApiName,
        active: "Y",
      );

      _createdLovFieldKeys.add(config.key);
      createdAnyField = true;

      debugPrint(
        "Required LOV field created => "
            "${config.labelName}, ${config.fieldApiName}",
      );
    }

    return createdAnyField;
  }

  _SurveyTypeField? _findFieldForConfig(
      List<_SurveyTypeField> fields,
      _LovFieldConfig config,
      ) {
    final String configApiName = _normalizeFieldKey(config.fieldApiName);
    final String configLabel = _normalizeFieldKey(config.labelName);
    final String configFieldName = _normalizeFieldKey(config.fieldName);

    final List<_SurveyTypeField> lovFields = fields.where((field) {
      return field.isLov;
    }).toList();

    for (final _SurveyTypeField field in lovFields) {
      final String fieldApiName = _normalizeFieldKey(field.fieldApiName);

      if (fieldApiName.isNotEmpty && fieldApiName == configApiName) {
        return field;
      }
    }

    for (final _SurveyTypeField field in lovFields) {
      final String labelName = _normalizeFieldKey(field.labelName);
      final String fieldName = _normalizeFieldKey(field.fieldName);

      if (labelName == configLabel || fieldName == configFieldName) {
        return field;
      }
    }

    return null;
  }

  Future<Map<String, dynamic>> _putSurveyTypeFieldData({
    required String surveyTypeId,
    required String labelName,
    required String fieldName,
    required String fieldType,
    required String fieldApiName,
    required String active,
  }) async {
    if (!widget.isAdmin) {
      throw StateError("Only admin can create dropdown fields.");
    }

    final Map<String, dynamic> body = {
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
      "LABEL_NAME": labelName,
      "FIELD_NAME": fieldName,
      "FIELD_TYPE": fieldType,
      "FIELD_API_NAME": fieldApiName,
      "ACTIVE": active,
    };

    debugPrint("========== SURVEY TYPE FIELD PUT API START ==========");
    debugPrint("PUT URL: $_surveyTypeFieldApiUrl");
    debugPrint("PUT Body: ${jsonEncode(body)}");

    final http.Response response = await http
        .put(
      Uri.parse(_surveyTypeFieldApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("PUT Status Code: ${response.statusCode}");
    debugPrint("PUT Response Body: ${response.body}");
    debugPrint("========== SURVEY TYPE FIELD PUT API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Server returned an empty response.");
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid server response format.");
    }

    final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey field save failed.",
      );
    }

    return decoded;
  }

  Future<Map<String, dynamic>> _putLovItemData({
    required String fieldApiName,
    required String lovItemName,
    String active = "Y",
  }) async {
    if (!widget.isAdmin) {
      throw StateError("Only admin can add dropdown items.");
    }

    final Map<String, dynamic> body = {
      "FIELD_API_NAME": fieldApiName,
      "LOV_ITEM_NAME": lovItemName,
      "ACTIVE": active,
    };

    debugPrint("========== LOV ITEM PUT API START ==========");
    debugPrint("PUT URL: $_lovItemPutApiUrl");
    debugPrint("PUT Body: ${jsonEncode(body)}");

    final http.Response response = await http
        .put(
      Uri.parse(_lovItemPutApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("LOV ITEM PUT Status Code: ${response.statusCode}");
    debugPrint("LOV ITEM PUT Response Body: ${response.body}");
    debugPrint("========== LOV ITEM PUT API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Server returned an empty response.");
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid server response format.");
    }

    final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "LOV item save failed.",
      );
    }

    return decoded;
  }

  _LovItem? _safeSelectedLov({
    required _LovItem? selectedLov,
    required List<_LovItem> items,
  }) {
    if (selectedLov == null) return null;

    for (final _LovItem item in items) {
      if (item == selectedLov) {
        return item;
      }
    }

    return null;
  }

  _LovItem? _findLovByName({
    required List<_LovItem> items,
    required String lovItemName,
  }) {
    for (final _LovItem item in items) {
      if (item.lovItemName.trim().toLowerCase() ==
          lovItemName.trim().toLowerCase()) {
        return item;
      }
    }

    return null;
  }

  bool _containsLovNameIgnoreCase(List<_LovItem> items, String value) {
    return items.any(
          (item) =>
      item.lovItemName.trim().toLowerCase() == value.trim().toLowerCase(),
    );
  }

  Future<void> _showAddLovItemDialog({
    required _LovFieldConfig config,
    required _SurveyTypeField field,
  }) async {
    if (!widget.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Only admin can add dropdown items."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (field.fieldApiName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${config.labelName} FIELD_API_NAME is empty."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _addLovItemNameController.clear();

    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();
    bool dialogIsOpen = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Add ${config.labelName}"),
              content: Form(
                key: dialogFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "FIELD_API_NAME: ${field.fieldApiName}",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addLovItemNameController,
                        enabled: !_isAddingLovItem,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: config.labelName,
                          hintText: "Example: New ${config.labelName}",
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        validator: (value) {
                          final String text = value?.trim() ?? "";

                          if (text.isEmpty) {
                            return "${config.labelName} is required.";
                          }

                          if (_containsLovNameIgnoreCase(field.lovList, text)) {
                            return "This item already exists.";
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isAddingLovItem
                      ? null
                      : () {
                    dialogIsOpen = false;
                    Navigator.pop(dialogContext);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton.icon(
                  onPressed: _isAddingLovItem
                      ? null
                      : () async {
                    if (!(dialogFormKey.currentState?.validate() ?? false)) {
                      return;
                    }

                    final String lovItemName =
                    _addLovItemNameController.text.trim();

                    setState(() {
                      _isAddingLovItem = true;
                    });

                    setDialogState(() {});

                    try {
                      final Map<String, dynamic> result = await _putLovItemData(
                        fieldApiName: field.fieldApiName.trim(),
                        lovItemName: lovItemName,
                        active: "Y",
                      );

                      final String message = result["message"]?.toString() ??
                          "${config.labelName} saved successfully.";

                      if (!mounted) return;

                      dialogIsOpen = false;
                      Navigator.pop(dialogContext);

                      await _loadCompanyAndProductLovData();

                      final _SurveyTypeField? freshField =
                      config.key == _productNameConfig.key
                          ? _productNameField
                          : _companyNameField;

                      final _LovItem? freshLov = freshField == null
                          ? null
                          : _findLovByName(
                        items: freshField.lovList,
                        lovItemName: lovItemName,
                      );

                      if (!mounted) return;

                      if (freshLov != null) {
                        setState(() {
                          if (config.key == _productNameConfig.key) {
                            _selectedProductName = freshLov;
                          } else {
                            _selectedCompanyName = freshLov;
                          }
                        });
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e, s) {
                      debugPrint("Add ${config.labelName} LOV item error: $e");
                      debugPrint("$s");

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "${config.labelName} add failed: "
                                "${e.toString().replaceFirst("Exception: ", "")}",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isAddingLovItem = false;
                        });
                      }

                      if (dialogIsOpen) {
                        setDialogState(() {});
                      }
                    }
                  },
                  icon: _isAddingLovItem
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.add),
                  label: Text(_isAddingLovItem ? "Adding..." : "Add"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLovField({
    required _LovFieldConfig config,
    required _SurveyTypeField? field,
    required _LovItem? selectedValue,
    required ValueChanged<_LovItem?> onChanged,
  }) {
    final List<_LovItem> items = field?.lovList ?? <_LovItem>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<_LovItem>(
          value: selectedValue,
          isExpanded: true,
          decoration: _inputDecoration(
            label: config.labelName,
            hintText: _isLoadingLov
                ? "${config.labelName} loading..."
                : items.isEmpty
                ? "No ${config.labelName} found"
                : "Select ${config.labelName}",
          ),
          items: items.map((lov) {
            return DropdownMenuItem<_LovItem>(
              value: lov,
              child: Text(
                lov.lovItemName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (_isBottomSheetBusy || items.isEmpty)
              ? null
              : (value) {
            if (value == null) return;
            onChanged(value);
          },
          validator: (value) {
            if (_isLoadingLov) {
              return "${config.labelName} loading. Please wait.";
            }

            if (field == null) {
              return "${config.labelName} field not ready.";
            }

            if (value == null) {
              return "${config.labelName} is required.";
            }

            return null;
          },
        ),
        if (widget.isAdmin) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: (_isBottomSheetBusy || field == null)
                  ? null
                  : () => _showAddLovItemDialog(
                config: config,
                field: field,
              ),
              icon: _isAddingLovItem
                  ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.add),
              label: Text(
                _isAddingLovItem
                    ? "Adding..."
                    : "Add ${config.labelName}",
              ),
            ),
          ),
        ],
      ],
    );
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
              if (_isLoadingLov) ...[
                const LinearProgressIndicator(minHeight: 2),
                const SizedBox(height: 12),
                const Text(
                  "Company/Product dropdown loading...",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
              ],
              if (_lovLoadError != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _lovLoadError!,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                      IconButton(
                        tooltip: "Retry",
                        onPressed: _isLoadingLov
                            ? null
                            : _loadCompanyAndProductLovData,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _buildLovField(
                config: _productNameConfig,
                field: _productNameField,
                selectedValue: _selectedProductName,
                onChanged: (value) {
                  setState(() {
                    _selectedProductName = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              _buildLovField(
                config: _companyNameConfig,
                field: _companyNameField,
                selectedValue: _selectedCompanyName,
                onChanged: (value) {
                  setState(() {
                    _selectedCompanyName = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _marketSizeController,
                enabled: !_isBottomSheetBusy,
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
                enabled: !_isBottomSheetBusy,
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
                enabled: !_isBottomSheetBusy,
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
                      onPressed: _isBottomSheetBusy
                          ? null
                          : () {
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
                      onPressed: _isBottomSheetBusy
                          ? null
                          : () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }

                        final _LovItem? selectedProduct = _selectedProductName;
                        final _LovItem? selectedCompany = _selectedCompanyName;

                        if (selectedProduct == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Product Name is required."),
                            ),
                          );
                          return;
                        }

                        if (selectedCompany == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Company Name is required."),
                            ),
                          );
                          return;
                        }

                        FocusScope.of(context).unfocus();

                        final ProductEntryInput input = ProductEntryInput(
                          productName: selectedProduct.lovItemName.trim(),
                          companyName: selectedCompany.lovItemName.trim(),
                          marketSize: _marketSizeController.text.trim(),
                          marketShare: _marketShareController.text.trim(),
                          remarks: _remarksController.text.trim(),
                        );

                        setState(() {
                          _isSubmittingProduct = true;
                        });

                        final bool saved = await widget.onSave(input);

                        if (!mounted) return;

                        setState(() {
                          _isSubmittingProduct = false;

                          if (saved) {
                            _marketSizeController.clear();
                            _marketShareController.clear();
                            _remarksController.clear();
                          }
                        });
                      },
                      icon: _isSubmittingProduct
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.save),
                      label: Text(
                        _isSubmittingProduct ? "Saving..." : "Save",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SavedProductTable(
                entries: widget.savedEntries
                    .where(
                      (entry) =>
                  entry.marketId == widget.selectedMarket.id &&
                      entry.shopId == widget.selectedShop.id,
                )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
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

class _LovFieldConfig {
  final String key;
  final String labelName;
  final String fieldName;
  final String fieldType;
  final String fieldApiName;

  const _LovFieldConfig({
    required this.key,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
  });
}

class _SurveyType {
  final String surveyTypeId;
  final String surveyTypeName;
  final String surveyTypeDescription;
  final String active;

  const _SurveyType({
    required this.surveyTypeId,
    required this.surveyTypeName,
    required this.surveyTypeDescription,
    required this.active,
  });

  int get surveyTypeIdAsNumber {
    return int.tryParse(surveyTypeId) ?? 0;
  }

  factory _SurveyType.fromJson(Map<String, dynamic> json) {
    return _SurveyType(
      surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
          json["survey_type_id"]?.toString() ??
          "",
      surveyTypeName: json["SURVEY_TYPE_NAME"]?.toString() ??
          json["survey_type_name"]?.toString() ??
          "",
      surveyTypeDescription: json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
          json["survey_type_description"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }
}

class _SurveyTypeField {
  final String id;
  final String surveyTypeId;
  final int sequenceNo;
  final String labelName;
  final String fieldName;
  final String fieldType;
  final String fieldApiName;
  final String active;
  final List<_LovItem> lovList;

  const _SurveyTypeField({
    required this.id,
    required this.surveyTypeId,
    required this.sequenceNo,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
    required this.active,
    required this.lovList,
  });

  bool get isLov {
    return fieldType.trim().toLowerCase() == "lov";
  }

  factory _SurveyTypeField.fromJson(Map<String, dynamic> json) {
    final String seqnNoText = json["SEQN_NO"]?.toString() ??
        json["seqn_no"]?.toString() ??
        "0";

    final dynamic rawLovList = json["lov_list"] ?? json["LOV_LIST"];

    final List<_LovItem> lovList = rawLovList is List
        ? rawLovList
        .where((item) => item is Map)
        .map((item) {
      return _LovItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where((item) => item.lovItemName.trim().isNotEmpty)
        .toList()
        : <_LovItem>[];

    return _SurveyTypeField(
      id: json["ID"]?.toString() ?? json["id"]?.toString() ?? "",
      surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
          json["survey_type_id"]?.toString() ??
          "",
      sequenceNo: int.tryParse(seqnNoText) ?? 0,
      labelName: json["LABEL_NAME"]?.toString() ??
          json["label_name"]?.toString() ??
          "",
      fieldName: json["FIELD_NAME"]?.toString() ??
          json["field_name"]?.toString() ??
          "",
      fieldType: json["FIELD_TYPE"]?.toString() ??
          json["field_type"]?.toString() ??
          "text",
      fieldApiName: json["FIELD_API_NAME"]?.toString() ??
          json["field_api_name"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
      lovList: lovList,
    );
  }
}

class _LovItem {
  final String lovId;
  final String fieldApiName;
  final String lovItemNo;
  final String lovItemName;
  final String active;

  const _LovItem({
    required this.lovId,
    required this.fieldApiName,
    required this.lovItemNo,
    required this.lovItemName,
    required this.active,
  });

  factory _LovItem.fromJson(Map<String, dynamic> json) {
    return _LovItem(
      lovId: json["LOV_ID"]?.toString() ??
          json["lov_id"]?.toString() ??
          "",
      fieldApiName: json["FIELD_API_NAME"]?.toString() ??
          json["field_api_name"]?.toString() ??
          "",
      lovItemNo: json["LOV_ITEM_NO"]?.toString() ??
          json["lov_item_no"]?.toString() ??
          "",
      lovItemName: json["LOV_ITEM_NAME"]?.toString() ??
          json["lov_item_name"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is _LovItem &&
        other.lovId == lovId &&
        other.fieldApiName == fieldApiName &&
        other.lovItemNo == lovItemNo &&
        other.lovItemName == lovItemName;
  }

  @override
  int get hashCode {
    return Object.hash(
      lovId,
      fieldApiName,
      lovItemNo,
      lovItemName,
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


class _SavedProductTable extends StatefulWidget {
  const _SavedProductTable({required this.entries});

  final List<SavedProductEntry> entries;

  @override
  State<_SavedProductTable> createState() => _SavedProductTableState();
}

class _SavedProductTableState extends State<_SavedProductTable> {
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<SavedProductEntry> entries = widget.entries;
    return Container(
      constraints: const BoxConstraints(maxHeight: 230),
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              "Saved Data (${entries.length})",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Divider(height: 1),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                "No saved data found.",
                textAlign: TextAlign.center,
              ),
            )
          else
            Flexible(
              child: Scrollbar(
                controller: _horizontalScrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _horizontalScrollController,
                  primary: false,
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    controller: _verticalScrollController,
                    primary: false,
                    child: DataTable(
                      headingRowHeight: 44,
                      dataRowMinHeight: 44,
                      dataRowMaxHeight: 58,
                      columns: const [
                        DataColumn(label: Text("Company")),
                        DataColumn(label: Text("Category")),
                        DataColumn(label: Text("Market Share")),
                      ],
                      rows: entries.map((entry) {
                        return DataRow(
                          cells: [
                            DataCell(Text(entry.companyName)),
                            DataCell(Text(entry.productName)),
                            DataCell(Text(entry.marketShare)),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SavedProductEntry {
  const SavedProductEntry({
    required this.marketId,
    required this.marketName,
    required this.shopId,
    required this.shopName,
    required this.companyName,
    required this.productName,
    required this.marketSize,
    required this.marketShare,
    required this.remarks,
  });

  final int marketId;
  final String marketName;
  final int shopId;
  final String shopName;
  final String companyName;
  final String productName;
  final String marketSize;
  final String marketShare;
  final String remarks;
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






