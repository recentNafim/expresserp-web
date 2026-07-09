// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:http/http.dart' as http;
// import 'package:location/location.dart' as loc;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// class OpmC47Screen extends StatelessWidget {
//   const OpmC47Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-47-SCREEN";
//   static const String routePath = "/OPM-C-47-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC47Body(fromName: fromName);
//   }
// }
//
// class _OpmC47Body extends StatefulWidget {
//   const _OpmC47Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC47Body> createState() => _OpmC47BodyState();
// }
//
// class _OpmC47BodyState extends State<_OpmC47Body> {
//   static const String _marketListApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/market-list";
//
//   static const String _shopSaveApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/shop";
//
//   late UserInfoModel loggedUser;
//
//   final List<MarketInfo> _marketList = [];
//
//   MarketInfo? _selectedMarket;
//
//   bool _isLoadingMarket = false;
//   bool _isSavingShop = false;
//   bool _isProgressDialogShowing = false;
//
//   String? _marketError;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadMarketList();
//     });
//   }
//
//   int get _createdBy {
//     try {
//       final dynamic value = (loggedUser as dynamic).userName;
//       final int? id = int.tryParse(value?.toString() ?? "");
//       if (id != null) return id;
//     } catch (_) {}
//
//     try {
//       final dynamic value = (loggedUser as dynamic).userId;
//       final int? id = int.tryParse(value?.toString() ?? "");
//       if (id != null) return id;
//     } catch (_) {}
//
//     try {
//       final dynamic value = (loggedUser as dynamic).id;
//       final int? id = int.tryParse(value?.toString() ?? "");
//       if (id != null) return id;
//     } catch (_) {}
//
//     return 506618;
//   }
//
//   Future<void> _loadMarketList({
//     String? keepSelectedMarketKey,
//   }) async {
//     if (_isLoadingMarket) return;
//
//     final String? selectedKey = keepSelectedMarketKey ?? _selectedMarket?.key;
//
//     setState(() {
//       _isLoadingMarket = true;
//       _marketError = null;
//     });
//
//     try {
//       final Uri uri = Uri.parse(_marketListApiUrl);
//
//       debugPrint("========== MARKET LIST GET API START ==========");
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
//       debugPrint("Market List Status Code: ${response.statusCode}");
//       debugPrint("Market List Response Body: ${response.body}");
//       debugPrint("========== MARKET LIST GET API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Market list API returned empty response.");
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
//         throw Exception("Invalid market list API response format.");
//       }
//
//       final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Market list load failed.",
//         );
//       }
//
//       final dynamic rawMarketList = decoded["market_list"];
//
//       final List<MarketInfo> markets = rawMarketList is List
//           ? rawMarketList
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
//           .where((market) => market.marketName.trim().isNotEmpty)
//           .toList()
//           : <MarketInfo>[];
//
//       MarketInfo? newSelectedMarket;
//
//       if (selectedKey != null && selectedKey.trim().isNotEmpty) {
//         for (final MarketInfo market in markets) {
//           if (market.key == selectedKey) {
//             newSelectedMarket = market;
//             break;
//           }
//         }
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _marketList
//           ..clear()
//           ..addAll(markets);
//
//         _selectedMarket = newSelectedMarket;
//       });
//     } catch (e, s) {
//       debugPrint("MARKET LIST API ERROR => $e");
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
//   Future<void> _openAddShopBottomSheet() async {
//     final MarketInfo? selectedMarket = _selectedMarket;
//
//     if (selectedMarket == null) {
//       _showSnackBar("Please select market first.");
//       return;
//     }
//
//     final AddShopInput? input = await showModalBottomSheet<AddShopInput>(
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
//         return AddShopBottomSheet(
//           selectedMarket: selectedMarket,
//         );
//       },
//     );
//
//     if (input == null || !mounted) return;
//
//     await _saveMarketWiseShop(
//       selectedMarket: selectedMarket,
//       input: input,
//     );
//   }
//
//   Future<void> _saveMarketWiseShop({
//     required MarketInfo selectedMarket,
//     required AddShopInput input,
//   }) async {
//     if (_isSavingShop) return;
//
//     setState(() {
//       _isSavingShop = true;
//     });
//
//     _showProgressDialog("Shop saving...");
//
//     try {
//       final Uri uri = Uri.parse(_shopSaveApiUrl);
//
//       final Map<String, dynamic> payload = {
//         "marketId": selectedMarket.id,
//         "marketName": selectedMarket.marketName,
//         "marketFullAddress": selectedMarket.fullAddress.trim().isNotEmpty
//             ? selectedMarket.fullAddress.trim()
//             : input.shopAddress.trim(),
//         "marketDistrictName": input.marketDistrictName.trim(),
//         "marketThanaName": input.marketThanaName.trim(),
//         "shopName": input.shopName.trim(),
//         "ownerName": input.ownerName.trim(),
//         "contactNumber": input.contactNumber.trim(),
//         "shopAddress": input.shopAddress.trim(),
//         "latitude": input.latitude,
//         "longitude": input.longitude,
//         "activeFlag": "Y",
//         "createdBy": _createdBy,
//       };
//
//       debugPrint("========== MARKET WISE SHOP SAVE POST API START ==========");
//       debugPrint("POST URL: $uri");
//       debugPrint("POST BODY:");
//       debugPrint(const JsonEncoder.withIndent("  ").convert(payload));
//
//       final http.Response response = await http
//           .post(
//         uri,
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(payload),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Shop Save Status Code: ${response.statusCode}");
//       debugPrint("Shop Save Response Body: ${response.body}");
//       debugPrint("========== MARKET WISE SHOP SAVE POST API END ==========");
//
//       _hideProgressDialog();
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Shop save API returned empty response.");
//       }
//
//       final String responseText = response.body.trim().toLowerCase();
//
//       if (responseText.startsWith("<!doctype html") ||
//           responseText.startsWith("<html")) {
//         throw Exception(
//           "Server returned HTML error page. Please check ORDS POST API.",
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
//               "Shop save failed.",
//         );
//       }
//
//       if (!mounted) return;
//
//       await _showApiResponseDialog(
//         title: "Success",
//         isSuccess: true,
//         message:
//         responseMap["message"]?.toString() ?? "Shop saved successfully.",
//         details: responseMap,
//       );
//
//       await _loadMarketList(
//         keepSelectedMarketKey: selectedMarket.key,
//       );
//     } catch (e, s) {
//       debugPrint("SHOP SAVE API ERROR => $e");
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
//           _isSavingShop = false;
//         });
//       }
//     }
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
//     final String detailsText =
//     details == null ? "" : const JsonEncoder.withIndent("  ").convert(details);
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
//   InputDecoration _inputDecoration({
//     required String label,
//     String? hintText,
//     Widget? prefixIcon,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       hintText: hintText,
//       prefixIcon: prefixIcon,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       contentPadding: const EdgeInsets.symmetric(
//         horizontal: 12,
//         vertical: 12,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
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
//                             : "Select market",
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
//                     onPressed: _isLoadingMarket || _isSavingShop
//                         ? null
//                         : () => _loadMarketList(),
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
//               if (_isSavingShop) ...[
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
//                       children: [
//                         const Icon(
//                           Icons.error_outline,
//                           color: Colors.red,
//                           size: 36,
//                         ),
//                         const SizedBox(height: 8),
//                         const Text(
//                           "Market load failed.",
//                           textAlign: TextAlign.center,
//                           style: TextStyle(color: Colors.red),
//                         ),
//                         const SizedBox(height: 12),
//                         ElevatedButton.icon(
//                           onPressed: () => _loadMarketList(),
//                           icon: const Icon(Icons.refresh),
//                           label: const Text("Retry"),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               else if (_marketList.isEmpty)
//                   const Expanded(
//                     child: Center(
//                       child: Text(
//                         "No market found.",
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                   )
//                 else if (_selectedMarket == null)
//                     const Expanded(
//                       child: Center(
//                         child: Text(
//                           "Please select market.",
//                           textAlign: TextAlign.center,
//                           style: TextStyle(fontSize: 15),
//                         ),
//                       ),
//                     )
//                   else
//                     Expanded(
//                       child: Column(
//                         children: [
//                           _MarketDetailsCard(market: _selectedMarket!),
//                           const SizedBox(height: 18),
//                           SizedBox(
//                             width: double.infinity,
//                             height: 48,
//                             child: ElevatedButton.icon(
//                               style: ElevatedButton.styleFrom(
//                                 foregroundColor: Colors.white,
//                                 backgroundColor: Colors.green,
//                               ),
//                               onPressed:
//                               _isSavingShop ? null : _openAddShopBottomSheet,
//                               icon: const Icon(Icons.add),
//                               label: const Text(
//                                 "Add Shop",
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class AddShopBottomSheet extends StatefulWidget {
//   const AddShopBottomSheet({
//     super.key,
//     required this.selectedMarket,
//   });
//
//   final MarketInfo selectedMarket;
//
//   @override
//   State<AddShopBottomSheet> createState() => _AddShopBottomSheetState();
// }
//
// class _AddShopBottomSheetState extends State<AddShopBottomSheet> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   late final TextEditingController _marketDistrictController;
//   late final TextEditingController _marketThanaController;
//   late final TextEditingController _shopNameController;
//   late final TextEditingController _ownerNameController;
//   late final TextEditingController _contactNumberController;
//   late final TextEditingController _shopAddressController;
//
//   double? _latitude;
//   double? _longitude;
//
//   bool _isGettingLocation = false;
//   String? _locationError;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _marketDistrictController = TextEditingController();
//     _marketThanaController = TextEditingController();
//     _shopNameController = TextEditingController();
//     _ownerNameController = TextEditingController();
//     _contactNumberController = TextEditingController();
//     _shopAddressController = TextEditingController(
//       text: widget.selectedMarket.fullAddress,
//     );
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _getCurrentLocationAndAddress();
//     });
//   }
//
//   @override
//   void dispose() {
//     _marketDistrictController.dispose();
//     _marketThanaController.dispose();
//     _shopNameController.dispose();
//     _ownerNameController.dispose();
//     _contactNumberController.dispose();
//     _shopAddressController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _getCurrentLocationAndAddress() async {
//     if (_isGettingLocation) return;
//
//     setState(() {
//       _isGettingLocation = true;
//       _locationError = null;
//     });
//
//     try {
//       final loc.Location location = loc.Location();
//
//       bool serviceEnabled = await location.serviceEnabled();
//
//       if (!serviceEnabled) {
//         serviceEnabled = await location.requestService();
//
//         if (!serviceEnabled) {
//           throw Exception("Location service is disabled.");
//         }
//       }
//
//       loc.PermissionStatus permissionStatus = await location.hasPermission();
//
//       if (permissionStatus == loc.PermissionStatus.denied) {
//         permissionStatus = await location.requestPermission();
//       }
//
//       if (permissionStatus != loc.PermissionStatus.granted &&
//           permissionStatus != loc.PermissionStatus.grantedLimited) {
//         throw Exception("Location permission denied.");
//       }
//
//       final loc.LocationData locationData = await location.getLocation();
//
//       final double? lat = locationData.latitude;
//       final double? lng = locationData.longitude;
//
//       if (lat == null || lng == null) {
//         throw Exception("Unable to get latitude and longitude.");
//       }
//
//       setState(() {
//         _latitude = lat;
//         _longitude = lng;
//       });
//
//       await _setAddressFromCoordinates(lat, lng);
//     } catch (e, s) {
//       debugPrint("GET LOCATION ERROR => $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _locationError = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(_locationError ?? "Location fetch failed."),
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isGettingLocation = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _setAddressFromCoordinates(
//       double latitude,
//       double longitude,
//       ) async {
//     try {
//       final List<Placemark> placemarks = await placemarkFromCoordinates(
//         latitude,
//         longitude,
//       );
//
//       if (placemarks.isEmpty) return;
//
//       final Placemark place = placemarks.first;
//
//       final String district = _firstNotEmpty([
//         place.subAdministrativeArea,
//         place.administrativeArea,
//       ]);
//
//       final String thana = _firstNotEmpty([
//         place.subLocality,
//         place.locality,
//         place.thoroughfare,
//       ]);
//
//       final String address = _buildAddress(place);
//
//       if (!mounted) return;
//
//       setState(() {
//         if (_marketDistrictController.text.trim().isEmpty &&
//             district.trim().isNotEmpty) {
//           _marketDistrictController.text = district.trim();
//         }
//
//         if (_marketThanaController.text.trim().isEmpty &&
//             thana.trim().isNotEmpty) {
//           _marketThanaController.text = thana.trim();
//         }
//
//         if ((_shopAddressController.text.trim().isEmpty ||
//             _shopAddressController.text.trim() ==
//                 widget.selectedMarket.fullAddress.trim()) &&
//             address.trim().isNotEmpty) {
//           _shopAddressController.text = address.trim();
//         }
//       });
//     } catch (e, s) {
//       debugPrint("GEOCODING ERROR => $e");
//       debugPrint("$s");
//     }
//   }
//
//   String _firstNotEmpty(List<String?> values) {
//     for (final String? value in values) {
//       final String text = value?.trim() ?? "";
//
//       if (text.isNotEmpty) {
//         return text;
//       }
//     }
//
//     return "";
//   }
//
//   String _buildAddress(Placemark place) {
//     final List<String> parts = [
//       place.street,
//       place.subLocality,
//       place.locality,
//       place.subAdministrativeArea,
//       place.administrativeArea,
//       place.country,
//     ]
//         .where((value) => value != null && value.trim().isNotEmpty)
//         .map((value) => value!.trim())
//         .toSet()
//         .toList();
//
//     return parts.join(", ");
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
//                       "Add Market Wise Shop",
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
//               if (widget.selectedMarket.fullAddress.trim().isNotEmpty)
//                 Text(
//                   "Market Address: ${widget.selectedMarket.fullAddress}",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.grey.shade700,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               const SizedBox(height: 12),
//               _LocationStatusCard(
//                 isGettingLocation: _isGettingLocation,
//                 latitude: _latitude,
//                 longitude: _longitude,
//                 error: _locationError,
//                 onRefresh: _getCurrentLocationAndAddress,
//               ),
//               const SizedBox(height: 16),
//               // TextFormField(
//               //   controller: _marketDistrictController,
//               //   textInputAction: TextInputAction.next,
//               //   decoration: _inputDecoration(
//               //     label: "Market District Name",
//               //     hintText: "Example: Dhaka",
//               //   ),
//               //   validator: _requiredValidator,
//               // ),
//               // const SizedBox(height: 12),
//               // TextFormField(
//               //   controller: _marketThanaController,
//               //   textInputAction: TextInputAction.next,
//               //   decoration: _inputDecoration(
//               //     label: "Market Thana Name",
//               //     hintText: "Example: Badda",
//               //   ),
//               //   validator: _requiredValidator,
//               // ),
//               // const SizedBox(height: 12),
//               TextFormField(
//                 controller: _shopNameController,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Shop Name",
//                   hintText: "Example: Rafi Store",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _ownerNameController,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Owner Name",
//                   hintText: "Example: Md. Rafi",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _contactNumberController,
//                 keyboardType: TextInputType.phone,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Contact Number",
//                   hintText: "Example: 017XXXXXXXX",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 12),
//               TextFormField(
//                 controller: _shopAddressController,
//                 maxLines: 2,
//                 textInputAction: TextInputAction.done,
//                 decoration: _inputDecoration(
//                   label: "Shop Address",
//                   hintText: "Example: Badda, Dhaka",
//                 ),
//                 validator: _requiredValidator,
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
//                       onPressed: _isGettingLocation
//                           ? null
//                           : () {
//                         if (_latitude == null || _longitude == null) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text(
//                                 "Please get current location first.",
//                               ),
//                             ),
//                           );
//                           return;
//                         }
//
//                         if (!(_formKey.currentState?.validate() ??
//                             false)) {
//                           return;
//                         }
//
//                         FocusScope.of(context).unfocus();
//
//                         final AddShopInput input = AddShopInput(
//                           marketDistrictName:
//                           _marketDistrictController.text.trim(),
//                           marketThanaName:
//                           _marketThanaController.text.trim(),
//                           shopName: _shopNameController.text.trim(),
//                           ownerName: _ownerNameController.text.trim(),
//                           contactNumber:
//                           _contactNumberController.text.trim(),
//                           shopAddress:
//                           _shopAddressController.text.trim(),
//                           latitude: _latitude!,
//                           longitude: _longitude!,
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
// class _LocationStatusCard extends StatelessWidget {
//   const _LocationStatusCard({
//     required this.isGettingLocation,
//     required this.latitude,
//     required this.longitude,
//     required this.error,
//     required this.onRefresh,
//   });
//
//   final bool isGettingLocation;
//   final double? latitude;
//   final double? longitude;
//   final String? error;
//   final VoidCallback onRefresh;
//
//   @override
//   Widget build(BuildContext context) {
//     final bool hasLocation = latitude != null && longitude != null;
//
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: hasLocation ? Colors.green.shade50 : Colors.orange.shade50,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(
//           color: hasLocation ? Colors.green.shade300 : Colors.orange.shade300,
//         ),
//       ),
//       child: Row(
//         children: [
//           Icon(
//             hasLocation
//                 ? Icons.my_location
//                 : isGettingLocation
//                 ? Icons.location_searching
//                 : Icons.location_off,
//             color: hasLocation ? Colors.green : Colors.orange,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: isGettingLocation
//                 ? const Text(
//               "Getting current location...",
//               style: TextStyle(fontWeight: FontWeight.w600),
//             )
//                 : hasLocation
//                 ? Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   "Current location found",
//                   style: TextStyle(fontWeight: FontWeight.w700),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   "Lat: $latitude",
//                   style: const TextStyle(fontSize: 12),
//                 ),
//                 Text(
//                   "Lng: $longitude",
//                   style: const TextStyle(fontSize: 12),
//                 ),
//               ],
//             )
//                 : Text(
//               error ?? "Location not found.",
//               style: const TextStyle(fontWeight: FontWeight.w600),
//             ),
//           ),
//           IconButton(
//             tooltip: "Refresh Location",
//             onPressed: isGettingLocation ? null : onRefresh,
//             icon: isGettingLocation
//                 ? const SizedBox(
//               height: 18,
//               width: 18,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             )
//                 : const Icon(Icons.refresh),
//           ),
//         ],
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
//                   const SizedBox(height: 4),
//                   Text("Market ID: ${market.id}"),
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
//   String get key {
//     return "$id|${marketName.trim().toLowerCase()}|${fullAddress.trim().toLowerCase()}";
//   }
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
//         .where((shop) => shop.shopName.trim().isNotEmpty)
//         .toList()
//         : <ShopInfo>[];
//
//     return MarketInfo(
//       id: int.tryParse(
//         json["market_id"]?.toString() ??
//             json["MARKET_ID"]?.toString() ??
//             json["marketId"]?.toString() ??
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
//           json["marketFullAddress"]?.toString() ??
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
//     required this.shopName,
//     required this.ownerName,
//     required this.contactNumber,
//     required this.address,
//   });
//
//   final int id;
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
//         json["shop_id"]?.toString() ??
//             json["SHOP_ID"]?.toString() ??
//             json["shopId"]?.toString() ??
//             json["id"]?.toString() ??
//             "",
//       ) ??
//           fallbackId,
//       shopName: json["shop_name"]?.toString() ??
//           json["SHOP_NAME"]?.toString() ??
//           json["shopName"]?.toString() ??
//           "",
//       ownerName: json["owner_name"]?.toString() ??
//           json["OWNER_NAME"]?.toString() ??
//           json["ownerName"]?.toString() ??
//           "",
//       contactNumber: json["contact_number"]?.toString() ??
//           json["CONTACT_NUMBER"]?.toString() ??
//           json["contactNumber"]?.toString() ??
//           "",
//       address: json["shop_address"]?.toString() ??
//           json["SHOP_ADDRESS"]?.toString() ??
//           json["shopAddress"]?.toString() ??
//           json["address"]?.toString() ??
//           "",
//     );
//   }
// }
//
// class AddShopInput {
//   const AddShopInput({
//     required this.marketDistrictName,
//     required this.marketThanaName,
//     required this.shopName,
//     required this.ownerName,
//     required this.contactNumber,
//     required this.shopAddress,
//     required this.latitude,
//     required this.longitude,
//   });
//
//   final String marketDistrictName;
//   final String marketThanaName;
//   final String shopName;
//   final String ownerName;
//   final String contactNumber;
//   final String shopAddress;
//   final double latitude;
//   final double longitude;
// }






import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart' as loc;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC47Screen extends StatelessWidget {
  const OpmC47Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-47-SCREEN";
  static const String routePath = "/OPM-C-47-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC47Body(fromName: fromName);
  }
}

class _OpmC47Body extends StatefulWidget {
  const _OpmC47Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC47Body> createState() => _OpmC47BodyState();
}

class _OpmC47BodyState extends State<_OpmC47Body> {
  static const String _marketListApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/market-list";

  static const String _shopSaveApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/shop";

  late UserInfoModel loggedUser;

  final List<MarketInfo> _marketList = [];

  MarketInfo? _selectedMarket;

  bool _isLoadingMarket = false;
  bool _isSavingShop = false;
  bool _isProgressDialogShowing = false;

  String? _marketError;

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMarketList();
    });
  }

  int get _createdBy {
    try {
      final dynamic value = (loggedUser as dynamic).userName;
      final int? id = int.tryParse(value?.toString() ?? "");
      if (id != null) return id;
    } catch (_) {}

    try {
      final dynamic value = (loggedUser as dynamic).userId;
      final int? id = int.tryParse(value?.toString() ?? "");
      if (id != null) return id;
    } catch (_) {}

    try {
      final dynamic value = (loggedUser as dynamic).id;
      final int? id = int.tryParse(value?.toString() ?? "");
      if (id != null) return id;
    } catch (_) {}

    return 506618;
  }

  Future<void> _loadMarketList({
    String? keepSelectedMarketKey,
  }) async {
    if (_isLoadingMarket) return;

    final String? selectedKey = keepSelectedMarketKey ?? _selectedMarket?.key;

    setState(() {
      _isLoadingMarket = true;
      _marketError = null;
    });

    try {
      final Uri uri = Uri.parse(_marketListApiUrl);

      debugPrint("========== MARKET LIST GET API START ==========");
      debugPrint("GET URL: $uri");

      final http.Response response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Market List Status Code: ${response.statusCode}");
      debugPrint("Market List Response Body: ${response.body}");
      debugPrint("========== MARKET LIST GET API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Market list API returned empty response.");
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
        throw Exception("Invalid market list API response format.");
      }

      final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Market list load failed.",
        );
      }

      final dynamic rawMarketList = decoded["market_list"];

      final List<MarketInfo> markets = rawMarketList is List
          ? rawMarketList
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
          .where((market) => market.marketName.trim().isNotEmpty)
          .toList()
          : <MarketInfo>[];

      MarketInfo? newSelectedMarket;

      if (selectedKey != null && selectedKey.trim().isNotEmpty) {
        for (final MarketInfo market in markets) {
          if (market.key == selectedKey) {
            newSelectedMarket = market;
            break;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _marketList
          ..clear()
          ..addAll(markets);

        _selectedMarket = newSelectedMarket;
      });
    } catch (e, s) {
      debugPrint("MARKET LIST API ERROR => $e");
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

  Future<void> _openAddShopBottomSheet() async {
    final MarketInfo? selectedMarket = _selectedMarket;

    if (selectedMarket == null) {
      _showSnackBar("Please select market first.");
      return;
    }

    final AddShopInput? input = await showModalBottomSheet<AddShopInput>(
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
        return AddShopBottomSheet(
          selectedMarket: selectedMarket,
        );
      },
    );

    if (input == null || !mounted) return;

    await _saveMarketWiseShop(
      selectedMarket: selectedMarket,
      input: input,
    );
  }

  Future<void> _saveMarketWiseShop({
    required MarketInfo selectedMarket,
    required AddShopInput input,
  }) async {
    if (_isSavingShop) return;

    setState(() {
      _isSavingShop = true;
    });

    _showProgressDialog("Shop saving...");

    try {
      final Uri uri = Uri.parse(_shopSaveApiUrl);

      final Map<String, dynamic> payload = {
        "marketId": selectedMarket.id,
        "marketName": selectedMarket.marketName,
        "marketFullAddress": selectedMarket.fullAddress.trim().isNotEmpty
            ? selectedMarket.fullAddress.trim()
            : input.shopAddress.trim(),
        "marketDistrictName": input.marketDistrictName.trim(),
        "marketThanaName": input.marketThanaName.trim(),
        "shopName": input.shopName.trim(),
        "ownerName": input.ownerName.trim(),
        "contactNumber": input.contactNumber.trim(),
        "shopAddress": input.shopAddress.trim(),
        "latitude": input.latitude,
        "longitude": input.longitude,
        "activeFlag": "Y",
        "createdBy": _createdBy,
      };

      debugPrint("========== MARKET WISE SHOP SAVE POST API START ==========");
      debugPrint("POST URL: $uri");
      debugPrint("POST BODY:");
      debugPrint(const JsonEncoder.withIndent("  ").convert(payload));

      final http.Response response = await http
          .post(
        uri,
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Shop Save Status Code: ${response.statusCode}");
      debugPrint("Shop Save Response Body: ${response.body}");
      debugPrint("========== MARKET WISE SHOP SAVE POST API END ==========");

      _hideProgressDialog();

      if (response.body.trim().isEmpty) {
        throw Exception("Shop save API returned empty response.");
      }

      final String responseText = response.body.trim().toLowerCase();

      if (responseText.startsWith("<!doctype html") ||
          responseText.startsWith("<html")) {
        throw Exception(
          "Server returned HTML error page. Please check ORDS POST API.",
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
              "Shop save failed.",
        );
      }

      if (!mounted) return;

      await _showApiResponseDialog(
        title: "Success",
        isSuccess: true,
        message:
        responseMap["message"]?.toString() ?? "Shop saved successfully.",
        details: responseMap,
      );

      await _loadMarketList(
        keepSelectedMarketKey: selectedMarket.key,
      );
    } catch (e, s) {
      debugPrint("SHOP SAVE API ERROR => $e");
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
          _isSavingShop = false;
        });
      }
    }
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

    final String detailsText =
    details == null ? "" : const JsonEncoder.withIndent("  ").convert(details);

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

  InputDecoration _inputDecoration({
    required String label,
    String? hintText,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opn47"+widget.fromName),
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
                            : "Select market",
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
                    onPressed: _isLoadingMarket || _isSavingShop
                        ? null
                        : () => _loadMarketList(),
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
              if (_isSavingShop) ...[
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
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 36,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Market load failed.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _loadMarketList(),
                          icon: const Icon(Icons.refresh),
                          label: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_marketList.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text(
                        "No market found.",
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else if (_selectedMarket == null)
                    const Expanded(
                      child: Center(
                        child: Text(
                          "Please select market.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Column(
                        children: [
                          _MarketDetailsCard(market: _selectedMarket!),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.green,
                              ),
                              onPressed:
                              _isSavingShop ? null : _openAddShopBottomSheet,
                              icon: const Icon(Icons.add),
                              label: const Text(
                                "Add Shop",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddShopBottomSheet extends StatefulWidget {
  const AddShopBottomSheet({
    super.key,
    required this.selectedMarket,
  });

  final MarketInfo selectedMarket;

  @override
  State<AddShopBottomSheet> createState() => _AddShopBottomSheetState();
}

class _AddShopBottomSheetState extends State<AddShopBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _marketDistrictController;
  late final TextEditingController _marketThanaController;
  late final TextEditingController _shopNameController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _contactNumberController;
  late final TextEditingController _shopAddressController;

  double? _latitude;
  double? _longitude;

  bool _isGettingLocation = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();

    _marketDistrictController = TextEditingController();
    _marketThanaController = TextEditingController();
    _shopNameController = TextEditingController();
    _ownerNameController = TextEditingController();
    _contactNumberController = TextEditingController();
    _shopAddressController = TextEditingController(
      text: widget.selectedMarket.fullAddress,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getCurrentLocationAndAddress();
    });
  }

  @override
  void dispose() {
    _marketDistrictController.dispose();
    _marketThanaController.dispose();
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _contactNumberController.dispose();
    _shopAddressController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocationAndAddress() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
      _locationError = null;
    });

    try {
      final loc.Location location = loc.Location();

      bool serviceEnabled = await location.serviceEnabled();

      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();

        if (!serviceEnabled) {
          throw Exception("Location service is disabled.");
        }
      }

      loc.PermissionStatus permissionStatus = await location.hasPermission();

      if (permissionStatus == loc.PermissionStatus.denied) {
        permissionStatus = await location.requestPermission();
      }

      if (permissionStatus != loc.PermissionStatus.granted &&
          permissionStatus != loc.PermissionStatus.grantedLimited) {
        throw Exception("Location permission denied.");
      }

      final loc.LocationData locationData = await location.getLocation();

      final double? lat = locationData.latitude;
      final double? lng = locationData.longitude;

      if (lat == null || lng == null) {
        throw Exception("Unable to get latitude and longitude.");
      }

      setState(() {
        _latitude = lat;
        _longitude = lng;
      });

      await _setAddressFromCoordinates(lat, lng);
    } catch (e, s) {
      debugPrint("GET LOCATION ERROR => $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _locationError = e.toString().replaceFirst("Exception: ", "");
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_locationError ?? "Location fetch failed."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  Future<void> _setAddressFromCoordinates(
      double latitude,
      double longitude,
      ) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) return;

      final Placemark place = placemarks.first;

      final String district = _firstNotEmpty([
        place.subAdministrativeArea,
        place.administrativeArea,
      ]);

      final String thana = _firstNotEmpty([
        place.subLocality,
        place.locality,
        place.thoroughfare,
      ]);

      final String address = _buildAddress(place);

      if (!mounted) return;

      setState(() {
        if (_marketDistrictController.text.trim().isEmpty &&
            district.trim().isNotEmpty) {
          _marketDistrictController.text = district.trim();
        }

        if (_marketThanaController.text.trim().isEmpty &&
            thana.trim().isNotEmpty) {
          _marketThanaController.text = thana.trim();
        }

        if ((_shopAddressController.text.trim().isEmpty ||
            _shopAddressController.text.trim() ==
                widget.selectedMarket.fullAddress.trim()) &&
            address.trim().isNotEmpty) {
          _shopAddressController.text = address.trim();
        }
      });
    } catch (e, s) {
      debugPrint("GEOCODING ERROR => $e");
      debugPrint("$s");
    }
  }

  String _firstNotEmpty(List<String?> values) {
    for (final String? value in values) {
      final String text = value?.trim() ?? "";

      if (text.isNotEmpty) {
        return text;
      }
    }

    return "";
  }

  String _buildAddress(Placemark place) {
    final List<String> parts = [
      place.street,
      place.subLocality,
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea,
      place.country,
    ]
        .where((value) => value != null && value.trim().isNotEmpty)
        .map((value) => value!.trim())
        .toSet()
        .toList();

    return parts.join(", ");
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);

    final double keyboardBottom = mediaQuery.viewInsets.bottom;
    final double systemBottom = mediaQuery.viewPadding.bottom;

    final double bottomPadding =
    keyboardBottom > 0 ? keyboardBottom + 16 : systemBottom + 20;

    final bool hasLocation = _latitude != null && _longitude != null;

    final String locationHelperText = _isGettingLocation
        ? "Getting current location..."
        : hasLocation
        ? "Current location found | Lat: $_latitude | Lng: $_longitude"
        : (_locationError ?? "Location not found. Tap refresh to get location.");

    final Color locationStatusColor = hasLocation ? Colors.green : Colors.orange;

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
                      "Add Market Wise Shop",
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
              if (widget.selectedMarket.fullAddress.trim().isNotEmpty)
                Text(
                  "Market Address: ${widget.selectedMarket.fullAddress}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: 12),
              // TextFormField(
              //   controller: _marketDistrictController,
              //   textInputAction: TextInputAction.next,
              //   decoration: _inputDecoration(
              //     label: "Market District Name",
              //     hintText: "Example: Dhaka",
              //   ),
              //   validator: _requiredValidator,
              // ),
              // const SizedBox(height: 12),
              // TextFormField(
              //   controller: _marketThanaController,
              //   textInputAction: TextInputAction.next,
              //   decoration: _inputDecoration(
              //     label: "Market Thana Name",
              //     hintText: "Example: Badda",
              //   ),
              //   validator: _requiredValidator,
              // ),
              // const SizedBox(height: 12),
              TextFormField(
                controller: _shopNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Shop Name",
                  hintText: "Example: Rafi Store",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ownerNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Owner Name",
                  hintText: "Example: Md. Rafi",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactNumberController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Contact Number",
                  hintText: "Example: 017XXXXXXXX",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _shopAddressController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration(
                  label: "Shop Address",
                  hintText: "Example: Badda, Dhaka",
                  helperText: locationHelperText,
                  helperMaxLines: 3,
                  prefixIcon: Icon(
                    hasLocation
                        ? Icons.my_location
                        : _isGettingLocation
                        ? Icons.location_searching
                        : Icons.location_off,
                    color: locationStatusColor,
                  ),
                  suffixIcon: IconButton(
                    tooltip: "Refresh Location",
                    onPressed: _isGettingLocation
                        ? null
                        : () {
                      FocusScope.of(context).unfocus();
                      _getCurrentLocationAndAddress();
                    },
                    icon: _isGettingLocation
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.refresh),
                  ),
                ),
                validator: _requiredValidator,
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
                      onPressed: _isGettingLocation
                          ? null
                          : () {
                        if (_latitude == null || _longitude == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Please get current location first.",
                              ),
                            ),
                          );
                          return;
                        }

                        if (!(_formKey.currentState?.validate() ??
                            false)) {
                          return;
                        }

                        FocusScope.of(context).unfocus();

                        final AddShopInput input = AddShopInput(
                          marketDistrictName:
                          _marketDistrictController.text.trim(),
                          marketThanaName:
                          _marketThanaController.text.trim(),
                          shopName: _shopNameController.text.trim(),
                          ownerName: _ownerNameController.text.trim(),
                          contactNumber:
                          _contactNumberController.text.trim(),
                          shopAddress:
                          _shopAddressController.text.trim(),
                          latitude: _latitude!,
                          longitude: _longitude!,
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

  InputDecoration _inputDecoration({
    required String label,
    String? hintText,
    String? helperText,
    int? helperMaxLines,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      helperText: helperText,
      helperMaxLines: helperMaxLines,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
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
                  const SizedBox(height: 4),
                  Text("Market ID: ${market.id}"),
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

  String get key {
    return "$id|${marketName.trim().toLowerCase()}|${fullAddress.trim().toLowerCase()}";
  }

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
        .where((shop) => shop.shopName.trim().isNotEmpty)
        .toList()
        : <ShopInfo>[];

    return MarketInfo(
      id: int.tryParse(
        json["market_id"]?.toString() ??
            json["MARKET_ID"]?.toString() ??
            json["marketId"]?.toString() ??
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
          json["marketFullAddress"]?.toString() ??
          json["fullAddress"]?.toString() ??
          "",
      shopList: shops,
    );
  }
}

class ShopInfo {
  const ShopInfo({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.contactNumber,
    required this.address,
  });

  final int id;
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
        json["shop_id"]?.toString() ??
            json["SHOP_ID"]?.toString() ??
            json["shopId"]?.toString() ??
            json["id"]?.toString() ??
            "",
      ) ??
          fallbackId,
      shopName: json["shop_name"]?.toString() ??
          json["SHOP_NAME"]?.toString() ??
          json["shopName"]?.toString() ??
          "",
      ownerName: json["owner_name"]?.toString() ??
          json["OWNER_NAME"]?.toString() ??
          json["ownerName"]?.toString() ??
          "",
      contactNumber: json["contact_number"]?.toString() ??
          json["CONTACT_NUMBER"]?.toString() ??
          json["contactNumber"]?.toString() ??
          "",
      address: json["shop_address"]?.toString() ??
          json["SHOP_ADDRESS"]?.toString() ??
          json["shopAddress"]?.toString() ??
          json["address"]?.toString() ??
          "",
    );
  }
}

class AddShopInput {
  const AddShopInput({
    required this.marketDistrictName,
    required this.marketThanaName,
    required this.shopName,
    required this.ownerName,
    required this.contactNumber,
    required this.shopAddress,
    required this.latitude,
    required this.longitude,
  });

  final String marketDistrictName;
  final String marketThanaName;
  final String shopName;
  final String ownerName;
  final String contactNumber;
  final String shopAddress;
  final double latitude;
  final double longitude;
}