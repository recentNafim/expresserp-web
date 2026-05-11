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
//       final response = await http.get(uri);
//
//       debugPrint("Category API Status Code: ${response.statusCode}");
//       debugPrint("Category API Response Body: ${response.body}");
//
//       if (response.statusCode != 200) {
//         throw Exception("Category API failed. Status: ${response.statusCode}");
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
//         _categoryError = "Category load korte problem hoyeche: $e";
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
//             "Location service off ase. Please phone er GPS/location on korun.";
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
//           "Location permission allow kora hoy nai. Please permission allow korun.";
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
//           _locationError = "Latitude/Longitude pawa jay nai.";
//         });
//         return;
//       }
//
//       final placemarks = await placemarkFromCoordinates(
//         locationData.latitude!,
//         locationData.longitude!,
//       );
//
//       final placemark = placemarks.isNotEmpty ? placemarks.first : null;
//       final locationInfo = _BangladeshLocationInfo.fromPlacemark(placemark);
//
//       debugPrint("Full Address: ${locationInfo.fullAddress}");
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
//         _locationError = "Location load korte problem hoyeche: $e";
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
//   void _saveData() {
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
//           content: Text("Location data ekhono load hoy nai."),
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
//     debugPrint("========== OPM-C-39 SAVE DATA ==========");
//     debugPrint("User ID: ${loggedUser.userId}");
//     debugPrint("Category ID: $categoryId");
//     debugPrint("Category Name: $categoryName");
//     debugPrint("Market Name: $marketName");
//     debugPrint("Market Size: $marketSize");
//     debugPrint("Market Share: $marketShare");
//     debugPrint("Full Address: ${info.fullAddress}");
//     debugPrint("Latitude: ${location.latitude}");
//     debugPrint("Longitude: ${location.longitude}");
//     debugPrint("========== OPM-C-39 SAVE END ==========");
//
//     showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           title: const Text("Success"),
//           content: Text(
//             "Market information saved successfully.\n\n"
//                 "Category: $categoryName\n"
//                 "Category ID: $categoryId\n"
//                 "Market Name: $marketName\n"
//                 "Market Size: $marketSize\n"
//                 "Market Share: $marketShare\n"
//                 "Address: ${info.fullAddress}",
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               Text(
//                 "OPM39 User Location",
//                 style: t.titleLarge?.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//
//               _buildCategoryDropdown(),
//
//               const SizedBox(height: 12),
//
//               _buildTextField(
//                 controller: _marketNameController,
//                 label: "Market Name",
//                 hint: "Enter market name",
//                 keyboardType: TextInputType.text,
//                 validatorText: "Market name required",
//               ),
//
//               const SizedBox(height: 12),
//
//               _buildTextField(
//                 controller: _marketSizeController,
//                 label: "Market Size",
//                 hint: "Enter market size",
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 validatorText: "Market size required",
//               ),
//
//               const SizedBox(height: 12),
//
//               _buildTextField(
//                 controller: _marketShareController,
//                 label: "Market Share",
//                 hint: "Enter market share",
//                 keyboardType: const TextInputType.numberWithOptions(
//                   decimal: true,
//                 ),
//                 validatorText: "Market share required",
//               ),
//
//               const SizedBox(height: 16),
//
//               _buildLocationCard(context),
//
//               const SizedBox(height: 16),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton.icon(
//                   onPressed: (_isLoadingLocation || _isLoadingCategory)
//                       ? null
//                       : _saveData,
//                   icon: const Icon(Icons.save),
//                   label: const Text("Save"),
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
//               return "Category required";
//             }
//             return null;
//           },
//         ),
//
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
//     required String validatorText,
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
//       validator: (value) {
//         if (value == null || value.trim().isEmpty) {
//           return validatorText;
//         }
//         return null;
//       },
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
//           child: Text("Location data ekhono load hoy nai."),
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
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _fullAddressBox(info.fullAddress),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _fullAddressBox(String address) {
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
//                   address.trim().isEmpty ? "N/A" : address,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w500,
//                     fontSize: 14,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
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
//             title,
//             style: const TextStyle(
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             value.trim().isEmpty ? "N/A" : value,
//             style: const TextStyle(
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ],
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
// class _BangladeshLocationInfo {
//   final String fullAddress;
//
//   const _BangladeshLocationInfo({
//     required this.fullAddress,
//   });
//
//   factory _BangladeshLocationInfo.fromPlacemark(Placemark? p) {
//     if (p == null) {
//       return const _BangladeshLocationInfo(
//         fullAddress: "N/A",
//       );
//     }
//
//     final fullAddress = _joinUniqueNotEmpty([
//       p.name,
//       p.street,
//       p.subLocality,
//       p.locality,
//       p.subAdministrativeArea,
//       p.administrativeArea,
//       p.postalCode,
//       p.country,
//     ]);
//
//     return _BangladeshLocationInfo(
//       fullAddress: fullAddress.isEmpty ? "N/A" : fullAddress,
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

  static const String _categoryApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  static const String _saveApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  late UserInfoModel loggedUser;

  final loc.Location _location = loc.Location();

  final TextEditingController _marketNameController = TextEditingController();
  final TextEditingController _marketSizeController = TextEditingController();
  final TextEditingController _marketShareController = TextEditingController();

  final List<_ItemCategory> _categoryList = [];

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

  Future<void> _getCategoryList() async {
    setState(() {
      _isLoadingCategory = true;
      _categoryError = null;
    });

    try {
      debugPrint("========== OPM-C-39 CATEGORY API START ==========");
      debugPrint("Category API URL: $_categoryApiUrl");

      final uri = Uri.parse(_categoryApiUrl);
      final response = await http.get(uri);

      debugPrint("Category API Status Code: ${response.statusCode}");
      debugPrint("Category API Response Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Category API failed. Status: ${response.statusCode}");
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
        _categoryError = "Category load korte problem hoyeche: $e";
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
            "Location service off ase. Please phone er GPS/location on korun.";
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
          "Location permission allow kora hoy nai. Please permission allow korun.";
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
          _locationError = "Latitude/Longitude pawa jay nai.";
        });
        return;
      }

      final placemarks = await placemarkFromCoordinates(
        locationData.latitude!,
        locationData.longitude!,
      );

      final placemark = placemarks.isNotEmpty ? placemarks.first : null;
      final locationInfo = _BangladeshLocationInfo.fromPlacemark(placemark);

      debugPrint("Full Address: ${locationInfo.fullAddress}");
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
        _locationError = "Location load korte problem hoyeche: $e";
      });
    }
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
  }) async {
    final body = {
      "userId": userId,
      "categoryId": categoryId,
      "categoryName": categoryName,
      "marketName": marketName,
      "marketSize": marketSize,
      "marketShare": marketShare,
      "fullAddress": fullAddress,
      "latitude": latitude,
      "longitude": longitude,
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
      throw Exception("Server empty response dise.");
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
            "Market size save failed.",
      );
    }

    return decoded;
  }

  Future<void> _saveData() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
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
          content: Text("Location data ekhono load hoy nai."),
        ),
      );
      return;
    }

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
          content: Text("Latitude/Longitude pawa jay nai."),
        ),
      );
      return;
    }

    debugPrint("========== OPM-C-39 SAVE DATA ==========");
    debugPrint("User ID: ${loggedUser.userId}");
    debugPrint("Category ID: $categoryId");
    debugPrint("Category Name: $categoryName");
    debugPrint("Market Name: $marketName");
    debugPrint("Market Size: $marketSize");
    debugPrint("Market Share: $marketShare");
    debugPrint("Full Address: ${info.fullAddress}");
    debugPrint("Latitude: $latitude");
    debugPrint("Longitude: $longitude");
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
      );

      if (!mounted) return;

      final message =
          result["message"]?.toString() ?? "Market information saved successfully.";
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
              "$message\n\n"
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);

                  // _marketNameController.clear();
                  // _marketSizeController.clear();
                  // _marketShareController.clear();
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Text(
              //   "OPM39 User Location",
              //   style: t.titleLarge?.copyWith(
              //     fontWeight: FontWeight.bold,
              //   ),
              // ),
              //
              // const SizedBox(height: 12),

              _buildCategoryDropdown(),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _marketNameController,
                label: "Market Name",
                hint: "Enter market name",
                keyboardType: TextInputType.text,
                validatorText: "Market name required",
              ),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _marketSizeController,
                label: "Market Size",
                hint: "Enter market size",
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validatorText: "Market size required",
              ),

              const SizedBox(height: 12),

              _buildTextField(
                controller: _marketShareController,
                label: "Market Share",
                hint: "Enter market share",
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validatorText: "Market share required",
              ),

              const SizedBox(height: 16),

              _buildLocationCard(context),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_isLoadingLocation ||
                      _isLoadingCategory ||
                      _isSaving)
                      ? null
                      : () {
                    _saveData();
                  },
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
              return "Category required";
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
    required String validatorText,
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
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return validatorText;
        }
        return null;
      },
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
          child: Text("Location data ekhono load hoy nai."),
        ),
      );
    }

    final info = _locationInfo!;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fullAddressBox(info.fullAddress),
          ],
        ),
      ),
    );
  }

  Widget _fullAddressBox(String address) {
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
                  address.trim().isEmpty ? "N/A" : address,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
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

class _ItemCategory {
  final String itemClassId;
  final String itemClassName;

  const _ItemCategory({
    required this.itemClassId,
    required this.itemClassName,
  });

  factory _ItemCategory.fromJson(Map<String, dynamic> json) {
    return _ItemCategory(
      itemClassId: json["ITEM_CLASS_ID"]?.toString() ?? "",
      itemClassName: json["ITEM_CLASS_NAME"]?.toString() ?? "",
    );
  }
}

class _BangladeshLocationInfo {
  final String fullAddress;

  const _BangladeshLocationInfo({
    required this.fullAddress,
  });

  factory _BangladeshLocationInfo.fromPlacemark(Placemark? p) {
    if (p == null) {
      return const _BangladeshLocationInfo(
        fullAddress: "N/A",
      );
    }

    final fullAddress = _joinUniqueNotEmpty([
      p.name,
      p.street,
      p.subLocality,
      p.locality,
      p.subAdministrativeArea,
      p.administrativeArea,
      p.postalCode,
      p.country,
    ]);

    return _BangladeshLocationInfo(
      fullAddress: fullAddress.isEmpty ? "N/A" : fullAddress,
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