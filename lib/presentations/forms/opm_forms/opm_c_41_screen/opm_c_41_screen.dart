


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
  final List<MarketInfo> _marketList = [];

  MarketInfo? _selectedMarket;

  int _marketId = 1;
  int _shopId = 1;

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
                        hintText: "Market select korun",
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
                      onChanged: (value) {
                        setState(() {
                          _selectedMarket = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: "Add Market",
                    style: IconButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _openAddMarketDialog,
                    icon: const Icon(Icons.add_business),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_selectedMarket == null)
                Expanded(
                  child: Center(
                    child: Text(
                      _marketList.isEmpty
                          ? "No market available."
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
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.green,
                      ),
                      onPressed: _openAddShopDialog,
                      icon: const Icon(Icons.add),
                      label: const Text("Add Shop"),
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
                      final shop = selectedShopList[index];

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
                                Text("Owner: ${shop.ownerName}"),
                                Text("Contact: ${shop.contactNumber}"),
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

  Future<void> _openAddMarketDialog() async {
    final MarketInfo? result = await showDialog<MarketInfo>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AddMarketDialog(
          marketId: _marketId,
        );
      },
    );

    if (result == null || !mounted) return;

    setState(() {
      _marketList.add(result);
      _selectedMarket = result;
      _marketId++;
    });
  }

  Future<void> _openAddShopDialog() async {
    final MarketInfo? selectedMarket = _selectedMarket;

    if (selectedMarket == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select market first")),
      );
      return;
    }

    final ShopInfo? result = await showDialog<ShopInfo>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AddShopDialog(
          shopId: _shopId,
          selectedMarket: selectedMarket,
        );
      },
    );

    if (result == null || !mounted) return;

    setState(() {
      selectedMarket.shopList.add(result);
      _shopId++;
    });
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

class AddMarketDialog extends StatefulWidget {
  const AddMarketDialog({
    super.key,
    required this.marketId,
  });

  final int marketId;

  @override
  State<AddMarketDialog> createState() => _AddMarketDialogState();
}

class _AddMarketDialogState extends State<AddMarketDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _marketNameController;
  late final TextEditingController _districtController;
  late final TextEditingController _thanaController;
  late final TextEditingController _stateController;
  late final TextEditingController _countryController;
  late final TextEditingController _areaController;

  bool _isLocationLoading = false;

  @override
  void initState() {
    super.initState();

    _marketNameController = TextEditingController();
    _districtController = TextEditingController();
    _thanaController = TextEditingController();
    _stateController = TextEditingController();
    _countryController = TextEditingController();
    _areaController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getLocationAddress();
    });
  }

  @override
  void dispose() {
    _marketNameController.dispose();
    _districtController.dispose();
    _thanaController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _getLocationAddress() async {
    if (!mounted) return;

    setState(() {
      _isLocationLoading = true;
    });

    try {
      final loc.Location location = loc.Location();

      bool serviceEnabled = await location.serviceEnabled();

      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();

        if (!serviceEnabled) {
          _showSnackBar("Please turn on location service");
          return;
        }
      }

      loc.PermissionStatus permissionStatus = await location.hasPermission();

      if (permissionStatus == loc.PermissionStatus.denied) {
        permissionStatus = await location.requestPermission();

        if (permissionStatus != loc.PermissionStatus.granted) {
          _showSnackBar("Location permission denied");
          return;
        }
      }

      if (permissionStatus == loc.PermissionStatus.deniedForever) {
        _showSnackBar("Location permission permanently denied");
        return;
      }

      final loc.LocationData locationData = await location.getLocation();

      final double? latitude = locationData.latitude;
      final double? longitude = locationData.longitude;

      if (latitude == null || longitude == null) {
        _showSnackBar("Unable to get current location");
        return;
      }

      final EnglishAddressModel englishAddress =
      await _getEnglishAddressFromNominatim(
        latitude: latitude,
        longitude: longitude,
      );

      if (!mounted) return;

      _districtController.text = englishAddress.district;
      _thanaController.text = englishAddress.thana;
      _stateController.text = englishAddress.state;
      _countryController.text = englishAddress.country;

      debugPrint("LOCATION LAT => $latitude");
      debugPrint("LOCATION LNG => $longitude");
      debugPrint("LOCATION DISTRICT => ${englishAddress.district}");
      debugPrint("LOCATION THANA => ${englishAddress.thana}");
      debugPrint("LOCATION STATE => ${englishAddress.state}");
      debugPrint("LOCATION COUNTRY => ${englishAddress.country}");
    } catch (e) {
      debugPrint("LOCATION ERROR => $e");
      _showSnackBar("Failed to get location address");
    } finally {
      if (mounted) {
        setState(() {
          _isLocationLoading = false;
        });
      }
    }
  }

  Future<EnglishAddressModel> _getEnglishAddressFromNominatim({
    required double latitude,
    required double longitude,
  }) async {
    final Uri uri = Uri.https(
      "nominatim.openstreetmap.org",
      "/reverse",
      {
        "format": "jsonv2",
        "lat": latitude.toString(),
        "lon": longitude.toString(),
        "addressdetails": "1",
        "accept-language": "en",
      },
    );

    final http.Response response = await http.get(
      uri,
      headers: {
        "Accept": "application/json",
        "Accept-Language": "en",
        "User-Agent": "pran_rfl_erp_flutter_app/1.0",
      },
    ).timeout(
      const Duration(seconds: 15),
    );

    debugPrint("NOMINATIM STATUS => ${response.statusCode}");
    debugPrint("NOMINATIM BODY => ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Reverse geocoding failed: ${response.statusCode}");
    }

    final Map<String, dynamic> jsonData =
    jsonDecode(response.body) as Map<String, dynamic>;

    debugPrint("LOCATION FULL JSON => $jsonData");

    final Map<String, dynamic> addressMap =
        (jsonData["address"] as Map<String, dynamic>?) ?? {};





    final String district = _cleanLocationText(
      _firstNotEmpty([
        addressMap["state_district"]?.toString(), // Dhaka District
        addressMap["county"]?.toString(),
        addressMap["city"]?.toString(),
      ]),
    );

    final String thana = _cleanLocationText(
      _firstNotEmpty([
        addressMap["borough"]?.toString(), // Badda
        addressMap["city_district"]?.toString(),
        addressMap["suburb"]?.toString(),
        addressMap["town"]?.toString(),
        addressMap["municipality"]?.toString(),
        addressMap["city"]?.toString(),
      ]),
    );

    final String state = _cleanLocationText(
      _firstNotEmpty([
        addressMap["state"]?.toString(), // Dhaka Division
      ]),
    );

    final String country = _cleanLocationText(
      _firstNotEmpty([
        addressMap["country"]?.toString(), // Bangladesh
      ]),
    );




    return EnglishAddressModel(
      district: district,
      thana: thana,
      state: state,
      country: country,
    );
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

  String _cleanLocationText(String value) {
    return value
        .replaceAll(" District", "")
        .replaceAll(" district", "")
        .replaceAll(" Division", "")
        .replaceAll(" division", "")
        .replaceAll(" Metropolitan", "")
        .replaceAll(" metropolitan", "")
        .replaceAll(" Subdistrict", "")
        .replaceAll(" subdistrict", "")
        .replaceAll(" Upazila", "")
        .replaceAll(" upazila", "")
        .replaceAll(" Thana", "")
        .replaceAll(" thana", "")
        .trim();
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Market"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isLocationLoading) ...[
                const Row(
                  children: [
                    SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text("Getting location address..."),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _marketNameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: "Market Name",
                  hintText: "Example: Karwan Bazar",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _districtController,
                readOnly: true,
                decoration: _inputDecoration(
                  label: "District",
                  hintText: "Auto from location",
                  suffixIcon: IconButton(
                    tooltip: "Refresh Location",
                    onPressed: _isLocationLoading ? null : _getLocationAddress,
                    icon: const Icon(Icons.my_location),
                  ),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _thanaController,
                readOnly: true,
                decoration: _inputDecoration(
                  label: "Thana",
                  hintText: "Auto from location",
                  suffixIcon: IconButton(
                    tooltip: "Refresh Location",
                    onPressed: _isLocationLoading ? null : _getLocationAddress,
                    icon: const Icon(Icons.refresh),
                  ),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _stateController,
                readOnly: true,
                decoration: _inputDecoration(
                  label: "State",
                  hintText: "Auto from location",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _countryController,
                readOnly: true,
                decoration: _inputDecoration(
                  label: "Country",
                  hintText: "Auto from location",
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _areaController,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration(
                  label: "Area",
                  hintText: "Example: Badda",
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
          onPressed: _isLocationLoading
              ? null
              : () {
            if (!(_formKey.currentState?.validate() ?? false)) return;

            FocusScope.of(context).unfocus();

            final MarketInfo market = MarketInfo(
              id: widget.marketId,
              marketName: _marketNameController.text.trim(),
              district: _districtController.text.trim(),
              thana: _thanaController.text.trim(),
              state: _stateController.text.trim(),
              country: _countryController.text.trim(),
              area: _areaController.text.trim(),
            );

            Navigator.pop(context, market);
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
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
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

class AddShopDialog extends StatefulWidget {
  const AddShopDialog({
    super.key,
    required this.shopId,
    required this.selectedMarket,
  });

  final int shopId;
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

            final ShopInfo shop = ShopInfo(
              id: widget.shopId,
              marketId: widget.selectedMarket.id,
              shopName: _shopNameController.text.trim(),
              ownerName: _ownerNameController.text.trim(),
              contactNumber: _contactNumberController.text.trim(),
              address: _addressController.text.trim(),
            );

            Navigator.pop(context, shop);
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
                  Text("District: ${market.district}"),
                  Text("Thana: ${market.thana}"),
                  Text("State: ${market.state}"),
                  Text("Country: ${market.country}"),
                  Text("Area: ${market.area}"),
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
    required this.district,
    required this.thana,
    required this.state,
    required this.country,
    required this.area,
    List<ShopInfo>? shopList,
  }) : shopList = shopList ?? <ShopInfo>[];

  final int id;
  final String marketName;
  final String district;
  final String thana;
  final String state;
  final String country;
  final String area;
  final List<ShopInfo> shopList;

  String get marketTitle => "$marketName - $area, $thana, $district";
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
}

class EnglishAddressModel {
  const EnglishAddressModel({
    required this.district,
    required this.thana,
    required this.state,
    required this.country,
  });

  final String district;
  final String thana;
  final String state;
  final String country;
}