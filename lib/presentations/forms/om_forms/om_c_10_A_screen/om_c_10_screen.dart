//
//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import '../../../../app_data/models/depot_model.dart';
// import '../../../../common_widgets/custom_dropdown_search.dart';
// import 'bloc/shipment_item_bloc.dart';
// import 'bloc/widgets/iso_shipment_print.dart';
// import 'models/in_transit_row.dart';
// import 'models/lot_trn_datum.dart';
//
// class OmC10AScreen extends StatelessWidget {
//   const OmC10AScreen({super.key, required this.fromName});
//   static const String routeName = "OM-C-10-SCREEN";
//   static const String routePath = "/OM-C-10-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (_) => ItemQrCubit()),
//         BlocProvider(create: (_) => ShipmentItemBloc(getService())),
//       ],
//       child: OmC10ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OmC10ScreenBody extends StatefulWidget {
//   const OmC10ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OmC10ScreenBody> createState() => _OmC10ScreenBodyState();
// }
//
// class _OmC10ScreenBodyState extends State<OmC10ScreenBody> {
//   final TextEditingController _goodQtyController = TextEditingController();
//
//   // ✅ smooth typing helpers
//   final FocusNode _goodQtyFocus = FocusNode();
//
//   static final TextInputFormatter _qtyFormatter =
//   FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}$'));
//
//   double? _tryParseQty(String s) {
//     final t = s.trim();
//     if (t.isEmpty) return null;
//     return double.tryParse(t);
//   }
//
//   // nice format (12.0 => 12)
//   String _fmtQtyText(double v) {
//     if (v % 1 == 0) return v.toInt().toString();
//     return v.toString();
//   }
//
//   void _applyClampToGoodQty() {
//     if (_intransitRows.isEmpty) return;
//
//     final picked = _intransitRows[_selectedIntransitIndex];
//     final k = _rowKey(picked);
//
//     final parsed =
//         _tryParseQty(_goodQtyController.text) ?? (_rackEdited[k] ?? picked.rackQty);
//
//     final clamped = parsed.clamp(0.0, picked.rackQty).toDouble();
//     _rackEdited[k] = clamped;
//
//     // ✅ sync rack controller also
//     final rackCtrl = _getRackCtrl(picked);
//     final rackTxt = _fmtQtyText(clamped);
//     if (rackCtrl.text.trim() != rackTxt) {
//       rackCtrl.value = rackCtrl.value.copyWith(
//         text: rackTxt,
//         selection: TextSelection.collapsed(offset: rackTxt.length),
//         composing: TextRange.empty,
//       );
//     }
//
//     final txt = _fmtQtyText(clamped);
//     if (_goodQtyController.text.trim() != txt) {
//       _goodQtyController.value = _goodQtyController.value.copyWith(
//         text: txt,
//         selection: TextSelection.collapsed(offset: txt.length),
//         composing: TextRange.empty,
//       );
//     }
//   }
//
//
//
//
//   // =========================
// // ✅ Trip dropdown state
// // =========================
//   List<LotTrnDatum> _tripList = [];
//   LotTrnDatum? _selectedTrip;
//   bool _isLoadingTrip = false;
//   String? _tripError;
//
//
//
//   String _tripLabel(LotTrnDatum t) {
//     final tripNo = (t.tripNo ?? "").toString().trim();
//     final trip = (t.trip ?? "").toString().trim();
//     final driverId = (t.driverId ?? "").toString().trim();
//
//     // UI label: "TRIP_NO - Trip (Driver: ...)"
//     final left = tripNo.isNotEmpty ? tripNo : (trip.isNotEmpty ? trip : "-");
//     final mid = trip.isNotEmpty ? " - $trip" : "";
//     final right = driverId.isNotEmpty ? " (Driver: $driverId)" : "";
//     return "$left$mid$right";
//   }
//
//   Future<void> _fetchTripList() async {
//     if (!mounted) return;
//
//     // To org select না থাকলে empty
//     if (_selectedToDepot == null) {
//       setState(() {
//         _tripList = [];
//         _selectedTrip = null;
//         _tripError = null;
//         _isLoadingTrip = false;
//       });
//       return;
//     }
//
//     setState(() {
//       _isLoadingTrip = true;
//       _tripError = null;
//       _tripList = [];
//       _selectedTrip = null;
//     });
//
//     try {
//       final url = Uri.parse("$_egoBase/ords/rpro/invtran/Depot_Prod_Transfer");
//
//       final req = http.Request('POST', url);
//       req.headers.addAll(const {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       });
//
//       // curl এ body দেয়া নেই—তাই safe ভাবে {} পাঠাচ্ছি
//       req.body = jsonEncode({});
//
//       req.followRedirects = true;
//       req.maxRedirects = 3;
//
//       final resp = await req.send();
//       final body = await resp.stream.bytesToString();
//
//       debugPrint("✅ TRIP LIST POST => $url");
//       debugPrint("TRIP LIST HTTP ${resp.statusCode} => "
//           "${body.length > 500 ? body.substring(0, 500) : body}");
//
//       if (resp.statusCode < 200 || resp.statusCode >= 300) {
//         throw Exception("Trip API failed: HTTP ${resp.statusCode} => $body");
//       }
//
//       final decoded = _safeJsonDecode(body);
//
//       Map<String, dynamic> map;
//       if (decoded is Map) {
//         map = Map<String, dynamic>.from(decoded);
//       } else if (decoded is List) {
//         // যদি সরাসরি list দেয়
//         map = {"lot_trn_data": decoded};
//       } else {
//         throw Exception("Invalid trip response format");
//       }
//
//       final parsed = TripNo.fromJson(map);
//       final list = (parsed.lotTrnData ?? [])
//           .where((e) => (e.tripNo ?? e.trip ?? "").toString().trim().isNotEmpty)
//           .toList();
//
//       list.sort((a, b) =>
//           (a.tripNo ?? a.trip ?? "").toString().compareTo((b.tripNo ?? b.trip ?? "").toString()));
//
//       if (!mounted) return;
//       setState(() {
//         _tripList = list;
//         _selectedTrip = list.isNotEmpty ? list.first : null; // চাইলে auto-select
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _tripError = e.toString());
//     } finally {
//       if (!mounted) return;
//       setState(() => _isLoadingTrip = false);
//     }
//   }
//
//
//
//
//
//
//
//
//   late UserInfoModel loggedUser;
//   UserBatchQrData? itemQrData;
//
//   List<DepotModel> _depotList = [];
//   DepotModel? _selectedFromDepot;
//   DepotModel? _selectedToDepot;
//   bool _isLoadingDepot = false;
//   String? _depotError;
//
//   late Box _chalanBox;
//   bool _isBoxReady = false;
//   bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;
//
//   // DI AppConfig
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final safePath = path.startsWith('/') ? path : '/$path';
//     final uri = Uri.parse("$_baseUrl$safePath");
//     if (query == null) return uri;
//     return uri.replace(
//       queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
//     );
//   }
//
//   // QR extracted values
//   int? _scanInventoryItemId;
//   int? _scanLocatorId;
//
//   // Intransit UI state
//   bool _isLoadingIntransit = false;
//   String? _intransitError;
//   List<IntransitRow> _intransitRows = [];
//   int _selectedIntransitIndex = 0;
//
//   // Editable RackQty per row
//   final Map<String, TextEditingController> _rackCtrl = {};
//   final Map<String, double> _rackEdited = {};
//
//   String _rowKey(IntransitRow r) => '${r.inventoryItemId}_${r.rackLocatorId}';
//
//   TextEditingController _getRackCtrl(IntransitRow r) {
//     final k = _rowKey(r);
//     if (_rackCtrl.containsKey(k)) return _rackCtrl[k]!;
//     final c = TextEditingController(text: r.rackQty.toString());
//     _rackCtrl[k] = c;
//     return c;
//   }
//
//   double _getEditedRackQty(IntransitRow r) {
//     final k = _rowKey(r);
//     return _rackEdited[k] ?? r.rackQty;
//   }
//
//   // =========================
//   // ✅ ShipmentNo Cache
//   // =========================
//   String? _activeShipmentNo;
//
//   void _resetShipmentNo() {
//     _activeShipmentNo = null;
//   }
//
//   static const String _egoBase = "https://ego.rflgroupbd.com:8077";
//
//   Future<void> _deleteIntransitShipmentByShipmentNo(String shipmentNo) async {
//     final uri = Uri.parse("$_egoBase/ords/rpro/invtran/Intransit_shipment")
//         .replace(queryParameters: {
//       'p_shipment_number': shipmentNo.trim(),
//     });
//
//     final req = http.Request('DELETE', uri);
//     req.body = '';
//     req.headers.addAll(const {'Accept': 'application/json'});
//     req.followRedirects = true;
//     req.maxRedirects = 3;
//
//     final resp = await req.send();
//     final body = await resp.stream.bytesToString();
//
//     debugPrint("✅ INTRANSIT DELETE => $uri");
//     debugPrint("DELETE HTTP ${resp.statusCode} => "
//         "${body.length > 500 ? body.substring(0, 500) : body}");
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("Delete failed: HTTP ${resp.statusCode} => $body");
//     }
//   }
//
//   bool _isSubmitting = false;
//
//   /// ✅ submit এ নতুন shipment create করবে না—শুধু cache/box থেকে নেবে
//   String? _resolveShipmentNoForSubmit() {
//     final cached = _activeShipmentNo?.trim();
//     if (cached != null && cached.isNotEmpty) return cached;
//
//     if (_isBoxReady && _chalanBox.isNotEmpty) {
//       try {
//         final first = _chalanBox.values.whereType<Map>().cast<Map>().first;
//         final sn = (first['shipmentNo'] ?? '').toString().trim();
//         if (sn.isNotEmpty) return sn;
//       } catch (_) {}
//     }
//     return null;
//   }
//
//   Future<Map<String, dynamic>> _postTransectShipment({
//     required int shipmentNumber,
//     required int toOrganizationId,
//     required String userId,
//   }) async {
//     final uri = Uri.parse("$_egoBase/ords/rpro/invtran/Intransit_shipment");
//
//     final payload = {
//       "P_SHIPMENT_NUMBER": shipmentNumber,
//       "P_T_ORGANIZATION_ID": toOrganizationId,
//       "p_userid": userId,
//     };
//
//     final req = http.Request('POST', uri);
//     req.headers.addAll(const {
//       'Content-Type': 'application/json',
//       'Accept': 'application/json',
//     });
//     req.body = jsonEncode(payload);
//
//     req.followRedirects = true;
//     req.maxRedirects = 3;
//
//     final resp = await req.send();
//     final body = await resp.stream.bytesToString();
//
//     debugPrint("✅ TRANSECT POST => $uri");
//     debugPrint("PAYLOAD => $payload");
//     debugPrint("TRANSECT HTTP ${resp.statusCode} => "
//         "${body.length > 500 ? body.substring(0, 500) : body}");
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("Transect failed: HTTP ${resp.statusCode} => $body");
//     }
//
//     final decoded = _safeJsonDecode(body);
//     if (decoded is Map) return Map<String, dynamic>.from(decoded);
//     return {"raw": decoded};
//   }
//
//   Future<String> _getOrCreateShipmentNo() async {
//     if (_activeShipmentNo != null && _activeShipmentNo!.trim().isNotEmpty) {
//       return _activeShipmentNo!;
//     }
//
//     if (_isBoxReady && _chalanBox.isNotEmpty) {
//       try {
//         final first = _chalanBox.values.whereType<Map>().cast<Map>().first;
//         final sn = (first['shipmentNo'] ?? '').toString().trim();
//         if (sn.isNotEmpty) {
//           _activeShipmentNo = sn;
//           return sn;
//         }
//       } catch (_) {}
//     }
//
//     final sn = await _fetchShipmentNumber();
//     if (mounted) {
//       setState(() => _activeShipmentNo = sn);
//     } else {
//       _activeShipmentNo = sn;
//     }
//     return sn;
//   }
//
//   // =========================
//   // QR parsing helpers
//   // =========================
//   List<String> _scanLines(String scan) {
//     return scan
//         .split(RegExp(r'[\r\n]+'))
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//   }
//
//   bool _isDigits(String s) => RegExp(r'^\d+$').hasMatch(s);
//
//   int? _extractInventoryItemIdFromScan(String scan) {
//     final mJson = RegExp(r'"inventoryItemId"\s*:\s*(\d+)', caseSensitive: false)
//         .firstMatch(scan);
//     if (mJson != null) return int.tryParse(mJson.group(1)!);
//
//     final mText = RegExp(
//       r'(inventoryItemId|inventory_item_id)\s*[:=]\s*(\d+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (mText != null) return int.tryParse(mText.group(2)!);
//
//     final lines = _scanLines(scan);
//     if (lines.length >= 5 && _isDigits(lines[3]) && lines[4].contains('-')) {
//       return int.tryParse(lines[3]);
//     }
//     for (int i = 0; i < lines.length - 1; i++) {
//       if (_isDigits(lines[i]) && lines[i + 1].contains('-')) {
//         return int.tryParse(lines[i]);
//       }
//     }
//     return null;
//   }
//
//   int? _extractLocatorIdFromScan(String scan) {
//     final mJson = RegExp(r'"locatorId"\s*:\s*(\d+)', caseSensitive: false)
//         .firstMatch(scan);
//     if (mJson != null) return int.tryParse(mJson.group(1)!);
//
//     final mText = RegExp(
//       r'(locatorId|locator_id|locator|flocator)\s*[:=]\s*(\d+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (mText != null) return int.tryParse(mText.group(2)!);
//
//     final lines = _scanLines(scan);
//     final idx = lines.lastIndexWhere((l) => l.toLowerCase().contains('locator'));
//     if (idx != -1) {
//       for (int i = idx + 1; i < lines.length; i++) {
//         if (_isDigits(lines[i])) return int.tryParse(lines[i]);
//       }
//     }
//
//     final digitLines = lines.where(_isDigits).toList();
//     if (digitLines.isNotEmpty) return int.tryParse(digitLines.last);
//
//     return null;
//   }
//
//   String? _extractItemCodeFromScan(String scan) {
//     final m1 = RegExp(
//       r'(item_code|itemcode|p_item_code)\s*[:=]\s*([0-9]{6,})',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (m1 != null) return m1.group(2);
//
//     final m2 =
//     RegExp(r'([0-9]{8,12})\s*-\s*', caseSensitive: false).firstMatch(scan);
//     if (m2 != null) return m2.group(1);
//
//     final lines = _scanLines(scan);
//     for (final l in lines) {
//       if (RegExp(r'^\d{8,12}$').hasMatch(l)) return l;
//     }
//     return null;
//   }
//
//   String? _extractItemCodeFromItemName(String? itemName) {
//     if (itemName == null) return null;
//     final m = RegExp(r'^\s*(\d{3,})\s*-\s*').firstMatch(itemName);
//     return m?.group(1);
//   }
//
//   bool _looksLikeLotNo(String? v) {
//     if (v == null) return false;
//     final s = v.trim();
//     if (s.isEmpty) return false;
//     if (s.length < 6) return false;
//     if (!RegExp(r'\d').hasMatch(s)) return false;
//     if (RegExp(r'^(tetrapack|tetra|pack)$', caseSensitive: false).hasMatch(s)) {
//       return false;
//     }
//     return true;
//   }
//
//   String? _extractLotNoFromScan(String scan) {
//     final m1 = RegExp(
//       r'(p_lot_number|lot_number|lot\s*no|lotno|lot|batch|p_itemlotno)\s*[:=]\s*([A-Za-z0-9\.\-_]+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (m1 != null) {
//       final v = m1.group(2)?.trim();
//       if (_looksLikeLotNo(v)) return v;
//     }
//
//     final lines = _scanLines(scan);
//
//     for (final l in lines) {
//       final lower = l.toLowerCase();
//       if (!lower.contains('lot')) continue;
//
//       final m = RegExp(
//         r'lot\s*(?:no|number)?\s*[:#\-]?\s*([A-Za-z0-9\.\-_]+)',
//         caseSensitive: false,
//       ).firstMatch(l);
//
//       final v = m?.group(1)?.trim();
//       if (_looksLikeLotNo(v)) return v;
//     }
//
//     final candidates = <String>[];
//     final tokenRe = RegExp(r'\b[A-Za-z][A-Za-z0-9\.\-_]{5,}\b');
//     for (final l in lines) {
//       for (final m in tokenRe.allMatches(l)) {
//         final t = m.group(0)!.trim();
//         if (_looksLikeLotNo(t)) candidates.add(t);
//       }
//     }
//     if (candidates.isEmpty) return null;
//
//     int digitCount(String x) => RegExp(r'\d').allMatches(x).length;
//     candidates.sort((a, b) {
//       final da = digitCount(a), db = digitCount(b);
//       if (db != da) return db - da;
//       return b.length - a.length;
//     });
//     return candidates.first;
//   }
//
//   dynamic _safeJsonDecode(String body) {
//     final trimmed = body.trim();
//     if (trimmed.isEmpty) throw const FormatException("Empty response");
//
//     final lower = trimmed.toLowerCase();
//     if (lower.startsWith('<!doctype') ||
//         lower.startsWith('<html') ||
//         lower.contains('<html')) {
//       throw const FormatException("Server returned HTML instead of JSON");
//     }
//
//     try {
//       return jsonDecode(trimmed);
//     } catch (_) {}
//
//     final startArr = trimmed.indexOf('[');
//     final endArr = trimmed.lastIndexOf(']');
//     if (startArr != -1 && endArr != -1 && endArr > startArr) {
//       final arrText = trimmed.substring(startArr, endArr + 1);
//       return jsonDecode(arrText);
//     }
//
//     throw FormatException(
//       "Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}",
//     );
//   }
//
//   // =========================
//   // ✅ API hit (http.Request style)
//   // =========================
//   Future<List<IntransitRow>> _fetchIntransit({
//     required int orgId,
//     required String itemCode,
//     required String lotNo,
//   }) async {
//     final url =
//         'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Intransit_shipment'
//         '?P_ORGANIZATION_ID=$orgId'
//         '&P_ITEM_CODE=${Uri.encodeQueryComponent(itemCode)}'
//         '&P_LOT_NUMBER=${Uri.encodeQueryComponent(lotNo)}';
//
//     final request = http.Request('GET', Uri.parse(url));
//     request.body = '';
//     request.headers.addAll(const {'Accept': 'application/json'});
//     request.followRedirects = true;
//     request.maxRedirects = 3;
//
//     final http.StreamedResponse response = await request.send();
//     final respBody = await response.stream.bytesToString();
//
//     debugPrint("✅ INTRANSIT GET => $url");
//     debugPrint("INTRANSIT HTTP ${response.statusCode} => "
//         "${respBody.length > 500 ? respBody.substring(0, 500) : respBody}");
//
//     if (response.statusCode != 200) {
//       throw Exception(
//           "Intransit API failed: HTTP ${response.statusCode} => $respBody");
//     }
//
//     final decoded = _safeJsonDecode(respBody);
//     if (decoded is! Map) return [];
//
//     final raw = decoded['lot_trn_data'];
//     if (raw is! List) return [];
//
//     return raw
//         .whereType<Map>()
//         .map((e) => IntransitRow.fromJson(Map<String, dynamic>.from(e)))
//         .toList();
//   }
//
//   Future<void> _fetchUserOrgList() async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingDepot = true;
//       _depotError = null;
//     });
//
//     try {
//       final res = await http.post(
//         _u('/ords/rpro/batch/userorgs'),
//         headers: const {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({"userid": loggedUser.userId}),
//       );
//
//       final body = utf8.decode(res.bodyBytes).trim();
//
//       if (res.statusCode != 200) {
//         throw Exception("UserOrg API failed: HTTP ${res.statusCode}");
//       }
//
//       final decoded = _safeJsonDecode(body);
//       if (decoded is! Map) throw Exception("Invalid response format");
//
//       final rawList = decoded['user_orgs'];
//       if (rawList is! List) throw Exception("user_orgs not found in response");
//
//       final orgs = rawList
//           .whereType<Map>()
//           .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
//           .toList()
//         ..sort((a, b) => a.organizationName.compareTo(b.organizationName));
//
//       if (!mounted) return;
//       setState(() => _depotList = orgs);
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _depotList = [];
//         _depotError = e.toString();
//       });
//     } finally {
//       if (!mounted) return;
//       setState(() => _isLoadingDepot = false);
//     }
//   }
//
//   // =========================
//   // ✅ Hit intransit after scan
//   // =========================
//   Future<void> _hitIntransitApiAfterScan(String scanData) async {
//     if (!mounted) return;
//     if (_selectedFromDepot == null || _selectedToDepot == null) return;
//
//     setState(() {
//       _isLoadingIntransit = true;
//       _intransitError = null;
//       _intransitRows = [];
//       _selectedIntransitIndex = 0;
//     });
//
//     try {
//       int? extractOrgId(String scan) {
//         final m1 = RegExp(
//           r'(organization_id|organizationid|org_id)\s*[:=]\s*(\d+)',
//           caseSensitive: false,
//         ).firstMatch(scan);
//         if (m1 != null) return int.tryParse(m1.group(2)!);
//         return null;
//       }
//
//       final orgId = extractOrgId(scanData) ??
//           int.tryParse('${_selectedFromDepot!.organizationId}') ??
//           int.tryParse('${_selectedToDepot!.organizationId}') ??
//           0;
//
//       String? itemCode = _extractItemCodeFromScan(scanData);
//       String? lotNo = _extractLotNoFromScan(scanData);
//       if (!_looksLikeLotNo(lotNo)) lotNo = null;
//
//       final st = context.read<ItemQrCubit>().state;
//       if (st is ItemQrDataLoaded) {
//         itemCode ??= _extractItemCodeFromItemName(st.userBatchQrData.itemname);
//         final lotFromCubit = st.userBatchQrData.lotno?.toString().trim();
//         if (_looksLikeLotNo(lotFromCubit)) lotNo = lotFromCubit;
//       }
//
//       itemCode = itemCode?.trim();
//       lotNo = lotNo?.trim();
//
//       if (orgId == 0 ||
//           itemCode == null ||
//           itemCode.isEmpty ||
//           lotNo == null ||
//           lotNo.isEmpty) {
//         setState(() {
//           _intransitError =
//           "API params missing! orgId=$orgId, itemCode=${itemCode ?? '-'}, lotNo=${lotNo ?? '-'}";
//         });
//         return;
//       }
//
//       final rows =
//       await _fetchIntransit(orgId: orgId, itemCode: itemCode, lotNo: lotNo);
//
//       if (!mounted) return;
//
//       if (rows.isEmpty) {
//         setState(() => _intransitError = "No lot_trn_data found.");
//         return;
//       }
//
//       for (final r in rows) {
//         final k = _rowKey(r);
//         _rackEdited[k] ??= r.rackQty;
//         _getRackCtrl(r);
//         _rackCtrl[k]!.text = _fmtQtyText(_rackEdited[k]!);
//       }
//
//       final first = rows.first;
//       _scanInventoryItemId = first.inventoryItemId;
//       _scanLocatorId = first.rackLocatorId;
//
//       // ✅ smooth qty set
//       _goodQtyController.text = _fmtQtyText(_getEditedRackQty(first));
//
//       setState(() {
//         _intransitRows = rows;
//         _selectedIntransitIndex = 0;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _intransitError = e.toString());
//     } finally {
//       if (!mounted) return;
//       setState(() => _isLoadingIntransit = false);
//     }
//   }
//
//   // =========================
//   // Depot list + hive init
//   // =========================
//   Future<void> _initChalanBox() async {
//     _chalanBox = await Hive.openBox('shipment_items');
//
//     if (_chalanBox.isNotEmpty) {
//       try {
//         final first = _chalanBox.values.whereType<Map>().cast<Map>().first;
//         final sn = (first['shipmentNo'] ?? '').toString().trim();
//         if (sn.isNotEmpty) _activeShipmentNo = sn;
//       } catch (_) {}
//     }
//
//     if (mounted) setState(() => _isBoxReady = true);
//   }
//
//   // =========================
//   // ✅ Add button API chaining state
//   // =========================
//   bool _isAdding = false;
//
//   String _fmtQty(double v) {
//     if (v % 1 == 0) return v.toInt().toString();
//     return v.toString();
//   }
//
//   String _normKey(String s) =>
//       s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
//
//   String? _readAnyKey(Map m, List<String> candidates) {
//     final candNorm = candidates.map(_normKey).toList();
//     for (final k in m.keys) {
//       final kn = _normKey(k.toString());
//       final idx = candNorm.indexOf(kn);
//       if (idx != -1) return (m[k] ?? '').toString().trim();
//     }
//     return null;
//   }
//
//   /// ✅ 1) Get Shipment No (Depot_Prod_Transfer)
//   Future<String> _fetchShipmentNumber() async {
//     final url = Uri.parse("$_egoBase/ords/rpro/invtran/Depot_Prod_Transfer");
//
//     final req = http.Request('GET', url);
//     req.body = '';
//     req.headers.addAll(const {'Accept': 'application/json'});
//     req.followRedirects = true;
//     req.maxRedirects = 3;
//
//     final resp = await req.send();
//     final body = await resp.stream.bytesToString();
//
//     debugPrint("✅ SHIPMENT GET => $url");
//     debugPrint("SHIPMENT HTTP ${resp.statusCode} => "
//         "${body.length > 500 ? body.substring(0, 500) : body}");
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception(
//           "Depot_Prod_Transfer failed: HTTP ${resp.statusCode} => $body");
//     }
//
//     final decoded = _safeJsonDecode(body);
//
//     List list = [];
//     if (decoded is List) {
//       list = decoded;
//     } else if (decoded is Map) {
//       for (final v in decoded.values) {
//         if (v is List) {
//           list = v;
//           break;
//         }
//       }
//     }
//
//     if (list.isEmpty || list.first is! Map) {
//       throw Exception("Shipment response invalid (no list found).");
//     }
//
//     final first = Map<String, dynamic>.from(list.first as Map);
//
//     final shipmentNo = _readAnyKey(first, const [
//       "Shipment No",
//       "SHIPMENT_NO",
//       "shipment_no",
//       "shipment_number",
//       "SHIPMENT_NUMBER",
//     ]);
//
//     if (shipmentNo == null || shipmentNo.isEmpty) {
//       throw Exception("Shipment No not found in response.");
//     }
//
//     return shipmentNo;
//   }
//
//   /// ✅ 2) PUT Intransit_shipment (with Shipment No)
//   Future<void> _putIntransitShipment({
//     required int organizationId,
//     required int inventoryItemId,
//     required String subinventoryCode,
//     required int locatorId,
//     required String lotNumber,
//     required double quantity,
//     required String userName,
//     required String shipmentNumber,
//   }) async {
//     final uri =
//     Uri.parse("$_egoBase/ords/rpro/invtran/Intransit_shipment").replace(
//       queryParameters: {
//         'p_organization_id': organizationId.toString(),
//         'p_inventory_item_id': inventoryItemId.toString(),
//         'p_subinventory_code': subinventoryCode,
//         'p_locator_id': locatorId.toString(),
//         'p_lot_number': lotNumber,
//         'p_quantity': _fmtQty(quantity),
//         'p_user_name': userName,
//         'p_shipment_number': shipmentNumber,
//       },
//     );
//
//     final req = http.Request('PUT', uri);
//     req.body = '';
//     req.headers.addAll(const {'Accept': 'application/json'});
//     req.followRedirects = true;
//     req.maxRedirects = 3;
//
//     final resp = await req.send();
//     final body = await resp.stream.bytesToString();
//
//     debugPrint("✅ INTRANSIT PUT => $uri");
//     debugPrint("INTRANSIT PUT HTTP ${resp.statusCode} => "
//         "${body.length > 500 ? body.substring(0, 500) : body}");
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("Intransit PUT failed: HTTP ${resp.statusCode} => $body");
//     }
//   }
//
//   bool _isExitDeleting = false;
//
//   Future<bool> _handleWillPop() async {
//     if (!_isBoxReady) return true;
//     if (_chalanBox.isEmpty) return true;
//
//     final shouldLeave = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text("Confirmation"),
//         content: const Text("Do you want to go back without submitting???"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(false),
//             child: const Text("No"),
//           ),
//           TextButton(
//             onPressed: _isExitDeleting
//                 ? null
//                 : () async {
//               final sn = _resolveShipmentNoForSubmit();
//
//               if (sn == null || sn.trim().isEmpty) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content:
//                     Text("Shipment No not found. Can't delete."),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//                 return;
//               }
//
//               setState(() => _isExitDeleting = true);
//
//               try {
//                 await _deleteIntransitShipmentByShipmentNo(sn);
//                 await _chalanBox.clear();
//                 _resetShipmentNo();
//
//                 if (mounted) setState(() {});
//                 Navigator.of(ctx).pop(true);
//               } catch (e) {
//                 if (mounted) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text("Delete failed. Not cleared. $e"),
//                       backgroundColor: Colors.red,
//                     ),
//                   );
//                 }
//               } finally {
//                 if (mounted) setState(() => _isExitDeleting = false);
//               }
//             },
//             child: _isExitDeleting
//                 ? const SizedBox(
//               height: 16,
//               width: 16,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             )
//                 : const Text("Yes"),
//           ),
//         ],
//       ),
//     );
//
//     return shouldLeave ?? false;
//   }
//
//   // ✅ Hive data থেকে ShipmentReport বানানোর helper (ORG code আগে, customer = To Org)
//
//
//
//
//
//
//
//
//   // ShipmentReport _buildReportFromHive({
//   //   required int shipmentNo,
//   //   required List<Map> hiveItems,
//   // }) {
//   //   String _fmtOrgLine(DepotModel? d) {
//   //     final code = (d?.organizationCode ?? "").toString().trim();
//   //     final name = (d?.organizationName ?? "").toString().trim();
//   //     if (code.isNotEmpty && name.isNotEmpty) return "$code - $name";
//   //     if (code.isNotEmpty) return code;
//   //     if (name.isNotEmpty) return name;
//   //     return "-";
//   //   }
//   //
//   //   num _toNum(dynamic v) {
//   //     if (v == null) return 0;
//   //     if (v is num) return v;
//   //     return num.tryParse(v.toString()) ?? 0;
//   //   }
//   //
//   //   String _asStr(dynamic v) => (v ?? "").toString().trim();
//   //
//   //   final orgLine = _fmtOrgLine(_selectedFromDepot);
//   //   final customerLine = _fmtOrgLine(_selectedToDepot);
//   //   final copyText = "ORIGINAL";
//   //
//   //   final items = <ShipmentItem>[];
//   //   for (int i = 0; i < hiveItems.length; i++) {
//   //     final m = hiveItems[i];
//   //
//   //     final name = _asStr(m['itemname']).isNotEmpty ? _asStr(m['itemname']) : "-";
//   //     final qty = _toNum(m['goodQty']);
//   //     final uom = _asStr(m['uom']).isNotEmpty
//   //         ? _asStr(m['uom'])
//   //         : (_asStr(m['UOM']).isNotEmpty ? _asStr(m['UOM']) : "-");
//   //
//   //     items.add(ShipmentItem(sl: i + 1, name: name, qty: qty, uom: uom));
//   //   }
//   //
//   //   return ShipmentReport(
//   //     printedId: "Shipment No: $shipmentNo",
//   //     printedOn: DateTime.now(),
//   //     org: orgLine,
//   //     customer: customerLine,
//   //     delNo: shipmentNo.toString(),
//   //     delDate: DateTime.now(),
//   //     copyText: copyText,
//   //     items: items,
//   //   );
//   // }
//
//
//
//
//
//
//
//
//
//   ShipmentReport _buildReportFromHive({
//     required int shipmentNo,
//     required List<Map> hiveItems,
//   }) {
//     String _fmtOrgLine(DepotModel? d) {
//       final code = (d?.organizationCode ?? "").toString().trim();
//       final name = (d?.organizationName ?? "").toString().trim();
//       if (code.isNotEmpty && name.isNotEmpty) return "$code - $name";
//       if (code.isNotEmpty) return code;
//       if (name.isNotEmpty) return name;
//       return "-";
//     }
//
//     num _toNum(dynamic v) {
//       if (v == null) return 0;
//       if (v is num) return v;
//       return num.tryParse(v.toString()) ?? 0;
//     }
//
//     String _asStr(dynamic v) => (v ?? "").toString().trim();
//
//     final orgLine = _fmtOrgLine(_selectedFromDepot);
//     final customerLine = _fmtOrgLine(_selectedToDepot);
//     final copyText = "ORIGINAL";
//
//     // ✅ Trip info (Hive এর first item থেকে নিলেও safe)
//     final first = hiveItems.isNotEmpty ? hiveItems.first : <dynamic, dynamic>{};
//     final tripNo = _asStr(first['tripNo']);
//     final tripName = _asStr(first['tripName']);
//     final driverId = _asStr(first['driverId']);
//
//     final items = <ShipmentItem>[];
//     for (int i = 0; i < hiveItems.length; i++) {
//       final m = hiveItems[i];
//
//       final name = _asStr(m['itemname']).isNotEmpty ? _asStr(m['itemname']) : "-";
//       final qty = _toNum(m['goodQty']);
//       final uom = _asStr(m['uom']).isNotEmpty
//           ? _asStr(m['uom'])
//           : (_asStr(m['UOM']).isNotEmpty ? _asStr(m['UOM']) : "-");
//
//       items.add(ShipmentItem(sl: i + 1, name: name, qty: qty, uom: uom));
//     }
//
//     return ShipmentReport(
//       printedId: "Shipment No: $shipmentNo",
//       printedOn: DateTime.now(),
//       org: orgLine,
//       customer: customerLine,
//       delNo: shipmentNo.toString(),
//       delDate: DateTime.now(),
//       copyText: copyText,
//       items: items,
//
//       // ✅ add trip fields
//       tripNo: tripNo,
//       tripName: tripName,
//       driverId: driverId,
//     );
//   }
//
//
//
//
//
//
//
//
//   Future<void> _submitTransfer() async {
//     if (_isSubmitting) return;
//
//     if (!_isBoxReady || _chalanBox.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("No items found. Please add items first.")),
//       );
//       return;
//     }
//
//     if (_selectedToDepot == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select To Organization.")),
//       );
//       return;
//     }
//     if (_selectedTrip == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select Trip.")),
//       );
//       return;
//     }
//
//
//     final snStr = _resolveShipmentNoForSubmit();
//     if (snStr == null || snStr.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//             content: Text("Shipment No not found. Add at least 1 item first.")),
//       );
//       return;
//     }
//
//     final snInt = int.tryParse(snStr.trim());
//     if (snInt == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Invalid Shipment No: $snStr")),
//       );
//       return;
//     }
//
//     final toOrgId = _selectedToDepot!.organizationId;
//     final userId = loggedUser.userId.toString();
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       await _postTransectShipment(
//         shipmentNumber: snInt,
//         toOrganizationId: toOrgId,
//         userId: userId,
//       );
//
//       // snapshot BEFORE clear
//       final hiveItemsSnapshot =
//       _chalanBox.values.whereType<Map>().cast<Map>().toList();
//
//       final report = _buildReportFromHive(
//         shipmentNo: snInt,
//         hiveItems: hiveItemsSnapshot,
//       );
//
//       await _chalanBox.clear();
//       _resetShipmentNo();
//
//       if (!mounted) return;
//
//       setState(() {
//         _intransitRows = [];
//         _selectedIntransitIndex = 0;
//         _intransitError = null;
//         itemQrData = null;
//         _goodQtyController.clear();
//         _isSubmitting = false;
//       });
//
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => IsoShipmentPdfPage(
//             report: report,
//             initialTarget: PrintTarget.a4,
//           ),
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _isSubmitting = false);
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//             content: Text("Transect failed: $e"), backgroundColor: Colors.red),
//       );
//     } finally {
//       if (mounted && _isSubmitting) {
//         setState(() => _isSubmitting = false);
//       }
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     // ✅ clamp when focus lost
//     _goodQtyFocus.addListener(() {
//       if (!_goodQtyFocus.hasFocus) _applyClampToGoodQty();
//     });
//
//     _initChalanBox();
//     _fetchUserOrgList();
//   }
//
//   @override
//   void dispose() {
//     _goodQtyController.dispose();
//     _goodQtyFocus.dispose();
//     for (final c in _rackCtrl.values) {
//       c.dispose();
//     }
//     _rackCtrl.clear();
//     _rackEdited.clear();
//     super.dispose();
//   }
//
//   // =========================
//   // UI: Intransit Card
//   // =========================
//   Widget _intransitTile(IntransitRow r, int index) {
//     final bool selected = index == _selectedIntransitIndex;
//     final ctrl = _getRackCtrl(r);
//     final key = _rowKey(r);
//
//     final locatorText =
//     r.rackLocator.isNotEmpty ? r.rackLocator : "${r.rackLocatorId}";
//
//     return InkWell(
//       onTap: () {
//         // ✅ save current typed qty before switching
//         _applyClampToGoodQty();
//
//         setState(() {
//           _selectedIntransitIndex = index;
//           _scanInventoryItemId = r.inventoryItemId;
//           _scanLocatorId = r.rackLocatorId;
//
//           final v = _getEditedRackQty(r);
//           _goodQtyController.text = _fmtQtyText(v);
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.65),
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color: selected ? Colors.blue : Colors.black12,
//             width: selected ? 1.4 : 1.0,
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               r.itemName.isNotEmpty ? "${r.itemCode}-${r.itemName}" : "Item",
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             const SizedBox(height: 10),
//             _kv("Org:", "${r.organizationCode}"),
//             const SizedBox(height: 8),
//             _kv("Subinventory:", r.subinventory.isEmpty ? "-" : r.subinventory),
//             const SizedBox(height: 8),
//             _kv("UOM:", r.uom.isEmpty ? "-" : r.uom), // ✅ UOM show
//             const SizedBox(height: 12),
//             _kv("Locator:", locatorText),
//             const SizedBox(height: 8),
//             _kv("On Hand:", "${_fmtQtyText(r.rackQty)} ${r.uom}".trim()), // ✅ UOM show
//             const SizedBox(height: 8),
//             TextField(
//               controller: ctrl,
//               keyboardType:
//               const TextInputType.numberWithOptions(decimal: true),
//               inputFormatters: [_qtyFormatter],
//               decoration: const InputDecoration(
//                 labelText: "Rack QTY",
//                 isDense: true,
//                 border: OutlineInputBorder(),
//               ),
//               onChanged: (v) {
//                 final parsed = double.tryParse(v.trim());
//                 if (parsed == null) return;
//
//                 // clamp hard here (rack field)
//                 final double clamped = parsed.clamp(0.0, r.rackQty).toDouble();
//
//                 if (ctrl.text.trim() != _fmtQtyText(clamped)) {
//                   final t = _fmtQtyText(clamped);
//                   ctrl.value = ctrl.value.copyWith(
//                     text: t,
//                     selection: TextSelection.collapsed(offset: t.length),
//                     composing: TextRange.empty,
//                   );
//                 }
//
//                 _rackEdited[key] = clamped;
//                 if (selected) _goodQtyController.text = _fmtQtyText(clamped);
//               },
//             ),
//             if (selected)
//               const Padding(
//                 padding: EdgeInsets.only(top: 10),
//                 child: Row(
//                   children: [
//                     Icon(Icons.check_circle, color: Colors.blue, size: 18),
//                     SizedBox(width: 6),
//                     Text(
//                       "Selected",
//                       style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.blue),
//                     ),
//                   ],
//                 ),
//               )
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _kv(String k, String v) {
//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             k,
//             style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
//           ),
//         ),
//         Expanded(
//           child: Text(
//             v,
//             textAlign: TextAlign.right,
//             style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildInfoTile(String label, String? value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//         const SizedBox(height: 2),
//         Text(value ?? "-",
//             style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _handleWillPop,
//       child: Scaffold(
//         resizeToAvoidBottomInset: true,
//         appBar: CommonAppBar(appBartitle: "om10A${widget.fromName}"),
//         body: !_isBoxReady
//             ? const Center(child: CircularProgressIndicator())
//             : BlocListener<ItemQrCubit, ItemQrState>(
//           listener: (context, state) {
//             if (state is ItemQrDataError) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text("Unable to Get Item QR Data"),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           },
//           child: ListView(
//             padding: EdgeInsets.fromLTRB(
//               15,
//               10,
//               15,
//               MediaQuery.of(context).viewInsets.bottom + 16,
//             ),
//             keyboardDismissBehavior:
//             ScrollViewKeyboardDismissBehavior.onDrag,
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: CustomDropdownSearch<DepotModel>(
//                       hintText: "Select From Organization",
//                       value: _selectedFromDepot,
//                       enabled: !_isLoadingDepot &&
//                           _depotList.isNotEmpty &&
//                           !_hasChalanItems,
//                       items: _depotList
//                           .where((d) =>
//                       d.organizationId !=
//                           _selectedToDepot?.organizationId)
//                           .toList(),
//                       onChanged: (value) {
//                         if (value == null) return;
//                         setState(() {
//                           _selectedFromDepot = value;
//                           if (_selectedToDepot?.organizationId ==
//                               value.organizationId) {
//                             _selectedToDepot = null;
//                           }
//                         });
//                       },
//                       validator: (value) {
//                         if (value == null)
//                           return "Please Select From Organization";
//                         return null;
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Expanded(
//                     child: CustomDropdownSearch<DepotModel>(
//                       hintText: "Select to Organization",
//                       value: _selectedToDepot,
//                       enabled: !_isLoadingDepot &&
//                           _depotList.isNotEmpty &&
//                           !_hasChalanItems,
//                       items: _depotList
//                           .where((d) =>
//                       d.organizationId !=
//                           _selectedFromDepot?.organizationId)
//                           .toList(),
//
//
//                       // onChanged: (value) {
//                       //   if (value == null) return;
//                       //   setState(() {
//                       //     _selectedToDepot = value;
//                       //     if (_selectedFromDepot?.organizationId ==
//                       //         value.organizationId) {
//                       //       _selectedFromDepot = null;
//                       //     }
//                       //   });
//                       // },
//
//                       onChanged: (value) async {
//                         if (value == null) return;
//
//                         // ✅ যদি already hive এ item থাকে, তাহলে change না (তোমার enabled:false আছে, তবু safety)
//                         if (_hasChalanItems) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Already items added. Can't change To Organization."),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         setState(() {
//                           _selectedToDepot = value;
//
//                           // ✅ same org selected হলে From reset
//                           if (_selectedFromDepot?.organizationId == value.organizationId) {
//                             _selectedFromDepot = null;
//                           }
//
//                           // ✅ Trip dropdown reset (To org change হলে)
//                           _tripList = [];
//                           _selectedTrip = null;
//                           _tripError = null;
//                         });
//
//                         // ✅ Trip list fetch
//                         await _fetchTripList();
//                       },
//
//
//
//                       validator: (value) {
//                         if (value == null) return "Please Select Organization";
//                         return null;
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//
//
//               const SizedBox(height: 12),
//
// // ✅ Trip Dropdown (under To Org)
//
//
//
//
//               // const SizedBox(height: 12),
//
//
//
//               SizedBox(
//                 width: double.infinity,
//                 child: CustomDropdownSearch<LotTrnDatum>(
//                   hintText: "Select Trip",
//                   value: _selectedTrip,
//                   enabled: !_isLoadingTrip && _tripList.isNotEmpty && !_hasChalanItems,
//                   items: _tripList,
//                   onChanged: (value) {
//                     if (value == null) return;
//                     setState(() => _selectedTrip = value);
//                   },
//                   validator: (value) {
//                     if (value == null) return "Please Select Trip";
//                     return null;
//                   },
//                 ),
//               ),
//
//               if (_isLoadingTrip)
//                 const Padding(
//                   padding: EdgeInsets.only(top: 6.0),
//                   child: Text(
//                     "Loading trip list...",
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 ),
//
//               if (_tripError != null)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 6.0),
//                   child: Text(
//                     "Trip error: $_tripError",
//                     style: const TextStyle(fontSize: 12, color: Colors.red),
//                   ),
//                 ),
//
//
//
//
//
//
//
//
//
//
//
//
//
//               if (_isLoadingDepot)
//                 const Padding(
//                   padding: EdgeInsets.only(top: 6.0),
//                   child: Text("Loading depot list...",
//                       style: TextStyle(fontSize: 12, color: Colors.grey)),
//                 ),
//               if (_depotError != null)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 6.0),
//                   child: Text("Depot error: $_depotError",
//                       style: const TextStyle(fontSize: 12, color: Colors.red)),
//                 ),
//               const SizedBox(height: 12),
//
//               /// SCAN
//               ReadQrWidget(
//                 qrType: "Item QR",
//                 onPressed: () async {
//                   if (_selectedFromDepot == null || _selectedToDepot == null) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text(
//                             "Please select both From & To Depot before scanning QR."),
//                       ),
//                     );
//                     return;
//                   }
//
//                   final controller = MobileScannerController();
//                   final data = await buildScanner(context, controller);
//                   controller.dispose();
//
//                   if (data.trim().isEmpty) return;
//
//                   if (context.mounted) {
//                     context.read<ItemQrCubit>().setItemData(itemQrData: data);
//                   }
//
//                   _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
//                   _scanLocatorId = _extractLocatorIdFromScan(data);
//
//                   await _hitIntransitApiAfterScan(data);
//                 },
//               ),
//
//               const SizedBox(height: 12),
//
//               /// QR BOX + lot_trn_data LIST
//               BlocBuilder<ItemQrCubit, ItemQrState>(
//                 builder: (context, state) {
//                   if (state is! ItemQrDataLoaded) {
//                     return Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         color: appTheme.primary.withOpacity(0.12),
//                       ),
//                       child: const Text("Scan Item QR to see details"),
//                     );
//                   }
//
//                   itemQrData = state.userBatchQrData;
//
//                   final selectedUom = (_intransitRows.isNotEmpty)
//                       ? _intransitRows[_selectedIntransitIndex].uom
//                       : "-";
//
//                   return Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(10),
//                       color: appTheme.primary.withOpacity(0.20),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(itemQrData?.itemname ?? "", style: textTheme.bodyMedium),
//                         const SizedBox(height: 4),
//                         Text(itemQrData?.custname ?? "", style: textTheme.bodyMedium),
//                         const SizedBox(height: 10),
//                         Row(
//                           children: [
//                             Expanded(
//                               flex: 2,
//                               child: Row(
//                                 children: [
//                                   Text("Lot: ", style: textTheme.bodyMedium),
//                                   const SizedBox(width: 5),
//                                   Expanded(
//                                     child: Text(
//                                       itemQrData?.lotno ?? "",
//                                       style: textTheme.bodyMedium,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             Expanded(
//                               child: Row(
//                                 children: [
//                                   Text("Qty ($selectedUom): ",
//                                       style: textTheme.bodyMedium),
//                                   const SizedBox(width: 5),
//                                   Expanded(
//                                     child: TextField(
//                                       focusNode: _goodQtyFocus,
//                                       controller: _goodQtyController,
//                                       keyboardType: const TextInputType.numberWithOptions(
//                                           decimal: true),
//                                       inputFormatters: [_qtyFormatter],
//                                       textAlign: TextAlign.right,
//                                       style: textTheme.bodyMedium,
//                                       decoration: const InputDecoration(
//                                         isDense: true,
//                                         border: InputBorder.none,
//                                         enabledBorder: InputBorder.none,
//                                         focusedBorder: InputBorder.none,
//                                         contentPadding: EdgeInsets.zero,
//                                         hintText: "Qty",
//                                       ),
//                                       onChanged: (v) {
//                                         if (_intransitRows.isEmpty) return;
//                                         final picked = _intransitRows[_selectedIntransitIndex];
//                                         final k = _rowKey(picked);
//                                         final parsed = _tryParseQty(v);
//                                         if (parsed != null) {
//                                           _rackEdited[k] = parsed; // ✅ no clamp here
//                                         }
//                                       },
//                                       onEditingComplete: () {
//                                         _applyClampToGoodQty();
//                                         FocusScope.of(context).unfocus();
//                                       },
//                                       onTapOutside: (_) => _applyClampToGoodQty(),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//
//                         const SizedBox(height: 10),
//                         const Divider(height: 1),
//
//                         if (_activeShipmentNo != null && _activeShipmentNo!.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 8),
//                             child: Text(
//                               "Shipment No: $_activeShipmentNo",
//                               style: const TextStyle(fontWeight: FontWeight.w800),
//                             ),
//                           ),
//
//                         if (_isLoadingIntransit)
//                           const Padding(
//                             padding: EdgeInsets.only(top: 8),
//                             child: Text("Fetching lot_trn_data...",
//                                 style: TextStyle(fontSize: 12, color: Colors.grey)),
//                           ),
//
//                         if (!_isLoadingIntransit && _intransitError != null)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 8),
//                             child: Text("Intransit API Error: $_intransitError",
//                                 style: const TextStyle(fontSize: 12, color: Colors.red)),
//                           ),
//
//                         if (!_isLoadingIntransit && _intransitRows.isNotEmpty) ...[
//                           Padding(
//                             padding: const EdgeInsets.only(top: 10, bottom: 8),
//                             child: Text(
//                               "found in ${_intransitRows.length} racks",
//                               style: textTheme.bodyMedium!
//                                   .copyWith(fontWeight: FontWeight.w800),
//                             ),
//                           ),
//                           SizedBox(
//                             height: 320,
//                             child: ListView.separated(
//                               itemCount: _intransitRows.length,
//                               physics: const BouncingScrollPhysics(),
//                               separatorBuilder: (_, __) => const SizedBox(height: 10),
//                               itemBuilder: (_, i) => _intransitTile(_intransitRows[i], i),
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                   );
//                 },
//               ),
//
//               const SizedBox(height: 12),
//
//               /// ADD BUTTON
//               BlocBuilder<ItemQrCubit, ItemQrState>(
//                 builder: (context, state) {
//                   if (state is! ItemQrDataLoaded) return const SizedBox.shrink();
//
//                   return Align(
//                     alignment: Alignment.centerRight,
//                     child: ElevatedButton(
//                       onPressed: () async {
//                         if (_isAdding) return;
//
//                         if (_intransitRows.isEmpty) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("lot_trn_data list empty. Scan again."),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         if (_selectedTrip == null) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Please select Trip first."),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//
//                         // ✅ clamp qty before add
//                         _applyClampToGoodQty();
//
//                         final picked = _intransitRows[_selectedIntransitIndex];
//                         final lot = (itemQrData?.lotno ?? "").toString().trim();
//
//                         if (lot.isEmpty) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(content: Text("Lot No not found.")),
//                           );
//                           return;
//                         }
//
//                         final k = _rowKey(picked);
//                         final double editedQty = (_rackEdited[k] ?? picked.rackQty);
//
//                         if (editedQty <= 0.0) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Rack QTY must be > 0"),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         final subinv = picked.subinventory.toString().trim();
//                         if (subinv.isEmpty) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Subinventory missing from picked rack."),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         final orgIdToSend = (picked.organizationId != 0)
//                             ? picked.organizationId
//                             : (_selectedFromDepot?.organizationId ?? 0);
//
//                         if (orgIdToSend == 0) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Organization ID not found."),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         setState(() => _isAdding = true);
//
//                         try {
//                           final shipmentNo = await _getOrCreateShipmentNo();
//
//                           await _putIntransitShipment(
//                             organizationId: orgIdToSend,
//                             inventoryItemId: picked.inventoryItemId,
//                             subinventoryCode: subinv,
//                             locatorId: picked.rackLocatorId,
//                             lotNumber: lot,
//                             quantity: editedQty,
//                             userName: loggedUser.userId.toString(),
//                             shipmentNumber: shipmentNo,
//                           );
//
//                           final tripNo = (_selectedTrip?.tripNo ?? _selectedTrip?.trip ?? "").toString().trim();
//                           final tripName = (_selectedTrip?.trip ?? "").toString().trim();
//                           final driverId = (_selectedTrip?.driverId ?? "").toString().trim();
//
//                           final mapToStore = {
//                             'itemname': itemQrData?.itemname,
//                             'custname': itemQrData?.custname,
//                             'lotno': lot,
//                             'goodQty': editedQty,
//                             'inventoryItemId': picked.inventoryItemId,
//                             'locatorId': picked.rackLocatorId,
//                             'locatorName': picked.rackLocator,
//                             'subinventory': picked.subinventory,
//                             'shipmentNo': shipmentNo,
//                             'orgId': orgIdToSend,
//
//                             // ✅ SAVE UOM IN HIVE
//                             'uom': picked.uom,
//
//                             'tripNo': tripNo,
//                             'tripName': tripName,
//                             'driverId': driverId,
//                           };
//
//                           await _chalanBox.add(mapToStore);
//                           if (mounted) setState(() {});
//
//                           if (mounted) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text(
//                                     "Added successfully. Shipment No: $shipmentNo"),
//                                 backgroundColor: Colors.green,
//                               ),
//                             );
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text("Add failed: $e"),
//                                 backgroundColor: Colors.red,
//                               ),
//                             );
//                           }
//                         } finally {
//                           if (mounted) setState(() => _isAdding = false);
//                         }
//                       },
//                       child: Text(
//                         "Add",
//                         style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//
//               const SizedBox(height: 12),
//
//               /// HIVE LIST
//               ValueListenableBuilder<Box>(
//                 valueListenable: _chalanBox.listenable(),
//                 builder: (context, box, _) {
//                   if (box.isEmpty) {
//                     return const Center(child: Text("No items added"));
//                   }
//
//                   final items = box.values.toList().cast<Map>();
//
//                   return ListView.separated(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: items.length,
//                     separatorBuilder: (_, __) => const SizedBox(height: 10),
//                     itemBuilder: (_, i) {
//                       final data = items[i];
//                       final itemName = (data['itemname'] as String?) ?? "-";
//                       final lotNo = (data['lotno'] as String?) ?? "-";
//                       final goodQty = (data['goodQty'] ?? "-").toString();
//                       final locatorName = (data['locatorName'] ?? "").toString();
//                       final uom = (data['uom'] ?? data['UOM'] ?? '-').toString(); // ✅
//
//                       return Container(
//                         padding: const EdgeInsets.all(14),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.65),
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: Colors.black12),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(itemName,
//                                 style: const TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold)),
//                             if (locatorName.isNotEmpty) ...[
//                               const SizedBox(height: 6),
//                               Text("Locator: $locatorName",
//                                   style: const TextStyle(
//                                       fontSize: 12, color: Colors.black54)),
//                             ],
//                             const SizedBox(height: 10),
//                             Row(
//                               children: [
//                                 Expanded(child: _buildInfoTile("Lot No", lotNo)),
//                                 Expanded(
//                                   child: _buildInfoTile(
//                                       "Good Qty", "$goodQty $uom"), // ✅ UOM show
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//
//               const SizedBox(height: 12),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   style:
//                   ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                   onPressed: _isSubmitting ? null : _submitTransfer,
//                   child: _isSubmitting
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                       : const Text(
//                     'Transect',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import '../../../../app_data/models/depot_model.dart';
import '../../../../common_widgets/custom_dropdown_search.dart';
import 'bloc/shipment_item_bloc.dart';
import 'bloc/widgets/iso_shipment_print.dart';
import 'models/in_transit_row.dart';
import 'models/lot_trn_datum.dart';

class OmC10AScreen extends StatelessWidget {
  const OmC10AScreen({super.key, required this.fromName});
  static const String routeName = "OM-C-10-SCREEN";
  static const String routePath = "/OM-C-10-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ItemQrCubit()),
        BlocProvider(create: (_) => ShipmentItemBloc(getService())),
      ],
      child: OmC10ScreenBody(fromName: fromName),
    );
  }
}

class OmC10ScreenBody extends StatefulWidget {
  const OmC10ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OmC10ScreenBody> createState() => _OmC10ScreenBodyState();
}

class _OmC10ScreenBodyState extends State<OmC10ScreenBody> {
  final TextEditingController _goodQtyController = TextEditingController();

  // ✅ smooth typing helpers
  final FocusNode _goodQtyFocus = FocusNode();

  static final TextInputFormatter _qtyFormatter =
  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}$'));

  double? _tryParseQty(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  // nice format (12.0 => 12)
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

    // ✅ sync rack controller also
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

  // =========================
  // ✅ Trip dropdown state
  // =========================
  List<LotTrnDatum> _tripList = [];
  LotTrnDatum? _selectedTrip;
  bool _isLoadingTrip = false;
  String? _tripError;

  String _tripLabel(LotTrnDatum t) {
    final tripNo = (t.tripNo ?? "").toString().trim();
    final trip = (t.trip ?? "").toString().trim();
    final driverId = (t.driverId ?? "").toString().trim();

    // UI label: "TRIP_NO - Trip (Driver: ...)"
    final left = tripNo.isNotEmpty ? tripNo : (trip.isNotEmpty ? trip : "-");
    final mid = trip.isNotEmpty ? " - $trip" : "";
    final right = driverId.isNotEmpty ? " (Driver: $driverId)" : "";
    return "$left$mid$right";
  }

  Future<void> _fetchTripList() async {
    if (!mounted) return;

    // To org select না থাকলে empty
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
      final url = Uri.parse("$_egoBase/ords/rpro/invtran/Depot_Prod_Transfer");

      final req = http.Request('POST', url);
      req.headers.addAll(const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      });

      // curl এ body দেয়া নেই—তাই safe ভাবে {} পাঠাচ্ছি
      req.body = jsonEncode({});

      req.followRedirects = true;
      req.maxRedirects = 3;

      final resp = await req.send();
      final body = await resp.stream.bytesToString();

      debugPrint("✅ TRIP LIST POST => $url");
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
        // যদি সরাসরি list দেয়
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
        _selectedTrip = null; // ✅ optional, so auto-select না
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

  // DI AppConfig
  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");
    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  // QR extracted values
  int? _scanInventoryItemId;
  int? _scanLocatorId;

  // Intransit UI state
  bool _isLoadingIntransit = false;
  String? _intransitError;
  List<IntransitRow> _intransitRows = [];
  int _selectedIntransitIndex = 0;

  // Editable RackQty per row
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

  // =========================
  // ✅ ShipmentNo Cache
  // =========================
  String? _activeShipmentNo;

  void _resetShipmentNo() {
    _activeShipmentNo = null;
  }

  static const String _egoBase = "https://ego.rflgroupbd.com:8077";

  Future<void> _deleteIntransitShipmentByShipmentNo(String shipmentNo) async {
    final uri = Uri.parse("$_egoBase/ords/rpro/invtran/Intransit_shipment")
        .replace(queryParameters: {
      'p_shipment_number': shipmentNo.trim(),
    });

    final req = http.Request('DELETE', uri);
    req.body = '';
    req.headers.addAll(const {'Accept': 'application/json'});
    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ INTRANSIT DELETE => $uri");
    debugPrint(
      "DELETE HTTP ${resp.statusCode} => "
          "${body.length > 500 ? body.substring(0, 500) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Delete failed: HTTP ${resp.statusCode} => $body");
    }
  }

  bool _isSubmitting = false;

  /// ✅ submit এ নতুন shipment create করবে না—শুধু cache/box থেকে নেবে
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
    final uri = Uri.parse("$_egoBase/ords/rpro/invtran/Intransit_shipment");

    final payload = {
      "P_SHIPMENT_NUMBER": shipmentNumber,
      "P_T_ORGANIZATION_ID": toOrganizationId,
      "p_userid": userId,
    };

    final req = http.Request('POST', uri);
    req.headers.addAll(const {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });
    req.body = jsonEncode(payload);

    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ TRANSECT POST => $uri");
    debugPrint("PAYLOAD => $payload");
    debugPrint(
      "TRANSECT HTTP ${resp.statusCode} => "
          "${body.length > 500 ? body.substring(0, 500) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Transect failed: HTTP ${resp.statusCode} => $body");
    }

    final decoded = _safeJsonDecode(body);
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return {"raw": decoded};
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

  // =========================
  // QR parsing helpers
  // =========================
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

  String? _extractItemCodeFromScan(String scan) {
    final m1 = RegExp(
      r'(item_code|itemcode|p_item_code)\s*[:=]\s*([0-9]{6,})',
      caseSensitive: false,
    ).firstMatch(scan);
    if (m1 != null) return m1.group(2);

    final m2 =
    RegExp(r'([0-9]{8,12})\s*-\s*', caseSensitive: false).firstMatch(scan);
    if (m2 != null) return m2.group(1);

    final lines = _scanLines(scan);
    for (final l in lines) {
      if (RegExp(r'^\d{8,12}$').hasMatch(l)) return l;
    }
    return null;
  }

  String? _extractItemCodeFromItemName(String? itemName) {
    if (itemName == null) return null;
    final m = RegExp(r'^\s*(\d{3,})\s*-\s*').firstMatch(itemName);
    return m?.group(1);
  }

  bool _looksLikeLotNo(String? v) {
    if (v == null) return false;
    final s = v.trim();
    if (s.isEmpty) return false;
    if (s.length < 6) return false;
    if (!RegExp(r'\d').hasMatch(s)) return false;
    if (RegExp(r'^(tetrapack|tetra|pack)$', caseSensitive: false).hasMatch(s)) {
      return false;
    }
    return true;
  }

  String? _extractLotNoFromScan(String scan) {
    final m1 = RegExp(
      r'(p_lot_number|lot_number|lot\s*no|lotno|lot|batch|p_itemlotno)\s*[:=]\s*([A-Za-z0-9\.\-_]+)',
      caseSensitive: false,
    ).firstMatch(scan);
    if (m1 != null) {
      final v = m1.group(2)?.trim();
      if (_looksLikeLotNo(v)) return v;
    }

    final lines = _scanLines(scan);

    for (final l in lines) {
      final lower = l.toLowerCase();
      if (!lower.contains('lot')) continue;

      final m = RegExp(
        r'lot\s*(?:no|number)?\s*[:#\-]?\s*([A-Za-z0-9\.\-_]+)',
        caseSensitive: false,
      ).firstMatch(l);

      final v = m?.group(1)?.trim();
      if (_looksLikeLotNo(v)) return v;
    }

    final candidates = <String>[];
    final tokenRe = RegExp(r'\b[A-Za-z][A-Za-z0-9\.\-_]{5,}\b');
    for (final l in lines) {
      for (final m in tokenRe.allMatches(l)) {
        final t = m.group(0)!.trim();
        if (_looksLikeLotNo(t)) candidates.add(t);
      }
    }
    if (candidates.isEmpty) return null;

    int digitCount(String x) => RegExp(r'\d').allMatches(x).length;
    candidates.sort((a, b) {
      final da = digitCount(a), db = digitCount(b);
      if (db != da) return db - da;
      return b.length - a.length;
    });
    return candidates.first;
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

  // =========================
  // ✅ API hit (http.Request style)
  // =========================
  Future<List<IntransitRow>> _fetchIntransit({
    required int orgId,
    required String itemCode,
    required String lotNo,
  }) async {
    final url =
        'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Intransit_shipment'
        '?P_ORGANIZATION_ID=$orgId'
        '&P_ITEM_CODE=${Uri.encodeQueryComponent(itemCode)}'
        '&P_LOT_NUMBER=${Uri.encodeQueryComponent(lotNo)}';

    final request = http.Request('GET', Uri.parse(url));
    request.body = '';
    request.headers.addAll(const {'Accept': 'application/json'});
    request.followRedirects = true;
    request.maxRedirects = 3;

    final http.StreamedResponse response = await request.send();
    final respBody = await response.stream.bytesToString();

    debugPrint("✅ INTRANSIT GET => $url");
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

  // =========================
  // ✅ Hit intransit after scan
  // =========================
  Future<void> _hitIntransitApiAfterScan(String scanData) async {
    if (!mounted) return;
    if (_selectedFromDepot == null || _selectedToDepot == null) return;

    setState(() {
      _isLoadingIntransit = true;
      _intransitError = null;
      _intransitRows = [];
      _selectedIntransitIndex = 0;
    });

    try {
      int? extractOrgId(String scan) {
        final m1 = RegExp(
          r'(organization_id|organizationid|org_id)\s*[:=]\s*(\d+)',
          caseSensitive: false,
        ).firstMatch(scan);
        if (m1 != null) return int.tryParse(m1.group(2)!);
        return null;
      }

      final orgId = extractOrgId(scanData) ??
          int.tryParse('${_selectedFromDepot!.organizationId}') ??
          int.tryParse('${_selectedToDepot!.organizationId}') ??
          0;

      String? itemCode = _extractItemCodeFromScan(scanData);
      String? lotNo = _extractLotNoFromScan(scanData);
      if (!_looksLikeLotNo(lotNo)) lotNo = null;

      final st = context.read<ItemQrCubit>().state;
      if (st is ItemQrDataLoaded) {
        itemCode ??= _extractItemCodeFromItemName(st.userBatchQrData.itemname);
        final lotFromCubit = st.userBatchQrData.lotno?.toString().trim();
        if (_looksLikeLotNo(lotFromCubit)) lotNo = lotFromCubit;
      }

      itemCode = itemCode?.trim();
      lotNo = lotNo?.trim();

      if (orgId == 0 ||
          itemCode == null ||
          itemCode.isEmpty ||
          lotNo == null ||
          lotNo.isEmpty) {
        setState(() {
          _intransitError =
          "API params missing! orgId=$orgId, itemCode=${itemCode ?? '-'}, lotNo=${lotNo ?? '-'}";
        });
        return;
      }

      final rows =
      await _fetchIntransit(orgId: orgId, itemCode: itemCode, lotNo: lotNo);

      if (!mounted) return;

      if (rows.isEmpty) {
        setState(() => _intransitError = "No lot_trn_data found.");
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

      // ✅ smooth qty set
      _goodQtyController.text = _fmtQtyText(_getEditedRackQty(first));

      setState(() {
        _intransitRows = rows;
        _selectedIntransitIndex = 0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _intransitError = e.toString());
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingIntransit = false);
    }
  }

  // =========================
  // Depot list + hive init
  // =========================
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

  // =========================
  // ✅ Add button API chaining state
  // =========================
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

  /// ✅ 1) Get Shipment No (Depot_Prod_Transfer)
  Future<String> _fetchShipmentNumber() async {
    final url = Uri.parse("$_egoBase/ords/rpro/invtran/Depot_Prod_Transfer");

    final req = http.Request('GET', url);
    req.body = '';
    req.headers.addAll(const {'Accept': 'application/json'});
    req.followRedirects = true;
    req.maxRedirects = 3;

    final resp = await req.send();
    final body = await resp.stream.bytesToString();

    debugPrint("✅ SHIPMENT GET => $url");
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

  /// ✅ 2) PUT Intransit_shipment (with Shipment No)
  Future<void> _putIntransitShipment({
    required int organizationId,
    required int inventoryItemId,
    required String subinventoryCode,
    required int locatorId,
    required String lotNumber,
    required double quantity,
    required String userName,
    required String shipmentNumber,
  }) async {
    final uri = Uri.parse("$_egoBase/ords/rpro/invtran/Intransit_shipment")
        .replace(
      queryParameters: {
        'p_organization_id': organizationId.toString(),
        'p_inventory_item_id': inventoryItemId.toString(),
        'p_subinventory_code': subinventoryCode,
        'p_locator_id': locatorId.toString(),
        'p_lot_number': lotNumber,
        'p_quantity': _fmtQty(quantity),
        'p_user_name': userName,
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

    debugPrint("✅ INTRANSIT PUT => $uri");
    debugPrint(
      "INTRANSIT PUT HTTP ${resp.statusCode} => "
          "${body.length > 500 ? body.substring(0, 500) : body}",
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("Intransit PUT failed: HTTP ${resp.statusCode} => $body");
    }
  }

  bool _isExitDeleting = false;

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

  ShipmentReport _buildReportFromHive({
    required int shipmentNo,
    required List<Map> hiveItems,
  }) {
    String _fmtOrgLine(DepotModel? d) {
      final code = (d?.organizationCode ?? "").toString().trim();
      final name = (d?.organizationName ?? "").toString().trim();
      if (code.isNotEmpty && name.isNotEmpty) return "$code - $name";
      if (code.isNotEmpty) return code;
      if (name.isNotEmpty) return name;
      return "-";
    }

    num _toNum(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v;
      return num.tryParse(v.toString()) ?? 0;
    }

    String _asStr(dynamic v) => (v ?? "").toString().trim();

    final orgLine = _fmtOrgLine(_selectedFromDepot);
    final customerLine = _fmtOrgLine(_selectedToDepot);
    final copyText = "ORIGINAL";

    // ✅ Trip info (optional)
    final first = hiveItems.isNotEmpty ? hiveItems.first : <dynamic, dynamic>{};
    final tripNo = _asStr(first['tripNo']);
    final tripName = _asStr(first['tripName']);
    final driverId = _asStr(first['driverId']);

    final items = <ShipmentItem>[];
    for (int i = 0; i < hiveItems.length; i++) {
      final m = hiveItems[i];

      final name = _asStr(m['itemname']).isNotEmpty ? _asStr(m['itemname']) : "-";
      final qty = _toNum(m['goodQty']);
      final uom = _asStr(m['uom']).isNotEmpty
          ? _asStr(m['uom'])
          : (_asStr(m['UOM']).isNotEmpty ? _asStr(m['UOM']) : "-");

      items.add(ShipmentItem(sl: i + 1, name: name, qty: qty, uom: uom));
    }

    return ShipmentReport(
      printedId: "Shipment No: $shipmentNo",
      printedOn: DateTime.now(),
      org: orgLine,
      customer: customerLine,
      delNo: shipmentNo.toString(),
      delDate: DateTime.now(),
      copyText: copyText,
      items: items,
      tripNo: tripNo,
      tripName: tripName,
      driverId: driverId,
    );
  }

  Future<void> _submitTransfer() async {
    if (_isSubmitting) return;

    if (!_isBoxReady || _chalanBox.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items found. Please add items first.")),
      );
      return;
    }

    if (_selectedToDepot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select To Organization.")),
      );
      return;
    }

    // ✅ Trip optional, so no validation here

    final snStr = _resolveShipmentNoForSubmit();
    if (snStr == null || snStr.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Shipment No not found. Add at least 1 item first."),
        ),
      );
      return;
    }

    final snInt = int.tryParse(snStr.trim());
    if (snInt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid Shipment No: $snStr")),
      );
      return;
    }

    final toOrgId = _selectedToDepot!.organizationId;
    final userId = loggedUser.userId.toString();

    setState(() => _isSubmitting = true);

    try {
      await _postTransectShipment(
        shipmentNumber: snInt,
        toOrganizationId: toOrgId,
        userId: userId,
      );

      // snapshot BEFORE clear
      final hiveItemsSnapshot =
      _chalanBox.values.whereType<Map>().cast<Map>().toList();

      final report = _buildReportFromHive(
        shipmentNo: snInt,
        hiveItems: hiveItemsSnapshot,
      );

      await _chalanBox.clear();
      _resetShipmentNo();

      if (!mounted) return;

      setState(() {
        _intransitRows = [];
        _selectedIntransitIndex = 0;
        _intransitError = null;
        itemQrData = null;
        _goodQtyController.clear();
        _isSubmitting = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => IsoShipmentPdfPage(
            report: report,
            initialTarget: PrintTarget.a4,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Transect failed: $e"),
          backgroundColor: Colors.red,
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

    // ✅ clamp when focus lost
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
    _rackCtrl.clear();
    _rackEdited.clear();
    super.dispose();
  }

  // =========================
  // UI: Intransit Card
  // =========================
  Widget _intransitTile(IntransitRow r, int index) {
    final bool selected = index == _selectedIntransitIndex;
    final ctrl = _getRackCtrl(r);
    final key = _rowKey(r);

    final locatorText =
    r.rackLocator.isNotEmpty ? r.rackLocator : "${r.rackLocatorId}";

    return InkWell(
      onTap: () {
        // ✅ save current typed qty before switching
        _applyClampToGoodQty();

        setState(() {
          _selectedIntransitIndex = index;
          _scanInventoryItemId = r.inventoryItemId;
          _scanLocatorId = r.rackLocatorId;

          final v = _getEditedRackQty(r);
          _goodQtyController.text = _fmtQtyText(v);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.65),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? Colors.blue : Colors.black12,
            width: selected ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              r.itemName.isNotEmpty ? "${r.itemCode}-${r.itemName}" : "Item",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            _kv("Org:", "${r.organizationCode}"),
            const SizedBox(height: 8),
            _kv("Subinventory:", r.subinventory.isEmpty ? "-" : r.subinventory),
            const SizedBox(height: 8),
            _kv("UOM:", r.uom.isEmpty ? "-" : r.uom),
            const SizedBox(height: 12),
            _kv("Locator:", locatorText),
            const SizedBox(height: 8),
            _kv("On Hand:", "${_fmtQtyText(r.rackQty)} ${r.uom}".trim()),
            const SizedBox(height: 8),
            TextField(
              controller: ctrl,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [_qtyFormatter],
              decoration: const InputDecoration(
                labelText: "Rack QTY",
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (v) {
                final parsed = double.tryParse(v.trim());
                if (parsed == null) return;

                // clamp hard here (rack field)
                final double clamped = parsed.clamp(0.0, r.rackQty).toDouble();

                if (ctrl.text.trim() != _fmtQtyText(clamped)) {
                  final t = _fmtQtyText(clamped);
                  ctrl.value = ctrl.value.copyWith(
                    text: t,
                    selection: TextSelection.collapsed(offset: t.length),
                    composing: TextRange.empty,
                  );
                }

                _rackEdited[key] = clamped;
                if (selected) _goodQtyController.text = _fmtQtyText(clamped);
              },
            ),
            if (selected)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.blue, size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Selected",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.blue,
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
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            overflow: TextOverflow.ellipsis,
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
        appBar: CommonAppBar(appBartitle: "om10A${widget.fromName}"),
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
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedFromDepot = value;
                          if (_selectedToDepot?.organizationId ==
                              value.organizationId) {
                            _selectedToDepot = null;
                          }
                        });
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

                        // ✅ যদি already hive এ item থাকে, তাহলে change না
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

                          // ✅ same org selected হলে From reset
                          if (_selectedFromDepot?.organizationId ==
                              value.organizationId) {
                            _selectedFromDepot = null;
                          }

                          // ✅ Trip dropdown reset (To org change হলে)
                          _tripList = [];
                          _selectedTrip = null;
                          _tripError = null;
                        });

                        // ✅ Trip list fetch
                        await _fetchTripList();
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

              // ✅ Trip Dropdown (Optional)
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

              /// SCAN
              ReadQrWidget(
                qrType: "Item QR",
                onPressed: () async {
                  if (_selectedFromDepot == null || _selectedToDepot == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Please select both From & To Depot before scanning QR.",
                        ),
                      ),
                    );
                    return;
                  }

                  final controller = MobileScannerController();
                  final data = await buildScanner(context, controller);
                  controller.dispose();

                  if (data.trim().isEmpty) return;

                  if (context.mounted) {
                    context.read<ItemQrCubit>().setItemData(itemQrData: data);
                  }

                  _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
                  _scanLocatorId = _extractLocatorIdFromScan(data);

                  await _hitIntransitApiAfterScan(data);
                },
              ),

              const SizedBox(height: 12),

              /// QR BOX + lot_trn_data LIST
              BlocBuilder<ItemQrCubit, ItemQrState>(
                builder: (context, state) {
                  if (state is! ItemQrDataLoaded) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: appTheme.primary.withOpacity(0.12),
                      ),
                      child: const Text("Scan Item QR to see details"),
                    );
                  }

                  itemQrData = state.userBatchQrData;

                  final selectedUom = (_intransitRows.isNotEmpty)
                      ? _intransitRows[_selectedIntransitIndex].uom
                      : "-";

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: appTheme.primary.withOpacity(0.20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          itemQrData?.itemname ?? "",
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          itemQrData?.custname ?? "",
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Row(
                                children: [
                                  Text("Lot: ", style: textTheme.bodyMedium),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      itemQrData?.lotno ?? "",
                                      style: textTheme.bodyMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  Text(
                                    "Qty ($selectedUom): ",
                                    style: textTheme.bodyMedium,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: TextField(
                                      focusNode: _goodQtyFocus,
                                      controller: _goodQtyController,
                                      keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [_qtyFormatter],
                                      textAlign: TextAlign.right,
                                      style: textTheme.bodyMedium,
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        hintText: "Qty",
                                      ),
                                      onChanged: (v) {
                                        if (_intransitRows.isEmpty) return;
                                        final picked = _intransitRows[
                                        _selectedIntransitIndex];
                                        final k = _rowKey(picked);
                                        final parsed = _tryParseQty(v);
                                        if (parsed != null) {
                                          _rackEdited[k] =
                                              parsed; // ✅ no clamp here
                                        }
                                      },
                                      onEditingComplete: () {
                                        _applyClampToGoodQty();
                                        FocusScope.of(context).unfocus();
                                      },
                                      onTapOutside: (_) =>
                                          _applyClampToGoodQty(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        if (_activeShipmentNo != null &&
                            _activeShipmentNo!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              "Shipment No: $_activeShipmentNo",
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        if (_isLoadingIntransit)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              "Fetching lot_trn_data...",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        if (!_isLoadingIntransit && _intransitError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              "Intransit API Error: $_intransitError",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        if (!_isLoadingIntransit &&
                            _intransitRows.isNotEmpty) ...[
                          Padding(
                            padding:
                            const EdgeInsets.only(top: 10, bottom: 8),
                            child: Text(
                              "found in ${_intransitRows.length} racks",
                              style: textTheme.bodyMedium!
                                  .copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          SizedBox(
                            height: 320,
                            child: ListView.separated(
                              itemCount: _intransitRows.length,
                              physics: const BouncingScrollPhysics(),
                              separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                              itemBuilder: (_, i) =>
                                  _intransitTile(_intransitRows[i], i),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              /// ADD BUTTON
              BlocBuilder<ItemQrCubit, ItemQrState>(
                builder: (context, state) {
                  if (state is! ItemQrDataLoaded) {
                    return const SizedBox.shrink();
                  }

                  return Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_isAdding) return;

                        if (_intransitRows.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                              Text("lot_trn_data list empty. Scan again."),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // ✅ Trip optional, so no validation here

                        // ✅ clamp qty before add
                        _applyClampToGoodQty();

                        final picked =
                        _intransitRows[_selectedIntransitIndex];
                        final lot = (itemQrData?.lotno ?? "")
                            .toString()
                            .trim();

                        if (lot.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Lot No not found."),
                            ),
                          );
                          return;
                        }

                        final k = _rowKey(picked);
                        final double editedQty =
                        (_rackEdited[k] ?? picked.rackQty);

                        if (editedQty <= 0.0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Rack QTY must be > 0"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final subinv = picked.subinventory.toString().trim();
                        if (subinv.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Subinventory missing from picked rack.",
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
                            locatorId: picked.rackLocatorId,
                            lotNumber: lot,
                            quantity: editedQty,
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
                            'itemname': itemQrData?.itemname,
                            'custname': itemQrData?.custname,
                            'lotno': lot,
                            'goodQty': editedQty,
                            'inventoryItemId': picked.inventoryItemId,
                            'locatorId': picked.rackLocatorId,
                            'locatorName': picked.rackLocator,
                            'subinventory': picked.subinventory,
                            'shipmentNo': shipmentNo,
                            'orgId': orgIdToSend,

                            // ✅ SAVE UOM IN HIVE
                            'uom': picked.uom,

                            // ✅ Trip optional, empty string save হবে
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
                  );
                },
              ),

              const SizedBox(height: 12),

              /// HIVE LIST
              ValueListenableBuilder<Box>(
                valueListenable: _chalanBox.listenable(),
                builder: (context, box, _) {
                  if (box.isEmpty) {
                    return const Center(child: Text("No items added"));
                  }

                  final items = box.values.toList().cast<Map>();

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final data = items[i];
                      final itemName = (data['itemname'] as String?) ?? "-";
                      final lotNo = (data['lotno'] as String?) ?? "-";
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
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoTile("Lot No", lotNo),
                                ),
                                Expanded(
                                  child: _buildInfoTile(
                                    "Good Qty",
                                    "$goodQty $uom",
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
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
