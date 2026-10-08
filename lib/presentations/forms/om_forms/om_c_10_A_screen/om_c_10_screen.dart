//
//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import '../../../../app_data/models/depot_model.dart';
// import '../../../../common_widgets/custom_dropdown_search.dart';
// import 'bloc/shipment_item_bloc.dart';
// import 'bloc/widgets/iso_shipment_print.dart';
// import 'bloc/widgets/read_qrInput_widget.dart';
// import 'bloc/widgets/safe_qr_scanner.dart';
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
//     _lotTotalQty = _calculateLotTotalQty(_intransitRows);
//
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
//   List<LotTrnDatum> _tripList = [];
//   LotTrnDatum? _selectedTrip;
//   bool _isLoadingTrip = false;
//   String? _tripError;
//
//   String _tripLabel(LotTrnDatum t) {
//     final tripNo = (t.tripNo ?? "").toString().trim();
//     final trip = (t.trip ?? "").toString().trim();
//     final driverId = (t.driverId ?? "").toString().trim();
//
//     final left = tripNo.isNotEmpty ? tripNo : (trip.isNotEmpty ? trip : "-");
//     final mid = trip.isNotEmpty ? " - $trip" : "";
//     final right = driverId.isNotEmpty ? " (Driver: $driverId)" : "";
//     return "$left$mid$right";
//   }
//
//   Future<void> _fetchTripList() async {
//     if (!mounted) return;
//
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
//       final url = _u('/ords/rpro/invtran/Depot_Prod_Transfer');
//
//       final req = http.Request('POST', url);
//       req.headers.addAll(const {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       });
//       req.body = jsonEncode({});
//       req.followRedirects = true;
//       req.maxRedirects = 3;
//
//       final resp = await req.send();
//       final body = await resp.stream.bytesToString();
//
//       debugPrint("✅ TRIP LIST POST => $url");
//       debugPrint("✅ CURRENT BASE URL => $_baseUrl");
//       debugPrint(
//         "TRIP LIST HTTP ${resp.statusCode} => "
//             "${body.length > 500 ? body.substring(0, 500) : body}",
//       );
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
//       list.sort(
//             (a, b) => (a.tripNo ?? a.trip ?? "")
//             .toString()
//             .compareTo((b.tripNo ?? b.trip ?? "").toString()),
//       );
//
//       if (!mounted) return;
//       setState(() {
//         _tripList = list;
//         _selectedTrip = null;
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
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final safePath = path.startsWith('/') ? path : '/$path';
//     final uri = Uri.parse("$_baseUrl$safePath");
//     debugPrint("🌐 BASE URL => $_baseUrl");
//     debugPrint("🌐 REQUEST URI => $uri");
//     if (query == null) return uri;
//     return uri.replace(
//       queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
//     );
//   }
//
//   int? _scanInventoryItemId;
//   int? _scanLocatorId;
//
//   // Last scanned QR parsed values.
//   // Some item QR formats are line based:
//   // 0 = Lot No, 1 = Org ID, 2 = Qty, 3 = Inventory Item ID,
//   // 4 = Item Code - Item Name.
//   int? _lastParsedOrgId;
//   String? _lastParsedItemCode;
//   String? _lastParsedLotNo;
//   String? _lastParsedItemName;
//
//   bool _isLoadingIntransit = false;
//   String? _intransitError;
//   List<IntransitRow> _intransitRows = [];
//   int _selectedIntransitIndex = 0;
//
//   // Blue card e same lot er total qty show korar jonno.
//   // Rack list e individual locator/rack wise qty ager moto thakbe.
//   double _lotTotalQty = 0.0;
//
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
//   double _calculateLotTotalQty(List<IntransitRow> rows) {
//     double total = 0.0;
//
//     for (final row in rows) {
//       final key = _rowKey(row);
//       total += _rackEdited[key] ?? row.rackQty;
//     }
//
//     return total;
//   }
//
//   String? _activeShipmentNo;
//
//   void _resetShipmentNo() {
//     _activeShipmentNo = null;
//   }
//
//   Future<void> _deleteIntransitShipmentByShipmentNo(String shipmentNo) async {
//     final uri = _u(
//       '/ords/rpro/invtran/Intransit_shipment',
//       query: {
//         'p_shipment_number': shipmentNo.trim(),
//       },
//     );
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
//     debugPrint("✅ DELETE BASE URL => $_baseUrl");
//     debugPrint(
//       "DELETE HTTP ${resp.statusCode} => "
//           "${body.length > 500 ? body.substring(0, 500) : body}",
//     );
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception("Delete failed: HTTP ${resp.statusCode} => $body");
//     }
//   }
//
//   bool _isSubmitting = false;
//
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
//
//   Future<Map<String, dynamic>> _postTransectShipment({
//     required int shipmentNumber,
//     required int toOrganizationId,
//     required String userId,
//   }) async {
//     final uri = _u(
//       '/ords/rpro/invtran/Intransit_shipment',
//       query: {
//         'p_userid': userId,
//         'P_T_ORGANIZATION_ID': toOrganizationId,
//         'P_SHIPMENT_NUMBER': shipmentNumber,
//       },
//     );
//
//     final req = http.Request('POST', uri);
//     req.headers.addAll(const {
//       'Accept': 'application/json',
//     });
//     req.body = '';
//     req.followRedirects = true;
//     req.maxRedirects = 3;
//
//     final resp = await req.send();
//     final body = await resp.stream.bytesToString();
//
//     debugPrint("✅ TRANSECT POST => $uri");
//     debugPrint("✅ TRANSECT BASE URL => $_baseUrl");
//     debugPrint("SHIPMENT NUMBER => $shipmentNumber");
//     debugPrint("TO ORG ID => $toOrganizationId");
//     debugPrint("USER ID => $userId");
//     debugPrint(
//       "TRANSECT HTTP ${resp.statusCode} => "
//           "${body.length > 1000 ? body.substring(0, 1000) : body}",
//     );
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       String errorMsg = "Transect failed: HTTP ${resp.statusCode}";
//
//       try {
//         final decoded = _safeJsonDecode(body);
//         if (decoded is Map) {
//           final map = Map<String, dynamic>.from(decoded);
//           final msg = (map['message'] ?? map['error_message'] ?? '').toString().trim();
//           if (msg.isNotEmpty) {
//             errorMsg = msg;
//           }
//         }
//       } catch (_) {
//         if (body.trim().isNotEmpty) {
//           errorMsg = "Transect failed: HTTP ${resp.statusCode} => $body";
//         }
//       }
//
//       throw Exception(errorMsg);
//     }
//
//     final decoded = _safeJsonDecode(body);
//
//     if (decoded is! Map) {
//       throw Exception("Invalid Transect response format.");
//     }
//
//     final map = Map<String, dynamic>.from(decoded);
//
//     debugPrint("TRANSECT DECODED RESPONSE => $map");
//     debugPrint("TRANSECT STATUS => ${map['status']}");
//     debugPrint("TRANSECT MESSAGE => ${map['message']}");
//
//     final status = (map['status'] ?? '').toString().trim().toUpperCase();
//
//     final statusCodeRaw = map['status_code'];
//     final int? statusCode = statusCodeRaw is int
//         ? statusCodeRaw
//         : int.tryParse(statusCodeRaw?.toString() ?? '');
//
//     final message = (map['message'] ?? '').toString().trim();
//     final errorMessage = (map['error_message'] ?? '').toString().trim();
//
//     final apiMessage = message.isNotEmpty
//         ? message
//         : errorMessage.isNotEmpty
//         ? errorMessage
//         : "Transect failed.";
//
//     if (status == "ERROR" || status == "FAILED" || status == "FAIL") {
//       throw Exception(apiMessage);
//     }
//
//     if (statusCode != null && statusCode != 200) {
//       throw Exception(apiMessage);
//     }
//
//     return map;
//   }
//
//
//
//
//
//
//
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
//     final mJson = RegExp(
//       r'"inventoryItemId"\s*:\s*(\d+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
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
//     final mJson = RegExp(
//       r'"locatorId"\s*:\s*(\d+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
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
//   int? _extractOrgIdFromScan(String scan) {
//     final m1 = RegExp(
//       r'(p_organization_id|organization_id|organizationid|org_id)\s*[:=]\s*(\d+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (m1 != null) return int.tryParse(m1.group(2)!);
//
//     final m2 = RegExp(
//       r'\borg\s*[:=]?\s*(\d+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (m2 != null) return int.tryParse(m2.group(1)!);
//
//     final lines = _scanLines(scan);
//
//     // QR format:
//     // 0 = Lot No
//     // 1 = Org ID
//     // 2 = Qty
//     // 3 = Inventory Item ID
//     // 4 = Item Code - Item Name
//     if (lines.length >= 5 &&
//         _looksLikeLotNo(lines[0]) &&
//         _isDigits(lines[1]) &&
//         double.tryParse(lines[2]) != null &&
//         _isDigits(lines[3]) &&
//         RegExp(r'^\s*\d{3,}\s*-').hasMatch(lines[4])) {
//       return int.tryParse(lines[1]);
//     }
//
//     return null;
//   }
//
//   String? _extractItemCodeFromScan(String scan) {
//     // 1) JSON/key based item code.
//     final m1 = RegExp(
//       r'(item_code|itemcode|p_item_code)\s*[:=]\s*([0-9]{3,})',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (m1 != null) return m1.group(2)?.trim();
//
//     final lines = _scanLines(scan);
//
//     // 2) Label QR line based format, for example:
//     // MA126061010961
//     // 7161
//     // 105.8
//     // 5258546
//     // 757574-MB Light Pink (PEXVFA95-3)
//     if (lines.length >= 5 &&
//         _looksLikeLotNo(lines[0]) &&
//         _isDigits(lines[1]) &&
//         double.tryParse(lines[2]) != null &&
//         _isDigits(lines[3])) {
//       final m = RegExp(r'^\s*(\d{3,})\s*-\s*.+$').firstMatch(lines[4]);
//       if (m != null) return m.group(1)?.trim();
//     }
//
//     // 3) Any line like: 757574-MB Light Pink...
//     for (final line in lines) {
//       final lower = line.toLowerCase();
//       if (lower.contains('org') || lower.contains('locator')) continue;
//
//       final m = RegExp(
//         r'^\s*(\d{3,})\s*-\s*.+$',
//         caseSensitive: false,
//       ).firstMatch(line);
//
//       if (m != null) return m.group(1)?.trim();
//     }
//
//     return null;
//   }
//
//   String? _extractItemDisplayNameFromScan(String scan) {
//     final m1 = RegExp(
//       r'(item_name|itemname|description)\s*[:=]\s*([^\r\n]+)',
//       caseSensitive: false,
//     ).firstMatch(scan);
//     if (m1 != null) {
//       final v = m1.group(2)?.trim();
//       if (v != null && v.isNotEmpty) return v;
//     }
//
//     final lines = _scanLines(scan);
//     for (final line in lines) {
//       final lower = line.toLowerCase();
//       if (lower.contains('org') || lower.contains('locator')) continue;
//       if (RegExp(r'^\s*\d{3,}\s*-\s*.+$').hasMatch(line)) {
//         return line.trim();
//       }
//     }
//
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
//     if (RegExp(r'^(tetrapack|tetra|pack|null)$', caseSensitive: false).hasMatch(s)) {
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
//     // QR format:
//     // 0 = Lot No
//     // 1 = Org ID
//     // 2 = Qty
//     // 3 = Inventory Item ID
//     // 4 = Item Code - Item Name
//     if (lines.length >= 5 &&
//         _looksLikeLotNo(lines[0]) &&
//         _isDigits(lines[1]) &&
//         double.tryParse(lines[2]) != null &&
//         _isDigits(lines[3]) &&
//         RegExp(r'^\s*\d{3,}\s*-').hasMatch(lines[4])) {
//       return lines[0].trim();
//     }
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
//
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
//   Future<List<IntransitRow>> _fetchIntransit({
//     required int orgId,
//     required String itemCode,
//     required String lotNo,
//   }) async {
//     final uri = _u(
//       '/ords/rpro/invtran/Intransit_shipment',
//       query: {
//         'P_ORGANIZATION_ID': orgId,
//         'P_ITEM_CODE': itemCode,
//         'P_LOT_NUMBER': lotNo,
//       },
//     );
//
//     debugPrint("========== API HIT AFTER QR ==========");
//     debugPrint("METHOD => GET");
//     debugPrint("BASE   => $_baseUrl");
//     debugPrint("URL    => $uri");
//     debugPrint("ORG ID => $orgId");
//     debugPrint("ITEM   => $itemCode");
//     debugPrint("LOT NO => $lotNo");
//     debugPrint("======================================");
//
//     final request = http.Request('GET', uri);
//     request.body = '';
//     request.headers.addAll(const {'Accept': 'application/json'});
//     request.followRedirects = true;
//     request.maxRedirects = 3;
//
//     final http.StreamedResponse response = await request.send();
//     final respBody = await response.stream.bytesToString();
//
//     debugPrint("✅ INTRANSIT GET => $uri");
//     debugPrint(
//       "INTRANSIT HTTP ${response.statusCode} => "
//           "${respBody.length > 500 ? respBody.substring(0, 500) : respBody}",
//     );
//
//     if (response.statusCode != 200) {
//       throw Exception(
//         "Intransit API failed: HTTP ${response.statusCode} => $respBody",
//       );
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
//   Future<void> _hitIntransitApiAfterScan(String scanData) async {
//     if (!mounted) return;
//     if (_selectedFromDepot == null || _selectedToDepot == null) return;
//
//     setState(() {
//       _isLoadingIntransit = true;
//       _intransitError = null;
//       _intransitRows = [];
//       _selectedIntransitIndex = 0;
//       _lotTotalQty = 0.0;
//       _lastParsedOrgId = null;
//       _lastParsedItemCode = null;
//       _lastParsedLotNo = null;
//       _lastParsedItemName = null;
//     });
//
//     try {
//       final orgId = _extractOrgIdFromScan(scanData) ??
//           int.tryParse('${_selectedFromDepot!.organizationId}') ??
//           0;
//
//       String? itemCode = _extractItemCodeFromScan(scanData);
//       String? lotNo = _extractLotNoFromScan(scanData);
//       String? itemDisplayName = _extractItemDisplayNameFromScan(scanData);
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
//       itemDisplayName = itemDisplayName?.trim();
//
//       if ((itemDisplayName == null || itemDisplayName.isEmpty) &&
//           itemCode != null &&
//           itemCode.isNotEmpty) {
//         itemDisplayName = itemCode;
//       }
//
//       _lastParsedOrgId = orgId;
//       _lastParsedItemCode = itemCode;
//       _lastParsedLotNo = lotNo;
//       _lastParsedItemName = itemDisplayName;
//
//       debugPrint("========== AFTER QR PARSE ==========");
//       debugPrint("BASE URL        => $_baseUrl");
//       debugPrint("PARSED orgId    => $orgId");
//       debugPrint("PARSED itemCode => ${itemCode ?? '-'}");
//       debugPrint("PARSED lotNo    => ${lotNo ?? '-'}");
//       debugPrint("===================================");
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
//         setState(() {
//           _intransitError = "No lot_trn_data found.";
//           _lotTotalQty = 0.0;
//         });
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
//       // Selected rack er qty controller e thakbe.
//       _goodQtyController.text = _fmtQtyText(_getEditedRackQty(first));
//
//       // Blue card er qty hobe same lot er total qty.
//       final totalLotQty = _calculateLotTotalQty(rows);
//
//       debugPrint("========== LOT TOTAL QTY ==========");
//       debugPrint("LOT TOTAL QTY => $totalLotQty");
//       debugPrint("===================================");
//
//       setState(() {
//         _intransitRows = rows;
//         _selectedIntransitIndex = 0;
//         _lotTotalQty = totalLotQty;
//         _lastParsedItemCode = first.itemCode.toString().trim().isNotEmpty
//             ? first.itemCode.toString().trim()
//             : _lastParsedItemCode;
//         _lastParsedItemName = first.itemName.trim().isNotEmpty
//             ? "${first.itemCode}-${first.itemName}"
//             : _lastParsedItemName;
//         _lastParsedLotNo = lotNo;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _intransitError = e.toString();
//         _lotTotalQty = 0.0;
//       });
//     } finally {
//       if (!mounted) return;
//       setState(() => _isLoadingIntransit = false);
//     }
//   }
//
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
//   Future<String> _fetchShipmentNumber() async {
//     final url = _u('/ords/rpro/invtran/Depot_Prod_Transfer');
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
//     debugPrint("✅ SHIPMENT BASE URL => $_baseUrl");
//     debugPrint(
//       "SHIPMENT HTTP ${resp.statusCode} => "
//           "${body.length > 500 ? body.substring(0, 500) : body}",
//     );
//
//     if (resp.statusCode < 200 || resp.statusCode >= 300) {
//       throw Exception(
//         "Depot_Prod_Transfer failed: HTTP ${resp.statusCode} => $body",
//       );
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
//     final uri = _u(
//       '/ords/rpro/invtran/Intransit_shipment',
//       query: {
//         'p_organization_id': organizationId,
//         'p_inventory_item_id': inventoryItemId,
//         'p_subinventory_code': subinventoryCode,
//         'p_locator_id': locatorId,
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
//     debugPrint("✅ INTRANSIT PUT BASE URL => $_baseUrl");
//     debugPrint(
//       "INTRANSIT PUT HTTP ${resp.statusCode} => "
//           "${body.length > 500 ? body.substring(0, 500) : body}",
//     );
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
//                     content: Text("Shipment No not found. Can't delete."),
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
//   // ============================================================
//   // SHIPMENT PRINT API HELPERS
//   // PDF data source is now SERVER API, not Hive.
//   // ============================================================
//
//
//   // ============================================================
//   // PENDING SHIPMENT PDF
//   // GET /ords/rpro/invtran/userqr_shipment_print?userid=...
//   //
//   // Only PRINT_STATUS = 0 shipments are shown.
//   // Multiple rows belonging to the same SHIPMENT_NUMBER are grouped
//   // into one pending-PDF card.
//   // ============================================================
//
//   Future<List<Map<String, dynamic>>> _fetchPendingPrintShipments() async {
//     final userId = loggedUser.userId.toString().trim();
//
//     if (userId.isEmpty) {
//       throw Exception("Logged-in User ID not found.");
//     }
//
//     final uri = _u(
//       '/ords/rpro/invtran/userqr_shipment_print',
//       query: {
//         'userid': userId,
//       },
//     );
//
//     debugPrint("==========================================");
//     debugPrint("🖨️ PENDING SHIPMENT PRINT LIST");
//     debugPrint("METHOD  => GET");
//     debugPrint("URL     => $uri");
//     debugPrint("USER ID => $userId");
//     debugPrint("==========================================");
//
//     final response = await http.get(
//       uri,
//       headers: const {
//         'Accept': 'application/json',
//       },
//     );
//
//     final body = utf8.decode(response.bodyBytes).trim();
//
//     debugPrint(
//       "PENDING PRINT HTTP ${response.statusCode} => "
//           "${body.length > 3000 ? body.substring(0, 3000) : body}",
//     );
//
//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       throw Exception(
//         "Pending print API failed: HTTP ${response.statusCode}",
//       );
//     }
//
//     final decoded = _safeJsonDecode(body);
//
//     if (decoded is! Map) {
//       throw Exception("Invalid pending print response format.");
//     }
//
//     final root = Map<String, dynamic>.from(decoded);
//
//     final statusCodeRaw = root['status_code'];
//     final int? statusCode = statusCodeRaw is int
//         ? statusCodeRaw
//         : int.tryParse(statusCodeRaw?.toString() ?? '');
//
//     final message = (root['message'] ?? '').toString().trim();
//
//     if (statusCode != null && statusCode != 200) {
//       throw Exception(
//         message.isNotEmpty
//             ? message
//             : "Pending print API returned status_code=$statusCode",
//       );
//     }
//
//     final rawList = root['user_shipment_data'];
//
//     if (rawList is! List) {
//       throw Exception(
//         "user_shipment_data not found in pending print response.",
//       );
//     }
//
//     final allRows = rawList
//         .whereType<Map>()
//         .map((e) => Map<String, dynamic>.from(e))
//         .toList();
//
//     // ------------------------------------------------------------
//     // PRINT_STATUS = 0 means pending print.
//     // Also keep only SUCCESS transactions when the field is present.
//     // ------------------------------------------------------------
//     final pendingRows = allRows.where((row) {
//       final printStatusRaw = row['PRINT_STATUS'];
//
//       final int? printStatus = printStatusRaw is num
//           ? printStatusRaw.toInt()
//           : int.tryParse(printStatusRaw?.toString().trim() ?? '');
//
//       final transactionStatus =
//       (row['TRANSACTION_STATUS'] ?? '')
//           .toString()
//           .trim()
//           .toUpperCase();
//
//       final bool successful =
//           transactionStatus.isEmpty || transactionStatus == 'SUCCESS';
//
//       return printStatus == 0 && successful;
//     }).toList();
//
//     if (pendingRows.isEmpty) {
//       return <Map<String, dynamic>>[];
//     }
//
//     // ------------------------------------------------------------
//     // Group rows by shipment number so one shipment appears once
//     // even if the shipment contains multiple items.
//     // ------------------------------------------------------------
//     final grouped = <String, List<Map<String, dynamic>>>{};
//
//     for (final row in pendingRows) {
//       final shipmentNo =
//       (row['SHIPMENT_NUMBER'] ?? '').toString().trim();
//
//       if (shipmentNo.isEmpty) continue;
//
//       grouped.putIfAbsent(
//         shipmentNo,
//             () => <Map<String, dynamic>>[],
//       );
//
//       grouped[shipmentNo]!.add(row);
//     }
//
//     final result = <Map<String, dynamic>>[];
//
//     for (final entry in grouped.entries) {
//       final shipmentNo = entry.key;
//       final rows = entry.value;
//
//       if (rows.isEmpty) continue;
//
//       final first = rows.first;
//
//       num totalQty = 0;
//
//       for (final row in rows) {
//         final qtyRaw = row['SHIPMENT_QTY'];
//
//         final num qty = qtyRaw is num
//             ? qtyRaw
//             : num.tryParse(qtyRaw?.toString().trim() ?? '') ?? 0;
//
//         totalQty += qty;
//       }
//
//       result.add({
//         'shipmentNo': shipmentNo,
//         'fromOrg': (first['FROM_ORG_CODE'] ?? '-').toString().trim(),
//         'toOrg': (first['TO_ORG_CODE'] ?? '-').toString().trim(),
//         'transactionDate':
//         (first['TRANSACTION_DATE'] ?? '').toString().trim(),
//         'itemCount': rows.length,
//         'totalQty': totalQty,
//         'firstItem':
//         (first['ITEM_NAME'] ??
//             first['ITEM_DESCRIPTION'] ??
//             first['ITEM_CODE'] ??
//             '-')
//             .toString()
//             .trim(),
//       });
//     }
//
//     // Newer / larger shipment number first.
//     result.sort((a, b) {
//       final aNo = int.tryParse(a['shipmentNo'].toString()) ?? 0;
//       final bNo = int.tryParse(b['shipmentNo'].toString()) ?? 0;
//       return bNo.compareTo(aNo);
//     });
//
//     debugPrint("✅ PENDING SHIPMENT COUNT => ${result.length}");
//
//     return result;
//   }
//
//   String _pendingQtyText(dynamic value) {
//     final num qty = value is num
//         ? value
//         : num.tryParse(value?.toString() ?? '') ?? 0;
//
//     if (qty % 1 == 0) {
//       return qty.toInt().toString();
//     }
//
//     return qty.toString();
//   }
//
//   Widget _pendingInfoChip({
//     required IconData icon,
//     required String text,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(
//         horizontal: 9,
//         vertical: 6,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: Colors.grey.shade300,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             icon,
//             size: 15,
//             color: Colors.grey.shade700,
//           ),
//           const SizedBox(width: 5),
//           Text(
//             text,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: Colors.grey.shade800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _pendingShipmentCard({
//     required BuildContext sheetContext,
//     required Map<String, dynamic> data,
//   }) {
//     final shipmentNo =
//     (data['shipmentNo'] ?? '').toString().trim();
//
//     final fromOrg =
//     (data['fromOrg'] ?? '-').toString().trim();
//
//     final toOrg =
//     (data['toOrg'] ?? '-').toString().trim();
//
//     final transactionDate =
//     (data['transactionDate'] ?? '').toString().trim();
//
//     final itemCount =
//         int.tryParse(data['itemCount']?.toString() ?? '') ?? 0;
//
//     final firstItem =
//     (data['firstItem'] ?? '-').toString().trim();
//
//     final totalQty = _pendingQtyText(data['totalQty']);
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: Colors.grey.shade200,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(16),
//         onTap: () async {
//           final shipmentNoInt = int.tryParse(shipmentNo);
//
//           if (shipmentNoInt == null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(
//                   "Invalid Shipment No: $shipmentNo",
//                 ),
//                 backgroundColor: Colors.red,
//               ),
//             );
//             return;
//           }
//
//           final userId = loggedUser.userId.toString().trim();
//
//           Navigator.of(sheetContext).pop();
//
//           await Future.delayed(
//             const Duration(milliseconds: 150),
//           );
//
//           if (!mounted) return;
//
//           await Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => IsoShipmentPdfPage(
//                 userId: userId,
//                 shipmentNo: shipmentNoInt,
//                 initialTarget: PrintTarget.a4,
//               ),
//             ),
//           );
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Container(
//                     height: 42,
//                     width: 42,
//                     decoration: BoxDecoration(
//                       color: Colors.blue.shade50,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Icon(
//                       Icons.picture_as_pdf_rounded,
//                       color: Colors.blue.shade700,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Shipment #$shipmentNo",
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                         const SizedBox(height: 3),
//                         Text(
//                           "$fromOrg  →  $toOrg",
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.grey.shade700,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Icon(
//                     Icons.chevron_right_rounded,
//                     color: Colors.grey.shade500,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               // Text(
//               //   firstItem.isEmpty ? "-" : firstItem,
//               //   maxLines: 2,
//               //   overflow: TextOverflow.ellipsis,
//               //   style: const TextStyle(
//               //     fontSize: 13,
//               //     fontWeight: FontWeight.w600,
//               //   ),
//               // ),
//               // const SizedBox(height: 10),
//               Wrap(
//                 spacing: 7,
//                 runSpacing: 7,
//                 children: [
//                   // _pendingInfoChip(
//                   //   icon: Icons.inventory_2_outlined,
//                   //   text: "$itemCount item${itemCount == 1 ? '' : 's'}",
//                   // ),
//                   // _pendingInfoChip(
//                   //   icon: Icons.numbers_rounded,
//                   //   text: "Qty $totalQty",
//                   // ),
//                   if (transactionDate.isNotEmpty)
//                     _pendingInfoChip(
//                       icon: Icons.schedule_rounded,
//                       text: transactionDate,
//                     ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _showPendingPrintBottomSheet() async {
//     final userId = loggedUser.userId.toString().trim();
//
//     if (userId.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Logged-in User ID not found."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     Future<List<Map<String, dynamic>>> pendingFuture =
//     _fetchPendingPrintShipments();
//
//     await showModalBottomSheet<void>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (sheetContext) {
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return DraggableScrollableSheet(
//               initialChildSize: 0.72,
//               minChildSize: 0.45,
//               maxChildSize: 0.94,
//               expand: false,
//               builder: (context, scrollController) {
//                 return Container(
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(24),
//                     ),
//                   ),
//                   child: SafeArea(
//                     top: false,
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 10),
//                         Container(
//                           height: 4,
//                           width: 44,
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade300,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.fromLTRB(
//                             16,
//                             14,
//                             8,
//                             10,
//                           ),
//                           child: Row(
//                             children: [
//                               Container(
//                                 height: 40,
//                                 width: 40,
//                                 decoration: BoxDecoration(
//                                   color: Colors.blue.shade50,
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Icon(
//                                   Icons.pending_actions_rounded,
//                                   color: Colors.blue.shade700,
//                                 ),
//                               ),
//                               const SizedBox(width: 11),
//                               const Expanded(
//                                 child: Column(
//                                   crossAxisAlignment:
//                                   CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       "Pending Shipment PDF",
//                                       style: TextStyle(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.w800,
//                                       ),
//                                     ),
//                                     SizedBox(height: 2),
//                                     Text(
//                                       "Tap a shipment to open PDF",
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               IconButton(
//                                 tooltip: "Refresh",
//                                 onPressed: () {
//                                   setModalState(() {
//                                     pendingFuture =
//                                         _fetchPendingPrintShipments();
//                                   });
//                                 },
//                                 icon: const Icon(
//                                   Icons.refresh_rounded,
//                                 ),
//                               ),
//                               IconButton(
//                                 tooltip: "Close",
//                                 onPressed: () {
//                                   Navigator.of(sheetContext).pop();
//                                 },
//                                 icon: const Icon(
//                                   Icons.close_rounded,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         Divider(
//                           height: 1,
//                           color: Colors.grey.shade200,
//                         ),
//                         Expanded(
//                           child:
//                           FutureBuilder<List<Map<String, dynamic>>>(
//                             future: pendingFuture,
//                             builder: (context, snapshot) {
//                               if (snapshot.connectionState ==
//                                   ConnectionState.waiting) {
//                                 return const Center(
//                                   child: Column(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       CircularProgressIndicator(),
//                                       SizedBox(height: 12),
//                                       Text(
//                                         "Loading pending shipment PDFs...",
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               }
//
//                               if (snapshot.hasError) {
//                                 final errorText = snapshot.error
//                                     .toString()
//                                     .replaceFirst(
//                                   "Exception: ",
//                                   "",
//                                 );
//
//                                 return Center(
//                                   child: SingleChildScrollView(
//                                     padding: const EdgeInsets.all(20),
//                                     child: Column(
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Icon(
//                                           Icons.error_outline_rounded,
//                                           size: 48,
//                                           color: Colors.red.shade400,
//                                         ),
//                                         const SizedBox(height: 10),
//                                         const Text(
//                                           "Unable to load pending PDF list",
//                                           textAlign: TextAlign.center,
//                                           style: TextStyle(
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.w700,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 6),
//                                         Text(
//                                           errorText,
//                                           textAlign: TextAlign.center,
//                                           style: TextStyle(
//                                             color: Colors.red.shade600,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 14),
//                                         ElevatedButton.icon(
//                                           onPressed: () {
//                                             setModalState(() {
//                                               pendingFuture =
//                                                   _fetchPendingPrintShipments();
//                                             });
//                                           },
//                                           icon: const Icon(
//                                             Icons.refresh_rounded,
//                                           ),
//                                           label: const Text("Retry"),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               }
//
//                               final list =
//                                   snapshot.data ??
//                                       <Map<String, dynamic>>[];
//
//                               if (list.isEmpty) {
//                                 return Center(
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(24),
//                                     child: Column(
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Icon(
//                                           Icons.task_alt_rounded,
//                                           size: 56,
//                                           color: Colors.green.shade500,
//                                         ),
//                                         const SizedBox(height: 12),
//                                         const Text(
//                                           "No pending PDF found",
//                                           style: TextStyle(
//                                             fontSize: 17,
//                                             fontWeight: FontWeight.w700,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 5),
//                                         Text(
//                                           "All available shipment PDFs are already processed.",
//                                           textAlign: TextAlign.center,
//                                           style: TextStyle(
//                                             color: Colors.grey.shade600,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               }
//
//                               return ListView.builder(
//                                 controller: scrollController,
//                                 padding: const EdgeInsets.fromLTRB(
//                                   14,
//                                   12,
//                                   14,
//                                   24,
//                                 ),
//                                 itemCount: list.length,
//                                 itemBuilder: (context, index) {
//                                   return _pendingShipmentCard(
//                                     sheetContext: sheetContext,
//                                     data: list[index],
//                                   );
//                                 },
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             );
//           },
//         );
//       },
//     );
//   }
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
//
//
//   // Future<void> _submitTransfer() async {
//   //   if (_isSubmitting) return;
//   //
//   //   if (!_isBoxReady || _chalanBox.isEmpty) {
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       const SnackBar(content: Text("No items found. Please add items first.")),
//   //     );
//   //     return;
//   //   }
//   //
//   //   if (_selectedToDepot == null) {
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       const SnackBar(content: Text("Please select To Organization.")),
//   //     );
//   //     return;
//   //   }
//   //
//   //   final snStr = _resolveShipmentNoForSubmit();
//   //   if (snStr == null || snStr.trim().isEmpty) {
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       const SnackBar(
//   //         content: Text("Shipment No not found. Add at least 1 item first."),
//   //       ),
//   //     );
//   //     return;
//   //   }
//   //
//   //   final snInt = int.tryParse(snStr.trim());
//   //   if (snInt == null) {
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       SnackBar(content: Text("Invalid Shipment No: $snStr")),
//   //     );
//   //     return;
//   //   }
//   //
//   //   final toOrgId = _selectedToDepot!.organizationId;
//   //   final userId = loggedUser.userId.toString();
//   //
//   //   setState(() => _isSubmitting = true);
//   //
//   //   try {
//   //     await _postTransectShipment(
//   //       shipmentNumber: snInt,
//   //       toOrganizationId: toOrgId,
//   //       userId: userId,
//   //     );
//   //
//   //     final hiveItemsSnapshot =
//   //     _chalanBox.values.whereType<Map>().cast<Map>().toList();
//   //
//   //     final report = _buildReportFromHive(
//   //       shipmentNo: snInt,
//   //       hiveItems: hiveItemsSnapshot,
//   //     );
//   //
//   //     await _chalanBox.clear();
//   //     _resetShipmentNo();
//   //
//   //     if (!mounted) return;
//   //
//   //     setState(() {
//   //       _intransitRows = [];
//   //       _selectedIntransitIndex = 0;
//   //       _intransitError = null;
//   //       itemQrData = null;
//   //       _goodQtyController.clear();
//   //       _isSubmitting = false;
//   //     });
//   //
//   //     Navigator.push(
//   //       context,
//   //       MaterialPageRoute(
//   //         builder: (_) => IsoShipmentPdfPage(
//   //           report: report,
//   //           initialTarget: PrintTarget.a4,
//   //         ),
//   //       ),
//   //     );
//   //   } catch (e) {
//   //     if (!mounted) return;
//   //     setState(() => _isSubmitting = false);
//   //
//   //     ScaffoldMessenger.of(context).showSnackBar(
//   //       SnackBar(
//   //         content: Text("Transect failed: $e"),
//   //         backgroundColor: Colors.red,
//   //       ),
//   //     );
//   //   } finally {
//   //     if (mounted && _isSubmitting) {
//   //       setState(() => _isSubmitting = false);
//   //     }
//   //   }
//   // }
//
//
//
//
//
//
//
//   void _clearSubmittedUiState() {
//     _intransitRows = [];
//     _selectedIntransitIndex = 0;
//     _intransitError = null;
//     _lotTotalQty = 0.0;
//     itemQrData = null;
//     _scanInventoryItemId = null;
//     _scanLocatorId = null;
//     _lastParsedOrgId = null;
//     _lastParsedItemCode = null;
//     _lastParsedLotNo = null;
//     _lastParsedItemName = null;
//     _goodQtyController.clear();
//
//     for (final controller in _rackCtrl.values) {
//       controller.dispose();
//     }
//
//     _rackCtrl.clear();
//     _rackEdited.clear();
//   }
//
//   Future<void> _submitTransfer() async {
//     if (_isSubmitting) return;
//
//     if (!_isBoxReady || _chalanBox.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "No items found. Please add items first.",
//           ),
//         ),
//       );
//       return;
//     }
//
//     if (_selectedToDepot == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Please select To Organization.",
//           ),
//         ),
//       );
//       return;
//     }
//
//     final snStr = _resolveShipmentNoForSubmit();
//
//     if (snStr == null || snStr.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Shipment No not found. Add at least 1 item first.",
//           ),
//         ),
//       );
//       return;
//     }
//
//     final snInt = int.tryParse(snStr.trim());
//
//     if (snInt == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             "Invalid Shipment No: $snStr",
//           ),
//         ),
//       );
//       return;
//     }
//
//     final toOrgId = _selectedToDepot!.organizationId;
//     final userId = loggedUser.userId.toString().trim();
//
//     if (userId.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Logged-in User ID not found."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     bool transectCompleted = false;
//
//     try {
//       final transectResponse = await _postTransectShipment(
//         shipmentNumber: snInt,
//         toOrganizationId: toOrgId,
//         userId: userId,
//       );
//
//       transectCompleted = true;
//
//       debugPrint("==========================================");
//       debugPrint("✅ TRANSECT SUCCESS");
//       debugPrint("SHIPMENT NO => $snInt");
//       debugPrint("USER ID     => $userId");
//       debugPrint("RESPONSE    => $transectResponse");
//       debugPrint("==========================================");
//
//       // Transect successful. The PDF page now reloads the shipment directly
//       // from the shipment-print API, so local temporary Hive data can be cleared.
//       await _chalanBox.clear();
//       _resetShipmentNo();
//
//       if (!mounted) return;
//
//       setState(() {
//         _clearSubmittedUiState();
//         _isSubmitting = false;
//       });
//
//       await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => IsoShipmentPdfPage(
//             userId: userId,
//             shipmentNo: snInt,
//             initialTarget: PrintTarget.a4,
//           ),
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//
//       if (_isSubmitting) {
//         setState(() => _isSubmitting = false);
//       }
//
//       var errorMsg = e.toString().trim();
//       if (errorMsg.startsWith("Exception: ")) {
//         errorMsg = errorMsg.replaceFirst("Exception: ", "").trim();
//       }
//
//       debugPrint("==========================================");
//       debugPrint(
//         transectCompleted
//             ? "❌ POST-TRANSECT FLOW ERROR"
//             : "❌ TRANSECT FAILED",
//       );
//       debugPrint("TRANSECT COMPLETED => $transectCompleted");
//       debugPrint("ERROR => $errorMsg");
//       debugPrint("==========================================");
//
//       await showDialog<void>(
//         context: context,
//         builder: (ctx) => AlertDialog(
//           title: Text(
//             transectCompleted
//                 ? "Shipment Completed"
//                 : "Transect Failed",
//           ),
//           content: Text(
//             transectCompleted
//                 ? "Transect completed successfully, but an error "
//                 "occurred while opening the PDF page.\n\n$errorMsg"
//                 : errorMsg,
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(ctx).pop(),
//               child: const Text("OK"),
//             ),
//           ],
//         ),
//       );
//     } finally {
//       if (mounted && _isSubmitting) {
//         setState(() => _isSubmitting = false);
//       }
//     }
//   }
//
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
//
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//     debugPrint("✅ FINAL BASE URL FROM CONFIG => $_baseUrl");
//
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
//             _kv("UOM:", r.uom.isEmpty ? "-" : r.uom),
//             const SizedBox(height: 12),
//             _kv("Locator:", locatorText),
//             const SizedBox(height: 8),
//             _kv("On Hand:", "${_fmtQtyText(r.rackQty)} ${r.uom}".trim()),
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
//
//                 setState(() {
//                   _lotTotalQty = _calculateLotTotalQty(_intransitRows);
//                 });
//
//                 if (selected) {
//                   _goodQtyController.text = _fmtQtyText(clamped);
//                 }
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
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.blue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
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
//         Text(
//           value ?? "-",
//           style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//         ),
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
//         appBar: AppBar(
//           title: Text("om10A${widget.fromName}"),
//           actions: [
//             IconButton(
//               tooltip: "Pending Shipment PDF",
//               onPressed: _showPendingPrintBottomSheet,
//               icon: const Icon(
//                 Icons.print_outlined,
//                 color: Colors.green,
//               ),
//             ),
//           ],
//         ),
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
//                         if (value == null) {
//                           return "Please Select From Organization";
//                         }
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
//                       onChanged: (value) async {
//                         if (value == null) return;
//
//                         if (_hasChalanItems) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text(
//                                 "Already items added. Can't change To Organization.",
//                               ),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         setState(() {
//                           _selectedToDepot = value;
//
//                           if (_selectedFromDepot?.organizationId ==
//                               value.organizationId) {
//                             _selectedFromDepot = null;
//                           }
//
//                           _tripList = [];
//                           _selectedTrip = null;
//                           _tripError = null;
//                         });
//
//                         await _fetchTripList();
//                       },
//                       validator: (value) {
//                         if (value == null) {
//                           return "Please Select Organization";
//                         }
//                         return null;
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 12),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: CustomDropdownSearch<LotTrnDatum>(
//                   hintText: "Select Trip (Optional)",
//                   value: _selectedTrip,
//                   enabled: !_isLoadingTrip &&
//                       !_hasChalanItems &&
//                       _tripList.isNotEmpty,
//                   items: _tripList,
//                   onChanged: (value) {
//                     setState(() => _selectedTrip = value);
//                   },
//                   validator: (_) => null,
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
//               if (_isLoadingDepot)
//                 const Padding(
//                   padding: EdgeInsets.only(top: 6.0),
//                   child: Text(
//                     "Loading depot list...",
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 ),
//               if (_depotError != null)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 6.0),
//                   child: Text(
//                     "Depot error: $_depotError",
//                     style: const TextStyle(fontSize: 12, color: Colors.red),
//                   ),
//                 ),
//
//               const SizedBox(height: 12),
//
//
//               IndependentItemQrWidget(
//                 qrType: "Item QR",
//                 defaultOrganizationId: _selectedFromDepot?.organizationId.toString(),
//                 enabled: true,
//
//                 onManualSubmit: (manualData) async {
//                   if (_selectedFromDepot == null || _selectedToDepot == null) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text(
//                           "Please select both From & To Depot before manual entry.",
//                         ),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     return;
//                   }
//
//                   final data = manualData.rawQrData;
//
//                   debugPrint("========== MANUAL ITEM QR START ==========");
//                   debugPrint("BASE URL => $_baseUrl");
//                   debugPrint("RAW MANUAL QR DATA => $data");
//                   debugPrint(
//                     "FROM ORG => ${_selectedFromDepot?.organizationId} | ${_selectedFromDepot?.organizationCode}",
//                   );
//                   debugPrint(
//                     "TO ORG   => ${_selectedToDepot?.organizationId} | ${_selectedToDepot?.organizationCode}",
//                   );
//                   debugPrint(
//                     "SCAN inventoryItemId => ${_extractInventoryItemIdFromScan(data)}",
//                   );
//                   debugPrint(
//                     "SCAN locatorId       => ${_extractLocatorIdFromScan(data)}",
//                   );
//                   debugPrint("========== MANUAL ITEM QR END ==========");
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
//
//                 onScanPressed: () async {
//                   if (_selectedFromDepot == null || _selectedToDepot == null) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text(
//                           "Please select both From & To Depot before scanning QR.",
//                         ),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     return;
//                   }
//
//                   // final controller = MobileScannerController();
//                   // final data = await buildScanner(context, controller);
//                   // controller.dispose();
//
//                   final data = await openSafeQrScanner(
//                     context,
//                     title: "Scan Item QR",
//                   );
//
//                   if (data.trim().isEmpty) return;
//
//                   debugPrint("========== QR SCAN START ==========");
//                   debugPrint("BASE URL => $_baseUrl");
//                   debugPrint("RAW QR DATA => $data");
//                   debugPrint(
//                     "FROM ORG => ${_selectedFromDepot?.organizationId} | ${_selectedFromDepot?.organizationCode}",
//                   );
//                   debugPrint(
//                     "TO ORG   => ${_selectedToDepot?.organizationId} | ${_selectedToDepot?.organizationCode}",
//                   );
//                   debugPrint(
//                     "SCAN inventoryItemId => ${_extractInventoryItemIdFromScan(data)}",
//                   );
//                   debugPrint(
//                     "SCAN locatorId       => ${_extractLocatorIdFromScan(data)}",
//                   );
//                   debugPrint("========== QR SCAN END ==========");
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
//               const SizedBox(height: 12),
//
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
//                   final selectedRow = (_intransitRows.isNotEmpty)
//                       ? _intransitRows[_selectedIntransitIndex]
//                       : null;
//
//                   final displayItemName = selectedRow != null
//                       ? "${selectedRow.itemCode}-${selectedRow.itemName}"
//                       : (_lastParsedItemName ?? itemQrData?.itemname ?? "");
//
//                   final displayLotNo =
//                   (_lastParsedLotNo ?? itemQrData?.lotno ?? "").toString();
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
//                         Text(
//                           displayItemName,
//                           style: textTheme.bodyMedium,
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           itemQrData?.custname ?? "",
//                           style: textTheme.bodyMedium,
//                         ),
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
//                                       displayLotNo,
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
//                                   Text(
//                                     "Qty ($selectedUom): ",
//                                     style: textTheme.bodyMedium,
//                                   ),
//                                   const SizedBox(width: 5),
//                                   Expanded(
//                                     child: Text(
//                                       _fmtQtyText(_lotTotalQty),
//                                       textAlign: TextAlign.right,
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         fontWeight: FontWeight.w700,
//                                       ),
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 10),
//                         const Divider(height: 1),
//                         if (_activeShipmentNo != null &&
//                             _activeShipmentNo!.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 8),
//                             child: Text(
//                               "Shipment No: $_activeShipmentNo",
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.w800,
//                               ),
//                             ),
//                           ),
//                         if (_isLoadingIntransit)
//                           const Padding(
//                             padding: EdgeInsets.only(top: 8),
//                             child: Text(
//                               "Fetching lot_trn_data...",
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey,
//                               ),
//                             ),
//                           ),
//                         if (!_isLoadingIntransit && _intransitError != null)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 8),
//                             child: Text(
//                               "Intransit API Error: $_intransitError",
//                               style: const TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.red,
//                               ),
//                             ),
//                           ),
//                         if (!_isLoadingIntransit &&
//                             _intransitRows.isNotEmpty) ...[
//                           Padding(
//                             padding:
//                             const EdgeInsets.only(top: 10, bottom: 8),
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
//                               separatorBuilder: (_, __) =>
//                               const SizedBox(height: 10),
//                               itemBuilder: (_, i) =>
//                                   _intransitTile(_intransitRows[i], i),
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
//               BlocBuilder<ItemQrCubit, ItemQrState>(
//                 builder: (context, state) {
//                   if (state is! ItemQrDataLoaded) {
//                     return const SizedBox.shrink();
//                   }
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
//                               content:
//                               Text("lot_trn_data list empty. Scan again."),
//                               backgroundColor: Colors.red,
//                             ),
//                           );
//                           return;
//                         }
//
//                         _applyClampToGoodQty();
//
//                         final picked =
//                         _intransitRows[_selectedIntransitIndex];
//                         final lot = (_lastParsedLotNo ?? itemQrData?.lotno ?? "")
//                             .toString()
//                             .trim();
//
//                         final itemNameToStore = picked.itemName.trim().isNotEmpty
//                             ? "${picked.itemCode}-${picked.itemName}"
//                             : (_lastParsedItemName ?? itemQrData?.itemname ?? "-");
//
//                         if (lot.isEmpty) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text("Lot No not found."),
//                             ),
//                           );
//                           return;
//                         }
//
//                         final k = _rowKey(picked);
//                         final double editedQty =
//                         (_rackEdited[k] ?? picked.rackQty);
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
//                               content: Text(
//                                 "Subinventory missing from picked rack.",
//                               ),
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
//                           final tripNo = (_selectedTrip?.tripNo ??
//                               _selectedTrip?.trip ??
//                               "")
//                               .toString()
//                               .trim();
//                           final tripName =
//                           (_selectedTrip?.trip ?? "").toString().trim();
//                           final driverId = (_selectedTrip?.driverId ?? "")
//                               .toString()
//                               .trim();
//
//                           final mapToStore = {
//                             'itemname': itemNameToStore,
//                             'custname': itemQrData?.custname,
//                             'lotno': lot,
//                             'goodQty': editedQty,
//                             'inventoryItemId': picked.inventoryItemId,
//                             'locatorId': picked.rackLocatorId,
//                             'locatorName': picked.rackLocator,
//                             'subinventory': picked.subinventory,
//                             'shipmentNo': shipmentNo,
//                             'orgId': orgIdToSend,
//                             'uom': picked.uom,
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
//                                   "Added successfully. Shipment No: $shipmentNo",
//                                 ),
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
//                         style: textTheme.bodyMedium!
//                             .copyWith(color: appTheme.white),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//
//               const SizedBox(height: 12),
//
//               // ValueListenableBuilder<Box>(
//               //   valueListenable: _chalanBox.listenable(),
//               //   builder: (context, box, _) {
//               //     if (box.isEmpty) {
//               //       return const Center(child: Text("No items added"));
//               //     }
//               //
//               //     final items = box.values.toList().cast<Map>();
//               //
//               //     return ListView.separated(
//               //       shrinkWrap: true,
//               //       physics: const NeverScrollableScrollPhysics(),
//               //       itemCount: items.length,
//               //       separatorBuilder: (_, __) =>
//               //       const SizedBox(height: 10),
//               //       itemBuilder: (_, i) {
//               //         final data = items[i];
//               //         final itemName = (data['itemname'] as String?) ?? "-";
//               //         final lotNo = (data['lotno'] as String?) ?? "-";
//               //         final goodQty = (data['goodQty'] ?? "-").toString();
//               //         final locatorName =
//               //         (data['locatorName'] ?? "").toString();
//               //         final uom =
//               //         (data['uom'] ?? data['UOM'] ?? '-').toString();
//               //
//               //         return Container(
//               //           padding: const EdgeInsets.all(14),
//               //           decoration: BoxDecoration(
//               //             color: Colors.white.withOpacity(0.65),
//               //             borderRadius: BorderRadius.circular(12),
//               //             border: Border.all(color: Colors.black12),
//               //           ),
//               //           child: Column(
//               //             crossAxisAlignment: CrossAxisAlignment.start,
//               //             children: [
//               //               Text(
//               //                 itemName,
//               //                 style: const TextStyle(
//               //                   fontSize: 16,
//               //                   fontWeight: FontWeight.bold,
//               //                 ),
//               //               ),
//               //               if (locatorName.isNotEmpty) ...[
//               //                 const SizedBox(height: 6),
//               //                 Text(
//               //                   "Locator: $locatorName",
//               //                   style: const TextStyle(
//               //                     fontSize: 12,
//               //                     color: Colors.black54,
//               //                   ),
//               //                 ),
//               //               ],
//               //               const SizedBox(height: 10),
//               //               Row(
//               //                 children: [
//               //                   Expanded(
//               //                     child: _buildInfoTile("Lot No", lotNo),
//               //                   ),
//               //                   Expanded(
//               //                     child: _buildInfoTile(
//               //                       "Good Qty",
//               //                       "$goodQty $uom",
//               //                     ),
//               //                   ),
//               //                 ],
//               //               ),
//               //             ],
//               //           ),
//               //         );
//               //       },
//               //     );
//               //   },
//               // ),
//
//
//               ValueListenableBuilder<Box>(
//                 valueListenable: _chalanBox.listenable(),
//                 builder: (context, box, _) {
//                   if (box.isEmpty) {
//                     return const Center(child: Text("No items added"));
//                   }
//
//                   final items = box.values.toList().cast<Map>();
//
//                   Future<void> deleteItem(int index) async {
//                     final shouldDelete = await showDialog<bool>(
//                       context: context,
//                       builder: (ctx) => AlertDialog(
//                         title: const Text("Delete Item"),
//                         content: const Text("Are you sure you want to delete this item?"),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.of(ctx).pop(false),
//                             child: const Text("No"),
//                           ),
//                           TextButton(
//                             onPressed: () => Navigator.of(ctx).pop(true),
//                             child: const Text(
//                               "Yes",
//                               style: TextStyle(color: Colors.red),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//
//                     if (shouldDelete != true) return;
//
//                     final key = box.keyAt(index);
//                     await box.delete(key);
//
//                     if (box.isEmpty) {
//                       _resetShipmentNo();
//                     }
//
//                     if (mounted) {
//                       setState(() {});
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("Item deleted successfully"),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                     }
//                   }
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
//                       final uom = (data['uom'] ?? data['UOM'] ?? '-').toString();
//
//                       // return Dismissible(
//                       //   key: ValueKey(box.keyAt(i)),
//                       //   direction: DismissDirection.endToStart,
//                       //   confirmDismiss: (_) async {
//                       //     await deleteItem(i);
//                       //     return false;
//                       //   },
//                       //   background: Container(
//                       //     alignment: Alignment.centerRight,
//                       //     padding: const EdgeInsets.only(right: 20),
//                       //     decoration: BoxDecoration(
//                       //       color: Colors.red,
//                       //       borderRadius: BorderRadius.circular(12),
//                       //     ),
//                       //     child: const Icon(
//                       //       Icons.delete,
//                       //       color: Colors.white,
//                       //     ),
//                       //   ),
//                       //   child: Container(
//                       //     padding: const EdgeInsets.all(14),
//                       //     decoration: BoxDecoration(
//                       //       color: Colors.white.withOpacity(0.65),
//                       //       borderRadius: BorderRadius.circular(12),
//                       //       border: Border.all(color: Colors.black12),
//                       //     ),
//                       //     child: Column(
//                       //       crossAxisAlignment: CrossAxisAlignment.start,
//                       //       children: [
//                       //         Row(
//                       //           children: [
//                       //             Expanded(
//                       //               child: Text(
//                       //                 itemName,
//                       //                 style: const TextStyle(
//                       //                   fontSize: 16,
//                       //                   fontWeight: FontWeight.bold,
//                       //                 ),
//                       //               ),
//                       //             ),
//                       //             IconButton(
//                       //               onPressed: () => deleteItem(i),
//                       //               icon: const Icon(
//                       //                 Icons.delete_outline,
//                       //                 color: Colors.red,
//                       //               ),
//                       //             ),
//                       //           ],
//                       //         ),
//                       //
//                       //         if (locatorName.isNotEmpty) ...[
//                       //           const SizedBox(height: 6),
//                       //           Text(
//                       //             "Locator: $locatorName",
//                       //             style: const TextStyle(
//                       //               fontSize: 12,
//                       //               color: Colors.black54,
//                       //             ),
//                       //           ),
//                       //         ],
//                       //
//                       //         const SizedBox(height: 10),
//                       //
//                       //         Row(
//                       //           children: [
//                       //             Expanded(
//                       //               child: _buildInfoTile("Lot No", lotNo),
//                       //             ),
//                       //             Expanded(
//                       //               child: _buildInfoTile(
//                       //                 "Good Qty",
//                       //                 "$goodQty $uom",
//                       //               ),
//                       //             ),
//                       //           ],
//                       //         ),
//                       //       ],
//                       //     ),
//                       //   ),
//                       // );
//
//
//                       return Dismissible(
//                         key: ValueKey(box.keyAt(i)),
//                         direction: DismissDirection.startToEnd, // left to right
//                         confirmDismiss: (_) async {
//                           await deleteItem(i);
//                           return false;
//                         },
//                         background: Container(
//                           alignment: Alignment.centerLeft,
//                           padding: const EdgeInsets.only(left: 20),
//                           decoration: BoxDecoration(
//                             color: Colors.red,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(
//                             Icons.delete,
//                             color: Colors.white,
//                           ),
//                         ),
//                         child: Container(
//                           padding: const EdgeInsets.all(14),
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.65),
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(color: Colors.black12),
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 itemName,
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//
//                               if (locatorName.isNotEmpty) ...[
//                                 const SizedBox(height: 6),
//                                 Text(
//                                   "Locator: $locatorName",
//                                   style: const TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.black54,
//                                   ),
//                                 ),
//                               ],
//
//                               const SizedBox(height: 10),
//
//                               Row(
//                                 children: [
//                                   Expanded(
//                                     child: _buildInfoTile("Lot No", lotNo),
//                                   ),
//                                   Expanded(
//                                     child: _buildInfoTile(
//                                       "Good Qty",
//                                       "$goodQty $uom",
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//
//
//
//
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
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                   ),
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
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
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
    _lotTotalQty = _calculateLotTotalQty(_intransitRows);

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

  // Last scanned QR parsed values.
  // Some item QR formats are line based:
  // 0 = Lot No, 1 = Org ID, 2 = Qty, 3 = Inventory Item ID,
  // 4 = Item Code - Item Name.
  int? _lastParsedOrgId;
  String? _lastParsedItemCode;
  String? _lastParsedLotNo;
  String? _lastParsedItemName;

  bool _isLoadingIntransit = false;
  String? _intransitError;
  List<IntransitRow> _intransitRows = [];
  int _selectedIntransitIndex = 0;

  // Blue card e same lot er total qty show korar jonno.
  // Rack list e individual locator/rack wise qty ager moto thakbe.
  double _lotTotalQty = 0.0;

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

  double _calculateLotTotalQty(List<IntransitRow> rows) {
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
      '/ords/rpro/invtran/Intransit_shipment',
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

    final lines = _scanLines(scan);

    // QR format:
    // 0 = Lot No
    // 1 = Org ID
    // 2 = Qty
    // 3 = Inventory Item ID
    // 4 = Item Code - Item Name
    if (lines.length >= 5 &&
        _looksLikeLotNo(lines[0]) &&
        _isDigits(lines[1]) &&
        double.tryParse(lines[2]) != null &&
        _isDigits(lines[3]) &&
        RegExp(r'^\s*\d{3,}\s*-').hasMatch(lines[4])) {
      return int.tryParse(lines[1]);
    }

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

    // 2) Label QR line based format, for example:
    // MA126061010961
    // 7161
    // 105.8
    // 5258546
    // 757574-MB Light Pink (PEXVFA95-3)
    if (lines.length >= 5 &&
        _looksLikeLotNo(lines[0]) &&
        _isDigits(lines[1]) &&
        double.tryParse(lines[2]) != null &&
        _isDigits(lines[3])) {
      final m = RegExp(r'^\s*(\d{3,})\s*-\s*.+$').firstMatch(lines[4]);
      if (m != null) return m.group(1)?.trim();
    }

    // 3) Any line like: 757574-MB Light Pink...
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

  bool _looksLikeLotNo(String? v) {
    if (v == null) return false;
    final s = v.trim();
    if (s.isEmpty) return false;
    if (s.length < 6) return false;
    if (!RegExp(r'\d').hasMatch(s)) return false;
    if (RegExp(r'^(tetrapack|tetra|pack|null)$', caseSensitive: false).hasMatch(s)) {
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

    // QR format:
    // 0 = Lot No
    // 1 = Org ID
    // 2 = Qty
    // 3 = Inventory Item ID
    // 4 = Item Code - Item Name
    if (lines.length >= 5 &&
        _looksLikeLotNo(lines[0]) &&
        _isDigits(lines[1]) &&
        double.tryParse(lines[2]) != null &&
        _isDigits(lines[3]) &&
        RegExp(r'^\s*\d{3,}\s*-').hasMatch(lines[4])) {
      return lines[0].trim();
    }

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

  Future<List<IntransitRow>> _fetchIntransit({
    required int orgId,
    required String itemCode,
    required String lotNo,
  }) async {
    final uri = _u(
      '/ords/rpro/invtran/Intransit_shipment',
      query: {
        'P_ORGANIZATION_ID': orgId,
        'P_ITEM_CODE': itemCode,
        'P_LOT_NUMBER': lotNo,
      },
    );

    debugPrint("========== API HIT AFTER QR ==========");
    debugPrint("METHOD => GET");
    debugPrint("BASE   => $_baseUrl");
    debugPrint("URL    => $uri");
    debugPrint("ORG ID => $orgId");
    debugPrint("ITEM   => $itemCode");
    debugPrint("LOT NO => $lotNo");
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
      _selectedIntransitIndex = 0;
      _lotTotalQty = 0.0;
      _lastParsedOrgId = null;
      _lastParsedItemCode = null;
      _lastParsedLotNo = null;
      _lastParsedItemName = null;
    });

    try {
      final orgId = _extractOrgIdFromScan(scanData) ??
          int.tryParse('${_selectedFromDepot!.organizationId}') ??
          0;

      String? itemCode = _extractItemCodeFromScan(scanData);
      String? lotNo = _extractLotNoFromScan(scanData);
      String? itemDisplayName = _extractItemDisplayNameFromScan(scanData);
      if (!_looksLikeLotNo(lotNo)) lotNo = null;

      final st = context.read<ItemQrCubit>().state;
      if (st is ItemQrDataLoaded) {
        itemCode ??= _extractItemCodeFromItemName(st.userBatchQrData.itemname);
        final lotFromCubit = st.userBatchQrData.lotno?.toString().trim();
        if (_looksLikeLotNo(lotFromCubit)) lotNo = lotFromCubit;
      }

      itemCode = itemCode?.trim();
      lotNo = lotNo?.trim();
      itemDisplayName = itemDisplayName?.trim();

      if ((itemDisplayName == null || itemDisplayName.isEmpty) &&
          itemCode != null &&
          itemCode.isNotEmpty) {
        itemDisplayName = itemCode;
      }

      _lastParsedOrgId = orgId;
      _lastParsedItemCode = itemCode;
      _lastParsedLotNo = lotNo;
      _lastParsedItemName = itemDisplayName;

      debugPrint("========== AFTER QR PARSE ==========");
      debugPrint("BASE URL        => $_baseUrl");
      debugPrint("PARSED orgId    => $orgId");
      debugPrint("PARSED itemCode => ${itemCode ?? '-'}");
      debugPrint("PARSED lotNo    => ${lotNo ?? '-'}");
      debugPrint("===================================");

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
        setState(() {
          _intransitError = "No lot_trn_data found.";
          _lotTotalQty = 0.0;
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

      // Blue card er qty hobe same lot er total qty.
      final totalLotQty = _calculateLotTotalQty(rows);

      debugPrint("========== LOT TOTAL QTY ==========");
      debugPrint("LOT TOTAL QTY => $totalLotQty");
      debugPrint("===================================");

      setState(() {
        _intransitRows = rows;
        _selectedIntransitIndex = 0;
        _lotTotalQty = totalLotQty;
        _lastParsedItemCode = first.itemCode.toString().trim().isNotEmpty
            ? first.itemCode.toString().trim()
            : _lastParsedItemCode;
        _lastParsedItemName = first.itemName.trim().isNotEmpty
            ? "${first.itemCode}-${first.itemName}"
            : _lastParsedItemName;
        _lastParsedLotNo = lotNo;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _intransitError = e.toString();
        _lotTotalQty = 0.0;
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
    required String lotNumber,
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
              builder: (_) => IsoShipmentPdfPage(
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

  // Search uses TextField's internally-managed controller. Do not dispose a
  // controller when showModalBottomSheet's Future finishes: the route may still
  // be animating out and TextField can be alive for another frame.
  Future<void> _showPendingPrintBottomSheet() async {
    final userId = loggedUser.userId.toString().trim();

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logged-in User ID not found.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Fetch once when the sheet opens, not during widget builds/search typing.
    Future<List<Map<String, dynamic>>> pendingFuture =
    _fetchPendingPrintShipments();
    String pendingSearchQuery = '';
    int searchFieldVersion = 0;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        // Move the sheet above the keyboard without making a fixed-height
        // Column overflow as the available height changes.
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: StatefulBuilder(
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
                      // A single scrollable handles the header, search and
                      // results, even while the keyboard/sheet is resizing.
                      child: CustomScrollView(
                        controller: scrollController,
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 10),
                                Center(
                                  child: Container(
                                    height: 4,
                                    width: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16, 14, 8, 10,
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
                                              'Pending Shipment PDF',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              'Tap a shipment to open PDF',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Refresh',
                                        onPressed: () {
                                          setModalState(() {
                                            pendingFuture =
                                                _fetchPendingPrintShipments();
                                          });
                                        },
                                        icon: const Icon(Icons.refresh_rounded),
                                      ),
                                      IconButton(
                                        tooltip: 'Close',
                                        onPressed: () =>
                                            Navigator.of(sheetContext).pop(),
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16, 0, 16, 12,
                                  ),
                                  child: TextField(
                                    // Changing the key resets TextField's own
                                    // controller when Clear is pressed.
                                    key: ValueKey<int>(searchFieldVersion),
                                    textInputAction: TextInputAction.search,
                                    autocorrect: false,
                                    decoration: InputDecoration(
                                      hintText:
                                      'Search shipment no, org, item or date',
                                      prefixIcon:
                                      const Icon(Icons.search_rounded),
                                      suffixIcon: pendingSearchQuery.isEmpty
                                          ? null
                                          : IconButton(
                                        tooltip: 'Clear search',
                                        onPressed: () {
                                          setModalState(() {
                                            pendingSearchQuery = '';
                                            searchFieldVersion++;
                                          });
                                        },
                                        icon: const Icon(
                                          Icons.close_rounded,
                                        ),
                                      ),
                                      isDense: true,
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Colors.blue,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    onChanged: (value) {
                                      setModalState(() {
                                        pendingSearchQuery =
                                            value.trim().toLowerCase();
                                      });
                                    },
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: Colors.grey.shade200,
                                ),
                              ],
                            ),
                          ),
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: pendingFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 44),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircularProgressIndicator(),
                                        SizedBox(height: 12),
                                        Text('Loading pending shipment PDFs...'),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (snapshot.hasError) {
                                final errorText = snapshot.error
                                    .toString()
                                    .replaceFirst('Exception: ', '');

                                return SliverToBoxAdapter(
                                  child: Padding(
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
                                          'Unable to load pending PDF list',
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
                                          icon: const Icon(Icons.refresh_rounded),
                                          label: const Text('Retry'),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              final list = snapshot.data ??
                                  <Map<String, dynamic>>[];

                              if (list.isEmpty) {
                                return SliverToBoxAdapter(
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
                                          'No pending PDF found',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          'All available shipment PDFs are already processed.',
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

                              final filteredList = pendingSearchQuery.isEmpty
                                  ? list
                                  : list.where((shipment) {
                                return [
                                  shipment['shipmentNo'],
                                  shipment['fromOrg'],
                                  shipment['toOrg'],
                                  shipment['firstItem'],
                                  shipment['transactionDate'],
                                ].any((value) => (value ?? '')
                                    .toString()
                                    .toLowerCase()
                                    .contains(pendingSearchQuery));
                              }).toList();

                              if (filteredList.isEmpty) {
                                return SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.search_off_rounded,
                                          size: 52,
                                          color: Colors.grey.shade400,
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          'No matching shipment found',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Try another shipment number or keyword.',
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

                              // Lazy item construction, with the same PDF
                              // card & navigation logic as before.
                              return SliverPadding(
                                padding: const EdgeInsets.fromLTRB(
                                  14, 12, 14, 24,
                                ),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                        (context, index) => _pendingShipmentCard(
                                      sheetContext: sheetContext,
                                      data: filteredList[index],
                                    ),
                                    childCount: filteredList.length,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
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










  // Future<void> _submitTransfer() async {
  //   if (_isSubmitting) return;
  //
  //   if (!_isBoxReady || _chalanBox.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("No items found. Please add items first.")),
  //     );
  //     return;
  //   }
  //
  //   if (_selectedToDepot == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Please select To Organization.")),
  //     );
  //     return;
  //   }
  //
  //   final snStr = _resolveShipmentNoForSubmit();
  //   if (snStr == null || snStr.trim().isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text("Shipment No not found. Add at least 1 item first."),
  //       ),
  //     );
  //     return;
  //   }
  //
  //   final snInt = int.tryParse(snStr.trim());
  //   if (snInt == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Invalid Shipment No: $snStr")),
  //     );
  //     return;
  //   }
  //
  //   final toOrgId = _selectedToDepot!.organizationId;
  //   final userId = loggedUser.userId.toString();
  //
  //   setState(() => _isSubmitting = true);
  //
  //   try {
  //     await _postTransectShipment(
  //       shipmentNumber: snInt,
  //       toOrganizationId: toOrgId,
  //       userId: userId,
  //     );
  //
  //     final hiveItemsSnapshot =
  //     _chalanBox.values.whereType<Map>().cast<Map>().toList();
  //
  //     final report = _buildReportFromHive(
  //       shipmentNo: snInt,
  //       hiveItems: hiveItemsSnapshot,
  //     );
  //
  //     await _chalanBox.clear();
  //     _resetShipmentNo();
  //
  //     if (!mounted) return;
  //
  //     setState(() {
  //       _intransitRows = [];
  //       _selectedIntransitIndex = 0;
  //       _intransitError = null;
  //       itemQrData = null;
  //       _goodQtyController.clear();
  //       _isSubmitting = false;
  //     });
  //
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (_) => IsoShipmentPdfPage(
  //           report: report,
  //           initialTarget: PrintTarget.a4,
  //         ),
  //       ),
  //     );
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() => _isSubmitting = false);
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text("Transect failed: $e"),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   } finally {
  //     if (mounted && _isSubmitting) {
  //       setState(() => _isSubmitting = false);
  //     }
  //   }
  // }







  void _clearSubmittedUiState() {
    _intransitRows = [];
    _selectedIntransitIndex = 0;
    _intransitError = null;
    _lotTotalQty = 0.0;
    itemQrData = null;
    _scanInventoryItemId = null;
    _scanLocatorId = null;
    _lastParsedOrgId = null;
    _lastParsedItemCode = null;
    _lastParsedLotNo = null;
    _lastParsedItemName = null;
    _goodQtyController.clear();

    for (final controller in _rackCtrl.values) {
      controller.dispose();
    }

    _rackCtrl.clear();
    _rackEdited.clear();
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

      // Transect successful. The PDF page now reloads the shipment directly
      // from the shipment-print API, so local temporary Hive data can be cleared.
      await _chalanBox.clear();
      _resetShipmentNo();

      if (!mounted) return;

      setState(() {
        _clearSubmittedUiState();
        _isSubmitting = false;
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => IsoShipmentPdfPage(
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
        errorMsg = errorMsg.replaceFirst("Exception: ", "").trim();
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
    _rackCtrl.clear();
    _rackEdited.clear();
    super.dispose();
  }

  Widget _intransitTile(IntransitRow r, int index) {
    final bool selected = index == _selectedIntransitIndex;
    final ctrl = _getRackCtrl(r);
    final key = _rowKey(r);

    final locatorText =
    r.rackLocator.isNotEmpty ? r.rackLocator : "${r.rackLocatorId}";

    return InkWell(
      onTap: () {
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

                setState(() {
                  _lotTotalQty = _calculateLotTotalQty(_intransitRows);
                });

                if (selected) {
                  _goodQtyController.text = _fmtQtyText(clamped);
                }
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
        appBar: AppBar(
          title: Text("om10A${widget.fromName}"),
          actions: [
            IconButton(
              tooltip: "Pending Shipment PDF",
              onPressed: _showPendingPrintBottomSheet,
              icon: const Icon(
                Icons.print_outlined,
                color: Colors.green,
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
                        });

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


              IndependentItemQrWidget(
                qrType: "Item QR",
                defaultOrganizationId: _selectedFromDepot?.organizationId.toString(),
                enabled: true,

                onManualSubmit: (manualData) async {
                  if (_selectedFromDepot == null || _selectedToDepot == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Please select both From & To Depot before manual entry.",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final data = manualData.rawQrData;

                  debugPrint("========== MANUAL ITEM QR START ==========");
                  debugPrint("BASE URL => $_baseUrl");
                  debugPrint("RAW MANUAL QR DATA => $data");
                  debugPrint(
                    "FROM ORG => ${_selectedFromDepot?.organizationId} | ${_selectedFromDepot?.organizationCode}",
                  );
                  debugPrint(
                    "TO ORG   => ${_selectedToDepot?.organizationId} | ${_selectedToDepot?.organizationCode}",
                  );
                  debugPrint(
                    "SCAN inventoryItemId => ${_extractInventoryItemIdFromScan(data)}",
                  );
                  debugPrint(
                    "SCAN locatorId       => ${_extractLocatorIdFromScan(data)}",
                  );
                  debugPrint("========== MANUAL ITEM QR END ==========");

                  if (context.mounted) {
                    context.read<ItemQrCubit>().setItemData(itemQrData: data);
                  }

                  _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
                  _scanLocatorId = _extractLocatorIdFromScan(data);

                  await _hitIntransitApiAfterScan(data);
                },

                onScanPressed: () async {
                  if (_selectedFromDepot == null || _selectedToDepot == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Please select both From & To Depot before scanning QR.",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // final controller = MobileScannerController();
                  // final data = await buildScanner(context, controller);
                  // controller.dispose();

                  final data = await openSafeQrScanner(
                    context,
                    title: "Scan Item QR",
                  );

                  if (data.trim().isEmpty) return;

                  debugPrint("========== QR SCAN START ==========");
                  debugPrint("BASE URL => $_baseUrl");
                  debugPrint("RAW QR DATA => $data");
                  debugPrint(
                    "FROM ORG => ${_selectedFromDepot?.organizationId} | ${_selectedFromDepot?.organizationCode}",
                  );
                  debugPrint(
                    "TO ORG   => ${_selectedToDepot?.organizationId} | ${_selectedToDepot?.organizationCode}",
                  );
                  debugPrint(
                    "SCAN inventoryItemId => ${_extractInventoryItemIdFromScan(data)}",
                  );
                  debugPrint(
                    "SCAN locatorId       => ${_extractLocatorIdFromScan(data)}",
                  );
                  debugPrint("========== QR SCAN END ==========");

                  if (context.mounted) {
                    context.read<ItemQrCubit>().setItemData(itemQrData: data);
                  }

                  _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
                  _scanLocatorId = _extractLocatorIdFromScan(data);

                  await _hitIntransitApiAfterScan(data);
                },
              ),











              const SizedBox(height: 12),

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

                  final selectedRow = (_intransitRows.isNotEmpty)
                      ? _intransitRows[_selectedIntransitIndex]
                      : null;

                  final displayItemName = selectedRow != null
                      ? "${selectedRow.itemCode}-${selectedRow.itemName}"
                      : (_lastParsedItemName ?? itemQrData?.itemname ?? "");

                  final displayLotNo =
                  (_lastParsedLotNo ?? itemQrData?.lotno ?? "").toString();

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
                          displayItemName,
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
                                      displayLotNo,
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
                                    child: Text(
                                      _fmtQtyText(_lotTotalQty),
                                      textAlign: TextAlign.right,
                                      style: textTheme.bodyMedium!.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      overflow: TextOverflow.ellipsis,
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

                        _applyClampToGoodQty();

                        final picked =
                        _intransitRows[_selectedIntransitIndex];
                        final lot = (_lastParsedLotNo ?? itemQrData?.lotno ?? "")
                            .toString()
                            .trim();

                        final itemNameToStore = picked.itemName.trim().isNotEmpty
                            ? "${picked.itemCode}-${picked.itemName}"
                            : (_lastParsedItemName ?? itemQrData?.itemname ?? "-");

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
                            'itemname': itemNameToStore,
                            'custname': itemQrData?.custname,
                            'lotno': lot,
                            'goodQty': editedQty,
                            'inventoryItemId': picked.inventoryItemId,
                            'locatorId': picked.rackLocatorId,
                            'locatorName': picked.rackLocator,
                            'subinventory': picked.subinventory,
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
                  );
                },
              ),

              const SizedBox(height: 12),

              // ValueListenableBuilder<Box>(
              //   valueListenable: _chalanBox.listenable(),
              //   builder: (context, box, _) {
              //     if (box.isEmpty) {
              //       return const Center(child: Text("No items added"));
              //     }
              //
              //     final items = box.values.toList().cast<Map>();
              //
              //     return ListView.separated(
              //       shrinkWrap: true,
              //       physics: const NeverScrollableScrollPhysics(),
              //       itemCount: items.length,
              //       separatorBuilder: (_, __) =>
              //       const SizedBox(height: 10),
              //       itemBuilder: (_, i) {
              //         final data = items[i];
              //         final itemName = (data['itemname'] as String?) ?? "-";
              //         final lotNo = (data['lotno'] as String?) ?? "-";
              //         final goodQty = (data['goodQty'] ?? "-").toString();
              //         final locatorName =
              //         (data['locatorName'] ?? "").toString();
              //         final uom =
              //         (data['uom'] ?? data['UOM'] ?? '-').toString();
              //
              //         return Container(
              //           padding: const EdgeInsets.all(14),
              //           decoration: BoxDecoration(
              //             color: Colors.white.withOpacity(0.65),
              //             borderRadius: BorderRadius.circular(12),
              //             border: Border.all(color: Colors.black12),
              //           ),
              //           child: Column(
              //             crossAxisAlignment: CrossAxisAlignment.start,
              //             children: [
              //               Text(
              //                 itemName,
              //                 style: const TextStyle(
              //                   fontSize: 16,
              //                   fontWeight: FontWeight.bold,
              //                 ),
              //               ),
              //               if (locatorName.isNotEmpty) ...[
              //                 const SizedBox(height: 6),
              //                 Text(
              //                   "Locator: $locatorName",
              //                   style: const TextStyle(
              //                     fontSize: 12,
              //                     color: Colors.black54,
              //                   ),
              //                 ),
              //               ],
              //               const SizedBox(height: 10),
              //               Row(
              //                 children: [
              //                   Expanded(
              //                     child: _buildInfoTile("Lot No", lotNo),
              //                   ),
              //                   Expanded(
              //                     child: _buildInfoTile(
              //                       "Good Qty",
              //                       "$goodQty $uom",
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //             ],
              //           ),
              //         );
              //       },
              //     );
              //   },
              // ),


              ValueListenableBuilder<Box>(
                valueListenable: _chalanBox.listenable(),
                builder: (context, box, _) {
                  if (box.isEmpty) {
                    return const Center(child: Text("No items added"));
                  }

                  final items = box.values.toList().cast<Map>();

                  Future<void> deleteItem(int index) async {
                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Delete Item"),
                        content: const Text("Are you sure you want to delete this item?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text("No"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text(
                              "Yes",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (shouldDelete != true) return;

                    final key = box.keyAt(index);
                    await box.delete(key);

                    if (box.isEmpty) {
                      _resetShipmentNo();
                    }

                    if (mounted) {
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Item deleted successfully"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final data = items[i];
                      final itemName = (data['itemname'] as String?) ?? "-";
                      final lotNo = (data['lotno'] as String?) ?? "-";
                      final goodQty = (data['goodQty'] ?? "-").toString();
                      final locatorName = (data['locatorName'] ?? "").toString();
                      final uom = (data['uom'] ?? data['UOM'] ?? '-').toString();

                      // return Dismissible(
                      //   key: ValueKey(box.keyAt(i)),
                      //   direction: DismissDirection.endToStart,
                      //   confirmDismiss: (_) async {
                      //     await deleteItem(i);
                      //     return false;
                      //   },
                      //   background: Container(
                      //     alignment: Alignment.centerRight,
                      //     padding: const EdgeInsets.only(right: 20),
                      //     decoration: BoxDecoration(
                      //       color: Colors.red,
                      //       borderRadius: BorderRadius.circular(12),
                      //     ),
                      //     child: const Icon(
                      //       Icons.delete,
                      //       color: Colors.white,
                      //     ),
                      //   ),
                      //   child: Container(
                      //     padding: const EdgeInsets.all(14),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white.withOpacity(0.65),
                      //       borderRadius: BorderRadius.circular(12),
                      //       border: Border.all(color: Colors.black12),
                      //     ),
                      //     child: Column(
                      //       crossAxisAlignment: CrossAxisAlignment.start,
                      //       children: [
                      //         Row(
                      //           children: [
                      //             Expanded(
                      //               child: Text(
                      //                 itemName,
                      //                 style: const TextStyle(
                      //                   fontSize: 16,
                      //                   fontWeight: FontWeight.bold,
                      //                 ),
                      //               ),
                      //             ),
                      //             IconButton(
                      //               onPressed: () => deleteItem(i),
                      //               icon: const Icon(
                      //                 Icons.delete_outline,
                      //                 color: Colors.red,
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //
                      //         if (locatorName.isNotEmpty) ...[
                      //           const SizedBox(height: 6),
                      //           Text(
                      //             "Locator: $locatorName",
                      //             style: const TextStyle(
                      //               fontSize: 12,
                      //               color: Colors.black54,
                      //             ),
                      //           ),
                      //         ],
                      //
                      //         const SizedBox(height: 10),
                      //
                      //         Row(
                      //           children: [
                      //             Expanded(
                      //               child: _buildInfoTile("Lot No", lotNo),
                      //             ),
                      //             Expanded(
                      //               child: _buildInfoTile(
                      //                 "Good Qty",
                      //                 "$goodQty $uom",
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // );


                      return Dismissible(
                        key: ValueKey(box.keyAt(i)),
                        direction: DismissDirection.startToEnd, // left to right
                        confirmDismiss: (_) async {
                          await deleteItem(i);
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        child: Container(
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
