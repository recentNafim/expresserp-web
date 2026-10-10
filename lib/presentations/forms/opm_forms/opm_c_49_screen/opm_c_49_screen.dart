// // import 'dart:convert';
// // import 'dart:developer';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:go_router/go_router.dart';
// // import 'package:pran_rfl_erp/app_data/models/locator_list_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/sub_inv_list_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_lable_wth_textfield.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// // import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// // import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// // import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// // import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/locator_list_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/prod_batch_data_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/sub_inv_list_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';
// // // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/bloc/user_qr_save_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_basic_data_bloc.dart';
// // import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/widgets/user_qr_print_widget.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/user_qr_save_no_lot_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';
// //
// // // ============================================================================
// // // LOCAL SHIFT MODEL + BLOC
// // // Everything related to the Change Shift dropdown is kept in this ONE file.
// // // Shift list is always loaded directly from the fixed batchShift API.
// // // ============================================================================
// //
// // class ShiftDataResponse {
// //   final int? statusCode;
// //   final String? message;
// //   final List<ShiftData> shiftData;
// //
// //   const ShiftDataResponse({
// //     this.statusCode,
// //     this.message,
// //     this.shiftData = const <ShiftData>[],
// //   });
// //
// //   factory ShiftDataResponse.fromJson(String source) {
// //     final dynamic decoded = jsonDecode(source);
// //
// //     if (decoded is! Map) {
// //       throw const FormatException('Invalid shift API response');
// //     }
// //
// //     return ShiftDataResponse.fromMap(
// //       Map<String, dynamic>.from(decoded),
// //     );
// //   }
// //
// //   factory ShiftDataResponse.fromMap(Map<String, dynamic> json) {
// //     final dynamic rawStatusCode = json['status_code'];
// //     final dynamic rawShiftData = json['shift_data'];
// //
// //     final List<ShiftData> shifts = <ShiftData>[];
// //
// //     if (rawShiftData is List) {
// //       for (final dynamic item in rawShiftData) {
// //         if (item is Map) {
// //           shifts.add(
// //             ShiftData.fromMap(
// //               Map<String, dynamic>.from(item),
// //             ),
// //           );
// //         }
// //       }
// //     }
// //
// //     return ShiftDataResponse(
// //       statusCode: rawStatusCode is int
// //           ? rawStatusCode
// //           : int.tryParse(rawStatusCode?.toString() ?? ''),
// //       message: json['message']?.toString(),
// //       shiftData: shifts,
// //     );
// //   }
// // }
// //
// // class ShiftData {
// //   final String? shiftName;
// //
// //   // The API sends FROM_SHIFT / TO_SHIFT as numbers such as 5000, 7000,
// //   // 7001, 10000 etc. They are intentionally converted to String here.
// //   // This prevents: type 'int' is not a subtype of type 'String?'
// //   final String? fromShift;
// //   final String? toShift;
// //
// //   final String? shiftDesc;
// //   final int totalShiftHr;
// //
// //   const ShiftData({
// //     this.shiftName,
// //     this.fromShift,
// //     this.toShift,
// //     this.shiftDesc,
// //     this.totalShiftHr = 0,
// //   });
// //
// //   factory ShiftData.fromMap(Map<String, dynamic> json) {
// //     final dynamic rawTotalShiftHr = json['TOTAL_SHIFT_HR'];
// //
// //     return ShiftData(
// //       shiftName: json['SHIFT_NAME']?.toString(),
// //       fromShift: json['FROM_SHIFT']?.toString(),
// //       // Cat-E may not have TO_SHIFT; null is valid.
// //       toShift: json['TO_SHIFT']?.toString(),
// //       shiftDesc: json['SHIFT_DESC']?.toString(),
// //       totalShiftHr: rawTotalShiftHr is int
// //           ? rawTotalShiftHr
// //           : int.tryParse(rawTotalShiftHr?.toString() ?? '') ?? 0,
// //     );
// //   }
// //
// //   @override
// //   String toString() => shiftName ?? '';
// // }
// //
// // @immutable
// // sealed class ShiftDataEvent {}
// //
// // final class GetShiftData extends ShiftDataEvent {
// //   GetShiftData();
// // }
// //
// // final class ResetShiftData extends ShiftDataEvent {
// //   ResetShiftData();
// // }
// //
// // @immutable
// // sealed class ShiftDataState {}
// //
// // final class ShiftDataInitial extends ShiftDataState {}
// //
// // final class ShiftDataLoading extends ShiftDataState {}
// //
// // final class ShiftDataSuccess extends ShiftDataState {
// //   final List<ShiftData> shiftList;
// //
// //   ShiftDataSuccess({required this.shiftList});
// // }
// //
// // final class ShiftDataError extends ShiftDataState {
// //   final Object error;
// //
// //   ShiftDataError({required this.error});
// // }
// //
// // class ShiftDataBloc extends Bloc<ShiftDataEvent, ShiftDataState> {
// //   static const String _shiftApiUrl =
// //       'https://e102.ideolive.com:8020/ords/rpro/batch/batchShift';
// //
// //   ShiftDataBloc() : super(ShiftDataInitial()) {
// //     on<GetShiftData>(_onGetShiftData);
// //     on<ResetShiftData>(_onResetShiftData);
// //   }
// //
// //   Future<void> _onGetShiftData(
// //       GetShiftData event,
// //       Emitter<ShiftDataState> emit,
// //       ) async {
// //     emit(ShiftDataLoading());
// //
// //     try {
// //       debugPrint('==========================================');
// //       debugPrint('SHIFT API REQUEST');
// //       debugPrint('POST $_shiftApiUrl');
// //       debugPrint('==========================================');
// //
// //       final http.Response response = await http
// //           .post(
// //         Uri.parse(_shiftApiUrl),
// //         headers: const <String, String>{
// //           'Accept': 'application/json',
// //         },
// //       )
// //           .timeout(const Duration(seconds: 30));
// //
// //       debugPrint('SHIFT HTTP STATUS: ${response.statusCode}');
// //       debugPrint('SHIFT API BODY: ${response.body}');
// //
// //       if (response.statusCode < 200 || response.statusCode >= 300) {
// //         throw Exception(
// //           'Shift API HTTP ${response.statusCode}: '
// //               '${response.reasonPhrase ?? 'Request failed'}',
// //         );
// //       }
// //
// //       final ShiftDataResponse decoded =
// //       ShiftDataResponse.fromJson(response.body);
// //
// //       if (decoded.statusCode != 200) {
// //         throw Exception(
// //           decoded.message ?? 'Shift API returned an unsuccessful status',
// //         );
// //       }
// //
// //       if (decoded.shiftData.isEmpty) {
// //         throw Exception('Shift list is empty');
// //       }
// //
// //       debugPrint('TOTAL SHIFT FOUND: ${decoded.shiftData.length}');
// //
// //       for (final ShiftData shift in decoded.shiftData) {
// //         debugPrint(
// //           'SHIFT => ${shift.shiftName} | '
// //               'FROM=${shift.fromShift} | '
// //               'TO=${shift.toShift} | '
// //               'DESC=${shift.shiftDesc}',
// //         );
// //       }
// //
// //       emit(
// //         ShiftDataSuccess(
// //           shiftList: List<ShiftData>.unmodifiable(decoded.shiftData),
// //         ),
// //       );
// //     } catch (e, stackTrace) {
// //       debugPrint('SHIFT API ERROR: $e');
// //       debugPrint('$stackTrace');
// //       emit(ShiftDataError(error: e));
// //     }
// //   }
// //
// //   Future<void> _onResetShiftData(
// //       ResetShiftData event,
// //       Emitter<ShiftDataState> emit,
// //       ) async {
// //     emit(ShiftDataInitial());
// //   }
// // }
// //
// // class OpmC49Screen extends StatelessWidget {
// //   const OpmC49Screen({super.key, required this.fromName});
// //   static const String routeName = "OPM-C-49-SCREEN";
// //   static const String routePath = "/OPM-C-49-SCREEN";
// //
// //   final String fromName;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MultiBlocProvider(
// //       providers: [
// //         BlocProvider(create: (context) => UserBasicDataBloc(getService())),
// //         BlocProvider(create: (context) => ProdBatchDataBloc(getService())),
// //         BlocProvider(create: (context) => UserQrSaveBloc(getService())),
// //         BlocProvider(create: (context) => UserQrPrintBloc(getService())),
// //         BlocProvider(create: (context) => SubInvListBloc(getService())),
// //         BlocProvider(create: (context) => LocatorListBloc(getService())),
// //         BlocProvider(create: (context) => ShiftDataBloc()),
// //         BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
// //         BlocProvider(create: (context) => VariableStateHandlerCubit<PendingJo>()),
// //         BlocProvider(create: (context) => VariableStateHandlerCubit<UserMachine>()),
// //         BlocProvider(create: (context) => VariableStateHandlerCubit<UserBatch>()),
// //         BlocProvider(create: (context) => VariableStateHandlerCubit<ShiftData>()),
// //       ],
// //       child: OpmC49ScreenBody(fromName: fromName),
// //     );
// //   }
// // }
// //
// // class OpmC49ScreenBody extends StatefulWidget {
// //   const OpmC49ScreenBody({super.key, required this.fromName});
// //   final String fromName;
// //
// //   @override
// //   State<OpmC49ScreenBody> createState() => _OpmC49ScreenBodyState();
// // }
// //
// // class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody> {
// //   TextEditingController quantityTextController = TextEditingController();
// //   FocusNode quantityFocusNode = FocusNode();
// //
// //   TextEditingController goodQtyTextController = TextEditingController();
// //   FocusNode goodQtyFocusNode = FocusNode();
// //
// //   TextEditingController badQtyTextController = TextEditingController();
// //   FocusNode badQtyFocusNode = FocusNode();
// //
// //   TextEditingController timeTextController = TextEditingController();
// //
// //   TextEditingController hrTextController = TextEditingController();
// //   FocusNode hrFocusNode = FocusNode();
// //
// //   TextEditingController qrSearchController = TextEditingController();
// //   String qrSearchText = "";
// //
// //   List<UserMachine> machineList = [];
// //   GlobalKey<FormState> fromkey = GlobalKey();
// //   late UserInfoModel loggedUser;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //
// //     // ✅ Screen open হলেই fixed batchShift API থেকে shift list load হবে.
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       if (!mounted) return;
// //       context.read<ShiftDataBloc>().add(GetShiftData());
// //     });
// //   }
// //
// //   @override
// //   void dispose() {
// //     quantityTextController.dispose();
// //     goodQtyTextController.dispose();
// //     badQtyTextController.dispose();
// //     quantityFocusNode.dispose();
// //     goodQtyFocusNode.dispose();
// //     badQtyFocusNode.dispose();
// //     timeTextController.dispose();
// //     hrTextController.dispose();
// //     hrFocusNode.dispose();
// //     qrSearchController.dispose();
// //     super.dispose();
// //   }
// //
// //   bool _customValidator() {
// //     if (context.read<VariableStateHandlerCubit<UserOrg>>().state == null) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         CustomSnackBar.errorSnackber(message: "Please Select Org"),
// //       );
// //       return false;
// //     }
// //
// //     // ✅ JO is OPTIONAL now -> no validation required
// //
// //     if (context.read<VariableStateHandlerCubit<UserBatch>>().state == null) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         CustomSnackBar.errorSnackber(message: "Please Select Batch"),
// //       );
// //       return false;
// //     }
// //
// //     // ✅ Machine is OPTIONAL now -> no validation required
// //
// //     return true;
// //   }
// //
// //   void _userQrSave() {
// //     final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
// //     final selectedMachine =
// //         context.read<VariableStateHandlerCubit<UserMachine>>().state; // ✅ can be null
// //     final selectedBatch =
// //         context.read<VariableStateHandlerCubit<UserBatch>>().state;
// //     final seletedShift =
// //         context.read<VariableStateHandlerCubit<ShiftData>>().state;
// //
// //     final subInvCode =
// //     context.read<LocatorListBloc>().state.selectedValue!.subinventoryCode!;
// //     final locId =
// //     context.read<LocatorListBloc>().state.selectedValue!.secondaryLocator!;
// //     final locator =
// //     context.read<LocatorListBloc>().state.selectedValue!.fullLocator!;
// //
// //     debugPrint("+++++++++++++production locator: ${locator}++++++++++++++++++++++++++++++++++++++");
// //
// //     context.read<UserQrSaveBloc>().add(
// //       UserQrSaveWithTrnNoLot(
// //         userid: loggedUser.userId,
// //         itemid: selectedBatch!.inventoryItemId.toString(),
// //         machine: selectedMachine?.machineName ?? "", // ✅ optional
// //         batchid: selectedBatch.batchId.toString(),
// //         orgid: selectedOrg!.organizationId.toString(),
// //         goodQty: goodQtyTextController.text,
// //         badQty: badQtyTextController.text,
// //         qty: quantityTextController.text,
// //         // Dropdown থেকে shift change করলে changed shift save হবে.
// //         // Change না করলে batch-এর current shift save হবে.
// //         shiftnm: seletedShift?.shiftName ?? selectedBatch.shiftName ?? "",
// //         shiftFromTime: timeTextController.text,
// //         subInvCode: subInvCode,
// //         locId: locId,
// //         locator: locator,
// //         hr: hrTextController.text.isEmpty
// //             ? 0
// //             : (num.tryParse(hrTextController.text) ?? 0), // ✅ safe parse
// //       ),
// //     );
// //   }
// //
// //   dynamic _onSelectOrg(UserOrg? value) {
// //     FocusManager.instance.primaryFocus?.unfocus();
// //
// //     if (value == null) {
// //       return;
// //     }
// //
// //     // ✅ Org change হলে previous search clear হবে
// //     qrSearchController.clear();
// //     qrSearchText = "";
// //
// //     // ✅ Previous dependent selections/data clear
// //     context.read<VariableStateHandlerCubit<UserMachine>>().reset();
// //     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
// //     context.read<VariableStateHandlerCubit<PendingJo>>().reset();
// //     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
// //     context.read<ProdBatchDataBloc>().add(ProdBatchDataReset());
// //
// //     context.read<SubInvListBloc>().add(SubInvListDeselect());
// //     context.read<LocatorListBloc>().add(LocatorListDeselect());
// //
// //     goodQtyTextController.clear();
// //     badQtyTextController.clear();
// //     quantityTextController.clear();
// //     timeTextController.clear();
// //     hrTextController.clear();
// //
// //     // ✅ First update selected Org.
// //     context.read<VariableStateHandlerCubit<UserOrg>>().update(value);
// //
// //     // ✅ Shift list fixed API থেকে refresh হবে.
// //     context.read<ShiftDataBloc>().add(GetShiftData());
// //
// //     // ✅ Org select করলেই ওই Org-এর ALL Batch load হবে.
// //     // JO optional, তাই jobOrderNo empty পাঠানো হচ্ছে.
// //     context.read<ProdBatchDataBloc>().add(
// //       ProdBatchWipDataGet(
// //         userId: loggedUser.userId,
// //         orgid: value.organizationId?.toString() ?? "",
// //         jobOrderNo: "",
// //       ),
// //     );
// //
// //     context.read<UserQrPrintBloc>().add(
// //       GetUserQrPrintData(
// //         userid: loggedUser.userId,
// //         orgid: value.organizationId?.toString() ?? "",
// //       ),
// //     );
// //
// //     // ✅ Machine + optional JO list load হবে আগের মতোই.
// //     context.read<UserBasicDataBloc>().add(
// //       UserBasicDataGet2(
// //         userId: loggedUser.userId,
// //         orgid: value.organizationId?.toString() ?? "",
// //         orgCode: value.organizationCode ?? "",
// //       ),
// //     );
// //   }
// //
// //   // ✅ Machine optional: null হলে reset হবে, না হলে update
// //   dynamic _onSelectMachine(UserMachine? value) {
// //     FocusManager.instance.primaryFocus?.unfocus();
// //     if (value == null) {
// //       context.read<VariableStateHandlerCubit<UserMachine>>().reset();
// //       return;
// //     }
// //     context.read<VariableStateHandlerCubit<UserMachine>>().update(value);
// //   }
// //
// //   dynamic _onSelectJO(PendingJo? value) {
// //     FocusManager.instance.primaryFocus?.unfocus();
// //
// //     final selectedOrg =
// //         context.read<VariableStateHandlerCubit<UserOrg>>().state;
// //
// //     if (selectedOrg == null) {
// //       return;
// //     }
// //
// //     // ✅ JO optional:
// //     // JO clear/null হলে আবার selected Org-এর ALL Batch load হবে.
// //     if (value == null) {
// //       context.read<VariableStateHandlerCubit<PendingJo>>().reset();
// //       context.read<VariableStateHandlerCubit<UserBatch>>().reset();
// //       context.read<VariableStateHandlerCubit<ShiftData>>().reset();
// //       context.read<SubInvListBloc>().add(SubInvListDeselect());
// //       context.read<LocatorListBloc>().add(LocatorListDeselect());
// //
// //       goodQtyTextController.clear();
// //       badQtyTextController.clear();
// //       quantityTextController.clear();
// //       timeTextController.clear();
// //       hrTextController.clear();
// //
// //       context.read<ProdBatchDataBloc>().add(
// //         ProdBatchWipDataGet(
// //           userId: loggedUser.userId,
// //           orgid: selectedOrg.organizationId?.toString() ?? "",
// //           jobOrderNo: "",
// //         ),
// //       );
// //       return;
// //     }
// //
// //     context.read<VariableStateHandlerCubit<PendingJo>>().update(value);
// //
// //     // ✅ JO select করলে শুধু ওই JO-এর Batch দেখাবে.
// //     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
// //     context.read<VariableStateHandlerCubit<UserBatch>>().reset();
// //     context.read<SubInvListBloc>().add(SubInvListDeselect());
// //     context.read<LocatorListBloc>().add(LocatorListDeselect());
// //
// //     goodQtyTextController.clear();
// //     badQtyTextController.clear();
// //     quantityTextController.clear();
// //     timeTextController.clear();
// //     hrTextController.clear();
// //
// //     // ✅ Fresh shift list fixed batchShift API থেকে load
// //     context.read<ShiftDataBloc>().add(GetShiftData());
// //
// //     context.read<ProdBatchDataBloc>().add(
// //       ProdBatchWipDataGet(
// //         userId: loggedUser.userId,
// //         orgid: selectedOrg.organizationId?.toString() ?? "",
// //         jobOrderNo: value.jobOrderNo ?? "",
// //       ),
// //     );
// //   }
// //
// //   dynamic _onSelectBatch(UserBatch? value) {
// //     FocusManager.instance.primaryFocus?.unfocus();
// //
// //     if (value == null) {
// //       return;
// //     }
// //
// //     // ✅ Selected batch update
// //     context.read<VariableStateHandlerCubit<UserBatch>>().update(value);
// //
// //     // ✅ Every batch selection starts with a clean changed-shift selection
// //     context.read<VariableStateHandlerCubit<ShiftData>>().reset();
// //     timeTextController.clear();
// //     hrTextController.clear();
// //
// //     // ✅ IMPORTANT FIX:
// //     // ShiftDataBloc কোনো কারণে Initial/Error/Reset state-এ থাকলেও
// //     // batch select করলেই shift list আবার load হবে.
// //     context.read<ShiftDataBloc>().add(GetShiftData());
// //
// //     goodQtyTextController.text = value.totalPQty?.toString() ?? "0";
// //     badQtyTextController.text = "0";
// //     quantityTextController.text = value.totalPQty?.toString() ?? "0";
// //
// //     // ✅ Previous Sub Inventory + Locator clear
// //     context.read<SubInvListBloc>().add(SubInvListDeselect());
// //     context.read<LocatorListBloc>().add(LocatorListDeselect());
// //
// //     final selectedOrg =
// //         context.read<VariableStateHandlerCubit<UserOrg>>().state;
// //
// //     if (selectedOrg?.organizationId != null && value.inventoryItemId != null) {
// //       context.read<SubInvListBloc>().add(
// //         SubInvListGet(
// //           orgId: selectedOrg!.organizationId!,
// //           itemId: value.inventoryItemId!,
// //         ),
// //       );
// //     }
// //   }
// //
// //   void _addSearchValue(List<String> values, dynamic value) {
// //     if (value == null) return;
// //
// //     if (value is Map) {
// //       for (final item in value.values) {
// //         _addSearchValue(values, item);
// //       }
// //       return;
// //     }
// //
// //     if (value is Iterable && value is! String) {
// //       for (final item in value) {
// //         _addSearchValue(values, item);
// //       }
// //       return;
// //     }
// //
// //     final text = value.toString().trim().toLowerCase();
// //     if (text.isNotEmpty && text != "null") {
// //       values.add(text);
// //     }
// //   }
// //
// //   void _addSafeSearchValue(
// //       List<String> values,
// //       dynamic Function() getter,
// //       ) {
// //     try {
// //       _addSearchValue(values, getter());
// //     } catch (_) {
// //       // Ignore missing model fields safely.
// //     }
// //   }
// //
// //   String _qrSearchableText(dynamic data) {
// //     final values = <String>[];
// //
// //     // ✅ These are the exact fields used inside UserQrPrintWidget.
// //     _addSafeSearchValue(values, () => data.jobno);
// //     _addSafeSearchValue(values, () => data.itemname);
// //     _addSafeSearchValue(values, () => data.goodQty);
// //     _addSafeSearchValue(values, () => data.locLocator);
// //
// //     // ✅ Extra fallback: also search all toJson() values if available.
// //     try {
// //       _addSearchValue(values, data.toJson());
// //     } catch (_) {
// //       _addSearchValue(values, data.toString());
// //     }
// //
// //     return values.toSet().join(" ");
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocListener<UserQrSaveBloc, UserQrSaveState>(
// //       listener: (context, state) {
// //         if (state is UserQrSaveSuccess) {
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             CustomSnackBar.successSnackber(message: "Successfully Added.."),
// //           );
// //
// //           quantityTextController.clear();
// //           goodQtyTextController.clear();
// //           badQtyTextController.clear();
// //           hrTextController.clear();
// //           timeTextController.clear();
// //
// //           final selectedOrg =
// //               context.read<VariableStateHandlerCubit<UserOrg>>().state;
// //
// //           context.read<VariableStateHandlerCubit<UserMachine>>().reset();
// //           context.read<VariableStateHandlerCubit<UserBatch>>().reset();
// //           context.read<VariableStateHandlerCubit<ShiftData>>().reset();
// //           context.read<SubInvListBloc>().add(SubInvListDeselect());
// //           context.read<LocatorListBloc>().add(LocatorListDeselect());
// //
// //           // ✅ IMPORTANT: Shift list reset করবো না.
// //           // শুধু selected changed shift উপরে reset হয়েছে.
// //           // এতে next batch-এ dropdown hide হবে না.
// //
// //           if (selectedOrg != null) {
// //             context.read<UserBasicDataBloc>().add(
// //               UserBasicDataGet2(
// //                 userId: loggedUser.userId,
// //                 orgid: selectedOrg.organizationId?.toString() ?? "",
// //                 orgCode: selectedOrg.organizationCode ?? "",
// //               ),
// //             );
// //
// //             context.read<UserQrPrintBloc>().add(
// //               GetUserQrPrintData(
// //                 userid: loggedUser.userId,
// //                 orgid: selectedOrg.organizationId?.toString() ?? "",
// //               ),
// //             );
// //           }
// //         }
// //
// //         if (state is UserQrSaveError) {
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             CustomSnackBar.errorSnackber(message: state.error.toString()),
// //           );
// //         }
// //       },
// //       child: Scaffold(
// //         resizeToAvoidBottomInset: false,
// //         appBar: CommonAppBar(appBartitle: "oppm49"+widget.fromName),
// //         body: SingleChildScrollView(
// //           child: Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 15),
// //             child: Column(
// //               children: [
// //                 const SizedBox(height: 5),
// //                 Form(
// //                   key: fromkey,
// //                   child: Column(
// //                     children: [
// //                       const SizedBox(height: 15),
// //                       Row(
// //                         children: [
// //                           Expanded(
// //                             child: BlocBuilder<UserOrgBloc, UserOrgState>(
// //                               builder: (context, state) {
// //                                 return CustomDropdownSearch<UserOrg>(
// //                                   hintText: "Select Org",
// //                                   value: context
// //                                       .watch<VariableStateHandlerCubit<UserOrg>>()
// //                                       .state,
// //                                   enabled: state is UserOrgSuccess
// //                                       ? state.userOrg.isNotEmpty
// //                                       : false,
// //                                   items: state is UserOrgSuccess ? state.userOrg : [],
// //                                   onChanged: _onSelectOrg,
// //                                 );
// //                               },
// //                             ),
// //                           ),
// //                           const SizedBox(width: 10),
// //
// //                           // ✅ Machine dropdown optional (label updated + null safe onChanged)
// //                           Expanded(
// //                             child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
// //                               builder: (context, state) {
// //                                 return CustomDropdownSearch<UserMachine>(
// //                                   enabled: state is UserBasicDataSuccess
// //                                       ? (state.prodBasicData.userMachineData?.isNotEmpty ??
// //                                       false)
// //                                       : false,
// //                                   value: context
// //                                       .watch<VariableStateHandlerCubit<UserMachine>>()
// //                                       .state,
// //                                   hintText: "Select Machine",
// //                                   items: state is UserBasicDataSuccess
// //                                       ? (state.prodBasicData.userMachineData ?? [])
// //                                       : [],
// //                                   onChanged: _onSelectMachine,
// //                                 );
// //                               },
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       const SizedBox(height: 10),
// //                       Row(
// //                         children: [
// //                           Expanded(
// //                             child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
// //                               builder: (context, state) {
// //                                 return CustomDropdownSearch<PendingJo>(
// //                                   enabled: state is UserBasicDataSuccess
// //                                       ? (state.prodBasicData.pendingJoList?.isNotEmpty ??
// //                                       false)
// //                                       : false,
// //                                   value: context
// //                                       .watch<VariableStateHandlerCubit<PendingJo>>()
// //                                       .state,
// //                                   hintText: "Select JO (Optional)",
// //                                   onChanged: _onSelectJO,
// //                                   items: state is UserBasicDataSuccess
// //                                       ? (state.prodBasicData.pendingJoList ?? [])
// //                                       : [],
// //                                 );
// //                               },
// //                             ),
// //                           ),
// //                           const SizedBox(width: 10),
// //                           Expanded(
// //                             child: BlocBuilder<ProdBatchDataBloc, ProdBatchDataState>(
// //                               builder: (context, state) {
// //                                 return CustomDropdownSearch<UserBatch>(
// //                                   enabled: state is ProdBatchDataSuccess
// //                                       ? state.prodBatchList.isNotEmpty
// //                                       : false,
// //                                   value: context
// //                                       .watch<VariableStateHandlerCubit<UserBatch>>()
// //                                       .state,
// //                                   hintText: "Select Batch",
// //                                   onChanged: _onSelectBatch,
// //                                   items: state is ProdBatchDataSuccess
// //                                       ? state.prodBatchList
// //                                       : [],
// //                                 );
// //                               },
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       const SizedBox(height: 10),
// //                       Row(
// //                         children: [
// //                           BlocBuilder<SubInvListBloc, SubInvListState>(
// //                             builder: (context, state) {
// //                               return Expanded(
// //                                 child: CustomDropdownSearch<SubInventory>(
// //                                   enabled:
// //                                   state.isSuccess ? state.subInvList.isNotEmpty : false,
// //                                   value: state.selectedValue,
// //                                   hintText: "Sub Inventory",
// //                                   onChanged: (value) {
// //                                     if (value != null) {
// //                                       context.read<LocatorListBloc>().add(LocatorListDeselect());
// //                                       context
// //                                           .read<SubInvListBloc>()
// //                                           .add(SubInvListSelect(selectedValue: value));
// //
// //                                       context.read<LocatorListBloc>().add(
// //                                         LocatorListGet(
// //                                           orgId: context
// //                                               .read<VariableStateHandlerCubit<UserOrg>>()
// //                                               .state!
// //                                               .organizationId ??
// //                                               0,
// //                                           itemId: context
// //                                               .read<VariableStateHandlerCubit<UserBatch>>()
// //                                               .state!
// //                                               .inventoryItemId ??
// //                                               0,
// //                                           subInvCode: value.secondaryInventory ?? "",
// //                                         ),
// //                                       );
// //                                     }
// //                                   },
// //                                   items: state.subInvList,
// //                                   validator: (value) {
// //                                     if (value == null) {
// //                                       return "Please Select Sub Inventory";
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                               );
// //                             },
// //                           ),
// //                           const SizedBox(width: 10),
// //                           BlocBuilder<LocatorListBloc, LocatorListState>(
// //                             builder: (context, state) {
// //                               return Expanded(
// //                                 child: CustomDropdownSearch<Locator>(
// //                                   enabled: state.isSuccess
// //                                       ? state.locatorList.isNotEmpty
// //                                       : false,
// //                                   value: state.selectedValue,
// //                                   hintText: "Locator",
// //                                   onChanged: (value) {
// //                                     if (value != null) {
// //                                       context
// //                                           .read<LocatorListBloc>()
// //                                           .add(LocatorListSelect(selectedValue: value));
// //                                     }
// //                                   },
// //                                   items: state.locatorList,
// //                                   validator: (value) {
// //                                     if (value == null) {
// //                                       return "Please Select Locator";
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                               );
// //                             },
// //                           ),
// //                         ],
// //                       ),
// //                       const SizedBox(height: 10),
// //                       CommonLableWthTextField(
// //                         lableName: "Good Qty",
// //                         focusNode: goodQtyFocusNode,
// //                         textController: goodQtyTextController,
// //                         keyboardType: TextInputType.phone,
// //                         inputFormatters: [
// //                           FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
// //                           NumericalRangeFormatter(
// //                             min: 1.0,
// //                             max: context
// //                                 .watch<VariableStateHandlerCubit<UserBatch>>()
// //                                 .state
// //                                 ?.totalPQty ??
// //                                 0,
// //                           ),
// //                         ],
// //                         validator: (value) {
// //                           if (value == null || value.isEmpty) {
// //                             return "Please Enter Good Quantity";
// //                           }
// //                           if ((num.tryParse(value) ?? 0) <= 0) {
// //                             return "Can't Be Zero";
// //                           }
// //                           return null;
// //                         },
// //                         onChanged: (value) {
// //                           final goodQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
// //                           badQtyTextController.text = "0";
// //                           final badQty = badQtyTextController.text.isEmpty
// //                               ? 0
// //                               : (num.tryParse(badQtyTextController.text) ?? 0);
// //                           quantityTextController.text = (goodQty + badQty).toString();
// //                         },
// //                       ),
// //                       const SizedBox(height: 10),
// //                       CommonLableWthTextField(
// //                         lableName: "Bad Qty",
// //                         focusNode: badQtyFocusNode,
// //                         textController: badQtyTextController,
// //                         keyboardType: TextInputType.phone,
// //                         inputFormatters: [
// //                           FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
// //                           // ✅ allow 0 for bad qty (optional fix; keeps your UI consistent)
// //                           NumericalRangeFormatter(
// //                             min: 0.0,
// //                             max: context
// //                                 .watch<VariableStateHandlerCubit<UserBatch>>()
// //                                 .state
// //                                 ?.totalPQty ??
// //                                 0,
// //                           ),
// //                         ],
// //                         validator: (value) {
// //                           if (value == null || value.isEmpty) {
// //                             return "Please Enter Bad Quantity";
// //                           }
// //                           return null;
// //                         },
// //                         onChanged: (value) {
// //                           final badQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
// //                           final goodQty = goodQtyTextController.text.isEmpty
// //                               ? 0
// //                               : (num.tryParse(goodQtyTextController.text) ?? 0);
// //                           quantityTextController.text = (goodQty + badQty).toString();
// //                         },
// //                       ),
// //                       const SizedBox(height: 10),
// //                       CommonLableWthTextField(
// //                         lableName: "Quantity",
// //                         readOnly: true,
// //                         focusNode: quantityFocusNode,
// //                         textController: quantityTextController,
// //                         keyboardType: TextInputType.phone,
// //                         inputFormatters: [
// //                           FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
// //                         ],
// //                         validator: (value) {
// //                           if (value == null || value.isEmpty) {
// //                             return "Please Enter Quantity";
// //                           }
// //                           return null;
// //                         },
// //                         onChanged: (value) {},
// //                       ),
// //                       const SizedBox(height: 10),
// //                     ],
// //                   ),
// //                 ),
// //                 // ✅ FIXED: Shift section আর ShiftDataSuccess না হলে hide হবে না.
// //                 // API loading/error/reset state-এও dropdown row visible থাকবে.
// //                 BlocBuilder<ShiftDataBloc, ShiftDataState>(
// //                   builder: (context, state) {
// //                     final List<ShiftData> shiftList = state is ShiftDataSuccess
// //                         ? state.shiftList
// //                         : <ShiftData>[];
// //
// //                     return Row(
// //                       children: [
// //                         Expanded(
// //                           flex: 2,
// //                           child: CommonDropdownButton<ShiftData>(
// //                             hintText: state is ShiftDataLoading
// //                                 ? "Loading Shift..."
// //                                 : state is ShiftDataError
// //                                 ? "Shift Load Failed"
// //                                 : "Change Shift",
// //                             value: context
// //                                 .watch<VariableStateHandlerCubit<ShiftData>>()
// //                                 .state,
// //                             items: shiftList,
// //                             onChanged: (value) {
// //                               if (value == null) {
// //                                 return;
// //                               }
// //
// //                               context
// //                                   .read<VariableStateHandlerCubit<ShiftData>>()
// //                                   .update(value);
// //
// //                               // batchShift API-এর FROM_SHIFT এখন numeric range
// //                               // (যেমন 5000, 7001), time string না।
// //                               // তাই এটাকে Change Time field-এ বসাব না।
// //                               timeTextController.clear();
// //                               hrTextController.clear();
// //                             },
// //                           ),
// //                         ),
// //                         const SizedBox(width: 10),
// //                         Expanded(
// //                           child: CommonTextFieldWidget(
// //                             hintText: "Change Time",
// //                             controller: timeTextController,
// //                             readOnly: true,
// //                             textAlign: TextAlign.center,
// //                             onTap: () async {
// //                               try {
// //                                 // Shift select না করলে default current time দিয়ে picker open হবে.
// //                                 TimeOfDay initialTime = TimeOfDay.now();
// //
// //                                 if (timeTextController.text.trim().isNotEmpty) {
// //                                   final parts =
// //                                   timeTextController.text.trim().split(":");
// //
// //                                   if (parts.length == 2) {
// //                                     final hour = int.tryParse(parts[0]);
// //                                     final minute = int.tryParse(parts[1]);
// //
// //                                     if (hour != null &&
// //                                         minute != null &&
// //                                         hour >= 0 &&
// //                                         hour <= 23 &&
// //                                         minute >= 0 &&
// //                                         minute <= 59) {
// //                                       initialTime = TimeOfDay(
// //                                         hour: hour,
// //                                         minute: minute,
// //                                       );
// //                                     }
// //                                   }
// //                                 }
// //
// //                                 final pickedTime = await showTimePicker(
// //                                   context: context,
// //                                   initialTime: initialTime,
// //                                 );
// //
// //                                 if (pickedTime != null && context.mounted) {
// //                                   timeTextController.text =
// //                                   "${pickedTime.hour.toString().padLeft(2, "0")}:${pickedTime.minute.toString().padLeft(2, "0")}";
// //                                 }
// //                               } catch (e) {
// //                                 log(e.toString());
// //                               }
// //                             },
// //                           ),
// //                         ),
// //                         const SizedBox(width: 10),
// //                         Expanded(
// //                           child: CommonTextFieldWidget(
// //                             hintText: "Enter Hr",
// //                             controller: hrTextController,
// //                             focusNode: hrFocusNode,
// //                             textAlign: TextAlign.center,
// //                             inputFormatters: [
// //                               FilteringTextInputFormatter.digitsOnly,
// //                             ],
// //                             onTap: () {},
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   },
// //                 ),
// //                 const SizedBox(height: 5),
// //                 BlocBuilder<VariableStateHandlerCubit<UserBatch>, UserBatch?>(
// //                   builder: (context, state) {
// //                     // Dropdown-এর selected shift listen করছি।
// //                     // User Cat-B select করলে blue card-এও সাথে সাথে Cat-B দেখাবে।
// //                     final selectedShift = context
// //                         .watch<VariableStateHandlerCubit<ShiftData>>()
// //                         .state;
// //
// //                     if (state != null) {
// //                       return Container(
// //                         padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
// //                         decoration: BoxDecoration(
// //                           color: appTheme.primary,
// //                           borderRadius: BorderRadius.circular(5),
// //                         ),
// //                         child: Column(
// //                           children: [
// //                             Row(
// //                               children: [
// //                                 Expanded(
// //                                   child: Row(
// //                                     crossAxisAlignment: CrossAxisAlignment.center,
// //                                     children: [
// //                                       Text(
// //                                         "Shift:",
// //                                         style: textTheme.bodyMedium!.copyWith(
// //                                           color: appTheme.white,
// //                                         ),
// //                                       ),
// //                                       Expanded(
// //                                         child: Text(
// //                                           selectedShift?.shiftName ??
// //                                               state.shiftName ??
// //                                               "",
// //                                           textAlign: TextAlign.right,
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.white,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ),
// //                                 const SizedBox(width: 10),
// //                                 Expanded(
// //                                   child: Row(
// //                                     crossAxisAlignment: CrossAxisAlignment.center,
// //                                     children: [
// //                                       Text(
// //                                         "Man Power:",
// //                                         style: textTheme.bodyMedium!.copyWith(
// //                                           color: appTheme.white,
// //                                         ),
// //                                       ),
// //                                       Expanded(
// //                                         child: Text(
// //                                           state.shiftManPower.toString(),
// //                                           textAlign: TextAlign.right,
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.white,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ),
// //                               ],
// //                             ),
// //                             const SizedBox(height: 10),
// //                             Row(
// //                               children: [
// //                                 Expanded(
// //                                   child: Row(
// //                                     crossAxisAlignment: CrossAxisAlignment.start,
// //                                     children: [
// //                                       Text(
// //                                         "B Qty: ",
// //                                         style: textTheme.bodyMedium!.copyWith(
// //                                           color: appTheme.white,
// //                                         ),
// //                                       ),
// //                                       Expanded(
// //                                         child: Text(
// //                                           state.originalQty.toString(),
// //                                           textAlign: TextAlign.right,
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.white,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ),
// //                                 const SizedBox(width: 10),
// //                                 Expanded(
// //                                   child: Row(
// //                                     crossAxisAlignment: CrossAxisAlignment.start,
// //                                     children: [
// //                                       Text(
// //                                         "M Qty :",
// //                                         style: textTheme.bodyMedium!.copyWith(
// //                                           color: appTheme.white,
// //                                         ),
// //                                       ),
// //                                       Expanded(
// //                                         child: Text(
// //                                           state.totalQty.toString(),
// //                                           textAlign: TextAlign.right,
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.white,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ),
// //                                 const SizedBox(width: 10),
// //                                 Expanded(
// //                                   child: Row(
// //                                     crossAxisAlignment: CrossAxisAlignment.start,
// //                                     children: [
// //                                       Text(
// //                                         "P Qty :",
// //                                         style: textTheme.bodyMedium!.copyWith(
// //                                           color: appTheme.white,
// //                                         ),
// //                                       ),
// //                                       Expanded(
// //                                         child: Text(
// //                                           "${(state.originalQty ?? 0) - (state.totalQty ?? 0)}",
// //                                           textAlign: TextAlign.right,
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.white,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ),
// //                               ],
// //                             ),
// //                           ],
// //                         ),
// //                       );
// //                     }
// //                     return Container();
// //                   },
// //                 ),
// //                 const SizedBox(height: 5),
// //                 BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
// //                   builder: (context, state) {
// //                     return ElevatedButton(
// //                       onPressed: state is UserQrSaveLoading
// //                           ? () {}
// //                           : () {
// //                         if (fromkey.currentState!.validate()) {
// //                           if (_customValidator()) {
// //                             _userQrSave();
// //                           }
// //                         }
// //                       },
// //                       child: Text(
// //                         state is UserQrSaveLoading ? "Saving.." : "Save",
// //                         style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
// //                       ),
// //                     );
// //                   },
// //                 ),
// //                 BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
// //                   builder: (context, state) {
// //                     if (state is! UserQrPrintSuccess) {
// //                       // ✅ List show না হলে search field hide থাকবে
// //                       return const SizedBox.shrink();
// //                     }
// //
// //                     final qrDataList = state.userBatchQrDataList.reversed.toList();
// //
// //                     if (qrDataList.isEmpty) {
// //                       // ✅ Original list empty হলে search field hide থাকবে
// //                       return const SizedBox.shrink();
// //                     }
// //
// //                     final filteredQrDataList = qrSearchText.isEmpty
// //                         ? qrDataList
// //                         : qrDataList.where((data) {
// //                       return _qrSearchableText(data).contains(qrSearchText);
// //                     }).toList();
// //
// //                     return Column(
// //                       children: [
// //                         const SizedBox(height: 10),
// //                         TextField(
// //                           controller: qrSearchController,
// //                           decoration: InputDecoration(
// //                             hintText: "Search Job Order / Item / Locator",
// //                             prefixIcon: const Icon(Icons.search),
// //                             suffixIcon: qrSearchText.isNotEmpty
// //                                 ? IconButton(
// //                               icon: const Icon(Icons.clear),
// //                               onPressed: () {
// //                                 qrSearchController.clear();
// //                                 setState(() {
// //                                   qrSearchText = "";
// //                                 });
// //                               },
// //                             )
// //                                 : null,
// //                             contentPadding: const EdgeInsets.symmetric(
// //                               horizontal: 12,
// //                               vertical: 10,
// //                             ),
// //                             border: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(10),
// //                             ),
// //                             enabledBorder: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(10),
// //                               borderSide: BorderSide(color: appTheme.primary),
// //                             ),
// //                             focusedBorder: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(10),
// //                               borderSide: BorderSide(
// //                                 color: appTheme.primary,
// //                                 width: 1.5,
// //                               ),
// //                             ),
// //                           ),
// //                           onChanged: (value) {
// //                             setState(() {
// //                               qrSearchText = value.trim().toLowerCase();
// //                             });
// //                           },
// //                         ),
// //                         const SizedBox(height: 10),
// //                         SizedBox(
// //                           height: 300,
// //                           child: filteredQrDataList.isEmpty
// //                               ? const Center(
// //                             child: Text(
// //                               "No data found",
// //                               style: TextStyle(
// //                                 fontSize: 16,
// //                                 fontWeight: FontWeight.w600,
// //                               ),
// //                             ),
// //                           )
// //                               : ListView.separated(
// //                             itemCount: filteredQrDataList.length,
// //                             separatorBuilder: (context, index) =>
// //                             const SizedBox(height: 10),
// //                             itemBuilder: (context, index) {
// //                               final userBatchQrData = filteredQrDataList[index];
// //
// //                               return UserQrPrintWidget(
// //                                 userBatchQrData: userBatchQrData,
// //                                 onPressed: () async {
// //                                   final userOrg = context
// //                                       .read<VariableStateHandlerCubit<UserOrg>>()
// //                                       .state!;
// //
// //                                   final bool? isPrinted =
// //                                   await context.pushNamed<bool>(
// //                                     PrintQrScreen.routeName,
// //                                     extra: {
// //                                       "userBatchQrData": userBatchQrData,
// //                                       "userQrPrintBlocCtx": context,
// //                                       "userOrg": userOrg,
// //                                     },
// //                                   );
// //
// //                                   if (!context.mounted) return;
// //
// //                                   if (isPrinted == true) {
// //                                     context.read<UserQrPrintBloc>().add(
// //                                       GetUserQrPrintData(
// //                                         userid: loggedUser.userId,
// //                                         orgid: userOrg.organizationId
// //                                             .toString(),
// //                                       ),
// //                                     );
// //                                   }
// //                                 },
// //                               );
// //                             },
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   },
// //                 ),
// //                 const SizedBox(height: 10),
// //               ],
// //             ),
// //           ),
// //         ),
// //         bottomNavigationBar: const UserDetailsWidget(),
// //       ),
// //     );
// //   }
// // }
//
//
//
// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:go_router/go_router.dart';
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
//   const OpmC49Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-49-SCREEN";
//   static const String routePath = "/OPM-C-49-SCREEN";
//
//   final String fromName;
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
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<PendingJo>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserMachine>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<UserBatch>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<ShiftData>()),
//       ],
//       child: OpmC49ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OpmC49ScreenBody extends StatefulWidget {
//   const OpmC49ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OpmC49ScreenBody> createState() => _OpmC49ScreenBodyState();
// }
//
// class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody> {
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
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<UserQrSaveBloc, UserQrSaveState>(
//       listener: (context, state) {
//         if (state is UserQrSaveSuccess) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             CustomSnackBar.successSnackber(message: "Successfully Added.."),
//           );
//
//           quantityTextController.clear();
//           goodQtyTextController.clear();
//           badQtyTextController.clear();
//           hrTextController.clear();
//           timeTextController.clear();
//
//           final selectedOrg =
//               context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//           context.read<VariableStateHandlerCubit<UserMachine>>().reset();
//           context.read<VariableStateHandlerCubit<UserBatch>>().reset();
//           context.read<VariableStateHandlerCubit<ShiftData>>().reset();
//           context.read<SubInvListBloc>().add(SubInvListDeselect());
//           context.read<LocatorListBloc>().add(LocatorListDeselect());
//
//           // ✅ IMPORTANT: Shift list reset করবো না.
//           // শুধু selected changed shift উপরে reset হয়েছে.
//           // এতে next batch-এ dropdown hide হবে না.
//
//           if (selectedOrg != null) {
//             context.read<UserBasicDataBloc>().add(
//               UserBasicDataGet2(
//                 userId: loggedUser.userId,
//                 orgid: selectedOrg.organizationId?.toString() ?? "",
//                 orgCode: selectedOrg.organizationCode ?? "",
//               ),
//             );
//
//             context.read<UserQrPrintBloc>().add(
//               GetUserQrPrintData(
//                 userid: loggedUser.userId,
//                 orgid: selectedOrg.organizationId?.toString() ?? "", type: 'NO_LOT',
//               ),
//             );
//           }
//         }
//
//         if (state is UserQrSaveError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             CustomSnackBar.errorSnackber(message: state.error.toString()),
//           );
//         }
//       },
//       child: Scaffold(
//         resizeToAvoidBottomInset: false,
//         appBar: CommonAppBar(appBartitle: "oppm49"+widget.fromName),
//         body: SingleChildScrollView(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Column(
//               children: [
//                 const SizedBox(height: 5),
//                 Form(
//                   key: fromkey,
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 15),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: BlocBuilder<UserOrgBloc, UserOrgState>(
//                               builder: (context, state) {
//                                 return CustomDropdownSearch<UserOrg>(
//                                   hintText: "Select Org",
//                                   value: context
//                                       .watch<VariableStateHandlerCubit<UserOrg>>()
//                                       .state,
//                                   enabled: state is UserOrgSuccess
//                                       ? state.userOrg.isNotEmpty
//                                       : false,
//                                   items: state is UserOrgSuccess ? state.userOrg : [],
//                                   onChanged: _onSelectOrg,
//                                 );
//                               },
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//
//                           // ✅ Machine dropdown optional (label updated + null safe onChanged)
//                           Expanded(
//                             child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
//                               builder: (context, state) {
//                                 return CustomDropdownSearch<UserMachine>(
//                                   enabled: state is UserBasicDataSuccess
//                                       ? (state.prodBasicData.userMachineData?.isNotEmpty ??
//                                       false)
//                                       : false,
//                                   value: context
//                                       .watch<VariableStateHandlerCubit<UserMachine>>()
//                                       .state,
//                                   hintText: "Select Machine",
//                                   items: state is UserBasicDataSuccess
//                                       ? (state.prodBasicData.userMachineData ?? [])
//                                       : [],
//                                   onChanged: _onSelectMachine,
//                                 );
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: BlocBuilder<UserBasicDataBloc, UserBasicDataState>(
//                               builder: (context, state) {
//                                 return CustomDropdownSearch<PendingJo>(
//                                   enabled: state is UserBasicDataSuccess
//                                       ? (state.prodBasicData.pendingJoList?.isNotEmpty ??
//                                       false)
//                                       : false,
//                                   value: context
//                                       .watch<VariableStateHandlerCubit<PendingJo>>()
//                                       .state,
//                                   hintText: "Select JO (Optional)",
//                                   onChanged: _onSelectJO,
//                                   items: state is UserBasicDataSuccess
//                                       ? (state.prodBasicData.pendingJoList ?? [])
//                                       : [],
//                                 );
//                               },
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: BlocBuilder<ProdBatchDataBloc, ProdBatchDataState>(
//                               builder: (context, state) {
//                                 return CustomDropdownSearch<UserBatch>(
//                                   enabled: state is ProdBatchDataSuccess
//                                       ? state.prodBatchList.isNotEmpty
//                                       : false,
//                                   value: context
//                                       .watch<VariableStateHandlerCubit<UserBatch>>()
//                                       .state,
//                                   hintText: "Select Batch",
//                                   onChanged: _onSelectBatch,
//                                   items: state is ProdBatchDataSuccess
//                                       ? state.prodBatchList
//                                       : [],
//                                 );
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       Row(
//                         children: [
//                           BlocBuilder<SubInvListBloc, SubInvListState>(
//                             builder: (context, state) {
//                               return Expanded(
//                                 child: CustomDropdownSearch<SubInventory>(
//                                   enabled:
//                                   state.isSuccess ? state.subInvList.isNotEmpty : false,
//                                   value: state.selectedValue,
//                                   hintText: "Sub Inventory",
//                                   onChanged: (value) {
//                                     if (value != null) {
//                                       context.read<LocatorListBloc>().add(LocatorListDeselect());
//                                       context
//                                           .read<SubInvListBloc>()
//                                           .add(SubInvListSelect(selectedValue: value));
//
//                                       context.read<LocatorListBloc>().add(
//                                         LocatorListGet(
//                                           orgId: context
//                                               .read<VariableStateHandlerCubit<UserOrg>>()
//                                               .state!
//                                               .organizationId ??
//                                               0,
//                                           itemId: context
//                                               .read<VariableStateHandlerCubit<UserBatch>>()
//                                               .state!
//                                               .inventoryItemId ??
//                                               0,
//                                           subInvCode: value.secondaryInventory ?? "",
//                                         ),
//                                       );
//                                     }
//                                   },
//                                   items: state.subInvList,
//                                   validator: (value) {
//                                     if (value == null) {
//                                       return "Please Select Sub Inventory";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               );
//                             },
//                           ),
//                           const SizedBox(width: 10),
//                           BlocBuilder<LocatorListBloc, LocatorListState>(
//                             builder: (context, state) {
//                               return Expanded(
//                                 child: CustomDropdownSearch<Locator>(
//                                   enabled: state.isSuccess
//                                       ? state.locatorList.isNotEmpty
//                                       : false,
//                                   value: state.selectedValue,
//                                   hintText: "Locator",
//                                   onChanged: (value) {
//                                     if (value != null) {
//                                       context
//                                           .read<LocatorListBloc>()
//                                           .add(LocatorListSelect(selectedValue: value));
//                                     }
//                                   },
//                                   items: state.locatorList,
//                                   validator: (value) {
//                                     if (value == null) {
//                                       return "Please Select Locator";
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               );
//                             },
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       CommonLableWthTextField(
//                         lableName: "Good Qty",
//                         focusNode: goodQtyFocusNode,
//                         textController: goodQtyTextController,
//                         keyboardType: TextInputType.phone,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                           NumericalRangeFormatter(
//                             min: 1.0,
//                             max: context
//                                 .watch<VariableStateHandlerCubit<UserBatch>>()
//                                 .state
//                                 ?.totalPQty ??
//                                 0,
//                           ),
//                         ],
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter Good Quantity";
//                           }
//                           if ((num.tryParse(value) ?? 0) <= 0) {
//                             return "Can't Be Zero";
//                           }
//                           return null;
//                         },
//                         onChanged: (value) {
//                           final goodQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
//                           badQtyTextController.text = "0";
//                           final badQty = badQtyTextController.text.isEmpty
//                               ? 0
//                               : (num.tryParse(badQtyTextController.text) ?? 0);
//                           quantityTextController.text = (goodQty + badQty).toString();
//                         },
//                       ),
//                       const SizedBox(height: 10),
//                       CommonLableWthTextField(
//                         lableName: "Bad Qty",
//                         focusNode: badQtyFocusNode,
//                         textController: badQtyTextController,
//                         keyboardType: TextInputType.phone,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                           // ✅ allow 0 for bad qty (optional fix; keeps your UI consistent)
//                           NumericalRangeFormatter(
//                             min: 0.0,
//                             max: context
//                                 .watch<VariableStateHandlerCubit<UserBatch>>()
//                                 .state
//                                 ?.totalPQty ??
//                                 0,
//                           ),
//                         ],
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter Bad Quantity";
//                           }
//                           return null;
//                         },
//                         onChanged: (value) {
//                           final badQty = value.isEmpty ? 0 : (num.tryParse(value) ?? 0);
//                           final goodQty = goodQtyTextController.text.isEmpty
//                               ? 0
//                               : (num.tryParse(goodQtyTextController.text) ?? 0);
//                           quantityTextController.text = (goodQty + badQty).toString();
//                         },
//                       ),
//                       const SizedBox(height: 10),
//                       CommonLableWthTextField(
//                         lableName: "Quantity",
//                         readOnly: true,
//                         focusNode: quantityFocusNode,
//                         textController: quantityTextController,
//                         keyboardType: TextInputType.phone,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
//                         ],
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter Quantity";
//                           }
//                           return null;
//                         },
//                         onChanged: (value) {},
//                       ),
//                       const SizedBox(height: 10),
//                     ],
//                   ),
//                 ),
//                 // ✅ FIXED: Shift section আর ShiftDataSuccess না হলে hide হবে না.
//                 // API loading/error/reset state-এও dropdown row visible থাকবে.
//                 BlocBuilder<ShiftDataBloc, ShiftDataState>(
//                   builder: (context, state) {
//                     final List<ShiftData> shiftList = state is ShiftDataSuccess
//                         ? state.shiftList
//                         : <ShiftData>[];
//
//                     return Row(
//                       children: [
//                         Expanded(
//                           flex: 2,
//                           child: CommonDropdownButton<ShiftData>(
//                             hintText: state is ShiftDataLoading
//                                 ? "Loading Shift..."
//                                 : state is ShiftDataError
//                                 ? "Shift Load Failed"
//                                 : "Change Shift",
//                             value: context
//                                 .watch<VariableStateHandlerCubit<ShiftData>>()
//                                 .state,
//                             items: shiftList,
//                             onChanged: (value) {
//                               if (value == null) {
//                                 return;
//                               }
//
//                               context
//                                   .read<VariableStateHandlerCubit<ShiftData>>()
//                                   .update(value);
//
//                               // batchShift API-এর FROM_SHIFT এখন numeric range
//                               // (যেমন 5000, 7001), time string না।
//                               // তাই এটাকে Change Time field-এ বসাব না।
//                               timeTextController.clear();
//                               hrTextController.clear();
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: CommonTextFieldWidget(
//                             hintText: "Change Time",
//                             controller: timeTextController,
//                             readOnly: true,
//                             textAlign: TextAlign.center,
//                             onTap: () async {
//                               try {
//                                 // Shift select না করলে default current time দিয়ে picker open হবে.
//                                 TimeOfDay initialTime = TimeOfDay.now();
//
//                                 if (timeTextController.text.trim().isNotEmpty) {
//                                   final parts =
//                                   timeTextController.text.trim().split(":");
//
//                                   if (parts.length == 2) {
//                                     final hour = int.tryParse(parts[0]);
//                                     final minute = int.tryParse(parts[1]);
//
//                                     if (hour != null &&
//                                         minute != null &&
//                                         hour >= 0 &&
//                                         hour <= 23 &&
//                                         minute >= 0 &&
//                                         minute <= 59) {
//                                       initialTime = TimeOfDay(
//                                         hour: hour,
//                                         minute: minute,
//                                       );
//                                     }
//                                   }
//                                 }
//
//                                 final pickedTime = await showTimePicker(
//                                   context: context,
//                                   initialTime: initialTime,
//                                 );
//
//                                 if (pickedTime != null && context.mounted) {
//                                   timeTextController.text =
//                                   "${pickedTime.hour.toString().padLeft(2, "0")}:${pickedTime.minute.toString().padLeft(2, "0")}";
//                                 }
//                               } catch (e) {
//                                 log(e.toString());
//                               }
//                             },
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: CommonTextFieldWidget(
//                             hintText: "Enter Hr",
//                             controller: hrTextController,
//                             focusNode: hrFocusNode,
//                             textAlign: TextAlign.center,
//                             inputFormatters: [
//                               FilteringTextInputFormatter.digitsOnly,
//                             ],
//                             onTap: () {},
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 5),
//                 BlocBuilder<VariableStateHandlerCubit<UserBatch>, UserBatch?>(
//                   builder: (context, state) {
//                     // Dropdown-এর selected shift listen করছি।
//                     // User Cat-B select করলে blue card-এও সাথে সাথে Cat-B দেখাবে।
//                     final selectedShift = context
//                         .watch<VariableStateHandlerCubit<ShiftData>>()
//                         .state;
//
//                     if (state != null) {
//                       return Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
//                         decoration: BoxDecoration(
//                           color: appTheme.primary,
//                           borderRadius: BorderRadius.circular(5),
//                         ),
//                         child: Column(
//                           children: [
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Row(
//                                     crossAxisAlignment: CrossAxisAlignment.center,
//                                     children: [
//                                       Text(
//                                         "Shift:",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Text(
//                                           selectedShift?.shiftName ??
//                                               state.shiftName ??
//                                               "",
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium!.copyWith(
//                                             color: appTheme.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: Row(
//                                     crossAxisAlignment: CrossAxisAlignment.center,
//                                     children: [
//                                       Text(
//                                         "Man Power:",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Text(
//                                           state.shiftManPower.toString(),
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium!.copyWith(
//                                             color: appTheme.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Row(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         "B Qty: ",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Text(
//                                           state.originalQty.toString(),
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium!.copyWith(
//                                             color: appTheme.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: Row(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         "M Qty :",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Text(
//                                           state.totalQty.toString(),
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium!.copyWith(
//                                             color: appTheme.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: Row(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         "P Qty :",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Expanded(
//                                         child: Text(
//                                           "${(state.originalQty ?? 0) - (state.totalQty ?? 0)}",
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium!.copyWith(
//                                             color: appTheme.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       );
//                     }
//                     return Container();
//                   },
//                 ),
//                 const SizedBox(height: 5),
//                 BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
//                   builder: (context, state) {
//                     return ElevatedButton(
//                       onPressed: state is UserQrSaveLoading
//                           ? () {}
//                           : () {
//                         if (fromkey.currentState!.validate()) {
//                           if (_customValidator()) {
//                             _userQrSave();
//                           }
//                         }
//                       },
//                       child: Text(
//                         state is UserQrSaveLoading ? "Saving.." : "Save",
//                         style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                       ),
//                     );
//                   },
//                 ),
//                 BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
//                   builder: (context, state) {
//                     if (state is! UserQrPrintSuccess) {
//                       // ✅ List show না হলে search field hide থাকবে
//                       return const SizedBox.shrink();
//                     }
//
//                     final qrDataList = state.userBatchQrDataList.reversed.toList();
//
//                     if (qrDataList.isEmpty) {
//                       // ✅ Original list empty হলে search field hide থাকবে
//                       return const SizedBox.shrink();
//                     }
//
//                     final filteredQrDataList = qrSearchText.isEmpty
//                         ? qrDataList
//                         : qrDataList.where((data) {
//                       return _qrSearchableText(data).contains(qrSearchText);
//                     }).toList();
//
//                     return Column(
//                       children: [
//                         const SizedBox(height: 10),
//                         TextField(
//                           controller: qrSearchController,
//                           decoration: InputDecoration(
//                             hintText: "Search Job Order / Item / Locator",
//                             prefixIcon: const Icon(Icons.search),
//                             suffixIcon: qrSearchText.isNotEmpty
//                                 ? IconButton(
//                               icon: const Icon(Icons.clear),
//                               onPressed: () {
//                                 qrSearchController.clear();
//                                 setState(() {
//                                   qrSearchText = "";
//                                 });
//                               },
//                             )
//                                 : null,
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 10,
//                             ),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                               borderSide: BorderSide(color: appTheme.primary),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                               borderSide: BorderSide(
//                                 color: appTheme.primary,
//                                 width: 1.5,
//                               ),
//                             ),
//                           ),
//                           onChanged: (value) {
//                             setState(() {
//                               qrSearchText = value.trim().toLowerCase();
//                             });
//                           },
//                         ),
//                         const SizedBox(height: 10),
//                         SizedBox(
//                           height: 300,
//                           child: filteredQrDataList.isEmpty
//                               ? const Center(
//                             child: Text(
//                               "No data found",
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           )
//                               : ListView.separated(
//                             itemCount: filteredQrDataList.length,
//                             separatorBuilder: (context, index) =>
//                             const SizedBox(height: 10),
//                             itemBuilder: (context, index) {
//                               final userBatchQrData = filteredQrDataList[index];
//
//                               return UserQrPrintWidget(
//                                 userBatchQrData: userBatchQrData,
//                                 onPressed: () async {
//                                   final userOrg = context
//                                       .read<VariableStateHandlerCubit<UserOrg>>()
//                                       .state!;
//
//                                   final bool? isPrinted =
//                                   await context.pushNamed<bool>(
//                                     PrintQrScreen.routeName,
//                                     extra: {
//                                       "userBatchQrData": userBatchQrData,
//                                       "userQrPrintBlocCtx": context,
//                                       "userOrg": userOrg,
//                                       "type": 'NO_LOT',
//                                     },
//                                   );
//
//                                   if (!context.mounted) return;
//
//                                   if (isPrinted == true) {
//                                     context.read<UserQrPrintBloc>().add(
//                                       GetUserQrPrintData(
//                                         userid: loggedUser.userId,
//                                         orgid: userOrg.organizationId
//                                             .toString(), type: 'NO_LOT',
//                                       ),
//                                     );
//                                   }
//                                 },
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 10),
//               ],
//             ),
//           ),
//         ),
//         bottomNavigationBar: const UserDetailsWidget(),
//       ),
//     );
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
import 'package:pran_rfl_erp/app_data/models/locator_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/sub_inv_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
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
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/bloc/user_qr_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_basic_data_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/widgets/user_qr_print_widget.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/user_qr_save_no_lot_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';

// ============================================================================
// LOCAL SHIFT MODEL + BLOC
// Everything related to the Change Shift dropdown is kept in this ONE file.
// Shift list is always loaded directly from the fixed batchShift API.
// ============================================================================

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

  // The API sends FROM_SHIFT / TO_SHIFT as numbers such as 5000, 7000,
  // 7001, 10000 etc. They are intentionally converted to String here.
  // This prevents: type 'int' is not a subtype of type 'String?'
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
  const OpmC49Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-49-SCREEN";
  static const String routePath = "/OPM-C-49-SCREEN";

  final String fromName;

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
      child: OpmC49ScreenBody(fromName: fromName),
    );
  }
}

class OpmC49ScreenBody extends StatefulWidget {
  const OpmC49ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC49ScreenBody> createState() => _OpmC49ScreenBodyState();
}

class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody> {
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

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserQrSaveBloc, UserQrSaveState>(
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

          final selectedOrg =
              context.read<VariableStateHandlerCubit<UserOrg>>().state;

          context.read<VariableStateHandlerCubit<UserMachine>>().reset();
          context.read<VariableStateHandlerCubit<UserBatch>>().reset();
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
                                    onChanged: _onSelectOrg,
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
                                    onChanged: _onSelectJO,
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
                                    onChanged: _onSelectBatch,
                                    items: state is ProdBatchDataSuccess
                                        ? state.prodBatchList
                                        : [],
                                  );
                                },
                              ),
                            ),
                          ],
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
    ); // UserQrSaveBloc listener
  }
}

