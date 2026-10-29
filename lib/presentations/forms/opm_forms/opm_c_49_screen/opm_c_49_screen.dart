//
// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/opm_c_9_screen.dart';
// import 'package:pran_rfl_erp/app_data/models/locator_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
// import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
// import 'package:pran_rfl_erp/app_data/models/sub_inv_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_lable_wth_textfield.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/enums.dart';
// import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/locator_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/prod_batch_data_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/sub_inv_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/bloc/user_qr_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_basic_data_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/widgets/user_qr_print_widget.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/user_qr_save_no_lot_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';
//
// // ============================================================================
// // LOCAL SHIFT MODEL + BLOC
// // Everything related to the Change Shift dropdown is kept in this ONE file.
// // Shift list is always loaded directly from the fixed batchShift API.
// // ============================================================================
//
// class ShiftDataResponse {
//   final int? statusCode;
//   final String? message;
//   final List<ShiftData> shiftData;
//
//   const ShiftDataResponse({
//     this.statusCode,
//     this.message,
//     this.shiftData = const <ShiftData>[],
//   });
//
//   factory ShiftDataResponse.fromJson(String source) {
//     final dynamic decoded = jsonDecode(source);
//
//     if (decoded is! Map) {
//       throw const FormatException('Invalid shift API response');
//     }
//
//     return ShiftDataResponse.fromMap(
//       Map<String, dynamic>.from(decoded),
//     );
//   }
//
//   factory ShiftDataResponse.fromMap(Map<String, dynamic> json) {
//     final dynamic rawStatusCode = json['status_code'];
//     final dynamic rawShiftData = json['shift_data'];
//
//     final List<ShiftData> shifts = <ShiftData>[];
//
//     if (rawShiftData is List) {
//       for (final dynamic item in rawShiftData) {
//         if (item is Map) {
//           shifts.add(
//             ShiftData.fromMap(
//               Map<String, dynamic>.from(item),
//             ),
//           );
//         }
//       }
//     }
//
//     return ShiftDataResponse(
//       statusCode: rawStatusCode is int
//           ? rawStatusCode
//           : int.tryParse(rawStatusCode?.toString() ?? ''),
//       message: json['message']?.toString(),
//       shiftData: shifts,
//     );
//   }
// }
//
// class ShiftData {
//   final String? shiftName;
//
//   // The API sends FROM_SHIFT / TO_SHIFT as numbers such as 5000, 7000,
//   // 7001, 10000 etc. They are intentionally converted to String here.
//   // This prevents: type 'int' is not a subtype of type 'String?'
//   final String? fromShift;
//   final String? toShift;
//
//   final String? shiftDesc;
//   final int totalShiftHr;
//
//   const ShiftData({
//     this.shiftName,
//     this.fromShift,
//     this.toShift,
//     this.shiftDesc,
//     this.totalShiftHr = 0,
//   });
//
//   factory ShiftData.fromMap(Map<String, dynamic> json) {
//     final dynamic rawTotalShiftHr = json['TOTAL_SHIFT_HR'];
//
//     return ShiftData(
//       shiftName: json['SHIFT_NAME']?.toString(),
//       fromShift: json['FROM_SHIFT']?.toString(),
//       // Cat-E may not have TO_SHIFT; null is valid.
//       toShift: json['TO_SHIFT']?.toString(),
//       shiftDesc: json['SHIFT_DESC']?.toString(),
//       totalShiftHr: rawTotalShiftHr is int
//           ? rawTotalShiftHr
//           : int.tryParse(rawTotalShiftHr?.toString() ?? '') ?? 0,
//     );
//   }
//
//   @override
//   String toString() => shiftName ?? '';
// }
//
// @immutable
// sealed class ShiftDataEvent {}
//
// final class GetShiftData extends ShiftDataEvent {
//   GetShiftData();
// }
//
// final class ResetShiftData extends ShiftDataEvent {
//   ResetShiftData();
// }
//
// @immutable
// sealed class ShiftDataState {}
//
// final class ShiftDataInitial extends ShiftDataState {}
//
// final class ShiftDataLoading extends ShiftDataState {}
//
// final class ShiftDataSuccess extends ShiftDataState {
//   final List<ShiftData> shiftList;
//
//   ShiftDataSuccess({required this.shiftList});
// }
//
// final class ShiftDataError extends ShiftDataState {
//   final Object error;
//
//   ShiftDataError({required this.error});
// }
//
// class ShiftDataBloc extends Bloc<ShiftDataEvent, ShiftDataState> {
//   static const String _shiftApiUrl =
//       'https://e102.ideolive.com:8020/ords/rpro/batch/batchShift';
//
//   ShiftDataBloc() : super(ShiftDataInitial()) {
//     on<GetShiftData>(_onGetShiftData);
//     on<ResetShiftData>(_onResetShiftData);
//   }
//
//   Future<void> _onGetShiftData(
//       GetShiftData event,
//       Emitter<ShiftDataState> emit,
//       ) async {
//     emit(ShiftDataLoading());
//
//     try {
//       debugPrint('==========================================');
//       debugPrint('SHIFT API REQUEST');
//       debugPrint('POST $_shiftApiUrl');
//       debugPrint('==========================================');
//
//       final http.Response response = await http
//           .post(
//         Uri.parse(_shiftApiUrl),
//         headers: const <String, String>{
//           'Accept': 'application/json',
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint('SHIFT HTTP STATUS: ${response.statusCode}');
//       debugPrint('SHIFT API BODY: ${response.body}');
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           'Shift API HTTP ${response.statusCode}: '
//               '${response.reasonPhrase ?? 'Request failed'}',
//         );
//       }
//
//       final ShiftDataResponse decoded =
//       ShiftDataResponse.fromJson(response.body);
//
//       if (decoded.statusCode != 200) {
//         throw Exception(
//           decoded.message ?? 'Shift API returned an unsuccessful status',
//         );
//       }
//
//       if (decoded.shiftData.isEmpty) {
//         throw Exception('Shift list is empty');
//       }
//
//       debugPrint('TOTAL SHIFT FOUND: ${decoded.shiftData.length}');
//
//       for (final ShiftData shift in decoded.shiftData) {
//         debugPrint(
//           'SHIFT => ${shift.shiftName} | '
//               'FROM=${shift.fromShift} | '
//               'TO=${shift.toShift} | '
//               'DESC=${shift.shiftDesc}',
//         );
//       }
//
//       emit(
//         ShiftDataSuccess(
//           shiftList: List<ShiftData>.unmodifiable(decoded.shiftData),
//         ),
//       );
//     } catch (e, stackTrace) {
//       debugPrint('SHIFT API ERROR: $e');
//       debugPrint('$stackTrace');
//       emit(ShiftDataError(error: e));
//     }
//   }
//
//   Future<void> _onResetShiftData(
//       ResetShiftData event,
//       Emitter<ShiftDataState> emit,
//       ) async {
//     emit(ShiftDataInitial());
//   }
// }
//
// class OpmC49Screen extends StatelessWidget {
//   const OpmC49Screen({
//     super.key,
//     required this.fromName,
//     this.initialOrganizationId,
//     this.initialOrganizationCode,
//     this.initialBatchNo,
//   });
//
//   static const String routeName = "OPM-C-49-SCREEN";
//   static const String routePath = "/OPM-C-49-SCREEN";
//
//   final String fromName;
//
//   // Optional navigation handoff; existing Dashboard calls stay unchanged.
//   final int? initialOrganizationId;
//   final String? initialOrganizationCode;
//   final String? initialBatchNo;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => UserBasicDataBloc(getService())),
//         BlocProvider(create: (context) => ProdBatchDataBloc(getService())),
//         BlocProvider(create: (context) => UserQrSaveBloc(getService())),
//         BlocProvider(create: (context) => UserQrPrintBloc(getService())),
//         BlocProvider(create: (context) => SubInvListBloc(getService())),
//         BlocProvider(create: (context) => LocatorListBloc(getService())),
//         BlocProvider(create: (context) => ShiftDataBloc()),
//         BlocProvider(create: (context) => BatchCompActBloc(getService())),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<PendingJo>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserMachine>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserBatch>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<ShiftData>()),
//       ],
//       child: OpmC49ScreenBody(
//         fromName: fromName,
//         initialOrganizationId: initialOrganizationId,
//         initialOrganizationCode: initialOrganizationCode,
//         initialBatchNo: initialBatchNo,
//       ),
//     );
//   }
// }
//
// class OpmC49ScreenBody extends StatefulWidget {
//   const OpmC49ScreenBody({
//     super.key,
//     required this.fromName,
//     this.initialOrganizationId,
//     this.initialOrganizationCode,
//     this.initialBatchNo,
//   });
//
//   final String fromName;
//   final int? initialOrganizationId;
//   final String? initialOrganizationCode;
//   final String? initialBatchNo;
//
//   @override
//   State<OpmC49ScreenBody> createState() => _OpmC49ScreenBodyState();
// }
//
// class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody> {
//   bool _isOpeningBatchComplete = false;
//
//   // These flags affect ONLY navigation that explicitly supplies handoff data.
//   // A Dashboard open passes only fromName and never triggers auto-selection.
//   bool _handoffOrgApplied = false;
//   bool _handoffBatchApplied = false;
//   bool _handoffCancelledByUser = false;
//
//   bool get _hasHandoffOrganization =>
//       (widget.initialOrganizationId != null && widget.initialOrganizationId! > 0) ||
//           (widget.initialOrganizationCode?.trim().isNotEmpty ?? false);
//
//   bool get _hasHandoffBatch => widget.initialBatchNo?.trim().isNotEmpty ?? false;
//
//   bool _isHandoffOrganization(UserOrg org) {
//     final int? expectedId = widget.initialOrganizationId;
//     final String expectedCode = (widget.initialOrganizationCode ?? '').trim().toUpperCase();
//     final String actualCode = (org.organizationCode ?? '').trim().toUpperCase();
//
//     if (expectedId != null && expectedId > 0 && org.organizationId == expectedId) {
//       // Both ID and code were provided: never auto-select a conflicting org.
//       return expectedCode.isEmpty || actualCode.isEmpty || actualCode == expectedCode;
//     }
//     // Some API responses omit org IDs, so code matching is a safe fallback.
//     return expectedCode.isNotEmpty && actualCode == expectedCode;
//   }
//
//   void _tryApplyInitialOrganization(UserOrgState state) {
//     if (!mounted || !_hasHandoffOrganization || _handoffOrgApplied ||
//         _handoffCancelledByUser || state is! UserOrgSuccess) {
//       return;
//     }
//
//     UserOrg? match;
//     for (final UserOrg org in state.userOrg) {
//       if (_isHandoffOrganization(org)) {
//         match = org;
//         break;
//       }
//     }
//     if (match == null) {
//       debugPrint('OPM49 handoff: released organization is not available in user org list');
//       return;
//     }
//
//     _handoffOrgApplied = true;
//     // Use the same handler as a manual selection. It loads batch data and
//     // refreshes machine/QR data for the selected organization.
//     _onSelectOrg(match);
//   }
//
//   // Handoff selection is optional: Dashboard opens this page without these values.
//   // Batch numbers are compared against BOTH concrete model fields and safe
//   // serialized/display forms. Do not replace the selected UserBatch with a
//   // synthetic instance -- the dropdown must receive an item from prodBatchList.
//   bool _handoffBatchUnavailable = false;
//
//   String _normalizeHandoffBatch(dynamic value) {
//     if (value == null) return '';
//     var text = value.toString().trim().toUpperCase();
//     if (text.isEmpty || text == 'NULL' || text == '-') return '';
//     // Different ORDS endpoints may insert whitespace or separators.
//     text = text.replaceAll(RegExp(r'[\s\-_./]+'), '');
//     return text;
//   }
//
//   List<String> _candidateBatchNumbers(UserBatch batch) {
//     final candidates = <String>{};
//     void add(dynamic value) {
//       if (value == null) return;
//       if (value is Map || value is Iterable) return;
//       final text = value.toString().trim();
//       if (text.isNotEmpty && text.toLowerCase() != 'null' && text != '-') {
//         candidates.add(text);
//       }
//     }
//
//     final dynamic model = batch;
//     // Models from different versions of prod_batch_data_response.dart may
//     // expose different getters. Dynamic accesses are guarded intentionally.
//     for (final dynamic Function() read in <dynamic Function()>[
//           () => model.batchNo,
//           () => model.batchNumber,
//           () => model.batchNum,
//           () => model.batchName,
//           () => model.batchCode,
//           () => model.batch_no,
//           () => model.BATCH_NO,
//           () => model.batch,
//           () => model.batchNoText,
//           () => model.batchNumberText,
//           () => model.displayName,
//           () => model.name,
//     ]) {
//       try { add(read()); } catch (_) { /* getter absent in this model */ }
//     }
//
//     void readMap(dynamic raw, [int depth = 0]) {
//       if (depth > 2) return;
//       if (raw is String && (raw.startsWith('{') || raw.startsWith('['))) {
//         try { raw = jsonDecode(raw); } catch (_) { return; }
//       }
//       if (raw is List) {
//         for (final element in raw) { readMap(element, depth + 1); }
//       } else if (raw is Map) {
//         for (final entry in raw.entries) {
//           final key = entry.key.toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
//           if (<String>{'batchno', 'batchnumber', 'batchnum', 'batchname', 'batchcode', 'batch'}.contains(key)) {
//             add(entry.value);
//           } else if (entry.value is Map || entry.value is List) {
//             readMap(entry.value, depth + 1);
//           }
//         }
//       }
//     }
//
//     try { readMap(model.toMap()); } catch (_) { /* model may omit toMap */ }
//     try { readMap(model.toJson()); } catch (_) { /* model may omit toJson */ }
//     // This is how many custom searchable dropdowns display their selected item.
//     add(batch.toString());
//     return candidates.toList(growable: false);
//   }
//
//   bool _sameHandoffBatch(String candidate, String expected) {
//     final a = _normalizeHandoffBatch(candidate);
//     final b = _normalizeHandoffBatch(expected);
//     if (a.isEmpty || b.isEmpty) return false;
//     if (a == b) return true;
//
//     // E.g. UserBatch.toString() returns 'BATCH-260123 | ITEM-123'.
//     // A bounded match won't accidentally select batch 123 from batch 1234.
//     final rawCandidate = candidate.trim().toUpperCase();
//     final rawExpected = expected.trim().toUpperCase();
//     if (rawExpected.length < 3) return false;
//     final boundaryPattern = RegExp(
//       '(^|[^A-Z0-9])${RegExp.escape(rawExpected)}(\$|[^A-Z0-9])',
//     );
//     if (boundaryPattern.hasMatch(rawCandidate)) return true;
//
//     // Also recognize a named Batch No inside a compound dropdown label,
//     // without doing a broad substring match that could select another batch.
//     final labeled = RegExp(
//       r'BATCH\s*(?:NO|NUMBER|NAME)?\s*[:=#-]\s*([A-Z0-9_./-]+)',
//     ).firstMatch(rawCandidate);
//     if (labeled != null &&
//         _normalizeHandoffBatch(labeled.group(1)) == b) {
//       return true;
//     }
//     return false;
//   }
//
//   void _tryApplyInitialBatch(ProdBatchDataState state) {
//     if (!mounted || !_hasHandoffBatch || !_handoffOrgApplied ||
//         _handoffBatchApplied || _handoffCancelledByUser ||
//         state is! ProdBatchDataSuccess) {
//       return;
//     }
//
//     final currentOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     if (currentOrg == null || !_isHandoffOrganization(currentOrg)) return;
//
//     final expected = widget.initialBatchNo!.trim();
//     for (final batch in state.prodBatchList) {
//       final candidates = _candidateBatchNumbers(batch);
//       if (candidates.any((value) => _sameHandoffBatch(value, expected))) {
//         _handoffBatchApplied = true;
//         _handoffBatchUnavailable = false;
//         debugPrint('OPM49 handoff: selected released batch $expected');
//         _onSelectBatch(batch); // existing selection: qty + subinventory + shift
//         if (mounted) setState(() {});
//         return;
//       }
//     }
//
//     // Crucial distinction: a released batch may not yet be present in the WIP
//     // API response. The dropdown MUST NOT show a fabricated batch in this case.
//     debugPrint('OPM49 handoff: $expected missing from WIP API. '
//         'Returned ${state.prodBatchList.length} batches.');
//     for (final b in state.prodBatchList.take(8)) {
//       debugPrint('OPM49 WIP candidate: ${_candidateBatchNumbers(b).join(' | ')}');
//     }
//     if (!_handoffBatchUnavailable) {
//       setState(() => _handoffBatchUnavailable = true);
//     }
//   }
//
//   void _reloadHandoffBatches() {
//     final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     if (org == null || !_hasHandoffBatch) return;
//     setState(() => _handoffBatchUnavailable = false);
//     context.read<ProdBatchDataBloc>().add(
//       ProdBatchWipDataGet(
//         userId: loggedUser.userId,
//         orgid: org.organizationId?.toString() ?? '',
//         jobOrderNo: '',
//       ),
//     );
//   }
//
//   TextEditingController quantityTextController = TextEditingController();
//   FocusNode quantityFocusNode = FocusNode();
//
//   TextEditingController goodQtyTextController = TextEditingController();
//   FocusNode goodQtyFocusNode = FocusNode();
//
//   TextEditingController badQtyTextController = TextEditingController();
//   FocusNode badQtyFocusNode = FocusNode();
//
//   TextEditingController timeTextController = TextEditingController();
//
//   TextEditingController hrTextController = TextEditingController();
//   FocusNode hrFocusNode = FocusNode();
//
//   TextEditingController qrSearchController = TextEditingController();
//   String qrSearchText = "";
//
//   List<UserMachine> machineList = [];
//   GlobalKey<FormState> fromkey = GlobalKey();
//   late UserInfoModel loggedUser;
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     // ✅ Screen open হলেই fixed batchShift API থেকে shift list load হবে.
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       context.read<ShiftDataBloc>().add(GetShiftData());
//
//       // The global UserOrgBloc may already be in Success before this screen
//       // builds, so check its current state in addition to listening to changes.
//       if (_hasHandoffOrganization) {
//         _tryApplyInitialOrganization(context.read<UserOrgBloc>().state);
//       }
//       if (_hasHandoffBatch) {
//         _tryApplyInitialBatch(context.read<ProdBatchDataBloc>().state);
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     quantityTextController.dispose();
//     goodQtyTextController.dispose();
//     badQtyTextController.dispose();
//     quantityFocusNode.dispose();
//     goodQtyFocusNode.dispose();
//     badQtyFocusNode.dispose();
//     timeTextController.dispose();
//     hrTextController.dispose();
//     hrFocusNode.dispose();
//     qrSearchController.dispose();
//     super.dispose();
//   }
//
//   bool _customValidator() {
//     if (context.read<VariableStateHandlerCubit<UserOrg>>().state == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         CustomSnackBar.errorSnackber(message: "Please Select Org"),
//       );
//       return false;
//     }
//
//     // ✅ JO is OPTIONAL now -> no validation required
//
//     if (context.read<VariableStateHandlerCubit<UserBatch>>().state == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         CustomSnackBar.errorSnackber(message: "Please Select Batch"),
//       );
//       return false;
//     }
//
//     // ✅ Machine is OPTIONAL now -> no validation required
//
//     return true;
//   }
//
//   void _userQrSave() {
//     final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     final selectedMachine =
//         context.read<VariableStateHandlerCubit<UserMachine>>().state; // ✅ can be null
//     final selectedBatch =
//         context.read<VariableStateHandlerCubit<UserBatch>>().state;
//     final seletedShift =
//         context.read<VariableStateHandlerCubit<ShiftData>>().state;
//
//     final subInvCode =
//     context.read<LocatorListBloc>().state.selectedValue!.subinventoryCode!;
//     final locId =
//     context.read<LocatorListBloc>().state.selectedValue!.secondaryLocator!;
//     final locator =
//     context.read<LocatorListBloc>().state.selectedValue!.fullLocator!;
//
//     debugPrint("+++++++++++++production locator: ${locator}++++++++++++++++++++++++++++++++++++++");
//
//     context.read<UserQrSaveBloc>().add(
//       UserQrSaveWithTrnNoLot(
//         userid: loggedUser.userId,
//         itemid: selectedBatch!.inventoryItemId.toString(),
//         machine: selectedMachine?.machineName ?? "", // ✅ optional
//         batchid: selectedBatch.batchId.toString(),
//         orgid: selectedOrg!.organizationId.toString(),
//         goodQty: goodQtyTextController.text,
//         badQty: badQtyTextController.text,
//         qty: quantityTextController.text,
//         // Dropdown থেকে shift change করলে changed shift save হবে.
//         // Change না করলে batch-এর current shift save হবে.
//         shiftnm: seletedShift?.shiftName ?? selectedBatch.shiftName ?? "",
//         shiftFromTime: timeTextController.text,
//         subInvCode: subInvCode,
//         locId: locId,
//         locator: locator,
//         hr: hrTextController.text.isEmpty
//             ? 0
//             : (num.tryParse(hrTextController.text) ?? 0), // ✅ safe parse
//       ),
//     );
//   }
//
//   dynamic _onSelectOrg(UserOrg? value) {
//     FocusManager.instance.primaryFocus?.unfocus();
//
//     if (value == null) {
//       return;
//     }
//
//     // ✅ Org change হলে previous search clear হবে
//     qrSearchController.clear();
//     qrSearchText = "";
//
//     // ✅ Previous dependent selections/data clear
//     context.read<VariableStateHandlerCubit<UserMachine>>().reset();
//     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//     context.read<VariableStateHandlerCubit<PendingJo>>().reset();
//     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//     context.read<ProdBatchDataBloc>().add(ProdBatchDataReset());
//
//     context.read<SubInvListBloc>().add(SubInvListDeselect());
//     context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//     goodQtyTextController.clear();
//     badQtyTextController.clear();
//     quantityTextController.clear();
//     timeTextController.clear();
//     hrTextController.clear();
//
//     // ✅ First update selected Org.
//     context.read<VariableStateHandlerCubit<UserOrg>>().update(value);
//
//     // ✅ Shift list fixed API থেকে refresh হবে.
//     context.read<ShiftDataBloc>().add(GetShiftData());
//
//     // ✅ Org select করলেই ওই Org-এর ALL Batch load হবে.
//     // JO optional, তাই jobOrderNo empty পাঠানো হচ্ছে.
//     context.read<ProdBatchDataBloc>().add(
//       ProdBatchWipDataGet(
//         userId: loggedUser.userId,
//         orgid: value.organizationId?.toString() ?? "",
//         jobOrderNo: "",
//       ),
//     );
//
//     context.read<UserQrPrintBloc>().add(
//       GetUserQrPrintData(
//         userid: loggedUser.userId,
//         orgid: value.organizationId?.toString() ?? "", type: 'NO_LOT',
//       ),
//     );
//
//     // ✅ Machine + optional JO list load হবে আগের মতোই.
//     context.read<UserBasicDataBloc>().add(
//       UserBasicDataGet2(
//         userId: loggedUser.userId,
//         orgid: value.organizationId?.toString() ?? "",
//         orgCode: value.organizationCode ?? "",
//       ),
//     );
//   }
//
//   // ✅ Machine optional: null হলে reset হবে, না হলে update
//   dynamic _onSelectMachine(UserMachine? value) {
//     FocusManager.instance.primaryFocus?.unfocus();
//     if (value == null) {
//       context.read<VariableStateHandlerCubit<UserMachine>>().reset();
//       return;
//     }
//     context.read<VariableStateHandlerCubit<UserMachine>>().update(value);
//   }
//
//   dynamic _onSelectJO(PendingJo? value) {
//     FocusManager.instance.primaryFocus?.unfocus();
//
//     final selectedOrg =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//     if (selectedOrg == null) {
//       return;
//     }
//
//     // ✅ JO optional:
//     // JO clear/null হলে আবার selected Org-এর ALL Batch load হবে.
//     if (value == null) {
//       context.read<VariableStateHandlerCubit<PendingJo>>().reset();
//       context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//       context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//       context.read<SubInvListBloc>().add(SubInvListDeselect());
//       context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//       goodQtyTextController.clear();
//       badQtyTextController.clear();
//       quantityTextController.clear();
//       timeTextController.clear();
//       hrTextController.clear();
//
//       context.read<ProdBatchDataBloc>().add(
//         ProdBatchWipDataGet(
//           userId: loggedUser.userId,
//           orgid: selectedOrg.organizationId?.toString() ?? "",
//           jobOrderNo: "",
//         ),
//       );
//       return;
//     }
//
//     context.read<VariableStateHandlerCubit<PendingJo>>().update(value);
//
//     // ✅ JO select করলে শুধু ওই JO-এর Batch দেখাবে.
//     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//     context.read<SubInvListBloc>().add(SubInvListDeselect());
//     context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//     goodQtyTextController.clear();
//     badQtyTextController.clear();
//     quantityTextController.clear();
//     timeTextController.clear();
//     hrTextController.clear();
//
//     // ✅ Fresh shift list fixed batchShift API থেকে load
//     context.read<ShiftDataBloc>().add(GetShiftData());
//
//     context.read<ProdBatchDataBloc>().add(
//       ProdBatchWipDataGet(
//         userId: loggedUser.userId,
//         orgid: selectedOrg.organizationId?.toString() ?? "",
//         jobOrderNo: value.jobOrderNo ?? "",
//       ),
//     );
//   }
//
//   dynamic _onSelectBatch(UserBatch? value) {
//     FocusManager.instance.primaryFocus?.unfocus();
//
//     if (value == null) {
//       return;
//     }
//
//     // ✅ Selected batch update
//     context.read<VariableStateHandlerCubit<UserBatch>>().update(value);
//
//     // ✅ Every batch selection starts with a clean changed-shift selection
//     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//     timeTextController.clear();
//     hrTextController.clear();
//
//     // ✅ IMPORTANT FIX:
//     // ShiftDataBloc কোনো কারণে Initial/Error/Reset state-এ থাকলেও
//     // batch select করলেই shift list আবার load হবে.
//     context.read<ShiftDataBloc>().add(GetShiftData());
//
//     goodQtyTextController.text = value.totalPQty?.toString() ?? "0";
//     badQtyTextController.text = "0";
//     quantityTextController.text = value.totalPQty?.toString() ?? "0";
//
//     // ✅ Previous Sub Inventory + Locator clear
//     context.read<SubInvListBloc>().add(SubInvListDeselect());
//     context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//     final selectedOrg =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//     if (selectedOrg?.organizationId != null && value.inventoryItemId != null) {
//       context.read<SubInvListBloc>().add(
//         SubInvListGet(
//           orgId: selectedOrg!.organizationId!,
//           itemId: value.inventoryItemId!,
//         ),
//       );
//     }
//   }
//
//   // Complete the currently selected batch; no separate batch list is needed.
//   Future<void> _completeSelectedBatch() async {
//     final selectedOrg =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     final selectedBatch =
//         context.read<VariableStateHandlerCubit<UserBatch>>().state;
//
//     // Both selections are required for this action.
//     if (selectedOrg == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please Select Org first.')),
//       );
//       return;
//     }
//
//     if (selectedBatch == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please Select Batch first.')),
//       );
//       return;
//     }
//
//     final int? batchId = int.tryParse(selectedBatch.batchId.toString());
//     if (batchId == null || batchId <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Invalid Batch ID.')),
//       );
//       return;
//     }
//
//     if (context.read<BatchCompActBloc>().state.saveStatus ==
//         RequestStatus.loading) {
//       return;
//     }
//
//     final bool? confirmed = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Batch Complete'),
//         content: const Text('Do you want to complete the batch?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(dialogContext).pop(false),
//             child: const Text('No'),
//           ),
//           FilledButton(
//             onPressed: () => Navigator.of(dialogContext).pop(true),
//             child: const Text('Yes'),
//           ),
//         ],
//       ),
//     );
//
//     if (!mounted || confirmed != true) return;
//
//     // Do not complete a stale selection if it changed while dialog was open.
//     final currentOrg =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     final currentBatch =
//         context.read<VariableStateHandlerCubit<UserBatch>>().state;
//     if (currentOrg == null || currentBatch == null ||
//         currentOrg.organizationId != selectedOrg.organizationId ||
//         int.tryParse(currentBatch.batchId.toString()) != batchId) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Selection changed. Please try again.')),
//       );
//       return;
//     }
//
//     if (context.read<BatchCompActBloc>().state.saveStatus ==
//         RequestStatus.loading) return;
//
//     context.read<BatchCompActBloc>().add(
//       CompleteBatch(userId: loggedUser.userId, batchId: batchId),
//     );
//   }
//
//   // Run only on a successful response from the existing completeBatch API.
//   void _onSelectedBatchCompleted() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Batch completed successfully.')),
//     );
//
//     final selectedOrg =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     final selectedJo =
//         context.read<VariableStateHandlerCubit<PendingJo>>().state;
//
//     // Clear previously selected batch and its dependent fields.
//     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//     context.read<SubInvListBloc>().add(SubInvListDeselect());
//     context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//     quantityTextController.clear();
//     goodQtyTextController.clear();
//     badQtyTextController.clear();
//     timeTextController.clear();
//     hrTextController.clear();
//
//     if (selectedOrg == null) return;
//
//     context.read<ProdBatchDataBloc>().add(
//       ProdBatchWipDataGet(
//         userId: loggedUser.userId,
//         orgid: selectedOrg.organizationId?.toString() ?? '',
//         jobOrderNo: selectedJo?.jobOrderNo ?? '',
//       ),
//     );
//     context.read<UserQrPrintBloc>().add(
//       GetUserQrPrintData(
//         userid: loggedUser.userId,
//         orgid: selectedOrg.organizationId?.toString() ?? '',
//         type: 'NO_LOT',
//       ),
//     );
//   }
//
//   void _addSearchValue(List<String> values, dynamic value) {
//     if (value == null) return;
//
//     if (value is Map) {
//       for (final item in value.values) {
//         _addSearchValue(values, item);
//       }
//       return;
//     }
//
//     if (value is Iterable && value is! String) {
//       for (final item in value) {
//         _addSearchValue(values, item);
//       }
//       return;
//     }
//
//     final text = value.toString().trim().toLowerCase();
//     if (text.isNotEmpty && text != "null") {
//       values.add(text);
//     }
//   }
//
//   void _addSafeSearchValue(
//       List<String> values,
//       dynamic Function() getter,
//       ) {
//     try {
//       _addSearchValue(values, getter());
//     } catch (_) {
//       // Ignore missing model fields safely.
//     }
//   }
//
//   String _qrSearchableText(dynamic data) {
//     final values = <String>[];
//
//     // ✅ These are the exact fields used inside UserQrPrintWidget.
//     _addSafeSearchValue(values, () => data.jobno);
//     _addSafeSearchValue(values, () => data.itemname);
//     _addSafeSearchValue(values, () => data.goodQty);
//     _addSafeSearchValue(values, () => data.locLocator);
//
//     // ✅ Extra fallback: also search all toJson() values if available.
//     try {
//       _addSearchValue(values, data.toJson());
//     } catch (_) {
//       _addSearchValue(values, data.toString());
//     }
//
//     return values.toSet().join(" ");
//   }
//
//   // Open Batch Complete only after New Production save is successful.
//   // Prevent duplicate navigations if the save-success state is emitted again.
//   // Capture the real selected batch number BEFORE clearing the selection
//   // following a successful New Production save. Dashboard calls still work.
//   String _batchNoForCompleteHandoff(UserBatch? selectedBatch) {
//     if (selectedBatch == null) return '';
//
//     // If Batch Release supplied and auto-selected this exact batch, use the
//     // original API batch number rather than a potentially formatted label.
//     if (_handoffBatchApplied && !_handoffCancelledByUser && _hasHandoffBatch) {
//       return widget.initialBatchNo!.trim();
//     }
//
//     // UserBatch model versions have different batch number field names.
//     // _candidateBatchNumbers already checks known getters and toMap/toJson.
//     final List<String> candidates = _candidateBatchNumbers(selectedBatch);
//     for (final String candidate in candidates) {
//       final String number = candidate.trim();
//       if (number.isEmpty ||
//           number == '-' ||
//           number.startsWith('Instance of ') ||
//           number.contains(' | ')) {
//         continue;
//       }
//       return number;
//     }
//
//     debugPrint('OPM49: Could not read Batch No from the selected UserBatch');
//     return '';
//   }
//
//   Future<void> _openBatchCompleteAfterSave(String savedBatchNo) async {
//     if (!mounted || _isOpeningBatchComplete) return;
//
//     _isOpeningBatchComplete = true;
//     try {
//       await Navigator.of(context).push<void>(
//         MaterialPageRoute<void>(
//           builder: (_) => OpmC9Screen(
//             fromName: 'Batch Complete',
//             initialBatchNo: savedBatchNo.isEmpty ? null : savedBatchNo,
//           ),
//         ),
//       );
//     } finally {
//       _isOpeningBatchComplete = false;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocListener(
//       listeners: [
//         BlocListener<UserOrgBloc, UserOrgState>(
//           listener: (context, state) => _tryApplyInitialOrganization(state),
//         ),
//         BlocListener<ProdBatchDataBloc, ProdBatchDataState>(
//           listener: (context, state) => _tryApplyInitialBatch(state),
//         ),
//       ],
//       child: BlocListener<UserQrSaveBloc, UserQrSaveState>(
//         listener: (context, state) {
//           if (state is UserQrSaveSuccess) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               CustomSnackBar.successSnackber(message: "Successfully Added.."),
//             );
//
//             quantityTextController.clear();
//             goodQtyTextController.clear();
//             badQtyTextController.clear();
//             hrTextController.clear();
//             timeTextController.clear();
//
//             // Read Batch No BEFORE UserBatch cubit is reset below.
//             final UserBatch? savedBatch =
//                 context.read<VariableStateHandlerCubit<UserBatch>>().state;
//             final String savedBatchNo = _batchNoForCompleteHandoff(savedBatch);
//
//             final selectedOrg =
//                 context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//             context.read<VariableStateHandlerCubit<UserMachine>>().reset();
//             context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//             context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//             context.read<SubInvListBloc>().add(SubInvListDeselect());
//             context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//             // ✅ IMPORTANT: Shift list reset করবো না.
//             // শুধু selected changed shift উপরে reset হয়েছে.
//             // এতে next batch-এ dropdown hide হবে না.
//
//             if (selectedOrg != null) {
//               context.read<UserBasicDataBloc>().add(
//                 UserBasicDataGet2(
//                   userId: loggedUser.userId,
//                   orgid: selectedOrg.organizationId?.toString() ?? "",
//                   orgCode: selectedOrg.organizationCode ?? "",
//                 ),
//               );
//
//               context.read<UserQrPrintBloc>().add(
//                 GetUserQrPrintData(
//                   userid: loggedUser.userId,
//                   orgid: selectedOrg.organizationId?.toString() ?? "", type: 'NO_LOT',
//                 ),
//               );
//             }
//
//             // Navigate only on a successful Save; errors stay on OPM-C-49.
//             _openBatchCompleteAfterSave(savedBatchNo);
//           }
//
//           if (state is UserQrSaveError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               CustomSnackBar.errorSnackber(message: state.error.toString()),
//             );
//           }
//         },
//         child: BlocListener<BatchCompActBloc, BatchCompActState>(
//           listener: (context, state) {
//             if (state.saveStatus == RequestStatus.success) {
//               _onSelectedBatchCompleted();
//             } else if (state.saveStatus == RequestStatus.failure) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text(state.error?.toString() ?? 'Batch completion failed.'),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           },
//           child: Scaffold(
//             resizeToAvoidBottomInset: false,
//             appBar: CommonAppBar(appBartitle: "oppm49"+widget.fromName),
//             floatingActionButton: BlocBuilder<BatchCompActBloc, BatchCompActState>(
//               builder: (context, state) {
//                 final bool isCompleting =
//                     state.saveStatus == RequestStatus.loading;
//                 return FloatingActionButton(
//                   heroTag: 'opm49-batch-complete',
//                   tooltip: isCompleting ? 'Completing Batch...' : 'Complete Batch',
//                   onPressed: isCompleting ? null : _completeSelectedBatch,
//                   backgroundColor: Colors.teal.shade600,
//                   foregroundColor: Colors.white,
//                   shape: const CircleBorder(),
//                   child: isCompleting
//                       ? const SizedBox(
//                     width: 22,
//                     height: 22,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2.5,
//                       color: Colors.white,
//                     ),
//                   )
//                       : const Icon(Icons.task_alt, size: 27),
//                 );
//               },
//             ),
//             floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//             body: SingleChildScrollView(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 15),
//                 child: Column(
//                   children: [
//                     const SizedBox(height: 5),
//                     Form(
//                       key: fromkey,
//                       child: Column(
//                         children: [
//                           const SizedBox(height: 15),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: BlocBuilder<UserOrgBloc, UserOrgState>(
//                                   builder: (context, state) {
//                                     return CustomDropdownSearch<UserOrg>(
//                                       hintText: "Select Org",
//                                       value: context
//                                           .watch<VariableStateHandlerCubit<UserOrg>>()
//                                           .state,
//                                       enabled: state is UserOrgSuccess
//                                           ? state.userOrg.isNotEmpty
//                                           : false,
//                                       items: state is UserOrgSuccess ? state.userOrg : [],
//                                       onChanged: (value) {
//                                         setState(() {
//                                           _handoffCancelledByUser = true;
//                                           _handoffBatchUnavailable = false;
//                                         });
//                                         _onSelectOrg(value);
//                                       },
//                                     );
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 10),
//
//                               // ✅ Machine dropdown optional (label updated + null safe onChanged)
//                               Expanded(
//                                 child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
//                                   builder: (context, state) {
//                                     return CustomDropdownSearch<UserMachine>(
//                                       enabled: state is UserBasicDataSuccess
//                                           ? (state.prodBasicData.userMachineData?.isNotEmpty ??
//                                           false)
//                                           : false,
//                                       value: context
//                                           .watch<VariableStateHandlerCubit<UserMachine>>()
//                                           .state,
//                                       hintText: "Select Machine",
//                                       items: state is UserBasicDataSuccess
//                                           ? (state.prodBasicData.userMachineData ?? [])
//                                           : [],
//                                       onChanged: _onSelectMachine,
//                                     );
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 10),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
//                                   builder: (context, state) {
//                                     return CustomDropdownSearch<PendingJo>(
//                                       enabled: state is UserBasicDataSuccess
//                                           ? (state.prodBasicData.pendingJoList?.isNotEmpty ??
//                                           false)
//                                           : false,
//                                       value: context
//                                           .watch<VariableStateHandlerCubit<PendingJo>>()
//                                           .state,
//                                       hintText: "Select JO (Optional)",
//                                       onChanged: (value) {
//                                         setState(() {
//                                           _handoffCancelledByUser = true;
//                                           _handoffBatchUnavailable = false;
//                                         });
//                                         _onSelectJO(value);
//                                       },
//                                       items: state is UserBasicDataSuccess
//                                           ? (state.prodBasicData.pendingJoList ?? [])
//                                           : [],
//                                     );
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: BlocBuilder<ProdBatchDataBloc, ProdBatchDataState>(
//                                   builder: (context, state) {
//                                     return CustomDropdownSearch<UserBatch>(
//                                       enabled: state is ProdBatchDataSuccess
//                                           ? state.prodBatchList.isNotEmpty
//                                           : false,
//                                       value: context
//                                           .watch<VariableStateHandlerCubit<UserBatch>>()
//                                           .state,
//                                       hintText: "Select Batch",
//                                       onChanged: (value) {
//                                         setState(() {
//                                           _handoffCancelledByUser = true;
//                                           _handoffBatchUnavailable = false;
//                                         });
//                                         _onSelectBatch(value);
//                                       },
//                                       items: state is ProdBatchDataSuccess
//                                           ? state.prodBatchList
//                                           : [],
//                                     );
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                           if (_hasHandoffBatch &&
//                               !_handoffBatchApplied &&
//                               _handoffBatchUnavailable &&
//                               !_handoffCancelledByUser)
//                             Padding(
//                               padding: const EdgeInsets.only(top: 6, bottom: 10),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       'Batch ${widget.initialBatchNo} is not available '
//                                           'in the WIP batch list yet.',
//                                       style: const TextStyle(
//                                         color: Colors.deepOrange,
//                                         fontSize: 12,
//                                       ),
//                                     ),
//                                   ),
//                                   TextButton.icon(
//                                     onPressed: _reloadHandoffBatches,
//                                     icon: const Icon(Icons.refresh, size: 17),
//                                     label: const Text('Reload'),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           const SizedBox(height: 10),
//                           Row(
//                             children: [
//                               BlocBuilder<SubInvListBloc, SubInvListState>(
//                                 builder: (context, state) {
//                                   return Expanded(
//                                     child: CustomDropdownSearch<SubInventory>(
//                                       enabled:
//                                       state.isSuccess ? state.subInvList.isNotEmpty : false,
//                                       value: state.selectedValue,
//                                       hintText: "Sub Inventory",
//                                       onChanged: (value) {
//                                         if (value != null) {
//                                           context.read<LocatorListBloc>().add(LocatorListDeselect());
//                                           context
//                                               .read<SubInvListBloc>()
//                                               .add(SubInvListSelect(selectedValue: value));
//
//                                           context.read<LocatorListBloc>().add(
//                                             LocatorListGet(
//                                               orgId: context
//                                                   .read<VariableStateHandlerCubit<UserOrg>>()
//                                                   .state!
//                                                   .organizationId ??
//                                                   0,
//                                               itemId: context
//                                                   .read<VariableStateHandlerCubit<UserBatch>>()
//                                                   .state!
//                                                   .inventoryItemId ??
//                                                   0,
//                                               subInvCode: value.secondaryInventory ?? "",
//                                             ),
//                                           );
//                                         }
//                                       },
//                                       items: state.subInvList,
//                                       validator: (value) {
//                                         if (value == null) {
//                                           return "Please Select Sub Inventory";
//                                         }
//                                         return null;
//                                       },
//                                     ),
//                                   );
//                                 },
//                               ),
//                               const SizedBox(width: 10),
//                               BlocBuilder<LocatorListBloc, LocatorListState>(
//                                 builder: (context, state) {
//                                   return Expanded(
//                                     child: CustomDropdownSearch<Locator>(
//                                       enabled: state.isSuccess
//                                           ? state.locatorList.isNotEmpty
//                                           : false,
//                                       value: state.selectedValue,
//                                       hintText: "Locator",
//                                       onChanged: (value) {
//                                         if (value != null) {
//                                           context
//                                               .read<LocatorListBloc>()
//                                               .add(LocatorListSelect(selectedValue: value));
//                                         }
//                                       },
//                                       items: state.locatorList,
//                                       validator: (value) {
//                                         if (value == null) {
//                                           return "Please Select Locator";
//                                         }
//                                         return null;
//                                       },
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 10),
//                           CommonLableWthTextField(
//                             lableName: "Good Qty",
//                             focusNode: goodQtyFocusNode,
//                             textController: goodQtyTextController,
//                             keyboardType: TextInputType.phone,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                               NumericalRangeFormatter(
//                                 min: 1.0,
//                                 max: context
//                                     .watch<VariableStateHandlerCubit<UserBatch>>()
//                                     .state
//                                     ?.totalPQty ??
//                                     0,
//                               ),
//                             ],
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return "Please Enter Good Quantity";
//                               }
//                               if ((num.tryParse(value) ?? 0) <= 0) {
//                                 return "Can't Be Zero";
//                               }
//                               return null;
//                             },
//                             onChanged: (value) {
//                               final goodQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
//                               badQtyTextController.text = "0";
//                               final badQty = badQtyTextController.text.isEmpty
//                                   ? 0
//                                   : (num.tryParse(badQtyTextController.text) ?? 0);
//                               quantityTextController.text = (goodQty + badQty).toString();
//                             },
//                           ),
//                           const SizedBox(height: 10),
//                           CommonLableWthTextField(
//                             lableName: "Bad Qty",
//                             focusNode: badQtyFocusNode,
//                             textController: badQtyTextController,
//                             keyboardType: TextInputType.phone,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                               // ✅ allow 0 for bad qty (optional fix; keeps your UI consistent)
//                               NumericalRangeFormatter(
//                                 min: 0.0,
//                                 max: context
//                                     .watch<VariableStateHandlerCubit<UserBatch>>()
//                                     .state
//                                     ?.totalPQty ??
//                                     0,
//                               ),
//                             ],
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return "Please Enter Bad Quantity";
//                               }
//                               return null;
//                             },
//                             onChanged: (value) {
//                               final badQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
//                               final goodQty = goodQtyTextController.text.isEmpty
//                                   ? 0
//                                   : (num.tryParse(goodQtyTextController.text) ?? 0);
//                               quantityTextController.text = (goodQty + badQty).toString();
//                             },
//                           ),
//                           const SizedBox(height: 10),
//                           CommonLableWthTextField(
//                             lableName: "Quantity",
//                             readOnly: true,
//                             focusNode: quantityFocusNode,
//                             textController: quantityTextController,
//                             keyboardType: TextInputType.phone,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                             ],
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return "Please Enter Quantity";
//                               }
//                               return null;
//                             },
//                             onChanged: (value) {},
//                           ),
//                           const SizedBox(height: 10),
//                         ],
//                       ),
//                     ),
//                     // ✅ FIXED: Shift section আর ShiftDataSuccess না হলে hide হবে না.
//                     // API loading/error/reset state-এও dropdown row visible থাকবে.
//                     BlocBuilder<ShiftDataBloc, ShiftDataState>(
//                       builder: (context, state) {
//                         final List<ShiftData> shiftList = state is ShiftDataSuccess
//                             ? state.shiftList
//                             : <ShiftData>[];
//
//                         return Row(
//                           children: [
//                             Expanded(
//                               flex: 2,
//                               child: CommonDropdownButton<ShiftData>(
//                                 hintText: state is ShiftDataLoading
//                                     ? "Loading Shift..."
//                                     : state is ShiftDataError
//                                     ? "Shift Load Failed"
//                                     : "Change Shift",
//                                 value: context
//                                     .watch<VariableStateHandlerCubit<ShiftData>>()
//                                     .state,
//                                 items: shiftList,
//                                 onChanged: (value) {
//                                   if (value == null) {
//                                     return;
//                                   }
//
//                                   context
//                                       .read<VariableStateHandlerCubit<ShiftData>>()
//                                       .update(value);
//
//                                   // batchShift API-এর FROM_SHIFT এখন numeric range
//                                   // (যেমন 5000, 7001), time string না।
//                                   // তাই এটাকে Change Time field-এ বসাব না।
//                                   timeTextController.clear();
//                                   hrTextController.clear();
//                                 },
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: CommonTextFieldWidget(
//                                 hintText: "Change Time",
//                                 controller: timeTextController,
//                                 readOnly: true,
//                                 textAlign: TextAlign.center,
//                                 onTap: () async {
//                                   try {
//                                     // Shift select না করলে default current time দিয়ে picker open হবে.
//                                     TimeOfDay initialTime = TimeOfDay.now();
//
//                                     if (timeTextController.text.trim().isNotEmpty) {
//                                       final parts =
//                                       timeTextController.text.trim().split(":");
//
//                                       if (parts.length == 2) {
//                                         final hour = int.tryParse(parts[0]);
//                                         final minute = int.tryParse(parts[1]);
//
//                                         if (hour != null &&
//                                             minute != null &&
//                                             hour >= 0 &&
//                                             hour <= 23 &&
//                                             minute >= 0 &&
//                                             minute <= 59) {
//                                           initialTime = TimeOfDay(
//                                             hour: hour,
//                                             minute: minute,
//                                           );
//                                         }
//                                       }
//                                     }
//
//                                     final pickedTime = await showTimePicker(
//                                       context: context,
//                                       initialTime: initialTime,
//                                     );
//
//                                     if (pickedTime != null && context.mounted) {
//                                       timeTextController.text =
//                                       "${pickedTime.hour.toString().padLeft(2, "0")}:${pickedTime.minute.toString().padLeft(2, "0")}";
//                                     }
//                                   } catch (e) {
//                                     log(e.toString());
//                                   }
//                                 },
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: CommonTextFieldWidget(
//                                 hintText: "Enter Hr",
//                                 controller: hrTextController,
//                                 focusNode: hrFocusNode,
//                                 textAlign: TextAlign.center,
//                                 inputFormatters: [
//                                   FilteringTextInputFormatter.digitsOnly,
//                                 ],
//                                 onTap: () {},
//                               ),
//                             ),
//                           ],
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 5),
//                     BlocBuilder<VariableStateHandlerCubit<UserBatch>, UserBatch?>(
//                       builder: (context, state) {
//                         // Dropdown-এর selected shift listen করছি।
//                         // User Cat-B select করলে blue card-এও সাথে সাথে Cat-B দেখাবে।
//                         final selectedShift = context
//                             .watch<VariableStateHandlerCubit<ShiftData>>()
//                             .state;
//
//                         if (state != null) {
//                           return Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
//                             decoration: BoxDecoration(
//                               color: appTheme.primary,
//                               borderRadius: BorderRadius.circular(5),
//                             ),
//                             child: Column(
//                               children: [
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Row(
//                                         crossAxisAlignment: CrossAxisAlignment.center,
//                                         children: [
//                                           Text(
//                                             "Shift:",
//                                             style: textTheme.bodyMedium!.copyWith(
//                                               color: appTheme.white,
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Text(
//                                               selectedShift?.shiftName ??
//                                                   state.shiftName ??
//                                                   "",
//                                               textAlign: TextAlign.right,
//                                               style: textTheme.bodyMedium!.copyWith(
//                                                 color: appTheme.white,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     const SizedBox(width: 10),
//                                     Expanded(
//                                       child: Row(
//                                         crossAxisAlignment: CrossAxisAlignment.center,
//                                         children: [
//                                           Text(
//                                             "Man Power:",
//                                             style: textTheme.bodyMedium!.copyWith(
//                                               color: appTheme.white,
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Text(
//                                               state.shiftManPower.toString(),
//                                               textAlign: TextAlign.right,
//                                               style: textTheme.bodyMedium!.copyWith(
//                                                 color: appTheme.white,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Row(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "B Qty: ",
//                                             style: textTheme.bodyMedium!.copyWith(
//                                               color: appTheme.white,
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Text(
//                                               state.originalQty.toString(),
//                                               textAlign: TextAlign.right,
//                                               style: textTheme.bodyMedium!.copyWith(
//                                                 color: appTheme.white,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     const SizedBox(width: 10),
//                                     Expanded(
//                                       child: Row(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "M Qty :",
//                                             style: textTheme.bodyMedium!.copyWith(
//                                               color: appTheme.white,
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Text(
//                                               state.totalQty.toString(),
//                                               textAlign: TextAlign.right,
//                                               style: textTheme.bodyMedium!.copyWith(
//                                                 color: appTheme.white,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     const SizedBox(width: 10),
//                                     Expanded(
//                                       child: Row(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "P Qty :",
//                                             style: textTheme.bodyMedium!.copyWith(
//                                               color: appTheme.white,
//                                             ),
//                                           ),
//                                           Expanded(
//                                             child: Text(
//                                               "${(state.originalQty ?? 0) - (state.totalQty ?? 0)}",
//                                               textAlign: TextAlign.right,
//                                               style: textTheme.bodyMedium!.copyWith(
//                                                 color: appTheme.white,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           );
//                         }
//                         return Container();
//                       },
//                     ),
//                     const SizedBox(height: 5),
//                     BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
//                       builder: (context, state) {
//                         return ElevatedButton(
//                           onPressed: state is UserQrSaveLoading
//                               ? () {}
//                               : () {
//                             if (fromkey.currentState!.validate()) {
//                               if (_customValidator()) {
//                                 _userQrSave();
//                               }
//                             }
//                           },
//                           child: Text(
//                             state is UserQrSaveLoading ? "Saving.." : "Save",
//                             style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                           ),
//                         );
//                       },
//                     ),
//                     BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
//                       builder: (context, state) {
//                         if (state is! UserQrPrintSuccess) {
//                           // ✅ List show না হলে search field hide থাকবে
//                           return const SizedBox.shrink();
//                         }
//
//                         final qrDataList = state.userBatchQrDataList.reversed.toList();
//
//                         if (qrDataList.isEmpty) {
//                           // ✅ Original list empty হলে search field hide থাকবে
//                           return const SizedBox.shrink();
//                         }
//
//                         final filteredQrDataList = qrSearchText.isEmpty
//                             ? qrDataList
//                             : qrDataList.where((data) {
//                           return _qrSearchableText(data).contains(qrSearchText);
//                         }).toList();
//
//                         return Column(
//                           children: [
//                             const SizedBox(height: 10),
//                             TextField(
//                               controller: qrSearchController,
//                               decoration: InputDecoration(
//                                 hintText: "Search Job Order / Item / Locator",
//                                 prefixIcon: const Icon(Icons.search),
//                                 suffixIcon: qrSearchText.isNotEmpty
//                                     ? IconButton(
//                                   icon: const Icon(Icons.clear),
//                                   onPressed: () {
//                                     qrSearchController.clear();
//                                     setState(() {
//                                       qrSearchText = "";
//                                     });
//                                   },
//                                 )
//                                     : null,
//                                 contentPadding: const EdgeInsets.symmetric(
//                                   horizontal: 12,
//                                   vertical: 10,
//                                 ),
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                   borderSide: BorderSide(color: appTheme.primary),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                   borderSide: BorderSide(
//                                     color: appTheme.primary,
//                                     width: 1.5,
//                                   ),
//                                 ),
//                               ),
//                               onChanged: (value) {
//                                 setState(() {
//                                   qrSearchText = value.trim().toLowerCase();
//                                 });
//                               },
//                             ),
//                             const SizedBox(height: 10),
//                             SizedBox(
//                               height: 300,
//                               child: filteredQrDataList.isEmpty
//                                   ? const Center(
//                                 child: Text(
//                                   "No data found",
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               )
//                                   : ListView.separated(
//                                 itemCount: filteredQrDataList.length,
//                                 separatorBuilder: (context, index) =>
//                                 const SizedBox(height: 10),
//                                 itemBuilder: (context, index) {
//                                   final userBatchQrData = filteredQrDataList[index];
//
//                                   return UserQrPrintWidget(
//                                     userBatchQrData: userBatchQrData,
//                                     onPressed: () async {
//                                       final userOrg = context
//                                           .read<VariableStateHandlerCubit<UserOrg>>()
//                                           .state!;
//
//                                       final bool? isPrinted =
//                                       await context.pushNamed<bool>(
//                                         PrintQrScreen.routeName,
//                                         extra: {
//                                           "userBatchQrData": userBatchQrData,
//                                           "userQrPrintBlocCtx": context,
//                                           "userOrg": userOrg,
//                                           "type": 'NO_LOT',
//                                         },
//                                       );
//
//                                       if (!context.mounted) return;
//
//                                       if (isPrinted == true) {
//                                         context.read<UserQrPrintBloc>().add(
//                                           GetUserQrPrintData(
//                                             userid: loggedUser.userId,
//                                             orgid: userOrg.organizationId
//                                                 .toString(), type: 'NO_LOT',
//                                           ),
//                                         );
//                                       }
//                                     },
//                                   );
//                                 },
//                               ),
//                             ),
//                           ],
//                         );
//                       },
//                     ),
//                     const SizedBox(height: 10),
//                   ],
//                 ),
//               ),
//             ),
//             bottomNavigationBar: const UserDetailsWidget(),
//           ), // Scaffold
//         ), // BatchCompActBloc listener
//       ), // UserQrSaveBloc listener
//     ); // Initial org + batch selection listeners
//   }
// }




import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/opm_c_9_screen.dart';
import 'package:pran_rfl_erp/app_data/models/locator_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/sub_inv_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_lable_wth_textfield.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';
import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/locator_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/prod_batch_data_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/sub_inv_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';

import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_basic_data_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/widgets/user_qr_print_widget.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/user_qr_save_no_lot_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';



// A product is now a concrete row from the selected batch's prod_batch_data.
// The Batch API returns one UserBatch per product, all sharing a batch_id.
class _Opm49BatchProduct {
  final UserBatch row;

  const _Opm49BatchProduct(this.row);

  String get itemCode => row.itemCode?.trim() ?? '';
  String get itemDescription => row.itemName?.trim() ?? '';
  int? get inventoryItemId => row.inventoryItemId;
  int? get materialDetailId => row.materialDetailId;
  num get suggestedGoodQty => row.totalPQty ?? 0;
  num get previouslyProducedQty => row.totalQty ?? 0;
  num get originalQty => row.originalQty ?? 0;
  String get shiftName => row.shiftName ?? '';

  String get label {
    final parts = [itemCode, itemDescription]
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? '-' : parts.join(' - ');
  }
}

// Only the batch number appears in the search popup and selected field.
// Product/quantity details remain sourced from real UserBatch model rows.
class _BatchNumberOption {
  final String number;

  const _BatchNumberOption(this.number);

  @override
  String toString() => number;

  @override
  bool operator ==(Object other) =>
      other is _BatchNumberOption && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

class ShiftDataResponse {
  final int? statusCode;
  final String? message;
  final List<ShiftData> shiftData;

  const ShiftDataResponse({
    this.statusCode,
    this.message,
    this.shiftData = const <ShiftData>[],
  });

  factory ShiftDataResponse.fromJson(String source) {
    final dynamic decoded = jsonDecode(source);

    if (decoded is! Map) {
      throw const FormatException('Invalid shift API response');
    }

    return ShiftDataResponse.fromMap(
      Map<String, dynamic>.from(decoded),
    );
  }

  factory ShiftDataResponse.fromMap(Map<String, dynamic> json) {
    final dynamic rawStatusCode = json['status_code'];
    final dynamic rawShiftData = json['shift_data'];

    final List<ShiftData> shifts = <ShiftData>[];

    if (rawShiftData is List) {
      for (final dynamic item in rawShiftData) {
        if (item is Map) {
          shifts.add(
            ShiftData.fromMap(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return ShiftDataResponse(
      statusCode: rawStatusCode is int
          ? rawStatusCode
          : int.tryParse(rawStatusCode?.toString() ?? ''),
      message: json['message']?.toString(),
      shiftData: shifts,
    );
  }
}

class ShiftData {
  final String? shiftName;


  final String? fromShift;
  final String? toShift;

  final String? shiftDesc;
  final int totalShiftHr;

  const ShiftData({
    this.shiftName,
    this.fromShift,
    this.toShift,
    this.shiftDesc,
    this.totalShiftHr = 0,
  });

  factory ShiftData.fromMap(Map<String, dynamic> json) {
    final dynamic rawTotalShiftHr = json['TOTAL_SHIFT_HR'];

    return ShiftData(
      shiftName: json['SHIFT_NAME']?.toString(),
      fromShift: json['FROM_SHIFT']?.toString(),
      // Cat-E may not have TO_SHIFT; null is valid.
      toShift: json['TO_SHIFT']?.toString(),
      shiftDesc: json['SHIFT_DESC']?.toString(),
      totalShiftHr: rawTotalShiftHr is int
          ? rawTotalShiftHr
          : int.tryParse(rawTotalShiftHr?.toString() ?? '') ?? 0,
    );
  }

  @override
  String toString() => shiftName ?? '';
}

@immutable
sealed class ShiftDataEvent {}

final class GetShiftData extends ShiftDataEvent {
  GetShiftData();
}

final class ResetShiftData extends ShiftDataEvent {
  ResetShiftData();
}

@immutable
sealed class ShiftDataState {}

final class ShiftDataInitial extends ShiftDataState {}

final class ShiftDataLoading extends ShiftDataState {}

final class ShiftDataSuccess extends ShiftDataState {
  final List<ShiftData> shiftList;

  ShiftDataSuccess({required this.shiftList});
}

final class ShiftDataError extends ShiftDataState {
  final Object error;

  ShiftDataError({required this.error});
}

class ShiftDataBloc extends Bloc<ShiftDataEvent, ShiftDataState> {
  static const String _shiftApiUrl =
      'https://e102.ideolive.com:8020/ords/rpro/batch/batchShift';

  ShiftDataBloc() : super(ShiftDataInitial()) {
    on<GetShiftData>(_onGetShiftData);
    on<ResetShiftData>(_onResetShiftData);
  }

  Future<void> _onGetShiftData(
      GetShiftData event,
      Emitter<ShiftDataState> emit,
      ) async {
    emit(ShiftDataLoading());

    try {
      debugPrint('==========================================');
      debugPrint('SHIFT API REQUEST');
      debugPrint('POST $_shiftApiUrl');
      debugPrint('==========================================');

      final http.Response response = await http
          .post(
        Uri.parse(_shiftApiUrl),
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint('SHIFT HTTP STATUS: ${response.statusCode}');
      debugPrint('SHIFT API BODY: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Shift API HTTP ${response.statusCode}: '
              '${response.reasonPhrase ?? 'Request failed'}',
        );
      }

      final ShiftDataResponse decoded =
      ShiftDataResponse.fromJson(response.body);

      if (decoded.statusCode != 200) {
        throw Exception(
          decoded.message ?? 'Shift API returned an unsuccessful status',
        );
      }

      if (decoded.shiftData.isEmpty) {
        throw Exception('Shift list is empty');
      }

      debugPrint('TOTAL SHIFT FOUND: ${decoded.shiftData.length}');

      for (final ShiftData shift in decoded.shiftData) {
        debugPrint(
          'SHIFT => ${shift.shiftName} | '
              'FROM=${shift.fromShift} | '
              'TO=${shift.toShift} | '
              'DESC=${shift.shiftDesc}',
        );
      }

      emit(
        ShiftDataSuccess(
          shiftList: List<ShiftData>.unmodifiable(decoded.shiftData),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('SHIFT API ERROR: $e');
      debugPrint('$stackTrace');
      emit(ShiftDataError(error: e));
    }
  }

  Future<void> _onResetShiftData(
      ResetShiftData event,
      Emitter<ShiftDataState> emit,
      ) async {
    emit(ShiftDataInitial());
  }
}

class OpmC49Screen extends StatelessWidget {
  const OpmC49Screen({
    super.key,
    required this.fromName,
    this.initialOrganizationId,
    this.initialOrganizationCode,
    this.initialBatchNo,
  });

  static const String routeName = "OPM-C-49-SCREEN";
  static const String routePath = "/OPM-C-49-SCREEN";

  final String fromName;

  // Optional navigation handoff; existing Dashboard calls stay unchanged.
  final int? initialOrganizationId;
  final String? initialOrganizationCode;
  final String? initialBatchNo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => UserBasicDataBloc(getService())),
        BlocProvider(create: (context) => ProdBatchDataBloc(getService())),
        BlocProvider(create: (context) => UserQrSaveBloc(getService())),
        BlocProvider(create: (context) => UserQrPrintBloc(getService())),
        BlocProvider(create: (context) => SubInvListBloc(getService())),
        BlocProvider(create: (context) => LocatorListBloc(getService())),
        BlocProvider(create: (context) => ShiftDataBloc()),
        BlocProvider(create: (context) => BatchCompActBloc(getService())),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<PendingJo>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserMachine>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserBatch>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<ShiftData>()),
      ],
      child: OpmC49ScreenBody(
        fromName: fromName,
        initialOrganizationId: initialOrganizationId,
        initialOrganizationCode: initialOrganizationCode,
        initialBatchNo: initialBatchNo,
      ),
    );
  }
}

class OpmC49ScreenBody extends StatefulWidget {
  const OpmC49ScreenBody({
    super.key,
    required this.fromName,
    this.initialOrganizationId,
    this.initialOrganizationCode,
    this.initialBatchNo,
  });

  final String fromName;
  final int? initialOrganizationId;
  final String? initialOrganizationCode;
  final String? initialBatchNo;

  @override
  State<OpmC49ScreenBody> createState() => _OpmC49ScreenBodyState();
}

class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody> with WidgetsBindingObserver {
  // Products are retrieved for the selected batch from
  // GET /ords/rpro/batch/batch_update?ptype=PRODUCTION.
  final TextEditingController _batchProductSearchController = TextEditingController();
  String _batchProductQuery = '';
  List<_Opm49BatchProduct> _batchProducts = <_Opm49BatchProduct>[];
  String? _batchProductsError;

  // Same PENDING_BATCH endpoint used in OPM-C-36 for Batch No dropdown.
  List<String> _pendingBatchNumbers = <String>[];
  String? _selectedPendingBatchNo;
  bool _isLoadingPendingBatches = false;
  String? _pendingBatchError;
  String? _pendingProductError;
  int? _pendingForOrganizationId;
  int _pendingBatchRequestId = 0;

  // Batch No comes from PENDING_BATCH; product rows from PRODUCTION.
  // Never use WIP prodBatchData as the source for selected-batch products.
  List<UserBatch> _resolvedPendingProductRows = <UserBatch>[];
  int _pendingProductRequestId = 0;
  String? _pendingDetailAttemptKey;
  bool _isLoadingPendingProductDetails = false;

  // Persist the incomplete form on this device, separately for each user.
  // Hive is already initialized by main.dart (Hive.initFlutter()).
  Box<String>? _productionDraftBox;
  late final String _productionDraftKey;
  bool _draftReady = false;
  bool _restoringProductionDraft = false;
  bool _suppressDraftWrites = false;
  // Prevent an org-only draft from being recreated immediately after Save.
  bool _draftClearedAfterSuccess = false;
  bool _applyingRestoredControllerValues = false;
  static const bool _showProductSearch = false; // Re-enable when needed.
  String _draftRestoreStep = '';
  Map<String, dynamic>? _productionDraftToRestore;
  String? _shiftNameToRestore;

  String _draftString(String key) =>
      _productionDraftToRestore?[key]?.toString().trim() ?? '';

  int? _draftInt(String key) =>
      int.tryParse(_draftString(key));

  // Write every change straight to the open Hive box; other routes can
  // immediately read the latest snapshot when returning to this screen.
  void _onProductionFieldChanged() {
    // A human edit made during a delayed locator/subinventory restoration
    // takes precedence over the stored values. Programmatic restoration is
    // excluded so it cannot accidentally cancel itself.
    if (_restoringProductionDraft && !_applyingRestoredControllerValues &&
        (_draftRestoreStep == 'subinventory' ||
            _draftRestoreStep == 'locator')) {
      _stopRestoringDraftForManualSelection();
    }
    _persistProductionDraft();
  }

  void _persistProductionDraft() {
    final box = _productionDraftBox;
    if (!_draftReady || _restoringProductionDraft ||
        _suppressDraftWrites || _draftClearedAfterSuccess ||
        box == null || !mounted) return;
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null) return;

    final shift = context.read<VariableStateHandlerCubit<ShiftData>>().state;
    final subInv = context.read<SubInvListBloc>().state.selectedValue;
    final locator = context.read<LocatorListBloc>().state.selectedValue;
    final selected = _selectedBatchProduct;
    final payload = jsonEncode(<String, dynamic>{
      'orgId': org.organizationId,
      'orgCode': org.organizationCode,
      'batchNo': _selectedPendingBatchNo,
      'inventoryItemId': selected?.inventoryItemId,
      'materialDetailId': selected?.materialDetailId,
      'goodQty': goodQtyTextController.text,
      'badQty': badQtyTextController.text,
      'hr': hrTextController.text,
      'shiftName': shift?.shiftName ?? '',
      'subInventory': subInv?.secondaryInventory,
      'locatorId': locator?.secondaryLocator,
      'locatorName': locator?.fullLocator,
    });
    // Hive updates its in-memory value immediately; do not postpone writes
    // behind an async Future chain, which can let the next page read stale data.
    box.put(_productionDraftKey, payload).catchError((Object error) {
      debugPrint('OPM49 draft write error: $error');
    });
  }

  void _clearProductionDraftAfterSuccess() {
    _suppressDraftWrites = true;
    _draftClearedAfterSuccess = true;
    _restoringProductionDraft = false;
    _productionDraftToRestore = null;
    final box = _productionDraftBox;
    if (box == null) return;
    box.delete(_productionDraftKey).catchError((Object error) {
      debugPrint('OPM49 draft delete error: $error');
    });
  }

  void _stopRestoringDraftForManualSelection() {
    if (!_restoringProductionDraft) return;
    _restoringProductionDraft = false;
    _productionDraftToRestore = null;
    _draftRestoreStep = '';
    _shiftNameToRestore = null;
  }

  void _finishRestoringDraft() {
    _restoringProductionDraft = false;
    _productionDraftToRestore = null;
    _draftRestoreStep = '';
    // Do not override a restored selection with navigation handoff data.
    final currentOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (currentOrg == null) {
      _tryApplyInitialOrganization(context.read<UserOrgBloc>().state);
    }
  }

  Future<void> _initializeProductionDraft() async {
    try {
      final box = await Hive.openBox<String>('opm49_unsaved_production');
      if (!mounted) return;
      _productionDraftBox = box;
      final stored = box.get(_productionDraftKey);
      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored);
        if (decoded is Map) {
          _productionDraftToRestore = Map<String, dynamic>.from(decoded);
          _restoringProductionDraft = true;
          _draftRestoreStep = 'organization';
          // Immediately make the saved Batch visible while its real Org and
          // PENDING_BATCH list are loading. Never submit it until its real
          // product data has been fetched and validated.
          final lastBatch = _cleanBatchNumber(_draftString('batchNo'));
          if (lastBatch.isNotEmpty) _selectedPendingBatchNo = lastBatch;
        }
      }
    } catch (error) {
      debugPrint('OPM49: Could not load saved draft: $error');
    } finally {
      if (!mounted) return;
      _draftReady = true;
      final orgState = context.read<UserOrgBloc>().state;
      if (orgState is UserOrgInitial || orgState is UserOrgError) {
        context.read<UserOrgBloc>().add(UserOrgGet(
          userId: loggedUser.userId, orgType: 'prod',
        ));
      }
      if (_restoringProductionDraft) {
        _tryRestoreOrganization(orgState);
      } else {
        _tryApplyInitialOrganization(orgState);
      }
    }
  }

  void _tryRestoreOrganization(UserOrgState state) {
    if (!mounted || !_restoringProductionDraft ||
        _draftRestoreStep != 'organization' || state is! UserOrgSuccess) return;
    final id = _draftInt('orgId');
    final code = _draftString('orgCode').toUpperCase();
    UserOrg? match;
    for (final option in state.userOrg) {
      if (id != null && option.organizationId == id &&
          (code.isEmpty ||
              (option.organizationCode ?? '').toUpperCase() == code)) {
        match = option;
        break;
      }
    }
    if (match == null) {
      debugPrint('OPM49: Stored Organization is not available yet; keeping draft.');
      return;
    }
    _draftRestoreStep = 'batch';
    _onSelectOrg(match);
  }

  void _tryRestoreBatchNumber() {
    if (!mounted || !_restoringProductionDraft ||
        _draftRestoreStep != 'batch') return;
    final requested = _draftString('batchNo');
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null ||
        _pendingForOrganizationId != org.organizationId ||
        _isLoadingPendingBatches) return;
    if (requested.isEmpty) {
      _finishRestoringDraft(); // Draft has only an organization selected.
      return;
    }
    String? found;
    for (final number in _pendingBatchNumbers) {
      if (_normalizeHandoffBatch(number) ==
          _normalizeHandoffBatch(requested)) {
        found = number;
        break;
      }
    }
    if (found == null) {
      // Keep the display value, as well as the persisted record, until the
      // API starts reporting it or the user manually selects another batch.
      if (_selectedPendingBatchNo != requested) {
        setState(() => _selectedPendingBatchNo = requested);
      }
      debugPrint('OPM49: Stored Batch is not available yet; keeping draft.');
      return;
    }
    _draftRestoreStep = 'product';
    _onSelectPendingBatch(found);
  }

  void _tryRestoreProduct() {
    if (!mounted || !_restoringProductionDraft ||
        _draftRestoreStep != 'product' || _batchProducts.isEmpty) return;
    final itemId = _draftInt('inventoryItemId');
    final materialId = _draftInt('materialDetailId');
    if (itemId == null) {
      _finishRestoringDraft();
      return;
    }
    _Opm49BatchProduct? found;
    for (final product in _batchProducts) {
      if (product.inventoryItemId == itemId &&
          (materialId == null || product.materialDetailId == materialId)) {
        found = product;
        break;
      }
    }
    if (found == null) {
      debugPrint('OPM49: Draft product is unavailable yet; keeping draft.');
      return;
    }
    _draftRestoreStep = 'subinventory';
    _applyingRestoredControllerValues = true;
    try {
      _onSelectProduct(found);
      goodQtyTextController.text = _draftString('goodQty');
      badQtyTextController.text = _draftString('badQty');
      hrTextController.text = _draftString('hr');
      _recalculateTotal();
    } finally {
      _applyingRestoredControllerValues = false;
    }
    _shiftNameToRestore = _draftString('shiftName');
    _tryRestoreShift(context.read<ShiftDataBloc>().state);
    // Sub Inventory is restored only after its real API list returns.
    _tryRestoreSubInventory(context.read<SubInvListBloc>().state);
  }

  void _tryRestoreShift(ShiftDataState state) {
    final wanted = _shiftNameToRestore;
    if (wanted == null || wanted.isEmpty || state is! ShiftDataSuccess ||
        _selectedBatchProduct == null) return;
    for (final shift in state.shiftList) {
      if ((shift.shiftName ?? '').trim().toLowerCase() ==
          wanted.toLowerCase()) {
        context.read<VariableStateHandlerCubit<ShiftData>>().update(shift);
        _shiftNameToRestore = null;
        return;
      }
    }
  }

  void _tryRestoreSubInventory(SubInvListState state) {
    if (!mounted || !_restoringProductionDraft ||
        _draftRestoreStep != 'subinventory' ||
        state.isLoading || !state.isSuccess ||
        _selectedBatchProduct == null) return;
    final wanted = _draftString('subInventory');
    if (wanted.isEmpty) {
      _finishRestoringDraft();
      return;
    }
    SubInventory? match;
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    for (final option in state.subInvList) {
      if (option.secondaryInventory == wanted &&
          (option.inventoryItemId == null ||
              option.inventoryItemId == _selectedBatchProduct!.inventoryItemId) &&
          (option.organizationId == null || option.organizationId == orgId)) {
        match = option;
        break;
      }
    }
    if (match == null) return; // Can still be waiting for the fresh API response.
    _draftRestoreStep = 'locator';
    context.read<SubInvListBloc>().add(SubInvListSelect(selectedValue: match));
    context.read<LocatorListBloc>().add(LocatorListGet(
      orgId: orgId!,
      itemId: _selectedBatchProduct!.inventoryItemId!,
      subInvCode: wanted,
    ));
  }

  void _tryRestoreLocator(LocatorListState state) {
    if (!mounted || !_restoringProductionDraft ||
        _draftRestoreStep != 'locator' ||
        state.isLoading || !state.isSuccess) return;
    final id = _draftInt('locatorId');
    final name = _draftString('locatorName');
    if (id == null && name.isEmpty) {
      _finishRestoringDraft();
      return;
    }
    final subInvCode = context.read<SubInvListBloc>()
        .state.selectedValue?.secondaryInventory;
    for (final option in state.locatorList) {
      if (option.subinventoryCode == subInvCode &&
          (id != null ? option.secondaryLocator == id
              : option.fullLocator == name)) {
        context.read<LocatorListBloc>().add(
          LocatorListSelect(selectedValue: option),
        );
        _finishRestoringDraft();
        return;
      }
    }
    // Never restore a Locator that doesn't belong to this product/subinventory.
    if (state.locatorList.isNotEmpty) _finishRestoringDraft();
  }

  bool _isOpeningBatchComplete = false;

  // Step 1: choose Org and Batch, then a product.
  // Step 2: enter quantities/shift/HR; device time is read at Save.
  // Single Save Production action validates fields and submits.
  _Opm49BatchProduct? _selectedBatchProduct;
  final GlobalKey<FormState> _productionDetailsFormKey = GlobalKey<FormState>();


  // These flags affect ONLY navigation that explicitly supplies handoff data.
  // A Dashboard open passes only fromName and never triggers auto-selection.
  bool _handoffOrgApplied = false;
  bool _handoffBatchApplied = false;
  bool _handoffCancelledByUser = false;

  bool get _hasHandoffOrganization =>
      (widget.initialOrganizationId != null && widget.initialOrganizationId! > 0) ||
          (widget.initialOrganizationCode?.trim().isNotEmpty ?? false);

  bool get _hasHandoffBatch => widget.initialBatchNo?.trim().isNotEmpty ?? false;

  bool _isHandoffOrganization(UserOrg org) {
    final int? expectedId = widget.initialOrganizationId;
    final String expectedCode = (widget.initialOrganizationCode ?? '').trim().toUpperCase();
    final String actualCode = (org.organizationCode ?? '').trim().toUpperCase();

    if (expectedId != null && expectedId > 0 && org.organizationId == expectedId) {
      // Both ID and code were provided: never auto-select a conflicting org.
      return expectedCode.isEmpty || actualCode.isEmpty || actualCode == expectedCode;
    }
    // Some API responses omit org IDs, so code matching is a safe fallback.
    return expectedCode.isNotEmpty && actualCode == expectedCode;
  }

  void _tryApplyInitialOrganization(UserOrgState state) {
    if (!_draftReady || _restoringProductionDraft ||
        !mounted || !_hasHandoffOrganization || _handoffOrgApplied ||
        _handoffCancelledByUser || state is! UserOrgSuccess) {
      return;
    }

    UserOrg? match;
    for (final UserOrg org in state.userOrg) {
      if (_isHandoffOrganization(org)) {
        match = org;
        break;
      }
    }
    if (match == null) {
      debugPrint('OPM49 handoff: released organization is not available in user org list');
      return;
    }

    _handoffOrgApplied = true;
    // Use the same handler as a manual selection. It loads batch data and
    // refreshes machine/QR data for the selected organization.
    _onSelectOrg(match);
  }

  // Handoff selection is optional: Dashboard opens this page without these values.
  // Batch numbers are compared against BOTH concrete model fields and safe
  // serialized/display forms. Do not replace the selected UserBatch with a
  // synthetic instance -- the dropdown must receive an item from prodBatchList.
  bool _handoffBatchUnavailable = false;

  String _normalizeHandoffBatch(dynamic value) {
    if (value == null) return '';
    var text = value.toString().trim().toUpperCase();
    if (text.isEmpty || text == 'NULL' || text == '-') return '';
    // Different ORDS endpoints may insert whitespace or separators.
    text = text.replaceAll(RegExp(r'[\s\-_./]+'), '');
    return text;
  }

  List<String> _candidateBatchNumbers(UserBatch batch) {
    final candidates = <String>{};
    void add(dynamic value) {
      if (value == null) return;
      if (value is Map || value is Iterable) return;
      final text = value.toString().trim();
      if (text.isNotEmpty && text.toLowerCase() != 'null' && text != '-') {
        candidates.add(text);
      }
    }

    final dynamic model = batch;
    // Models from different versions of prod_batch_data_response.dart may
    // expose different getters. Dynamic accesses are guarded intentionally.
    for (final dynamic Function() read in <dynamic Function()>[
          () => model.batchNo,
          () => model.batchNumber,
          () => model.batchNum,
          () => model.batchName,
          () => model.batchCode,
          () => model.batch_no,
          () => model.BATCH_NO,
          () => model.batch,
          () => model.batchNoText,
          () => model.batchNumberText,
          () => model.displayName,
          () => model.name,
    ]) {
      try { add(read()); } catch (_) { /* getter absent in this model */ }
    }

    void readMap(dynamic raw, [int depth = 0]) {
      if (depth > 2) return;
      if (raw is String && (raw.startsWith('{') || raw.startsWith('['))) {
        try { raw = jsonDecode(raw); } catch (_) { return; }
      }
      if (raw is List) {
        for (final element in raw) { readMap(element, depth + 1); }
      } else if (raw is Map) {
        for (final entry in raw.entries) {
          final key = entry.key.toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
          if (<String>{'batchno', 'batchnumber', 'batchnum', 'batchname', 'batchcode', 'batch'}.contains(key)) {
            add(entry.value);
          } else if (entry.value is Map || entry.value is List) {
            readMap(entry.value, depth + 1);
          }
        }
      }
    }

    try { readMap(model.toMap()); } catch (_) { /* model may omit toMap */ }
    try { readMap(model.toJson()); } catch (_) { /* model may omit toJson */ }
    // This is how many custom searchable dropdowns display their selected item.
    add(batch.toString());
    return candidates.toList(growable: false);
  }

  bool _sameHandoffBatch(String candidate, String expected) {
    final a = _normalizeHandoffBatch(candidate);
    final b = _normalizeHandoffBatch(expected);
    if (a.isEmpty || b.isEmpty) return false;
    if (a == b) return true;

    // E.g. UserBatch.toString() returns 'BATCH-260123 | ITEM-123'.
    // A bounded match won't accidentally select batch 123 from batch 1234.
    final rawCandidate = candidate.trim().toUpperCase();
    final rawExpected = expected.trim().toUpperCase();
    if (rawExpected.length < 3) return false;
    final boundaryPattern = RegExp(
      '(^|[^A-Z0-9])${RegExp.escape(rawExpected)}(\$|[^A-Z0-9])',
    );
    if (boundaryPattern.hasMatch(rawCandidate)) return true;

    // Also recognize a named Batch No inside a compound dropdown label,
    // without doing a broad substring match that could select another batch.
    final labeled = RegExp(
      r'BATCH\s*(?:NO|NUMBER|NAME)?\s*[:=#-]\s*([A-Z0-9_./-]+)',
    ).firstMatch(rawCandidate);
    if (labeled != null &&
        _normalizeHandoffBatch(labeled.group(1)) == b) {
      return true;
    }
    return false;
  }

  // Apply navigation handoff ONLY if the requested number exists in the
  // canonical pending batch API response. Never fabricate a UserBatch.
  void _tryApplyInitialBatch([ProdBatchDataState? _]) {
    if (!_draftReady || _restoringProductionDraft ||
        !mounted || !_hasHandoffBatch || !_handoffOrgApplied ||
        _handoffBatchApplied || _handoffCancelledByUser) {
      return;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null || !_isHandoffOrganization(org) ||
        _pendingForOrganizationId != org.organizationId ||
        _isLoadingPendingBatches) {
      return;
    }

    final expected = _cleanBatchNumber(widget.initialBatchNo);
    for (final number in _pendingBatchNumbers) {
      if (_normalizeHandoffBatch(number) == _normalizeHandoffBatch(expected)) {
        _handoffBatchApplied = true;
        _handoffBatchUnavailable = false;
        _onSelectPendingBatch(number);
        return;
      }
    }

    if (!_handoffBatchUnavailable) {
      setState(() => _handoffBatchUnavailable = true);
    }
  }

  void _reloadHandoffBatches() {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null) return;
    setState(() => _handoffBatchUnavailable = false);
    _fetchPendingBatchNumbers(force: true);
    // Product details load only after selecting a Batch, via ptype=PRODUCTION.
  }

  // OPM-C-36's Batch list API, intentionally independent from the
  // prod_batch_data WIP API, which provides products and quantities.
  Future<void> _fetchPendingBatchNumbers({bool force = false}) async {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final int? orgId = org?.organizationId;
    if (orgId == null || orgId <= 0) return;
    if (!force && _pendingForOrganizationId == orgId &&
        _pendingBatchNumbers.isNotEmpty) return;

    final int requestId = ++_pendingBatchRequestId;
    setState(() {
      _isLoadingPendingBatches = true;
      _pendingBatchError = null;
    });

    try {
      late final AppConfig config;
      try {
        config = getService<AppConfig>();
      } catch (_) {
        config = AppConfigImplRfl.instance;
      }
      final baseUrl = config.baseUrl.replaceAll(RegExp(r'/$'), '');
      final uri = Uri.parse('$baseUrl/ords/rpro/batch/batch_update').replace(
        queryParameters: <String, String>{
          'p_organization_id': orgId.toString(),
          'p_batch_no': '',
          'ptype': 'PENDING_BATCH',
        },
      );

      log('OPM-C-49 PENDING BATCH GET: $uri');
      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Pending Batch API HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Invalid Pending Batch response');
      }
      final data = Map<String, dynamic>.from(decoded);
      final statusCode = int.tryParse(data['status_code']?.toString() ?? '') ??
          response.statusCode;
      final returnStatus = data['return_status']?.toString().trim().toUpperCase() ?? '';
      if (statusCode != 200 || returnStatus != 'S') {
        throw Exception(data['message']?.toString() ?? 'Unable to load pending batches');
      }

      final batches = <String>[];
      final seen = <String>{};
      final raw = data['batches'];
      if (raw is List) {
        for (final item in raw) {
          if (item is! Map) continue;
          final number = _cleanBatchNumber(
            (item['batch_no'] ?? item['batchNo'] ?? item['BATCH_NO'])?.toString(),
          );
          if (number.isNotEmpty && seen.add(number)) batches.add(number);
        }
      }

      if (!mounted || requestId != _pendingBatchRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId != orgId) {
        return;
      }
      setState(() {
        _pendingBatchNumbers = batches;
        _pendingForOrganizationId = orgId;
        _isLoadingPendingBatches = false;
        _pendingBatchError = batches.isEmpty ? 'No pending batch found.' : null;
      });

      final selected = _selectedPendingBatchNo;
      if (selected != null && selected.trim().isNotEmpty &&
          !batches.any((b) => _normalizeHandoffBatch(b) ==
              _normalizeHandoffBatch(selected))) {
        // A successful refresh can temporarily omit a previously selected
        // batch (e.g. the batch moved to another status or the endpoint is
        // eventually consistent). Do NOT silently discard the user's draft.
        // The selected number remains visible; production actions still
        // require a real UserBatch/product from the PRODUCTION API.
        debugPrint('OPM49: Batch $selected absent from refreshed pending list; '
            'retaining saved selection.');
      }
      _tryRestoreBatchNumber();
      _tryApplyInitialBatch();
    } catch (error, stackTrace) {
      log('OPM-C-49 PENDING BATCH ERROR', error: error, stackTrace: stackTrace);
      if (!mounted || requestId != _pendingBatchRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId != orgId) {
        return;
      }
      setState(() {
        _isLoadingPendingBatches = false;
        _pendingBatchError = error.toString().replaceFirst('Exception: ', '');
      });
      // Leave the stored draft intact on a temporary network/API failure.
      // A manual retry can resume the restoration from this step.
    }
  }

  void _resetPendingDetailLookup() {
    // Invalidate late GET responses after an org or batch switch.
    ++_pendingProductRequestId;
    _pendingDetailAttemptKey = null;
    _isLoadingPendingProductDetails = false;
    _resolvedPendingProductRows = <UserBatch>[];
  }

  void _clearCurrentBatchSelection({bool clearPendingNumber = false}) {
    _resetPendingDetailLookup();
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());
    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();
    _clearBatchProducts();
    if (mounted) {
      setState(() {
        _pendingProductError = null;
        if (clearPendingNumber) _selectedPendingBatchNo = null;
      });
    }
  }

  void _onSelectPendingBatch(String? number) {
    if (number == null || number.trim().isEmpty) return;
    _draftClearedAfterSuccess = false;
    FocusManager.instance.primaryFocus?.unfocus();
    _clearCurrentBatchSelection();
    setState(() => _selectedPendingBatchNo = number.trim());
    _fetchProductionBatchProducts();
    _persistProductionDraft();
  }

  bool _isRowForSelectedBatch(UserBatch row, String batchNumber, String orgCode) {
    final rowOrg = (row.organizationCode ?? '').trim().toUpperCase();
    if (orgCode.isNotEmpty && rowOrg.isNotEmpty && rowOrg != orgCode) {
      return false;
    }
    return _normalizeHandoffBatch(_cleanBatchNumber(row.batchNo, itemCode: row.itemCode)) ==
        _normalizeHandoffBatch(batchNumber);
  }

  void _applyResolvedPendingBatchRows(List<UserBatch> batchRows) {
    if (!mounted || batchRows.isEmpty || _selectedPendingBatchNo == null) return;
    final batchNo = _selectedPendingBatchNo!;
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null || !batchRows.every((row) => _isRowForSelectedBatch(
        row, batchNo, org.organizationCode ?? ''))) return;

    // Don't allow product rows for a different selected batch to leak through.
    ++_pendingProductRequestId;
    _resolvedPendingProductRows = List<UserBatch>.unmodifiable(batchRows);
    setState(() {
      _pendingProductError = null;
      _isLoadingPendingProductDetails = false;
    });
    _onSelectBatch(batchRows.first);
    _tryRestoreProduct();
  }

  // Same backend verified in Apidog:
  // GET /ords/rpro/batch/batch_update
  //   ?p_batch_no=41234&p_organization_id=558&ptype=PRODUCTION
  //   &p_job_order_no=null&userid=558701
  // Use the selected Org/Batch/logged user instead of hardcoded examples.
  Future<void> _fetchProductionBatchProducts() async {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final int? orgId = org?.organizationId;
    final String? batchNo = _selectedPendingBatchNo;
    if (!mounted || orgId == null || orgId <= 0 ||
        batchNo == null || batchNo.isEmpty) {
      return;
    }

    final key = '$orgId::${_normalizeHandoffBatch(batchNo)}';
    if (_pendingDetailAttemptKey == key || _isLoadingPendingProductDetails) {
      return;
    }
    _pendingDetailAttemptKey = key;
    final int requestId = ++_pendingProductRequestId;
    setState(() {
      _isLoadingPendingProductDetails = true;
      _pendingProductError = null;
    });

    try {
      late final AppConfig config;
      try {
        config = getService<AppConfig>();
      } catch (_) {
        config = AppConfigImplRfl.instance;
      }
      final String baseUrl = config.baseUrl.replaceAll(RegExp(r'/$'), '');
      final Uri uri = Uri.parse('$baseUrl/ords/rpro/batch/batch_update')
          .replace(queryParameters: <String, String>{
        'p_batch_no': _cleanBatchNumber(batchNo),
        'p_organization_id': orgId.toString(),
        'ptype': 'PRODUCTION',
        // The successful Apidog request used the literal string "null".
        'p_job_order_no': 'null',
        'userid': loggedUser.userId,
      });

      log('OPM-C-49 PRODUCTION BATCH GET: $uri');
      final http.Response response = await http.get(
        uri,
        headers: const <String, String>{'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      log('OPM-C-49 PRODUCTION BATCH HTTP: ${response.statusCode}');
      log('OPM-C-49 PRODUCTION BATCH BODY: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Production Batch API HTTP ${response.statusCode}');
      }

      // Existing UserBatch.fromMap correctly maps BATCH_NO, ITEM_NAME,
      // inventory_item_id, batch_id, TOTAL_PQTY, TOTAL_QTY, SHIFT_NAME.
      final ProdBatchDataResponse decoded =
      ProdBatchDataResponse.fromJson(response.body);
      if (decoded.statusCode != 200) {
        throw Exception(decoded.message ?? decoded.errmsg ??
            'Production Batch API did not return a success status.');
      }
      final List<UserBatch> matchedRows =
      (decoded.prodBatchData ?? <UserBatch>[])
          .where((row) =>
          _isRowForSelectedBatch(
            row, batchNo, org?.organizationCode ?? '',
          ))
          .toList(growable: false);

      // Ignore responses for a batch or organization that the user changed.
      if (!mounted || requestId != _pendingProductRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != orgId ||
          _normalizeHandoffBatch(_selectedPendingBatchNo) !=
              _normalizeHandoffBatch(batchNo)) {
        return;
      }

      if (matchedRows.isEmpty) {
        // Keep the draft for retry if the server has no product rows.
        setState(() {
          _isLoadingPendingProductDetails = false;
          _pendingProductError =
          'No product details returned for Batch $batchNo '
              'from ptype=PRODUCTION. Check org ID and user ID.';
        });
        return;
      }

      // Validate that the selected batch can safely be submitted later.
      // Save uses the selected product's real inventory_item_id and batch_id.
      final validRows = matchedRows.where((row) =>
      row.batchId != null && row.batchId! > 0 &&
          row.inventoryItemId != null && row.inventoryItemId! > 0)
          .toList(growable: false);
      if (validRows.isEmpty) {
        // Keep the draft for retry if the server has no product rows.
        setState(() {
          _isLoadingPendingProductDetails = false;
          _pendingProductError =
          'Production API returned products without valid batch_id '
              'and inventory_item_id for Batch $batchNo.';
        });
        return;
      }

      _applyResolvedPendingBatchRows(validRows);
    } catch (error, stackTrace) {
      log('OPM-C-49 PRODUCTION Batch API error',
          error: error, stackTrace: stackTrace);
      if (!mounted || requestId != _pendingProductRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != orgId ||
          _normalizeHandoffBatch(_selectedPendingBatchNo) !=
              _normalizeHandoffBatch(batchNo)) {
        return;
      }
      // Network errors should never discard the unsaved draft.
      setState(() {
        _isLoadingPendingProductDetails = false;
        _pendingProductError = 'Failed to load Batch $batchNo: '
            '${error.toString().replaceFirst('Exception: ', '')}';
      });
    }
  }

  TextEditingController quantityTextController = TextEditingController();
  FocusNode quantityFocusNode = FocusNode();

  TextEditingController goodQtyTextController = TextEditingController();
  FocusNode goodQtyFocusNode = FocusNode();

  TextEditingController badQtyTextController = TextEditingController();
  FocusNode badQtyFocusNode = FocusNode();

  TextEditingController hrTextController = TextEditingController();
  FocusNode hrFocusNode = FocusNode();

  TextEditingController qrSearchController = TextEditingController();
  String qrSearchText = "";

  List<UserMachine> machineList = [];
  GlobalKey<FormState> fromkey = GlobalKey();
  late UserInfoModel loggedUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    _productionDraftKey = 'user_${loggedUser.userId}';
    for (final controller in <TextEditingController>[
      goodQtyTextController, badQtyTextController, quantityTextController,
      hrTextController,
    ]) {
      controller.addListener(_onProductionFieldChanged);
    }
    _initializeProductionDraft();

    // ✅ Screen open হলেই fixed batchShift API থেকে shift list load হবে.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ShiftDataBloc>().add(GetShiftData());

      // The global UserOrgBloc may already be in Success before this screen
      // builds, so check its current state in addition to listening to changes.
      if (_draftReady && _hasHandoffOrganization) {
        _tryApplyInitialOrganization(context.read<UserOrgBloc>().state);
      }
      if (_draftReady && _hasHandoffBatch) {
        _tryApplyInitialBatch(context.read<ProdBatchDataBloc>().state);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _persistProductionDraft();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    quantityTextController.dispose();
    goodQtyTextController.dispose();
    badQtyTextController.dispose();
    quantityFocusNode.dispose();
    goodQtyFocusNode.dispose();
    badQtyFocusNode.dispose();
    hrTextController.dispose();
    hrFocusNode.dispose();
    qrSearchController.dispose();
    _batchProductSearchController.dispose();
    _pendingBatchRequestId++; // Ignore a delayed response when disposed.
    _pendingProductRequestId++;
    super.dispose();
  }

  bool _customValidator() {
    if (context.read<VariableStateHandlerCubit<UserOrg>>().state == null) {
      _showMessage('Please Select Org');
      return false;
    }
    if (context.read<VariableStateHandlerCubit<UserBatch>>().state == null) {
      _showMessage('Please Select Batch');
      return false;
    }
    if (_selectedBatchProduct == null) {
      _showMessage('Please Select Product');
      return false;
    }
    if (_productionDetailsFormKey.currentState?.validate() != true) {
      _showMessage('Please check the quantity fields.');
      return false;
    }
    _recalculateTotal();
    if ((num.tryParse(quantityTextController.text) ?? 0) <= 0) {
      _showMessage('Total Quantity must be greater than zero.');
      return false;
    }
    if (context.read<SubInvListBloc>().state.selectedValue == null) {
      _showMessage('Please Select Sub Inventory');
      return false;
    }
    if (context.read<LocatorListBloc>().state.selectedValue == null) {
      _showMessage('Please Select Locator');
      return false;
    }
    return true;
  }

  void _userQrSave() {
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedMachine = context.read<VariableStateHandlerCubit<UserMachine>>().state;
    final selectedBatch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
    final selectedShift = context.read<VariableStateHandlerCubit<ShiftData>>().state;
    final selectedLocator = context.read<LocatorListBloc>().state.selectedValue;

    final selectedProduct = _selectedBatchProduct;
    if (selectedOrg == null || selectedBatch == null ||
        selectedProduct == null || selectedLocator == null) {
      _showMessage('Missing organization, batch, product or locator.');
      return;
    }
    if (selectedProduct.inventoryItemId == null ||
        selectedProduct.inventoryItemId! <= 0) {
      _showMessage('Product inventory item ID is invalid.');
      return;
    }

    context.read<UserQrSaveBloc>().add(
      UserQrSaveWithTrnNoLot(
        userid: loggedUser.userId,
        itemid: selectedProduct.inventoryItemId.toString(),
        machine: selectedMachine?.machineName ?? '',
        batchid: selectedProduct.row.batchId.toString(),
        orgid: selectedOrg.organizationId.toString(),
        goodQty: goodQtyTextController.text,
        badQty: badQtyTextController.text,
        qty: quantityTextController.text,
        shiftnm: selectedShift?.shiftName ?? selectedProduct.shiftName,
        shiftFromTime: _deviceClockTime(), // Device local time at Save (HH:mm).
        subInvCode: selectedLocator.subinventoryCode!,
        locId: selectedLocator.secondaryLocator!,
        locator: selectedLocator.fullLocator!,
        hr: hrTextController.text.isEmpty
            ? 0 : (num.tryParse(hrTextController.text) ?? 0),
      ),
    );
  }

  // OPM-C-36 calls batch_update with the raw Batch No (e.g. 37685).
  // OPM-C-49's dropdown displays a formatted UserBatch label, such as
  // "- 37685-985131-uPVC...".  Never send that label to batch_update.
  String _cleanBatchNumber(String? raw, {String? itemCode}) {
    var value = (raw ?? '').trim();
    if (value.isEmpty || value == '-' || value.toLowerCase() == 'null') {
      return '';
    }

    value = value.replaceFirst(
      RegExp(r'^batch\s*(?:no|number)\s*[:=#-]\s*', caseSensitive: false),
      '',
    ).replaceFirst(RegExp(r'^[-–—\s]+'), '').trim();
    if (value.isEmpty) return '';

    // If a model/display value contains "batch-itemCode-itemName", remove
    // the item details using the selected item's actual code.
    final code = (itemCode ?? '').trim();
    if (code.isNotEmpty) {
      final separator = RegExp(
        r'\s*[-|]\s*' + RegExp.escape(code) + r'(?=\s*[-|]|$)',
      );
      final match = separator.firstMatch(value);
      if (match != null && match.start > 0) {
        value = value.substring(0, match.start).trim();
      }
    }

    // Some versions of the WIP dropdown show "37685-985131-...".
    // Split only when a numeric batch is followed by a numeric item code;
    // leave valid alphanumeric/hyphenated batch numbers untouched.
    final numericLabel = RegExp(r'^(\d+)\s*[-|]\s*\d{4,}(?:\s*[-|]|$)')
        .firstMatch(value);
    if (numericLabel != null) return numericLabel.group(1)!;

    return value;
  }

  String _resolveBatchProductNumber(UserBatch batch) {
    if (_handoffBatchApplied && !_handoffCancelledByUser && _hasHandoffBatch) {
      return _cleanBatchNumber(widget.initialBatchNo);
    }

    // Use the real model field first.  The dropdown's toString() is *not*
    // necessarily a valid Batch No.
    final value = _cleanBatchNumber(batch.batchNo, itemCode: batch.itemCode);
    if (value.isNotEmpty) return value;

    // Compatibility with different versions of UserBatch.
    final dynamic model = batch;
    for (final dynamic Function() read in <dynamic Function()>[
          () => model.batchNumber,
          () => model.batchNum,
          () => model.batch_no,
          () => model.BATCH_NO,
    ]) {
      try {
        final result = _cleanBatchNumber(read()?.toString(), itemCode: batch.itemCode);
        if (result.isNotEmpty) return result;
      } catch (_) { /* Optional model getter. */ }
    }

    try {
      final dynamic json = model.toMap();
      if (json is Map) {
        for (final entry in json.entries) {
          final key = entry.key.toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
          if (key == 'batchno' || key == 'batchnumber' || key == 'batchnum') {
            final result = _cleanBatchNumber(entry.value?.toString(), itemCode: batch.itemCode);
            if (result.isNotEmpty) return result;
          }
        }
      }
    } catch (_) { /* Optional serializer. */ }

    return _cleanBatchNumber(batch.toString(), itemCode: batch.itemCode);
  }

  // Select the matching product rows directly from the changed WIP Batch API.
  // There is no extra MATERIAL request and no requirement for line_type.
  void _clearBatchProducts() {
    _batchProductSearchController.clear();
    if (!mounted) return;
    setState(() {
      _batchProductQuery = '';
      _batchProducts = <_Opm49BatchProduct>[];
      _batchProductsError = null;
      _selectedBatchProduct = null;
    });
  }

  void _loadBatchProducts(UserBatch batch) {
    if (!mounted) return;
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedNo = _selectedPendingBatchNo ?? _cleanBatchNumber(batch.batchNo);
    final rows = _resolvedPendingProductRows.where((row) =>
        _isRowForSelectedBatch(row, selectedNo,
            selectedOrg?.organizationCode ?? '')).map((row) =>
        _Opm49BatchProduct(row)).toList(growable: false);
    setState(() {
      _batchProducts = rows;
      _batchProductsError = rows.isEmpty
          ? 'No product rows found for the selected batch.'
          : null;
      _selectedBatchProduct = null;
    });
  }

  // Current local wall-clock time supplied by the device, not the server.
  String _deviceClockTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  void _onSelectProduct(_Opm49BatchProduct product) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (identical(_selectedBatchProduct, product)) return;
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final batch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
    if (org == null || batch == null) return;

    // All these values belong to the tapped product, NOT the first batch row.
    // TOTAL_PQTY: suggested good quantity. This API has no bad_qty field,
    // so bad starts at zero; total in the form equals good + bad.
    goodQtyTextController.text = product.suggestedGoodQty.toString();
    badQtyTextController.text = '0';
    _recalculateTotal();
    hrTextController.clear();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    setState(() {
      _selectedBatchProduct = product;
    });

    final productItemId = product.inventoryItemId;
    if (org.organizationId != null &&
        productItemId != null && productItemId > 0) {
      context.read<SubInvListBloc>().add(
        SubInvListGet(orgId: org.organizationId!, itemId: productItemId),
      );
    } else {
      _showMessage('Selected product has no valid inventory item ID.');
    }
    _persistProductionDraft();
  }

  void _recalculateTotal() {
    final good = num.tryParse(goodQtyTextController.text) ?? 0;
    final bad = num.tryParse(badQtyTextController.text) ?? 0;
    quantityTextController.text = (good + bad).toString();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildBatchProductList() {
    final selectedOrg =
        context.watch<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedBatch =
        context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    if (selectedOrg == null || selectedBatch == null) {
      return const SizedBox.shrink();
    }

    final query = _showProductSearch
        ? _batchProductQuery.trim().toLowerCase() : '';
    final filtered = _batchProducts.where((item) =>
    query.isEmpty ||
        item.itemCode.toLowerCase().contains(query) ||
        item.itemDescription.toLowerCase().contains(query)
    ).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        const Text('Select Product',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (_batchProductsError != null) ...[
          Text(_batchProductsError!, style: const TextStyle(color: Colors.red)),
        ] else if (_batchProducts.isEmpty) ...[
          const Text('No products found in selected batch.'),
        ] else ...[
          if (_showProductSearch) ...[
            TextField(
              controller: _batchProductSearchController,
              onChanged: (value) => setState(() => _batchProductQuery = value),
              decoration: InputDecoration(
                hintText: 'Search Product',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _batchProductQuery.isEmpty ? null : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _batchProductSearchController.clear();
                    setState(() => _batchProductQuery = '');
                  },
                ),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
          ],
          for (final item in filtered)
            Card(
              color: identical(_selectedBatchProduct, item)
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: identical(_selectedBatchProduct, item)
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade300,
                ),
              ),
              child: ListTile(
                title: Text(item.label,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                trailing: Icon(
                  identical(_selectedBatchProduct, item)
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: identical(_selectedBatchProduct, item)
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey,
                ),
                onTap: () {
                  _stopRestoringDraftForManualSelection();
                  _onSelectProduct(item);
                },
              ),
            ),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('No matching product found.'),
            ),
        ],
      ],
    );
  }

  dynamic _onSelectOrg(UserOrg? value) {
    FocusManager.instance.primaryFocus?.unfocus();

    if (value == null) {
      return;
    }

    // ✅ Org change হলে previous search clear হবে
    qrSearchController.clear();
    qrSearchText = "";

    // ✅ Previous dependent selections/data clear
    context.read<VariableStateHandlerCubit<UserMachine>>().reset();
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<VariableStateHandlerCubit<PendingJo>>().reset();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<ProdBatchDataBloc>().add(ProdBatchDataReset());

    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();

    // Discard any request/selection belonging to the previous Org.
    ++_pendingBatchRequestId;
    _resetPendingDetailLookup();
    _clearBatchProducts();
    setState(() {
      _pendingBatchNumbers = <String>[];
      // _tryRestoreOrganization uses this same handler. During restoration
      // the Org selector MUST NOT clear the saved Batch number. Manual Org
      // changes still clear the old Batch as before.
      _selectedPendingBatchNo = _restoringProductionDraft &&
          _draftRestoreStep == 'batch'
          ? _cleanBatchNumber(_draftString('batchNo'))
          : null;
      _pendingBatchError = null;
      _pendingProductError = null;
      _pendingForOrganizationId = null;
      _isLoadingPendingBatches = false;
    });

    // ✅ First update selected Org.
    context.read<VariableStateHandlerCubit<UserOrg>>().update(value);

    // ✅ Shift list fixed API থেকে refresh হবে.
    context.read<ShiftDataBloc>().add(GetShiftData());

    // Batch selector: SAME PENDING_BATCH list API used by OPM-C-36.
    _fetchPendingBatchNumbers(force: true);

    // Products/quantities load on demand with ptype=PRODUCTION.

    context.read<UserQrPrintBloc>().add(
      GetUserQrPrintData(
        userid: loggedUser.userId,
        orgid: value.organizationId?.toString() ?? "", type: 'NO_LOT',
      ),
    );

    // ✅ Machine + optional JO list load হবে আগের মতোই.
    context.read<UserBasicDataBloc>().add(
      UserBasicDataGet2(
        userId: loggedUser.userId,
        orgid: value.organizationId?.toString() ?? "",
        orgCode: value.organizationCode ?? "",
      ),
    );
    _persistProductionDraft();
  }

  // ✅ Machine optional: null হলে reset হবে, না হলে update
  dynamic _onSelectMachine(UserMachine? value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (value == null) {
      context.read<VariableStateHandlerCubit<UserMachine>>().reset();
      return;
    }
    context.read<VariableStateHandlerCubit<UserMachine>>().update(value);
  }

  dynamic _onSelectJO(PendingJo? value) {
    FocusManager.instance.primaryFocus?.unfocus();

    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;

    if (selectedOrg == null) {
      return;
    }

    _clearBatchProducts();
    _resetPendingDetailLookup();
    setState(() => _selectedPendingBatchNo = null);

    // ✅ JO optional:
    // JO clear/null হলে আবার selected Org-এর ALL Batch load হবে.
    if (value == null) {
      context.read<VariableStateHandlerCubit<PendingJo>>().reset();
      context.read<VariableStateHandlerCubit<UserBatch>>().reset();
      context.read<VariableStateHandlerCubit<ShiftData>>().reset();
      context.read<SubInvListBloc>().add(SubInvListDeselect());
      context.read<LocatorListBloc>().add(LocatorListDeselect());

      goodQtyTextController.clear();
      badQtyTextController.clear();
      quantityTextController.clear();
      hrTextController.clear();

      context.read<ProdBatchDataBloc>().add(
        ProdBatchWipDataGet(
          userId: loggedUser.userId,
          orgid: selectedOrg.organizationId?.toString() ?? "",
          jobOrderNo: "",
        ),
      );
      return;
    }

    context.read<VariableStateHandlerCubit<PendingJo>>().update(value);

    // ✅ JO select করলে শুধু ওই JO-এর Batch দেখাবে.
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();

    // ✅ Fresh shift list fixed batchShift API থেকে load
    context.read<ShiftDataBloc>().add(GetShiftData());

    context.read<ProdBatchDataBloc>().add(
      ProdBatchWipDataGet(
        userId: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? "",
        jobOrderNo: value.jobOrderNo ?? "",
      ),
    );
  }

  dynamic _onSelectBatch(UserBatch? value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (value == null) return;
    context.read<VariableStateHandlerCubit<UserBatch>>().update(value);
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<ShiftDataBloc>().add(GetShiftData());
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());
    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();
    _batchProductSearchController.clear();
    _batchProductQuery = '';
    // Show all rows of this batch, including ones sharing its batch_id.
    _loadBatchProducts(value);
  }

  // Complete the currently selected batch; no separate batch list is needed.
  Future<void> _completeSelectedBatch() async {
    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedBatch =
        context.read<VariableStateHandlerCubit<UserBatch>>().state;

    // Both selections are required for this action.
    if (selectedOrg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please Select Org first.')),
      );
      return;
    }

    if (selectedBatch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please Select Batch first.')),
      );
      return;
    }

    final int? batchId = int.tryParse(selectedBatch.batchId.toString());
    if (batchId == null || batchId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Batch ID.')),
      );
      return;
    }

    if (context.read<BatchCompActBloc>().state.saveStatus ==
        RequestStatus.loading) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batch Complete'),
        content: const Text('Do you want to complete the batch?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    // Do not complete a stale selection if it changed while dialog was open.
    final currentOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final currentBatch =
        context.read<VariableStateHandlerCubit<UserBatch>>().state;
    if (currentOrg == null || currentBatch == null ||
        currentOrg.organizationId != selectedOrg.organizationId ||
        int.tryParse(currentBatch.batchId.toString()) != batchId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selection changed. Please try again.')),
      );
      return;
    }

    if (context.read<BatchCompActBloc>().state.saveStatus ==
        RequestStatus.loading) return;

    context.read<BatchCompActBloc>().add(
      CompleteBatch(userId: loggedUser.userId, batchId: batchId),
    );
  }

  // Run only on a successful response from the existing completeBatch API.
  void _onSelectedBatchCompleted() {
    _clearProductionDraftAfterSuccess();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Batch completed successfully.')),
    );

    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedJo =
        context.read<VariableStateHandlerCubit<PendingJo>>().state;

    // Clear previously selected batch and its dependent fields.
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    _clearBatchProducts();
    _resetPendingDetailLookup();
    setState(() => _selectedPendingBatchNo = null);
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    quantityTextController.clear();
    goodQtyTextController.clear();
    badQtyTextController.clear();
    hrTextController.clear();
    _suppressDraftWrites = false;

    if (selectedOrg == null) return;

    _fetchPendingBatchNumbers(force: true);
    context.read<ProdBatchDataBloc>().add(
      ProdBatchWipDataGet(
        userId: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? '',
        jobOrderNo: selectedJo?.jobOrderNo ?? '',
      ),
    );
    context.read<UserQrPrintBloc>().add(
      GetUserQrPrintData(
        userid: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? '',
        type: 'NO_LOT',
      ),
    );
  }

  void _addSearchValue(List<String> values, dynamic value) {
    if (value == null) return;

    if (value is Map) {
      for (final item in value.values) {
        _addSearchValue(values, item);
      }
      return;
    }

    if (value is Iterable && value is! String) {
      for (final item in value) {
        _addSearchValue(values, item);
      }
      return;
    }

    final text = value.toString().trim().toLowerCase();
    if (text.isNotEmpty && text != "null") {
      values.add(text);
    }
  }

  void _addSafeSearchValue(
      List<String> values,
      dynamic Function() getter,
      ) {
    try {
      _addSearchValue(values, getter());
    } catch (_) {
      // Ignore missing model fields safely.
    }
  }

  String _qrSearchableText(dynamic data) {
    final values = <String>[];

    // ✅ These are the exact fields used inside UserQrPrintWidget.
    _addSafeSearchValue(values, () => data.jobno);
    _addSafeSearchValue(values, () => data.itemname);
    _addSafeSearchValue(values, () => data.goodQty);
    _addSafeSearchValue(values, () => data.locLocator);

    // ✅ Extra fallback: also search all toJson() values if available.
    try {
      _addSearchValue(values, data.toJson());
    } catch (_) {
      _addSearchValue(values, data.toString());
    }

    return values.toSet().join(" ");
  }

  // Open Batch Complete only after New Production save is successful.
  // Prevent duplicate navigations if the save-success state is emitted again.
  // Capture the real selected batch number BEFORE clearing the selection
  // following a successful New Production save. Dashboard calls still work.
  String _batchNoForCompleteHandoff(UserBatch? selectedBatch) {
    if (selectedBatch == null) return '';

    // If Batch Release supplied and auto-selected this exact batch, use the
    // original API batch number rather than a potentially formatted label.
    if (_handoffBatchApplied && !_handoffCancelledByUser && _hasHandoffBatch) {
      return widget.initialBatchNo!.trim();
    }

    final number = _resolveBatchProductNumber(selectedBatch);
    if (number.isNotEmpty && !number.startsWith('Instance of ')) return number;

    debugPrint('OPM49: Could not read Batch No from the selected UserBatch');
    return '';
  }

  Future<void> _openBatchCompleteAfterSave(String savedBatchNo) async {
    if (!mounted || _isOpeningBatchComplete) return;

    _isOpeningBatchComplete = true;
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OpmC9Screen(
            fromName: 'Batch Complete',
            initialBatchNo: savedBatchNo.isEmpty ? null : savedBatchNo,
          ),
        ),
      );
    } finally {
      _isOpeningBatchComplete = false;
    }
  }

  // Visible only after selecting a product from the current Org/Batch.
  Widget _buildProductionDetails() {
    final batch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    if (_selectedBatchProduct == null || batch == null) {
      return const SizedBox.shrink();
    }

    final maxQty = _selectedBatchProduct!.suggestedGoodQty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        const Text('Production Details',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(_selectedBatchProduct!.label,
            style: TextStyle(color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 4),
        Text('Current Shift: ${_selectedBatchProduct!.shiftName.isEmpty ? '-' : _selectedBatchProduct!.shiftName}',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Form(
          key: _productionDetailsFormKey,
          child: Column(
            children: [
              CommonLableWthTextField(
                lableName: 'Good Qty',
                focusNode: goodQtyFocusNode,
                textController: goodQtyTextController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                validator: (value) {
                  final qty = num.tryParse(value?.trim() ?? '');
                  if (qty == null) return 'Please Enter Good Quantity';
                  if (qty <= 0) return 'Good Quantity must be greater than zero';
                  if (maxQty > 0 && qty > maxQty) {
                    return 'Good Qty cannot exceed $maxQty';
                  }
                  return null;
                },
                onChanged: (_) => _recalculateTotal(),
              ),
              const SizedBox(height: 10),
              CommonLableWthTextField(
                lableName: 'Bad Qty',
                focusNode: badQtyFocusNode,
                textController: badQtyTextController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                validator: (value) {
                  final qty = num.tryParse(value?.trim() ?? '');
                  if (qty == null) return 'Please Enter Bad Quantity (0 if none)';
                  if (qty < 0) return 'Bad Quantity cannot be negative';
                  if (maxQty > 0 && qty > maxQty) {
                    return 'Bad Qty cannot exceed $maxQty';
                  }
                  return null;
                },
                onChanged: (_) => _recalculateTotal(),
              ),
              const SizedBox(height: 10),
              CommonLableWthTextField(
                lableName: 'Total Quantity',
                focusNode: quantityFocusNode,
                textController: quantityTextController,
                readOnly: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  final qty = num.tryParse(value?.trim() ?? '');
                  if (qty == null || qty <= 0) {
                    return 'Total Quantity must be greater than zero';
                  }
                  // Preserve the original batch maximum, while validating the SUM
                  // instead of allowing Good+Bad to accidentally exceed the batch.
                  if (maxQty > 0 && qty > maxQty) {
                    return 'Total Quantity cannot exceed $maxQty';
                  }
                  return null;
                },
                onChanged: (_) {},
              ),
            ],
          ),
        ),

        _buildInventorySelectors(),
        const SizedBox(height: 14),
        BlocBuilder<ShiftDataBloc, ShiftDataState>(
          builder: (context, state) {
            final shiftList = state is ShiftDataSuccess
                ? state.shiftList : <ShiftData>[];

            // Change Shift + Enter HR share one row; Save reads device time.
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Change Shift',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      CommonDropdownButton<ShiftData>(
                        hintText: state is ShiftDataLoading
                            ? 'Loading...'
                            : state is ShiftDataError
                            ? 'Unavailable'
                            : 'Shift',
                        value: context.watch<VariableStateHandlerCubit<ShiftData>>().state,
                        items: shiftList,
                        onChanged: (value) {
                          if (value == null) return;
                          _stopRestoringDraftForManualSelection();
                          _shiftNameToRestore = null;
                          context.read<VariableStateHandlerCubit<ShiftData>>().update(value);
                          hrTextController.clear();
                          _persistProductionDraft();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Enter HR',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      CommonTextFieldWidget(
                        hintText: 'HR',
                        controller: hrTextController,
                        focusNode: hrFocusNode,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        // Inventory selections appear immediately above the ONE Save button.

      ],
    );
  }

  // Product-specific Sub Inventory and Locator selectors share one row.
  // Locator remains dependent on the selected Sub Inventory.
  Widget _buildInventorySelectors() {
    if (_selectedBatchProduct == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // const SizedBox(height: 18),
        // const Text(
        //   'Sub Inventory / Locator',
        //   style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        // ),
        const SizedBox(height: 12),
        Form(
          key: fromkey,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BlocBuilder<SubInvListBloc, SubInvListState>(
                  builder: (context, state) => CustomDropdownSearch<SubInventory>(
                    enabled: state.isSuccess && state.subInvList.isNotEmpty,
                    value: state.selectedValue,
                    hintText: 'Sub Inventory',
                    items: state.subInvList,
                    onChanged: (value) {
                      _stopRestoringDraftForManualSelection();
                      // Revalidate if the user changes the selected inventory.
                      context.read<LocatorListBloc>().add(LocatorListDeselect());
                      if (value == null) {
                        context.read<SubInvListBloc>().add(SubInvListDeselect());
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _persistProductionDraft();
                        });
                        return;
                      }
                      context.read<SubInvListBloc>().add(
                        SubInvListSelect(selectedValue: value),
                      );
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _persistProductionDraft();
                      });
                      final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
                      final product = _selectedBatchProduct;
                      if (org?.organizationId == null ||
                          product?.inventoryItemId == null) return;
                      context.read<LocatorListBloc>().add(
                        LocatorListGet(
                          orgId: org!.organizationId!,
                          itemId: product!.inventoryItemId!,
                          subInvCode: value.secondaryInventory ?? '',
                        ),
                      );
                    },
                    validator: (value) =>
                    value == null ? 'Please Select Sub Inventory' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BlocBuilder<LocatorListBloc, LocatorListState>(
                  builder: (context, state) => CustomDropdownSearch<Locator>(
                    enabled: state.isSuccess && state.locatorList.isNotEmpty,
                    value: state.selectedValue,
                    hintText: 'Inventory Locator',
                    items: state.locatorList,
                    onChanged: (value) {
                      _stopRestoringDraftForManualSelection();
                      if (value == null) {
                        context.read<LocatorListBloc>().add(LocatorListDeselect());
                      } else {
                        context.read<LocatorListBloc>().add(
                          LocatorListSelect(selectedValue: value),
                        );
                      }
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _persistProductionDraft();
                      });
                    },
                    validator: (value) =>
                    value == null ? 'Please Select Inventory Locator' : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Single primary action: validates quantity and inventory, then saves.
  // Explicit foreground colors prevent theme overrides from hiding the label.
  Widget _buildSaveProductionButton() {
    if (_selectedBatchProduct == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
        builder: (context, state) {
          final isSaving = state is UserQrSaveLoading;
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSaving
                  ? null
                  : () {
                FocusManager.instance.primaryFocus?.unfocus();
                if (fromkey.currentState?.validate() != true) {
                  _showMessage('Please select Sub Inventory and Locator.');
                  return;
                }
                if (_customValidator()) _userQrSave();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0753AF),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF0753AF),
                disabledForegroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: isSaving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.save_outlined, color: Colors.white),
              label: Text(
                isSaving ? 'Saving...' : 'Save Production',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Saved Production / QR History stays visible and expanded at all times.
  // Preserve search, QR printing, and refresh-after-print behavior.
  Widget _buildQrHistory() {
    return BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
      builder: (context, state) {
        final dataList = state is UserQrPrintSuccess
            ? state.userBatchQrDataList.reversed.toList()
            : [];
        final results = qrSearchText.isEmpty
            ? dataList
            : dataList.where((entry) =>
            _qrSearchableText(entry).contains(qrSearchText)).toList();
        final selectedOrg =
            context.watch<VariableStateHandlerCubit<UserOrg>>().state;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Saved Production / QR History (${dataList.length})',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qrSearchController,
              decoration: const InputDecoration(
                hintText: 'Search Job Order / Item / Locator',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  setState(() => qrSearchText = value.trim().toLowerCase()),
            ),
            const SizedBox(height: 10),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    selectedOrg == null
                        ? 'Select Org to view saved production history.'
                        : dataList.isEmpty
                        ? 'No saved production / QR history found.'
                        : 'No matching QR history found.',
                  ),
                ),
              )
            else
              SizedBox(
                height: 320,
                child: ListView.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final record = results[index];
                    return UserQrPrintWidget(
                      userBatchQrData: record,
                      onPressed: () async {
                        final selectedOrg = context
                            .read<VariableStateHandlerCubit<UserOrg>>().state;
                        if (selectedOrg == null) return;
                        final isPrinted = await context.pushNamed<bool>(
                          PrintQrScreen.routeName,
                          extra: {
                            'userBatchQrData': record,
                            'userQrPrintBlocCtx': context,
                            'userOrg': selectedOrg,
                            'type': 'NO_LOT',
                          },
                        );
                        if (!context.mounted) return;
                        if (isPrinted == true) {
                          context.read<UserQrPrintBloc>().add(
                            GetUserQrPrintData(
                              userid: loggedUser.userId,
                              orgid: selectedOrg.organizationId.toString(),
                              type: 'NO_LOT',
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UserOrgBloc, UserOrgState>(
          listener: (context, state) {
            _tryRestoreOrganization(state);
            _tryApplyInitialOrganization(state);
          },
        ),
        BlocListener<SubInvListBloc, SubInvListState>(
          listener: (context, state) {
            _tryRestoreSubInventory(state);
            if (!state.isLoading) _persistProductionDraft();
          },
        ),
        BlocListener<LocatorListBloc, LocatorListState>(
          listener: (context, state) {
            _tryRestoreLocator(state);
            if (!state.isLoading) _persistProductionDraft();
          },
        ),
        BlocListener<ShiftDataBloc, ShiftDataState>(
          listener: (context, state) => _tryRestoreShift(state),
        ),
        BlocListener<ProdBatchDataBloc, ProdBatchDataState>(
          listener: (context, state) {
            _tryApplyInitialBatch(state);
          },
        ),
        BlocListener<UserQrSaveBloc, UserQrSaveState>(
          listener: (context, state) {
            if (state is UserQrSaveSuccess) {
              _clearProductionDraftAfterSuccess();
              ScaffoldMessenger.of(context).showSnackBar(
                CustomSnackBar.successSnackber(message: 'Successfully Added.'),
              );
              final savedBatch = context
                  .read<VariableStateHandlerCubit<UserBatch>>().state;
              final savedBatchNo = _batchNoForCompleteHandoff(savedBatch);
              final selectedOrg = context
                  .read<VariableStateHandlerCubit<UserOrg>>().state;

              quantityTextController.clear();
              goodQtyTextController.clear();
              badQtyTextController.clear();
              hrTextController.clear();
              context.read<VariableStateHandlerCubit<UserMachine>>().reset();
              context.read<VariableStateHandlerCubit<UserBatch>>().reset();
              context.read<VariableStateHandlerCubit<ShiftData>>().reset();
              context.read<SubInvListBloc>().add(SubInvListDeselect());
              context.read<LocatorListBloc>().add(LocatorListDeselect());
              _clearBatchProducts();
              _resetPendingDetailLookup();
              setState(() => _selectedPendingBatchNo = null);
              _suppressDraftWrites = false;

              if (selectedOrg != null) {
                _fetchPendingBatchNumbers(force: true);
                context.read<UserBasicDataBloc>().add(
                  UserBasicDataGet2(
                    userId: loggedUser.userId,
                    orgid: selectedOrg.organizationId?.toString() ?? '',
                    orgCode: selectedOrg.organizationCode ?? '',
                  ),
                );
                context.read<UserQrPrintBloc>().add(
                  GetUserQrPrintData(
                    userid: loggedUser.userId,
                    orgid: selectedOrg.organizationId?.toString() ?? '',
                    type: 'NO_LOT',
                  ),
                );
              }
              _openBatchCompleteAfterSave(savedBatchNo);
            } else if (state is UserQrSaveError) {
              ScaffoldMessenger.of(context).showSnackBar(
                CustomSnackBar.errorSnackber(message: state.error.toString()),
              );
            }
          },
        ),
        BlocListener<BatchCompActBloc, BatchCompActState>(
          listener: (context, state) {
            if (state.saveStatus == RequestStatus.success) {
              _onSelectedBatchCompleted();
            } else if (state.saveStatus == RequestStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.error?.toString() ?? 'Batch completion failed.'),
                backgroundColor: Colors.red,
              ));
            }
          },
        ),
      ],
      child: PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) _persistProductionDraft();
        },
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: CommonAppBar(appBartitle: widget.fromName),
          floatingActionButton: BlocBuilder<BatchCompActBloc, BatchCompActState>(
            builder: (context, state) {
              // Preserve the existing optional Complete Batch action, only when
              // a batch is actively selected.
              final selectedBatch =
                  context.watch<VariableStateHandlerCubit<UserBatch>>().state;
              if (selectedBatch == null) return const SizedBox.shrink();
              final completing = state.saveStatus == RequestStatus.loading;
              return FloatingActionButton(
                heroTag: 'opm49-batch-complete',
                tooltip: 'Complete Batch',
                onPressed: completing ? null : _completeSelectedBatch,
                backgroundColor: Colors.teal.shade600,
                foregroundColor: Colors.white,
                shape: const CircleBorder(),
                child: completing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.task_alt),
              );
            },
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('New Production',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                // Organization and Batch share a single responsive row.
                // The Batch dropdown's selected text, search results, and list
                // entries contain ONLY the Batch Number (e.g. 41234).
                Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<UserOrgBloc, UserOrgState>(
                        builder: (context, state) => CustomDropdownSearch<UserOrg>(
                          hintText: 'Select Org',
                          value: context.watch<VariableStateHandlerCubit<UserOrg>>().state,
                          enabled: state is UserOrgSuccess && state.userOrg.isNotEmpty,
                          items: state is UserOrgSuccess ? state.userOrg : <UserOrg>[],
                          onChanged: (value) {
                            _stopRestoringDraftForManualSelection();
                            if (value != null) _draftClearedAfterSuccess = false;
                            setState(() {
                              _handoffCancelledByUser = true;
                              _handoffBatchUnavailable = false;
                            });
                            _onSelectOrg(value);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomDropdownSearch<_BatchNumberOption>(
                        hintText: _isLoadingPendingBatches
                            ? 'Loading Batch...'
                            : 'Select Batch',
                        value: _selectedPendingBatchNo == null
                            ? null
                            : _BatchNumberOption(_selectedPendingBatchNo!),
                        enabled: !_isLoadingPendingBatches &&
                            _pendingBatchNumbers.isNotEmpty,
                        items: <String>[
                          ..._pendingBatchNumbers,
                          // Keep restored Batch visible in the dropdown even
                          // when a fresh PENDING_BATCH response omits it.
                          if (_selectedPendingBatchNo != null &&
                              !_pendingBatchNumbers.any((number) =>
                              _normalizeHandoffBatch(number) ==
                                  _normalizeHandoffBatch(_selectedPendingBatchNo)))
                            _selectedPendingBatchNo!,
                        ].map((number) => _BatchNumberOption(number))
                            .toList(growable: false),
                        onChanged: (option) {
                          _stopRestoringDraftForManualSelection();
                          setState(() {
                            _handoffCancelledByUser = true;
                            _handoffBatchUnavailable = false;
                          });
                          _onSelectPendingBatch(option?.number);
                        },
                      ),
                    ),
                  ],
                ),
                if (_hasHandoffBatch && !_handoffBatchApplied &&
                    _handoffBatchUnavailable && !_handoffCancelledByUser)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(
                          'Batch ${widget.initialBatchNo} is not in the Pending Batch list.',
                          style: const TextStyle(color: Colors.deepOrange),
                        )),
                        TextButton.icon(
                          onPressed: _reloadHandoffBatches,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reload'),
                        ),
                      ],
                    ),
                  ),
                if (_restoringProductionDraft &&
                    _draftRestoreStep != 'batch')
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('Restoring saved production draft...',
                        style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                  ),
                if (_restoringProductionDraft &&
                    _draftRestoreStep == 'batch' &&
                    !_isLoadingPendingBatches &&
                    _pendingForOrganizationId != null &&
                    !_pendingBatchNumbers.any((e) =>
                    _normalizeHandoffBatch(e) ==
                        _normalizeHandoffBatch(_draftString('batchNo'))))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Saved draft is kept. Batch ${_draftString('batchNo')} '
                          'is not currently in Pending Batch. Try Reload later.',
                      style: const TextStyle(color: Colors.deepOrange),
                    ),
                  ),
                if (_pendingBatchError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _pendingBatchError!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (_selectedPendingBatchNo != null &&
                    context.watch<VariableStateHandlerCubit<UserBatch>>().state == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isLoadingPendingProductDetails) ...[
                          const Padding(
                            padding: EdgeInsets.only(top: 2, right: 8),
                            child: SizedBox(width: 16, height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            _pendingProductError ?? 'Loading product details...',
                            style: TextStyle(
                              color: _pendingProductError == null
                                  ? Colors.black54 : Colors.deepOrange,
                            ),
                          ),
                        ),
                        if (_pendingProductError != null)
                          IconButton(
                            tooltip: 'Retry loading batch products',
                            icon: const Icon(Icons.refresh),
                            onPressed: () {
                              _pendingDetailAttemptKey = null;
                              _fetchProductionBatchProducts();
                            },
                          ),
                      ],
                    ),
                  ),
                _buildBatchProductList(),
                _buildProductionDetails(),
                _buildSaveProductionButton(),
                const SizedBox(height: 10),
                _buildQrHistory(),
                const SizedBox(height: 80),
              ],
            ),
          ),
          bottomNavigationBar: const UserDetailsWidget(),
        ),
      ),
    );
  }
}



