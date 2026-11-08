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
// import 'package:pran_rfl_erp/config/app_config.dart';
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
//   // Only this endpoint supplies the Select Batch dropdown options.
//   // The existing WIP bloc is still retained for UserBatch production metadata
//   // (batchId, inventoryItemId, quantities, shift), not to populate the list.
//   List<String> _pendingBatchNumbers = <String>[];
//   String? _selectedPendingBatchNo;
//   String? _pendingBatchError;
//   bool _isLoadingPendingBatches = false;
//   bool _selectedBatchDetailsUnavailable = false;
//   int _pendingBatchRequestId = 0;
//
//   // Use the same dynamic base-url configuration as OPM-C-36.
//   String _pendingBatchBaseUrl() {
//     AppConfig config;
//     try {
//       config = getService<AppConfig>();
//     } catch (_) {
//       config = AppConfigImplRfl.instance;
//     }
//     return config.baseUrl.replaceAll(RegExp(r'/$'), '');
//   }
//
//   Future<void> _fetchPendingBatchNumbers() async {
//     final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     final int? organizationId = org?.organizationId;
//     if (organizationId == null) return;
//
//     final int requestId = ++_pendingBatchRequestId;
//     setState(() {
//       _isLoadingPendingBatches = true;
//       _pendingBatchError = null;
//     });
//
//     try {
//       final Uri uri = Uri.parse(
//         '${_pendingBatchBaseUrl()}/ords/rpro/batch/batch_update',
//       ).replace(queryParameters: <String, String>{
//         'p_organization_id': organizationId.toString(),
//         'p_batch_no': '',
//         'ptype': 'PENDING_BATCH',
//       });
//
//       debugPrint('OPM-C-49 Select Batch GET: $uri');
//       final http.Response response = await http.get(
//         uri,
//         headers: const <String, String>{'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 30));
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception('Pending Batch API HTTP ${response.statusCode}');
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//       if (decoded is! Map) {
//         throw const FormatException('Invalid Pending Batch response');
//       }
//       final data = Map<String, dynamic>.from(decoded);
//       final int statusCode = int.tryParse('${data['status_code']}') ??
//           response.statusCode;
//       final String returnStatus =
//       (data['return_status'] ?? '').toString().trim().toUpperCase();
//       if (statusCode != 200 || returnStatus != 'S') {
//         throw Exception((data['message'] ?? 'Unable to load Pending Batches')
//             .toString());
//       }
//
//       final rawList = data['batches'];
//       final Set<String> unique = <String>{};
//       if (rawList is List) {
//         for (final raw in rawList) {
//           if (raw is! Map) continue;
//           final dynamic no = raw['batch_no'] ?? raw['batchNo'] ?? raw['BATCH_NO'];
//           final String number = no?.toString().trim() ?? '';
//           if (number.isNotEmpty) unique.add(number);
//         }
//       }
//
//       if (!mounted || requestId != _pendingBatchRequestId ||
//           context.read<VariableStateHandlerCubit<UserOrg>>().state
//               ?.organizationId != organizationId) return;
//
//       setState(() {
//         _pendingBatchNumbers = unique.toList(growable: false);
//         _isLoadingPendingBatches = false;
//         _pendingBatchError = _pendingBatchNumbers.isEmpty
//             ? 'No pending batch found for the selected organization.'
//             : null;
//         if (_selectedPendingBatchNo != null &&
//             !_pendingBatchNumbers.contains(_selectedPendingBatchNo)) {
//           _selectedPendingBatchNo = null;
//           _selectedBatchDetailsUnavailable = false;
//           context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//         }
//       });
//
//       _tryApplyInitialBatch(context.read<ProdBatchDataBloc>().state);
//       _resolveSelectedPendingBatch(showError: false);
//     } catch (e, stackTrace) {
//       debugPrint('OPM-C-49 Pending Batch error: $e\n$stackTrace');
//       if (!mounted || requestId != _pendingBatchRequestId ||
//           context.read<VariableStateHandlerCubit<UserOrg>>().state
//               ?.organizationId != organizationId) return;
//       setState(() {
//         _isLoadingPendingBatches = false;
//         _pendingBatchNumbers = <String>[];
//         _pendingBatchError = e.toString().replaceFirst('Exception: ', '');
//       });
//     }
//   }
//
//   // Preserve the original UserBatch instance: saving production and looking
//   // up locators require the metadata in that model, not just batch_no.
//   void _resolveSelectedPendingBatch({bool showError = false}) {
//     final String? batchNo = _selectedPendingBatchNo;
//     if (batchNo == null || batchNo.isEmpty) return;
//
//     final wipState = context.read<ProdBatchDataBloc>().state;
//     if (wipState is! ProdBatchDataSuccess) return;
//
//     UserBatch? match;
//     for (final UserBatch batch in wipState.prodBatchList) {
//       if (_candidateBatchNumbers(batch)
//           .any((candidate) => _sameHandoffBatch(candidate, batchNo))) {
//         match = batch;
//         break;
//       }
//     }
//
//     if (match != null) {
//       _onSelectBatch(match);
//       if (mounted) {
//         setState(() {
//           _selectedBatchDetailsUnavailable = false;
//           if (_hasHandoffBatch && !_handoffCancelledByUser &&
//               _sameHandoffBatch(batchNo, widget.initialBatchNo!)) {
//             _handoffBatchApplied = true;
//             _handoffBatchUnavailable = false;
//           }
//         });
//       }
//       return;
//     }
//
//     // Do not fabricate IDs or allow Save with a batch_no-only record.
//     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//     context.read<SubInvListBloc>().add(SubInvListDeselect());
//     context.read<LocatorListBloc>().add(LocatorListDeselect());
//     if (mounted) {
//       setState(() {
//         _selectedBatchDetailsUnavailable = true;
//         if (_hasHandoffBatch && !_handoffCancelledByUser) {
//           _handoffBatchUnavailable = true;
//         }
//       });
//       if (showError) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//           content: Text('Batch number found, but production details '
//               '(Batch ID / Item ID) are missing from the WIP API.'),
//         ));
//       }
//     }
//   }
//
//   void _onSelectPendingBatchNo(String? batchNo) {
//     FocusManager.instance.primaryFocus?.unfocus();
//     if (batchNo == null || batchNo.isEmpty) return;
//     // Clear old batch/locator/quantity immediately, even when the new model
//     // is not yet available, to prevent accidentally saving a prior batch.
//     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//     context.read<SubInvListBloc>().add(SubInvListDeselect());
//     context.read<LocatorListBloc>().add(LocatorListDeselect());
//     goodQtyTextController.clear();
//     badQtyTextController.clear();
//     quantityTextController.clear();
//     timeTextController.clear();
//     hrTextController.clear();
//     setState(() {
//       _selectedPendingBatchNo = batchNo;
//       _selectedBatchDetailsUnavailable = false;
//       _handoffCancelledByUser = true;
//       _handoffBatchUnavailable = false;
//     });
//     _resolveSelectedPendingBatch(showError: true);
//   }
//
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
//   // Handoff batch is selected only if the new PENDING_BATCH endpoint returns it.
//   // The original WIP response is used only for the UserBatch metadata.
//   void _tryApplyInitialBatch(ProdBatchDataState state) {
//     if (!mounted || !_hasHandoffBatch || !_handoffOrgApplied ||
//         _handoffBatchApplied || _handoffCancelledByUser ||
//         _isLoadingPendingBatches) return;
//
//     final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     if (org == null || !_isHandoffOrganization(org)) return;
//
//     final String expected = widget.initialBatchNo!.trim();
//     String? pendingMatch;
//     for (final String number in _pendingBatchNumbers) {
//       if (_sameHandoffBatch(number, expected)) {
//         pendingMatch = number;
//         break;
//       }
//     }
//     if (pendingMatch == null) {
//       if (_pendingBatchError == null && mounted && !_handoffBatchUnavailable) {
//         setState(() => _handoffBatchUnavailable = true);
//       }
//       return;
//     }
//
//     if (_selectedPendingBatchNo != pendingMatch) {
//       setState(() => _selectedPendingBatchNo = pendingMatch);
//     }
//     _resolveSelectedPendingBatch(showError: false);
//   }
//
//   void _reloadHandoffBatches() {
//     final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
//     if (org == null) return;
//     setState(() {
//       _handoffBatchUnavailable = false;
//       _selectedBatchDetailsUnavailable = false;
//     });
//     _fetchPendingBatchNumbers();
//     context.read<ProdBatchDataBloc>().add(
//       ProdBatchWipDataGet(
//         userId: loggedUser.userId,
//         orgid: org.organizationId?.toString() ?? '',
//         jobOrderNo: context.read<VariableStateHandlerCubit<PendingJo>>()
//             .state?.jobOrderNo ?? '',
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
//     // Clear old Pending Batch results and invalidate in-flight requests.
//     ++_pendingBatchRequestId;
//     setState(() {
//       _pendingBatchNumbers = <String>[];
//       _selectedPendingBatchNo = null;
//       _pendingBatchError = null;
//       _isLoadingPendingBatches = false;
//       _selectedBatchDetailsUnavailable = false;
//     });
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
//     // Same API as OPM-C-36: source of the Select Batch dropdown.
//     _fetchPendingBatchNumbers();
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
//     setState(() {
//       _selectedPendingBatchNo = null;
//       _selectedBatchDetailsUnavailable = false;
//     });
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
//     setState(() {
//       _selectedPendingBatchNo = null;
//       _selectedBatchDetailsUnavailable = false;
//     });
//     _fetchPendingBatchNumbers();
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
//     if (_selectedPendingBatchNo?.isNotEmpty ?? false) {
//       return _selectedPendingBatchNo!;
//     }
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
//           listener: (context, state) {
//             _tryApplyInitialBatch(state);
//             if (state is ProdBatchDataSuccess &&
//                 _selectedPendingBatchNo != null) {
//               _resolveSelectedPendingBatch(showError: false);
//             }
//           },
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
//             setState(() {
//               _selectedPendingBatchNo = null;
//               _selectedBatchDetailsUnavailable = false;
//             });
//             _fetchPendingBatchNumbers();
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
//                                 child: CustomDropdownSearch<String>(
//                                   hintText: _isLoadingPendingBatches
//                                       ? 'Loading Batches...'
//                                       : 'Select Batch',
//                                   enabled: !_isLoadingPendingBatches &&
//                                       _pendingBatchNumbers.isNotEmpty,
//                                   value: _pendingBatchNumbers.contains(
//                                       _selectedPendingBatchNo)
//                                       ? _selectedPendingBatchNo
//                                       : null,
//                                   items: _pendingBatchNumbers,
//                                   onChanged: _onSelectPendingBatchNo,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           if (_pendingBatchError != null ||
//                               _selectedBatchDetailsUnavailable)
//                             Padding(
//                               padding: const EdgeInsets.only(top: 6),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       _pendingBatchError ??
//                                           'This Pending Batch is not available in the '
//                                               'production-details API. Save/Complete is '
//                                               'disabled until its Batch ID and Item ID load.',
//                                       style: const TextStyle(
//                                         color: Colors.deepOrange,
//                                         fontSize: 12,
//                                       ),
//                                     ),
//                                   ),
//                                   TextButton(
//                                     onPressed: _reloadHandoffBatches,
//                                     child: const Text('Reload'),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           if (_hasHandoffBatch &&
//                               !_handoffBatchApplied &&
//                               _handoffBatchUnavailable &&
//                               !_handoffCancelledByUser &&
//                               _pendingBatchError == null &&
//                               !_selectedBatchDetailsUnavailable)
//                             Padding(
//                               padding: const EdgeInsets.only(top: 6, bottom: 10),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       'Batch ${widget.initialBatchNo} is not available '
//                                           'in the Pending Batch API yet.',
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
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/user_qr_save_no_lot_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';

// All OPM-C-49 endpoints (including MATERIAL) use the active AppConfig.
// If the DI container is unavailable, follow the existing RFL fallback.

String _opmC49BaseUrl() {
  try {
    return getService<AppConfig>().baseUrl.replaceFirst(RegExp(r'/+$'), '');
  } catch (_) {
    return AppConfigImplRfl.instance.baseUrl
        .replaceFirst(RegExp(r'/+$'), '');
  }
}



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

// Product changes use the same pending-action contract as OPM-C-36.
// These draft rows are NOT production rows until the Batch Update API confirms Save.
class _Opm49OrgProductItem {
  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String uom;

  const _Opm49OrgProductItem({
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemName,
    required this.uom,
  });

  String get label => [itemCode, itemName]
      .where((part) => part.trim().isNotEmpty).join(' - ');
}

class _Opm49AddedProduct {
  final _Opm49OrgProductItem item;
  final num planQty;
  final double costAlloc;

  const _Opm49AddedProduct({
    required this.item,
    required this.planQty,
    required this.costAlloc,
  });
}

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
  static String get _shiftApiUrl =>
      '${_opmC49BaseUrl()}/ords/rpro/batch/batchShift';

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

  // Display-only metadata for product selection cards. The PRODUCTION endpoint
  // provides quantities but not stock, UOM, or cost allocation. Read these
  // from the existing MATERIAL endpoint without affecting selection or saving.
  Map<String, Map<String, dynamic>> _batchProductMaterialDetails =
  <String, Map<String, dynamic>>{};
  int _batchProductMaterialRequestId = 0;

  // Only the selected batch's INGREDIENT rows (line_type = -1).
  // Null means the MATERIAL response has not been loaded yet. Keeping the
  // cache separate from product metadata avoids repeat GETs on card taps.
  List<Map<String, dynamic>>? _batchIngredientsCache;


  // OPM-C-36 compatible Product Add / Edit staging. Save Product Changes
  // is separate from Save Production and uses POST batch_update.
  final List<Map<String, dynamic>> _pendingBatchProductActions = [];
  final Map<int, _Opm49AddedProduct> _pendingAddedBatchProducts = {};
  final Map<int, Map<String, num>> _pendingEditedBatchProducts = {};
  List<_Opm49OrgProductItem> _organizationProductItems = [];
  int? _organizationProductItemsOrgId;
  bool _loadingOrganizationProductItems = false;
  bool _savingBatchProductChanges = false;
  String? _organizationProductItemsError;
  int? _materialBatchStatus;
  bool _preserveProductionFormOnProductRefresh = false;

  bool get _hasPendingBatchProductChanges =>
      _pendingBatchProductActions.isNotEmpty;

  bool get _canModifyBatchProducts =>
      !_isSavingProduction && !_savingBatchProductChanges;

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
      'uncertainProductionProductKey': _uncertainProductionProductKey,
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
          _uncertainProductionProductKey =
              decoded['uncertainProductionProductKey']?.toString();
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
    // Restore ONLY the previously selected product, never the first product.
    // If the user had not selected one, leave the product list unselected.
    final wantedItemId = _draftInt('inventoryItemId');
    final wantedDetailId = _draftInt('materialDetailId');
    _Opm49BatchProduct? restored;
    for (final product in _batchProducts) {
      if (wantedItemId != null && product.inventoryItemId == wantedItemId &&
          (wantedDetailId == null ||
              product.materialDetailId == wantedDetailId)) {
        restored = product;
        break;
      }
    }
    if (restored == null) {
      _finishRestoringDraft();
      return;
    }
    _onSelectProduct(restored);
    _draftRestoreStep = 'subinventory';
    _applyingRestoredControllerValues = true;
    try {
      goodQtyTextController.text = _draftString('goodQty');
      badQtyTextController.text = _draftString('badQty');
      hrTextController.text = _draftString('hr');
      _recalculateTotal();
    } finally {
      _applyingRestoredControllerValues = false;
    }
    _shiftNameToRestore = _draftString('shiftName');
    _tryRestoreShift(context.read<ShiftDataBloc>().state);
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

  // User chooses ONE real product in the selected batch. Production Save
  // submits exactly ONE UserQrSaveWithTrnNoLot event for that product.
  _Opm49BatchProduct? _selectedBatchProduct;
  bool _isSavingProduction = false;
  // The modal is a separate route, so this also updates its PopScope on Save.
  final ValueNotifier<bool> _productionSheetSaving = ValueNotifier<bool>(false);
  final GlobalKey<ScaffoldMessengerState> _productionSheetMessageKey =
  GlobalKey<ScaffoldMessengerState>();
  // A timeout can mean the server saved the single item without responding.
  String? _uncertainProductionProductKey;

  String _singleProductionKey(_Opm49BatchProduct product) {
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    return '$orgId::${_normalizeHandoffBatch(_selectedPendingBatchNo)}::'
        '${product.materialDetailId ?? 0}::${product.inventoryItemId ?? 0}';
  }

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
      final baseUrl = _opmC49BaseUrl();
      final uri = Uri.parse('$baseUrl/ords/rpro/batch/batch_update').replace(
        queryParameters: <String, String>{
          'p_organization_id': orgId.toString(),
          'p_batch_no': '',
          'ptype': 'PRODUCTION_BATCH',//'PENDING_BATCH',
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
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product changes before reloading or changing Batch.');
      return;
    }
    if (_savingBatchProductChanges || _isSavingProduction) return;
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
    // Some PRODUCTION responses omit BATCH_NO on each product line.
    // The request itself is already scoped by p_batch_no and organization ID.
    // Still reject any *explicitly different* batch number in the response.
    final returnedNo = _cleanBatchNumber(row.batchNo, itemCode: row.itemCode);
    return returnedNo.isEmpty ||
        _normalizeHandoffBatch(returnedNo) == _normalizeHandoffBatch(batchNumber);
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

  // The app's ProdBatchDataResponse model reads only "prod_batch_data".
  // The PRODUCTION endpoint can return product rows inside a different list
  // wrapper or with alternate key casing. Normalize into the existing
  // UserBatch model without changing shared model/Bloc files.
  String _productionKey(String key) =>
      key.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();

  dynamic _productionField(Map<String, dynamic> row, List<String> names) {
    final normalized = <String, dynamic>{};
    for (final entry in row.entries) {
      normalized[_productionKey(entry.key)] = entry.value;
    }
    for (final name in names) {
      final value = normalized[_productionKey(name)];
      if (value != null && value.toString().trim().isNotEmpty &&
          value.toString().toLowerCase() != 'null') {
        return value;
      }
    }
    return null;
  }

  int? _productionInt(Map<String, dynamic> row, List<String> keys) {
    final value = _productionField(row, keys);
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  num? _productionNumber(Map<String, dynamic> row, List<String> keys) {
    final value = _productionField(row, keys);
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  String? _productionString(Map<String, dynamic> row, List<String> keys) {
    return _productionField(row, keys)?.toString();
  }

  List<UserBatch> _parseProductionProductRows(
      dynamic decoded,
      String requestedBatchNo,
      ) {
    final found = <UserBatch>[];
    final unique = <String>{};

    // Parent metadata (batch_id, BATCH_NO etc.) is inherited by nested rows.
    void visit(dynamic node, Map<String, dynamic> parent, int depth) {
      if (depth > 10) return;
      if (node is List) {
        for (final item in node) {
          visit(item, parent, depth + 1);
        }
        return;
      }
      if (node is! Map) return;

      final map = Map<String, dynamic>.from(node);
      final current = Map<String, dynamic>.from(parent);
      for (final entry in map.entries) {
        if (entry.value is! Map && entry.value is! List) {
          current[entry.key] = entry.value;
        }
      }

      final int? batchId = _productionInt(current,
          const ['batch_id', 'batchId', 'batch_header_id']);
      final int? itemId = _productionInt(current,
          const ['inventory_item_id', 'inventoryItemId', 'item_id']);
      final lineType = _productionString(current,
          const ['line_type', 'lineType']);
      final isProduct = lineType == null || lineType == '1' ||
          lineType.toUpperCase() == 'PRODUCT';

      if (batchId != null && batchId > 0 &&
          itemId != null && itemId > 0 && isProduct) {
        final originalBatchNo = _productionString(current,
            const ['BATCH_NO', 'batchNo', 'batch_number', 'batchNumber']);
        // Use the known URL-scoped batch number only when the row omits it.
        // Explicitly different batch numbers are rejected by the caller.
        final rowMap = <String, dynamic>{
          'ORGANIZATION_CODE': _productionString(current,
              const ['ORGANIZATION_CODE', 'org_code', 'organizationCode']),
          'ORGANIZATION_NAME': _productionString(current,
              const ['ORGANIZATION_NAME', 'organizationName']),
          'batch_id': batchId,
          'inventory_item_id': itemId,
          'material_detail_id': _productionInt(current,
              const ['material_detail_id', 'materialDetailId']),
          'BATCH_NO': originalBatchNo?.trim().isNotEmpty == true
              ? originalBatchNo : requestedBatchNo,
          'ITEM_CODE': _productionString(current,
              const ['ITEM_CODE', 'itemCode', 'item_number', 'segment1']),
          'ITEM_NAME': _productionString(current,
              const ['ITEM_NAME', 'itemName', 'item_description', 'description']),
          'ORIGINAL_QTY': _productionNumber(current,
              const ['ORIGINAL_QTY', 'originalQty', 'plan_qty']),
          'TOTAL_QTY': _productionNumber(current,
              const ['TOTAL_QTY', 'totalQty', 'actual_qty']),
          'TOTAL_PQTY': _productionNumber(current,
              const ['TOTAL_PQTY', 'totalPQty', 'plan_qty', 'planned_qty']),
          'JOB_ORDER_NO': _productionString(current,
              const ['JOB_ORDER_NO', 'jobOrderNo']),
          'BATCH_STATUS': _productionString(current,
              const ['BATCH_STATUS', 'batchStatus']),
          'FLAG_STATUS': _productionInt(current,
              const ['FLAG_STATUS', 'flagStatus']),
          'SHIFT_NAME': _productionString(current,
              const ['SHIFT_NAME', 'shiftName']),
          'SHIFT_MAN_POWER': _productionInt(current,
              const ['SHIFT_MAN_POWER', 'shiftManPower']),
          'LOTNO': _productionString(current,
              const ['LOTNO', 'lot_no', 'lotNo']),
          'MACHINE_NAME': _productionString(current,
              const ['MACHINE_NAME', 'machineName']),
        };
        final identity = '$batchId::$itemId::'
            '${rowMap['material_detail_id'] ?? 'none'}';
        if (unique.add(identity)) {
          found.add(UserBatch.fromMap(rowMap));
        }
      }

      for (final value in map.values) {
        if (value is Map || value is List) {
          visit(value, current, depth + 1);
        }
      }
    }

    visit(decoded, <String, dynamic>{}, 0);
    return found;
  }

  // Fallback only when PRODUCTION returns an empty/invalid/unusable response.
  // MATERIAL v2 carries the verified batch_id and each PRODUCT's item ID,
  // planned quantity and actual quantity. Never build a made-up batch ID.
  Future<List<UserBatch>> _fetchProductRowsFromMaterialFallback({
    required int organizationId,
    required String batchNo,
    required String organizationCode,
  }) async {
    final uri = Uri.parse(
      '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
    ).replace(queryParameters: <String, String>{
      'p_organization_id': organizationId.toString(),
      'p_batch_no': _cleanBatchNumber(batchNo),
      'ptype': 'MATERIAL',
    });

    log('OPM49 fallback MATERIAL GET: $uri');
    final response = await http.get(
      uri,
      headers: const <String, String>{'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('MATERIAL API HTTP ${response.statusCode}');
    }
    if (response.body.trim().isEmpty) {
      throw const FormatException('MATERIAL API returned an empty response');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('MATERIAL API returned invalid JSON');
    }
    if (decoded is! Map) {
      throw const FormatException('MATERIAL response is not a JSON object');
    }
    final body = Map<String, dynamic>.from(decoded);
    final statusCode = int.tryParse(body['status_code']?.toString() ?? '');
    final returnStatus = (body['return_status']?.toString() ?? '')
        .trim().toUpperCase();
    if ((statusCode != null && statusCode != 200) ||
        (returnStatus.isNotEmpty && returnStatus != 'S')) {
      throw Exception(body['message']?.toString() ?? 'MATERIAL API failed');
    }

    // Validate the *actual* returned batch/org before allowing a selection.
    final fetchedOrgId = int.tryParse(body['organization_id']?.toString() ?? '');
    final fetchedBatchNo = body['batch_no']?.toString() ?? '';
    final fetchedBatchId = int.tryParse(body['batch_id']?.toString() ?? '');
    final fetchedOrgCode = body['organization_code']?.toString().trim() ?? '';
    if (fetchedOrgId != organizationId ||
        _normalizeHandoffBatch(fetchedBatchNo) !=
            _normalizeHandoffBatch(batchNo) ||
        fetchedBatchId == null || fetchedBatchId <= 0 ||
        (organizationCode.isNotEmpty && fetchedOrgCode.isNotEmpty &&
            organizationCode.toUpperCase() != fetchedOrgCode.toUpperCase())) {
      throw const FormatException('MATERIAL API returned a different or incomplete batch');
    }
    final rawMaterials = body['materials'];
    if (rawMaterials is! List) {
      throw const FormatException('MATERIAL API has no materials array');
    }

    final products = <UserBatch>[];
    final seen = <String>{};
    for (final raw in rawMaterials) {
      if (raw is! Map) continue;
      final row = Map<String, dynamic>.from(raw);
      if (_productionString(row, const ['line_type', 'lineType']) != '1') {
        continue; // Ignore INGREDIENT and BYPRODUCT lines.
      }
      final inventoryItemId = _productionInt(
          row, const ['inventory_item_id', 'inventoryItemId']);
      final materialDetailId = _productionInt(
          row, const ['material_detail_id', 'materialDetailId']);
      final planQty = _productionNumber(
          row, const ['WIP_PLAN_QTY', 'plan_qty', 'ORIGINAL_QTY']);
      final originalQty = _productionNumber(
          row, const ['ORIGINAL_QTY', 'plan_qty', 'WIP_PLAN_QTY']);
      final actualQty = _productionNumber(row, const ['actual_qty']) ?? 0;
      if (inventoryItemId == null || inventoryItemId <= 0 ||
          materialDetailId == null || materialDetailId <= 0 ||
          planQty == null || originalQty == null) {
        continue; // Do not enable Save with incomplete API identifiers.
      }
      final remainingQty = planQty - actualQty;
      if (remainingQty <= 0) continue; // Same rule as PRODUCTION's pending-qty filter.
      if (!seen.add('$materialDetailId::$inventoryItemId')) continue;

      products.add(UserBatch.fromMap(<String, dynamic>{
        'batch_id': fetchedBatchId,
        'BATCH_NO': fetchedBatchNo,
        'ORGANIZATION_CODE': fetchedOrgCode,
        'inventory_item_id': inventoryItemId,
        'material_detail_id': materialDetailId,
        'ITEM_CODE': _productionString(row, const ['item_code', 'ITEM_CODE']),
        'ITEM_NAME': _productionString(
            row, const ['item_description', 'item_name', 'ITEM_NAME']),
        'ORIGINAL_QTY': originalQty,
        'TOTAL_QTY': actualQty,
        'TOTAL_PQTY': remainingQty,
        'BATCH_STATUS': body['batch_status']?.toString(),
      }));
    }
    if (products.isEmpty) {
      throw const FormatException(
          'MATERIAL API has no products with remaining production quantity');
    }
    return products;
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
      // Use AppConfig so Production details follow the selected environment.
      final Uri uri = Uri.parse(
        '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
      ).replace(queryParameters: <String, String>{
        'p_batch_no': _cleanBatchNumber(batchNo),
        'p_organization_id': orgId.toString(),
        'ptype': 'PRODUCTION',
        'p_job_order_no': 'null',
        'userid': loggedUser.userId.toString(),
      });

      log('OPM-C-49 PRODUCTION BATCH GET: $uri');
      List<UserBatch> allRows;
      try {
        final http.Response response = await http.get(
          uri,
          headers: const <String, String>{'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 30));
        log('OPM-C-49 PRODUCTION BATCH HTTP: ${response.statusCode}');
        // Avoid logging an entire response with private production data.
        log('OPM-C-49 PRODUCTION BODY LENGTH: ${response.body.length}');

        // Do not bypass an explicit authorization failure via MATERIAL.
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw Exception('PRODUCTION API HTTP ${response.statusCode}: access denied');
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception('PRODUCTION API HTTP ${response.statusCode}');
        }
        if (response.body.trim().isEmpty) {
          throw const FormatException('PRODUCTION API returned an empty response');
        }

        final dynamic decoded;
        try {
          decoded = jsonDecode(response.body);
        } on FormatException {
          throw const FormatException('PRODUCTION API returned invalid JSON');
        }
        if (decoded is! Map && decoded is! List) {
          throw const FormatException('Unexpected PRODUCTION API response');
        }
        if (decoded is Map) {
          final payload = Map<String, dynamic>.from(decoded);
          final status = _productionInt(payload, const ['status_code', 'statusCode']);
          final returnStatus = _productionString(payload,
              const ['return_status', 'returnStatus'])?.toUpperCase();
          if ((status != null && status != 200) || returnStatus == 'E') {
            throw Exception(_productionString(payload,
                const ['message', 'errmsg', 'error']) ??
                'Production Batch API returned an error');
          }
        }
        allRows = _parseProductionProductRows(
            decoded, _cleanBatchNumber(batchNo));
        if (allRows.isEmpty) {
          throw const FormatException('PRODUCTION API returned no product rows');
        }
      } catch (productionError) {
        // An empty JSON body (the reported "Unexpected end of input") is
        // handled here. The MATERIAL endpoint can return genuine product rows
        // for this same batch even when PRODUCTION has no valid JSON.
        if (productionError.toString().contains('HTTP 401') ||
            productionError.toString().contains('HTTP 403')) {
          rethrow;
        }
        log('OPM49 PRODUCTION unavailable: $productionError. '
            'Trying MATERIAL product fallback.');
        try {
          allRows = await _fetchProductRowsFromMaterialFallback(
            organizationId: orgId,
            batchNo: batchNo,
            organizationCode: org?.organizationCode ?? '',
          );
          log('OPM49 MATERIAL fallback loaded ${allRows.length} products');
        } catch (materialError) {
          throw Exception('PRODUCTION API: $productionError; '
              'MATERIAL fallback: $materialError');
        }
      }
      log('OPM49 PRODUCTION product rows parsed: ${allRows.length}');
      final List<UserBatch> matchedRows = allRows
          .where((row) => _isRowForSelectedBatch(
          row, batchNo, org?.organizationCode ?? ''))
          .toList(growable: false);
      log('OPM49 PRODUCTION rows matching Batch $batchNo: '
          '${matchedRows.length}');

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
          'No usable product details for Batch $batchNo (Org $orgId). '
              'API parsed ${allRows.length} row(s), matched '
              '${matchedRows.length}. Check the PRODUCTION response fields '
              'batch_id, inventory_item_id and BATCH_NO in the debug log.';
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
    _productionSheetSaving.dispose();
    _pendingBatchRequestId++; // Ignore a delayed response when disposed.
    _pendingProductRequestId++;
    super.dispose();
  }

  bool _customValidator() {
    if (_isSavingProduction || _savingBatchProductChanges) return false;
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard pending Product changes before Save Production.');
      return false;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final batch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
    final product = _selectedBatchProduct;
    if (org == null) {
      _showMessage('Please Select Org');
      return false;
    }
    if (batch == null || (_selectedPendingBatchNo ?? '').trim().isEmpty) {
      _showMessage('Please Select Batch');
      return false;
    }
    if (product == null) {
      _showMessage('Please select one Batch Product first.');
      return false;
    }
    if (_isLoadingPendingProductDetails || !_batchProducts.any((p) =>
        identical(p, product))) {
      _showMessage('Selected product is no longer available. Select a product again.');
      return false;
    }
    if (product.inventoryItemId == null || product.inventoryItemId! <= 0 ||
        product.row.batchId == null || product.row.batchId! <= 0) {
      _showMessage('Invalid identifiers for ${product.label}.');
      return false;
    }
    if (_productionDetailsFormKey.currentState?.validate() != true) {
      _showMessage('Please check the quantity fields.');
      return false;
    }
    _recalculateTotal();
    final good = num.tryParse(goodQtyTextController.text.trim());
    final bad = num.tryParse(badQtyTextController.text.trim());
    final total = num.tryParse(quantityTextController.text.trim());
    if (good == null || good <= 0 || bad == null || bad < 0 ||
        total == null || total <= 0) {
      _showMessage('Good/Bad quantities are invalid.');
      return false;
    }
    final remaining = product.suggestedGoodQty;
    if (remaining <= 0 || total > remaining + 0.0000001) {
      _showMessage('Quantity $total exceeds pending quantity $remaining '
          'for ${product.label}.');
      return false;
    }
    if (context.read<SubInvListBloc>().state.selectedValue == null) {
      _showMessage('Please Select Sub Inventory');
      return false;
    }
    final locator = context.read<LocatorListBloc>().state.selectedValue;
    if (locator == null || locator.secondaryLocator == null ||
        (locator.subinventoryCode ?? '').trim().isEmpty ||
        (locator.fullLocator ?? '').trim().isEmpty) {
      _showMessage('Please Select Locator');
      return false;
    }
    return true;
  }

  // Exactly one product and one POST event. No product list loop.
  Future<void> _userQrSaveSelectedProduct({BuildContext? sheetContext}) async {
    if (_isSavingProduction || _savingBatchProductChanges ||
        !_customValidator()) return;
    final product = _selectedBatchProduct!;
    final productKey = _singleProductionKey(product);
    if (_uncertainProductionProductKey == productKey) {
      final verifiedNotSaved = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Verify Previous Submission'),
          content: Text('The previous request for ${product.label} did not '
              'return a confirmed result. Check Production & QR History '
              'to ensure it was NOT saved before retrying.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Verified, Retry'),
            ),
          ],
        ),
      );
      if (!mounted || verifiedNotSaved != true) return;
      _uncertainProductionProductKey = null;
      _persistProductionDraft();
    }

    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state!;
    final selectedMachine =
        context.read<VariableStateHandlerCubit<UserMachine>>().state;
    final selectedShift =
        context.read<VariableStateHandlerCubit<ShiftData>>().state;
    final selectedLocator = context.read<LocatorListBloc>().state.selectedValue!;
    final saveBloc = context.read<UserQrSaveBloc>();
    final savedBatchNo = _selectedPendingBatchNo!;
    final goodQty = goodQtyTextController.text.trim();
    final badQty = badQtyTextController.text.trim();
    final totalQty = quantityTextController.text.trim();
    final hr = num.tryParse(hrTextController.text.trim()) ?? 0;
    final shiftName = selectedShift?.shiftName ?? product.shiftName;
    final clockTime = _deviceClockTime();
    setState(() => _isSavingProduction = true);
    _productionSheetSaving.value = true;
    bool productionConfirmed = false;
    try {
      // Listen before dispatching so fast Bloc responses cannot be missed.
      final resultFuture = saveBloc.stream.firstWhere((state) =>
      state is UserQrSaveSuccess || state is UserQrSaveError)
          .timeout(const Duration(seconds: 75));
      saveBloc.add(UserQrSaveWithTrnNoLot(
        userid: loggedUser.userId,
        itemid: product.inventoryItemId.toString(),
        machine: selectedMachine?.machineName ?? '',
        batchid: product.row.batchId.toString(),
        orgid: selectedOrg.organizationId.toString(),
        goodQty: goodQty,
        badQty: badQty,
        qty: totalQty,
        shiftnm: shiftName,
        shiftFromTime: clockTime,
        subInvCode: selectedLocator.subinventoryCode!,
        locId: selectedLocator.secondaryLocator!,
        locator: selectedLocator.fullLocator!,
        hr: hr,
      ));
      final result = await resultFuture;
      if (!mounted) return;
      if (result is UserQrSaveError) {
        _showMessage('Production save failed for ${product.label}: '
            '${result.error}');
        return;
      }
      // Only a confirmed success can clear draft and reset the form.
      productionConfirmed = true;
      _uncertainProductionProductKey = null;
      _clearProductionDraftAfterSuccess();
      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.successSnackber(
          message: 'Successfully saved ${product.label}.',
        ),
      );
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
      _fetchPendingBatchNumbers(force: true);
      context.read<UserBasicDataBloc>().add(UserBasicDataGet2(
        userId: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? '',
        orgCode: selectedOrg.organizationCode ?? '',
      ));
      context.read<UserQrPrintBloc>().add(GetUserQrPrintData(
        userid: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? '',
        type: 'NO_LOT',
      ));
      // The server has confirmed Save; now allow the sheet to pop normally.
      _productionSheetSaving.value = false;
      // Close only the actual entry sheet before opening Batch Complete.
      if (sheetContext != null && sheetContext.mounted &&
          (ModalRoute.of(sheetContext)?.isCurrent ?? false)) {
        Navigator.of(sheetContext).pop();
      }
      _openBatchCompleteAfterSave(savedBatchNo);
    } catch (error) {
      if (!productionConfirmed) {
        // Unknown/timeout outcome: do not resend without checking history.
        _uncertainProductionProductKey = productKey;
        _persistProductionDraft();
        if (mounted) _showMessage('Production result not confirmed for '
            '${product.label}: $error. Check Production & QR History before retrying.');
      } else {
        // The server already confirmed this product. Do NOT mark it uncertain
        // because a subsequent UI refresh/navigation failed.
        debugPrint('OPM49 post-success UI refresh error: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingProduction = false);
        _productionSheetSaving.value = false;
      }
    }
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

    // The PRODUCTION API may return a compound batch label, for example:
    //   BATCH_NO: "13610260427: 5 - 755"
    // while PENDING/PRODUCTION_BATCH and p_batch_no use the actual batch: 755.
    // Extract the trailing numeric batch only for this unambiguous
    // "job order: step - batch" format (not for arbitrary hyphenated batches).
    final productionLabel = RegExp(
      r'^\d+\s*:\s*\d+\s*[-–—]\s*(\d+)$',
    ).firstMatch(value);
    if (productionLabel != null) {
      return productionLabel.group(1)!;
    }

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

  // Prefer product rows from PRODUCTION. If that endpoint is empty/invalid,
  // verified MATERIAL rows can also populate the selected batch's products.
  // A separate MATERIAL request still enriches read-only card fields.
  void _clearBatchProducts() {
    ++_batchProductMaterialRequestId; // Ignore metadata from a previous batch.
    // No staged edits are carried from a previous batch into a new batch.
    _clearStagedBatchProductActions();
    _batchProductSearchController.clear();
    if (!mounted) return;
    setState(() {
      _batchProductQuery = '';
      _batchProducts = <_Opm49BatchProduct>[];
      _batchProductsError = null;
      _batchProductMaterialDetails = <String, Map<String, dynamic>>{};
      _batchIngredientsCache = null;
      _materialBatchStatus = null;
      _selectedBatchProduct = null;
    });
  }

  void _loadBatchProducts(UserBatch batch) {
    if (!mounted) return;
    final previousItemId = _selectedBatchProduct?.inventoryItemId;
    final preserve = _preserveProductionFormOnProductRefresh;
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedNo = _selectedPendingBatchNo ?? _cleanBatchNumber(batch.batchNo);
    final rows = _resolvedPendingProductRows.where((row) =>
        _isRowForSelectedBatch(row, selectedNo,
            selectedOrg?.organizationCode ?? '')).map((row) =>
        _Opm49BatchProduct(row)).toList(growable: false);
    ++_batchProductMaterialRequestId;
    setState(() {
      _batchProducts = rows;
      _batchProductsError = rows.isEmpty
          ? 'No product rows found for the selected batch.'
          : null;
      _batchProductMaterialDetails = <String, Map<String, dynamic>>{};
      _batchIngredientsCache = null;
      _materialBatchStatus = null;
      _selectedBatchProduct = preserve && previousItemId != null
          ? (rows.where((item) => item.inventoryItemId == previousItemId).isNotEmpty
          ? rows.firstWhere((item) => item.inventoryItemId == previousItemId)
          : null)
          : null;
    });
    // Do not select the first row automatically: user must tap a product.
    // If a Product Edit refresh removes the selected item, clear stale fields.
    if (preserve && previousItemId != null && _selectedBatchProduct == null) {
      goodQtyTextController.clear();
      badQtyTextController.clear();
      quantityTextController.clear();
      hrTextController.clear();
      context.read<VariableStateHandlerCubit<ShiftData>>().reset();
      context.read<SubInvListBloc>().add(SubInvListDeselect());
      context.read<LocatorListBloc>().add(LocatorListDeselect());
    }
    if (rows.isNotEmpty && selectedOrg?.organizationId != null &&
        selectedNo.trim().isNotEmpty) {
      _loadBatchProductMaterialDetails(
        organizationId: selectedOrg!.organizationId!,
        batchNo: selectedNo,
      );
    }
  }

  // Extra GET is read-only. It is never used to determine which product is
  // selected or what quantities/IDs are submitted to Save Production.
  Future<void> _loadBatchProductMaterialDetails({
    required int organizationId,
    required String batchNo,
  }) async {
    final requestId = ++_batchProductMaterialRequestId;
    try {
      final uri = Uri.parse(
        '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
      ).replace(queryParameters: <String, String>{
        'p_organization_id': organizationId.toString(),
        'p_batch_no': batchNo,
        'ptype': 'MATERIAL',
      });
      final response = await http.get(
        uri,
        headers: const <String, String>{'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Batch material details HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['materials'] is! List ||
          (decoded['status_code'] != null &&
              decoded['status_code'].toString() != '200') ||
          (decoded['return_status'] != null &&
              decoded['return_status'].toString().toUpperCase() != 'S')) {
        throw const FormatException('Invalid batch material details response');
      }
      // MATERIAL v2 includes plan_qty, WIP_PLAN_QTY, ORIGINAL_QTY,
      // actual_qty, current_stock and cost_alloc. Retain the entire product
      // row so the card can use the new keys without changing UserBatch.
      final returnedOrg = int.tryParse(decoded['organization_id']?.toString() ?? '');
      final returnedBatch = decoded['batch_no']?.toString() ?? '';
      if ((returnedOrg != null && returnedOrg != organizationId) ||
          (returnedBatch.trim().isNotEmpty &&
              _normalizeHandoffBatch(returnedBatch) !=
                  _normalizeHandoffBatch(batchNo))) {
        throw const FormatException('MATERIAL API returned a different batch.');
      }
      final details = <String, Map<String, dynamic>>{};
      final ingredientRows = <Map<String, dynamic>>[];
      for (final raw in decoded['materials'] as List) {
        if (raw is! Map) continue;
        final row = Map<String, dynamic>.from(raw);
        final lineType = (row['line_type'] ?? row['LINE_TYPE'])
            ?.toString().trim().toUpperCase();
        if (lineType == '-1' || lineType == 'INGREDIENT') {
          ingredientRows.add(row);
          continue;
        }
        if (lineType != '1' && lineType != 'PRODUCT') continue;
        final materialId = int.tryParse(
          (row['material_detail_id'] ?? row['MATERIAL_DETAIL_ID'])?.toString() ?? '',
        );
        final inventoryId = int.tryParse(
          (row['inventory_item_id'] ?? row['INVENTORY_ITEM_ID'])?.toString() ?? '',
        );
        if (materialId != null && materialId > 0) {
          details['m:$materialId'] = row;
        }
        if (inventoryId != null && inventoryId > 0) {
          details.putIfAbsent('i:$inventoryId', () => row);
        }
      }
      if (!mounted || requestId != _batchProductMaterialRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != organizationId ||
          _normalizeHandoffBatch(_selectedPendingBatchNo) !=
              _normalizeHandoffBatch(batchNo)) {
        return;
      }
      setState(() {
        _batchProductMaterialDetails = details;
        _materialBatchStatus = int.tryParse(decoded['batch_status']?.toString() ?? '');
        _batchIngredientsCache = List<Map<String, dynamic>>.unmodifiable(
          ingredientRows,
        );
      });
    } catch (error) {
      // Missing optional presentation data must NOT interrupt production.
      debugPrint('OPM49 optional product card details unavailable: $error');
    }
  }

  // MATERIAL is scoped to an Organization + Batch, not to an individual
  // product. Therefore tapping ANY product shows that batch's ingredients.
  // This read-only GET does not change the internal product selection or Save.
  Future<List<Map<String, dynamic>>> _fetchBatchIngredientsForSheet({
    required int organizationId,
    required String batchNo,
  }) async {
    final existing = _batchIngredientsCache;
    final currentOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId;
    if (existing != null && currentOrg == organizationId &&
        _normalizeHandoffBatch(_selectedPendingBatchNo) ==
            _normalizeHandoffBatch(batchNo)) {
      return existing;
    }

    final uri = Uri.parse(
      '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
    ).replace(queryParameters: <String, String>{
      'p_organization_id': organizationId.toString(),
      'p_batch_no': _cleanBatchNumber(batchNo),
      'ptype': 'MATERIAL',
    });
    final response = await http.get(
      uri,
      headers: const <String, String>{'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Ingredients API HTTP ${response.statusCode}');
    }
    if (response.body.trim().isEmpty) {
      throw const FormatException('Ingredients API returned an empty response');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map || decoded['materials'] is! List) {
      throw const FormatException('Ingredients data is missing in MATERIAL API');
    }
    final statusCode = int.tryParse(decoded['status_code']?.toString() ?? '200');
    final returnStatus =
    (decoded['return_status']?.toString() ?? 'S').trim().toUpperCase();
    if (statusCode != 200 || returnStatus != 'S') {
      throw Exception(decoded['message']?.toString() ??
          'Ingredients API returned an unsuccessful response');
    }

    // Guard against a response that explicitly identifies a different batch.
    final responseOrg = int.tryParse(decoded['organization_id']?.toString() ?? '');
    final responseBatchNo = decoded['batch_no']?.toString();
    if ((responseOrg != null && responseOrg != organizationId) ||
        (responseBatchNo != null && responseBatchNo.trim().isNotEmpty &&
            _normalizeHandoffBatch(responseBatchNo) !=
                _normalizeHandoffBatch(batchNo))) {
      throw const FormatException('Ingredients API returned a different batch');
    }

    final ingredients = <Map<String, dynamic>>[];
    for (final raw in decoded['materials'] as List) {
      if (raw is! Map) continue;
      final row = Map<String, dynamic>.from(raw);
      final lineType = _productionString(
        row, const ['line_type', 'lineType'],
      )?.trim().toUpperCase();
      if (lineType == '-1' || lineType == 'INGREDIENT') {
        ingredients.add(row);
      }
    }

    if (mounted &&
        context.read<VariableStateHandlerCubit<UserOrg>>()
            .state?.organizationId == organizationId &&
        _normalizeHandoffBatch(_selectedPendingBatchNo) ==
            _normalizeHandoffBatch(batchNo)) {
      _batchIngredientsCache = List<Map<String, dynamic>>.unmodifiable(ingredients);
    }
    return ingredients;
  }

  Widget _buildBatchIngredientCard(Map<String, dynamic> row, int index) {
    final lineNo = _productionString(
      row, const ['line_no', 'line_num', 'line_number'],
    )?.trim();
    final itemCode = _productionString(
      row, const ['item_code', 'item_number', 'segment1'],
    )?.trim() ?? '';
    final description = _productionString(
      row, const ['item_description', 'item_name', 'description'],
    )?.trim() ?? '';
    final uom = _productionString(
      row, const ['uom', 'primary_uom', 'item_uom'],
    );
    final planQty = _productionNumber(
      row, const ['WIP_PLAN_QTY', 'plan_qty', 'ORIGINAL_QTY'],
    );
    final actualQty = _productionNumber(
      row, const ['actual_qty', 'TOTAL_QTY'],
    );
    final stock = _productionNumber(
      row, const ['current_stock', 'onhand_qty', 'on_hand_qty'],
    );
    final stockWarning = planQty != null && stock != null && stock < planQty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _uiBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F1FF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  'Line ${lineNo?.isNotEmpty == true ? lineNo : index + 1}',
                  style: const TextStyle(
                    color: _uiBlue, fontSize: 11, fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemCode.isEmpty ? (description.isEmpty ? 'Ingredient' : description)
                          : itemCode,
                      style: const TextStyle(
                        color: _uiNavy, fontSize: 13.5, fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (itemCode.isNotEmpty && description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(description,
                          style: const TextStyle(
                            color: _uiMuted, fontSize: 12, height: 1.35,
                          )),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _productSelectionMetric(
                  title: 'Plan Qty',
                  value: _displayProductQuantity(planQty, uom),
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _productSelectionMetric(
                  title: 'Actual Qty',
                  value: _displayProductQuantity(actualQty, uom),
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          _productSelectionMetric(
            title: 'Current Stock',
            value: _displayProductQuantity(stock, uom),
            icon: Icons.inventory_2_outlined,
            highlightStock: stockWarning,
          ),
        ],
      ),
    );
  }

  void _showBatchIngredients(_Opm49BatchProduct product) {
    final organizationId = context
        .read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    final batchNo = _selectedPendingBatchNo;
    if (organizationId == null || organizationId <= 0 ||
        batchNo == null || batchNo.trim().isEmpty) {
      _showMessage('Please select an Organization and Batch first.');
      return;
    }

    // Captured parameters ensure the sheet stays on the originally tapped
    // batch even if a later refresh changes the underlying screen data.
    Future<List<Map<String, dynamic>>> request = _fetchBatchIngredientsForSheet(
      organizationId: organizationId,
      batchNo: batchNo,
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => FractionallySizedBox(
          heightFactor: 0.80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 12, 14),
                child: Row(
                  children: [
                    const Icon(Icons.science_outlined, color: _uiBlue, size: 25),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Batch Ingredients',
                              style: TextStyle(color: _uiNavy,
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('Batch $batchNo · ${product.label}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: _uiMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: _uiBorder),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: request,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: Color(0xFFB32635), size: 34),
                              const SizedBox(height: 12),
                              Text('Could not load ingredients.\n${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: _uiMuted)),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () => setSheetState(() {
                                  request = _fetchBatchIngredientsForSheet(
                                    organizationId: organizationId,
                                    batchNo: batchNo,
                                  );
                                }),
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final ingredients = snapshot.data ?? const <Map<String, dynamic>>[];
                    if (ingredients.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('No ingredient lines found in this batch.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: _uiMuted)),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 13, 18, 8),
                          child: Row(
                            children: [
                              const Spacer(),
                              _smallTag('${ingredients.length} items'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            itemCount: ingredients.length,
                            itemBuilder: (context, index) =>
                                _buildBatchIngredientCard(ingredients[index], index),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic>? _materialDetailsFor(_Opm49BatchProduct item) {
    final materialId = item.materialDetailId;
    if (materialId != null && materialId > 0) {
      final match = _batchProductMaterialDetails['m:$materialId'];
      if (match != null) return match;
    }
    final itemId = item.inventoryItemId;
    return itemId == null ? null : _batchProductMaterialDetails['i:$itemId'];
  }

  dynamic _materialDetailField(Map<String, dynamic>? row, String key) =>
      row == null ? null : (row[key] ?? row[key.toUpperCase()]);

  num? _materialDetailNumber(Map<String, dynamic>? row, String key) {
    final raw = _materialDetailField(row, key);
    if (raw is num) return raw;
    return num.tryParse(raw?.toString() ?? '');
  }

  String _displayProductNumber(num? value, {int decimalPlaces = 2}) {
    if (value == null) return '—';
    final formatted = value.toStringAsFixed(decimalPlaces);
    // Keep whole-number quantities looking like the supplied reference.
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _displayProductQuantity(num? value, String? uom) {
    final quantity = _displayProductNumber(value);
    if (value == null) return quantity;
    final unit = (uom ?? '').trim();
    return unit.isEmpty ? quantity : '$quantity $unit';
  }


  // ============================================================
  // OPM-C-36 equivalent Product Edit + Add + Pending Save workflow
  // ============================================================
  void _clearStagedBatchProductActions() {
    _pendingBatchProductActions.clear();
    _pendingAddedBatchProducts.clear();
    _pendingEditedBatchProducts.clear();
  }

  bool _checkProductChangeAllowed() {
    if (!_canModifyBatchProducts) {
      _showMessage('Finish or verify ongoing Production submission first.');
      return false;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org?.organizationId == null || _selectedPendingBatchNo == null ||
        _selectedPendingBatchNo!.isEmpty) {
      _showMessage('Please select Organization and Batch first.');
      return false;
    }
    return true;
  }

  // OPM-C-36 obtains organization items from this ORDS endpoint using DELETE
  // as its configured retrieval method. Match that existing API contract.
  Future<bool> _fetchOrganizationProductItems({bool force = false}) async {
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    if (orgId == null || orgId <= 0) return false;
    if (!force && _organizationProductItemsOrgId == orgId &&
        _organizationProductItems.isNotEmpty) return true;
    if (_loadingOrganizationProductItems) return false;
    setState(() {
      _loadingOrganizationProductItems = true;
      _organizationProductItemsError = null;
    });
    try {
      final uri = Uri.parse(
        '${_opmC49BaseUrl()}/ords/rpro/invtran/OrgWiseStock',
      ).replace(queryParameters: {'orgId': '$orgId'});
      final response = await http.delete(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('OrgWiseStock HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      List<dynamic> raw = [];
      if (decoded is List) {
        raw = decoded;
      } else if (decoded is Map) {
        for (final key in const [
          'item_stock', 'itemStock', 'item_stock_list', 'stock_list',
          'ORG_WISE_STOCK', 'items', 'data', 'rows', 'result',
        ]) {
          final value = _productionField(Map<String, dynamic>.from(decoded), [key]);
          if (value is List) { raw = value; break; }
        }
        if (raw.isEmpty) {
          for (final value in decoded.values) {
            if (value is List) { raw = value; break; }
          }
        }
      }
      final items = <_Opm49OrgProductItem>[];
      final seen = <int>{};
      for (final entry in raw) {
        if (entry is! Map) continue;
        final row = Map<String, dynamic>.from(entry);
        final itemId = _productionInt(row, const [
          'inventory_item_id', 'inventoryItemId', 'itemId', 'ITEM_ID',
        ]);
        if (itemId == null || itemId <= 0 || !seen.add(itemId)) continue;
        items.add(_Opm49OrgProductItem(
          inventoryItemId: itemId,
          itemCode: _productionString(row, const [
            'itemCode', 'ITEM_CODE', 'segment1', 'item_number',
          ]) ?? '',
          itemName: _productionString(row, const [
            'itemName', 'ITEM_NAME', 'itemDescription', 'description',
          ]) ?? '',
          uom: _productionString(row, const [
            'uom', 'primary_uom_code', 'primaryUom', 'PRIMARY_UOM',
          ]) ?? '',
        ));
      }
      items.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
      if (!mounted || context.read<VariableStateHandlerCubit<UserOrg>>()
          .state?.organizationId != orgId) return false;
      setState(() {
        _organizationProductItems = items;
        _organizationProductItemsOrgId = orgId;
        _loadingOrganizationProductItems = false;
        _organizationProductItemsError = items.isEmpty
            ? 'No organization products were returned.' : null;
      });
      return items.isNotEmpty;
    } catch (error) {
      if (mounted && context.read<VariableStateHandlerCubit<UserOrg>>()
          .state?.organizationId == orgId) {
        setState(() {
          _loadingOrganizationProductItems = false;
          _organizationProductItemsError = error.toString();
        });
        _showMessage('Could not load product items: $error');
      }
      return false;
    }
  }

  Future<_Opm49OrgProductItem?> _chooseOrganizationProduct() async {
    if (!await _fetchOrganizationProductItems() || !mounted) return null;
    String query = '';
    return showModalBottomSheet<_Opm49OrgProductItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final term = query.trim().toLowerCase();
          final visible = _organizationProductItems.where((item) =>
          term.isEmpty || item.label.toLowerCase().contains(term) ||
              item.inventoryItemId.toString().contains(term)).toList();
          return SizedBox(
            height: MediaQuery.of(sheetContext).size.height * .7,
            child: Column(children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: Align(alignment: Alignment.centerLeft,
                    child: Text('Select Product', style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800))),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (text) => setSheetState(() => query = text),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search Item Code / Name / ID',
                    border: OutlineInputBorder(), isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: visible.isEmpty
                  ? const Center(child: Text('No matching products'))
                  : ListView.separated(
                itemCount: visible.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final item = visible[i];
                  return ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text(item.label),
                    subtitle: Text('ID: ${item.inventoryItemId}    UOM: ${item.uom}'),
                    onTap: () => Navigator.pop(sheetContext, item),
                  );
                },
              )),
            ]),
          );
        },
      ),
    );
  }

  void _disposeBatchEditControllersLater(List<TextEditingController> controllers) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 350), () {
        for (final controller in controllers) { controller.dispose(); }
      });
    });
  }

  Future<void> _editExistingBatchProduct(_Opm49BatchProduct product) async {
    if (!_checkProductChangeAllowed()) return;
    final details = _materialDetailsFor(product);
    final id = product.materialDetailId ??
        (details == null ? null : _productionInt(details,
            const ['material_detail_id', 'materialDetailId']));
    if (id == null || id <= 0 || details == null) {
      _showMessage('Product material details have not loaded. Try again.');
      return;
    }
    final originalQty = _materialDetailNumber(details, 'WIP_PLAN_QTY') ??
        _materialDetailNumber(details, 'plan_qty') ??
        _materialDetailNumber(details, 'ORIGINAL_QTY') ?? product.originalQty;
    final originalCost = _materialDetailNumber(details, 'cost_alloc');
    if (originalCost == null) {
      _showMessage('Cost Allocation is missing from the MATERIAL API.');
      return;
    }
    final edited = _pendingEditedBatchProducts[id];
    final qtyController = TextEditingController(
      text: _displayProductNumber(edited?['plan_qty'] ?? originalQty, decimalPlaces: 5),
    );
    final costController = TextEditingController(
      text: _displayProductNumber(edited?['cost_alloc'] ?? originalCost, decimalPlaces: 6),
    );
    String? error;
    final result = await showModalBottomSheet<Map<String, num>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18,
              MediaQuery.of(sheetContext).viewInsets.bottom + 18),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Edit Product', style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(product.label, style: const TextStyle(color: _uiMuted)),
              const SizedBox(height: 18),
              TextField(
                controller: qtyController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quantity', border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Cost Allocation', border: OutlineInputBorder(),
                ),
              ),
              if (error != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final qty = num.tryParse(qtyController.text.trim());
                  final allocation = double.tryParse(costController.text.trim());
                  String? validation;
                  if (qty == null || !qty.isFinite || qty < 0) {
                    validation = 'Plan Qty must be zero or greater.';
                  } else if (allocation == null || !allocation.isFinite ||
                      allocation < 0 || allocation > 1) {
                    validation = 'Cost Allocation must be between 0 and 1.';
                  }
                  if (validation != null) {
                    setSheetState(() => error = validation);
                  } else {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.pop(sheetContext, <String, num>{
                      'plan_qty': qty!, 'cost_alloc': allocation!,
                    });
                  }
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Update Product'),
              ),
            ],
          )),
        ),
      ),
    );
    _disposeBatchEditControllersLater([qtyController, costController]);
    if (result == null || !mounted) return;
    setState(() {
      _pendingBatchProductActions.removeWhere((a) =>
      (a['action'] == 'UPDATE_PRODUCT' || a['action'] == 'UPDATE_QTY' ||
          a['action'] == 'PRODUCT_CHANGE') &&
          ((a['material_detail_id'] == id) || (a['old_material_detail_id'] == id)));
      _pendingEditedBatchProducts[id] = result;
      _pendingBatchProductActions.add({
        'action': 'UPDATE_PRODUCT',
        'material_detail_id': id,
        'plan_qty': result['plan_qty'],
        'cost_alloc': result['cost_alloc'],
      });
    });
  }

  Future<void> _addOrEditBatchProduct({_Opm49AddedProduct? editing}) async {
    if (!_checkProductChangeAllowed()) return;
    if (_materialBatchStatus != null && _materialBatchStatus != 1) {
      _showMessage('ADD_PRODUCT is supported only for Pending batches (status 1).');
      return;
    }
    if (!await _fetchOrganizationProductItems() || !mounted) return;
    _Opm49OrgProductItem? selected = editing?.item;
    final qtyController = TextEditingController(
      text: editing == null ? '' : _displayProductNumber(editing.planQty, decimalPlaces: 5),
    );
    final costController = TextEditingController(
      text: editing == null ? '' : editing.costAlloc.toString(),
    );
    String? error;
    final newProduct = await showModalBottomSheet<_Opm49AddedProduct>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18,
              MediaQuery.of(sheetContext).viewInsets.bottom + 18),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(editing == null ? 'Add Product' : 'Edit Pending Product',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () async {
                  final result = await _chooseOrganizationProduct();
                  if (result != null && sheetContext.mounted) {
                    setSheetState(() { selected = result; error = null; });
                  }
                },
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(selected?.label ?? 'Select Product',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              if (selected != null) Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Item ID: ${selected!.inventoryItemId}  ·  UOM: ${selected!.uom}',
                    style: const TextStyle(color: _uiMuted, fontSize: 12)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Quantity', border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Cost Allocation', hintText: '0.3000',
                  border: OutlineInputBorder(),
                ),
              ),
              if (error != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final item = selected;
                  final qty = num.tryParse(qtyController.text.trim());
                  final allocation = double.tryParse(costController.text.trim());
                  String? validation;
                  if (item == null) {
                    validation = 'Please select a Product.';
                  } else if (_batchProducts.any((p) => p.inventoryItemId == item.inventoryItemId) ||
                      _batchProductMaterialDetails.values.any((row) =>
                      _productionInt(row, const ['inventory_item_id', 'inventoryItemId']) ==
                          item.inventoryItemId)) {
                    validation = 'Product exists in the batch. Edit existing product instead.';
                  } else if (_pendingAddedBatchProducts.containsKey(item.inventoryItemId) &&
                      item.inventoryItemId != editing?.item.inventoryItemId) {
                    validation = 'Product is already in Pending Products.';
                  } else if (qty == null || !qty.isFinite || qty <= 0) {
                    validation = 'Plan Qty must be greater than zero.';
                  } else if (item.uom.trim().isEmpty) {
                    validation = 'UOM is missing for selected Product.';
                  } else if (allocation == null || !allocation.isFinite ||
                      allocation < 0 || allocation > 1) {
                    validation = 'Cost Allocation must be between 0 and 1.';
                  }
                  if (validation != null) {
                    setSheetState(() => error = validation);
                  } else {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.pop(sheetContext, _Opm49AddedProduct(
                      item: item!, planQty: qty!, costAlloc: allocation!,
                    ));
                  }
                },
                icon: const Icon(Icons.add_circle_outline),
                label: Text(editing == null ? 'Add Product' : 'Update Product'),
              ),
            ],
          )),
        ),
      ),
    );
    _disposeBatchEditControllersLater([qtyController, costController]);
    if (newProduct == null || !mounted) return;
    setState(() {
      _pendingBatchProductActions.removeWhere((action) =>
      action['action'] == 'ADD_PRODUCT' &&
          (action['inventory_item_id'] == editing?.item.inventoryItemId ||
              action['inventory_item_id'] == newProduct.item.inventoryItemId));
      if (editing != null) {
        _pendingAddedBatchProducts.remove(editing.item.inventoryItemId);
      }
      _pendingAddedBatchProducts[newProduct.item.inventoryItemId] = newProduct;
      _pendingBatchProductActions.add({
        'action': 'ADD_PRODUCT',
        'inventory_item_id': newProduct.item.inventoryItemId,
        'plan_qty': newProduct.planQty,
        'uom': newProduct.item.uom.trim().toUpperCase(),
        'cost_alloc': newProduct.costAlloc,
      });
    });
  }

  void _removePendingBatchProduct(int itemId) {
    if (!_canModifyBatchProducts) return;
    setState(() {
      _pendingAddedBatchProducts.remove(itemId);
      _pendingBatchProductActions.removeWhere((action) =>
      action['action'] == 'ADD_PRODUCT' && action['inventory_item_id'] == itemId);
    });
  }

  Widget _buildPendingBatchProductCard(_Opm49AddedProduct item) {
    return Card(
      color: const Color(0xFFFFF7EB),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          const Icon(Icons.add_circle_outline, color: Color(0xFFC0761A)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.item.label, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('Plan Qty: ${_displayProductQuantity(item.planQty, item.item.uom)}'),
              Text('Cost Allocation: ${item.costAlloc.toStringAsFixed(4)}'),
              const Text('Pending Save', style: TextStyle(
                  color: Color(0xFFC0761A), fontSize: 11)),
            ],
          )),
          IconButton(
            tooltip: 'Edit pending product',
            onPressed: _canModifyBatchProducts
                ? () => _addOrEditBatchProduct(editing: item) : null,
            icon: const Icon(Icons.edit_outlined, color: _uiBlue),
          ),
          IconButton(
            tooltip: 'Remove pending product',
            onPressed: _canModifyBatchProducts
                ? () => _removePendingBatchProduct(item.item.inventoryItemId) : null,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ]),
      ),
    );
  }

  bool _validateBatchProductCostAllocation() {
    if (_pendingBatchProductActions.isEmpty) return false;
    if (_batchProductMaterialDetails.isEmpty) {
      _showMessage('Load Batch MATERIAL product details before saving changes.');
      return false;
    }
    // MATERIAL contains all batch products, including finished lines omitted
    // from PRODUCTION's remaining-quantity list. Every cost share counts.
    final productRows = <Map<String, dynamic>>[];
    final seen = <String>{};
    for (final entry in _batchProductMaterialDetails.entries) {
      final row = entry.value;
      final materialId = _productionInt(row,
          const ['material_detail_id', 'materialDetailId']);
      final itemId = _productionInt(row,
          const ['inventory_item_id', 'inventoryItemId']);
      final key = materialId != null && materialId > 0
          ? 'm:$materialId' : 'i:${itemId ?? 0}';
      if (seen.add(key)) productRows.add(row);
    }
    double total = 0;
    for (final row in productRows) {
      final allocation = _materialDetailNumber(row, 'cost_alloc');
      if (allocation == null) {
        _showMessage('Cost Allocation is missing for a MATERIAL product.');
        return false;
      }
      final id = _productionInt(row, const ['material_detail_id', 'materialDetailId']);
      final edited = id == null ? null : _pendingEditedBatchProducts[id];
      total += (edited?['cost_alloc'] ?? allocation).toDouble();
    }
    for (final product in _pendingAddedBatchProducts.values) {
      total += product.costAlloc;
    }
    if (!total.isFinite || (total - 1.0).abs() > .000001) {
      _showMessage('Total Product Cost Allocation must be 1.0000. '
          'Current total: ${total.toStringAsFixed(6)}.');
      return false;
    }
    return true;
  }

  Future<void> _savePendingBatchProductChanges() async {
    if (!_checkProductChangeAllowed() || !_hasPendingBatchProductChanges) return;
    if (!_validateBatchProductCostAllocation()) return;
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    final batchNo = _selectedPendingBatchNo;
    if (orgId == null || batchNo == null) return;
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save Product Changes?'),
        content: Text('${_pendingBatchProductActions.length} Product change(s) '
            'will be submitted to Batch $batchNo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save Changes')),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    setState(() => _savingBatchProductChanges = true);
    try {
      final uri = Uri.parse('${_opmC49BaseUrl()}/ords/rpro/batch/batch_update');
      final body = <String, dynamic>{
        'organization_id': orgId,
        'batch_no': _cleanBatchNumber(batchNo),
        'user_name': loggedUser.userId.toString(),
        'actions': List<Map<String, dynamic>>.from(_pendingBatchProductActions),
      };
      final response = await http.post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Batch Update HTTP ${response.statusCode}');
      }
      if (response.body.trim().isEmpty) {
        throw const FormatException('Batch Update returned an empty response. Verify before retry.');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Batch Update returned a non-JSON-object response.');
      }
      final returnStatus = decoded['return_status']?.toString().toUpperCase() ?? '';
      final statusCode = int.tryParse(decoded['status_code']?.toString() ?? '200');
      if (returnStatus.isNotEmpty && returnStatus != 'S' ||
          statusCode != null && statusCode != 200) {
        throw Exception(decoded['message']?.toString() ?? 'Batch Update failed');
      }
      if (!mounted) return;
      setState(() { _clearStagedBatchProductActions(); });
      _showMessage('Products updated successfully. Refreshing batch products...');
      // Refresh using PRODUCTION + MATERIAL, while retaining Quantity/Shift/
      // Subinventory/Locator on the Production form whenever the first item is unchanged.
      _preserveProductionFormOnProductRefresh = true;
      _resetPendingDetailLookup();
      try { await _fetchProductionBatchProducts(); }
      finally { _preserveProductionFormOnProductRefresh = false; }
    } catch (error) {
      if (mounted) _showMessage('Product update not confirmed: $error. '
          'Check Batch before retrying.');
    } finally {
      if (mounted) setState(() => _savingBatchProductChanges = false);
    }
  }

  Future<void> _discardPendingBatchProductChanges() async {
    if (_pendingBatchProductActions.isEmpty) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard Product Changes?'),
        content: const Text('All unsaved Product edits and additions will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Discard')),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _clearStagedBatchProductActions());
    }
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

  void _selectAndOpenProductionSheet(_Opm49BatchProduct product) {
    if (_isSavingProduction || _savingBatchProductChanges) return;
    if (!identical(_selectedBatchProduct, product)) {
      _onSelectProduct(product);
    }
    if (!mounted || !identical(_selectedBatchProduct, product)) return;
    _showProductionEntrySheet();
  }

  Future<void> _showProductionEntrySheet() async {
    final product = _selectedBatchProduct;
    if (product == null || !mounted) return;

    // A modal bottom sheet is hosted by the Navigator, above the page's
    // MultiBlocProvider. Pass through the SAME Bloc instances, not new Blocs.
    final subInvBloc = context.read<SubInvListBloc>();
    final locatorBloc = context.read<LocatorListBloc>();
    // Locator selection needs the current Organization inside this modal route.
    final userOrgCubit = context.read<VariableStateHandlerCubit<UserOrg>>();
    final saveBloc = context.read<UserQrSaveBloc>();
    final shiftBloc = context.read<ShiftDataBloc>();
    final selectedShiftCubit =
    context.read<VariableStateHandlerCubit<ShiftData>>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: _uiBackground,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => MultiBlocProvider(
        providers: [
          BlocProvider<SubInvListBloc>.value(value: subInvBloc),
          BlocProvider<LocatorListBloc>.value(value: locatorBloc),
          BlocProvider<VariableStateHandlerCubit<UserOrg>>.value(
            value: userOrgCubit,
          ),
          BlocProvider<UserQrSaveBloc>.value(value: saveBloc),
          BlocProvider<ShiftDataBloc>.value(value: shiftBloc),
          BlocProvider<VariableStateHandlerCubit<ShiftData>>.value(
            value: selectedShiftCubit,
          ),
        ],
        child: ValueListenableBuilder<bool>(
          valueListenable: _productionSheetSaving,
          builder: (context, saving, _) => PopScope(
            canPop: !saving,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
              ),
              child: FractionallySizedBox(
                heightFactor: 0.90,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ScaffoldMessenger(
                      key: _productionSheetMessageKey,
                      child: Scaffold(
                        backgroundColor: _uiBackground,
                        resizeToAvoidBottomInset: false,
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 11),
                            Center(
                              child: Container(
                                width: 42,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: _uiBorder,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 12, 8, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('New Production',
                                          style: TextStyle(
                                            color: _uiNavy,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 19,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(product.label,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: _uiMuted, fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Close Production Entry',
                                    onPressed: saving ? null : () {
                                      FocusManager.instance.primaryFocus?.unfocus();
                                      _persistProductionDraft();
                                      Navigator.of(sheetContext).pop();
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            if (_hasPendingBatchProductChanges)
                              _noticeBanner(
                                text: 'Save or discard pending Product '
                                    'changes before saving Production.',
                                color: const Color(0xFFB65B15),
                              ),
                            _buildProductionDetails(),
                            Container(
                              color: Colors.white,
                              padding: const EdgeInsets.fromLTRB(14, 5, 14, 14),
                              child: _buildSaveProductionButton(sheetContext),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (mounted) _persistProductionDraft();
  }

  void _recalculateTotal() {
    final good = num.tryParse(goodQtyTextController.text) ?? 0;
    final bad = num.tryParse(badQtyTextController.text) ?? 0;
    quantityTextController.text = (good + bad).toString();
  }

  void _showMessage(String message) {
    // Validation and API errors must be visible on top of the modal sheet,
    // rather than in the obscured Scaffold underneath it.
    final messenger = _productionSheetMessageKey.currentState ??
        ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  // OPM-C-49 design tokens. These affect presentation only.
  static const Color _uiNavy = Color(0xFF152C50);
  static const Color _uiBlue = Color(0xFF2563EB);
  static const Color _uiTeal = Color(0xFF0D9488);
  static const Color _uiMuted = Color(0xFF69788F);
  static const Color _uiBorder = Color(0xFFE3EAF3);
  static const Color _uiBackground = Color(0xFFF4F7FB);

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _uiBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1B3768),
            blurRadius: 20,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeading({
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE9F1FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: _uiBlue, size: 21),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                    color: _uiNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  )),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 7),
          trailing,
        ],
      ],
    );
  }

  Widget _smallTag(String text, {Color color = _uiBlue}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text,
          style: TextStyle(
            fontSize: 10.5,
            color: color,
            fontWeight: FontWeight.w700,
          )),
    );
  }

  Widget _noticeBanner({
    required String text,
    required Color color,
    IconData icon = Icons.info_outline_rounded,
    Widget? action,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        border: Border.all(color: color.withOpacity(0.20)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Text(text,
                style: TextStyle(color: color, fontSize: 12, height: 1.4)),
          ),
          if (action != null) action,
        ],
      ),
    );
  }

  Widget _buildBatchSelectionSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [



          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      ? 'Loading Batch...' : 'Select Batch',
                  value: _selectedPendingBatchNo == null
                      ? null : _BatchNumberOption(_selectedPendingBatchNo!),
                  enabled: !_isLoadingPendingBatches &&
                      _pendingBatchNumbers.isNotEmpty,
                  items: _pendingBatchNumbers
                      .map((number) => _BatchNumberOption(number))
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
            _noticeBanner(
              text: 'Batch ${widget.initialBatchNo} is not in the Pending Batch list.',
              color: const Color(0xFFB65B15),
              action: IconButton(
                tooltip: 'Reload Batch',
                onPressed: _reloadHandoffBatches,
                icon: const Icon(Icons.refresh_rounded, size: 19),
              ),
            ),
          if (_pendingBatchError != null)
            _noticeBanner(
              text: _pendingBatchError!, color: const Color(0xFFB32635),
              icon: Icons.error_outline_rounded,
              action: IconButton(
                tooltip: 'Retry Batch List',
                onPressed: () => _fetchPendingBatchNumbers(force: true),
                icon: const Icon(Icons.refresh_rounded, size: 19),
              ),
            ),
          if (_selectedPendingBatchNo != null &&
              context.watch<VariableStateHandlerCubit<UserBatch>>().state == null)
            _noticeBanner(
              text: _pendingProductError ?? 'Loading product details...',
              color: _pendingProductError == null
                  ? _uiBlue : const Color(0xFFB65B15),
              icon: _pendingProductError == null
                  ? Icons.hourglass_top_rounded : Icons.error_outline_rounded,
              action: _pendingProductError == null
                  ? (_isLoadingPendingProductDetails
                  ? const SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ) : null)
                  : IconButton(
                tooltip: 'Retry loading batch products',
                icon: const Icon(Icons.refresh_rounded, size: 19),
                onPressed: () {
                  _pendingDetailAttemptKey = null;
                  _fetchProductionBatchProducts();
                },
              ),
            ),

          _buildProductionShiftAndHr(),
        ],
      ),
    );
  }

  // Copied from OPM-C-36 _buildInfoItem (product card metric tile).
  // Only the method/parameter names are kept compatible with OPM-C-49.
  Widget _productSelectionMetric({
    required String title,
    required String value,
    required IconData icon,
    bool highlightStock = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: highlightStock ? Colors.yellow.shade200 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlightStock ? Colors.amber.shade600 : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: highlightStock
                ? Colors.amber.shade900
                : Colors.grey.shade600,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    color: highlightStock
                        ? Colors.amber.shade900
                        : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: highlightStock ? Colors.amber.shade900 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Card structure and metrics copied from OPM-C-36 _buildMaterialCard.
  // The only OPM-C-49-specific parts are product selection and data bindings.
  Widget _buildProductSelectionCard(_Opm49BatchProduct item) {
    final details = _materialDetailsFor(item);
    final uom = _materialDetailField(details, 'uom')?.toString();
    final stockUom =
        _materialDetailField(details, 'primary_uom')?.toString() ?? uom;
    // MATERIAL API (v2) may provide WIP_PLAN_QTY and ORIGINAL_QTY in
    // addition to plan_qty. Prefer WIP plan for the read-only card; keep the
    // production model as the fallback and as the source for Save Production.
    final num planQty = _materialDetailNumber(details, 'WIP_PLAN_QTY') ??
        _materialDetailNumber(details, 'plan_qty') ??
        _materialDetailNumber(details, 'ORIGINAL_QTY') ??
        item.originalQty;
    final num actualQty = _materialDetailNumber(details, 'actual_qty') ??
        item.previouslyProducedQty;
    // Display-only: current stock does not affect editing or production.
    final stock = _materialDetailNumber(details, 'current_stock');
    final allocation = _materialDetailNumber(details, 'cost_alloc');
    final effectiveDetailId = item.materialDetailId ?? (details == null
        ? null : _productionInt(details,
        const ['material_detail_id', 'materialDetailId']));
    final staged = effectiveDetailId == null
        ? null : _pendingEditedBatchProducts[effectiveDetailId];
    final shownAllocation = staged?['cost_alloc'] ?? allocation;
    final bool isSelected = identical(_selectedBatchProduct, item);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? _uiTeal :
            (staged == null ? Colors.grey.shade200 : _uiBlue),
            width: isSelected || staged != null ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: (_isSavingProduction || _savingBatchProductChanges)
              ? null : () => _selectAndOpenProductionSheet(item),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // OPM-C-36 product title.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1), // Light amber: title area only
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            if (isSelected || staged != null) ...[
                              const SizedBox(height: 4),
                              Text(isSelected ? '' : 'Pending Edit',
                                style: TextStyle(
                                  color: isSelected ? _uiTeal : _uiBlue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit Product Qty & Cost Allocation',
                        onPressed: _canModifyBatchProducts
                            ? () => _editExistingBatchProduct(item) : null,
                        icon: const Icon(Icons.edit_outlined, color: _uiBlue),
                      ),
                      // Icon(isSelected ? Icons.check_circle_rounded :
                      // Icons.radio_button_unchecked_rounded,
                      //     color: isSelected ? _uiTeal : _uiMuted),
                    ],
                  ),
                ),

                // Divider(height: 1, color: Colors.grey.shade200),
                // const SizedBox(height: 12),
                // OPM-C-36 first row: Plan / Actual.
                Row(
                  children: [
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Plan Qty',
                        value: _displayProductQuantity(planQty, uom),
                        icon: Icons.assignment_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Actual Qty',
                        value: _displayProductQuantity(actualQty, uom),
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Current Stock is informational only: no stock warnings.
                Row(
                  children: [
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Current Stock',
                        value: _displayProductQuantity(stock, stockUom),
                        icon: Icons.inventory_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Cost Allocation',
                        value: _displayProductNumber(
                          shownAllocation,
                          decimalPlaces: 5,
                        ),
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Use the same effective Cost Allocation shown on the Batch Product card.
  // Unsaved edits should immediately affect display order, not the saved API data.
  num? _batchProductShownCostAllocation(_Opm49BatchProduct item) {
    final details = _materialDetailsFor(item);
    final effectiveDetailId = item.materialDetailId ?? (details == null
        ? null : _productionInt(details,
        const ['material_detail_id', 'materialDetailId']));
    final staged = effectiveDetailId == null
        ? null : _pendingEditedBatchProducts[effectiveDetailId];
    final allocation = staged?['cost_alloc'] ??
        _materialDetailNumber(details, 'cost_alloc');
    return allocation != null && allocation.toDouble().isFinite
        ? allocation : null;
  }

  Widget _buildBatchProductList() {
    final selectedOrg = context.watch<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedBatch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    if (selectedOrg == null || selectedBatch == null) {
      return const SizedBox.shrink();
    }

    final query = _showProductSearch ? _batchProductQuery.trim().toLowerCase() : '';
    final filtered = _batchProducts.where((item) =>
    query.isEmpty ||
        item.itemCode.toLowerCase().contains(query) ||
        item.itemDescription.toLowerCase().contains(query)).toList();

    // Highest Cost Allocation first; missing MATERIAL values stay at the end.
    // Keep the API order for equal values, and never reorder _batchProducts
    // itself (selection, Save Production and API payloads stay unchanged).
    final originalOrder = <_Opm49BatchProduct, int>{
      for (var i = 0; i < filtered.length; i++) filtered[i]: i,
    };
    filtered.sort((a, b) {
      final aCost = _batchProductShownCostAllocation(a);
      final bCost = _batchProductShownCostAllocation(b);
      if (aCost == null && bCost != null) return 1;
      if (aCost != null && bCost == null) return -1;
      if (aCost != null && bCost != null) {
        final difference = bCost.compareTo(aCost);
        if (difference != 0) return difference;
      }
      return originalOrder[a]!.compareTo(originalOrder[b]!);
    });

    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: _sectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionHeading(
              icon: Icons.widgets_outlined,
              title: 'Products',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'View Ingredients',
                    onPressed: _batchProducts.isNotEmpty
                        ? () => _showBatchIngredients(_batchProducts.first)
                        : null,
                    icon: const Icon(Icons.menu_book_outlined, color: _uiTeal),
                  ),
                  IconButton(
                    tooltip: 'Add Batch Product',
                    onPressed: _canModifyBatchProducts
                        ? () => _addOrEditBatchProduct() : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            if (_organizationProductItemsError != null)
              Padding(padding: const EdgeInsets.only(top: 7),
                  child: Text(_organizationProductItemsError!,
                      style: const TextStyle(color: _uiMuted, fontSize: 11))),
            if (_pendingAddedBatchProducts.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Pending Added Products', style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: _uiNavy)),
              const SizedBox(height: 7),
              for (final item in (_pendingAddedBatchProducts.values.toList()
                ..sort((a, b) => b.costAlloc.compareTo(a.costAlloc))))
                _buildPendingBatchProductCard(item),
            ],
            if (_hasPendingBatchProductChanges) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(11)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(child: OutlinedButton(
                        onPressed: _savingBatchProductChanges
                            ? null : _discardPendingBatchProductChanges,
                        child: const Text('Discard'),
                      )),
                      const SizedBox(width: 9),
                      Expanded(child: FilledButton.icon(
                        onPressed: _savingBatchProductChanges
                            ? null : _savePendingBatchProductChanges,
                        icon: _savingBatchProductChanges
                            ? const SizedBox(width: 16, height: 16,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Save Changes'),
                      )),
                    ]),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (_batchProductsError != null)
              _noticeBanner(
                text: _batchProductsError!,
                color: const Color(0xFFB32635),
                icon: Icons.error_outline_rounded,
              )
            else if (_batchProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Text('No products found in selected batch.',
                    style: TextStyle(color: _uiMuted)),
              )
            else ...[
                if (_showProductSearch) ...[
                  TextField(
                    controller: _batchProductSearchController,
                    onChanged: (value) => setState(() => _batchProductQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search product code or name',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _batchProductQuery.isEmpty ? null : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _batchProductSearchController.clear();
                          setState(() => _batchProductQuery = '');
                        },
                      ),
                      filled: true,
                      fillColor: _uiBackground,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _uiBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                for (final item in filtered)
                  _buildProductSelectionCard(item),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('No matching product found.'),
                  ),
              ],
          ],
        ),
      ),
    );
  }

  dynamic _onSelectOrg(UserOrg? value) {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product changes before changing Organization.');
      return;
    }
    if (_savingBatchProductChanges || _isSavingProduction) return;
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
    if (_preserveProductionFormOnProductRefresh) {
      context.read<VariableStateHandlerCubit<UserBatch>>().update(value);
      _loadBatchProducts(value);
      return;
    }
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
    if (_isSavingProduction) return;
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

  // New form presentation; business rules, fields and validation are unchanged.
  Widget _quantityField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required Color accent,
    required String? Function(String?) validator,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              color: _uiNavy, fontWeight: FontWeight.w700, fontSize: 12,
            )),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: readOnly ? null : [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          validator: validator,
          onChanged: onChanged,
          style: TextStyle(
            color: readOnly ? _uiNavy : accent,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: readOnly ? const Color(0xFFEAF3FF) : _uiBackground,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 14),
            hintText: '0',
            hintStyle: const TextStyle(color: _uiMuted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _uiBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: accent, width: 1.6),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }

  // DropdownButtonFormField requires its value to be an item from its
  // *current* items list. ShiftData has identity-based equality, so a Shift
  // restored from Hive or an earlier batchShift GET cannot be passed directly
  // after the API creates new ShiftData instances for the same Shift name.
  ShiftData? _findAvailableShift(
      List<ShiftData> shifts,
      ShiftData? selected,
      ) {
    if (selected == null) return null;
    for (final shift in shifts) {
      if (identical(shift, selected)) return shift;
    }
    final name = (selected.shiftName ?? '').trim().toLowerCase();
    if (name.isEmpty) return null;
    for (final shift in shifts) {
      if ((shift.shiftName ?? '').trim().toLowerCase() == name) {
        return shift;
      }
    }
    return null;
  }

  // Keep the chosen Shift linked to the current API list. This preserves
  // Shift/HR when the shifts are re-fetched; if the Shift no longer exists,
  // require a fresh selection instead of silently submitting an old value.
  void _reconcileShiftSelection(ShiftDataState shiftState) {
    if (shiftState is! ShiftDataSuccess) return;
    final cubit = context.read<VariableStateHandlerCubit<ShiftData>>();
    final selected = cubit.state;
    if (selected == null) return;
    final current = _findAvailableShift(shiftState.shiftList, selected);
    if (current == null) {
      cubit.reset();
    } else if (!identical(current, selected)) {
      cubit.update(current);
    }
  }

  // Shift and HR are product-specific production inputs, not Batch filters.
  Widget _buildProductionShiftAndHr() {
    return BlocBuilder<ShiftDataBloc, ShiftDataState>(
      builder: (context, state) {
        // Guard against duplicate identical API objects, and only
        // use a ShiftData instance that belongs to this item list.
        final shiftList = state is ShiftDataSuccess
            ? state.shiftList.toSet().toList(growable: false)
            : <ShiftData>[];
        final selectedShift =
            context.watch<VariableStateHandlerCubit<ShiftData>>().state;
        final dropdownShift =
        _findAvailableShift(shiftList, selectedShift);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Text('CHANGE SHIFT',
                  //     style: TextStyle(color: _uiMuted,
                  //         fontSize: 10, fontWeight: FontWeight.w800,
                  //         letterSpacing: 0.5)),
                  const SizedBox(height: 7),
                  // Recreate the inner FormField when the matching
                  // item changes; it may otherwise cache an old value.
                  KeyedSubtree(
                    key: ValueKey<ShiftData?>(dropdownShift),
                    child: CommonDropdownButton<ShiftData>(
                      hintText: state is ShiftDataLoading
                          ? 'Loading...'
                          : state is ShiftDataError
                          ? 'Unavailable' : 'Shift',
                      value: dropdownShift,
                      items: shiftList,
                      onChanged: (value) {
                        if (value == null) return;
                        _stopRestoringDraftForManualSelection();
                        _shiftNameToRestore = null;
                        context.read<VariableStateHandlerCubit<ShiftData>>()
                            .update(value);
                        hrTextController.clear();
                        _persistProductionDraft();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Text('ENTER HR',
                  //     style: TextStyle(color: _uiMuted,
                  //         fontSize: 10, fontWeight: FontWeight.w800,
                  //         letterSpacing: 0.5)),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: hrTextController,
                    focusNode: hrFocusNode,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: _uiNavy,
                        fontSize: 14, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'HR',
                      isDense: true,
                      filled: true,
                      fillColor: _uiBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _uiBorder),
                      ),
                    ),
                  ),

                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Text('ENTER HR',
                  //     style: TextStyle(color: _uiMuted,
                  //         fontSize: 10, fontWeight: FontWeight.w800,
                  //         letterSpacing: 0.5)),
                  const SizedBox(height: 7),
                  TextFormField(

                    // focusNode: hrFocusNode,
                    // keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: _uiNavy,
                        fontSize: 14, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'Machine',
                      isDense: true,
                      filled: true,
                      fillColor: _uiBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _uiBorder),
                      ),
                    ),
                  ),

                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // Production fields appear only after the user selects one product.
  Widget _buildProductionDetails() {
    final batch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    final selectedProduct = _selectedBatchProduct;
    if (selectedProduct == null || batch == null) {
      return const SizedBox.shrink();
    }

    final num maxQty = selectedProduct.suggestedGoodQty;
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionHeading(
                  icon: Icons.tune_rounded,
                  title: 'Production Details',
                ),
                const SizedBox(height: 14),
                Form(
                  key: _productionDetailsFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _quantityField(
                              label: 'Good Quantity',
                              controller: goodQtyTextController,
                              focusNode: goodQtyFocusNode,
                              accent: _uiTeal,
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
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _quantityField(
                              label: 'Bad Quantity',
                              controller: badQtyTextController,
                              focusNode: badQtyFocusNode,
                              accent: const Color(0xFFE27B35),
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
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _quantityField(
                              label: 'Total',
                              controller: quantityTextController,
                              focusNode: quantityFocusNode,
                              accent: _uiBlue,
                              readOnly: true,
                              validator: (value) {
                                final qty = num.tryParse(value?.trim() ?? '');
                                if (qty == null || qty <= 0) {
                                  return 'Total Quantity must be greater than zero';
                                }
                                if (maxQty > 0 && qty > maxQty) {
                                  return 'Total Quantity cannot exceed $maxQty';
                                }
                                return null;
                              },
                            ),
                          )
                        ],
                      ),
                      // const SizedBox(height: 15),
                      // _buildProductionShiftAndHr(),
                    ],
                  ),
                ),
                // Keep inventory selection inside the same Production Details card.
                const SizedBox(height: 18),
                _buildInventorySelectors(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Sub Inventory and Locator belong to the Production Details card.
  // Locator remains dependent on the selected Sub Inventory.
  Widget _buildInventorySelectors() {
    if (_selectedBatchProduct == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // const Row(children: [
        //   Expanded(child: Text('SUB INVENTORY', style: TextStyle(
        //       color: _uiMuted, fontSize: 10, fontWeight: FontWeight.w800,
        //       letterSpacing: 0.4))),
        //   SizedBox(width: 10),
        //   Expanded(child: Text('LOCATOR', style: TextStyle(
        //       color: _uiMuted, fontSize: 10, fontWeight: FontWeight.w800,
        //       letterSpacing: 0.4))),
        // ]),
        // const SizedBox(height: 7),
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
                    validator: (value) => value == null
                        ? 'Please Select Inventory Locator' : null,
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
  Widget _buildSaveProductionButton(BuildContext sheetContext) {
    if (_batchProducts.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
        builder: (context, state) {
          final isSaving = _isSavingProduction || state is UserQrSaveLoading;
          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF1746AA)],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x262563EB),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: isSaving || _selectedBatchProduct == null ||
                  _hasPendingBatchProductChanges ||
                  _savingBatchProductChanges ? null : () {
                FocusManager.instance.primaryFocus?.unfocus();
                if (fromkey.currentState?.validate() != true) {
                  _showMessage('Please select Sub Inventory and Locator.');
                  return;
                }
                _userQrSaveSelectedProduct(sheetContext: sheetContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.transparent,
                disabledForegroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                minimumSize: const Size.fromHeight(55),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: isSaving
                  ? const SizedBox(
                width: 19, height: 19,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.check_circle_outline_rounded, size: 23),
              label: Text(isSaving
                  ? 'Saving Selected Product...'
                  : _selectedBatchProduct == null
                  ? 'Select a Product First'
                  : 'Save Production (${_selectedBatchProduct!.itemCode})',
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w800)),
            ),
          );
        },
      ),
    );
  }

  // Dedicated compact history tile: presentation only. The API data, search,
  // Print QR navigation and refresh callbacks remain unchanged.
  String _qrHistoryDisplayValue(dynamic Function() getter,
      {String fallback = '—'}) {
    try {
      final value = getter()?.toString().trim() ?? '';
      if (value.isEmpty || value.toLowerCase() == 'null') return fallback;
      return value;
    } catch (_) {
      return fallback;
    }
  }

  // QR history lists records from several batches of the selected Org.
  // Read the batch number from EACH record, never from the currently selected
  // production form batch, which could belong to a different history entry.
  String _qrHistoryRecordField(
      dynamic record, {
        required List<String> keys,
        required List<dynamic Function()> getters,
        String fallback = '—',
      }) {
    for (final getter in getters) {
      final text = _qrHistoryDisplayValue(getter, fallback: '');
      if (text.isNotEmpty && text != '—') return text;
    }

    final normalizedKeys = keys
        .map((key) => key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''))
        .toSet();

    for (final getMap in <dynamic Function()>[
          () => record,
          () => record.toJson(),
          () => record.toMap(),
    ]) {
      try {
        dynamic raw = getMap();
        if (raw is String) raw = jsonDecode(raw);
        if (raw is! Map) continue;
        for (final entry in raw.entries) {
          final key = entry.key.toString().toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]'), '');
          if (!normalizedKeys.contains(key)) continue;
          if (entry.value is Map || entry.value is List) continue;
          final value = entry.value?.toString().trim() ?? '';
          if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
        }
      } catch (_) {
        // Some model versions do not implement toMap/toJson.
      }
    }
    return fallback;
  }

  Widget _qrHistoryMetaChip({
    required String label,
    required String value,
  }) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDDE7F4)),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label  ', style: const TextStyle(
              color: _uiMuted, fontWeight: FontWeight.w700,
            )),
            TextSpan(text: value, style: const TextStyle(
              color: _uiNavy, fontWeight: FontWeight.w800,
            )),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11.5),
      ),
    );
  }

  Widget _buildEnhancedQrHistoryTile({
    required dynamic record,
    required String selectedOrgCode,
    required VoidCallback onPrint,
  }) {
    final jobNo = _qrHistoryDisplayValue(() => record.jobno);
    final itemName = _qrHistoryDisplayValue(
          () => record.itemname,
      fallback: 'Item name unavailable',
    );
    // Some QR-history responses already combine item code + description
    // in itemname; others expose the code in its own field.
    final itemCode = _qrHistoryDisplayValue(
          () => record.itemcode,
      fallback: _qrHistoryDisplayValue(() => record.itemCode, fallback: ''),
    );
    final itemLabel = itemCode.isEmpty ||
        itemName.toLowerCase().startsWith(itemCode.toLowerCase())
        ? itemName
        : '$itemCode - $itemName';
    final goodQty = _qrHistoryDisplayValue(() => record.goodQty);
    final locator = _qrHistoryDisplayValue(
          () => record.locLocator,
      fallback: 'Not assigned',
    );
    final batchNo = _qrHistoryRecordField(
      record,
      keys: const [
        'batch_no', 'batchNo', 'batchNumber', 'batch_num', 'batch_num_display',
      ],
      getters: [
            () => record.batchNo,
            () => record.batchno,
            () => record.batch_no,
            () => record.batchNumber,
      ],
    );
    final orgCode = _qrHistoryRecordField(
      record,
      keys: const [
        'organization_code', 'organizationCode', 'org_code', 'orgCode',
        'organization_name', 'orgName',
      ],
      getters: [
            () => record.organizationCode,
            () => record.orgCode,
            () => record.orgcode,
            () => record.organizationName,
      ],
      // The QR history request is scoped by the selected Organization.
      fallback: selectedOrgCode.trim().isEmpty ? '—' : selectedOrgCode.trim(),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDDE7F4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B17365E),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Only item code + description: no icon or record number.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 13, 13, 12),
            color: const Color(0xFFF1F6FD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemLabel,
                  style: const TextStyle(
                    color: _uiNavy,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _qrHistoryMetaChip(label: 'ORG', value: orgCode),
                    _qrHistoryMetaChip(label: 'BATCH NO', value: batchNo),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // First row: Good Qty (left) and Job Order (right).
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _qrHistoryMetric(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'GOOD QTY',
                        value: goodQty,
                        background: const Color(0xFFECFDF5),
                        foreground: const Color(0xFF047857),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _qrHistoryMetric(
                        icon: Icons.assignment_outlined,
                        label: 'JOB ORDER',
                        value: jobNo,
                        background: const Color(0xFFEFF6FF),
                        foreground: const Color(0xFF1D4ED8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                // Second row: Locator (left) and Print QR (right).
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _qrHistoryMetric(
                        icon: Icons.place_outlined,
                        label: 'LOCATOR',
                        value: locator,
                        background: const Color(0xFFF3F6FA),
                        foreground: _uiNavy,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: TextButton.icon(
                          onPressed: onPrint,
                          icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                          label: const Text(
                            'Print QR',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF1D4ED8),
                            backgroundColor: const Color(0xFFF1F6FD),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                              side: const BorderSide(color: Color(0xFFD5E3F7)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qrHistoryMetric({
    required IconData icon,
    required String label,
    required String value,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground, size: 17),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: _uiMuted,
                    )),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Saved Production / QR History stays visible and expanded at all times.
  // Preserve search, QR printing, and refresh-after-print behavior.
  Widget _buildQrHistory() {
    return BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
      builder: (context, state) {
        final dataList = state is UserQrPrintSuccess
            ? state.userBatchQrDataList.reversed.toList() : [];
        final results = qrSearchText.isEmpty
            ? dataList
            : dataList.where((entry) =>
            _qrSearchableText(entry).contains(qrSearchText)).toList();
        final selectedOrg =
            context.watch<VariableStateHandlerCubit<UserOrg>>().state;

        return Padding(
          padding: const EdgeInsets.only(top: 15),
          child: _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // _sectionHeading(
                //   icon: Icons.history_rounded,
                //   title: 'Production & QR History',
                //   trailing: _smallTag('${dataList.length} saved', color: _uiTeal),
                // ),
                const SizedBox(height: 15),
                TextField(
                  controller: qrSearchController,
                  decoration: InputDecoration(
                    hintText: 'Search job order, item or locator',
                    hintStyle: const TextStyle(fontSize: 12.5),
                    prefixIcon: const Icon(Icons.search_rounded, color: _uiMuted),
                    suffixIcon: qrSearchText.isEmpty ? null : IconButton(
                      tooltip: 'Clear Search',
                      icon: const Icon(Icons.close_rounded, size: 19),
                      onPressed: () {
                        qrSearchController.clear();
                        setState(() => qrSearchText = '');
                      },
                    ),
                    filled: true,
                    fillColor: _uiBackground,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: _uiBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: _uiBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: _uiBlue),
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => qrSearchText = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                if (results.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 25),
                    decoration: BoxDecoration(
                      color: _uiBackground,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.inbox_outlined,
                            size: 29, color: _uiMuted),
                        const SizedBox(height: 8),
                        Text(
                          selectedOrg == null
                              ? 'Select Org to view saved production history.'
                              : dataList.isEmpty
                              ? 'No saved production / QR history found.'
                              : 'No matching QR history found.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: _uiMuted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 340,
                    child: ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 9),
                      itemBuilder: (context, index) {
                        final record = results[index];
                        return _buildEnhancedQrHistoryTile(
                          record: record,
                          selectedOrgCode: selectedOrg?.organizationCode ?? '',
                          onPrint: () async {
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
            ),
          ),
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
          listener: (context, state) {
            _tryRestoreShift(state);
            _reconcileShiftSelection(state);
          },
        ),
        BlocListener<ProdBatchDataBloc, ProdBatchDataState>(
          listener: (context, state) {
            _tryApplyInitialBatch(state);
          },
        ),
        // A single submission is handled by _userQrSaveSelectedProduct.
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
        canPop: !_isSavingProduction,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) _persistProductionDraft();
        },
        child: Scaffold(
          backgroundColor: _uiBackground,
          resizeToAvoidBottomInset: true,
          appBar: CommonAppBar(appBartitle: 'opm49'+widget.fromName),
          floatingActionButton: BlocBuilder<BatchCompActBloc, BatchCompActState>(
            builder: (context, state) {
              final selectedBatch =
                  context.watch<VariableStateHandlerCubit<UserBatch>>().state;
              if (selectedBatch == null) return const SizedBox.shrink();
              final completing = state.saveStatus == RequestStatus.loading;
              return FloatingActionButton.extended(
                heroTag: 'opm49-batch-complete',
                tooltip: 'Complete Batch',
                onPressed: (completing || _isSavingProduction) ? null : _completeSelectedBatch,
                backgroundColor: _uiTeal,
                foregroundColor: Colors.white,
                icon: completing
                    ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
                    : const Icon(Icons.task_alt_rounded, size: 21),
                label: const Text('Complete Batch',
                    style: TextStyle(fontSize: 12.5,
                        fontWeight: FontWeight.w700)),
              );
            },
          ),
          body: SafeArea(
            child: AbsorbPointer(
              absorbing: _isSavingProduction,
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBatchSelectionSection(),
                        _buildBatchProductList(),
                        _buildQrHistory(),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: const UserDetailsWidget(),
        ),
      ),
    );
  }
}

