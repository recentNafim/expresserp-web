//
//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:http/http.dart' as http;
// import 'package:location/location.dart' as loc;
//
// import 'package:pran_rfl_erp/app_data/models/qr_user_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/qr_user_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
//
// class OpmC39Screen extends StatelessWidget {
//   const OpmC39Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-39-SCREEN";
//   static const String routePath = "/OPM-C-39-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<QrUserBloc>(
//           create: (context) => QrUserBloc(getService())..add(GetQrUsers()),
//         ),
//         BlocProvider<VariableStateHandlerCubit<QrUserData>>(
//           create: (context) => VariableStateHandlerCubit<QrUserData>(),
//         ),
//       ],
//       child: _OpmC39Body(fromName: fromName),
//     );
//   }
// }
//
// class _OpmC39Body extends StatefulWidget {
//   const _OpmC39Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC39Body> createState() => _OpmC39BodyState();
// }
//
// class _OpmC39BodyState extends State<_OpmC39Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   static const String _categoryApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";
//
//   static const String _saveApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";
//
//   late UserInfoModel loggedUser;
//
//   final loc.Location _location = loc.Location();
//
//   final TextEditingController _marketNameController = TextEditingController();
//   final TextEditingController _marketSizeController = TextEditingController();
//   final TextEditingController _marketShareController = TextEditingController();
//
//   final List<_ItemCategory> _categoryList = [];
//
//   bool _isLoadingCategory = false;
//   String? _categoryError;
//   String? _selectedItemClassId;
//
//   bool _isLoadingLocation = false;
//   String? _locationError;
//
//   bool _isSaving = false;
//
//   loc.LocationData? _currentLocation;
//   _BangladeshLocationInfo? _locationInfo;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _getCategoryList();
//       _getCurrentLocation();
//     });
//   }
//
//   @override
//   void dispose() {
//     _marketNameController.dispose();
//     _marketSizeController.dispose();
//     _marketShareController.dispose();
//     super.dispose();
//   }
//
//   String? _getLoggedUserCompId() {
//     try {
//       final dynamic rawUser = loggedUser;
//       final dynamic json = rawUser.toJson();
//
//       if (json is Map) {
//         final possibleKeys = [
//           "compId",
//           "COMP_ID",
//           "companyId",
//           "COMPANY_ID",
//           "comp_id",
//           "companyCode",
//           "COMPANY_CODE",
//           "compCode",
//           "COMP_CODE",
//         ];
//
//         for (final key in possibleKeys) {
//           final value = json[key];
//           if (value != null && value.toString().trim().isNotEmpty) {
//             return value.toString().trim();
//           }
//         }
//       }
//     } catch (_) {}
//
//     return null;
//   }
//
//   Future<void> _getCategoryList() async {
//     setState(() {
//       _isLoadingCategory = true;
//       _categoryError = null;
//     });
//
//     try {
//       debugPrint("========== OPM-C-39 CATEGORY API START ==========");
//       debugPrint("Category API URL: $_categoryApiUrl");
//
//       final uri = Uri.parse(_categoryApiUrl);
//       final response = await http.get(uri).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("Category API Status Code: ${response.statusCode}");
//       debugPrint("Category API Response Body: ${response.body}");
//
//       if (response.statusCode != 200) {
//         throw Exception("Category API failed. Status: ${response.statusCode}");
//       }
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Category API returned an empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid category API response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Category load failed.",
//         );
//       }
//
//       final rawList = decoded["item_class_list"];
//
//       if (rawList is! List) {
//         throw Exception("item_class_list not found in category API response.");
//       }
//
//       final categories = rawList
//           .where((item) => item is Map)
//           .map((item) {
//         final map = Map<String, dynamic>.from(item as Map);
//         return _ItemCategory.fromJson(map);
//       })
//           .where(
//             (item) =>
//         item.itemClassId.trim().isNotEmpty &&
//             item.itemClassName.trim().isNotEmpty,
//       )
//           .toList();
//
//       categories.sort(
//             (a, b) => a.itemClassName.toLowerCase().compareTo(
//           b.itemClassName.toLowerCase(),
//         ),
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _categoryList
//           ..clear()
//           ..addAll(categories);
//
//         if (_categoryList.isNotEmpty) {
//           final selectedStillExists = _categoryList.any(
//                 (item) => item.itemClassId == _selectedItemClassId,
//           );
//
//           if (_selectedItemClassId == null || !selectedStillExists) {
//             _selectedItemClassId = _categoryList.first.itemClassId;
//           }
//         } else {
//           _selectedItemClassId = null;
//         }
//
//         _isLoadingCategory = false;
//       });
//
//       final selectedCategory = _getSelectedCategory();
//
//       debugPrint("Loaded Category Count: ${_categoryList.length}");
//       debugPrint("Selected Category ID: ${selectedCategory?.itemClassId}");
//       debugPrint("Selected Category Name: ${selectedCategory?.itemClassName}");
//       debugPrint("========== OPM-C-39 CATEGORY API END ==========");
//     } catch (e, s) {
//       debugPrint("OPM-C-39 category API error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingCategory = false;
//         _categoryError = "Category load failed: $e";
//       });
//     }
//   }
//
//   Future<void> _getCurrentLocation() async {
//     setState(() {
//       _isLoadingLocation = true;
//       _locationError = null;
//     });
//
//     try {
//       debugPrint("========== OPM-C-39 LOCATION START ==========");
//
//       bool serviceEnabled = await _location.serviceEnabled();
//       debugPrint("Location service enabled: $serviceEnabled");
//
//       if (!serviceEnabled) {
//         serviceEnabled = await _location.requestService();
//         debugPrint("Location service request result: $serviceEnabled");
//
//         if (!serviceEnabled) {
//           if (!mounted) return;
//
//           setState(() {
//             _isLoadingLocation = false;
//             _locationError =
//             "Location service is disabled. Please enable GPS/location.";
//           });
//           return;
//         }
//       }
//
//       loc.PermissionStatus permissionStatus = await _location.hasPermission();
//       debugPrint("Location permission status: $permissionStatus");
//
//       if (permissionStatus == loc.PermissionStatus.denied) {
//         permissionStatus = await _location.requestPermission();
//         debugPrint("Location permission request result: $permissionStatus");
//       }
//
//       if (permissionStatus != loc.PermissionStatus.granted &&
//           permissionStatus != loc.PermissionStatus.grantedLimited) {
//         if (!mounted) return;
//
//         setState(() {
//           _isLoadingLocation = false;
//           _locationError =
//           "Location permission was not allowed. Please allow location permission.";
//         });
//         return;
//       }
//
//       await _location.changeSettings(
//         accuracy: loc.LocationAccuracy.high,
//         interval: 1000,
//         distanceFilter: 0,
//       );
//
//       final locationData = await _location.getLocation();
//
//       debugPrint("Latitude: ${locationData.latitude}");
//       debugPrint("Longitude: ${locationData.longitude}");
//
//       if (locationData.latitude == null || locationData.longitude == null) {
//         if (!mounted) return;
//
//         setState(() {
//           _isLoadingLocation = false;
//           _locationError = "Latitude/Longitude not found.";
//         });
//         return;
//       }
//
//       await setLocaleIdentifier("en_US");
//
//       final placemarks = await placemarkFromCoordinates(
//         locationData.latitude!,
//         locationData.longitude!,
//       );
//
//       final placemark = placemarks.isNotEmpty ? placemarks.first : null;
//
//       debugPrint("========== PLACEMARK DETAILS START ==========");
//       debugPrint("name: ${placemark?.name}");
//       debugPrint("street: ${placemark?.street}");
//       debugPrint("**************subLocality: ${placemark?.subLocality}***************");
//       debugPrint("**************locality: ${placemark?.locality}");
//       debugPrint("subAdministrativeArea: ${placemark?.subAdministrativeArea}");
//       debugPrint("administrativeArea: ${placemark?.administrativeArea}");
//       debugPrint("postalCode: ${placemark?.postalCode}");
//       debugPrint("country: ${placemark?.country}");
//       debugPrint("========== PLACEMARK DETAILS END ==========");
//
//       final locationInfo = _BangladeshLocationInfo.fromPlacemark(placemark);
//
//       debugPrint("Full Address: ${locationInfo.fullAddress}");
//       debugPrint("District Name: ${locationInfo.districtName}");
//       debugPrint("Thana Name: ${locationInfo.thanaName}");
//       debugPrint("========== OPM-C-39 LOCATION END ==========");
//
//       if (!mounted) return;
//
//       setState(() {
//         _currentLocation = locationData;
//         _locationInfo = locationInfo;
//         _isLoadingLocation = false;
//       });
//     } catch (e, s) {
//       debugPrint("OPM-C-39 location error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingLocation = false;
//         _locationError = "Location load failed: $e";
//       });
//     }
//   }
//
//   _ItemCategory? _getSelectedCategory() {
//     if (_selectedItemClassId == null) return null;
//
//     for (final item in _categoryList) {
//       if (item.itemClassId == _selectedItemClassId) {
//         return item;
//       }
//     }
//
//     return null;
//   }
//
//   Future<Map<String, dynamic>> _postMarketSizeData({
//     required String userId,
//     required String categoryId,
//     required String categoryName,
//     required String marketName,
//     required String marketSize,
//     required String marketShare,
//     required String fullAddress,
//     required double latitude,
//     required double longitude,
//     required String? compId,
//     required String districtName,
//     required String thanaName,
//   }) async {
//     final body = {
//       "userId": userId,
//       "categoryId": categoryId,
//       "categoryName": categoryName,
//       "marketName": marketName,
//       "marketSize": marketSize,
//       "marketShare": marketShare,
//       "fullAddress": fullAddress,
//       "latitude": latitude.toString(),
//       "longitude": longitude.toString(),
//       "compId": compId,
//       "districtName": districtName,
//       "thanaName": thanaName,
//     };
//
//     debugPrint("========== OPM-C-39 SAVE API START ==========");
//     debugPrint("POST URL: $_saveApiUrl");
//     debugPrint("POST Body: ${jsonEncode(body)}");
//
//     final response = await http
//         .post(
//       Uri.parse(_saveApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("POST Status Code: ${response.statusCode}");
//     debugPrint("POST Response Body: ${response.body}");
//     debugPrint("========== OPM-C-39 SAVE API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Server returned an empty response.");
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid server response format.");
//     }
//
//     final apiStatusCode = decoded["status_code"]?.toString();
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Market share save failed.",
//       );
//     }
//
//     return decoded;
//   }
//
//   Future<void> _saveData() async {
//     if (!(_formKey.currentState?.validate() ?? false)) {
//       return;
//     }
//
//     final selectedCategory = _getSelectedCategory();
//
//     if (selectedCategory == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select category."),
//         ),
//       );
//       return;
//     }
//
//     if (_currentLocation == null || _locationInfo == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Location data has not loaded yet."),
//         ),
//       );
//       return;
//     }
//
//     final categoryId = selectedCategory.itemClassId;
//     final categoryName = selectedCategory.itemClassName;
//
//     final marketName = _marketNameController.text.trim();
//     final marketSize = _marketSizeController.text.trim();
//     final marketShare = _marketShareController.text.trim();
//
//     final location = _currentLocation!;
//     final info = _locationInfo!;
//
//     final latitude = location.latitude;
//     final longitude = location.longitude;
//
//     if (latitude == null || longitude == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Latitude/Longitude not found."),
//         ),
//       );
//       return;
//     }
//
//     final compId = _getLoggedUserCompId();
//
//     debugPrint("========== OPM-C-39 SAVE DATA START ==========");
//     debugPrint("User ID: ${loggedUser.userId}");
//     debugPrint("Category ID: $categoryId");
//     debugPrint("Category Name: $categoryName");
//     debugPrint("Market Name: $marketName");
//     debugPrint("Market Size: $marketSize");
//     debugPrint("Market Share: $marketShare");
//     debugPrint("Full Address: ${info.fullAddress}");
//     debugPrint("Latitude: $latitude");
//     debugPrint("Longitude: $longitude");
//     debugPrint("Comp ID: $compId");
//     debugPrint("District Name: ${info.districtName}");
//     debugPrint("Thana Name: ${info.thanaName}");
//     debugPrint("========== OPM-C-39 SAVE DATA END ==========");
//
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       final result = await _postMarketSizeData(
//         userId: loggedUser.userId.toString(),
//         categoryId: categoryId,
//         categoryName: categoryName,
//         marketName: marketName,
//         marketSize: marketSize,
//         marketShare: marketShare,
//         fullAddress: info.fullAddress,
//         latitude: latitude,
//         longitude: longitude,
//         compId: compId,
//         districtName: info.districtName,
//         thanaName: info.thanaName,
//       );
//
//       if (!mounted) return;
//
//       final message =
//           result["message"]?.toString() ?? "Market share data saved successfully.";
//       final savedId = result["id"]?.toString() ?? "";
//
//       _marketNameController.clear();
//       _marketSizeController.clear();
//       _marketShareController.clear();
//
//       FocusScope.of(context).unfocus();
//
//       showDialog(
//         context: context,
//         builder: (_) {
//           return AlertDialog(
//             title: const Text("Success"),
//             content: Text(
//               savedId.trim().isEmpty ? message : "$message\n\nID: $savedId",
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//                 child: const Text("OK"),
//               ),
//             ],
//           );
//         },
//       );
//     } catch (e, s) {
//       debugPrint("OPM-C-39 save error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Save failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSaving = false;
//         });
//       }
//     }
//   }
//
//   String? _requiredNumberValidator(String? value, String message) {
//     final text = value?.trim() ?? "";
//
//     if (text.isEmpty) {
//       return message;
//     }
//
//     final parsed = num.tryParse(text.replaceAll(",", ""));
//
//     if (parsed == null) {
//       return "Please enter a valid number.";
//     }
//
//     return null;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               _buildCategoryDropdown(),
//               const SizedBox(height: 12),
//               _buildTextField(
//                 controller: _marketNameController,
//                 label: "Market Name",
//                 hint: "Enter market name",
//                 keyboardType: TextInputType.text,
//                 validator: (value) {
//                   if (value == null || value.trim().isEmpty) {
//                     return "Market name is required.";
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 12),
//               _buildTextField(
//                 controller: _marketSizeController,
//                 label: "Market Size",
//                 hint: "Enter market size",
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 validator: (value) {
//                   return _requiredNumberValidator(
//                     value,
//                     "Market size is required.",
//                   );
//                 },
//               ),
//               const SizedBox(height: 12),
//               _buildTextField(
//                 controller: _marketShareController,
//                 label: "Market Share",
//                 hint: "Enter market share",
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 validator: (value) {
//                   return _requiredNumberValidator(
//                     value,
//                     "Market share is required.",
//                   );
//                 },
//               ),
//               const SizedBox(height: 16),
//               _buildLocationCard(context),
//               const SizedBox(height: 16),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton.icon(
//                   onPressed:
//                   (_isLoadingLocation || _isLoadingCategory || _isSaving)
//                       ? null
//                       : _saveData,
//                   icon: _isSaving
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                       : const Icon(Icons.save),
//                   label: Text(_isSaving ? "Saving..." : "Save"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCategoryDropdown() {
//     if (_isLoadingCategory) {
//       return const InputDecorator(
//         decoration: InputDecoration(
//           labelText: "Category",
//           border: OutlineInputBorder(),
//           contentPadding: EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 12,
//           ),
//         ),
//         child: Row(
//           children: [
//             SizedBox(
//               height: 20,
//               width: 20,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Text("Category loading..."),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         DropdownButtonFormField<String>(
//           value: _selectedItemClassId,
//           isExpanded: true,
//           decoration: const InputDecoration(
//             labelText: "Category",
//             hintText: "Select category",
//             border: OutlineInputBorder(),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//           ),
//           items: _categoryList.map((category) {
//             return DropdownMenuItem<String>(
//               value: category.itemClassId,
//               child: Text(
//                 category.itemClassName,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList(),
//           onChanged: _categoryList.isEmpty
//               ? null
//               : (value) {
//             setState(() {
//               _selectedItemClassId = value;
//             });
//
//             final selectedCategory = _getSelectedCategory();
//
//             debugPrint(
//               "Selected Category ID: ${selectedCategory?.itemClassId}",
//             );
//             debugPrint(
//               "Selected Category Name: ${selectedCategory?.itemClassName}",
//             );
//           },
//           validator: (value) {
//             if (value == null || value.trim().isEmpty) {
//               return "Category is required.";
//             }
//             return null;
//           },
//         ),
//         if (_categoryError != null) ...[
//           const SizedBox(height: 6),
//           Text(
//             _categoryError!,
//             style: const TextStyle(
//               color: Colors.red,
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required TextInputType keyboardType,
//     required String? Function(String?) validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       textInputAction: TextInputAction.next,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: const OutlineInputBorder(),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//       ),
//       validator: validator,
//     );
//   }
//
//   Widget _buildLocationCard(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     if (_isLoadingLocation) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: Row(
//             children: [
//               SizedBox(
//                 height: 22,
//                 width: 22,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//               SizedBox(width: 12),
//               Text("User location loading..."),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (_locationError != null) {
//       return Card(
//         color: Colors.red.shade50,
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Icon(Icons.error_outline, color: Colors.red.shade700),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   _locationError!,
//                   style: t.bodyMedium?.copyWith(
//                     color: Colors.red.shade800,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (_locationInfo == null || _currentLocation == null) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: Text("Location data has not loaded yet."),
//         ),
//       );
//     }
//
//     final info = _locationInfo!;
//
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: _fullAddressBox(info),
//       ),
//     );
//   }
//
//   Widget _fullAddressBox(_BangladeshLocationInfo info) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.green.shade50,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: Colors.green.shade200),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(
//             Icons.location_on,
//             color: Colors.green.shade700,
//             size: 24,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   "Address",
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   info.fullAddress.trim().isEmpty ? "N/A" : info.fullAddress,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w500,
//                     fontSize: 14,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   "District: ${info.districtName.trim().isEmpty ? "N/A" : info.districtName}",
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 13,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   "Thana: ${info.thanaName.trim().isEmpty ? "N/A" : info.thanaName}",
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 13,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _ItemCategory {
//   final String itemClassId;
//   final String itemClassName;
//
//   const _ItemCategory({
//     required this.itemClassId,
//     required this.itemClassName,
//   });
//
//   factory _ItemCategory.fromJson(Map<String, dynamic> json) {
//     return _ItemCategory(
//       itemClassId: json["ITEM_CLASS_ID"]?.toString() ?? "",
//       itemClassName: json["ITEM_CLASS_NAME"]?.toString() ?? "",
//     );
//   }
// }
//
//
//
//
//
// class _BangladeshLocationInfo {
//   final String fullAddress;
//   final String districtName;
//   final String thanaName;
//
//   const _BangladeshLocationInfo({
//     required this.fullAddress,
//     required this.districtName,
//     required this.thanaName,
//   });
//
//   factory _BangladeshLocationInfo.fromPlacemark(Placemark? p) {
//     if (p == null) {
//       return const _BangladeshLocationInfo(
//         fullAddress: "",
//         districtName: "",
//         thanaName: "",
//       );
//     }
//
//     // Direct placemark data only. No cleaning, no filtering, no custom detection.
//     final name = p.name?.trim() ?? "";
//     final street = p.street?.trim() ?? "";
//     final subLocality = p.subLocality?.trim() ?? "";
//     final locality = p.locality?.trim() ?? "";
//     final subAdministrativeArea = p.subAdministrativeArea?.trim() ?? "";
//     final administrativeArea = p.administrativeArea?.trim() ?? "";
//     final postalCode = p.postalCode?.trim() ?? "";
//     final country = p.country?.trim() ?? "";
//
//     final fullAddress = _joinUniqueNotEmpty([
//       name,
//       street,
//       subLocality,
//       locality,
//       subAdministrativeArea,
//       administrativeArea,
//       postalCode,
//       country,
//     ]);
//
//     return _BangladeshLocationInfo(
//       fullAddress: fullAddress,
//       districtName: locality,
//       thanaName: subLocality,
//     );
//   }
//
//   static String _joinUniqueNotEmpty(List<String?> values) {
//     final seen = <String>{};
//     final result = <String>[];
//
//     for (final value in values) {
//       final text = value?.trim() ?? "";
//
//       if (text.isEmpty) continue;
//
//       final key = text.toLowerCase();
//
//       if (!seen.contains(key)) {
//         seen.add(key);
//         result.add(text);
//       }
//     }
//
//     return result.join(", ");
//   }
// }
//
//
//











import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart' as loc;

import 'package:pran_rfl_erp/app_data/models/qr_user_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/qr_user_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

class OpmC39Screen extends StatelessWidget {
  const OpmC39Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-39-SCREEN";
  static const String routePath = "/OPM-C-39-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<QrUserBloc>(
          create: (context) => QrUserBloc(getService())..add(GetQrUsers()),
        ),
        BlocProvider<VariableStateHandlerCubit<QrUserData>>(
          create: (context) => VariableStateHandlerCubit<QrUserData>(),
        ),
      ],
      child: _OpmC39Body(fromName: fromName),
    );
  }
}

class _OpmC39Body extends StatefulWidget {
  const _OpmC39Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC39Body> createState() => _OpmC39BodyState();
}

class _OpmC39BodyState extends State<_OpmC39Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const String _companyApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/company";

  static const String _categoryApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  static const String _saveApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  late UserInfoModel loggedUser;

  final loc.Location _location = loc.Location();

  final TextEditingController _marketNameController = TextEditingController();
  final TextEditingController _marketSizeController = TextEditingController();
  final TextEditingController _marketShareController = TextEditingController();

  final List<_MarketCompany> _companyList = [];
  final List<_ItemCategory> _categoryList = [];

  bool _isLoadingCompany = false;
  String? _companyError;
  String? _selectedCompId;

  bool _isLoadingCategory = false;
  String? _categoryError;
  String? _selectedItemClassId;

  bool _isLoadingLocation = false;
  String? _locationError;

  bool _isSaving = false;

  loc.LocationData? _currentLocation;
  _BangladeshLocationInfo? _locationInfo;

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getCompanyList();
      _getCategoryList();
      _getCurrentLocation();
    });
  }

  @override
  void dispose() {
    _marketNameController.dispose();
    _marketSizeController.dispose();
    _marketShareController.dispose();
    super.dispose();
  }

  Future<void> _getCompanyList() async {
    setState(() {
      _isLoadingCompany = true;
      _companyError = null;
    });

    try {
      debugPrint("========== OPM-C-39 COMPANY API START ==========");
      debugPrint("Company API URL: $_companyApiUrl");

      final response = await http
          .get(Uri.parse(_companyApiUrl))
          .timeout(const Duration(seconds: 30));

      debugPrint("Company API Status Code: ${response.statusCode}");
      debugPrint("Company API Response Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Company API failed. Status: ${response.statusCode}");
      }

      if (response.body.trim().isEmpty) {
        throw Exception("Company API returned an empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid company API response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Company load failed.",
        );
      }

      final rawList = decoded["company_list"];

      if (rawList is! List) {
        throw Exception("company_list not found in company API response.");
      }

      final companies = rawList
          .where((item) => item is Map)
          .map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        return _MarketCompany.fromJson(map);
      })
          .where(
            (item) =>
        item.compId.trim().isNotEmpty &&
            item.compName.trim().isNotEmpty,
      )
          .toList();

      companies.sort(
            (a, b) => a.compName.toLowerCase().compareTo(
          b.compName.toLowerCase(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _companyList
          ..clear()
          ..addAll(companies);

        if (_companyList.isNotEmpty) {
          final selectedStillExists = _companyList.any(
                (item) => item.compId == _selectedCompId,
          );

          if (_selectedCompId == null || !selectedStillExists) {
            _selectedCompId = _companyList.first.compId;
          }
        } else {
          _selectedCompId = null;
        }

        _isLoadingCompany = false;
      });

      final selectedCompany = _getSelectedCompany();

      debugPrint("Loaded Company Count: ${_companyList.length}");
      debugPrint("Selected Company ID: ${selectedCompany?.compId}");
      debugPrint("Selected Company Name: ${selectedCompany?.compName}");
      debugPrint("========== OPM-C-39 COMPANY API END ==========");
    } catch (e, s) {
      debugPrint("OPM-C-39 company API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingCompany = false;
        _companyError = "Company load failed: $e";
      });
    }
  }

  Future<void> _getCategoryList() async {
    setState(() {
      _isLoadingCategory = true;
      _categoryError = null;
    });

    try {
      debugPrint("========== OPM-C-39 CATEGORY API START ==========");
      debugPrint("Category API URL: $_categoryApiUrl");

      final uri = Uri.parse(_categoryApiUrl);
      final response = await http.get(uri).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("Category API Status Code: ${response.statusCode}");
      debugPrint("Category API Response Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Category API failed. Status: ${response.statusCode}");
      }

      if (response.body.trim().isEmpty) {
        throw Exception("Category API returned an empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid category API response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Category load failed.",
        );
      }

      final rawList = decoded["item_class_list"];

      if (rawList is! List) {
        throw Exception("item_class_list not found in category API response.");
      }

      final categories = rawList
          .where((item) => item is Map)
          .map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        return _ItemCategory.fromJson(map);
      })
          .where(
            (item) =>
        item.itemClassId.trim().isNotEmpty &&
            item.itemClassName.trim().isNotEmpty,
      )
          .toList();

      categories.sort(
            (a, b) => a.itemClassName.toLowerCase().compareTo(
          b.itemClassName.toLowerCase(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _categoryList
          ..clear()
          ..addAll(categories);

        if (_categoryList.isNotEmpty) {
          final selectedStillExists = _categoryList.any(
                (item) => item.itemClassId == _selectedItemClassId,
          );

          if (_selectedItemClassId == null || !selectedStillExists) {
            _selectedItemClassId = _categoryList.first.itemClassId;
          }
        } else {
          _selectedItemClassId = null;
        }

        _isLoadingCategory = false;
      });

      final selectedCategory = _getSelectedCategory();

      debugPrint("Loaded Category Count: ${_categoryList.length}");
      debugPrint("Selected Category ID: ${selectedCategory?.itemClassId}");
      debugPrint("Selected Category Name: ${selectedCategory?.itemClassName}");
      debugPrint("========== OPM-C-39 CATEGORY API END ==========");
    } catch (e, s) {
      debugPrint("OPM-C-39 category API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingCategory = false;
        _categoryError = "Category load failed: $e";
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      debugPrint("========== OPM-C-39 LOCATION START ==========");

      bool serviceEnabled = await _location.serviceEnabled();
      debugPrint("Location service enabled: $serviceEnabled");

      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        debugPrint("Location service request result: $serviceEnabled");

        if (!serviceEnabled) {
          if (!mounted) return;

          setState(() {
            _isLoadingLocation = false;
            _locationError =
            "Location service is disabled. Please enable GPS/location.";
          });
          return;
        }
      }

      loc.PermissionStatus permissionStatus = await _location.hasPermission();
      debugPrint("Location permission status: $permissionStatus");

      if (permissionStatus == loc.PermissionStatus.denied) {
        permissionStatus = await _location.requestPermission();
        debugPrint("Location permission request result: $permissionStatus");
      }

      if (permissionStatus != loc.PermissionStatus.granted &&
          permissionStatus != loc.PermissionStatus.grantedLimited) {
        if (!mounted) return;

        setState(() {
          _isLoadingLocation = false;
          _locationError =
          "Location permission was not allowed. Please allow location permission.";
        });
        return;
      }

      await _location.changeSettings(
        accuracy: loc.LocationAccuracy.high,
        interval: 1000,
        distanceFilter: 0,
      );

      final locationData = await _location.getLocation();

      debugPrint("Latitude: ${locationData.latitude}");
      debugPrint("Longitude: ${locationData.longitude}");

      if (locationData.latitude == null || locationData.longitude == null) {
        if (!mounted) return;

        setState(() {
          _isLoadingLocation = false;
          _locationError = "Latitude/Longitude not found.";
        });
        return;
      }

      await setLocaleIdentifier("en_US");

      final placemarks = await placemarkFromCoordinates(
        locationData.latitude!,
        locationData.longitude!,
      );

      final placemark = placemarks.isNotEmpty ? placemarks.first : null;

      debugPrint("========== PLACEMARK DETAILS START ==========");
      debugPrint("name: ${placemark?.name}");
      debugPrint("street: ${placemark?.street}");
      debugPrint(
        "**************subLocality: ${placemark?.subLocality}***************",
      );
      debugPrint("**************locality: ${placemark?.locality}");
      debugPrint("subAdministrativeArea: ${placemark?.subAdministrativeArea}");
      debugPrint("administrativeArea: ${placemark?.administrativeArea}");
      debugPrint("postalCode: ${placemark?.postalCode}");
      debugPrint("country: ${placemark?.country}");
      debugPrint("========== PLACEMARK DETAILS END ==========");

      final locationInfo = _BangladeshLocationInfo.fromPlacemark(placemark);

      debugPrint("Full Address: ${locationInfo.fullAddress}");
      debugPrint("District Name: ${locationInfo.districtName}");
      debugPrint("Thana Name: ${locationInfo.thanaName}");
      debugPrint("========== OPM-C-39 LOCATION END ==========");

      if (!mounted) return;

      setState(() {
        _currentLocation = locationData;
        _locationInfo = locationInfo;
        _isLoadingLocation = false;
      });
    } catch (e, s) {
      debugPrint("OPM-C-39 location error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingLocation = false;
        _locationError = "Location load failed: $e";
      });
    }
  }

  _MarketCompany? _getSelectedCompany() {
    if (_selectedCompId == null) return null;

    for (final item in _companyList) {
      if (item.compId == _selectedCompId) {
        return item;
      }
    }

    return null;
  }

  _ItemCategory? _getSelectedCategory() {
    if (_selectedItemClassId == null) return null;

    for (final item in _categoryList) {
      if (item.itemClassId == _selectedItemClassId) {
        return item;
      }
    }

    return null;
  }

  Future<Map<String, dynamic>> _postMarketSizeData({
    required String userId,
    required String categoryId,
    required String categoryName,
    required String marketName,
    required String marketSize,
    required String marketShare,
    required String fullAddress,
    required double latitude,
    required double longitude,
    required String compId,
    required String compName,
    required String districtName,
    required String thanaName,
  }) async {
    final body = {
      "userId": userId,
      "categoryId": categoryId,
      "categoryName": categoryName,
      "marketName": marketName,
      "marketSize": marketSize,
      "marketShare": marketShare,
      "fullAddress": fullAddress,
      "latitude": latitude.toString(),
      "longitude": longitude.toString(),
      "compId": compId,
      "compName": compName,
      "districtName": districtName,
      "thanaName": thanaName,
    };

    debugPrint("========== OPM-C-39 SAVE API START ==========");
    debugPrint("POST URL: $_saveApiUrl");
    debugPrint("POST Body: ${jsonEncode(body)}");

    final response = await http
        .post(
      Uri.parse(_saveApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("POST Status Code: ${response.statusCode}");
    debugPrint("POST Response Body: ${response.body}");
    debugPrint("========== OPM-C-39 SAVE API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Server returned an empty response.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid server response format.");
    }

    final apiStatusCode = decoded["status_code"]?.toString();

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Market share save failed.",
      );
    }

    return decoded;
  }

  Future<void> _saveData() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final selectedCompany = _getSelectedCompany();

    if (selectedCompany == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select company."),
        ),
      );
      return;
    }

    final selectedCategory = _getSelectedCategory();

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select category."),
        ),
      );
      return;
    }

    if (_currentLocation == null || _locationInfo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location data has not loaded yet."),
        ),
      );
      return;
    }

    final compId = selectedCompany.compId;
    final compName = selectedCompany.compName;

    final categoryId = selectedCategory.itemClassId;
    final categoryName = selectedCategory.itemClassName;

    final marketName = _marketNameController.text.trim();
    final marketSize = _marketSizeController.text.trim();
    final marketShare = _marketShareController.text.trim();

    final location = _currentLocation!;
    final info = _locationInfo!;

    final latitude = location.latitude;
    final longitude = location.longitude;

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Latitude/Longitude not found."),
        ),
      );
      return;
    }

    debugPrint("========== OPM-C-39 SAVE DATA START ==========");
    debugPrint("User ID: ${loggedUser.userId}");
    debugPrint("Company ID: $compId");
    debugPrint("Company Name: $compName");
    debugPrint("Category ID: $categoryId");
    debugPrint("Category Name: $categoryName");
    debugPrint("Market Name: $marketName");
    debugPrint("Market Size: $marketSize");
    debugPrint("Market Share: $marketShare");
    debugPrint("Full Address: ${info.fullAddress}");
    debugPrint("Latitude: $latitude");
    debugPrint("Longitude: $longitude");
    debugPrint("District Name: ${info.districtName}");
    debugPrint("Thana Name: ${info.thanaName}");
    debugPrint("========== OPM-C-39 SAVE DATA END ==========");

    setState(() {
      _isSaving = true;
    });

    try {
      final result = await _postMarketSizeData(
        userId: loggedUser.userId.toString(),
        categoryId: categoryId,
        categoryName: categoryName,
        marketName: marketName,
        marketSize: marketSize,
        marketShare: marketShare,
        fullAddress: info.fullAddress,
        latitude: latitude,
        longitude: longitude,
        compId: compId,
        compName: compName,
        districtName: info.districtName,
        thanaName: info.thanaName,
      );

      if (!mounted) return;

      final message =
          result["message"]?.toString() ?? "Market share data saved successfully.";
      final savedId = result["id"]?.toString() ?? "";

      _marketNameController.clear();
      _marketSizeController.clear();
      _marketShareController.clear();

      FocusScope.of(context).unfocus();

      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text("Success"),
            content: Text(
              savedId.trim().isEmpty ? message : "$message\n\nID: $savedId",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (e, s) {
      debugPrint("OPM-C-39 save error: $e");
      debugPrint("$s");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Save failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String? _requiredNumberValidator(String? value, String message) {
    final text = value?.trim() ?? "";

    if (text.isEmpty) {
      return message;
    }

    final parsed = num.tryParse(text.replaceAll(",", ""));

    if (parsed == null) {
      return "Please enter a valid number.";
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCompanyDropdown(),
              const SizedBox(height: 12),
              _buildCategoryDropdown(),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _marketNameController,
                label: "Market Name",
                hint: "Enter market name",
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Market name is required.";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _marketSizeController,
                label: "Market Size",
                hint: "Enter market size",
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  return _requiredNumberValidator(
                    value,
                    "Market size is required.",
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _marketShareController,
                label: "Market Share",
                hint: "Enter market share",
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  return _requiredNumberValidator(
                    value,
                    "Market share is required.",
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildLocationCard(context),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_isLoadingCompany ||
                      _isLoadingCategory ||
                      _isLoadingLocation ||
                      _isSaving)
                      ? null
                      : _saveData,
                  icon: _isSaving
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.save),
                  label: Text(_isSaving ? "Saving..." : "Save"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyDropdown() {
    if (_isLoadingCompany) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: "Company",
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text("Company loading..."),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selectedCompId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: "Company",
            hintText: "Select company",
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: _companyList.map((company) {
            return DropdownMenuItem<String>(
              value: company.compId,
              child: Text(
                company.compName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: _companyList.isEmpty
              ? null
              : (value) {
            setState(() {
              _selectedCompId = value;
            });

            final selectedCompany = _getSelectedCompany();

            debugPrint("Selected Company ID: ${selectedCompany?.compId}");
            debugPrint(
              "Selected Company Name: ${selectedCompany?.compName}",
            );
          },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Company is required.";
            }
            return null;
          },
        ),
        if (_companyError != null) ...[
          const SizedBox(height: 6),
          Text(
            _companyError!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    if (_isLoadingCategory) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: "Category",
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text("Category loading..."),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selectedItemClassId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: "Category",
            hintText: "Select category",
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: _categoryList.map((category) {
            return DropdownMenuItem<String>(
              value: category.itemClassId,
              child: Text(
                category.itemClassName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: _categoryList.isEmpty
              ? null
              : (value) {
            setState(() {
              _selectedItemClassId = value;
            });

            final selectedCategory = _getSelectedCategory();

            debugPrint(
              "Selected Category ID: ${selectedCategory?.itemClassId}",
            );
            debugPrint(
              "Selected Category Name: ${selectedCategory?.itemClassName}",
            );
          },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Category is required.";
            }
            return null;
          },
        ),
        if (_categoryError != null) ...[
          const SizedBox(height: 6),
          Text(
            _categoryError!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required TextInputType keyboardType,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildLocationCard(BuildContext context) {
    final t = Theme.of(context).textTheme;

    if (_isLoadingLocation) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text("User location loading..."),
            ],
          ),
        ),
      );
    }

    if (_locationError != null) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade700),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _locationError!,
                  style: t.bodyMedium?.copyWith(
                    color: Colors.red.shade800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_locationInfo == null || _currentLocation == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text("Location data has not loaded yet."),
        ),
      );
    }

    final info = _locationInfo!;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _fullAddressBox(info),
      ),
    );
  }

  Widget _fullAddressBox(_BangladeshLocationInfo info) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on,
            color: Colors.green.shade700,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Address",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  info.fullAddress.trim().isEmpty ? "N/A" : info.fullAddress,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "District: ${info.districtName.trim().isEmpty ? "N/A" : info.districtName}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Thana: ${info.thanaName.trim().isEmpty ? "N/A" : info.thanaName}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketCompany {
  final String compId;
  final String compName;
  final String compAddress;
  final String active;

  const _MarketCompany({
    required this.compId,
    required this.compName,
    required this.compAddress,
    required this.active,
  });

  factory _MarketCompany.fromJson(Map<String, dynamic> json) {
    return _MarketCompany(
      compId: json["COMP_ID"]?.toString() ??
          json["comp_id"]?.toString() ??
          json["compId"]?.toString() ??
          "",
      compName: json["COMP_NAME"]?.toString() ??
          json["comp_name"]?.toString() ??
          json["compName"]?.toString() ??
          "",
      compAddress: json["COMP_ADDRESS"]?.toString() ??
          json["comp_address"]?.toString() ??
          json["compAddress"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }
}

class _ItemCategory {
  final String itemClassId;
  final String itemClassName;

  const _ItemCategory({
    required this.itemClassId,
    required this.itemClassName,
  });

  factory _ItemCategory.fromJson(Map<String, dynamic> json) {
    return _ItemCategory(
      itemClassId: json["ITEM_CLASS_ID"]?.toString() ??
          json["item_class_id"]?.toString() ??
          "",
      itemClassName: json["ITEM_CLASS_NAME"]?.toString() ??
          json["item_class_name"]?.toString() ??
          "",
    );
  }
}

class _BangladeshLocationInfo {
  final String fullAddress;
  final String districtName;
  final String thanaName;

  const _BangladeshLocationInfo({
    required this.fullAddress,
    required this.districtName,
    required this.thanaName,
  });

  factory _BangladeshLocationInfo.fromPlacemark(Placemark? p) {
    if (p == null) {
      return const _BangladeshLocationInfo(
        fullAddress: "",
        districtName: "",
        thanaName: "",
      );
    }

    final name = p.name?.trim() ?? "";
    final street = p.street?.trim() ?? "";
    final subLocality = p.subLocality?.trim() ?? "";
    final locality = p.locality?.trim() ?? "";
    final subAdministrativeArea = p.subAdministrativeArea?.trim() ?? "";
    final administrativeArea = p.administrativeArea?.trim() ?? "";
    final postalCode = p.postalCode?.trim() ?? "";
    final country = p.country?.trim() ?? "";

    final fullAddress = _joinUniqueNotEmpty([
      name,
      street,
      subLocality,
      locality,
      subAdministrativeArea,
      administrativeArea,
      postalCode,
      country,
    ]);

    return _BangladeshLocationInfo(
      fullAddress: fullAddress,
      districtName: locality,
      thanaName: subLocality,
    );
  }

  static String _joinUniqueNotEmpty(List<String?> values) {
    final seen = <String>{};
    final result = <String>[];

    for (final value in values) {
      final text = value?.trim() ?? "";

      if (text.isEmpty) continue;

      final key = text.toLowerCase();

      if (!seen.contains(key)) {
        seen.add(key);
        result.add(text);
      }
    }

    return result.join(", ");
  }
}




