
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../app_data/models/depot_model.dart';
import '../../../../common_widgets/common_app_bar_widget.dart';
import '../../../../config/app_config.dart';
import 'models/dman_model.dart';
import 'models/driver_model.dart';
import 'models/eye_req_model.dart';
import 'models/shipping_aid_model.dart';
import 'models/trip lov2_vehicle_datum.dart';
import 'models/vehicle_model.dart';
import 'widgets/searchable_bottom_sheet_field.dart';


class TripLov2VehicleResponse {
  final List<TripLov2VehicleDatum> data;
  TripLov2VehicleResponse({required this.data});

  factory TripLov2VehicleResponse.fromJson(Map<String, dynamic> json) {
    final raw = json["data"] ?? json["DATA"];
    if (raw is List) {
      return TripLov2VehicleResponse(
        data: raw
            .whereType<Map>()
            .map((e) => TripLov2VehicleDatum.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }
    return TripLov2VehicleResponse(data: []);
  }
}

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
  // ✅ এখানে যেই config দরকার, সেটাই select করো
  // PRAN: AppConfigImplPran.instance
  // RFL : AppConfigImplRfl.instance
  final AppConfig _config = AppConfigImplRfl.instance;

  late final String _baseUrl = _config.baseUrl;

  Uri _u(String path, {Map<String, String>? qp}) {
    final b = _baseUrl.endsWith('/') ? _baseUrl.substring(0, _baseUrl.length - 1) : _baseUrl;
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$b$p').replace(queryParameters: qp);
  }

  // ORG (Depot List from API)
  List<DepotModel> _depotList = [];
  DepotModel? _selectedOrg;
  bool _isLoadingDepot = false;
  String? _depotError;
  bool _isSubmitting = false;

  // ✅ D MAN
  List<DManModel> _dManList = [];
  DManModel? _selectedDMan;
  bool _isLoadingDMan = false;
  String? _dManError;

  // ✅ DRIVER
  List<DriverModel> _driverList = [];
  DriverModel? _selectedDriver;
  bool _isLoadingDriver = false;
  String? _driverError;

  // ✅ SHIPPING AID
  List<Datum> _shippingAidList = [];
  Datum? _selectedShippingAid;
  bool _isLoadingShippingAid = false;
  String? _shippingAidError;

  // ✅ GP/TRIP TYPE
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

  // ✅ 3rd Eye toggle
  bool _thirdEyeEnabled = true;

  // ✅ 3rd Eye Req list (TRIP_LOV_LIST1)
  List<EyeReqModel> _eyeReqList = [];
  EyeReqModel? _selectedEyeReq;
  bool _isLoadingEyeReq = false;
  String? _eyeReqError;

  // ✅ Vehicle list
  List<VehicleModel> _vehicleList = [];
  VehicleModel? _selectedVehicle;
  bool _isLoadingVehicle = false;
  String? _vehicleError;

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
  void initState() {
    super.initState();
    _kplExtraCtrl.text = "0";
    _fetchDepotList();
    _fetchShippingAidListFromApi();
  }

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

  // -------------------- Helpers --------------------
  dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) throw const FormatException("Empty response");

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('<!doctype') || lower.startsWith('<html') || lower.contains('<html')) {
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

  String _nz(String? v) {
    final t = (v ?? "").trim();
    return t.isEmpty ? "0" : t;
  }

  void _fillKplFields({String? l, String? e, String? m, bool keepExtra = true}) {
    setState(() {
      _lKplCtrl.text = _nz(l);
      _eKplCtrl.text = _nz(e);
      _mKplCtrl.text = _nz(m);
      if (!keepExtra || _kplExtraCtrl.text.trim().isEmpty) {
        _kplExtraCtrl.text = "0";
      }
    });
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
    const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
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

  Widget _cardSection({required String title, required List<Widget> children}) {
    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  // -------------------- API --------------------
  Future<void> _fetchDepotList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
    });

    try {
      final res = await http.get(
        _u('/ords/rpro/invtran/Depot_List'),
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();
      if (res.statusCode != 200) throw Exception("Depot API failed: HTTP ${res.statusCode}");

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final items = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
        if (items is List) rawList = items;
      }
      if (rawList.isEmpty) throw const FormatException("Depot list not found in response");

      final depots = rawList
          .whereType<Map>()
          .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
          .where((d) => d.organizationName.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.organizationName.compareTo(b.organizationName));

      if (!mounted) return;
      setState(() => _depotList = depots);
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

  /// ✅ TRIP_LOV_LIST1 (3rd eye req list)
  Future<void> _fetchEyeReqListByOrgCode(String orgCode) async {
    if (!mounted) return;

    if (orgCode.trim().isEmpty) {
      setState(() {
        _eyeReqList = [];
        _selectedEyeReq = null;
        _eyeReqError = "Select Org Code first";
      });
      return;
    }

    setState(() {
      _isLoadingEyeReq = true;
      _eyeReqError = null;
      _eyeReqList = [];
      _selectedEyeReq = null;

      _thirdEyeReqNoCtrl.clear();

      // dependent reset
      _vehicleList = [];
      _selectedVehicle = null;
      _vehicleError = null;

      _vehicleIdCtrl.clear();
      _vehicleNameCtrl.clear();
      _lKplCtrl.clear();
      _eKplCtrl.clear();
      _mKplCtrl.clear();
      if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";
    });

    try {
      final uri = _u(
        '/ords/rpro/Challan_Trip/TRIP_LOV_LIST1',
        qp: {"p_org_code": orgCode.trim()},
      );

      final res = await http.get(uri, headers: const {'Accept': 'application/json'});
      final body = utf8.decode(res.bodyBytes).trim();
      if (res.statusCode != 200) throw Exception("3rdEye Req API failed: HTTP ${res.statusCode}");

      final decoded = _safeJsonDecode(body);

      List<dynamic> raw = [];
      if (decoded is Map<String, dynamic>) {
        final data = decoded["data"] ?? decoded["DATA"];
        if (data is List) raw = data;
      } else if (decoded is List) {
        raw = decoded;
      }
      if (raw.isEmpty) throw const FormatException("3rdEye Req list not found");

      final list = raw
          .whereType<Map>()
          .map((e) => EyeReqModel.fromJson(Map<String, dynamic>.from(e)))
          .where((x) => x.reqeId.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.reqeId.compareTo(b.reqeId));

      if (!mounted) return;
      setState(() => _eyeReqList = list);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _eyeReqList = [];
        _eyeReqError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingEyeReq = false);
    }
  }

  Future<void> _retryEyeReqFetch() async {
    final orgCode = _selectedOrg?.organizationCode.trim() ?? "";
    if (orgCode.isEmpty) {
      setState(() => _eyeReqError = "Select Org Code first");
      return;
    }
    await _fetchEyeReqListByOrgCode(orgCode);
  }

  /// ✅ TRIP_LOV_LIST2 (Vehicle list when 3rdEye OFF)  --- POST ---
  Future<void> _fetchVehicleListFromTripLovList2() async {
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
      if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";
    });

    try {
      final uri = _u('/ords/rpro/Challan_Trip/TRIP_LOV_LIST2');

      final req = http.Request("POST", uri)
        ..followRedirects = true
        ..maxRedirects = 5
        ..headers.addAll({
          "Accept": "application/json",
          "Content-Type": "application/json; charset=utf-8",
        })
        ..body = jsonEncode({});

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);

      final body = utf8.decode(res.bodyBytes).trim();

      debugPrint("TRIP_LOV_LIST2 status: ${res.statusCode}");
      debugPrint("TRIP_LOV_LIST2 content-type: ${res.headers['content-type']}");
      debugPrint(
        "TRIP_LOV_LIST2 body(first 250): ${body.substring(0, body.length > 250 ? 250 : body.length)}",
      );

      if (res.statusCode != 200) {
        throw Exception("Vehicle(TRIP_LOV_LIST2) failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException("TRIP_LOV_LIST2 response is not JSON object");
      }

      final wrapper = TripLov2VehicleResponse.fromJson(decoded);
      if (wrapper.data.isEmpty) {
        throw const FormatException("No vehicle data found in TRIP_LOV_LIST2");
      }

      final list = wrapper.data
          .where((d) => d.vehicleId.trim().isNotEmpty)
          .map(
            (d) => VehicleModel.fromEyeReq({
          "veh_id": d.vehicleId,
          "vehicle_name": (d.vName.trim().isNotEmpty ? d.vName : d.name),
          "kpl_load": d.kplLoad,
          "kpl_empty": d.kplEmpty,
          "kpl_mover": d.kplMover,
        }),
      )
          .toList()
        ..sort((a, b) => a.vehicleId.compareTo(b.vehicleId));

      if (!mounted) return;
      setState(() => _vehicleList = list);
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
    if (_thirdEyeEnabled) {
      if (_selectedEyeReq == null) {
        setState(() => _vehicleError = "Select 3rd EyE Req No first");
        return;
      }
      _applyEyeReqSelection(_selectedEyeReq);
      return;
    }

    await _fetchVehicleListFromTripLovList2();
  }






  /// ✅ Req select -> Vehicle + KPL fill
  // void _applyEyeReqSelection(EyeReqModel? picked) {
  //   setState(() {
  //     _selectedEyeReq = picked;
  //     _thirdEyeReqNoCtrl.text = picked?.reqeId ?? "";
  //   });
  //
  //   if (picked == null) {
  //     setState(() {
  //       _vehicleList = [];
  //       _selectedVehicle = null;
  //       _vehicleIdCtrl.clear();
  //       _vehicleNameCtrl.clear();
  //       _lKplCtrl.clear();
  //       _eKplCtrl.clear();
  //       _mKplCtrl.clear();
  //       if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";
  //     });
  //     return;
  //   }
  //
  //   final vm = VehicleModel.fromEyeReq({
  //     "veh_id": picked.vehId,
  //     "vehicle_name": picked.vehicleName,
  //     "kpl_load": picked.kplLoad,
  //     "kpl_empty": picked.kplEmpty,
  //     "kpl_mover": picked.kplMover,
  //   });
  //
  //   setState(() {
  //     _vehicleList = [vm];
  //     _selectedVehicle = vm;
  //
  //     _vehicleIdCtrl.text = vm.vehicleId;
  //     _vehicleNameCtrl.text = vm.vehicleName;
  //   });
  //
  //   _fillKplFields(l: vm.lKpl, e: vm.eKpl, m: vm.mKpl, keepExtra: true);
  // }









  void _applyEyeReqSelection(EyeReqModel? picked) {
    if (picked == null) {
      setState(() {
        _selectedEyeReq = null;
        _thirdEyeReqNoCtrl.clear();

        _vehicleList = [];
        _selectedVehicle = null;
        _vehicleError = null;
        _isLoadingVehicle = false;

        _vehicleIdCtrl.clear();
        _vehicleNameCtrl.clear();
        _lKplCtrl.clear();
        _eKplCtrl.clear();
        _mKplCtrl.clear();
        if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";
      });
      return;
    }

    final vm = VehicleModel.fromEyeReq({
      "veh_id": picked.vehId,
      "vehicle_name": picked.vehicleName,
      "kpl_load": picked.kplLoad,
      "kpl_empty": picked.kplEmpty,
      "kpl_mover": picked.kplMover,
    });

    setState(() {
      _selectedEyeReq = picked;
      _thirdEyeReqNoCtrl.text = picked.reqeId;

      // ✅ IMPORTANT: vehicle list + value একসাথে সেট
      _vehicleList = [vm];
      _selectedVehicle = vm;

      _vehicleIdCtrl.text = vm.vehicleId;
      _vehicleNameCtrl.text = vm.vehicleName;

      _lKplCtrl.text = _nz(vm.lKpl);
      _eKplCtrl.text = _nz(vm.eKpl);
      _mKplCtrl.text = _nz(vm.mKpl);

      if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";

      _vehicleError = null;
      _isLoadingVehicle = false;
    });
  }













  // ✅ SHIPPING AID
  Uri get _shippingAidUri => _u('/ords/rpro/Challan_Trip/TRIP_LOV_LIST2');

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
        _shippingAidUri,
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();
      if (res.statusCode != 200) throw Exception("ShippingAid API failed: HTTP ${res.statusCode}");

      final decoded = _safeJsonDecode(body);
      if (decoded is! Map<String, dynamic>) throw const FormatException("ShippingAid response is not a JSON object");

      final wrapper = ShippingAidModel.fromJson(decoded);
      final list = (wrapper.data ?? []).where((d) => d.shippingAid.isNotEmpty).toList()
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

  // -------------------- DMAN --------------------
  Uri _dmanUri(String orgCode) => _u(
    '/ords/rpro/Challan_Trip/TRIP_LOV_LIST1',
    qp: {"P_ORG_CODE": orgCode.trim()},
  );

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
      final uri = _dmanUri(orgCode);

      final res = await http.post(uri, headers: const {'Accept': 'application/json'});
      final body = utf8.decode(res.bodyBytes).trim();
      if (res.statusCode != 200) throw Exception("DMAN API failed: HTTP ${res.statusCode}");

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final data = decoded["data"] ?? decoded["DATA"] ?? decoded["items"] ?? decoded["ITEMS"];
        if (data is List) rawList = data;
      }
      if (rawList.isEmpty) throw const FormatException("DMAN list not found in response");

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
      setState(() => _dManError = "Select Org Code first");
      return;
    }
    await _fetchDManListByOrgCode(orgCode);
  }

  // -------------------- DRIVER --------------------
  Uri _driverUri(String orgCode) => _u(
    '/ords/rpro/Challan_Trip/TRIP_LOV_LIST1',
    qp: {"P_ORG_CODE": orgCode.trim()},
  );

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
      final uri = _driverUri(orgCode);

      final res = await http.put(uri, headers: const {'Accept': 'application/json'});
      final body = utf8.decode(res.bodyBytes).trim();
      if (res.statusCode != 200) throw Exception("Driver API failed: HTTP ${res.statusCode}");

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final data =
            decoded["data"] ?? decoded["DATA"] ?? decoded["items"] ?? decoded["ITEMS"] ?? decoded["drivers"] ?? decoded["DRIVERS"];
        if (data is List) rawList = data;
      }
      if (rawList.isEmpty) throw const FormatException("Driver list not found in response");

      final parsed = rawList
          .whereType<Map>()
          .map((e) => DriverModel.fromJson(Map<String, dynamic>.from(e)))
          .where((d) => d.driverId.trim().isNotEmpty)
          .toList();

      final unique = <String, DriverModel>{};
      for (final d in parsed) {
        unique[d.driverId] = d;
      }

      final list = unique.values.toList()..sort((a, b) => a.driverId.compareTo(b.driverId));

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
      setState(() => _driverError = "Select Org Code first");
      return;
    }
    await _fetchDriverListByOrgCode(orgCode);
  }

  // -------------------- Org change + Toggle logic --------------------
  Future<void> _onOrgChanged(DepotModel? picked) async {
    if (picked == null) {
      setState(() {
        _selectedOrg = null;
        _orgCodeCtrl.clear();

        _selectedEyeReq = null;
        _eyeReqList = [];
        _eyeReqError = null;
        _thirdEyeReqNoCtrl.clear();

        _selectedVehicle = null;
        _vehicleList = [];
        _vehicleError = null;

        _vehicleIdCtrl.clear();
        _vehicleNameCtrl.clear();
        _lKplCtrl.clear();
        _eKplCtrl.clear();
        _mKplCtrl.clear();
        if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";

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

      _selectedEyeReq = null;
      _eyeReqList = [];
      _eyeReqError = null;
      _thirdEyeReqNoCtrl.clear();

      _selectedVehicle = null;
      _vehicleList = [];
      _vehicleError = null;
      _vehicleIdCtrl.clear();
      _vehicleNameCtrl.clear();
      _lKplCtrl.clear();
      _eKplCtrl.clear();
      _mKplCtrl.clear();
      if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";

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
        _thirdEyeEnabled ? _fetchEyeReqListByOrgCode(orgCode) : _fetchVehicleListFromTripLovList2(),
        _fetchDManListByOrgCode(orgCode),
        _fetchDriverListByOrgCode(orgCode),
      ]);
    } catch (_) {}
  }

  Future<void> _onThirdEyeToggle(bool value) async {
    setState(() {
      _thirdEyeEnabled = value;

      _thirdEyeReqNoCtrl.clear();
      _selectedEyeReq = null;
      _eyeReqList = [];
      _eyeReqError = null;

      _selectedVehicle = null;
      _vehicleList = [];
      _vehicleError = null;

      _vehicleIdCtrl.clear();
      _vehicleNameCtrl.clear();
      _lKplCtrl.clear();
      _eKplCtrl.clear();
      _mKplCtrl.clear();
      if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";
    });

    final orgCode = _selectedOrg?.organizationCode.trim() ?? "";
    if (orgCode.isEmpty) return;

    if (value) {
      await _fetchEyeReqListByOrgCode(orgCode);
    } else {
      await _fetchVehicleListFromTripLovList2();
    }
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

      _selectedEyeReq = null;
      _eyeReqList = [];
      _eyeReqError = null;

      _vehicleList = [];
      _vehicleError = null;

      _selectedDMan = null;
      _dManList = [];
      _dManError = null;

      _selectedDriver = null;
      _driverList = [];
      _driverError = null;

      _selectedShippingAid = null;
      _selectedGpTripType = null;

      _tripDate = null;
      _tripVlstDate = null;
      _tripVltDate = null;

      _isPaid = false;
      _thirdEyeEnabled = true;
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
      "kplExtra": _kplExtraCtrl.text.trim(),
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
      "paid": _isPaid ? "Y" : "N",
      "tripFair": _tripFairCtrl.text.trim(),
      "advance": _advanceCtrl.text.trim(),
      "tripVlst": _tripVlstCtrl.text.trim(),
      "tripVlstDate": _fmtDate(_tripVlstDate),
      "tripVlt": _tripVltCtrl.text.trim(),
      "tripVltDate": _fmtDate(_tripVltDate),
    };
  }




  // -------------------- Time Helpers --------------------
  String _fmtTime(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return "$hh:$mm"; // HH:mm
  }

  TimeOfDay? _tryParseTime(String raw) {
    final s = raw.trim();
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s);
    if (m == null) return null;

    final h = int.tryParse(m.group(1)!);
    final min = int.tryParse(m.group(2)!);
    if (h == null || min == null) return null;
    if (h < 0 || h > 23 || min < 0 || min > 59) return null;

    return TimeOfDay(hour: h, minute: min);
  }

  Future<void> _pickTimeToController(TextEditingController controller) async {
    final initial = _tryParseTime(controller.text) ?? TimeOfDay.now();

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) {
        // ✅ 24-hour format force (HH:mm)
        final mq = MediaQuery.of(ctx);
        return MediaQuery(
          data: mq.copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => controller.text = _fmtTime(picked));
    }
  }

  Widget _timePickerField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      enabled: enabled,
      onTap: enabled ? () => _pickTimeToController(controller) : null,
      validator: validator,
      decoration: _dec(
        label,
        hint: "Select time (HH:mm)",
        suffixIcon: const Icon(Icons.access_time),
      ),
    );
  }
























  // void _submit() {
  //   final tripNo = (100000 + Random.secure().nextInt(900000)).toString();
  //
  //   // final payload = _buildPayload(); // দরকার হলে ব্যবহার করবে
  //
  //   showDialog(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       title: const Text("Trip no: "),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Icon(Icons.route_rounded, size: 34), // ✅ qr icon নয়
  //           const SizedBox(height: 10),
  //           Text(
  //             tripNo,
  //             style: const TextStyle(
  //               fontSize: 56,
  //               fontWeight: FontWeight.w800,
  //               letterSpacing: 4,
  //             ),
  //           ),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("OK"),
  //         ),
  //       ],
  //     ),
  //   );
  // }









  // Future<void> _submit() async {
  //   final ok = _formKey.currentState?.validate() ?? false;
  //   if (!ok) return;
  //
  //   try {
  //     final org = _selectedOrg!;
  //     final veh = _selectedVehicle!;
  //     final dman = _selectedDMan!;
  //     final drv = _selectedDriver!;
  //     final ship = _selectedShippingAid!;
  //
  //     final params = <String, String>{
  //       "P_TRIP_DESC": _tripDescCtrl.text.trim(),
  //       "P_VEHICLE_ID": veh.vehicleId.trim(),
  //       "P_DRIVER_ID": drv.driverId.trim(),
  //       "P_D_MAN_ID": dman.dManId.trim(),
  //       "P_TRIP_FAIR": _tripFairCtrl.text.trim(),
  //       "P_CHTP_ADVA": _advanceCtrl.text.trim(),
  //       "P_CHTP_PAID": _isPaid ? "Y" : "N",
  //       "P_SAMS_SAID": ship.shippingAid.trim(),
  //       "P_TRIP_VLST": _tripVlstCtrl.text.trim(),
  //       "P_TRIP_VLFT": _tripVltCtrl.text.trim(),
  //       "P_KPL_LOAD": _lKplCtrl.text.trim().isEmpty ? "0" : _lKplCtrl.text.trim(),
  //       "P_KPL_EMPTY": _eKplCtrl.text.trim().isEmpty ? "0" : _eKplCtrl.text.trim(),
  //       "P_KPL_MOVER": _mKplCtrl.text.trim().isEmpty ? "0" : _mKplCtrl.text.trim(),
  //       "P_KPL_EXTRA": _kplExtraCtrl.text.trim().isEmpty ? "0" : _kplExtraCtrl.text.trim(),
  //       "P_TRIP_CANCEL": "N",
  //
  //       // 3rd eye (simple)
  //       "P_REQ_NO": _thirdEyeEnabled ? (_selectedEyeReq?.reqeId ?? "") : "",
  //       "P_REQ_ID": _thirdEyeEnabled ? (_selectedEyeReq?.reqeTrid ?? "") : "",
  //
  //       "P_MOB_NO": _mobNoCtrl.text.trim(),
  //       "P_DRV_NAME": drv.driverName.trim(),
  //       "P_DMN_NAME": dman.dManName.trim(),
  //       "P_OU_ID": org.organizationId.toString(),
  //       "P_ORG_ID": org.organizationId.toString(),
  //       "P_ORG_CODE": org.organizationCode.trim(),
  //       "P_CHTP_VHCL": (veh.vehicleNo ?? "").trim(),
  //       "P_TRIP_TYPE": "P",
  //       "P_TRIP_TYP": "P",
  //     };
  //
  //     final uri = _u("/ords/rpro/Challan_trip_insert/Challan_trip_insert", qp: params);
  //
  //     final res = await http.post(uri, headers: const {"Accept": "application/json"});
  //     final body = utf8.decode(res.bodyBytes).trim();
  //
  //     if (res.statusCode != 200) {
  //       throw Exception("HTTP ${res.statusCode}\n$body");
  //     }
  //
  //     showDialog(
  //       context: context,
  //       builder: (_) => AlertDialog(
  //         title: const Text("Success"),
  //         content: Text(body),
  //         actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
  //       ),
  //     );
  //   } catch (e) {
  //     showDialog(
  //       context: context,
  //       builder: (_) => AlertDialog(
  //         title: const Text("Failed"),
  //         content: Text(e.toString()),
  //         actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
  //       ),
  //     );
  //   }
  // }




  Future<void> _submit() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final DepotModel org = _selectedOrg!;
      final veh = _selectedVehicle!;
      final dman = _selectedDMan!;
      final drv = _selectedDriver!;
      final ship = _selectedShippingAid!;

      // ⚠️ IMPORTANT: OU_ID এবং ORG_ID আলাদা হতে পারে
      // DepotModel এ যদি ouId/operatingUnitId থাকে, সেটাই ব্যবহার করো:
      final orgId = org.organizationId.toString();
      // final uId =(org.operatingUnitId ?? org.organizationId).toString(); // <-- field না থাকলে এই লাইন error দিবে
      // যদি তোমার DepotModel এ operatingUnitId না থাকে, তাহলে উপরের লাইনটা replace করে দাও:
       final ouId = org.organizationId.toString();

      final params = <String, String>{
        "P_TRIP_DESC": _tripDescCtrl.text.trim(),
        "P_VEHICLE_ID": veh.vehicleId.trim(),
        "P_DRIVER_ID": drv.driverId.trim(),
        "P_D_MAN_ID": dman.dManId.trim(),
        "P_TRIP_FAIR": _tripFairCtrl.text.trim().isEmpty ? "0" : _tripFairCtrl.text.trim(),
        "P_CHTP_ADVA": _advanceCtrl.text.trim().isEmpty ? "0" : _advanceCtrl.text.trim(),
        "P_CHTP_PAID": _isPaid ? "Y" : "N",
        "P_CHTP_VHCL": (veh.vehicleNo ?? "").trim(),
        "P_SAMS_SAID": ship.shippingAid.trim(),

        // ✅ time format (API যেটা চায় সেটায় পাঠাও)
        "P_TRIP_VLST": _toApiTime(_tripVlstCtrl.text, dot: true), // dot:true => 06.00 PM
        "P_TRIP_VLFT": _toApiTime(_tripVltCtrl.text, dot: false), // colon => 07:30 PM

        "P_KPL_LOAD": _lKplCtrl.text.trim().isEmpty ? "0" : _lKplCtrl.text.trim(),
        "P_KPL_EMPTY": _eKplCtrl.text.trim().isEmpty ? "0" : _eKplCtrl.text.trim(),
        "P_KPL_MOVER": _mKplCtrl.text.trim().isEmpty ? "0" : _mKplCtrl.text.trim(),
        "P_KPL_EXTRA": _kplExtraCtrl.text.trim().isEmpty ? "0" : _kplExtraCtrl.text.trim(),

        "P_TRIP_CANCEL": "N",

        // ✅ 3rd eye
        "P_REQ_NO": _thirdEyeEnabled ? (_selectedEyeReq?.reqeId ?? "") : "",
        "P_REQ_ID": _thirdEyeEnabled ? (_selectedEyeReq?.reqeTrid ?? "") : "",

        "P_TRIP_TYPE": "P",
        "P_MOB_NO": _mobNoCtrl.text.trim(),
        "P_DRV_NAME": drv.driverName.trim(),
        "P_DMN_NAME": dman.dManName.trim(),

        // ✅ curl অনুযায়ী
        "P_OU_ID": ouId,
        "P_ORG_ID": orgId,
      };

      final uri = _u(
        "/ords/rpro/Challan_trip_insert/Challan_trip_insert",
        qp: params,
      );

      final res = await http.post(
        uri,
        headers: const {"Accept": "application/json"},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      // ✅ response pretty print (json হলে)
      String displayText = "${res.body}";
      try {
        final decoded = _safeJsonDecode(body);
        displayText = const JsonEncoder.withIndent("  ").convert(decoded);
      } catch (_) {}

      if (!mounted) return;

      // ✅ success dialog (replace your current success showDialog)
      final decoded = _safeJsonDecode(body);

// trip_no + org_code safe extract
      String tripNo = "";
      String orgCode = "";
      if (decoded is Map<String, dynamic>) {
        tripNo = "${decoded["trip_no"] ?? decoded["TRIP_NO"] ?? ""}".trim();
        orgCode = "${decoded["org_code"] ?? decoded["ORG_CODE"] ?? ""}".trim();
      }

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Trip no: "),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ Trip No highlight
              Container(
                width: double.infinity, // normal width, dialog width অনুযায়ী
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.35)),
                ),
                child: Center(
                  child: Text(
                    tripNo.isEmpty ? "—" : tripNo,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ✅ Org code normal
              Row(
                children: [
                  const Text(
                    "Org Code: ",
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    orgCode.isEmpty ? "—" : orgCode,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );




    } catch (e) {
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Failed"),
          content: SelectableText(e.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }






  String _toApiTime(String raw, {bool dot = false}) {
    final t = raw.trim();
    final parsed = _tryParseTime(t); // already in your code
    if (parsed == null) return t;

    final h = parsed.hour;
    final m = parsed.minute;

    final isPm = h >= 12;
    final h12 = h % 12 == 0 ? 12 : h % 12;

    final hh = h12.toString().padLeft(2, '0');
    final mm = m.toString().padLeft(2, '0');

    // dot=true হলে "06.00 PM", না হলে "06:00 PM"
    final sep = dot ? '.' : ':';
    return "$hh$sep$mm ${isPm ? 'PM' : 'AM'}";
  }










  // -------------------- UI --------------------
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
                  itemTitle: (d) => "${d.organizationCode} ${d.organizationName} (${d.organizationId})",
                  queryMatch: (d, q) {
                    final name = d.organizationName.toLowerCase();
                    final code = d.organizationCode.toLowerCase();
                    final id = "${d.organizationId}".toLowerCase();
                    return name.contains(q) || code.contains(q) || id.contains(q);
                  },
                  onChanged: (picked) async => _onOrgChanged(picked),
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _thirdEyeEnabled
                          ? SearchableBottomSheetField<EyeReqModel>(
                        label: "3rd EyE Req No",
                        placeholder: _selectedOrg == null ? "Select Org Code first" : "Tap to select 3rd Eye Req",
                        items: _eyeReqList,
                        value: _selectedEyeReq,
                        isLoading: _isLoadingEyeReq,
                        loadErrorText: _eyeReqError,
                        onRetry: _retryEyeReqFetch,
                        validator: (v) => v == null ? "Required" : null,
                        searchHint: "Search req no...",
                        itemKey: (x) => x.reqeId,
                        itemTitle: (x) => x.reqeId,
                        queryMatch: (x, q) => x.reqeId.toLowerCase().contains(q.toLowerCase()),
                        onChanged: (picked) => _applyEyeReqSelection(picked),
                      )
                          : _textField(
                        controller: _thirdEyeReqNoCtrl,
                        label: "3rd EyE Req No",
                        enabled: false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Switch(
                      value: _thirdEyeEnabled,
                      thumbColor: const WidgetStatePropertyAll<Color>(Colors.black),
                      onChanged: (v) async => _onThirdEyeToggle(v),
                    ),
                  ],
                ),

                const SizedBox(height: 12),








                // SearchableBottomSheetField<VehicleModel>(
                //   label: "Vehicle",
                //   placeholder:
                //   _thirdEyeEnabled && _selectedEyeReq == null ? "Select 3rd EyE Req No first" : "Tap to select vehicle",
                //   items: _vehicleList,
                //   value: _selectedVehicle,
                //   isLoading: _isLoadingVehicle,
                //   loadErrorText: _vehicleError,
                //   onRetry: _retryVehicleFetch,
                //   validator: (v) => v == null ? "Required" : null,
                //   searchHint: "Search vehicle id / name / vehicle no...",
                //   itemKey: (v) => v.vehicleId,
                //   itemTitle: (v) => v.displayText,
                //   queryMatch: (v, q) {
                //     final id = v.vehicleId.toLowerCase();
                //     final name = v.vehicleName.toLowerCase();
                //     final no = (v.vehicleNo ?? "").toLowerCase();
                //     final qq = q.toLowerCase();
                //     return id.contains(qq) || name.contains(qq) || no.contains(qq);
                //   },
                //   onChanged: (picked) {
                //     setState(() {
                //       _selectedVehicle = picked;
                //       _vehicleIdCtrl.text = picked?.vehicleId ?? "";
                //       _vehicleNameCtrl.text = picked?.vehicleName ?? "";
                //     });
                //
                //     _fillKplFields(
                //       l: picked?.lKpl,
                //       e: picked?.eKpl,
                //       m: picked?.mKpl,
                //       keepExtra: true,
                //     );
                //   },
                // ),









                SearchableBottomSheetField<VehicleModel>(
                  key: ValueKey("veh_${_selectedVehicle?.vehicleId}_${_vehicleList.length}"),
                  label: "Vehicle",
                  placeholder: _thirdEyeEnabled && _selectedEyeReq == null
                      ? "Select 3rd EyE Req No first"
                      : "Tap to select vehicle",
                  items: _vehicleList,
                  value: _selectedVehicle,
                  isLoading: _isLoadingVehicle,
                  loadErrorText: _vehicleError,
                  onRetry: _retryVehicleFetch,

                  // ✅ validator টা এইভাবে দাও (3rd eye enabled হলে auto pass)
                  validator: (v) {
                    if (_thirdEyeEnabled && _selectedEyeReq != null) return null;
                    return v == null ? "Required" : null;
                  },

                  searchHint: "Search vehicle id / name / vehicle no...",
                  itemKey: (v) => v.vehicleId,
                  itemTitle: (v) => v.displayText,
                  queryMatch: (v, q) {
                    final id = v.vehicleId.toLowerCase();
                    final name = v.vehicleName.toLowerCase();
                    final no = (v.vehicleNo ?? "").toLowerCase();
                    final qq = q.toLowerCase();
                    return id.contains(qq) || name.contains(qq) || no.contains(qq);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedVehicle = picked;
                      _vehicleIdCtrl.text = picked?.vehicleId ?? "";
                      _vehicleNameCtrl.text = picked?.vehicleName ?? "";

                      _lKplCtrl.text = _nz(picked?.lKpl);
                      _eKplCtrl.text = _nz(picked?.eKpl);
                      _mKplCtrl.text = _nz(picked?.mKpl);
                      if (_kplExtraCtrl.text.trim().isEmpty) _kplExtraCtrl.text = "0";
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
                        enabled: !(_thirdEyeEnabled && _selectedEyeReq != null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _eKplCtrl,
                        label: "E KPL",
                        keyboardType: TextInputType.number,
                        enabled: !(_thirdEyeEnabled && _selectedEyeReq != null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _mKplCtrl,
                        label: "M KPL",
                        keyboardType: TextInputType.number,
                        enabled: !(_thirdEyeEnabled && _selectedEyeReq != null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _kplExtraCtrl,
                        label: "KPL Extra",
                        keyboardType: TextInputType.number,
                        enabled: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                SearchableBottomSheetField<DManModel>(
                  label: "D Man",
                  placeholder: _selectedOrg == null ? "Select Org Code first" : "Tap to select D Man",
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
                    final qq = q.toLowerCase();
                    return d.dManId.toLowerCase().contains(qq) || d.dManName.toLowerCase().contains(qq);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedDMan = picked;
                      _dManIdCtrl.text = picked?.dManId ?? "";
                      _dManNameCtrl.text = picked?.dManName ?? "";
                    });
                  },
                ),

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
                    final qq = q.toLowerCase();
                    return d.driverId.toLowerCase().contains(qq) || d.driverName.toLowerCase().contains(qq);
                  },
                  onChanged: (picked) {
                    setState(() {
                      _selectedDriver = picked;
                      _driverIdCtrl.text = picked?.driverId ?? "";
                      _hiredDrvNameCtrl.text = picked?.driverName ?? "";
                    });
                  },
                ),

                const SizedBox(height: 12),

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
                    final qq = q.toLowerCase();
                    return s.shippingAid.toLowerCase().contains(qq) || s.shippingName.toLowerCase().contains(qq);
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
                  queryMatch: (t, q) => t.toLowerCase().contains(q.toLowerCase()),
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
                Row(
                  children: [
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
                    // Expanded(
                    //   child: _textField(
                    //     controller: _tripVlstCtrl,
                    //     label: "Trip Vlst",
                    //   ),
                    // ),


                    Expanded(
                      child: _timePickerField(
                        controller: _tripVlstCtrl,
                        label: "Trip Vlst",
                        // চাইলে required করতে পারো:
                        // validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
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
                    // Expanded(
                    //   child: _textField(
                    //     controller: _tripVltCtrl,
                    //     label: "Trip Vlft",
                    //   ),
                    // ),



                    Expanded(
                      child: _timePickerField(
                        controller: _tripVltCtrl,
                        label: "Trip Vlft",
                        // validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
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
                            label: const Text("Submit", style: TextStyle(color: Colors.white)),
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



