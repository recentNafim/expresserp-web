import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import '../../../../app_data/models/depot_model.dart';
import '../../../../common_widgets/custom_dropdown_search.dart';
import 'bloc/shipment_item_bloc.dart';
import 'bloc/widgets/iso_shipment_print.dart';
import 'bloc/widgets/read_qrInput_widget.dart';
import 'bloc/widgets/safe_qr_scanner.dart';
import 'models/in_transit_row.dart';
import 'models/lot_trn_datum.dart';

class _DemandIntransitResult {
  const _DemandIntransitResult({
    required this.rows,
    required this.rawRows,
  });

  final List<IntransitRow> rows;
  final List<Map<String, dynamic>> rawRows;
}

class _LocatorOption {
  const _LocatorOption({
    required this.locatorId,
    required this.label,
    this.stock,
  });

  final int locatorId;
  final String label;
  final double? stock;
}

class InvC22Screen extends StatelessWidget {
  const InvC22Screen({super.key, required this.fromName});
  static const String routeName = "INV-C-22-SCREEN";
  static const String routePath = "/INV-C-22-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ItemQrCubit()),
        BlocProvider(create: (_) => ShipmentItemBloc(getService())),
      ],
      child: InvC22ScreenBody(fromName: fromName),
    );
  }
}

class InvC22ScreenBody extends StatefulWidget {
  const InvC22ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<InvC22ScreenBody> createState() => _InvC22ScreenBodyState();
}

class _InvC22ScreenBodyState extends State<InvC22ScreenBody> {
  final TextEditingController _goodQtyController = TextEditingController();
  // Demand ID dropdown state.
  int? _selectedDemandId;
  List<int> _demandIdList = <int>[];
  bool _isLoadingDemandIds = false;
  String? _demandIdError;

  // Per-row Subinventory dropdown state.
  // New API depends on the row's organization + inventory item:
  // GET /ords/rpro/invtran/Intransit_shipment_with_demand
  //   ?p_type=SUBINVENTORY
  //   &organization_id=...
  //   &inventory_item_id=...
  final Map<int, List<String>> _subinventoryListByIndex =
  <int, List<String>>{};
  final Map<int, String?> _selectedSubinventoryByIndex = <int, String?>{};
  final Set<int> _loadingSubinventoryIndexes = <int>{};
  final Map<int, String> _subinventoryErrorByIndex = <int, String>{};
  final Map<String, List<String>> _subinventoryCache = <String, List<String>>{};

  // Per-row Locator dropdown state.
  // Locator options depend on item + organization + selected subinventory.
  final Map<int, List<_LocatorOption>> _locatorListByIndex =
  <int, List<_LocatorOption>>{};
  final Map<int, int?> _selectedLocatorIdByIndex = <int, int?>{};
  final Set<int> _loadingLocatorIndexes = <int>{};
  final Map<int, String> _locatorErrorByIndex = <int, String>{};
  final Map<String, List<_LocatorOption>> _locatorCache =
  <String, List<_LocatorOption>>{};

  static const String _demandIdListApiUrl =
      'https://e102.ideolive.com:8020/ords/rpro/'
      'invtran/Intransit_shipment_with_demand';
  final FocusNode _goodQtyFocus = FocusNode();

  static final TextInputFormatter _qtyFormatter =
  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}$'));

  double? _tryParseQty(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  String _fmtQtyText(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toString();
  }

  void _applyClampToGoodQty() {
    if (_intransitRows.isEmpty) return;

    final picked = _intransitRows[_selectedIntransitIndex];
    final k = _rowKey(picked);

    final parsed =
        _tryParseQty(_goodQtyController.text) ?? (_rackEdited[k] ?? picked.rackQty);

    final clamped = parsed.clamp(0.0, picked.rackQty).toDouble();
    _rackEdited[k] = clamped;
    _itemTotalQty = _calculateItemTotalQty(
      _intransitRows
          .where((row) => row.inventoryItemId == picked.inventoryItemId)
          .toList(),
    );

    final rackCtrl = _getRackCtrl(picked);
    final rackTxt = _fmtQtyText(clamped);
    if (rackCtrl.text.trim() != rackTxt) {
      rackCtrl.value = rackCtrl.value.copyWith(
        text: rackTxt,
        selection: TextSelection.collapsed(offset: rackTxt.length),
        composing: TextRange.empty,
      );
    }

    final txt = _fmtQtyText(clamped);
    if (_goodQtyController.text.trim() != txt) {
      _goodQtyController.value = _goodQtyController.value.copyWith(
        text: txt,
        selection: TextSelection.collapsed(offset: txt.length),
        composing: TextRange.empty,
      );
    }
  }

  List<LotTrnDatum> _tripList = [];
  LotTrnDatum? _selectedTrip;
  bool _isLoadingTrip = false;
  String? _tripError;

  String _tripLabel(LotTrnDatum t) {
    final tripNo = (t.tripNo ?? "").toString().trim();
    final trip = (t.trip ?? "").toString().trim();
    final driverId = (t.driverId ?? "").toString().trim();

    final left = tripNo.isNotEmpty ? tripNo : (trip.isNotEmpty ? trip : "-");
    final mid = trip.isNotEmpty ? " - $trip" : "";
    final right = driverId.isNotEmpty ? " (Driver: $driverId)" : "";
    return "$left$mid$right";
  }

  Future<void> _fetchTripList() async {
    if (!mounted) return;

    if (_selectedToDepot == null) {
      setState(() {
        _tripList = [];
        _selectedTrip = null;
        _tripError = null;
        _isLoadingTrip = false;
      });
      return;
    }

    setState(() {
      _isLoadingTrip = true;
      _tripError = null;
      _tripList = [];
      _selectedTrip = null;
    });

    try {
      final url = _u('/ords/rpro/invtran/Depot_Prod_Transfer');

      final req = http.Request('POST', url);
      req.headers.addAll(const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      });
      req.body = jsonEncode({});
      req.followRedirects = true;
      req.maxRedirects = 3;

      final resp = await req.send();
      final body = await resp.stream.bytesToString();

      debugPrint("✅ TRIP LIST POST => $url");
      debugPrint("✅ CURRENT BASE URL => $_baseUrl");
      debugPrint(
        "TRIP LIST HTTP ${resp.statusCode} => "
            "${body.length > 500 ? body.substring(0, 500) : body}",
      );

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception("Trip API failed: HTTP ${resp.statusCode} => $body");
      }

      final decoded = _safeJsonDecode(body);

      Map<String, dynamic> map;
      if (decoded is Map) {
        map = Map<String, dynamic>.from(decoded);
      } else if (decoded is List) {
        map = {"lot_trn_data": decoded};
      } else {
        throw Exception("Invalid trip response format");
      }

      final parsed = TripNo.fromJson(map);
      final list = (parsed.lotTrnData ?? [])
          .where((e) => (e.tripNo ?? e.trip ?? "").toString().trim().isNotEmpty)
          .toList();

      list.sort(
            (a, b) => (a.tripNo ?? a.trip ?? "")
            .toString()
            .compareTo((b.tripNo ?? b.trip ?? "").toString()),
      );

      if (!mounted) return;
      setState(() {
        _tripList = list;
        _selectedTrip = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _tripError = e.toString());
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingTrip = false);
    }
  }

  late UserInfoModel loggedUser;
  UserBatchQrData? itemQrData;

  List<DepotModel> _depotList = [];
  DepotModel? _selectedFromDepot;
  DepotModel? _selectedToDepot;
  bool _isLoadingDepot = false;
  String? _depotError;

  late Box _chalanBox;
  bool _isBoxReady = false;
  bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;

  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");
    debugPrint("🌐 BASE URL => $_baseUrl");
    debugPrint("🌐 REQUEST URI => $uri");
    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  int? _scanInventoryItemId;
  int? _scanLocatorId;

  // Last scanned/manual item parsed values.
  // The no-lot flow only needs Organization + Item.
  int? _lastParsedOrgId;
  String? _lastParsedItemCode;
  String? _lastParsedItemName;

  bool _isLoadingIntransit = false;
  String? _intransitError;
  List<IntransitRow> _intransitRows = [];
  List<Map<String, dynamic>> _intransitRawRows = [];
  int _selectedIntransitIndex = 0;

  // Per demand-row Transect Quantity input. The API ISSUE_QTY is kept as
  // previous issue quantity; displayed ISSUE_QTY is previous + transect.
  final Map<int, TextEditingController> _transectQtyCtrl = {};

  // Blue card e selected item-er total available rack qty show korar jonno.
  // Rack list e individual locator/rack wise qty ager moto thakbe.
  double _itemTotalQty = 0.0;

  final Map<String, TextEditingController> _rackCtrl = {};
  final Map<String, double> _rackEdited = {};

  String _rowKey(IntransitRow r) => '${r.inventoryItemId}_${r.rackLocatorId}';

  TextEditingController _getRackCtrl(IntransitRow r) {
    final k = _rowKey(r);
    if (_rackCtrl.containsKey(k)) return _rackCtrl[k]!;
    final c = TextEditingController(text: r.rackQty.toString());
    _rackCtrl[k] = c;
    return c;
  }

  double _getEditedRackQty(IntransitRow r) {
    final k = _rowKey(r);
    return _rackEdited[k] ?? r.rackQty;
  }

  double _calculateItemTotalQty(List<IntransitRow> rows) {
    double total = 0.0;

    for (final row in rows) {
      final key = _rowKey(row);
      total += _rackEdited[key] ?? row.rackQty;
    }

    return total;
  }

  String? _activeShipmentNo;

  void _resetShipmentNo() {
    _activeShipmentNo = null;
  }

  Future<void> _deleteIntransitShipmentByShipmentNo(String shipmentNo) async {
    final uri = _u(
      '/ords/rpro/invtran/Intransit_shipment',
      query: {
        'p_shipment_number': shipmentNo.trim(),
      },
    );

    final req = http.Request('DELETE', uri);
    req.body = '';
    req.headers.addAll(const {'Accept': 'application/json'});
    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ INTRANSIT DELETE => $uri");
    debugPrint("✅ DELETE BASE URL => $_baseUrl");
    debugPrint(
      "DELETE HTTP ${resp.statusCode} => "
          "${body.length > 500 ? body.substring(0, 500) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Delete failed: HTTP ${resp.statusCode} => $body");
    }
  }


  Future<void> _deleteCurrentShipmentItems() async {
    if (_isDeletingShipmentItems) return;

    if (!_isBoxReady || _chalanBox.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No added items found."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final shipmentNo = _resolveShipmentNoForSubmit();

    if (shipmentNo == null || shipmentNo.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Shipment No not found. Can't delete."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Shipment Items"),
        content: Text(
          "Are you sure you want to delete all items of "
              "Shipment No: $shipmentNo?\n\n"
              "This will delete the shipment from server and "
              "also remove all added items from this device.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              "Yes, Delete",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    if (mounted) {
      setState(() => _isDeletingShipmentItems = true);
    }

    try {
      debugPrint("==========================================");
      debugPrint("🗑️ DELETE SHIPMENT ITEMS START");
      debugPrint("SHIPMENT NO => $shipmentNo");
      debugPrint("BASE URL    => $_baseUrl");
      debugPrint("==========================================");

      // First delete the shipment from the server.
      await _deleteIntransitShipmentByShipmentNo(shipmentNo.trim());

      debugPrint("✅ SERVER DELETE SUCCESS");

      // Only after server success, clear the local Hive items.
      await _chalanBox.clear();

      debugPrint("✅ HIVE ITEMS CLEARED");

      _resetShipmentNo();

      debugPrint("✅ SHIPMENT NUMBER RESET");
      debugPrint("==========================================");

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Shipment $shipmentNo deleted successfully."),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint("❌ DELETE SHIPMENT FAILED => $e");

      if (!mounted) return;

      // API failed, so Hive is intentionally kept unchanged.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Delete failed. Items were not removed from device.\n$e",
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeletingShipmentItems = false);
      }
    }
  }

  bool _isSubmitting = false;

  String? _resolveShipmentNoForSubmit() {
    final cached = _activeShipmentNo?.trim();
    if (cached != null && cached.isNotEmpty) return cached;

    if (_isBoxReady && _chalanBox.isNotEmpty) {
      try {
        final first = _chalanBox.values.whereType<Map>().cast<Map>().first;
        final sn = (first['shipmentNo'] ?? '').toString().trim();
        if (sn.isNotEmpty) return sn;
      } catch (_) {}
    }
    return null;
  }


  Future<Map<String, dynamic>> _postTransectShipment({
    required int shipmentNumber,
    required int toOrganizationId,
    required String userId,
  }) async {
    final uri = _u(
      // '/ords/rpro/invtran/Intransit_shipment',
      '/ords/rpro/invtran/Intransit_shipment_no_lot',
      query: {
        'p_userid': userId,
        'P_T_ORGANIZATION_ID': toOrganizationId,
        'P_SHIPMENT_NUMBER': shipmentNumber,
      },
    );

    final req = http.Request('POST', uri);
    req.headers.addAll(const {
      'Accept': 'application/json',
    });
    req.body = '';
    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ TRANSECT POST => $uri");
    debugPrint("✅ TRANSECT BASE URL => $_baseUrl");
    debugPrint("SHIPMENT NUMBER => $shipmentNumber");
    debugPrint("TO ORG ID => $toOrganizationId");
    debugPrint("USER ID => $userId");
    debugPrint(
      "TRANSECT HTTP ${resp.statusCode} => "
          "${body.length > 1000 ? body.substring(0, 1000) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      String errorMsg = "Transect failed: HTTP ${resp.statusCode}";

      try {
        final decoded = _safeJsonDecode(body);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          final msg = (map['message'] ?? map['error_message'] ?? '').toString().trim();
          if (msg.isNotEmpty) {
            errorMsg = msg;
          }
        }
      } catch (_) {
        if (body.trim().isNotEmpty) {
          errorMsg = "Transect failed: HTTP ${resp.statusCode} => $body";
        }
      }

      throw Exception(errorMsg);
    }

    final decoded = _safeJsonDecode(body);

    if (decoded is! Map) {
      throw Exception("Invalid Transect response format.");
    }

    final map = Map<String, dynamic>.from(decoded);

    debugPrint("TRANSECT DECODED RESPONSE => $map");
    debugPrint("TRANSECT STATUS => ${map['status']}");
    debugPrint("TRANSECT MESSAGE => ${map['message']}");

    final status = (map['status'] ?? '').toString().trim().toUpperCase();

    final statusCodeRaw = map['status_code'];
    final int? statusCode = statusCodeRaw is int
        ? statusCodeRaw
        : int.tryParse(statusCodeRaw?.toString() ?? '');

    final message = (map['message'] ?? '').toString().trim();
    final errorMessage = (map['error_message'] ?? '').toString().trim();

    final apiMessage = message.isNotEmpty
        ? message
        : errorMessage.isNotEmpty
        ? errorMessage
        : "Transect failed.";

    if (status == "ERROR" || status == "FAILED" || status == "FAIL") {
      throw Exception(apiMessage);
    }

    if (statusCode != null && statusCode != 200) {
      throw Exception(apiMessage);
    }

    return map;
  }


  Future<String> _getOrCreateShipmentNo() async {
    if (_activeShipmentNo != null && _activeShipmentNo!.trim().isNotEmpty) {
      return _activeShipmentNo!;
    }

    if (_isBoxReady && _chalanBox.isNotEmpty) {
      try {
        final first = _chalanBox.values.whereType<Map>().cast<Map>().first;
        final sn = (first['shipmentNo'] ?? '').toString().trim();
        if (sn.isNotEmpty) {
          _activeShipmentNo = sn;
          return sn;
        }
      } catch (_) {}
    }

    final sn = await _fetchShipmentNumber();
    if (mounted) {
      setState(() => _activeShipmentNo = sn);
    } else {
      _activeShipmentNo = sn;
    }
    return sn;
  }

  List<String> _scanLines(String scan) {
    return scan
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  bool _isDigits(String s) => RegExp(r'^\d+$').hasMatch(s);

  int? _extractInventoryItemIdFromScan(String scan) {
    final mJson = RegExp(
      r'"inventoryItemId"\s*:\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (mJson != null) return int.tryParse(mJson.group(1)!);

    final mText = RegExp(
      r'(inventoryItemId|inventory_item_id)\s*[:=]\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (mText != null) return int.tryParse(mText.group(2)!);

    final lines = _scanLines(scan);
    if (lines.length >= 5 && _isDigits(lines[3]) && lines[4].contains('-')) {
      return int.tryParse(lines[3]);
    }
    for (int i = 0; i < lines.length - 1; i++) {
      if (_isDigits(lines[i]) && lines[i + 1].contains('-')) {
        return int.tryParse(lines[i]);
      }
    }
    return null;
  }

  int? _extractLocatorIdFromScan(String scan) {
    final mJson = RegExp(
      r'"locatorId"\s*:\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (mJson != null) return int.tryParse(mJson.group(1)!);

    final mText = RegExp(
      r'(locatorId|locator_id|locator|flocator)\s*[:=]\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (mText != null) return int.tryParse(mText.group(2)!);

    final lines = _scanLines(scan);
    final idx = lines.lastIndexWhere((l) => l.toLowerCase().contains('locator'));
    if (idx != -1) {
      for (int i = idx + 1; i < lines.length; i++) {
        if (_isDigits(lines[i])) return int.tryParse(lines[i]);
      }
    }

    final digitLines = lines.where(_isDigits).toList();
    if (digitLines.isNotEmpty) return int.tryParse(digitLines.last);

    return null;
  }

  int? _extractOrgIdFromScan(String scan) {
    final m1 = RegExp(
      r'(p_organization_id|organization_id|organizationid|org_id)\s*[:=]\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (m1 != null) return int.tryParse(m1.group(2)!);

    final m2 = RegExp(
      r'\borg\s*[:=]?\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (m2 != null) return int.tryParse(m2.group(1)!);

    // No-lot flow: if QR does not contain an explicit org key,
    // caller will safely fall back to selected From Organization.
    return null;
  }

  String? _extractItemCodeFromScan(String scan) {
    // 1) JSON/key based item code.
    final m1 = RegExp(
      r'(item_code|itemcode|p_item_code)\s*[:=]\s*([0-9]{3,})',
      caseSensitive: false,
    ).firstMatch(scan);
    if (m1 != null) return m1.group(2)?.trim();

    final lines = _scanLines(scan);

    // 2) Any line like: 757574-MB Light Pink...
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('org') || lower.contains('locator')) continue;

      final m = RegExp(
        r'^\s*(\d{3,})\s*-\s*.+$',
        caseSensitive: false,
      ).firstMatch(line);

      if (m != null) return m.group(1)?.trim();
    }

    return null;
  }

  String? _extractItemDisplayNameFromScan(String scan) {
    final m1 = RegExp(
      r'(item_name|itemname|description)\s*[:=]\s*([^\r\n]+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (m1 != null) {
      final v = m1.group(2)?.trim();
      if (v != null && v.isNotEmpty) return v;
    }

    final lines = _scanLines(scan);
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.contains('org') || lower.contains('locator')) continue;
      if (RegExp(r'^\s*\d{3,}\s*-\s*.+$').hasMatch(line)) {
        return line.trim();
      }
    }

    return null;
  }

  String? _extractItemCodeFromItemName(String? itemName) {
    if (itemName == null) return null;
    final m = RegExp(r'^\s*(\d{3,})\s*-\s*').firstMatch(itemName);
    return m?.group(1);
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

  Future<List<IntransitRow>> _fetchIntransit({
    required int orgId,
    required String itemCode,
  }) async {
    final uri = _u(
      '/ords/rpro/invtran/Intransit_shipment_no_lot',
      query: {
        'P_ORGANIZATION_ID': orgId,
        'P_ITEM_CODE': itemCode,
      },
    );

    debugPrint("========== API HIT AFTER QR ==========");
    debugPrint("METHOD => GET");
    debugPrint("BASE   => $_baseUrl");
    debugPrint("URL    => $uri");
    debugPrint("ORG ID => $orgId");
    debugPrint("ITEM   => $itemCode");
    debugPrint("======================================");

    final request = http.Request('GET', uri);
    request.body = '';
    request.headers.addAll(const {'Accept': 'application/json'});
    request.followRedirects = true;
    request.maxRedirects = 3;

    final http.StreamedResponse response = await request.send();
    final respBody = await response.stream.bytesToString();

    debugPrint("✅ INTRANSIT GET => $uri");
    debugPrint(
      "INTRANSIT HTTP ${response.statusCode} => "
          "${respBody.length > 500 ? respBody.substring(0, 500) : respBody}",
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Intransit API failed: HTTP ${response.statusCode} => $respBody",
      );
    }

    final decoded = _safeJsonDecode(respBody);
    if (decoded is! Map) return [];

    final raw = decoded['lot_trn_data'];
    if (raw is! List) return [];

    return raw
        .whereType<Map>()
        .map((e) => IntransitRow.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // ============================================================
  // DEMAND BASED INTRANSIT LIST
  // GET /ords/rpro/invtran/Intransit_shipment_with_demand
  // ============================================================
  Future<_DemandIntransitResult> _fetchIntransitWithDemand({
    required int organizationId,
    required int toOrganizationId,
    required int demandId,
  }) async {
    final uri = _u(
      '/ords/rpro/invtran/Intransit_shipment_with_demand',
      query: {
        'p_type': 'DEMAND',
        'fo_organization_id': organizationId,
        'to_organization_id': toOrganizationId,
        'demand_id': demandId,
      },
    );

    debugPrint("========== DEMAND INTRANSIT GET ==========");
    debugPrint("METHOD     => GET");
    debugPrint("URL        => $uri");
    debugPrint("TYPE       => DEMAND");
    debugPrint("FROM ORG   => $organizationId");
    debugPrint("TO ORG     => $toOrganizationId");
    debugPrint("DEMAND ID  => $demandId");
    debugPrint("==========================================");

    final response = await http.get(
      uri,
      headers: const {'Accept': 'application/json'},
    );

    final body = utf8.decode(response.bodyBytes).trim();

    debugPrint(
      "DEMAND INTRANSIT HTTP ${response.statusCode} => "
          "${body.length > 2000 ? body.substring(0, 2000) : body}",
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        "Demand intransit API failed: HTTP ${response.statusCode} => $body",
      );
    }

    final decoded = _safeJsonDecode(body);
    List<dynamic> rawList = <dynamic>[];

    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map) {
      final root = Map<String, dynamic>.from(decoded);

      const candidateKeys = <String>[
        'lot_trn_data',
        'intransit_data',
        'intransit_shipment_data',
        'shipment_data',
        'demand_data',
        'items',
        'data',
      ];

      for (final key in candidateKeys) {
        final value = root[key];
        if (value is List) {
          rawList = value;
          break;
        }
      }

      if (rawList.isEmpty) {
        for (final value in root.values) {
          if (value is List) {
            rawList = value;
            break;
          }
        }
      }
    }

    final rows = <IntransitRow>[];
    final parsedRawRows = <Map<String, dynamic>>[];

    for (final item in rawList) {
      if (item is! Map) continue;

      final rawMap = Map<String, dynamic>.from(item);

      try {
        rows.add(IntransitRow.fromJson(rawMap));
        // Keep the exact API row beside the parsed model so every field can
        // be rendered without changing IntransitRow model.
        parsedRawRows.add(rawMap);
      } catch (e) {
        debugPrint("SKIPPED DEMAND ROW => $item");
        debugPrint("ROW PARSE ERROR    => $e");
      }
    }

    return _DemandIntransitResult(
      rows: rows,
      rawRows: parsedRawRows,
    );
  }

  // ============================================================
  // DEMAND ID DROPDOWN LIST
  // GET /ords/rpro/invtran/Intransit_shipment_with_demand
  //
  // Query:
  //   fo_organization_id = selected From Organization
  //   p_type             = DEMAND
  //   to_organization_id = selected To Organization
  // ============================================================
  Future<void> _fetchDemandIdList() async {
    if (!mounted) return;

    if (_selectedFromDepot == null || _selectedToDepot == null) {
      setState(() {
        _selectedDemandId = null;
        _demandIdList = <int>[];
        _demandIdError = null;
        _isLoadingDemandIds = false;
      });
      return;
    }

    final int fromOrgId = _selectedFromDepot!.organizationId;
    final int toOrgId = _selectedToDepot!.organizationId;

    setState(() {
      _isLoadingDemandIds = true;
      _demandIdError = null;
      _selectedDemandId = null;
      _demandIdList = <int>[];
    });

    try {
      final uri = Uri.parse(_demandIdListApiUrl).replace(
        queryParameters: {
          'fo_organization_id': fromOrgId.toString(),
          'p_type': 'DEMAND',
          'to_organization_id': toOrgId.toString(),
        },
      );

      debugPrint("========== DEMAND ID LIST GET ==========");
      debugPrint("METHOD    => GET");
      debugPrint("URL       => $uri");
      debugPrint("FROM ORG  => $fromOrgId");
      debugPrint("TO ORG    => $toOrgId");
      debugPrint("TYPE      => DEMAND");
      debugPrint("========================================");

      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 60));

      final body = utf8.decode(response.bodyBytes).trim();

      debugPrint(
        "DEMAND ID LIST HTTP ${response.statusCode} => "
            "${body.length > 2500 ? body.substring(0, 2500) : body}",
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          "Demand ID API failed: HTTP ${response.statusCode} => $body",
        );
      }

      final decoded = _safeJsonDecode(body);
      final demandIds = _extractDemandIds(decoded);

      if (!mounted) return;

      setState(() {
        _demandIdList = demandIds;
        _selectedDemandId = null;
        _demandIdError = demandIds.isEmpty
            ? "No Demand ID found for the selected organizations."
            : null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _selectedDemandId = null;
        _demandIdList = <int>[];
        _demandIdError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingDemandIds = false);
      }
    }
  }


  // ============================================================
  // PER-ROW SUBINVENTORY DROPDOWN LIST
  // GET /ords/rpro/invtran/Intransit_shipment_with_demand
  //
  // Query:
  //   p_type            = SUBINVENTORY
  //   organization_id   = row Organization ID
  //   inventory_item_id = row Inventory Item ID
  // ============================================================
  String _subinventoryCacheKey({
    required int inventoryItemId,
    required int organizationId,
  }) {
    return '$organizationId|$inventoryItemId';
  }

  Future<void> _fetchSubinventoryListForRow(
      int index, {
        bool force = false,
      }) async {
    if (!mounted || index < 0 || index >= _intransitRows.length) return;

    final row = _intransitRows[index];
    final organizationId = _organizationIdForRow(index);
    final inventoryItemId = row.inventoryItemId;

    if (organizationId <= 0 || inventoryItemId <= 0) {
      setState(() {
        _subinventoryListByIndex[index] = <String>[];
        _selectedSubinventoryByIndex.remove(index);
        _subinventoryErrorByIndex[index] =
        'Organization ID or Inventory Item ID not found.';
        _loadingSubinventoryIndexes.remove(index);
      });
      return;
    }

    final cacheKey = _subinventoryCacheKey(
      inventoryItemId: inventoryItemId,
      organizationId: organizationId,
    );

    void applyOptions(List<String> options) {
      if (!mounted || index < 0 || index >= _intransitRows.length) return;

      final rawRow = _rawDemandRowAt(index);
      final current = (
          _readAnyKey(
            rawRow,
            const [
              'subinventory',
              'sub_inventory',
              'subinventory_code',
            ],
          ) ??
              row.subinventory.toString()
      ).trim();

      final previous = (_selectedSubinventoryByIndex[index] ?? '').trim();
      String? selected;

      if (previous.isNotEmpty && options.contains(previous)) {
        selected = previous;
      } else if (current.isNotEmpty && options.contains(current)) {
        selected = current;
      } else if (options.length == 1) {
        selected = options.first;
      }

      setState(() {
        _subinventoryListByIndex[index] = options;
        _selectedSubinventoryByIndex[index] = selected;
        _subinventoryErrorByIndex.remove(index);
        _loadingSubinventoryIndexes.remove(index);

        // Subinventory options/selection changed, therefore old locator state
        // for this row is no longer guaranteed to be valid.
        _locatorListByIndex.remove(index);
        _selectedLocatorIdByIndex.remove(index);
        _locatorErrorByIndex.remove(index);
        _loadingLocatorIndexes.remove(index);
      });
    }

    if (!force) {
      final cached = _subinventoryCache[cacheKey];
      if (cached != null) {
        applyOptions(List<String>.from(cached));
        final selected = (_selectedSubinventoryByIndex[index] ?? '').trim();
        if (selected.isNotEmpty) {
          await _fetchLocatorListForRow(index);
        }
        return;
      }
    }

    setState(() {
      _loadingSubinventoryIndexes.add(index);
      _subinventoryErrorByIndex.remove(index);
    });

    try {
      final uri = Uri.parse(_demandIdListApiUrl).replace(
        queryParameters: {
          'p_type': 'SUBINVENTORY',
          'organization_id': organizationId.toString(),
          'inventory_item_id': inventoryItemId.toString(),
        },
      );

      debugPrint('========== SUBINVENTORY LIST GET =========');
      debugPrint('METHOD             => GET');
      debugPrint('URL                => $uri');
      debugPrint('TYPE               => SUBINVENTORY');
      debugPrint('ORGANIZATION ID    => $organizationId');
      debugPrint('INVENTORY ITEM ID  => $inventoryItemId');
      debugPrint('==========================================');

      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 60));

      final body = utf8.decode(response.bodyBytes).trim();

      debugPrint(
        'SUBINVENTORY HTTP ${response.statusCode} => '
            '${body.length > 2500 ? body.substring(0, 2500) : body}',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Subinventory API failed: HTTP ${response.statusCode} => $body',
        );
      }

      final decoded = _safeJsonDecode(body);
      final subinventories = _extractSubinventories(decoded);
      _subinventoryCache[cacheKey] = List<String>.from(subinventories);

      if (!mounted) return;
      applyOptions(subinventories);

      final selected = (_selectedSubinventoryByIndex[index] ?? '').trim();
      if (selected.isNotEmpty) {
        await _fetchLocatorListForRow(index);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _subinventoryListByIndex[index] = <String>[];
        _selectedSubinventoryByIndex.remove(index);
        _subinventoryErrorByIndex[index] =
            e.toString().replaceFirst('Exception: ', '');
        _loadingSubinventoryIndexes.remove(index);
      });
    }
  }

  List<String> _extractSubinventories(dynamic decoded) {
    final List<String> result = <String>[];
    final Set<String> seen = <String>{};

    void addValue(dynamic value) {
      final text = (value ?? '').toString().trim();
      if (text.isEmpty) return;

      final normalized = text.toUpperCase();
      if (seen.add(normalized)) {
        result.add(text);
      }
    }

    void walk(dynamic node) {
      if (node is Map) {
        for (final entry in node.entries) {
          final normalizedKey = _normKey(entry.key.toString());

          if (normalizedKey == 'subinventory' ||
              normalizedKey == 'subinventorycode' ||
              normalizedKey == 'secondaryinventory') {
            addValue(entry.value);
          }

          if (entry.value is Map || entry.value is List) {
            walk(entry.value);
          }
        }
      } else if (node is List) {
        for (final value in node) {
          walk(value);
        }
      }
    }

    walk(decoded);
    result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  Future<void> _preloadSubinventoryListsForRows() async {
    for (int i = 0; i < _intransitRows.length; i++) {
      if (!mounted) return;
      await _fetchSubinventoryListForRow(i);
    }
  }

  String _locatorCacheKey({
    required int inventoryItemId,
    required int organizationId,
    required String subinventory,
  }) {
    return '$inventoryItemId|$organizationId|${subinventory.trim().toUpperCase()}';
  }

  List<_LocatorOption> _extractLocatorOptions(dynamic decoded) {
    final Map<int, _LocatorOption> unique = <int, _LocatorOption>{};

    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString().trim());
    }

    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      final text = value.toString().replaceAll(',', '').trim();
      if (text.isEmpty) return null;
      return double.tryParse(text);
    }

    void addFromMap(Map map) {
      final raw = Map<String, dynamic>.from(map);

      final locatorId = parseInt(
        _readAnyKey(raw, const [
          'locator_id',
          'locator id',
          'locatorid',
          'inventory_location_id',
          'inventory location id',
          'item_locator_id',
          'rack_locator_id',
          'location_id',
        ]),
      );

      if (locatorId == null || locatorId <= 0) return;

      final label = (
          _readAnyKey(raw, const [
            'item_locator',
            'item locator',
            'locator',
            'locator_name',
            'locator name',
            'full_locator',
            'full locator',
            'locator_code',
            'locator code',
            'rack_locator',
            'rack locator',
            'flocator',
          ]) ??
              locatorId.toString()
      ).trim();

      final stock = parseDouble(
        _readAnyKey(raw, const [
          'current_stock',
          'current stock',
          'currentstock',
          'stock_qty',
          'stock qty',
          'stock',
          'on_hand',
          'onhand',
          'onhand_qty',
          'on hand qty',
          'available_qty',
          'available quantity',
          'available_stock',
          'available stock',
          'quantity',
          'qty',
        ]),
      );

      unique[locatorId] = _LocatorOption(
        locatorId: locatorId,
        label: label.isEmpty ? locatorId.toString() : label,
        stock: stock,
      );
    }

    void walk(dynamic node) {
      if (node is Map) {
        addFromMap(node);
        for (final value in node.values) {
          if (value is Map || value is List) walk(value);
        }
      } else if (node is List) {
        for (final value in node) {
          walk(value);
        }
      }
    }

    walk(decoded);

    final list = unique.values.toList();
    list.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return list;
  }

  _LocatorOption? _selectedLocatorOptionAt(int index) {
    final selectedId = _selectedLocatorIdByIndex[index];
    if (selectedId == null) return null;

    final options = _locatorListByIndex[index] ?? const <_LocatorOption>[];
    for (final option in options) {
      if (option.locatorId == selectedId) return option;
    }
    return null;
  }

  int _organizationIdForRow(int index) {
    if (index < 0 || index >= _intransitRows.length) return 0;
    final row = _intransitRows[index];
    if (row.organizationId != 0) return row.organizationId;
    return _selectedFromDepot?.organizationId ?? 0;
  }

  Future<void> _fetchLocatorListForRow(
      int index, {
        bool force = false,
      }) async {
    if (!mounted || index < 0 || index >= _intransitRows.length) return;

    final row = _intransitRows[index];
    final subinventory = (_selectedSubinventoryByIndex[index] ?? '').trim();
    final organizationId = _organizationIdForRow(index);

    if (subinventory.isEmpty || organizationId <= 0 || row.inventoryItemId <= 0) {
      if (!mounted) return;
      setState(() {
        _locatorListByIndex.remove(index);
        _selectedLocatorIdByIndex.remove(index);
        _locatorErrorByIndex.remove(index);
        _loadingLocatorIndexes.remove(index);
      });
      return;
    }

    final cacheKey = _locatorCacheKey(
      inventoryItemId: row.inventoryItemId,
      organizationId: organizationId,
      subinventory: subinventory,
    );

    void applyOptions(List<_LocatorOption> options) {
      if (!mounted || index >= _intransitRows.length) return;
      if ((_selectedSubinventoryByIndex[index] ?? '').trim() != subinventory) {
        return;
      }

      final rawRow = _rawDemandRowAt(index);
      final currentLocatorId = int.tryParse(
        (_readAnyKey(rawRow, const [
          'locator_id',
          'locator id',
          'item_locator_id',
          'inventory_location_id',
          'rack_locator_id',
        ]) ??
            row.rackLocatorId.toString())
            .trim(),
      );

      final previousSelectedId = _selectedLocatorIdByIndex[index];
      int? selectedId;

      if (previousSelectedId != null &&
          options.any((e) => e.locatorId == previousSelectedId)) {
        selectedId = previousSelectedId;
      } else if (currentLocatorId != null &&
          options.any((e) => e.locatorId == currentLocatorId)) {
        selectedId = currentLocatorId;
      } else if (options.length == 1) {
        selectedId = options.first.locatorId;
      }

      setState(() {
        _locatorListByIndex[index] = options;
        _selectedLocatorIdByIndex[index] = selectedId;
        _locatorErrorByIndex.remove(index);
        _loadingLocatorIndexes.remove(index);

        if (_selectedIntransitIndex == index) {
          _scanLocatorId = selectedId;
        }
      });
    }

    if (!force) {
      final cached = _locatorCache[cacheKey];
      if (cached != null) {
        applyOptions(cached);
        return;
      }
    }

    setState(() {
      _loadingLocatorIndexes.add(index);
      _locatorErrorByIndex.remove(index);
      if (force) {
        _locatorListByIndex.remove(index);
        _selectedLocatorIdByIndex.remove(index);
      }
    });

    try {
      final uri = Uri.parse(_demandIdListApiUrl).replace(
        queryParameters: {
          'p_type': 'LOCATOR',
          'inventory_item_id': row.inventoryItemId.toString(),
          'organization_id': organizationId.toString(),
          'subinventory': subinventory,
        },
      );

      debugPrint('========== LOCATOR LIST GET ==========');
      debugPrint('METHOD            => GET');
      debugPrint('URL               => $uri');
      debugPrint('INVENTORY ITEM ID => ${row.inventoryItemId}');
      debugPrint('ORGANIZATION ID   => $organizationId');
      debugPrint('SUBINVENTORY      => $subinventory');
      debugPrint('======================================');

      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 60));

      final body = utf8.decode(response.bodyBytes).trim();

      debugPrint(
        'LOCATOR HTTP ${response.statusCode} => '
            '${body.length > 2500 ? body.substring(0, 2500) : body}',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Locator API failed: HTTP ${response.statusCode} => $body',
        );
      }

      final decoded = _safeJsonDecode(body);
      final options = _extractLocatorOptions(decoded);
      _locatorCache[cacheKey] = options;

      if (!mounted || index >= _intransitRows.length) return;
      if ((_selectedSubinventoryByIndex[index] ?? '').trim() != subinventory) {
        return;
      }

      if (options.isEmpty) {
        setState(() {
          _locatorListByIndex[index] = <_LocatorOption>[];
          _selectedLocatorIdByIndex.remove(index);
          _locatorErrorByIndex[index] =
          'No Locator found for $subinventory.';
          _loadingLocatorIndexes.remove(index);
        });
        return;
      }

      applyOptions(options);
    } catch (e) {
      if (!mounted || index >= _intransitRows.length) return;
      if ((_selectedSubinventoryByIndex[index] ?? '').trim() != subinventory) {
        return;
      }

      setState(() {
        _locatorListByIndex[index] = <_LocatorOption>[];
        _selectedLocatorIdByIndex.remove(index);
        _locatorErrorByIndex[index] =
            e.toString().replaceFirst('Exception: ', '');
        _loadingLocatorIndexes.remove(index);
      });
    }
  }

  Future<void> _preloadLocatorListsForRows() async {
    for (int i = 0; i < _intransitRows.length; i++) {
      if (!mounted) return;
      final subinventory = (_selectedSubinventoryByIndex[i] ?? '').trim();
      if (subinventory.isEmpty) continue;
      await _fetchLocatorListForRow(i);
    }
  }


  // ============================================================
  // DEMAND ID SEARCH
  // Search is handled by Flutter's DropdownMenu using the already
  // loaded _demandIdList. No reload/API call happens while searching.
  // ============================================================

  List<int> _extractDemandIds(dynamic decoded) {
    final List<int> result = <int>[];
    final Set<int> seen = <int>{};

    int? parseId(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString().trim());
    }

    bool isDemandIdKey(dynamic key) {
      final normalized = key
          .toString()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '');

      return normalized == 'demandid' ||
          normalized == 'demandno' ||
          normalized == 'demandnumber' ||
          normalized == 'demandheaderid';
    }

    void addId(dynamic value) {
      final id = parseId(value);
      if (id == null || id <= 0 || seen.contains(id)) return;
      seen.add(id);
      result.add(id);
    }

    void walk(dynamic node, {bool allowPrimitive = false}) {
      if (node is Map) {
        bool foundDemandKey = false;

        for (final entry in node.entries) {
          if (isDemandIdKey(entry.key)) {
            addId(entry.value);
            foundDemandKey = true;
          }
        }

        // Continue recursively because many ORDS responses wrap the list
        // inside keys such as demand_data / items / data.
        for (final value in node.values) {
          if (value is Map || value is List) {
            walk(value);
          }
        }

        // If this map itself was a demand row, no primitive fallback is needed.
        if (foundDemandKey) return;
      } else if (node is List) {
        final bool primitiveList = node.every(
              (e) => e == null || e is num || e is String,
        );

        for (final value in node) {
          walk(value, allowPrimitive: primitiveList);
        }
      } else if (allowPrimitive) {
        addId(node);
      }
    }

    walk(decoded);
    return result;
  }

  void _clearDemandLoadedUi() {
    for (final controller in _rackCtrl.values) {
      controller.dispose();
    }
    for (final controller in _transectQtyCtrl.values) {
      controller.dispose();
    }

    _rackCtrl.clear();
    _rackEdited.clear();
    _transectQtyCtrl.clear();
    _subinventoryListByIndex.clear();
    _selectedSubinventoryByIndex.clear();
    _loadingSubinventoryIndexes.clear();
    _subinventoryErrorByIndex.clear();
    _locatorListByIndex.clear();
    _selectedLocatorIdByIndex.clear();
    _loadingLocatorIndexes.clear();
    _locatorErrorByIndex.clear();

    _intransitRows = [];
    _intransitRawRows = [];
    _selectedIntransitIndex = 0;
    _itemTotalQty = 0.0;
    _intransitError = null;
    _scanInventoryItemId = null;
    _scanLocatorId = null;
    _lastParsedOrgId = null;
    _lastParsedItemCode = null;
    _lastParsedItemName = null;
    _goodQtyController.clear();
  }

  Future<void> _loadDemandItems() async {
    if (_isLoadingIntransit) return;

    if (_selectedFromDepot == null || _selectedToDepot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select both From & To Organization."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_hasChalanItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Items already added. Submit/delete the current shipment before loading another demand.",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final demandId = _selectedDemandId;
    if (demandId == null || demandId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a Demand ID."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    for (final controller in _rackCtrl.values) {
      controller.dispose();
    }
    for (final controller in _transectQtyCtrl.values) {
      controller.dispose();
    }
    _rackCtrl.clear();
    _rackEdited.clear();
    _transectQtyCtrl.clear();

    setState(() {
      _isLoadingIntransit = true;
      _intransitError = null;
      _intransitRows = [];
      _intransitRawRows = [];
      _selectedIntransitIndex = 0;
      _itemTotalQty = 0.0;
      _scanInventoryItemId = null;
      _scanLocatorId = null;
      _subinventoryListByIndex.clear();
      _selectedSubinventoryByIndex.clear();
      _loadingSubinventoryIndexes.clear();
      _subinventoryErrorByIndex.clear();
      _locatorListByIndex.clear();
      _selectedLocatorIdByIndex.clear();
      _loadingLocatorIndexes.clear();
      _locatorErrorByIndex.clear();
      _lastParsedOrgId = null;
      _lastParsedItemCode = null;
      _lastParsedItemName = null;
      _goodQtyController.clear();
    });

    try {
      final demandResult = await _fetchIntransitWithDemand(
        organizationId: _selectedFromDepot!.organizationId,
        toOrganizationId: _selectedToDepot!.organizationId,
        demandId: demandId,
      );

      final rows = demandResult.rows;
      final rawRows = demandResult.rawRows;

      if (!mounted) return;

      if (rows.isEmpty) {
        setState(() {
          _intransitError = "No item found for Demand ID $demandId.";
        });
        return;
      }

      for (final row in rows) {
        final key = _rowKey(row);
        _rackEdited[key] = row.rackQty;
        _getRackCtrl(row).text = _fmtQtyText(row.rackQty);
      }

      final first = rows.first;
      _scanInventoryItemId = first.inventoryItemId;
      _scanLocatorId = first.rackLocatorId;
      _lastParsedOrgId = first.organizationId != 0
          ? first.organizationId
          : _selectedFromDepot!.organizationId;
      _lastParsedItemCode = first.itemCode.toString().trim();
      _lastParsedItemName = first.itemName.trim().isNotEmpty
          ? "${first.itemCode}-${first.itemName}"
          : first.itemCode.toString();
      _goodQtyController.text = _fmtQtyText(_getEditedRackQty(first));

      final selectedItemRows = rows
          .where((row) => row.inventoryItemId == first.inventoryItemId)
          .toList();

      setState(() {
        _intransitRows = rows;
        _intransitRawRows = rawRows;
        _selectedIntransitIndex = 0;
        _itemTotalQty = _calculateItemTotalQty(selectedItemRows);
      });

      // New Subinventory API is item-wise. Load each row first; if a row
      // gets an auto-selected Subinventory, its Locator list is then loaded.
      await _preloadSubinventoryListsForRows();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _intransitError = e.toString().replaceFirst('Exception: ', '');
        _itemTotalQty = 0.0;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingIntransit = false);
      }
    }
  }

  Future<void> _fetchUserOrgList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
    });

    try {
      final res = await http.post(
        _u('/ords/rpro/batch/userorgs'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({"userid": loggedUser.userId}),
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("UserOrg API failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);
      if (decoded is! Map) throw Exception("Invalid response format");

      final rawList = decoded['user_orgs'];
      if (rawList is! List) throw Exception("user_orgs not found in response");

      final orgs = rawList
          .whereType<Map>()
          .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => a.organizationName.compareTo(b.organizationName));

      if (!mounted) return;
      setState(() => _depotList = orgs);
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

  Future<void> _hitIntransitApiAfterScan(String scanData) async {
    if (!mounted) return;
    if (_selectedFromDepot == null || _selectedToDepot == null) return;

    setState(() {
      _isLoadingIntransit = true;
      _intransitError = null;
      _intransitRows = [];
      _intransitRawRows = [];
      _subinventoryListByIndex.clear();
      _selectedSubinventoryByIndex.clear();
      _loadingSubinventoryIndexes.clear();
      _subinventoryErrorByIndex.clear();
      _locatorListByIndex.clear();
      _selectedLocatorIdByIndex.clear();
      _loadingLocatorIndexes.clear();
      _locatorErrorByIndex.clear();
      _selectedIntransitIndex = 0;
      _itemTotalQty = 0.0;
      _lastParsedOrgId = null;
      _lastParsedItemCode = null;
      _lastParsedItemName = null;
    });

    try {
      final orgId = _extractOrgIdFromScan(scanData) ??
          int.tryParse('${_selectedFromDepot!.organizationId}') ??
          0;

      String? itemCode = _extractItemCodeFromScan(scanData);
      String? itemDisplayName = _extractItemDisplayNameFromScan(scanData);

      final st = context.read<ItemQrCubit>().state;
      if (st is ItemQrDataLoaded) {
        itemCode ??= _extractItemCodeFromItemName(st.userBatchQrData.itemname);
      }

      itemCode = itemCode?.trim();
      itemDisplayName = itemDisplayName?.trim();

      if ((itemDisplayName == null || itemDisplayName.isEmpty) &&
          itemCode != null &&
          itemCode.isNotEmpty) {
        itemDisplayName = itemCode;
      }

      _lastParsedOrgId = orgId;
      _lastParsedItemCode = itemCode;
      _lastParsedItemName = itemDisplayName;

      debugPrint("========== AFTER QR PARSE ==========");
      debugPrint("BASE URL        => $_baseUrl");
      debugPrint("PARSED orgId    => $orgId");
      debugPrint("PARSED itemCode => ${itemCode ?? '-'}");
      debugPrint("===================================");

      if (orgId == 0 || itemCode == null || itemCode.isEmpty) {
        setState(() {
          _intransitError =
          "API params missing! orgId=$orgId, itemCode=${itemCode ?? '-'}";
        });
        return;
      }

      final rows = await _fetchIntransit(
        orgId: orgId,
        itemCode: itemCode,
      );

      if (!mounted) return;

      if (rows.isEmpty) {
        setState(() {
          _intransitError = "No intransit item data found.";
          _itemTotalQty = 0.0;
        });
        return;
      }

      for (final r in rows) {
        final k = _rowKey(r);
        _rackEdited[k] ??= r.rackQty;
        _getRackCtrl(r);
        _rackCtrl[k]!.text = _fmtQtyText(_rackEdited[k]!);
      }

      final first = rows.first;
      _scanInventoryItemId = first.inventoryItemId;
      _scanLocatorId = first.rackLocatorId;

      // Selected rack er qty controller e thakbe.
      _goodQtyController.text = _fmtQtyText(_getEditedRackQty(first));

      // Blue card er QTY = selected item-er all rack quantity total.
      final totalItemQty = _calculateItemTotalQty(rows);

      debugPrint("========== ITEM TOTAL QTY ==========");
      debugPrint("ITEM TOTAL QTY => $totalItemQty");
      debugPrint("====================================");

      setState(() {
        _intransitRows = rows;
        _selectedIntransitIndex = 0;
        _itemTotalQty = totalItemQty;
        _lastParsedItemCode = first.itemCode.toString().trim().isNotEmpty
            ? first.itemCode.toString().trim()
            : _lastParsedItemCode;
        _lastParsedItemName = first.itemName.trim().isNotEmpty
            ? "${first.itemCode}-${first.itemName}"
            : _lastParsedItemName;
      });

      // Load Subinventory row-wise using organization + inventory item.
      await _preloadSubinventoryListsForRows();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _intransitError = e.toString();
        _itemTotalQty = 0.0;
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingIntransit = false);
    }
  }

  Future<void> _initChalanBox() async {
    _chalanBox = await Hive.openBox('shipment_items');

    if (_chalanBox.isNotEmpty) {
      try {
        final first = _chalanBox.values.whereType<Map>().cast<Map>().first;
        final sn = (first['shipmentNo'] ?? '').toString().trim();
        if (sn.isNotEmpty) _activeShipmentNo = sn;
      } catch (_) {}
    }

    if (mounted) setState(() => _isBoxReady = true);
  }

  bool _isAdding = false;

  String _fmtQty(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toString();
  }

  String _normKey(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  String? _readAnyKey(Map m, List<String> candidates) {
    final candNorm = candidates.map(_normKey).toList();
    for (final k in m.keys) {
      final kn = _normKey(k.toString());
      final idx = candNorm.indexOf(kn);
      if (idx != -1) return (m[k] ?? '').toString().trim();
    }
    return null;
  }

  Future<String> _fetchShipmentNumber() async {
    final url = _u('/ords/rpro/invtran/Depot_Prod_Transfer');

    final req = http.Request('GET', url);
    req.body = '';
    req.headers.addAll(const {'Accept': 'application/json'});
    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ SHIPMENT GET => $url");
    debugPrint("✅ SHIPMENT BASE URL => $_baseUrl");
    debugPrint(
      "SHIPMENT HTTP ${resp.statusCode} => "
          "${body.length > 500 ? body.substring(0, 500) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception(
        "Depot_Prod_Transfer failed: HTTP ${resp.statusCode} => $body",
      );
    }

    final decoded = _safeJsonDecode(body);

    List list = [];
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map) {
      for (final v in decoded.values) {
        if (v is List) {
          list = v;
          break;
        }
      }
    }

    if (list.isEmpty || list.first is! Map) {
      throw Exception("Shipment response invalid (no list found).");
    }

    final first = Map<String, dynamic>.from(list.first as Map);

    final shipmentNo = _readAnyKey(first, const [
      "Shipment No",
      "SHIPMENT_NO",
      "shipment_no",
      "shipment_number",
      "SHIPMENT_NUMBER",
    ]);

    if (shipmentNo == null || shipmentNo.isEmpty) {
      throw Exception("Shipment No not found in response.");
    }

    return shipmentNo;
  }

  Future<void> _putIntransitShipment({
    required int organizationId,
    required int inventoryItemId,
    required String subinventoryCode,
    required int locatorId,
    required double quantity,
    required String userName,
    required String shipmentNumber,
  }) async {
    final uri = _u(
      '/ords/rpro/invtran/Intransit_shipment',
      query: {
        'p_organization_id': organizationId,
        'p_inventory_item_id': inventoryItemId,
        'p_subinventory_code': subinventoryCode,
        'p_locator_id': locatorId,
        'p_quantity': _fmtQty(quantity),
        'p_user_name': userName,
        'p_lot_number': '',
        'p_shipment_number': shipmentNumber,
      },
    );

    final req = http.Request('PUT', uri);
    req.body = '';
    req.headers.addAll(const {'Accept': 'application/json'});
    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ INTRANSIT NO-LOT PUT => $uri");
    debugPrint("✅ INTRANSIT PUT BASE URL => $_baseUrl");
    debugPrint(
      "INTRANSIT PUT HTTP ${resp.statusCode} => "
          "${body.length > 500 ? body.substring(0, 500) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Intransit PUT failed: HTTP ${resp.statusCode} => $body");
    }
  }

  bool _isExitDeleting = false;
  bool _isDeletingShipmentItems = false;

  Future<bool> _handleWillPop() async {
    if (!_isBoxReady) return true;
    if (_chalanBox.isEmpty) return true;

    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Do you want to go back without submitting???"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: _isExitDeleting
                ? null
                : () async {
              final sn = _resolveShipmentNoForSubmit();

              if (sn == null || sn.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Shipment No not found. Can't delete."),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              setState(() => _isExitDeleting = true);

              try {
                await _deleteIntransitShipmentByShipmentNo(sn);
                await _chalanBox.clear();
                _resetShipmentNo();

                if (mounted) setState(() {});
                Navigator.of(ctx).pop(true);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Delete failed. Not cleared. $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                if (mounted) setState(() => _isExitDeleting = false);
              }
            },
            child: _isExitDeleting
                ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text("Yes"),
          ),
        ],
      ),
    );

    return shouldLeave ?? false;
  }

  // ============================================================
  // SHIPMENT PRINT API HELPERS
  // PDF data source is now SERVER API, not Hive.
  // ============================================================


  // ============================================================
  // PENDING SHIPMENT PDF
  // GET /ords/rpro/invtran/userqr_shipment_print?userid=...
  //
  // Only PRINT_STATUS = 0 shipments are shown.
  // Multiple rows belonging to the same SHIPMENT_NUMBER are grouped
  // into one pending-PDF card.
  // ============================================================

  Future<List<Map<String, dynamic>>> _fetchPendingPrintShipments() async {
    final userId = loggedUser.userId.toString().trim();

    if (userId.isEmpty) {
      throw Exception("Logged-in User ID not found.");
    }

    final uri = _u(
      '/ords/rpro/invtran/userqr_shipment_print',
      query: {
        'userid': userId,
      },
    );

    debugPrint("==========================================");
    debugPrint("🖨️ PENDING SHIPMENT PRINT LIST");
    debugPrint("METHOD  => GET");
    debugPrint("URL     => $uri");
    debugPrint("USER ID => $userId");
    debugPrint("==========================================");

    final response = await http.get(
      uri,
      headers: const {
        'Accept': 'application/json',
      },
    );

    final body = utf8.decode(response.bodyBytes).trim();

    debugPrint(
      "PENDING PRINT HTTP ${response.statusCode} => "
          "${body.length > 3000 ? body.substring(0, 3000) : body}",
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        "Pending print API failed: HTTP ${response.statusCode}",
      );
    }

    final decoded = _safeJsonDecode(body);

    if (decoded is! Map) {
      throw Exception("Invalid pending print response format.");
    }

    final root = Map<String, dynamic>.from(decoded);

    final statusCodeRaw = root['status_code'];
    final int? statusCode = statusCodeRaw is int
        ? statusCodeRaw
        : int.tryParse(statusCodeRaw?.toString() ?? '');

    final message = (root['message'] ?? '').toString().trim();

    if (statusCode != null && statusCode != 200) {
      throw Exception(
        message.isNotEmpty
            ? message
            : "Pending print API returned status_code=$statusCode",
      );
    }

    final rawList = root['user_shipment_data'];

    if (rawList is! List) {
      throw Exception(
        "user_shipment_data not found in pending print response.",
      );
    }

    final allRows = rawList
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    // ------------------------------------------------------------
    // PRINT_STATUS = 0 means pending print.
    // Also keep only SUCCESS transactions when the field is present.
    // ------------------------------------------------------------
    final pendingRows = allRows.where((row) {
      final printStatusRaw = row['PRINT_STATUS'];

      final int? printStatus = printStatusRaw is num
          ? printStatusRaw.toInt()
          : int.tryParse(printStatusRaw?.toString().trim() ?? '');

      final transactionStatus =
      (row['TRANSACTION_STATUS'] ?? '')
          .toString()
          .trim()
          .toUpperCase();

      final bool successful =
          transactionStatus.isEmpty || transactionStatus == 'SUCCESS';

      return printStatus == 0 && successful;
    }).toList();

    if (pendingRows.isEmpty) {
      return <Map<String, dynamic>>[];
    }

    // ------------------------------------------------------------
    // Group rows by shipment number so one shipment appears once
    // even if the shipment contains multiple items.
    // ------------------------------------------------------------
    final grouped = <String, List<Map<String, dynamic>>>{};

    for (final row in pendingRows) {
      final shipmentNo =
      (row['SHIPMENT_NUMBER'] ?? '').toString().trim();

      if (shipmentNo.isEmpty) continue;

      grouped.putIfAbsent(
        shipmentNo,
            () => <Map<String, dynamic>>[],
      );

      grouped[shipmentNo]!.add(row);
    }

    final result = <Map<String, dynamic>>[];

    for (final entry in grouped.entries) {
      final shipmentNo = entry.key;
      final rows = entry.value;

      if (rows.isEmpty) continue;

      final first = rows.first;

      num totalQty = 0;

      for (final row in rows) {
        final qtyRaw = row['SHIPMENT_QTY'];

        final num qty = qtyRaw is num
            ? qtyRaw
            : num.tryParse(qtyRaw?.toString().trim() ?? '') ?? 0;

        totalQty += qty;
      }

      result.add({
        'shipmentNo': shipmentNo,
        'fromOrg': (first['FROM_ORG_CODE'] ?? '-').toString().trim(),
        'toOrg': (first['TO_ORG_CODE'] ?? '-').toString().trim(),
        'transactionDate':
        (first['TRANSACTION_DATE'] ?? '').toString().trim(),
        'itemCount': rows.length,
        'totalQty': totalQty,
        'firstItem':
        (first['ITEM_NAME'] ??
            first['ITEM_DESCRIPTION'] ??
            first['ITEM_CODE'] ??
            '-')
            .toString()
            .trim(),
      });
    }

    // Newer / larger shipment number first.
    result.sort((a, b) {
      final aNo = int.tryParse(a['shipmentNo'].toString()) ?? 0;
      final bNo = int.tryParse(b['shipmentNo'].toString()) ?? 0;
      return bNo.compareTo(aNo);
    });

    debugPrint("✅ PENDING SHIPMENT COUNT => ${result.length}");

    return result;
  }

  String _pendingQtyText(dynamic value) {
    final num qty = value is num
        ? value
        : num.tryParse(value?.toString() ?? '') ?? 0;

    if (qty % 1 == 0) {
      return qty.toInt().toString();
    }

    return qty.toString();
  }

  Widget _pendingInfoChip({
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: Colors.grey.shade700,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pendingShipmentCard({
    required BuildContext sheetContext,
    required Map<String, dynamic> data,
  }) {
    final shipmentNo =
    (data['shipmentNo'] ?? '').toString().trim();

    final fromOrg =
    (data['fromOrg'] ?? '-').toString().trim();

    final toOrg =
    (data['toOrg'] ?? '-').toString().trim();

    final transactionDate =
    (data['transactionDate'] ?? '').toString().trim();

    final itemCount =
        int.tryParse(data['itemCount']?.toString() ?? '') ?? 0;

    final firstItem =
    (data['firstItem'] ?? '-').toString().trim();

    final totalQty = _pendingQtyText(data['totalQty']);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final shipmentNoInt = int.tryParse(shipmentNo);

          if (shipmentNoInt == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Invalid Shipment No: $shipmentNo",
                ),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }

          final userId = loggedUser.userId.toString().trim();

          Navigator.of(sheetContext).pop();

          await Future.delayed(
            const Duration(milliseconds: 150),
          );

          if (!mounted) return;

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IsoShipmentPdfPage20(
                userId: userId,
                shipmentNo: shipmentNoInt,
                initialTarget: PrintTarget.a4,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Shipment #$shipmentNo",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "$fromOrg  →  $toOrg",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey.shade500,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Text(
              //   firstItem.isEmpty ? "-" : firstItem,
              //   maxLines: 2,
              //   overflow: TextOverflow.ellipsis,
              //   style: const TextStyle(
              //     fontSize: 13,
              //     fontWeight: FontWeight.w600,
              //   ),
              // ),
              // const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  // _pendingInfoChip(
                  //   icon: Icons.inventory_2_outlined,
                  //   text: "$itemCount item${itemCount == 1 ? '' : 's'}",
                  // ),
                  // _pendingInfoChip(
                  //   icon: Icons.numbers_rounded,
                  //   text: "Qty $totalQty",
                  // ),
                  if (transactionDate.isNotEmpty)
                    _pendingInfoChip(
                      icon: Icons.schedule_rounded,
                      text: transactionDate,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPendingPrintBottomSheet() async {
    final userId = loggedUser.userId.toString().trim();

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Logged-in User ID not found."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Future<List<Map<String, dynamic>>> pendingFuture =
    _fetchPendingPrintShipments();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.72,
              minChildSize: 0.45,
              maxChildSize: 0.94,
              expand: false,
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          height: 4,
                          width: 44,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            14,
                            8,
                            10,
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.pending_actions_rounded,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                              const SizedBox(width: 11),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Pending Shipment PDF",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      "Tap a shipment to open PDF",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: "Refresh",
                                onPressed: () {
                                  setModalState(() {
                                    pendingFuture =
                                        _fetchPendingPrintShipments();
                                  });
                                },
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                ),
                              ),
                              IconButton(
                                tooltip: "Close",
                                onPressed: () {
                                  Navigator.of(sheetContext).pop();
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          height: 1,
                          color: Colors.grey.shade200,
                        ),
                        Expanded(
                          child:
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: pendingFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(),
                                      SizedBox(height: 12),
                                      Text(
                                        "Loading pending shipment PDFs...",
                                      ),
                                    ],
                                  ),
                                );
                              }

                              if (snapshot.hasError) {
                                final errorText = snapshot.error
                                    .toString()
                                    .replaceFirst(
                                  "Exception: ",
                                  "",
                                );

                                return Center(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.error_outline_rounded,
                                          size: 48,
                                          color: Colors.red.shade400,
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          "Unable to load pending PDF list",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          errorText,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.red.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            setModalState(() {
                                              pendingFuture =
                                                  _fetchPendingPrintShipments();
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.refresh_rounded,
                                          ),
                                          label: const Text("Retry"),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final list =
                                  snapshot.data ??
                                      <Map<String, dynamic>>[];

                              if (list.isEmpty) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.task_alt_rounded,
                                          size: 56,
                                          color: Colors.green.shade500,
                                        ),
                                        const SizedBox(height: 12),
                                        const Text(
                                          "No pending PDF found",
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          "All available shipment PDFs are already processed.",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return ListView.builder(
                                controller: scrollController,
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  12,
                                  14,
                                  24,
                                ),
                                itemCount: list.length,
                                itemBuilder: (context, index) {
                                  return _pendingShipmentCard(
                                    sheetContext: sheetContext,
                                    data: list[index],
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _clearSubmittedUiState() {
    _intransitRows = [];
    _intransitRawRows = [];
    _selectedIntransitIndex = 0;
    _intransitError = null;
    _itemTotalQty = 0.0;
    itemQrData = null;
    _scanInventoryItemId = null;
    _scanLocatorId = null;
    _lastParsedOrgId = null;
    _lastParsedItemCode = null;
    _lastParsedItemName = null;
    _goodQtyController.clear();
    _selectedDemandId = null;

    for (final controller in _rackCtrl.values) {
      controller.dispose();
    }
    for (final controller in _transectQtyCtrl.values) {
      controller.dispose();
    }

    _rackCtrl.clear();
    _rackEdited.clear();
    _transectQtyCtrl.clear();
    _subinventoryListByIndex.clear();
    _selectedSubinventoryByIndex.clear();
    _loadingSubinventoryIndexes.clear();
    _subinventoryErrorByIndex.clear();
    _locatorListByIndex.clear();
    _selectedLocatorIdByIndex.clear();
    _loadingLocatorIndexes.clear();
    _locatorErrorByIndex.clear();
  }

  Future<void> _submitTransfer() async {
    if (_isSubmitting) return;

    if (!_isBoxReady || _chalanBox.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "No items found. Please add items first.",
          ),
        ),
      );
      return;
    }

    if (_selectedToDepot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select To Organization.",
          ),
        ),
      );
      return;
    }

    final snStr = _resolveShipmentNoForSubmit();

    if (snStr == null || snStr.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Shipment No not found. Add at least 1 item first.",
          ),
        ),
      );
      return;
    }

    final snInt = int.tryParse(snStr.trim());

    if (snInt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Invalid Shipment No: $snStr",
          ),
        ),
      );
      return;
    }

    final toOrgId = _selectedToDepot!.organizationId;

    // Always use the currently logged-in user.
    final userId = loggedUser.userId.toString().trim();

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Logged-in User ID not found."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    bool transectCompleted = false;

    try {
      // =====================================================
      // STEP 1: TRANSECT
      // =====================================================
      final transectResponse = await _postTransectShipment(
        shipmentNumber: snInt,
        toOrganizationId: toOrgId,
        userId: userId,
      );

      transectCompleted = true;

      debugPrint("==========================================");
      debugPrint("✅ TRANSECT SUCCESS");
      debugPrint("SHIPMENT NO => $snInt");
      debugPrint("USER ID     => $userId");
      debugPrint("RESPONSE    => $transectResponse");
      debugPrint("==========================================");

      // =====================================================
      // STEP 2: TRANSECT SUCCESS -> CLEAR LOCAL TEMP DATA
      //
      // The PDF page now loads its own data directly from:
      // GET /ords/rpro/invtran/userqr_shipment_print?userid=...
      //
      // Clear Hive first so the already-successful shipment cannot
      // accidentally be transected for a second time.
      // =====================================================
      await _chalanBox.clear();
      _resetShipmentNo();

      if (!mounted) return;

      setState(() {
        _clearSubmittedUiState();
        _isSubmitting = false;
      });

      // =====================================================
      // STEP 3: OPEN API-BASED PDF PAGE
      //
      // IMPORTANT:
      // Do NOT pass `report:` anymore.
      // IsoShipmentPdfPage20 requires userId + shipmentNo and
      // fetches the shipment-print API by itself.
      // =====================================================
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => IsoShipmentPdfPage20(
            userId: userId,
            shipmentNo: snInt,
            initialTarget: PrintTarget.a4,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      if (_isSubmitting) {
        setState(() => _isSubmitting = false);
      }

      var errorMsg = e.toString().trim();

      if (errorMsg.startsWith("Exception: ")) {
        errorMsg = errorMsg
            .replaceFirst("Exception: ", "")
            .trim();
      }

      debugPrint("==========================================");
      debugPrint(
        transectCompleted
            ? "❌ POST-TRANSECT FLOW ERROR"
            : "❌ TRANSECT FAILED",
      );
      debugPrint("TRANSECT COMPLETED => $transectCompleted");
      debugPrint("ERROR => $errorMsg");
      debugPrint("==========================================");

      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            transectCompleted
                ? "Shipment Completed"
                : "Transect Failed",
          ),
          content: Text(
            transectCompleted
                ? "Transect completed successfully, but an error "
                "occurred while opening the PDF page.\n\n$errorMsg"
                : errorMsg,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } finally {
      if (mounted && _isSubmitting) {
        setState(() => _isSubmitting = false);
      }
    }
  }


  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
    debugPrint("✅ FINAL BASE URL FROM CONFIG => $_baseUrl");

    _goodQtyFocus.addListener(() {
      if (!_goodQtyFocus.hasFocus) _applyClampToGoodQty();
    });

    _initChalanBox();
    _fetchUserOrgList();
  }

  @override
  void dispose() {
    _goodQtyController.dispose();
    _goodQtyFocus.dispose();
    for (final c in _rackCtrl.values) {
      c.dispose();
    }
    for (final c in _transectQtyCtrl.values) {
      c.dispose();
    }
    _rackCtrl.clear();
    _rackEdited.clear();
    _transectQtyCtrl.clear();
    _subinventoryListByIndex.clear();
    _selectedSubinventoryByIndex.clear();
    _loadingSubinventoryIndexes.clear();
    _subinventoryErrorByIndex.clear();
    _locatorListByIndex.clear();
    _selectedLocatorIdByIndex.clear();
    _loadingLocatorIndexes.clear();
    _locatorErrorByIndex.clear();
    _subinventoryCache.clear();
    _locatorCache.clear();
    super.dispose();
  }

  Map<String, dynamic> _rawDemandRowAt(int index) {
    if (index < 0 || index >= _intransitRawRows.length) {
      return <String, dynamic>{};
    }
    return _intransitRawRows[index];
  }

  double _readRawQty(
      Map<String, dynamic> row,
      List<String> candidates,
      ) {
    final value = _readAnyKey(row, candidates);
    if (value == null || value.trim().isEmpty) return 0.0;
    return double.tryParse(value.replaceAll(',', '').trim()) ?? 0.0;
  }

  double _requiredQtyAt(int index) {
    return _readRawQty(
      _rawDemandRowAt(index),
      const [
        'required_qty',
        'required quantity',
        'requiredqty',
        'require_qty',
        'demand_qty',
      ],
    );
  }

  double _previousIssueQtyAt(int index) {
    return _readRawQty(
      _rawDemandRowAt(index),
      const [
        'issue_qty',
        'issued_qty',
        'issue quantity',
        'issueqty',
      ],
    );
  }

  TextEditingController _getTransectQtyCtrl(int index) {
    return _transectQtyCtrl.putIfAbsent(
      index,
          () => TextEditingController(text: '0'),
    );
  }

  double _transectQtyAt(int index) {
    final ctrl = _getTransectQtyCtrl(index);
    return double.tryParse(ctrl.text.trim()) ?? 0.0;
  }

  double _calculatedIssueQtyAt(int index) {
    return _previousIssueQtyAt(index) + _transectQtyAt(index);
  }

  double _calculatedPendingQtyAt(int index) {
    // Pending Qty = Required Qty - current calculated Issue Qty.
    return _requiredQtyAt(index) - _calculatedIssueQtyAt(index);
  }

  bool _isSpecialQtyField(String key) {
    final normalized = _normKey(key);
    return const <String>{
      'requiredqty',
      'requiredquantity',
      'requireqty',
      'demandqty',
      'issueqty',
      'issuedqty',
      'issuequantity',
      'pendingqty',
      'pendingquantity',
    }.contains(normalized);
  }

  // These fields are required internally for API calls / calculations,
  // but should not be shown in the demand item UI.
  bool _isHiddenDemandUiField(String key) {
    final normalized = _normKey(key);
    return const <String>{
      'slno',
      'organizationid',
      'organizationcode',
      'toorganizationid',
      'toorganizationcode',
      'demandid',
      'inventoryitemid',

      // Audit/internal fields hidden from UI.
      'createdby',
      'creationdate',
      'lastupdatedby',
      'lastupdatedate',

      // These fields are displayed in the custom top/summary layout,
      // so do not repeat them again inside "All API Data".
      'itemcode',
      'currentstock',
      'subinventory',
      'itemlocator',
    }.contains(normalized);
  }

  String _prettyApiKey(String key) {
    final text = key
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty) return key;
    return text
        .split(' ')
        .map((e) => e.isEmpty
        ? e
        : '${e.substring(0, 1).toUpperCase()}${e.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _apiValueText(dynamic value) {
    if (value == null) return '-';
    if (value is num) {
      return value is double ? _fmtQtyText(value) : value.toString();
    }
    if (value is bool) return value ? 'true' : 'false';
    if (value is Map || value is List) {
      try {
        return jsonEncode(value);
      } catch (_) {
        return value.toString();
      }
    }
    final text = value.toString().trim();
    return text.isEmpty ? '-' : text;
  }

  Widget _quantityBox({
    required String label,
    required double value,
    bool highlight = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: highlight
              ? appTheme.primary.withOpacity(0.08)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value < 0 ? Colors.red.shade300 : Colors.grey.shade300,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              softWrap: true,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _fmtQtyText(value),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: value < 0 ? Colors.red : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryInfoBox({
    required String label,
    required String value,
    IconData? icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: Colors.black54),
              const SizedBox(width: 7),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Colors.black54,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  SelectableText(
                    value.trim().isEmpty ? '-' : value.trim(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rawFieldTile(String key, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              '${_prettyApiKey(key)}:',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: SelectableText(
              _apiValueText(value),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double? _parseNumericValue(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    final text = value.toString().replaceAll(',', '').trim();
    if (text.isEmpty || RegExp(r'^\.+$').hasMatch(text)) return null;
    return double.tryParse(text);
  }

  Widget _intransitTile(IntransitRow r, int index) {
    final bool selected = index == _selectedIntransitIndex;
    final rawRow = _rawDemandRowAt(index);
    final transectCtrl = _getTransectQtyCtrl(index);

    final requiredQty = _requiredQtyAt(index);
    final previousIssueQty = _previousIssueQtyAt(index);
    final transectQty = _transectQtyAt(index);
    final issueQty = previousIssueQty + transectQty;
    final pendingQty = requiredQty - issueQty;
    final availableBeforeTransect = requiredQty - previousIssueQty;

    final itemCodeText =
    (_readAnyKey(rawRow, const ['item_code', 'itemcode']) ??
        r.itemCode.toString())
        .trim();

    final itemDescriptionText =
    (_readAnyKey(rawRow, const [
      'item_description',
      'item description',
      'item_name',
      'item name',
      'description',
    ]) ??
        r.itemName)
        .trim();

    final rawStockValue = _readAnyKey(rawRow, const [
      'current_stock',
      'current stock',
      'currentstock',
      'stock_qty',
      'stock qty',
      'stock',
      'on_hand',
      'onhand',
      'onhand_qty',
      'available_qty',
      'available_stock',
      'quantity',
      'qty',
    ]);
    final parsedCurrentStock = _parseNumericValue(rawStockValue);

    final subinventoryOptions =
        _subinventoryListByIndex[index] ?? const <String>[];
    final subinventoryLoading = _loadingSubinventoryIndexes.contains(index);
    final subinventoryError = _subinventoryErrorByIndex[index];
    final selectedSubinventory = _selectedSubinventoryByIndex[index];
    final validSelectedSubinventory =
    selectedSubinventory != null &&
        subinventoryOptions.contains(selectedSubinventory)
        ? selectedSubinventory
        : null;

    final locatorOptions =
        _locatorListByIndex[index] ?? const <_LocatorOption>[];
    final selectedLocatorId = _selectedLocatorIdByIndex[index];
    final validSelectedLocatorId = selectedLocatorId != null &&
        locatorOptions.any((e) => e.locatorId == selectedLocatorId)
        ? selectedLocatorId
        : null;
    final selectedLocatorOption = _selectedLocatorOptionAt(index);
    final locatorLoading = _loadingLocatorIndexes.contains(index);
    final locatorError = _locatorErrorByIndex[index];

    final uomText =
    (_readAnyKey(rawRow, const [
      'uom',
      'primary_uom_code',
      'primary uom code',
    ]) ??
        r.uom)
        .trim();

    // Always show a numeric Stock value. Literal placeholders such as
    // "..." from an API response are ignored instead of being rendered.
    final displayedStockValue = selectedLocatorOption?.stock ??
        parsedCurrentStock ??
        r.rackQty;
    final displayedStockText = _fmtQtyText(displayedStockValue);

    String cleanDescription = itemDescriptionText;
    if (itemCodeText.isNotEmpty) {
      cleanDescription = cleanDescription
          .replaceFirst(RegExp('^\\s*${RegExp.escape(itemCodeText)}\\s*[-:]\\s*'), '')
          .trim();
    }

    final bool transectQtyHasError = transectQty < 0 ||
        (transectQty > availableBeforeTransect && availableBeforeTransect >= 0);

    Widget compactMeta({
      required String label,
      required String value,
      TextAlign align = TextAlign.left,
    }) {
      return Expanded(
        child: RichText(
          softWrap: true,
          textAlign: align,
          text: TextSpan(
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
              height: 1.25,
            ),
            children: [
              TextSpan(
                text: '$label: ',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              TextSpan(
                text: value.trim().isEmpty ? '-' : value.trim(),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: () {
        _applyClampToGoodQty();

        setState(() {
          _selectedIntransitIndex = index;
          _scanInventoryItemId = r.inventoryItemId;
          _scanLocatorId = _selectedLocatorIdByIndex[index];

          final v = _getEditedRackQty(r);
          _goodQtyController.text = _fmtQtyText(v);
          _itemTotalQty = _calculateItemTotalQty(
            _intransitRows
                .where((row) => row.inventoryItemId == r.inventoryItemId)
                .toList(),
          );
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
        decoration: BoxDecoration(
          color: selected
              ? appTheme.primary.withOpacity(0.035)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? appTheme.primary.withOpacity(0.75)
                : Colors.grey.shade300,
            width: selected ? 1.35 : 0.9,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 5,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------------------------------------------------------
            // TOP: Item Code + Item Description
            // ----------------------------------------------------------
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: appTheme.primary.withOpacity(0.09),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    itemCodeText.isEmpty ? '-' : itemCodeText,
                    softWrap: true,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      color: appTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    cleanDescription.isEmpty ? '-' : cleanDescription,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 5),
                  Icon(
                    Icons.check_circle_rounded,
                    color: appTheme.primary,
                    size: 17,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // ----------------------------------------------------------
            // Row 2: Subinventory + Locator dropdown
            // Locator data depends on selected Subinventory.
            // ----------------------------------------------------------
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: validSelectedSubinventory,
                    isExpanded: true,
                    menuMaxHeight: 320,
                    decoration: InputDecoration(
                      labelText: 'Subinventory',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      suffixIcon: subinventoryLoading
                          ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                          : null,
                    ),
                    hint: Text(
                      subinventoryLoading
                          ? 'Loading...'
                          : subinventoryOptions.isEmpty
                          ? 'No data'
                          : 'Select',
                      overflow: TextOverflow.ellipsis,
                    ),
                    items: subinventoryOptions
                        .map(
                          (subinventory) => DropdownMenuItem<String>(
                        value: subinventory,
                        child: Text(
                          subinventory,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: subinventoryLoading ||
                        subinventoryOptions.isEmpty
                        ? null
                        : (value) async {
                      setState(() {
                        _selectedSubinventoryByIndex[index] = value;
                        _selectedIntransitIndex = index;
                        _scanInventoryItemId = r.inventoryItemId;
                        _scanLocatorId = null;

                        // Subinventory changed, so old Locator is no longer valid.
                        _locatorListByIndex.remove(index);
                        _selectedLocatorIdByIndex.remove(index);
                        _locatorErrorByIndex.remove(index);
                        _loadingLocatorIndexes.remove(index);
                      });

                      if (value != null && value.trim().isNotEmpty) {
                        await _fetchLocatorListForRow(index, force: true);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: validSelectedLocatorId,
                    isExpanded: true,
                    menuMaxHeight: 320,
                    decoration: InputDecoration(
                      labelText: 'Locator',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      suffixIcon: locatorLoading
                          ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                          : null,
                    ),
                    hint: Text(
                      validSelectedSubinventory == null
                          ? 'Select Subinventory first'
                          : locatorLoading
                          ? 'Loading...'
                          : locatorOptions.isEmpty
                          ? 'No locator'
                          : 'Select',
                      overflow: TextOverflow.ellipsis,
                    ),
                    items: locatorOptions
                        .map(
                          (locator) => DropdownMenuItem<int>(
                        value: locator.locatorId,
                        child: Text(
                          locator.label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: locatorLoading || locatorOptions.isEmpty
                        ? null
                        : (value) {
                      setState(() {
                        _selectedLocatorIdByIndex[index] = value;
                        _selectedIntransitIndex = index;
                        _scanInventoryItemId = r.inventoryItemId;
                        _scanLocatorId = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            if (subinventoryError != null &&
                subinventoryError.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subinventoryError,
                style: const TextStyle(fontSize: 11.5, color: Colors.red),
              ),
            ],

            if (locatorError != null && locatorError.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                locatorError,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
            ],
            const SizedBox(height: 8),

            // ----------------------------------------------------------
            // Required / Issue / Pending in one compact row
            // ----------------------------------------------------------
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _quantityBox(
                    label: 'Req Qty',
                    value: requiredQty,
                  ),
                  const SizedBox(width: 5),
                  _quantityBox(
                    label: 'Issue Qty',
                    value: issueQty,
                    highlight: true,
                  ),
                  const SizedBox(width: 5),
                  _quantityBox(
                    label: 'Pend Qty',
                    value: pendingQty,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // ----------------------------------------------------------
            // Transect Quantity + Stock in the same row.
            // ISSUE_QTY = Previous ISSUE_QTY + TRANSECT_QTY
            // PENDING_QTY = REQUIRED_QTY - ISSUE_QTY
            // ----------------------------------------------------------
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: transectCtrl,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [_qtyFormatter],
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Transect Quantity',
                        labelStyle: const TextStyle(fontSize: 16),
                        floatingLabelStyle: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: appTheme.primary,
                        ),
                        isDense: false,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        suffixText: uomText.isEmpty ? '-' : uomText,
                        suffixStyle: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: appTheme.primary,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: BorderSide(
                            color: transectQtyHasError
                                ? Colors.red.shade400
                                : Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: BorderSide(
                            color: transectQtyHasError
                                ? Colors.red.shade400
                                : appTheme.primary,
                            width: 1.3,
                          ),
                        ),
                      ),
                      onTap: () {
                        if (_selectedIntransitIndex != index) {
                          setState(() {
                            _selectedIntransitIndex = index;
                            _scanInventoryItemId = r.inventoryItemId;
                            _scanLocatorId = _selectedLocatorIdByIndex[index];
                          });
                        }
                      },
                      onChanged: (_) {
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stock',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$displayedStockText${uomText.isEmpty ? '' : ' $uomText'}',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (transectQtyHasError) ...[
              const SizedBox(height: 3),
              Text(
                transectQty < 0
                    ? 'Transect quantity cannot be negative.'
                    : 'Maximum: ${_fmtQtyText(availableBeforeTransect)} ${uomText.isEmpty ? '' : uomText}',
                softWrap: true,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Row(
      children: [
        Expanded(
          child: Text(
            k,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Text(
            v,
            textAlign: TextAlign.right,
            softWrap: true,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value ?? "-",
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text("inv22${widget.fromName}"),
          actions: [
            IconButton(
              tooltip: "Pending Shipment PDF",
              onPressed: _showPendingPrintBottomSheet,
              icon: const Icon(
                  color: Colors.green,
                  Icons.print_outlined//pending_actions_rounded,
              ),
            ),
          ],
        ),
        body: !_isBoxReady
            ? const Center(child: CircularProgressIndicator())
            : BlocListener<ItemQrCubit, ItemQrState>(
          listener: (context, state) {
            if (state is ItemQrDataError) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Unable to Get Item QR Data"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              15,
              10,
              15,
              MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomDropdownSearch<DepotModel>(
                      hintText: "Select From Organization",
                      value: _selectedFromDepot,
                      enabled: !_isLoadingDepot &&
                          _depotList.isNotEmpty &&
                          !_hasChalanItems,
                      items: _depotList
                          .where((d) =>
                      d.organizationId !=
                          _selectedToDepot?.organizationId)
                          .toList(),
                      onChanged: (value) async {
                        if (value == null) return;

                        setState(() {
                          _selectedFromDepot = value;

                          if (_selectedToDepot?.organizationId ==
                              value.organizationId) {
                            _selectedToDepot = null;
                          }

                          _selectedDemandId = null;
                          _demandIdList = <int>[];
                          _demandIdError = null;

                          _subinventoryListByIndex.clear();
                          _selectedSubinventoryByIndex.clear();
                          _loadingSubinventoryIndexes.clear();
                          _subinventoryErrorByIndex.clear();
                          _subinventoryCache.clear();
                          _locatorCache.clear();

                          _clearDemandLoadedUi();
                        });

                        await _fetchDemandIdList();
                      },
                      validator: (value) {
                        if (value == null) {
                          return "Please Select From Organization";
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomDropdownSearch<DepotModel>(
                      hintText: "Select to Organization",
                      value: _selectedToDepot,
                      enabled: !_isLoadingDepot &&
                          _depotList.isNotEmpty &&
                          !_hasChalanItems,
                      items: _depotList
                          .where((d) =>
                      d.organizationId !=
                          _selectedFromDepot?.organizationId)
                          .toList(),
                      onChanged: (value) async {
                        if (value == null) return;

                        if (_hasChalanItems) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Already items added. Can't change To Organization.",
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        setState(() {
                          _selectedToDepot = value;

                          if (_selectedFromDepot?.organizationId ==
                              value.organizationId) {
                            _selectedFromDepot = null;
                          }

                          _tripList = [];
                          _selectedTrip = null;
                          _tripError = null;

                          _selectedDemandId = null;
                          _demandIdList = <int>[];
                          _demandIdError = null;

                          _subinventoryListByIndex.clear();
                          _selectedSubinventoryByIndex.clear();
                          _loadingSubinventoryIndexes.clear();
                          _subinventoryErrorByIndex.clear();
                          _subinventoryCache.clear();
                          _locatorCache.clear();

                          _clearDemandLoadedUi();
                        });

                        await _fetchTripList();
                        await _fetchDemandIdList();
                      },
                      validator: (value) {
                        if (value == null) {
                          return "Please Select Organization";
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: CustomDropdownSearch<LotTrnDatum>(
                  hintText: "Select Trip (Optional)",
                  value: _selectedTrip,
                  enabled: !_isLoadingTrip &&
                      !_hasChalanItems &&
                      _tripList.isNotEmpty,
                  items: _tripList,
                  onChanged: (value) {
                    setState(() => _selectedTrip = value);
                  },
                  validator: (_) => null,
                ),
              ),

              if (_isLoadingTrip)
                const Padding(
                  padding: EdgeInsets.only(top: 6.0),
                  child: Text(
                    "Loading trip list...",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),

              if (_tripError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    "Trip error: $_tripError",
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),

              if (_isLoadingDepot)
                const Padding(
                  padding: EdgeInsets.only(top: 6.0),
                  child: Text(
                    "Loading depot list...",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              if (_depotError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    "Depot error: $_depotError",
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),

              const SizedBox(height: 12),

              LayoutBuilder(
                builder: (context, constraints) {
                  final bool demandEnabled = !_hasChalanItems &&
                      !_isLoadingIntransit &&
                      !_isLoadingDemandIds &&
                      _selectedFromDepot != null &&
                      _selectedToDepot != null &&
                      _demandIdList.isNotEmpty;

                  return DropdownMenu<int>(
                    key: ValueKey(
                      'demand_${_selectedFromDepot?.organizationId}_'
                          '${_selectedToDepot?.organizationId}_'
                          '${_demandIdList.length}',
                    ),
                    width: constraints.maxWidth,
                    enabled: demandEnabled,
                    initialSelection: _selectedDemandId != null &&
                        _demandIdList.contains(_selectedDemandId)
                        ? _selectedDemandId
                        : null,
                    enableFilter: true,
                    enableSearch: true,
                    requestFocusOnTap: true,
                    hintText: _selectedFromDepot == null ||
                        _selectedToDepot == null
                        ? 'Select From & To Organization first'
                        : _isLoadingDemandIds
                        ? 'Loading Demand IDs...'
                        : _demandIdList.isEmpty
                        ? 'No Demand ID found'
                        : 'Search / Select Demand ID',
                    label: const Text('Demand ID'),
                    leadingIcon: const Icon(Icons.assignment_outlined),
                    trailingIcon: _isLoadingDemandIds
                        ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                        : const Icon(Icons.search_rounded),
                    dropdownMenuEntries: _demandIdList
                        .map(
                          (id) => DropdownMenuEntry<int>(
                        value: id,
                        label: id.toString(),
                      ),
                    )
                        .toList(),
                    onSelected: demandEnabled
                        ? (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedDemandId = value;
                        _clearDemandLoadedUi();
                      });
                    }
                        : null,
                  );
                },
              ),

              if (_demandIdError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _demandIdError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _hasChalanItems ||
                      _isLoadingIntransit ||
                      _isLoadingDemandIds ||
                      _selectedDemandId == null
                      ? null
                      : _loadDemandItems,
                  icon: _isLoadingIntransit
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.cloud_download_outlined),
                  label: Text(
                    _isLoadingIntransit
                        ? "Loading Demand Items..."
                        : "Load Demand Items",

                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Builder(
                builder: (context) {
                  if (_isLoadingIntransit && _intransitRows.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: appTheme.primary.withOpacity(0.12),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Expanded(child: Text("Loading demand item list...")),
                        ],
                      ),
                    );
                  }

                  if (_intransitError != null && _intransitRows.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.red.withOpacity(0.08),
                        border: Border.all(
                          color: Colors.red.withOpacity(0.20),
                        ),
                      ),
                      child: Text(
                        _intransitError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (_intransitRows.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _intransitRows.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) =>
                        _intransitTile(_intransitRows[i], i),
                  );
                },
              ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_isAdding) return;

                    if (_intransitRows.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                          Text("Demand item list empty. Load Demand ID again."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    _applyClampToGoodQty();

                    final picked =
                    _intransitRows[_selectedIntransitIndex];
                    final itemNameToStore = picked.itemName.trim().isNotEmpty
                        ? "${picked.itemCode}-${picked.itemName}"
                        : picked.itemCode.toString();

                    final selectedIndex = _selectedIntransitIndex;
                    final previousIssueQty =
                    _previousIssueQtyAt(selectedIndex);
                    final requiredQty = _requiredQtyAt(selectedIndex);
                    final pendingBeforeTransect =
                        requiredQty - previousIssueQty;
                    final transectQty = _transectQtyAt(selectedIndex);
                    final calculatedIssueQty =
                        previousIssueQty + transectQty;
                    final calculatedPendingQty =
                        requiredQty - calculatedIssueQty;

                    if (transectQty <= 0.0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Transect Quantity must be > 0"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    if (pendingBeforeTransect < 0 ||
                        transectQty > pendingBeforeTransect) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Transect Quantity cannot be greater than Pending Quantity "
                                "(${_fmtQtyText(pendingBeforeTransect)}).",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final subinv =
                    (_selectedSubinventoryByIndex[selectedIndex] ?? '')
                        .trim();

                    if (subinv.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Please select Subinventory for this item.",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final selectedLocator =
                    _selectedLocatorOptionAt(selectedIndex);

                    if (selectedLocator == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Please select Locator for this item.",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final orgIdToSend = (picked.organizationId != 0)
                        ? picked.organizationId
                        : (_selectedFromDepot?.organizationId ?? 0);

                    if (orgIdToSend == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Organization ID not found."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    setState(() => _isAdding = true);

                    try {
                      final shipmentNo = await _getOrCreateShipmentNo();

                      await _putIntransitShipment(
                        organizationId: orgIdToSend,
                        inventoryItemId: picked.inventoryItemId,
                        subinventoryCode: subinv,
                        locatorId: selectedLocator.locatorId,
                        quantity: transectQty,
                        userName: loggedUser.userId.toString(),
                        shipmentNumber: shipmentNo,
                      );

                      final tripNo = (_selectedTrip?.tripNo ??
                          _selectedTrip?.trip ??
                          "")
                          .toString()
                          .trim();
                      final tripName =
                      (_selectedTrip?.trip ?? "").toString().trim();
                      final driverId = (_selectedTrip?.driverId ?? "")
                          .toString()
                          .trim();

                      final mapToStore = {
                        'itemname': itemNameToStore,
                        'custname': null,
                        'goodQty': transectQty,
                        'requiredQty': requiredQty,
                        'previousIssueQty': previousIssueQty,
                        'transectQty': transectQty,
                        'issueQty': calculatedIssueQty,
                        'pendingQty': calculatedPendingQty,
                        'inventoryItemId': picked.inventoryItemId,
                        'locatorId': selectedLocator.locatorId,
                        'locatorName': selectedLocator.label,
                        'subinventory': subinv,
                        'shipmentNo': shipmentNo,
                        'orgId': orgIdToSend,
                        'uom': picked.uom,
                        'tripNo': tripNo,
                        'tripName': tripName,
                        'driverId': driverId,
                      };

                      await _chalanBox.add(mapToStore);
                      if (mounted) setState(() {});

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Added successfully. Shipment No: $shipmentNo",
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Add failed: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isAdding = false);
                    }
                  },
                  child: Text(
                    "Add",
                    style: textTheme.bodyMedium!
                        .copyWith(color: appTheme.white),
                  ),
                ),
              ),

              const SizedBox(height: 12),



              ValueListenableBuilder<Box>(
                valueListenable: _chalanBox.listenable(),
                builder: (context, box, _) {
                  if (box.isEmpty) {
                    return const Center(child: Text("No items added"));
                  }

                  final items = box.values.toList().cast<Map>();
                  final shipmentNo = _resolveShipmentNoForSubmit();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.20),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_shipping_outlined,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Current Shipment",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    shipmentNo == null || shipmentNo.trim().isEmpty
                                        ? "-"
                                        : shipmentNo,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${items.length} item${items.length > 1 ? 's' : ''} added",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 40,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: _isDeletingShipmentItems
                                    ? null
                                    : _deleteCurrentShipmentItems,
                                icon: _isDeletingShipmentItems
                                    ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                    : const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                ),
                                label: Text(
                                  _isDeletingShipmentItems
                                      ? "Deleting..."
                                      : "Delete",
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final data = items[i];
                          final itemName = (data['itemname'] as String?) ?? "-";
                          final goodQty = (data['goodQty'] ?? "-").toString();
                          final locatorName =
                          (data['locatorName'] ?? "").toString();
                          final uom =
                          (data['uom'] ?? data['UOM'] ?? '-').toString();

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.65),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  itemName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (locatorName.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    "Locator: $locatorName",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                _buildInfoTile(
                                  "QTY",
                                  "$goodQty $uom",
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: _isSubmitting ? null : _submitTransfer,
                  child: _isSubmitting
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text(
                    'Transect',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
