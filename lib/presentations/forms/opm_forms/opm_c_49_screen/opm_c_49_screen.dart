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



// OPM-C-36 Products tab model: only materials with line_type == 1.
class _Opm49BatchProduct {
  final String itemCode;
  final String itemDescription;
  final num planQty;
  final num actualQty;
  final String uom;
  final String primaryUom;
  final num currentStock;
  final num costAlloc;

  const _Opm49BatchProduct({
    required this.itemCode,
    required this.itemDescription,
    required this.planQty,
    required this.actualQty,
    required this.uom,
    required this.primaryUom,
    required this.currentStock,
    required this.costAlloc,
  });

  static num _num(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory _Opm49BatchProduct.fromJson(Map<String, dynamic> json) {
    return _Opm49BatchProduct(
      itemCode: json['item_code']?.toString() ?? '',
      itemDescription: json['item_description']?.toString() ?? '',
      planQty: _num(json['plan_qty']),
      actualQty: _num(json['actual_qty']),
      uom: json['uom']?.toString() ?? '',
      primaryUom: json['primary_uom']?.toString() ?? '',
      currentStock: _num(json['current_stock']),
      costAlloc: _num(json['cost_alloc']),
    );
  }

  String get label {
    final parts = [itemCode.trim(), itemDescription.trim()]
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? '-' : parts.join(' - ');
  }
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

class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody> {
  // Selected batch Products tab (batch_update?ptype=MATERIAL, line_type=1).
  final TextEditingController _batchProductSearchController = TextEditingController();
  String _batchProductQuery = '';
  List<_Opm49BatchProduct> _batchProducts = <_Opm49BatchProduct>[];
  bool _isLoadingBatchProducts = false;
  String? _batchProductsError;
  String? _batchProductKey;
  int _batchProductRequestId = 0;

  bool _isOpeningBatchComplete = false;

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
    if (!mounted || !_hasHandoffOrganization || _handoffOrgApplied ||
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

  void _tryApplyInitialBatch(ProdBatchDataState state) {
    if (!mounted || !_hasHandoffBatch || !_handoffOrgApplied ||
        _handoffBatchApplied || _handoffCancelledByUser ||
        state is! ProdBatchDataSuccess) {
      return;
    }

    final currentOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (currentOrg == null || !_isHandoffOrganization(currentOrg)) return;

    final expected = widget.initialBatchNo!.trim();
    for (final batch in state.prodBatchList) {
      final candidates = _candidateBatchNumbers(batch);
      if (candidates.any((value) => _sameHandoffBatch(value, expected))) {
        _handoffBatchApplied = true;
        _handoffBatchUnavailable = false;
        debugPrint('OPM49 handoff: selected released batch $expected');
        _onSelectBatch(batch); // existing selection: qty + subinventory + shift
        if (mounted) setState(() {});
        return;
      }
    }

    // Crucial distinction: a released batch may not yet be present in the WIP
    // API response. The dropdown MUST NOT show a fabricated batch in this case.
    debugPrint('OPM49 handoff: $expected missing from WIP API. '
        'Returned ${state.prodBatchList.length} batches.');
    for (final b in state.prodBatchList.take(8)) {
      debugPrint('OPM49 WIP candidate: ${_candidateBatchNumbers(b).join(' | ')}');
    }
    if (!_handoffBatchUnavailable) {
      setState(() => _handoffBatchUnavailable = true);
    }
  }

  void _reloadHandoffBatches() {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null || !_hasHandoffBatch) return;
    setState(() => _handoffBatchUnavailable = false);
    context.read<ProdBatchDataBloc>().add(
      ProdBatchWipDataGet(
        userId: loggedUser.userId,
        orgid: org.organizationId?.toString() ?? '',
        jobOrderNo: '',
      ),
    );
  }

  TextEditingController quantityTextController = TextEditingController();
  FocusNode quantityFocusNode = FocusNode();

  TextEditingController goodQtyTextController = TextEditingController();
  FocusNode goodQtyFocusNode = FocusNode();

  TextEditingController badQtyTextController = TextEditingController();
  FocusNode badQtyFocusNode = FocusNode();

  TextEditingController timeTextController = TextEditingController();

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
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    // ✅ Screen open হলেই fixed batchShift API থেকে shift list load হবে.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ShiftDataBloc>().add(GetShiftData());

      // The global UserOrgBloc may already be in Success before this screen
      // builds, so check its current state in addition to listening to changes.
      if (_hasHandoffOrganization) {
        _tryApplyInitialOrganization(context.read<UserOrgBloc>().state);
      }
      if (_hasHandoffBatch) {
        _tryApplyInitialBatch(context.read<ProdBatchDataBloc>().state);
      }
    });
  }

  @override
  void dispose() {
    quantityTextController.dispose();
    goodQtyTextController.dispose();
    badQtyTextController.dispose();
    quantityFocusNode.dispose();
    goodQtyFocusNode.dispose();
    badQtyFocusNode.dispose();
    timeTextController.dispose();
    hrTextController.dispose();
    hrFocusNode.dispose();
    qrSearchController.dispose();
    _batchProductRequestId++; // Cancel outstanding requests.
    _batchProductSearchController.dispose();
    super.dispose();
  }

  bool _customValidator() {
    if (context.read<VariableStateHandlerCubit<UserOrg>>().state == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.errorSnackber(message: "Please Select Org"),
      );
      return false;
    }

    // ✅ JO is OPTIONAL now -> no validation required

    if (context.read<VariableStateHandlerCubit<UserBatch>>().state == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.errorSnackber(message: "Please Select Batch"),
      );
      return false;
    }

    // ✅ Machine is OPTIONAL now -> no validation required

    return true;
  }

  void _userQrSave() {
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedMachine =
        context.read<VariableStateHandlerCubit<UserMachine>>().state; // ✅ can be null
    final selectedBatch =
        context.read<VariableStateHandlerCubit<UserBatch>>().state;
    final seletedShift =
        context.read<VariableStateHandlerCubit<ShiftData>>().state;

    final subInvCode =
    context.read<LocatorListBloc>().state.selectedValue!.subinventoryCode!;
    final locId =
    context.read<LocatorListBloc>().state.selectedValue!.secondaryLocator!;
    final locator =
    context.read<LocatorListBloc>().state.selectedValue!.fullLocator!;

    debugPrint("+++++++++++++production locator: ${locator}++++++++++++++++++++++++++++++++++++++");

    context.read<UserQrSaveBloc>().add(
      UserQrSaveWithTrnNoLot(
        userid: loggedUser.userId,
        itemid: selectedBatch!.inventoryItemId.toString(),
        machine: selectedMachine?.machineName ?? "", // ✅ optional
        batchid: selectedBatch.batchId.toString(),
        orgid: selectedOrg!.organizationId.toString(),
        goodQty: goodQtyTextController.text,
        badQty: badQtyTextController.text,
        qty: quantityTextController.text,
        // Dropdown থেকে shift change করলে changed shift save হবে.
        // Change না করলে batch-এর current shift save হবে.
        shiftnm: seletedShift?.shiftName ?? selectedBatch.shiftName ?? "",
        shiftFromTime: timeTextController.text,
        subInvCode: subInvCode,
        locId: locId,
        locator: locator,
        hr: hrTextController.text.isEmpty
            ? 0
            : (num.tryParse(hrTextController.text) ?? 0), // ✅ safe parse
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

  // If the API still rejects a batch, use OPM-C-36's own PENDING_BATCH
  // endpoint to identify its canonical batch_no.  Do not guess another batch.
  Future<String?> _findBatchNoInPendingList({
    required String baseUrl,
    required int organizationId,
    required UserBatch batch,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/ords/rpro/batch/batch_update').replace(
        queryParameters: <String, String>{
          'p_organization_id': organizationId.toString(),
          'p_batch_no': '',
          'ptype': 'PENDING_BATCH',
        },
      );
      final response = await http.get(
        uri,
        headers: const <String, String>{'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['batches'] is! List) return null;
      if (decoded['return_status']?.toString().toUpperCase() != 'S') return null;

      final rawLabel = '${batch.batchNo ?? ''} | ${batch.toString()}';
      final found = <String>{};
      for (final dynamic row in decoded['batches'] as List) {
        if (row is! Map) continue;
        final number = (row['batch_no'] ?? row['BATCH_NO'])?.toString().trim() ?? '';
        if (number.isEmpty) continue;
        final exactToken = RegExp(
          r'(^|[^A-Za-z0-9])' + RegExp.escape(number) + r'($|[^A-Za-z0-9])',
          caseSensitive: false,
        );
        if (exactToken.hasMatch(rawLabel)) found.add(number);
      }
      // Exactly one canonical match is required to avoid mixing batches.
      return found.length == 1 ? found.single : null;
    } catch (error) {
      log('OPM-C-49 canonical batch lookup unavailable: $error');
      return null;
    }
  }

  void _clearBatchProducts() {
    _batchProductRequestId++; // Ignore delayed response for previous selection.
    _batchProductSearchController.clear();
    if (!mounted) return;
    setState(() {
      _batchProductQuery = '';
      _batchProducts = <_Opm49BatchProduct>[];
      _batchProductsError = null;
      _isLoadingBatchProducts = false;
      _batchProductKey = null;
    });
  }

  Future<void> _loadBatchProducts(UserBatch batch, {bool force = false}) async {
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final orgId = selectedOrg?.organizationId;
    final batchNo = _resolveBatchProductNumber(batch);
    final key = '$orgId::$batchNo';
    if (!mounted) return;
    if (!force && _batchProductKey == key) return;
    final requestId = ++_batchProductRequestId;

    setState(() {
      _batchProductKey = key;
      _batchProducts = <_Opm49BatchProduct>[];
      _batchProductsError = null;
      _isLoadingBatchProducts = true;
    });

    if (orgId == null || orgId <= 0 || batchNo.isEmpty) {
      setState(() {
        _isLoadingBatchProducts = false;
        _batchProductsError = batchNo.isEmpty
            ? 'Selected batch number was not found in UserBatch data.'
            : 'Please select Organization first.';
      });
      return;
    }

    try {
      late final AppConfig config;
      try {
        config = getService<AppConfig>();
      } catch (_) {
        config = AppConfigImplRfl.instance;
      }
      final baseUrl = config.baseUrl.replaceAll(RegExp(r'/$'), '');

      Future<Map<String, dynamic>> getMaterials(String number) async {
        final uri = Uri.parse('$baseUrl/ords/rpro/batch/batch_update').replace(
          queryParameters: <String, String>{
            'p_organization_id': orgId.toString(),
            'p_batch_no': number,
            'ptype': 'MATERIAL',
          },
        );
        log('OPM-C-49 BATCH PRODUCTS GET: $uri');
        final response = await http.get(
          uri,
          headers: const <String, String>{'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 30));
        log('OPM-C-49 BATCH PRODUCTS HTTP: ${response.statusCode}');
        log('OPM-C-49 BATCH PRODUCTS RESPONSE: ${response.body}');
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception('Batch Product API failed. HTTP ${response.statusCode}');
        }
        final decoded = jsonDecode(response.body);
        if (decoded is! Map) throw const FormatException('Invalid batch product response');
        final data = Map<String, dynamic>.from(decoded);
        final statusCode = int.tryParse(data['status_code']?.toString() ?? '') ?? response.statusCode;
        final returnStatus = data['return_status']?.toString().trim().toUpperCase() ?? '';
        if (statusCode != 200 || returnStatus != 'S') {
          throw Exception(data['message']?.toString() ?? 'Unable to load batch products');
        }
        return data;
      }

      Map<String, dynamic> data;
      var resolvedNo = batchNo;
      try {
        data = await getMaterials(batchNo);
      } catch (error) {
        // Only retry a known "batch not found" response.  Network and
        // authentication errors are *not* silently swallowed or retried.
        if (!error.toString().toLowerCase().contains('batch not found')) rethrow;
        final canonical = await _findBatchNoInPendingList(
          baseUrl: baseUrl,
          organizationId: orgId,
          batch: batch,
        );
        if (canonical == null || canonical == batchNo) rethrow;
        resolvedNo = canonical;
        log('OPM-C-49 RETRY WITH CANONICAL BATCH NO: $resolvedNo');
        data = await getMaterials(resolvedNo);
      }

      final materials = data['materials'];
      final products = <_Opm49BatchProduct>[];
      if (materials is List) {
        for (final raw in materials) {
          if (raw is! Map) continue;
          final item = Map<String, dynamic>.from(raw);
          final lineTypeRaw = item['line_type'];
          final int? lineType = lineTypeRaw is num
              ? lineTypeRaw.toInt()
              : int.tryParse(lineTypeRaw?.toString() ?? '');
          if (lineType == 1) {
            products.add(_Opm49BatchProduct.fromJson(item));
          }
        }
      }

      if (!mounted || requestId != _batchProductRequestId) return;
      final currentOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
      final currentBatch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
      if (currentOrg?.organizationId != orgId ||
          currentBatch == null ||
          currentBatch.batchId != batch.batchId ||
          _resolveBatchProductNumber(currentBatch) != batchNo) return;

      setState(() {
        _batchProducts = products;
        _isLoadingBatchProducts = false;
        _batchProductsError = null;
      });
      log('OPM-C-49 PRODUCTS FOR $batchNo: ${products.length}');
    } catch (error, stackTrace) {
      log('OPM-C-49 BATCH PRODUCT ERROR', error: error, stackTrace: stackTrace);
      if (!mounted || requestId != _batchProductRequestId) return;
      setState(() {
        _batchProducts = <_Opm49BatchProduct>[];
        _isLoadingBatchProducts = false;
        _batchProductsError = '${error.toString().replaceFirst('Exception: ', '')}\n'
            '(Org ID: $orgId, Batch No: $batchNo)';
      });
    }
  }

  Widget _buildBatchProductList() {
    final selectedBatch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    if (selectedBatch == null) return const SizedBox.shrink();

    final query = _batchProductQuery.trim().toLowerCase();
    final filtered = _batchProducts.where((item) =>
    query.isEmpty ||
        item.itemCode.toLowerCase().contains(query) ||
        item.itemDescription.toLowerCase().contains(query)).toList();

    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isLoadingBatchProducts) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 10),
            const Text('Loading selected batch products...'),
          ] else if (_batchProductsError != null) ...[
            Text(_batchProductsError!, style: const TextStyle(color: Colors.red)),
          ] else if (_batchProducts.isEmpty) ...[
            const Text('No products found in selected batch.'),
          ] else ...[
            TextField(
              controller: _batchProductSearchController,
              onChanged: (value) => setState(() => _batchProductQuery = value),
              decoration: InputDecoration(
                hintText: 'Search Product',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            for (final item in filtered) ...[
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  child: Text(
                    item.label, // Item Code - Item Name only
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No matching product found.'),
              ),
          ],
        ],
      ),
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
    timeTextController.clear();
    hrTextController.clear();

    // Discard products belonging to the previously selected batch.
    _clearBatchProducts();

    // ✅ First update selected Org.
    context.read<VariableStateHandlerCubit<UserOrg>>().update(value);

    // ✅ Shift list fixed API থেকে refresh হবে.
    context.read<ShiftDataBloc>().add(GetShiftData());

    // ✅ Org select করলেই ওই Org-এর ALL Batch load হবে.
    // JO optional, তাই jobOrderNo empty পাঠানো হচ্ছে.
    context.read<ProdBatchDataBloc>().add(
      ProdBatchWipDataGet(
        userId: loggedUser.userId,
        orgid: value.organizationId?.toString() ?? "",
        jobOrderNo: "",
      ),
    );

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
      timeTextController.clear();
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
    timeTextController.clear();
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

    if (value == null) {
      return;
    }

    // ✅ Selected batch update
    context.read<VariableStateHandlerCubit<UserBatch>>().update(value);

    // ✅ Every batch selection starts with a clean changed-shift selection
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    timeTextController.clear();
    hrTextController.clear();

    // ✅ IMPORTANT FIX:
    // ShiftDataBloc কোনো কারণে Initial/Error/Reset state-এ থাকলেও
    // batch select করলেই shift list আবার load হবে.
    context.read<ShiftDataBloc>().add(GetShiftData());

    goodQtyTextController.text = value.totalPQty?.toString() ?? "0";
    badQtyTextController.text = "0";
    quantityTextController.text = value.totalPQty?.toString() ?? "0";

    // ✅ Previous Sub Inventory + Locator clear
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;

    // Load the same batch-specific Products tab shown in OPM-C-36.
    _batchProductSearchController.clear();
    _batchProductQuery = '';
    _loadBatchProducts(value);

    if (selectedOrg?.organizationId != null && value.inventoryItemId != null) {
      context.read<SubInvListBloc>().add(
        SubInvListGet(
          orgId: selectedOrg!.organizationId!,
          itemId: value.inventoryItemId!,
        ),
      );
    }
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
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    quantityTextController.clear();
    goodQtyTextController.clear();
    badQtyTextController.clear();
    timeTextController.clear();
    hrTextController.clear();

    if (selectedOrg == null) return;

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

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UserOrgBloc, UserOrgState>(
          listener: (context, state) => _tryApplyInitialOrganization(state),
        ),
        BlocListener<ProdBatchDataBloc, ProdBatchDataState>(
          listener: (context, state) => _tryApplyInitialBatch(state),
        ),
      ],
      child: BlocListener<UserQrSaveBloc, UserQrSaveState>(
        listener: (context, state) {
          if (state is UserQrSaveSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              CustomSnackBar.successSnackber(message: "Successfully Added.."),
            );

            quantityTextController.clear();
            goodQtyTextController.clear();
            badQtyTextController.clear();
            hrTextController.clear();
            timeTextController.clear();

            // Read Batch No BEFORE UserBatch cubit is reset below.
            final UserBatch? savedBatch =
                context.read<VariableStateHandlerCubit<UserBatch>>().state;
            final String savedBatchNo = _batchNoForCompleteHandoff(savedBatch);

            final selectedOrg =
                context.read<VariableStateHandlerCubit<UserOrg>>().state;

            context.read<VariableStateHandlerCubit<UserMachine>>().reset();
            context.read<VariableStateHandlerCubit<UserBatch>>().reset();
            _clearBatchProducts();
            context.read<VariableStateHandlerCubit<ShiftData>>().reset();
            context.read<SubInvListBloc>().add(SubInvListDeselect());
            context.read<LocatorListBloc>().add(LocatorListDeselect());

            // ✅ IMPORTANT: Shift list reset করবো না.
            // শুধু selected changed shift উপরে reset হয়েছে.
            // এতে next batch-এ dropdown hide হবে না.

            if (selectedOrg != null) {
              context.read<UserBasicDataBloc>().add(
                UserBasicDataGet2(
                  userId: loggedUser.userId,
                  orgid: selectedOrg.organizationId?.toString() ?? "",
                  orgCode: selectedOrg.organizationCode ?? "",
                ),
              );

              context.read<UserQrPrintBloc>().add(
                GetUserQrPrintData(
                  userid: loggedUser.userId,
                  orgid: selectedOrg.organizationId?.toString() ?? "", type: 'NO_LOT',
                ),
              );
            }

            // Navigate only on a successful Save; errors stay on OPM-C-49.
            _openBatchCompleteAfterSave(savedBatchNo);
          }

          if (state is UserQrSaveError) {
            ScaffoldMessenger.of(context).showSnackBar(
              CustomSnackBar.errorSnackber(message: state.error.toString()),
            );
          }
        },
        child: BlocListener<BatchCompActBloc, BatchCompActState>(
          listener: (context, state) {
            if (state.saveStatus == RequestStatus.success) {
              _onSelectedBatchCompleted();
            } else if (state.saveStatus == RequestStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error?.toString() ?? 'Batch completion failed.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: CommonAppBar(appBartitle: "oppm49"+widget.fromName),
            floatingActionButton: BlocBuilder<BatchCompActBloc, BatchCompActState>(
              builder: (context, state) {
                final bool isCompleting =
                    state.saveStatus == RequestStatus.loading;
                return FloatingActionButton(
                  heroTag: 'opm49-batch-complete',
                  tooltip: isCompleting ? 'Completing Batch...' : 'Complete Batch',
                  onPressed: isCompleting ? null : _completeSelectedBatch,
                  backgroundColor: Colors.teal.shade600,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  child: isCompleting
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.task_alt, size: 27),
                );
              },
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            body: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    const SizedBox(height: 5),
                    Form(
                      key: fromkey,
                      child: Column(
                        children: [
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              Expanded(
                                child: BlocBuilder<UserOrgBloc, UserOrgState>(
                                  builder: (context, state) {
                                    return CustomDropdownSearch<UserOrg>(
                                      hintText: "Select Org",
                                      value: context
                                          .watch<VariableStateHandlerCubit<UserOrg>>()
                                          .state,
                                      enabled: state is UserOrgSuccess
                                          ? state.userOrg.isNotEmpty
                                          : false,
                                      items: state is UserOrgSuccess ? state.userOrg : [],
                                      onChanged: (value) {
                                        setState(() {
                                          _handoffCancelledByUser = true;
                                          _handoffBatchUnavailable = false;
                                        });
                                        _onSelectOrg(value);
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),

                              // ✅ Machine dropdown optional (label updated + null safe onChanged)
                              Expanded(
                                child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
                                  builder: (context, state) {
                                    return CustomDropdownSearch<UserMachine>(
                                      enabled: state is UserBasicDataSuccess
                                          ? (state.prodBasicData.userMachineData?.isNotEmpty ??
                                          false)
                                          : false,
                                      value: context
                                          .watch<VariableStateHandlerCubit<UserMachine>>()
                                          .state,
                                      hintText: "Select Machine",
                                      items: state is UserBasicDataSuccess
                                          ? (state.prodBasicData.userMachineData ?? [])
                                          : [],
                                      onChanged: _onSelectMachine,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
                                  builder: (context, state) {
                                    return CustomDropdownSearch<PendingJo>(
                                      enabled: state is UserBasicDataSuccess
                                          ? (state.prodBasicData.pendingJoList?.isNotEmpty ??
                                          false)
                                          : false,
                                      value: context
                                          .watch<VariableStateHandlerCubit<PendingJo>>()
                                          .state,
                                      hintText: "Select JO (Optional)",
                                      onChanged: (value) {
                                        setState(() {
                                          _handoffCancelledByUser = true;
                                          _handoffBatchUnavailable = false;
                                        });
                                        _onSelectJO(value);
                                      },
                                      items: state is UserBasicDataSuccess
                                          ? (state.prodBasicData.pendingJoList ?? [])
                                          : [],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: BlocBuilder<ProdBatchDataBloc, ProdBatchDataState>(
                                  builder: (context, state) {
                                    return CustomDropdownSearch<UserBatch>(
                                      enabled: state is ProdBatchDataSuccess
                                          ? state.prodBatchList.isNotEmpty
                                          : false,
                                      value: context
                                          .watch<VariableStateHandlerCubit<UserBatch>>()
                                          .state,
                                      hintText: "Select Batch",
                                      onChanged: (value) {
                                        setState(() {
                                          _handoffCancelledByUser = true;
                                          _handoffBatchUnavailable = false;
                                        });
                                        _onSelectBatch(value);
                                      },
                                      items: state is ProdBatchDataSuccess
                                          ? state.prodBatchList
                                          : [],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (_hasHandoffBatch &&
                              !_handoffBatchApplied &&
                              _handoffBatchUnavailable &&
                              !_handoffCancelledByUser)
                            Padding(
                              padding: const EdgeInsets.only(top: 6, bottom: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Batch ${widget.initialBatchNo} is not available '
                                          'in the WIP batch list yet.',
                                      style: const TextStyle(
                                        color: Colors.deepOrange,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: _reloadHandoffBatches,
                                    icon: const Icon(Icons.refresh, size: 17),
                                    label: const Text('Reload'),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              BlocBuilder<SubInvListBloc, SubInvListState>(
                                builder: (context, state) {
                                  return Expanded(
                                    child: CustomDropdownSearch<SubInventory>(
                                      enabled:
                                      state.isSuccess ? state.subInvList.isNotEmpty : false,
                                      value: state.selectedValue,
                                      hintText: "Sub Inventory",
                                      onChanged: (value) {
                                        if (value != null) {
                                          context.read<LocatorListBloc>().add(LocatorListDeselect());
                                          context
                                              .read<SubInvListBloc>()
                                              .add(SubInvListSelect(selectedValue: value));

                                          context.read<LocatorListBloc>().add(
                                            LocatorListGet(
                                              orgId: context
                                                  .read<VariableStateHandlerCubit<UserOrg>>()
                                                  .state!
                                                  .organizationId ??
                                                  0,
                                              itemId: context
                                                  .read<VariableStateHandlerCubit<UserBatch>>()
                                                  .state!
                                                  .inventoryItemId ??
                                                  0,
                                              subInvCode: value.secondaryInventory ?? "",
                                            ),
                                          );
                                        }
                                      },
                                      items: state.subInvList,
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select Sub Inventory";
                                        }
                                        return null;
                                      },
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              BlocBuilder<LocatorListBloc, LocatorListState>(
                                builder: (context, state) {
                                  return Expanded(
                                    child: CustomDropdownSearch<Locator>(
                                      enabled: state.isSuccess
                                          ? state.locatorList.isNotEmpty
                                          : false,
                                      value: state.selectedValue,
                                      hintText: "Locator",
                                      onChanged: (value) {
                                        if (value != null) {
                                          context
                                              .read<LocatorListBloc>()
                                              .add(LocatorListSelect(selectedValue: value));
                                        }
                                      },
                                      items: state.locatorList,
                                      validator: (value) {
                                        if (value == null) {
                                          return "Please Select Locator";
                                        }
                                        return null;
                                      },
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          CommonLableWthTextField(
                            lableName: "Good Qty",
                            focusNode: goodQtyFocusNode,
                            textController: goodQtyTextController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                              NumericalRangeFormatter(
                                min: 1.0,
                                max: context
                                    .watch<VariableStateHandlerCubit<UserBatch>>()
                                    .state
                                    ?.totalPQty ??
                                    0,
                              ),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please Enter Good Quantity";
                              }
                              if ((num.tryParse(value) ?? 0) <= 0) {
                                return "Can't Be Zero";
                              }
                              return null;
                            },
                            onChanged: (value) {
                              final goodQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
                              badQtyTextController.text = "0";
                              final badQty = badQtyTextController.text.isEmpty
                                  ? 0
                                  : (num.tryParse(badQtyTextController.text) ?? 0);
                              quantityTextController.text = (goodQty + badQty).toString();
                            },
                          ),
                          const SizedBox(height: 10),
                          CommonLableWthTextField(
                            lableName: "Bad Qty",
                            focusNode: badQtyFocusNode,
                            textController: badQtyTextController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                              // ✅ allow 0 for bad qty (optional fix; keeps your UI consistent)
                              NumericalRangeFormatter(
                                min: 0.0,
                                max: context
                                    .watch<VariableStateHandlerCubit<UserBatch>>()
                                    .state
                                    ?.totalPQty ??
                                    0,
                              ),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please Enter Bad Quantity";
                              }
                              return null;
                            },
                            onChanged: (value) {
                              final badQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
                              final goodQty = goodQtyTextController.text.isEmpty
                                  ? 0
                                  : (num.tryParse(goodQtyTextController.text) ?? 0);
                              quantityTextController.text = (goodQty + badQty).toString();
                            },
                          ),
                          const SizedBox(height: 10),
                          CommonLableWthTextField(
                            lableName: "Quantity",
                            readOnly: true,
                            focusNode: quantityFocusNode,
                            textController: quantityTextController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please Enter Quantity";
                              }
                              return null;
                            },
                            onChanged: (value) {},
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                    // ✅ FIXED: Shift section আর ShiftDataSuccess না হলে hide হবে না.
                    // API loading/error/reset state-এও dropdown row visible থাকবে.
                    BlocBuilder<ShiftDataBloc, ShiftDataState>(
                      builder: (context, state) {
                        final List<ShiftData> shiftList = state is ShiftDataSuccess
                            ? state.shiftList
                            : <ShiftData>[];

                        return Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: CommonDropdownButton<ShiftData>(
                                hintText: state is ShiftDataLoading
                                    ? "Loading Shift..."
                                    : state is ShiftDataError
                                    ? "Shift Load Failed"
                                    : "Change Shift",
                                value: context
                                    .watch<VariableStateHandlerCubit<ShiftData>>()
                                    .state,
                                items: shiftList,
                                onChanged: (value) {
                                  if (value == null) {
                                    return;
                                  }

                                  context
                                      .read<VariableStateHandlerCubit<ShiftData>>()
                                      .update(value);

                                  // batchShift API-এর FROM_SHIFT এখন numeric range
                                  // (যেমন 5000, 7001), time string না।
                                  // তাই এটাকে Change Time field-এ বসাব না।
                                  timeTextController.clear();
                                  hrTextController.clear();
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CommonTextFieldWidget(
                                hintText: "Change Time",
                                controller: timeTextController,
                                readOnly: true,
                                textAlign: TextAlign.center,
                                onTap: () async {
                                  try {
                                    // Shift select না করলে default current time দিয়ে picker open হবে.
                                    TimeOfDay initialTime = TimeOfDay.now();

                                    if (timeTextController.text.trim().isNotEmpty) {
                                      final parts =
                                      timeTextController.text.trim().split(":");

                                      if (parts.length == 2) {
                                        final hour = int.tryParse(parts[0]);
                                        final minute = int.tryParse(parts[1]);

                                        if (hour != null &&
                                            minute != null &&
                                            hour >= 0 &&
                                            hour <= 23 &&
                                            minute >= 0 &&
                                            minute <= 59) {
                                          initialTime = TimeOfDay(
                                            hour: hour,
                                            minute: minute,
                                          );
                                        }
                                      }
                                    }

                                    final pickedTime = await showTimePicker(
                                      context: context,
                                      initialTime: initialTime,
                                    );

                                    if (pickedTime != null && context.mounted) {
                                      timeTextController.text =
                                      "${pickedTime.hour.toString().padLeft(2, "0")}:${pickedTime.minute.toString().padLeft(2, "0")}";
                                    }
                                  } catch (e) {
                                    log(e.toString());
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CommonTextFieldWidget(
                                hintText: "Enter Hr",
                                controller: hrTextController,
                                focusNode: hrFocusNode,
                                textAlign: TextAlign.center,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onTap: () {},
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 5),
                    BlocBuilder<VariableStateHandlerCubit<UserBatch>, UserBatch?>(
                      builder: (context, state) {
                        // Dropdown-এর selected shift listen করছি।
                        // User Cat-B select করলে blue card-এও সাথে সাথে Cat-B দেখাবে।
                        final selectedShift = context
                            .watch<VariableStateHandlerCubit<ShiftData>>()
                            .state;

                        if (state != null) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
                            decoration: BoxDecoration(
                              color: appTheme.primary,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Shift:",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              selectedShift?.shiftName ??
                                                  state.shiftName ??
                                                  "",
                                              textAlign: TextAlign.right,
                                              style: textTheme.bodyMedium!.copyWith(
                                                color: appTheme.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Man Power:",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              state.shiftManPower.toString(),
                                              textAlign: TextAlign.right,
                                              style: textTheme.bodyMedium!.copyWith(
                                                color: appTheme.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "B Qty: ",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              state.originalQty.toString(),
                                              textAlign: TextAlign.right,
                                              style: textTheme.bodyMedium!.copyWith(
                                                color: appTheme.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "M Qty :",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              state.totalQty.toString(),
                                              textAlign: TextAlign.right,
                                              style: textTheme.bodyMedium!.copyWith(
                                                color: appTheme.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "P Qty :",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              "${(state.originalQty ?? 0) - (state.totalQty ?? 0)}",
                                              textAlign: TextAlign.right,
                                              style: textTheme.bodyMedium!.copyWith(
                                                color: appTheme.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }
                        return Container();
                      },
                    ),
                    const SizedBox(height: 5),
                    // Same selected-batch Products list as OPM-C-36.
                    _buildBatchProductList(),
                    BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
                      builder: (context, state) {
                        return ElevatedButton(
                          onPressed: state is UserQrSaveLoading
                              ? () {}
                              : () {
                            if (fromkey.currentState!.validate()) {
                              if (_customValidator()) {
                                _userQrSave();
                              }
                            }
                          },
                          child: Text(
                            state is UserQrSaveLoading ? "Saving.." : "Save",
                            style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
                          ),
                        );
                      },
                    ),
                    BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
                      builder: (context, state) {
                        if (state is! UserQrPrintSuccess) {
                          // ✅ List show না হলে search field hide থাকবে
                          return const SizedBox.shrink();
                        }

                        final qrDataList = state.userBatchQrDataList.reversed.toList();

                        if (qrDataList.isEmpty) {
                          // ✅ Original list empty হলে search field hide থাকবে
                          return const SizedBox.shrink();
                        }

                        final filteredQrDataList = qrSearchText.isEmpty
                            ? qrDataList
                            : qrDataList.where((data) {
                          return _qrSearchableText(data).contains(qrSearchText);
                        }).toList();

                        return Column(
                          children: [
                            const SizedBox(height: 10),
                            TextField(
                              controller: qrSearchController,
                              decoration: InputDecoration(
                                hintText: "Search Job Order / Item / Locator",
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: qrSearchText.isNotEmpty
                                    ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    qrSearchController.clear();
                                    setState(() {
                                      qrSearchText = "";
                                    });
                                  },
                                )
                                    : null,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: appTheme.primary),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: appTheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  qrSearchText = value.trim().toLowerCase();
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 300,
                              child: filteredQrDataList.isEmpty
                                  ? const Center(
                                child: Text(
                                  "No data found",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                                  : ListView.separated(
                                itemCount: filteredQrDataList.length,
                                separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final userBatchQrData = filteredQrDataList[index];

                                  return UserQrPrintWidget(
                                    userBatchQrData: userBatchQrData,
                                    onPressed: () async {
                                      final userOrg = context
                                          .read<VariableStateHandlerCubit<UserOrg>>()
                                          .state!;

                                      final bool? isPrinted =
                                      await context.pushNamed<bool>(
                                        PrintQrScreen.routeName,
                                        extra: {
                                          "userBatchQrData": userBatchQrData,
                                          "userQrPrintBlocCtx": context,
                                          "userOrg": userOrg,
                                          "type": 'NO_LOT',
                                        },
                                      );

                                      if (!context.mounted) return;

                                      if (isPrinted == true) {
                                        context.read<UserQrPrintBloc>().add(
                                          GetUserQrPrintData(
                                            userid: loggedUser.userId,
                                            orgid: userOrg.organizationId
                                                .toString(), type: 'NO_LOT',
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
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: const UserDetailsWidget(),
          ), // Scaffold
        ), // BatchCompActBloc listener
      ), // UserQrSaveBloc listener
    ); // Initial org + batch selection listeners
  }
}


