
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../app_data/models/depot_model.dart';
import '../../../../common_widgets/common_app_bar_widget.dart';
import 'models/dman_model.dart';
import 'models/driver_model.dart';
import 'models/shipping_aid_model.dart';
import 'models/vehicle_model.dart';
import 'widgets/searchable_bottom_sheet_field.dart';

class OmC12Screen extends StatelessWidget {
  const OmC12Screen({super.key, required this.fromName});

  static const String routeName = "OM-C-12-SCREEN";
  static const String routePath = "/OM-C-12-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return OmC12TripFormBody(fromName: fromName);
  }
}

class OmC12TripFormBody extends StatefulWidget {
  const OmC12TripFormBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<OmC12TripFormBody> createState() => _OmC12TripFormBodyState();
}

class _OmC12TripFormBodyState extends State<OmC12TripFormBody> {
  // ORG (Depot List from API)
  List<DepotModel> _depotList = [];
  DepotModel? _selectedOrg;
  bool _isLoadingDepot = false;
  String? _depotError;

  // ✅ D MAN
  List<DManModel> _dManList = [];
  DManModel? _selectedDMan;
  bool _isLoadingDMan = false;
  String? _dManError;

  // ✅ DRIVER (From API)
  List<DriverModel> _driverList = [];
  DriverModel? _selectedDriver;
  bool _isLoadingDriver = false;
  String? _driverError;

  // ✅ SHIPPING AID (From API)  ❗ FIX: Datum list use হবে
  List<Datum> _shippingAidList = [];
  Datum? _selectedShippingAid;
  bool _isLoadingShippingAid = false;
  String? _shippingAidError;

  // ✅ GP/TRIP TYPE (Static list)
  final List<String> _gpTripTypeList = const [
    "Party GP",
    "Depot GP",
    "Import GP",
    "Return GP",
    "Third Party GP",
    "SCM GP",
    "Empty GP",
    "Inter Com. GP",
  ];

  String? _selectedGpTripType;

  bool _thirdEyeEnabled = true;

  // ✅ VEHICLE
  List<VehicleModel> _vehicleList = [];
  VehicleModel? _selectedVehicle;
  bool _isLoadingVehicle = false;
  String? _vehicleError;

  @override
  void initState() {
    super.initState();
    _fetchDepotList();

    // ✅ ShippingAid Org-dependent না হলে initState এ call দিলেই হবে
    _fetchShippingAidListFromApi();
  }

  dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) throw const FormatException("Empty response");

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('<!doctype') ||
        lower.startsWith('<html') ||
        lower.contains('<html')) {
      throw const FormatException("Server returned HTML instead of JSON");
    }

    try {
      return jsonDecode(trimmed);
    } catch (_) {}

    final startArr = trimmed.indexOf('[');
    final endArr = trimmed.lastIndexOf(']');
    if (startArr != -1 && endArr != -1 && endArr > startArr) {
      final arrText = trimmed.substring(startArr, endArr + 1);
      return jsonDecode(arrText);
    }

    throw FormatException(
      "Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}",
    );
  }

  Future<void> _fetchDepotList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
    });

    try {
      final res = await http.get(
        Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List'),
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("Depot API failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final items = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
        if (items is List) rawList = items;
      }

      if (rawList.isEmpty) {
        throw const FormatException("Depot list not found in response");
      }

      final depots = rawList
          .whereType<Map>()
          .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
          .where((d) => d.organizationName.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.organizationName.compareTo(b.organizationName));

      if (!mounted) return;
      setState(() {
        _depotList = depots;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _depotList = [];
        _depotError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingDepot = false);
    }
  }

  // ✅ VEHICLE LIST by org code
  Future<void> _fetchVehicleListByOrgCode(String orgCode) async {
    if (!mounted) return;

    setState(() {
      _isLoadingVehicle = true;
      _vehicleError = null;
      _vehicleList = [];
      _selectedVehicle = null;

      _vehicleIdCtrl.clear();
      _vehicleNameCtrl.clear();
      _lKplCtrl.clear();
      _eKplCtrl.clear();
      _mKplCtrl.clear();
    });

    try {
      final uri = Uri.parse(
        'https://ego.rflgroupbd.com:8077/ords/rpro/Challan_Trip/TRIP_LOV_LIST1',
      ).replace(queryParameters: {
        'p_org_code': orgCode.trim(),
      });

      final res = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("Vehicle API failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is Map<String, dynamic>) {
        final data = decoded['data'] ?? decoded['DATA'];
        if (data is List) rawList = data;
      } else if (decoded is List) {
        rawList = decoded;
      }

      if (rawList.isEmpty) {
        throw const FormatException("Vehicle list not found in response");
      }

      final parsed = rawList
          .whereType<Map>()
          .map((e) => VehicleModel.fromEyeReq(Map<String, dynamic>.from(e)))
          .where((v) => v.vehicleId.isNotEmpty)
          .toList();

      final uniqueMap = <String, VehicleModel>{};
      for (final v in parsed) {
        uniqueMap[v.vehicleId] = v;
      }

      final list = uniqueMap.values.toList()
        ..sort((a, b) => a.vehicleId.compareTo(b.vehicleId));

      if (!mounted) return;
      setState(() {
        _vehicleList = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _vehicleList = [];
        _vehicleError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingVehicle = false);
    }
  }

  Future<void> _retryVehicleFetch() async {
    final orgCode = _selectedOrg?.organizationCode ?? "";
    if (orgCode.trim().isEmpty) {
      setState(() {
        _vehicleError = "Select Org Code first";
      });
      return;
    }
    await _fetchVehicleListByOrgCode(orgCode);
  }

  // ✅ DMAN
  static const String _dmanUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Challan_Trip/TRIP_LOV_LIST1";
  static const String _dmanOrgParamKey = "P_ORG_CODE";

  Future<void> _fetchDManListByOrgCode(String orgCode) async {
    if (!mounted) return;

    if (orgCode.trim().isEmpty) {
      setState(() {
        _dManList = [];
        _selectedDMan = null;
        _dManIdCtrl.clear();
        _dManNameCtrl.clear();
        _dManError = "Select Org Code first";
      });
      return;
    }

    setState(() {
      _isLoadingDMan = true;
      _dManError = null;

      _dManList = [];
      _selectedDMan = null;
      _dManIdCtrl.clear();
      _dManNameCtrl.clear();
    });

    try {
      final uri = Uri.parse(_dmanUrl).replace(queryParameters: {
        _dmanOrgParamKey: orgCode.trim(),
      });

      final res = await http.post(
        uri,
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("DMAN API failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final data = decoded["data"] ??
            decoded["DATA"] ??
            decoded["items"] ??
            decoded["ITEMS"];
        if (data is List) rawList = data;
      }

      if (rawList.isEmpty) {
        throw const FormatException("DMAN list not found in response");
      }

      final list = rawList
          .whereType<Map>()
          .map((e) => DManModel.fromJson(Map<String, dynamic>.from(e)))
          .where((d) => d.dManId.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.dManId.compareTo(b.dManId));

      if (!mounted) return;
      setState(() => _dManList = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dManList = [];
        _dManError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingDMan = false);
    }
  }

  Future<void> _retryDManFetch() async {
    final orgCode = _selectedOrg?.organizationCode ?? "";
    if (orgCode.trim().isEmpty) {
      setState(() {
        _dManError = "Select Org Code first";
      });
      return;
    }
    await _fetchDManListByOrgCode(orgCode);
  }

  // ✅ DRIVER (From API)
  static const String _driverUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Challan_Trip/TRIP_LOV_LIST1";
  static const String _driverOrgParamKey = "P_ORG_CODE";

  Future<void> _fetchDriverListByOrgCode(String orgCode) async {
    if (!mounted) return;

    if (orgCode.trim().isEmpty) {
      setState(() {
        _driverList = [];
        _selectedDriver = null;
        _driverIdCtrl.clear();
        _hiredDrvNameCtrl.clear();
        _driverError = "Select Org Code first";
      });
      return;
    }

    setState(() {
      _isLoadingDriver = true;
      _driverError = null;

      _driverList = [];
      _selectedDriver = null;
      _driverIdCtrl.clear();
      _hiredDrvNameCtrl.clear();
    });

    try {
      final uri = Uri.parse(_driverUrl).replace(queryParameters: {
        _driverOrgParamKey: orgCode.trim(),
      });

      final res = await http.put(
        uri,
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("Driver API failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final data = decoded["data"] ??
            decoded["DATA"] ??
            decoded["items"] ??
            decoded["ITEMS"] ??
            decoded["drivers"] ??
            decoded["DRIVERS"];
        if (data is List) rawList = data;
      }

      if (rawList.isEmpty) {
        throw const FormatException("Driver list not found in response");
      }

      final parsed = rawList
          .whereType<Map>()
          .map((e) => DriverModel.fromJson(Map<String, dynamic>.from(e)))
          .where((d) => d.driverId.trim().isNotEmpty)
          .toList();

      final unique = <String, DriverModel>{};
      for (final d in parsed) {
        unique[d.driverId] = d;
      }

      final list = unique.values.toList()
        ..sort((a, b) => a.driverId.compareTo(b.driverId));

      if (!mounted) return;
      setState(() => _driverList = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _driverList = [];
        _driverError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingDriver = false);
    }
  }

  Future<void> _retryDriverFetch() async {
    final orgCode = _selectedOrg?.organizationCode ?? "";
    if (orgCode.trim().isEmpty) {
      setState(() {
        _driverError = "Select Org Code first";
      });
      return;
    }
    await _fetchDriverListByOrgCode(orgCode);
  }

  // ✅ SHIPPING AID (TRIP_LOV_LIST2)  --- FIXED ---
  static const String _shippingAidUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Challan_Trip/TRIP_LOV_LIST2";

  Future<void> _fetchShippingAidListFromApi() async {
    if (!mounted) return;

    setState(() {
      _isLoadingShippingAid = true;
      _shippingAidError = null;
      _shippingAidList = [];
      _selectedShippingAid = null;
      _shippingAidCtrl.clear();
    });

    try {
      final res = await http.get(
        Uri.parse(_shippingAidUrl),
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("ShippingAid API failed: HTTP ${res.statusCode}");
      }

      // ✅ safe decode + wrapper parse
      final decoded = _safeJsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException("ShippingAid response is not a JSON object");
      }

      final wrapper = ShippingAidModel.fromJson(decoded);

      final list = (wrapper.data ?? [])
          .where((d) => d.shippingAid.isNotEmpty)
          .toList()
        ..sort((a, b) => a.shippingAid.compareTo(b.shippingAid));

      if (!mounted) return;
      setState(() => _shippingAidList = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _shippingAidList = [];
        _shippingAidError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingShippingAid = false);
    }
  }

  final _formKey = GlobalKey<FormState>();

  // Left side controllers
  final _orgCodeCtrl = TextEditingController();
  final _thirdEyeReqNoCtrl = TextEditingController();

  final _vehicleIdCtrl = TextEditingController();
  final _vehicleNameCtrl = TextEditingController();

  final _lKplCtrl = TextEditingController();
  final _eKplCtrl = TextEditingController();
  final _mKplCtrl = TextEditingController();

  final _dManIdCtrl = TextEditingController();
  final _dManNameCtrl = TextEditingController();
  final _driverIdCtrl = TextEditingController();
  final _hiredDrvNameCtrl = TextEditingController();
  final _shippingAidCtrl = TextEditingController();

  // Right side controllers
  final _gpTripNoCtrl = TextEditingController();
  final _gpTripTypeCtrl = TextEditingController();
  final _mobNoCtrl = TextEditingController();
  DateTime? _tripDate;

  final _tripDescCtrl = TextEditingController();
  final _kplExtraCtrl = TextEditingController();
  bool _isPaid = false;

  final _tripFairCtrl = TextEditingController();
  final _advanceCtrl = TextEditingController();

  final _tripVlstCtrl = TextEditingController();
  DateTime? _tripVlstDate;

  final _tripVltCtrl = TextEditingController();
  DateTime? _tripVltDate;

  @override
  void dispose() {
    _orgCodeCtrl.dispose();
    _thirdEyeReqNoCtrl.dispose();

    _vehicleIdCtrl.dispose();
    _vehicleNameCtrl.dispose();

    _lKplCtrl.dispose();
    _eKplCtrl.dispose();
    _mKplCtrl.dispose();

    _dManIdCtrl.dispose();
    _dManNameCtrl.dispose();
    _driverIdCtrl.dispose();
    _hiredDrvNameCtrl.dispose();
    _shippingAidCtrl.dispose();

    _gpTripNoCtrl.dispose();
    _gpTripTypeCtrl.dispose();
    _mobNoCtrl.dispose();
    _tripDescCtrl.dispose();
    _kplExtraCtrl.dispose();
    _tripFairCtrl.dispose();
    _advanceCtrl.dispose();
    _tripVlstCtrl.dispose();
    _tripVltCtrl.dispose();

    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final now = DateTime.now();
    final initial = current ?? now;

    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: initial,
    );
    if (picked != null) onPicked(picked);
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return "";
    const months = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC"
    ];
    final dd = d.day.toString().padLeft(2, '0');
    final mm = months[d.month - 1];
    final yyyy = d.year.toString();
    return "$dd-$mm-$yyyy";
  }

  InputDecoration _dec(String label, {Widget? suffixIcon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      border: const OutlineInputBorder(),
      suffixIcon: suffixIcon,
    );
  }

  TextFormField _textField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    Widget? suffixIcon,
    bool enabled = true,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
      decoration: _dec(label, suffixIcon: suffixIcon, hint: hint),
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      readOnly: true,
      controller: TextEditingController(text: _fmtDate(value)),
      onTap: onTap,
      validator: (_) => validator?.call(value == null ? "" : _fmtDate(value)),
      decoration: _dec(
        label,
        suffixIcon: const Icon(Icons.calendar_month),
        hint: "Select date",
      ),
    );
  }

  Widget _cardSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();

    _orgCodeCtrl.clear();
    _thirdEyeReqNoCtrl.clear();

    _vehicleIdCtrl.clear();
    _vehicleNameCtrl.clear();
    _selectedVehicle = null;

    _lKplCtrl.clear();
    _eKplCtrl.clear();
    _mKplCtrl.clear();

    _dManIdCtrl.clear();
    _dManNameCtrl.clear();
    _driverIdCtrl.clear();
    _hiredDrvNameCtrl.clear();
    _shippingAidCtrl.clear();

    _gpTripNoCtrl.clear();
    _gpTripTypeCtrl.clear();
    _mobNoCtrl.clear();
    _tripDescCtrl.clear();
    _kplExtraCtrl.text = "0";
    _tripFairCtrl.clear();
    _advanceCtrl.clear();
    _tripVlstCtrl.clear();
    _tripVltCtrl.clear();

    setState(() {
      _selectedOrg = null;
      _selectedDMan = null;
      _selectedDriver = null;
      _selectedShippingAid = null;
      _selectedGpTripType = null;

      _tripDate = null;
      _tripVlstDate = null;
      _tripVltDate = null;

      _isPaid = false;
    });
  }

  Map<String, dynamic> _buildPayload() {
    return {
      "orgCode": _orgCodeCtrl.text.trim(),
      "thirdEyeReqNo": _thirdEyeReqNoCtrl.text.trim(),
      "vehicleId": _vehicleIdCtrl.text.trim(),
      "vehicleName": _vehicleNameCtrl.text.trim(),
      "lKpl": _lKplCtrl.text.trim(),
      "eKpl": _eKplCtrl.text.trim(),
      "mKpl": _mKplCtrl.text.trim(),
      "dManId": _dManIdCtrl.text.trim(),
      "dManName": _dManNameCtrl.text.trim(),
      "driverId": _driverIdCtrl.text.trim(),
      "hiredDriverName": _hiredDrvNameCtrl.text.trim(),
      "shippingAid": _shippingAidCtrl.text.trim(),
      "gpTripNo": _gpTripNoCtrl.text.trim(),
      "gpTripType": _gpTripTypeCtrl.text.trim(),
      "mobNo": _mobNoCtrl.text.trim(),
      "tripDate": _fmtDate(_tripDate),
      "tripDesc": _tripDescCtrl.text.trim(),
      "kplExtra": _kplExtraCtrl.text.trim(),
      "paid": _isPaid ? "Y" : "N",
      "tripFair": _tripFairCtrl.text.trim(),
      "advance": _advanceCtrl.text.trim(),
      "tripVlst": _tripVlstCtrl.text.trim(),
      "tripVlstDate": _fmtDate(_tripVlstDate),
      "tripVlt": _tripVltCtrl.text.trim(),
      "tripVltDate": _fmtDate(_tripVltDate),
    };
  }

  void _submit() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    final payload = _buildPayload();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Form Data"),
        content: SingleChildScrollView(
          child: Text(payload.toString()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final isWide = c.maxWidth >= 900;

            final left = _cardSection(
              title: "Create GP/Trip",
              children: [
                SearchableBottomSheetField<DepotModel>(
                  label: "Org Code",
                  placeholder: "Tap to select organization",
                  items: _depotList,
                  value: _selectedOrg,
                  isLoading: _isLoadingDepot,
                  loadErrorText: _depotError,
                  onRetry: _fetchDepotList,
                  validator: (v) => v == null ? "Required" : null,
                  searchHint: "Search org name / org code / org id...",
                  itemKey: (d) => "${d.organizationId}",
                  itemTitle: (d) =>
                  "${d.organizationCode} ${d.organizationName} (${d.organizationId})",
                  queryMatch: (d, q) {
                    final name = d.organizationName.toLowerCase();
                    final code = d.organizationCode.toLowerCase();
                    final id = "${d.organizationId}".toLowerCase();
                    return name.contains(q) || code.contains(q) || id.contains(q);
                  },
                  onChanged: (picked) async {
                    if (picked == null) {
                      setState(() {
                        _selectedOrg = null;
                        _orgCodeCtrl.clear();

                        _selectedVehicle = null;
                        _vehicleList = [];
                        _vehicleError = null;
                        _vehicleIdCtrl.clear();
                        _vehicleNameCtrl.clear();
                        _lKplCtrl.clear();
                        _eKplCtrl.clear();
                        _mKplCtrl.clear();

                        _selectedDMan = null;
                        _dManList = [];
                        _dManError = null;
                        _dManIdCtrl.clear();
                        _dManNameCtrl.clear();

                        _selectedDriver = null;
                        _driverList = [];
                        _driverError = null;
                        _driverIdCtrl.clear();
                        _hiredDrvNameCtrl.clear();
                      });
                      return;
                    }

                    setState(() {
                      _selectedOrg = picked;
                      _orgCodeCtrl.text = picked.organizationCode;

                      _selectedVehicle = null;
                      _vehicleList = [];
                      _vehicleError = null;
                      _vehicleIdCtrl.clear();
                      _vehicleNameCtrl.clear();
                      _lKplCtrl.clear();
                      _eKplCtrl.clear();
                      _mKplCtrl.clear();

                      _selectedDMan = null;
                      _dManList = [];
                      _dManError = null;
                      _dManIdCtrl.clear();
                      _dManNameCtrl.clear();

                      _selectedDriver = null;
                      _driverList = [];
                      _driverError = null;
                      _driverIdCtrl.clear();
                      _hiredDrvNameCtrl.clear();
                    });

                    final orgCode = picked.organizationCode.trim();
                    if (orgCode.isEmpty) return;

                    try {
                      await Future.wait([
                        _fetchVehicleListByOrgCode(orgCode),
                        _fetchDManListByOrgCode(orgCode),
                        _fetchDriverListByOrgCode(orgCode),
                        // ShippingAid যদি org-wise হয়, এখানে call দাও (না হলে initState এ already আসছে)
                        // _fetchShippingAidListFromApi(),
                      ]);
                    } catch (_) {}
                  },
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _thirdEyeReqNoCtrl,
                        label: "3rd EyE Req No",
                        enabled: _thirdEyeEnabled,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Switch(
                      value: _thirdEyeEnabled,
                      thumbColor: const WidgetStatePropertyAll<Color>(Colors.black),
                      onChanged: (bool value) {
                        setState(() {
                          _thirdEyeEnabled = value;
                          if (!_thirdEyeEnabled) {
                            _thirdEyeReqNoCtrl.clear();
                          }
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                SearchableBottomSheetField<VehicleModel>(
                  label: "Vehicle",
                  placeholder: "Tap to select vehicle",
                  items: _vehicleList,
                  value: _selectedVehicle,
                  isLoading: _isLoadingVehicle,
                  loadErrorText: _vehicleError,
                  onRetry: _retryVehicleFetch,
                  validator: (v) => v == null ? "Required" : null,
                  searchHint: "Search vehicle id / name / vehicle no...",
                  itemKey: (v) => v.vehicleId,
                  itemTitle: (v) => v.displayText,
                  queryMatch: (v, q) {
                    final id = v.vehicleId.toLowerCase();
                    final name = v.vehicleName.toLowerCase();
                    final no = (v.vehicleNo ?? "").toLowerCase();
                    return id.contains(q) || name.contains(q) || no.contains(q);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedVehicle = picked;
                      _vehicleIdCtrl.text = picked?.vehicleId ?? "";
                      _vehicleNameCtrl.text = picked?.vehicleName ?? "";
                      _lKplCtrl.text = picked?.lKpl ?? "";
                      _eKplCtrl.text = picked?.eKpl ?? "";
                      _mKplCtrl.text = picked?.mKpl ?? "";
                    });
                  },
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _lKplCtrl,
                        label: "L KPL",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _eKplCtrl,
                        label: "E KPL",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _mKplCtrl,
                        label: "M KPL",
                        keyboardType: TextInputType.number,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _textField(
                        controller: _kplExtraCtrl,
                        label: "KPL Extra",
                        keyboardType: TextInputType.number,
                      ),
                    ),

                  ],
                ),
                const SizedBox(height: 12),

                SearchableBottomSheetField<DManModel>(
                  label: "D Man",
                  placeholder: _selectedOrg == null
                      ? "Select Org Code first"
                      : "Tap to select D Man",
                  items: _dManList,
                  value: _selectedDMan,
                  isLoading: _isLoadingDMan,
                  loadErrorText: _dManError,
                  onRetry: _retryDManFetch,
                  validator: (v) => v == null ? "Required" : null,
                  searchHint: "Search dman id / name...",
                  itemKey: (d) => d.dManId,
                  itemTitle: (d) => d.displayText,
                  queryMatch: (d, q) {
                    final id = d.dManId.toLowerCase();
                    final name = d.dManName.toLowerCase();
                    return id.contains(q) || name.contains(q);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedDMan = picked;
                      _dManIdCtrl.text = picked?.dManId ?? "";
                      _dManNameCtrl.text = picked?.dManName ?? "";
                    });
                  },
                ),

                // const SizedBox(height: 12),
                //
                // _textField(
                //   controller: _dManNameCtrl,
                //   label: "DMAN Name",
                //   enabled: false,
                // ),

                const SizedBox(height: 12),

                SearchableBottomSheetField<DriverModel>(
                  label: "Driver",
                  placeholder: "Tap to select driver",
                  items: _driverList,
                  value: _selectedDriver,
                  isLoading: _isLoadingDriver,
                  loadErrorText: _driverError,
                  onRetry: _retryDriverFetch,
                  validator: (v) => v == null ? "Required" : null,
                  searchHint: "Search driver id / name...",
                  itemKey: (d) => d.driverId,
                  itemTitle: (d) => d.displayText,
                  queryMatch: (d, q) {
                    final id = d.driverId.toLowerCase();
                    final name = d.driverName.toLowerCase();
                    return id.contains(q) || name.contains(q);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedDriver = picked;
                      _driverIdCtrl.text = picked?.driverId ?? "";
                      _hiredDrvNameCtrl.text = picked?.driverName ?? "";
                    });
                  },
                ),

                // const SizedBox(height: 12),
                //
                // _textField(
                //   controller: _hiredDrvNameCtrl,
                //   label: "Hired Drv Name",
                //   enabled: true,
                // ),

                const SizedBox(height: 12),

                // ✅ Shipping Aid dropdown (FIXED)
                SearchableBottomSheetField<Datum>(
                  label: "Shipping Assistant",
                  placeholder: "Tap to select shipping A.ID",
                  items: _shippingAidList,
                  value: _selectedShippingAid,
                  isLoading: _isLoadingShippingAid,
                  loadErrorText: _shippingAidError,
                  onRetry: _fetchShippingAidListFromApi,
                  validator: (v) => v == null ? "Required" : null,
                  searchHint: "Search shipping id / name...",
                  itemKey: (s) => s.shippingAid,
                  itemTitle: (s) => s.displayText,
                  queryMatch: (s, q) {
                    final id = s.shippingAid.toLowerCase();
                    final name = s.shippingName.toLowerCase();
                    return id.contains(q) || name.contains(q);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedShippingAid = picked;
                      _shippingAidCtrl.text = picked?.shippingAid ?? "";
                    });
                  },
                ),
              ],
            );

            final right = _cardSection(
              title: "Trip Details",
              children: [
                _textField(
                  controller: _gpTripNoCtrl,
                  label: "GP/Trip NO",
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                ),
                const SizedBox(height: 12),

                SearchableBottomSheetField<String>(
                  label: "GP/TRIP TYPE",
                  placeholder: "Tap to select trip type",
                  items: _gpTripTypeList,
                  value: _selectedGpTripType,
                  isLoading: false,
                  loadErrorText: null,
                  onRetry: null,
                  validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
                  searchHint: "Search trip type...",
                  itemKey: (t) => t,
                  itemTitle: (t) => t,
                  queryMatch: (t, q) => t.toLowerCase().contains(q),
                  onChanged: (picked) {
                    setState(() {
                      _selectedGpTripType = picked;
                      _gpTripTypeCtrl.text = picked ?? "";
                    });
                  },
                ),

                const SizedBox(height: 12),

                _textField(
                  controller: _mobNoCtrl,
                  label: "Mob No",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),

                _dateField(
                  label: "Trip Date",
                  value: _tripDate,
                  validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
                  onTap: () => _pickDate(
                    current: _tripDate,
                    onPicked: (d) => setState(() => _tripDate = d),
                  ),
                ),
                // const SizedBox(height: 12),
                //
                // _textField(
                //   controller: _tripDescCtrl,
                //   label: "Trip Desc",
                //   maxLines: 3,
                // ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    // Expanded(
                    //   child: _textField(
                    //     controller: _kplExtraCtrl,
                    //     label: "KPL Extra",
                    //     keyboardType: TextInputType.number,
                    //   ),
                    // ),



                    Expanded(
                      child: _textField(
                        controller: _tripDescCtrl,
                        label: "Trip Desc",
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CheckboxListTile(
                        value: _isPaid,
                        onChanged: (v) => setState(() => _isPaid = v ?? false),
                        title: const Text("PAID (Y/N)"),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _tripFairCtrl,
                        label: "Trip Fair",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _advanceCtrl,
                        label: "Advance",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _tripVlstCtrl,
                        label: "Trip Vlst",
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dateField(
                        label: "Date",
                        value: _tripVlstDate,
                        onTap: () => _pickDate(
                          current: _tripVlstDate,
                          onPicked: (d) => setState(() => _tripVlstDate = d),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _tripVltCtrl,
                        label: "Trip Vlft",
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dateField(
                        label: "Date",
                        value: _tripVltDate,
                        onTap: () => _pickDate(
                          current: _tripVltDate,
                          onPicked: (d) => setState(() => _tripVltDate = d),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );

            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: left),
                          const SizedBox(width: 12),
                          Expanded(child: right),
                        ],
                      )
                    else ...[
                      left,
                      const SizedBox(height: 12),
                      right,
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _resetForm,
                            icon: const Icon(Icons.refresh),
                            label: const Text("Reset"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _submit,
                            icon: const Icon(Icons.check, color: Colors.white),
                            label: const Text(
                              "Submit",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}












