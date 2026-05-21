//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:location/location.dart' as loc;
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
//   static const String _nearbyMarketApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/company";
//
//   static const String _defaultRadiusMeter = "180";
//
//   final List<MarketInfo> _marketList = [];
//
//   MarketInfo? _selectedMarket;
//
//   int _shopId = 1;
//
//   bool _isLoadingMarket = false;
//   String? _marketError;
//   double? _currentLatitude;
//   double? _currentLongitude;
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadNearbyMarketListFromCurrentLocation();
//     });
//   }
//
//   Future<void> _loadNearbyMarketListFromCurrentLocation() async {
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
//       final loc.Location location = loc.Location();
//
//       bool serviceEnabled = await location.serviceEnabled();
//
//       if (!serviceEnabled) {
//         serviceEnabled = await location.requestService();
//
//         if (!serviceEnabled) {
//           throw Exception("Please turn on location service.");
//         }
//       }
//
//       loc.PermissionStatus permissionStatus = await location.hasPermission();
//
//       if (permissionStatus == loc.PermissionStatus.denied) {
//         permissionStatus = await location.requestPermission();
//       }
//
//       if (permissionStatus == loc.PermissionStatus.denied) {
//         throw Exception("Location permission denied.");
//       }
//
//       if (permissionStatus == loc.PermissionStatus.deniedForever) {
//         throw Exception("Location permission permanently denied.");
//       }
//
//       final loc.LocationData locationData = await location.getLocation();
//
//       final double? latitude = locationData.latitude;
//       final double? longitude = locationData.longitude;
//
//       if (latitude == null || longitude == null) {
//         throw Exception("Unable to get current location.");
//       }
//
//       _currentLatitude = latitude;
//       _currentLongitude = longitude;
//
//       debugPrint("CURRENT LATITUDE => $latitude");
//       debugPrint("CURRENT LONGITUDE => $longitude");
//
//       await _getNearbyMarketList(
//         latitude: latitude.toString(),
//         longitude: longitude.toString(),
//         radiusMeter: _defaultRadiusMeter,
//       );
//     } catch (e, s) {
//       debugPrint("MARKET LOCATION/API ERROR => $e");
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
//   Future<void> _getNearbyMarketList({
//     required String latitude,
//     required String longitude,
//     required String radiusMeter,
//   }) async {
//     final Map<String, String> body = {
//       "latitude": latitude,
//       "longitude": longitude,
//       "radiusMeter": radiusMeter,
//     };
//
//     debugPrint("========== NEARBY MARKET PUT API START ==========");
//     debugPrint("PUT URL: $_nearbyMarketApiUrl");
//     debugPrint("PUT Body: ${jsonEncode(body)}");
//
//     final http.Response response = await http
//         .put(
//       Uri.parse(_nearbyMarketApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("Nearby Market Status Code: ${response.statusCode}");
//     debugPrint("Nearby Market Response Body: ${response.body}");
//     debugPrint("========== NEARBY MARKET PUT API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Nearby market API returned empty response.");
//     }
//
//     final dynamic decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid nearby market API response format.");
//     }
//
//     final String apiStatusCode = decoded["status_code"]?.toString() ?? "";
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Nearby market load failed.",
//       );
//     }
//
//     final dynamic rawList = decoded["market_list"];
//
//     final List<MarketInfo> markets = rawList is List
//         ? rawList
//         .where((item) => item is Map)
//         .map((item) {
//       return MarketInfo.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where((item) => item.marketName.trim().isNotEmpty)
//         .toList()
//         : <MarketInfo>[];
//
//     if (!mounted) return;
//
//     setState(() {
//       _marketList
//         ..clear()
//         ..addAll(markets);
//     });
//
//     debugPrint("Loaded Nearby Market Count: ${_marketList.length}");
//   }
//
//   Future<void> _openAddShopDialog() async {
//     final MarketInfo? selectedMarket = _selectedMarket;
//
//     if (selectedMarket == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select market first")),
//       );
//       return;
//     }
//
//     final ShopInfo? result = await showDialog<ShopInfo>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) {
//         return AddShopDialog(
//           shopId: _shopId,
//           selectedMarket: selectedMarket,
//         );
//       },
//     );
//
//     if (result == null || !mounted) return;
//
//     setState(() {
//       selectedMarket.shopList.add(result);
//       _shopId++;
//     });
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
//                             : "Market select korun",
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
//                     onPressed: _isLoadingMarket
//                         ? null
//                         : _loadNearbyMarketListFromCurrentLocation,
//                     icon: _isLoadingMarket
//                         ? const SizedBox(
//                       height: 18,
//                       width: 18,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                         : const Icon(Icons.my_location),
//                   ),
//                 ],
//               ),
//               if (_currentLatitude != null && _currentLongitude != null) ...[
//                 const SizedBox(height: 6),
//                 Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     "Current Location: ${_currentLatitude!.toStringAsFixed(6)}, ${_currentLongitude!.toStringAsFixed(6)}",
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.grey.shade700,
//                     ),
//                   ),
//                 ),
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
//                         Text("Nearby market loading..."),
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
//                           color: Colors.red.shade700,
//                           size: 36,
//                         ),
//                         const SizedBox(height: 8),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             _marketError!,
//                             textAlign: TextAlign.center,
//                             style: TextStyle(color: Colors.red.shade700),
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         OutlinedButton.icon(
//                           onPressed: _loadNearbyMarketListFromCurrentLocation,
//                           icon: const Icon(Icons.refresh),
//                           label: const Text("Retry"),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               else if (_selectedMarket == null)
//                   Expanded(
//                     child: Center(
//                       child: Text(
//                         _marketList.isEmpty
//                             ? "No nearby market found within $_defaultRadiusMeter meter."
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
//                         ElevatedButton.icon(
//                           style: ElevatedButton.styleFrom(
//                             foregroundColor: Colors.green,
//                           ),
//                           onPressed: _openAddShopDialog,
//                           icon: const Icon(Icons.add),
//                           label: const Text("Add Shop"),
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
//                                     Text("Owner: ${shop.ownerName}"),
//                                     Text("Contact: ${shop.contactNumber}"),
//                                     Text("Address: ${shop.address}"),
//                                   ],
//                                 ),
//                               ),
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
// class AddShopDialog extends StatefulWidget {
//   const AddShopDialog({
//     super.key,
//     required this.shopId,
//     required this.selectedMarket,
//   });
//
//   final int shopId;
//   final MarketInfo selectedMarket;
//
//   @override
//   State<AddShopDialog> createState() => _AddShopDialogState();
// }
//
// class _AddShopDialogState extends State<AddShopDialog> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   late final TextEditingController _shopNameController;
//   late final TextEditingController _ownerNameController;
//   late final TextEditingController _contactNumberController;
//   late final TextEditingController _addressController;
//
//   @override
//   void initState() {
//     super.initState();
//     _shopNameController = TextEditingController();
//     _ownerNameController = TextEditingController();
//     _contactNumberController = TextEditingController();
//     _addressController = TextEditingController();
//   }
//
//   @override
//   void dispose() {
//     _shopNameController.dispose();
//     _ownerNameController.dispose();
//     _contactNumberController.dispose();
//     _addressController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: Text("Add Shop - ${widget.selectedMarket.marketName}"),
//       content: Form(
//         key: _formKey,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextFormField(
//                 controller: _shopNameController,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Shop Name",
//                   hintText: "Example: Rafi Store",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: _ownerNameController,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Owner Name",
//                   hintText: "Example: Md. Rafi",
//                 ),
//                 validator: _requiredValidator,
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: _contactNumberController,
//                 keyboardType: TextInputType.phone,
//                 textInputAction: TextInputAction.next,
//                 decoration: _inputDecoration(
//                   label: "Contact Number",
//                   hintText: "Example: 017XXXXXXXX",
//                 ),
//                 validator: (value) {
//                   final String text = value?.trim() ?? "";
//
//                   if (text.isEmpty) {
//                     return "This field is required";
//                   }
//
//                   if (text.length < 8) {
//                     return "Enter valid contact number";
//                   }
//
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 10),
//               TextFormField(
//                 controller: _addressController,
//                 maxLines: 3,
//                 textInputAction: TextInputAction.done,
//                 decoration: _inputDecoration(
//                   label: "Address",
//                   hintText: "Enter shop address",
//                 ),
//                 validator: _requiredValidator,
//               ),
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () {
//             FocusScope.of(context).unfocus();
//             Navigator.pop(context);
//           },
//           child: const Text(
//             "Cancel",
//             style: TextStyle(color: Colors.green),
//           ),
//         ),
//         ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             foregroundColor: Colors.green,
//           ),
//           onPressed: () {
//             if (!(_formKey.currentState?.validate() ?? false)) return;
//
//             FocusScope.of(context).unfocus();
//
//             final ShopInfo shop = ShopInfo(
//               id: widget.shopId,
//               marketId: widget.selectedMarket.id,
//               shopName: _shopNameController.text.trim(),
//               ownerName: _ownerNameController.text.trim(),
//               contactNumber: _contactNumberController.text.trim(),
//               address: _addressController.text.trim(),
//             );
//
//             Navigator.pop(context, shop);
//           },
//           child: const Text("Save"),
//         ),
//       ],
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
//                   if (market.distanceMeter.trim().isNotEmpty)
//                     Text("Distance: ${market.distanceMeter} meter"),
//                   if (market.district.trim().isNotEmpty)
//                     Text("District: ${market.district}"),
//                   if (market.thana.trim().isNotEmpty)
//                     Text("Thana: ${market.thana}"),
//                   if (market.fullAddress.trim().isNotEmpty)
//                     Text("Address: ${market.fullAddress}"),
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
//     required this.latitude,
//     required this.longitude,
//     required this.district,
//     required this.thana,
//     required this.distanceMeter,
//     List<ShopInfo>? shopList,
//   }) : shopList = shopList ?? <ShopInfo>[];
//
//   final int id;
//   final String marketName;
//   final String fullAddress;
//   final String latitude;
//   final String longitude;
//   final String district;
//   final String thana;
//   final String distanceMeter;
//   final List<ShopInfo> shopList;
//
//   String get marketTitle {
//     final List<String> parts = [];
//
//     if (marketName.trim().isNotEmpty) {
//       parts.add(marketName.trim());
//     }
//
//     if (distanceMeter.trim().isNotEmpty) {
//       parts.add("${distanceMeter.trim()}m");
//     }
//
//     final String areaText = [thana, district]
//         .where((item) => item.trim().isNotEmpty)
//         .map((item) => item.trim())
//         .join(", ");
//
//     if (areaText.isNotEmpty) {
//       parts.add(areaText);
//     }
//
//     return parts.join(" - ");
//   }
//
//   factory MarketInfo.fromJson(Map<String, dynamic> json) {
//     return MarketInfo(
//       id: int.tryParse(json["id"]?.toString() ?? "") ?? 0,
//       marketName: json["marketName"]?.toString() ?? "",
//       fullAddress: json["fullAddress"]?.toString() ?? "",
//       latitude: json["latitude"]?.toString() ?? "",
//       longitude: json["longitude"]?.toString() ?? "",
//       district: json["districtName"]?.toString() ?? "",
//       thana: json["thanaName"]?.toString() ?? "",
//       distanceMeter: json["distanceMeter"]?.toString() ?? "",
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
// }





import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart' as loc;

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
  static const String _nearbyMarketApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/company";

  static const String _shopApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/shop";

  static const String _defaultRadiusMeter = "180";

  final List<MarketInfo> _marketList = [];

  MarketInfo? _selectedMarket;

  bool _isLoadingMarket = false;
  bool _isLoadingShop = false;
  bool _isAddingShop = false;

  String? _marketError;
  String? _shopError;

  double? _currentLatitude;
  double? _currentLongitude;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadNearbyMarketListFromCurrentLocation();
    });
  }

  Future<void> _loadNearbyMarketListFromCurrentLocation() async {
    if (_isLoadingMarket) return;

    setState(() {
      _isLoadingMarket = true;
      _marketError = null;
      _shopError = null;
      _selectedMarket = null;
      _marketList.clear();
    });

    try {
      final loc.Location location = loc.Location();

      bool serviceEnabled = await location.serviceEnabled();

      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();

        if (!serviceEnabled) {
          throw Exception("Please turn on location service.");
        }
      }

      loc.PermissionStatus permissionStatus = await location.hasPermission();

      if (permissionStatus == loc.PermissionStatus.denied) {
        permissionStatus = await location.requestPermission();
      }

      if (permissionStatus == loc.PermissionStatus.denied) {
        throw Exception("Location permission denied.");
      }

      if (permissionStatus == loc.PermissionStatus.deniedForever) {
        throw Exception("Location permission permanently denied.");
      }

      final loc.LocationData locationData = await location.getLocation();

      final double? latitude = locationData.latitude;
      final double? longitude = locationData.longitude;

      if (latitude == null || longitude == null) {
        throw Exception("Unable to get current location.");
      }

      _currentLatitude = latitude;
      _currentLongitude = longitude;

      debugPrint("CURRENT LATITUDE => $latitude");
      debugPrint("CURRENT LONGITUDE => $longitude");

      await _getNearbyMarketList(
        latitude: latitude.toString(),
        longitude: longitude.toString(),
        radiusMeter: _defaultRadiusMeter,
      );
    } catch (e, s) {
      debugPrint("MARKET LOCATION/API ERROR => $e");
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

  Future<void> _getNearbyMarketList({
    required String latitude,
    required String longitude,
    required String radiusMeter,
  }) async {
    final Map<String, String> body = {
      "latitude": latitude,
      "longitude": longitude,
      "radiusMeter": radiusMeter,
    };

    debugPrint("========== NEARBY MARKET PUT API START ==========");
    debugPrint("PUT URL: $_nearbyMarketApiUrl");
    debugPrint("PUT Body: ${jsonEncode(body)}");

    final http.Response response = await http
        .put(
      Uri.parse(_nearbyMarketApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("Nearby Market Status Code: ${response.statusCode}");
    debugPrint("Nearby Market Response Body: ${response.body}");
    debugPrint("========== NEARBY MARKET PUT API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Nearby market API returned empty response.");
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid nearby market API response format.");
    }

    final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Nearby market load failed.",
      );
    }

    final dynamic rawList = decoded["market_list"];

    final List<MarketInfo> markets = rawList is List
        ? rawList
        .where((item) => item is Map)
        .map((item) {
      return MarketInfo.fromJson(
        Map<String, dynamic>.from(item as Map),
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

    debugPrint("Loaded Nearby Market Count: ${_marketList.length}");
  }

  Future<void> _loadShopListByMarket(MarketInfo market) async {
    if (_isLoadingShop) return;

    setState(() {
      _isLoadingShop = true;
      _shopError = null;
      market.shopList.clear();
    });

    try {
      final Uri uri = Uri.parse(_shopApiUrl).replace(
        queryParameters: {
          "p_market_id": market.id.toString(),
        },
      );

      debugPrint("========== SHOP LIST GET API START ==========");
      debugPrint("GET URL: $uri");

      final http.Response response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Shop List Status Code: ${response.statusCode}");
      debugPrint("Shop List Response Body: ${response.body}");
      debugPrint("========== SHOP LIST GET API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Shop list API returned empty response.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid shop list API response format.");
      }

      final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Shop list load failed.",
        );
      }

      final dynamic rawList =
          decoded["shop_list"] ?? decoded["shopList"] ?? decoded["data"];

      final List<ShopInfo> shops = rawList is List
          ? rawList
          .where((item) => item is Map)
          .map((item) {
        return ShopInfo.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      })
          .where((item) => item.shopName.trim().isNotEmpty)
          .toList()
          : <ShopInfo>[];

      if (!mounted) return;

      setState(() {
        market.shopList
          ..clear()
          ..addAll(shops);
      });

      debugPrint("Loaded Shop Count: ${market.shopList.length}");
    } catch (e, s) {
      debugPrint("SHOP LIST API ERROR => $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _shopError = e.toString();
      });

      _showSnackBar("Shop list load failed: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingShop = false;
        });
      }
    }
  }

  Future<void> _openAddShopDialog() async {
    final MarketInfo? selectedMarket = _selectedMarket;

    if (selectedMarket == null) {
      _showSnackBar("Please select market first");
      return;
    }

    final AddShopInput? result = await showDialog<AddShopInput>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AddShopDialog(
          selectedMarket: selectedMarket,
        );
      },
    );

    if (result == null || !mounted) return;

    await _addShopToServer(
      selectedMarket: selectedMarket,
      input: result,
    );
  }

  Future<void> _addShopToServer({
    required MarketInfo selectedMarket,
    required AddShopInput input,
  }) async {
    if (_isAddingShop) return;

    setState(() {
      _isAddingShop = true;
    });

    try {
      final Map<String, dynamic> body = {
        "marketId": selectedMarket.id,
        "marketName": selectedMarket.marketName,
        "marketFullAddress": selectedMarket.fullAddress,
        "marketDistrictName": selectedMarket.district,
        "marketThanaName": selectedMarket.thana,
        "shopName": input.shopName,
        "ownerName": input.ownerName,
        "contactNumber": input.contactNumber,
        "address": input.address,
        "latitude": double.tryParse(selectedMarket.latitude) ?? _currentLatitude,
        "longitude":
        double.tryParse(selectedMarket.longitude) ?? _currentLongitude,

        // logged user id thakle ekhane boshao
        // Example: loggedUser.userId.toString()
        "createdBy": "",
      };

      debugPrint("========== ADD SHOP PUT API START ==========");
      debugPrint("PUT URL: $_shopApiUrl");
      debugPrint("PUT Body: ${jsonEncode(body)}");

      final http.Response response = await http
          .put(
        Uri.parse(_shopApiUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Add Shop Status Code: ${response.statusCode}");
      debugPrint("Add Shop Response Body: ${response.body}");
      debugPrint("========== ADD SHOP PUT API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Add shop API returned empty response.");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid add shop API response format.");
      }

      final String apiStatusCode = decoded["status_code"]?.toString() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Shop add failed.",
        );
      }

      final String successMessage =
          decoded["message"]?.toString() ?? "Shop added successfully.";

      _showSnackBar(successMessage);

      await _loadShopListByMarket(selectedMarket);
    } catch (e, s) {
      debugPrint("ADD SHOP API ERROR => $e");
      debugPrint("$s");

      if (!mounted) return;

      _showSnackBar("Shop add failed: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isAddingShop = false;
        });
      }
    }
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
      appBar: CommonAppBar(appBartitle: widget.fromName),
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
                          : (value) async {
                        setState(() {
                          _selectedMarket = value;
                          _shopError = null;
                        });

                        if (value != null) {
                          await _loadShopListByMarket(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: "Reload Market List",
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _isLoadingMarket
                        ? null
                        : _loadNearbyMarketListFromCurrentLocation,
                    icon: _isLoadingMarket
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.my_location),
                  ),
                ],
              ),
              if (_currentLatitude != null && _currentLongitude != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Current Location: ${_currentLatitude!.toStringAsFixed(6)}, ${_currentLongitude!.toStringAsFixed(6)}",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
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
                        Text("Nearby market loading..."),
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
                            ? "No nearby market found within $_defaultRadiusMeter meter."
                            : "Please select market.",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  )
                else ...[
                    // _MarketDetailsCard(market: _selectedMarket!),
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
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.green,
                          ),
                          onPressed:
                          (_isLoadingShop || _isAddingShop) ? null : _openAddShopDialog,
                          icon: _isAddingShop
                              ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                              : const Icon(Icons.add),
                          label: Text(_isAddingShop ? "Saving..." : "Add Shop"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isLoadingShop)
                      const Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(strokeWidth: 2),
                              SizedBox(height: 12),
                              Text("Shop list loading..."),
                            ],
                          ),
                        ),
                      )
                    else if (_shopError != null)
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade700,
                                size: 36,
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  _shopError!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.red.shade700),
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () {
                                  final MarketInfo? market = _selectedMarket;
                                  if (market != null) {
                                    _loadShopListByMarket(market);
                                  }
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text("Retry"),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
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
                                    ],
                                  ),
                                ),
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

class AddShopDialog extends StatefulWidget {
  const AddShopDialog({
    super.key,
    required this.selectedMarket,
  });

  final MarketInfo selectedMarket;

  @override
  State<AddShopDialog> createState() => _AddShopDialogState();
}

class _AddShopDialogState extends State<AddShopDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _shopNameController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _contactNumberController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _shopNameController = TextEditingController();
    _ownerNameController = TextEditingController();
    _contactNumberController = TextEditingController();
    _addressController = TextEditingController();
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Add Shop - ${widget.selectedMarket.marketName}"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _shopNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Shop Name",
                  hintText: "Example: Rafi Store",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _ownerNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Owner Name",
                  hintText: "Example: Md. Rafi",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _contactNumberController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Contact Number",
                  hintText: "Example: 017XXXXXXXX",
                ),
                validator: (value) {
                  final String text = value?.trim() ?? "";

                  if (text.isEmpty) {
                    return "This field is required";
                  }

                  if (text.length < 8) {
                    return "Enter valid contact number";
                  }

                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration(
                  label: "Address",
                  hintText: "Enter shop address",
                ),
                validator: _requiredValidator,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.green),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.green,
          ),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;

            FocusScope.of(context).unfocus();

            final AddShopInput input = AddShopInput(
              shopName: _shopNameController.text.trim(),
              ownerName: _ownerNameController.text.trim(),
              contactNumber: _contactNumberController.text.trim(),
              address: _addressController.text.trim(),
            );

            Navigator.pop(context, input);
          },
          child: const Text("Save"),
        ),
      ],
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
                  const SizedBox(height: 4),
                  if (market.distanceMeter.trim().isNotEmpty)
                    Text("Distance: ${market.distanceMeter} meter"),
                  if (market.district.trim().isNotEmpty)
                    Text("District: ${market.district}"),
                  if (market.thana.trim().isNotEmpty)
                    Text("Thana: ${market.thana}"),
                  if (market.fullAddress.trim().isNotEmpty)
                    Text("Address: ${market.fullAddress}"),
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
    required this.latitude,
    required this.longitude,
    required this.district,
    required this.thana,
    required this.distanceMeter,
    List<ShopInfo>? shopList,
  }) : shopList = shopList ?? <ShopInfo>[];

  final int id;
  final String marketName;
  final String fullAddress;
  final String latitude;
  final String longitude;
  final String district;
  final String thana;
  final String distanceMeter;
  final List<ShopInfo> shopList;

  String get marketTitle {
    final List<String> parts = [];

    if (marketName.trim().isNotEmpty) {
      parts.add(marketName.trim());
    }

    if (distanceMeter.trim().isNotEmpty) {
      parts.add("${distanceMeter.trim()}m");
    }

    final String areaText = [thana, district]
        .where((item) => item.trim().isNotEmpty)
        .map((item) => item.trim())
        .join(", ");

    if (areaText.isNotEmpty) {
      parts.add(areaText);
    }

    return parts.join(" - ");
  }

  factory MarketInfo.fromJson(Map<String, dynamic> json) {
    return MarketInfo(
      id: int.tryParse(json["id"]?.toString() ?? "") ?? 0,
      marketName: json["marketName"]?.toString() ?? "",
      fullAddress: json["fullAddress"]?.toString() ?? "",
      latitude: json["latitude"]?.toString() ?? "",
      longitude: json["longitude"]?.toString() ?? "",
      district: json["districtName"]?.toString() ?? "",
      thana: json["thanaName"]?.toString() ?? "",
      distanceMeter: json["distanceMeter"]?.toString() ?? "",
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

  factory ShopInfo.fromJson(Map<String, dynamic> json) {
    return ShopInfo(
      id: int.tryParse(
        json["id"]?.toString() ??
            json["shopId"]?.toString() ??
            json["SHOP_ID"]?.toString() ??
            "",
      ) ??
          0,
      marketId: int.tryParse(
        json["marketId"]?.toString() ??
            json["MARKET_ID"]?.toString() ??
            "",
      ) ??
          0,
      shopName: json["shopName"]?.toString() ??
          json["SHOP_NAME"]?.toString() ??
          "",
      ownerName: json["ownerName"]?.toString() ??
          json["OWNER_NAME"]?.toString() ??
          "",
      contactNumber: json["contactNumber"]?.toString() ??
          json["CONTACT_NUMBER"]?.toString() ??
          "",
      address: json["address"]?.toString() ??
          json["shopAddress"]?.toString() ??
          json["SHOP_ADDRESS"]?.toString() ??
          "",
    );
  }
}

class AddShopInput {
  const AddShopInput({
    required this.shopName,
    required this.ownerName,
    required this.contactNumber,
    required this.address,
  });

  final String shopName;
  final String ownerName;
  final String contactNumber;
  final String address;
}
