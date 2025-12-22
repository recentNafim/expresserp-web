//
// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/core/extentions/extentions.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
//
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
//
// import 'package:pran_rfl_erp/app_data/models/test_task_info.dart';
// import '../../../../../app_data/models/create_sample_response.dart';
//
// /// ✅ enum এখানেই থাকবে
// enum TaskStatusType {
//   pending("Pending"),
//   completed("Completed");
//
//   const TaskStatusType(this.value);
//   final String value;
//
//   @override
//   String toString() => value;
// }
//
// /// ===============================
// /// ✅ Wrapper (Screen এ call হবে)
// /// ===============================
// class TaskWidgetQualityManager extends StatelessWidget {
//   const TaskWidgetQualityManager({
//     super.key,
//     required this.data,
//     required this.index,
//     required this.taskStatusTypeCubit,
//     required this.isDummy,
//     this.onDummyDismiss,
//     this.onRealDismiss,
//   });
//
//   final CreateSampleTaskInfo data;
//   final int index;
//   final VariableStateHandlerCubit<TaskStatusType> taskStatusTypeCubit;
//
//   final bool isDummy;
//   final VoidCallback? onDummyDismiss;
//   final VoidCallback? onRealDismiss;
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(
//       value: taskStatusTypeCubit,
//       child: TaskWidgetQualityManagerContent(
//         data: data,
//         index: index,
//         isDummy: isDummy,
//         onDummyDismiss: onDummyDismiss,
//         onRealDismiss: onRealDismiss,
//       ),
//     );
//   }
// }
//
// /// ===============================
// /// ✅ Main Card Content
// /// ===============================
// class TaskWidgetQualityManagerContent extends StatefulWidget {
//   const TaskWidgetQualityManagerContent({
//     super.key,
//     required this.data,
//     required this.index,
//     required this.isDummy,
//     this.onDummyDismiss,
//     this.onRealDismiss,
//   });
//
//   final CreateSampleTaskInfo data;
//   final int index;
//   final bool isDummy;
//
//   final VoidCallback? onDummyDismiss;
//   final VoidCallback? onRealDismiss;
//
//   @override
//   State<TaskWidgetQualityManagerContent> createState() =>
//       _TaskWidgetQualityManagerContentState();
// }
//
// class _TaskWidgetQualityManagerContentState
//     extends State<TaskWidgetQualityManagerContent> {
//   // ✅ TaskTestsSection state access (value read করার জন্য)
//   final GlobalKey<_TaskTestsSectionState> _testsKey =
//   GlobalKey<_TaskTestsSectionState>();
//
//   // 🎨 UI palette
//   static const double _radius = 14;
//
//   static const Color _accentA = Color(0xFF0EA5A0); // teal
//   static const Color _accentB = Color(0xFF2563EB); // blue
//   static const Color _surface = Color(0xFFF7FAFF); // soft
//   static const Color _surface2 = Color(0xFFFFFFFF); // white
//   static const Color _stroke = Color(0x220EA5A0);
//   static const Color _shadow = Color(0x22000000);
//
//   static const Color _swipeGreenA = Color(0xFF16A34A);
//   static const Color _swipeGreenB = Color(0xFF22C55E);
//
//   TestInputType _mapTypeToInputType(String? t) {
//     final tt = (t ?? "").trim().toUpperCase();
//     switch (tt) {
//       case "R":
//         return TestInputType.range;
//       case "L":
//         return TestInputType.yesNo;
//       case "I":
//       default:
//         return TestInputType.entry;
//     }
//   }
//
//   double? _toDouble(String? v) {
//     if (v == null) return null;
//     final s = v.trim();
//     if (s.isEmpty) return null;
//     return double.tryParse(s);
//   }
//
//   /// ✅ POST: /QC/result_submit?P_TASK_ID=...&P_RESULT=1.5
//   Future<bool> _hitResultSubmitApi({
//     required int taskId,
//     required String result,
//   }) async {
//     debugPrint("+++++++ result_submit enter +++++++++++++++");
//
//     final uri = Uri(
//       scheme: 'https',
//       host: 'ego.rflgroupbd.com',
//       port: 8077,
//       path: '/ords/rpro/QC/result_submit',
//       queryParameters: {
//         'P_TASK_ID': taskId.toString(),
//         'P_RESULT': result.trim(),
//       },
//     );
//
//     try {
//       final res = await http.post(uri).timeout(const Duration(seconds: 25));
//       debugPrint("+++++++ result_submit status: ${res.statusCode} +++++++++++++++");
//       debugPrint("+++++++ result_submit body: ${res.body} +++++++++++++++");
//       return res.statusCode >= 200 && res.statusCode < 300;
//     } catch (e) {
//       debugPrint("result_submit error: $e");
//       return false;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final inputType = _mapTypeToInputType(widget.data.type);
//
//     final testItem = TaskTestItem(
//       testName: widget.data.testName ?? "QC Test",
//       inputType: inputType,
//       minValue: inputType == TestInputType.range ? _toDouble(widget.data.qcMinValue) : null,
//       maxValue: inputType == TestInputType.range ? _toDouble(widget.data.qcMaxValue) : null,
//     );
//
//     final List<TaskTestItem> tests = [testItem];
//
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(_radius),
//       child: Dismissible(
//         key: Key((widget.data.tasksid ?? widget.index).toString()),
//         direction: DismissDirection.startToEnd,
//         dismissThresholds: const {DismissDirection.startToEnd: 0.8},
//
//         /// ✅ FULL FIXED confirmDismiss
//         confirmDismiss: (direction) async {
//           // 1) Confirm dialog
//           final confirm = await showDialog<bool>(
//             context: context,
//             barrierDismissible: false,
//             builder: (ctx) {
//               return AlertDialog(
//                 title: const Text("Are You Sure"),
//                 actions: <Widget>[
//                   TextButton(
//                     child: const Text("Cancel"),
//                     onPressed: () => Navigator.pop(ctx, false),
//                   ),
//                   TextButton(
//                     child: const Text("OK"),
//                     onPressed: () => Navigator.pop(ctx, true), // ✅ MUST be true
//                   ),
//                 ],
//               );
//             },
//           ) ??
//               false;
//
//           if (!confirm) return false;
//
//           // 2) Validate task id
//           final taskId = widget.data.tasksid ?? 0;
//           if (taskId == 0) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Task ID missing!")),
//             );
//             return false;
//           }
//
//           // 3) Read result
//           final raw = _testsKey.currentState?.getPrimaryResultString();
//           final resultValue = (raw ?? "")
//               .trim()
//               .replaceAll(RegExp(r'^"+|"+$'), ''); // ✅ safe
//
//           if (resultValue.isEmpty) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Please enter/select QC result first.")),
//             );
//             return false;
//           }
//
//           // 4) Hit result_submit (must succeed)
//           final apiOk = await _hitResultSubmitApi(
//             taskId: taskId,
//             result: resultValue,
//           );
//
//           if (!mounted) return false;
//
//           if (!apiOk) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Result submit failed! আবার চেষ্টা করো.")),
//             );
//             return false;
//           }
//
//           // 5) ✅ Status (default Completed if not selected)
//           final statusCubit =
//           context.read<VariableStateHandlerCubit<TaskStatusType>>();
//           final status = statusCubit.state ?? TaskStatusType.completed;
//
//           // 6) Logged user
//           final loggedUser =
//               context.read<LoggedUserInfoCubit>().state.userInfoModel;
//           if (loggedUser?.userId == null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("User not found. Please re-login.")),
//             );
//             return false;
//           }
//
//           // 7) Fire TaskSave + ExAuto
//           context.read<TaskSaveBloc>().add(
//             TaskSave(
//               userId: loggedUser!.userId,
//               taskStatus: status.value,
//               taskId: taskId,
//             ),
//           );
//
//           context.read<ExAutoTaskSaveBloc>().add(
//             ExAutoTaskSave(
//               taskId: taskId,
//               vUser: loggedUser.userId,
//               vCustomerPo: widget.data.org ?? "",
//               vJobOrderNo: widget.data.sampleNo ?? "",
//               vStatus: status.value,
//               vAdate: widget.data.taskCreactionDate ?? "",
//               vFdate: widget.data.taskCompletionDate ?? "",
//               vTdate: widget.data.taskStartDate ?? "",
//               vNote: "",
//             ),
//           );
//
//           // 8) Wait for TaskSave result -> return true to dismiss
//           final completer = Completer<bool>();
//           late final StreamSubscription sub;
//
//           sub = context.read<TaskSaveBloc>().stream.listen((state) {
//             if (state is TaskSaveSuccess) {
//               if (!completer.isCompleted) completer.complete(true);
//             } else if (state is TaskSaveError) {
//               if (!completer.isCompleted) completer.complete(false);
//             }
//           });
//
//           bool ok = false;
//           try {
//             ok = await completer.future.timeout(
//               const Duration(seconds: 20),
//               onTimeout: () => false,
//             );
//           } finally {
//             await sub.cancel();
//           }
//
//           if (!mounted) return false;
//
//           if (!ok) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("Task save failed! আবার চেষ্টা করো.")),
//             );
//           }
//
//           return ok; // ✅ true হলে dismiss হবে -> onDismissed trigger হবে
//         },
//
//         onDismissed: (direction) {
//           if (widget.isDummy) return;
//
//           debugPrint("✅ onDismissed fired taskId=${widget.data.tasksid}");
//
//           // ✅ parent list থেকে remove/refresh করবে
//           widget.onRealDismiss?.call();
//
//           // ✅ reset status cubit
//           context.read<VariableStateHandlerCubit<TaskStatusType>>().reset();
//         },
//
//         // ✅ Swipe background
//         background: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//               colors: [_swipeGreenA, _swipeGreenB],
//             ),
//           ),
//           child: Row(
//             children: [
//               const SizedBox(width: 12),
//               Icon(Icons.save_rounded, color: appTheme.white),
//               const SizedBox(width: 8),
//               Text(
//                 "Save",
//                 style: textTheme.bodyMedium!.copyWith(
//                   color: appTheme.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//         /// ✅ FULL Container Card (no placeholder)
//         child: Container(
//           // Gradient frame
//           padding: const EdgeInsets.all(2),
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [_accentA, _accentB],
//             ),
//           ),
//           child: Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: _surface,
//               borderRadius: BorderRadius.circular(_radius - 2),
//               border: Border.all(color: _stroke),
//               boxShadow: const [
//                 BoxShadow(color: _shadow, blurRadius: 10, offset: Offset(0, 4)),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // parent task title
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       begin: Alignment.centerLeft,
//                       end: Alignment.centerRight,
//                       colors: [_accentB, _accentA],
//                     ),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           widget.data.parentTaskName ?? "",
//                           textAlign: TextAlign.center,
//                           style: textTheme.bodyMedium!.copyWith(
//                             color: appTheme.white,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 0.2,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 // Org + Sample No + Status badge
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _infoPill(
//                         title: "Org",
//                         value: _safeText(widget.data.org),
//                       ),
//                     ),
//                     Expanded(
//                       child: _infoPill(
//                         title: "Sample No",
//                         value: _safeText(widget.data.sampleNo),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(999),
//                         color: _getStatusColor(widget.data.taskStatus ?? ""),
//                         boxShadow: const [
//                           BoxShadow(
//                             color: Color(0x1A000000),
//                             blurRadius: 6,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Text(
//                         widget.data.taskStatus ?? "",
//                         style: textTheme.bodySmall!.copyWith(
//                           color: appTheme.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 _kvRow("Department:", widget.data.taskDept ?? ""),
//
//                 Text(
//                   "Standard: Min(${_safeText(widget.data.qcMinValue)})- Max(${_safeText(widget.data.qcMaxValue)})",
//                   style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                 ),
//
//                 if (tests.isNotEmpty) ...[
//                   TaskTestsSection(
//                     key: _testsKey,
//                     tests: tests,
//                     taskId: widget.data.tasksid ?? widget.index,
//                   ),
//                 ],
//
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 4),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       Text(
//                         "Assigned To:",
//                         style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                       ),
//                       const SizedBox(width: 10),
//                       Flexible(
//                         child: Text(
//                           widget.data.assignedTo ?? "",
//                           textAlign: TextAlign.right,
//                           style: const TextStyle(
//                             color: Colors.black,
//                             fontStyle: FontStyle.italic,
//                             fontSize: 15,
//                             fontFamily: 'Poppins',
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ===== helpers =====
//
//   Widget _kvRow(String k, String v) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.start,
//         children: [
//           Text(k, style: textTheme.bodyMedium!.copyWith(color: appTheme.primary)),
//           const SizedBox(width: 10),
//           Flexible(
//             child: Text(
//               v,
//               textAlign: TextAlign.right,
//               style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _safeText(String? v) {
//     final s = (v ?? "").trim();
//     return s.isEmpty ? "-" : s;
//   }
//
//   Widget _infoPill({required String title, required String value}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       decoration: BoxDecoration(
//         color: _surface2,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: _stroke),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x0F000000),
//             blurRadius: 6,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           Text(
//             "$title:",
//             style: textTheme.bodySmall!.copyWith(
//               color: appTheme.primary,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           Text(
//             value,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: textTheme.bodySmall!.copyWith(color: appTheme.primary),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Color _getStatusColor(String taskStatus) {
//     final s = taskStatus.trim().toLowerCase();
//     if (s.contains("complete")) return const Color(0xFF16A34A);
//     if (s.contains("pend")) return const Color(0xFFF59E0B);
//     if (s.contains("progress") || s.contains("running")) {
//       return const Color(0xFF2563EB);
//     }
//     return const Color(0xFF64748B);
//   }
//
//   String _safeFormatDate(String? date) {
//     if (date == null || date.isEmpty) return "";
//     try {
//       return DateTime.parse(date).toFormatedString("dd-MMM-yyyy");
//     } catch (_) {
//       return date;
//     }
//   }
// }
//
// /// ===================
// /// Test section (I/R/L)
// /// ===================
// class TaskTestsSection extends StatefulWidget {
//   const TaskTestsSection({
//     super.key,
//     required this.tests,
//     required this.taskId,
//   });
//
//   final List<TaskTestItem> tests;
//   final int taskId;
//
//   @override
//   State<TaskTestsSection> createState() => _TaskTestsSectionState();
// }
//
// class _TaskTestsSectionState extends State<TaskTestsSection> {
//   late List<TaskTestItem> _tests;
//
//   final Map<int, TextEditingController> _entryCtrls = {};
//   final Map<int, TextEditingController> _rangeMinCtrls = {};
//   final Map<int, TextEditingController> _rangeMaxCtrls = {};
//
//   final Map<int, double?> _rangeMinValues = {};
//   final Map<int, double?> _rangeMaxValues = {};
//   final Map<int, String?> _rangeErrors = {};
//
//   static const Color _panelStroke = Color(0x220EA5A0);
//   static const Color _inputFill = Color(0xFFF8FAFC);
//
//   static const Color _yes = Color(0xFF16A34A);
//   static const Color _yesBg = Color(0xFFECFDF5);
//
//   static const Color _no = Color(0xFFDC2626);
//   static const Color _noBg = Color(0xFFFEF2F2);
//
//   @override
//   void initState() {
//     super.initState();
//     _tests = List<TaskTestItem>.from(widget.tests);
//
//     for (int i = 0; i < _tests.length; i++) {
//       final t = _tests[i];
//
//       if (t.inputType == TestInputType.entry) {
//         _entryCtrls[i] = TextEditingController(text: t.valueEntry ?? "");
//       } else if (t.inputType == TestInputType.range) {
//         _rangeMinCtrls[i] = TextEditingController(text: "");
//         _rangeMaxCtrls[i] = TextEditingController(text: "");
//         _rangeMinValues[i] = null;
//         _rangeMaxValues[i] = null;
//         _rangeErrors[i] = null;
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     for (final c in _entryCtrls.values) {
//       c.dispose();
//     }
//     for (final c in _rangeMinCtrls.values) {
//       c.dispose();
//     }
//     for (final c in _rangeMaxCtrls.values) {
//       c.dispose();
//     }
//     super.dispose();
//   }
//
//   double? _tryParseDouble(String s) {
//     final v = s.trim();
//     if (v.isEmpty) return null;
//     return double.tryParse(v);
//   }
//
//   void _validateRange(int i, TaskTestItem t) {
//     final minIn = _rangeMinValues[i];
//     final maxIn = _rangeMaxValues[i];
//
//     String? err;
//
//     if (minIn != null && maxIn != null && minIn > maxIn) {
//       err = "Min value cannot be greater than Max value";
//     }
//
//     if (err == null && t.minValue != null && minIn != null && minIn < t.minValue!) {
//       err = "Min must be ≥ ${t.minValue}";
//     }
//     if (err == null && t.maxValue != null && maxIn != null && maxIn > t.maxValue!) {
//       err = "Max must be ≤ ${t.maxValue}";
//     }
//
//     setState(() {
//       _rangeErrors[i] = err;
//     });
//   }
//
//   OutlineInputBorder _border(Color c) => OutlineInputBorder(
//     borderRadius: BorderRadius.circular(10),
//     borderSide: BorderSide(color: c, width: 1),
//   );
//
//   /// ✅ Parent will read this for API P_RESULT
//   String? getPrimaryResultString() {
//     if (_tests.isEmpty) return null;
//
//     final t = _tests.first;
//
//     // I => ENTRY
//     if (t.inputType == TestInputType.entry) {
//       final v = (t.valueEntry ?? "").trim();
//       return v.isEmpty ? null : v;
//     }
//
//     // L => YES/NO
//     if (t.inputType == TestInputType.yesNo) {
//       if (t.valueYesNo == null) return null;
//       return t.valueYesNo! ? "Yes" : "No";
//     }
//
//     // R => RANGE
//     if (t.inputType == TestInputType.range) {
//       final minV = _rangeMinValues[0];
//       final maxV = _rangeMaxValues[0];
//
//       if (minV == null && maxV == null) return null;
//       if (minV != null && maxV != null) return "$minV-$maxV";
//       return (minV ?? maxV).toString();
//     }
//
//     return null;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final focusColor = const Color(0xFF2563EB);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SizedBox(height: 6),
//         ..._tests.asMap().entries.map((entry) {
//           final i = entry.key;
//           final t = entry.value;
//
//           return Container(
//             margin: const EdgeInsets.only(bottom: 10),
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: const Color(0x140EA5A0),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: const Color(0x330EA5A0)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   t.testName ?? "",
//                   style: textTheme.bodyMedium!.copyWith(
//                     color: appTheme.primary,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//
//                 // ✅ L => YES/NO
//                 if (t.inputType == TestInputType.yesNo)
//                   Row(
//                     children: [
//                       ChoiceChip(
//                         label: const Text("Yes"),
//                         selected: t.valueYesNo == true,
//                         selectedColor: _yes,
//                         backgroundColor: _yesBg,
//                         labelStyle: TextStyle(
//                           color: t.valueYesNo == true
//                               ? Colors.white
//                               : const Color(0xFF166534),
//                           fontWeight: FontWeight.w600,
//                         ),
//                         onSelected: (selected) {
//                           setState(() {
//                             _tests[i] = t.copyWith(valueYesNo: selected ? true : null);
//                           });
//                         },
//                       ),
//                       const SizedBox(width: 10),
//                       ChoiceChip(
//                         label: const Text("No"),
//                         selected: t.valueYesNo == false,
//                         selectedColor: _no,
//                         backgroundColor: _noBg,
//                         labelStyle: TextStyle(
//                           color: t.valueYesNo == false
//                               ? Colors.white
//                               : const Color(0xFF991B1B),
//                           fontWeight: FontWeight.w600,
//                         ),
//                         onSelected: (selected) {
//                           setState(() {
//                             _tests[i] = t.copyWith(valueYesNo: selected ? false : null);
//                           });
//                         },
//                       ),
//                     ],
//                   ),
//
//                 // ✅ I => ENTRY
//                 if (t.inputType == TestInputType.entry)
//                   SizedBox(
//                     height: 40,
//                     child: TextField(
//                       controller: _entryCtrls[i]!,
//                       maxLines: 1,
//                       textAlignVertical: TextAlignVertical.center,
//                       onChanged: (v) {
//                         setState(() {
//                           _tests[i] = t.copyWith(valueEntry: v);
//                         });
//                       },
//                       decoration: InputDecoration(
//                         isDense: true,
//                         filled: true,
//                         fillColor: _inputFill,
//                         constraints: const BoxConstraints.tightFor(height: 40),
//                         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
//                         border: _border(_panelStroke),
//                         enabledBorder: _border(_panelStroke),
//                         focusedBorder: _border(focusColor),
//                         hintText: "Enter ${t.testName ?? ""}",
//                       ),
//                     ),
//                   ),
//
//                 // ✅ R => RANGE
//                 if (t.inputType == TestInputType.range)
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Allowed Min: ${t.minValue ?? "-"}  |  Allowed Max: ${t.maxValue ?? "-"}",
//                         style: textTheme.bodySmall!.copyWith(color: appTheme.primary),
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextField(
//                               controller: _rangeMinCtrls[i]!,
//                               keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                               onChanged: (v) {
//                                 _rangeMinValues[i] = _tryParseDouble(v);
//                                 _validateRange(i, t);
//                               },
//                               decoration: InputDecoration(
//                                 isDense: true,
//                                 filled: true,
//                                 fillColor: _inputFill,
//                                 border: _border(_panelStroke),
//                                 enabledBorder: _border(_panelStroke),
//                                 focusedBorder: _border(focusColor),
//                                 hintText: "Min value",
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: TextField(
//                               controller: _rangeMaxCtrls[i]!,
//                               keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                               onChanged: (v) {
//                                 _rangeMaxValues[i] = _tryParseDouble(v);
//                                 _validateRange(i, t);
//                               },
//                               decoration: InputDecoration(
//                                 isDense: true,
//                                 filled: true,
//                                 fillColor: _inputFill,
//                                 border: _border(_panelStroke),
//                                 enabledBorder: _border(_panelStroke),
//                                 focusedBorder: _border(focusColor),
//                                 hintText: "Max value",
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       if ((_rangeErrors[i] ?? "").isNotEmpty) ...[
//                         const SizedBox(height: 8),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFFEF2F2),
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(color: const Color(0x33DC2626)),
//                           ),
//                           child: Text(
//                             _rangeErrors[i]!,
//                             style: textTheme.bodySmall!.copyWith(color: const Color(0xFFDC2626)),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//               ],
//             ),
//           );
//         }),
//       ],
//     );
//   }
// }

















import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';

import 'package:pran_rfl_erp/app_data/models/test_task_info.dart';
import '../../../../../app_data/models/create_sample_response.dart';

/// ✅ enum এখানেই থাকবে
enum TaskStatusType {
  pending("Pending"),
  completed("Completed");

  const TaskStatusType(this.value);
  final String value;

  @override
  String toString() => value;
}

/// ===============================
/// ✅ Wrapper (Screen এ call হবে)
/// ===============================
class TaskWidgetQualityManager extends StatelessWidget {
  const TaskWidgetQualityManager({
    super.key,
    required this.data,
    required this.index,
    required this.taskStatusTypeCubit,
    required this.onDismissed, // ✅ parent list থেকে remove/refresh করবে
  });

  final CreateSampleTaskInfo data;
  final int index;
  final VariableStateHandlerCubit<TaskStatusType> taskStatusTypeCubit;

  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: taskStatusTypeCubit,
      child: TaskWidgetQualityManagerContent(
        data: data,
        index: index,
        onDismissed: onDismissed,
      ),
    );
  }
}

/// ===============================
/// ✅ Main Card Content
/// ===============================
class TaskWidgetQualityManagerContent extends StatefulWidget {
  const TaskWidgetQualityManagerContent({
    super.key,
    required this.data,
    required this.index,
    required this.onDismissed,
  });

  final CreateSampleTaskInfo data;
  final int index;

  final VoidCallback onDismissed;

  @override
  State<TaskWidgetQualityManagerContent> createState() =>
      _TaskWidgetQualityManagerContentState();
}

class _TaskWidgetQualityManagerContentState
    extends State<TaskWidgetQualityManagerContent> {
  // ✅ TaskTestsSection state access (value read করার জন্য)
  final GlobalKey<_TaskTestsSectionState> _testsKey =
  GlobalKey<_TaskTestsSectionState>();

  // 🎨 UI palette
  static const double _radius = 14;

  static const Color _accentA = Color(0xFF0EA5A0); // teal
  static const Color _accentB = Color(0xFF2563EB); // blue
  static const Color _surface = Color(0xFFF7FAFF); // soft
  static const Color _surface2 = Color(0xFFFFFFFF); // white
  static const Color _stroke = Color(0x220EA5A0);
  static const Color _shadow = Color(0x22000000);

  static const Color _swipeGreenA = Color(0xFF16A34A);
  static const Color _swipeGreenB = Color(0xFF22C55E);

  TestInputType _mapTypeToInputType(String? t) {
    final tt = (t ?? "").trim().toUpperCase();
    switch (tt) {
      case "R":
        return TestInputType.range;
      case "L":
        return TestInputType.yesNo;
      case "I":
      default:
        return TestInputType.entry;
    }
  }

  double? _toDouble(String? v) {
    if (v == null) return null;
    final s = v.trim();
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }

  /// ✅ POST: /QC/result_submit?P_TASK_ID=...&P_RESULT=1.5
  Future<bool> _hitResultSubmitApi({
    required int taskId,
    required String result,
  }) async {
    final uri = Uri(
      scheme: 'https',
      host: 'ego.rflgroupbd.com',
      port: 8077,
      path: '/ords/rpro/QC/result_submit',
      queryParameters: {
        'P_TASK_ID': taskId.toString(),
        'P_RESULT': result.trim(),
      },
    );

    try {
      final res = await http.post(uri).timeout(const Duration(seconds: 25));
      debugPrint("result_submit status: ${res.statusCode}");
      debugPrint("result_submit body: ${res.body}");
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (e) {
      debugPrint("result_submit error: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputType = _mapTypeToInputType(widget.data.type);

    final testItem = TaskTestItem(
      testName: widget.data.testName ?? "QC Test",
      inputType: inputType,
      minValue: inputType == TestInputType.range
          ? _toDouble(widget.data.qcMinValue)
          : null,
      maxValue: inputType == TestInputType.range
          ? _toDouble(widget.data.qcMaxValue)
          : null,
    );

    final List<TaskTestItem> tests = [testItem];

    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: Dismissible(
        key: Key((widget.data.tasksid ?? widget.index).toString()),
        direction: DismissDirection.startToEnd,
        dismissThresholds: const {DismissDirection.startToEnd: 0.8},

        /// ✅ confirmDismiss: input empty হলে swipe (dismiss) হবে না
        confirmDismiss: (direction) async {
          // 1) Validate task id
          final taskId = widget.data.tasksid ?? 0;
          if (taskId == 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Task ID missing!")),
            );
            return false;
          }

          // 2) MUST have at least one input
          final hasInput =
              _testsKey.currentState?.hasAnyInputProvided() ?? false;
          if (!hasInput) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content:
                Text("Please enter/select at least one QC result first."),
              ),
            );
            return false;
          }

          // 3) Range error থাকলে dismiss বন্ধ
          final hasError =
              _testsKey.currentState?.hasAnyValidationError() ?? false;
          if (hasError) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Please fix range input errors first.")),
            );
            return false;
          }

          // 4) Confirm dialog
          final confirm = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) {
              return AlertDialog(
                title: const Text("Are You Sure"),
                actions: <Widget>[
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(ctx, false),
                  ),
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                ],
              );
            },
          ) ??
              false;

          if (!confirm) return false;

          // 5) Read primary result
          final raw = _testsKey.currentState?.getPrimaryResultString();
          final resultValue = (raw ?? "")
              .trim()
              .replaceAll(RegExp(r'^"+|"+$'), ''); // safe

          if (resultValue.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Please enter/select QC result first.")),
            );
            return false;
          }

          // 6) Hit result_submit (must succeed)
          final apiOk = await _hitResultSubmitApi(
            taskId: taskId,
            result: resultValue,
          );

          if (!mounted) return false;

          if (!apiOk) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Result submit failed! আবার চেষ্টা করো.")),
            );
            return false;
          }

          // 7) ✅ Status (default Completed if not selected)
          final statusCubit =
          context.read<VariableStateHandlerCubit<TaskStatusType>>();
          final status = statusCubit.state ?? TaskStatusType.completed;

          // 8) Logged user
          final loggedUser =
              context.read<LoggedUserInfoCubit>().state.userInfoModel;
          if (loggedUser?.userId == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("User not found. Please re-login.")),
            );
            return false;
          }

          // 9) Fire TaskSave + ExAuto
          context.read<TaskSaveBloc>().add(
            TaskSave(
              userId: loggedUser!.userId,
              taskStatus: status.value,
              taskId: taskId,
            ),
          );

          context.read<ExAutoTaskSaveBloc>().add(
            ExAutoTaskSave(
              taskId: taskId,
              vUser: loggedUser.userId,
              vCustomerPo: widget.data.org ?? "",
              vJobOrderNo: widget.data.sampleNo ?? "",
              vStatus: status.value,
              vAdate: widget.data.taskCreactionDate ?? "",
              vFdate: widget.data.taskCompletionDate ?? "",
              vTdate: widget.data.taskStartDate ?? "",
              vNote: "",
            ),
          );

          // 10) Wait for TaskSave result -> return true to dismiss
          final completer = Completer<bool>();
          late final StreamSubscription sub;

          sub = context.read<TaskSaveBloc>().stream.listen((state) {
            if (state is TaskSaveSuccess) {
              if (!completer.isCompleted) completer.complete(true);
            } else if (state is TaskSaveError) {
              if (!completer.isCompleted) completer.complete(false);
            }
          });

          bool ok = false;
          try {
            ok = await completer.future.timeout(
              const Duration(seconds: 20),
              onTimeout: () => false,
            );
          } finally {
            await sub.cancel();
          }

          if (!mounted) return false;

          if (!ok) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Task save failed! আবার চেষ্টা করো.")),
            );
          }

          return ok; // ✅ true হলে dismiss হবে -> onDismissed trigger হবে
        },

        onDismissed: (direction) {
          debugPrint("✅ onDismissed fired taskId=${widget.data.tasksid}");

          // ✅ parent list থেকে remove/refresh করবে
          widget.onDismissed.call();

          // ✅ reset status cubit
          context.read<VariableStateHandlerCubit<TaskStatusType>>().reset();
        },

        // ✅ Swipe background
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_swipeGreenA, _swipeGreenB],
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.save_rounded, color: appTheme.white),
              const SizedBox(width: 8),
              Text(
                "Save",
                style: textTheme.bodyMedium!.copyWith(
                  color: appTheme.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_accentA, _accentB],
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(_radius - 2),
              border: Border.all(color: _stroke),
              boxShadow: const [
                BoxShadow(color: _shadow, blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // parent task title
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [_accentB, _accentA],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.data.parentTaskName ?? "",
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium!.copyWith(
                            color: appTheme.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Org + Sample No + Status badge
                Row(
                  children: [
                    Expanded(
                      child: _infoPill(
                        title: "Org",
                        value: _safeText(widget.data.org),
                      ),
                    ),
                    Expanded(
                      child: _infoPill(
                        title: "Sample No",
                        value: _safeText(widget.data.sampleNo),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: _getStatusColor(widget.data.taskStatus ?? ""),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        widget.data.taskStatus ?? "",
                        style: textTheme.bodySmall!.copyWith(
                          color: appTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _kvRow("Department:", widget.data.taskDept ?? ""),

                Text(
                  "Standard: Min(${_safeText(widget.data.qcMinValue)})- Max(${_safeText(widget.data.qcMaxValue)})",
                  style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
                ),

                if (tests.isNotEmpty) ...[
                  TaskTestsSection(
                    key: _testsKey,
                    tests: tests,
                    taskId: widget.data.tasksid ?? widget.index,
                  ),
                ],

                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Assigned To:",
                        style: textTheme.bodyMedium!
                            .copyWith(color: appTheme.primary),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          widget.data.assignedTo ?? "",
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.black,
                            fontStyle: FontStyle.italic,
                            fontSize: 15,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== helpers =====

  Widget _kvRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(k, style: textTheme.bodyMedium!.copyWith(color: appTheme.primary)),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  String _safeText(String? v) {
    final s = (v ?? "").trim();
    return s.isEmpty ? "-" : s;
  }

  Widget _infoPill({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _stroke),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            "$title:",
            style: textTheme.bodySmall!.copyWith(
              color: appTheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall!.copyWith(color: appTheme.primary),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String taskStatus) {
    final s = taskStatus.trim().toLowerCase();
    if (s.contains("complete")) return const Color(0xFF16A34A);
    if (s.contains("pend")) return const Color(0xFFF59E0B);
    if (s.contains("progress") || s.contains("running")) {
      return const Color(0xFF2563EB);
    }
    return const Color(0xFF64748B);
  }

  String _safeFormatDate(String? date) {
    if (date == null || date.isEmpty) return "";
    try {
      return DateTime.parse(date).toFormatedString("dd-MMM-yyyy");
    } catch (_) {
      return date;
    }
  }
}

/// ===================
/// Test section (I/R/L)
/// ===================
class TaskTestsSection extends StatefulWidget {
  const TaskTestsSection({
    super.key,
    required this.tests,
    required this.taskId,
  });

  final List<TaskTestItem> tests;
  final int taskId;

  @override
  State<TaskTestsSection> createState() => _TaskTestsSectionState();
}

class _TaskTestsSectionState extends State<TaskTestsSection> {
  late List<TaskTestItem> _tests;

  final Map<int, TextEditingController> _entryCtrls = {};
  final Map<int, TextEditingController> _rangeMinCtrls = {};
  final Map<int, TextEditingController> _rangeMaxCtrls = {};

  final Map<int, double?> _rangeMinValues = {};
  final Map<int, double?> _rangeMaxValues = {};
  final Map<int, String?> _rangeErrors = {};

  static const Color _panelStroke = Color(0x220EA5A0);
  static const Color _inputFill = Color(0xFFF8FAFC);

  static const Color _yes = Color(0xFF16A34A);
  static const Color _yesBg = Color(0xFFECFDF5);

  static const Color _no = Color(0xFFDC2626);
  static const Color _noBg = Color(0xFFFEF2F2);

  @override
  void initState() {
    super.initState();
    _tests = List<TaskTestItem>.from(widget.tests);

    for (int i = 0; i < _tests.length; i++) {
      final t = _tests[i];

      if (t.inputType == TestInputType.entry) {
        _entryCtrls[i] = TextEditingController(text: t.valueEntry ?? "");
      } else if (t.inputType == TestInputType.range) {
        _rangeMinCtrls[i] = TextEditingController(text: "");
        _rangeMaxCtrls[i] = TextEditingController(text: "");
        _rangeMinValues[i] = null;
        _rangeMaxValues[i] = null;
        _rangeErrors[i] = null;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _entryCtrls.values) {
      c.dispose();
    }
    for (final c in _rangeMinCtrls.values) {
      c.dispose();
    }
    for (final c in _rangeMaxCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _tryParseDouble(String s) {
    final v = s.trim();
    if (v.isEmpty) return null;
    return double.tryParse(v);
  }

  void _validateRange(int i, TaskTestItem t) {
    final minIn = _rangeMinValues[i];
    final maxIn = _rangeMaxValues[i];

    String? err;

    if (minIn != null && maxIn != null && minIn > maxIn) {
      err = "Min value cannot be greater than Max value";
    }

    if (err == null && t.minValue != null && minIn != null && minIn < t.minValue!) {
      err = "Min must be ≥ ${t.minValue}";
    }
    if (err == null && t.maxValue != null && maxIn != null && maxIn > t.maxValue!) {
      err = "Max must be ≤ ${t.maxValue}";
    }

    setState(() {
      _rangeErrors[i] = err;
    });
  }

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: c, width: 1),
  );

  /// ✅ At least one input given কিনা
  bool hasAnyInputProvided() {
    if (_tests.isEmpty) return false;

    for (int i = 0; i < _tests.length; i++) {
      final t = _tests[i];

      if (t.inputType == TestInputType.entry) {
        final v = (_entryCtrls[i]?.text ?? "").trim();
        if (v.isNotEmpty) return true;
      }

      if (t.inputType == TestInputType.yesNo) {
        if (t.valueYesNo != null) return true;
      }

      if (t.inputType == TestInputType.range) {
        final minV = _rangeMinValues[i];
        final maxV = _rangeMaxValues[i];
        if (minV != null || maxV != null) return true;
      }
    }

    return false;
  }

  /// ✅ Range validation error থাকলে true
  bool hasAnyValidationError() {
    return _rangeErrors.values.any((e) => (e ?? "").trim().isNotEmpty);
  }

  /// ✅ Parent will read this for API P_RESULT
  String? getPrimaryResultString() {
    if (_tests.isEmpty) return null;

    final t = _tests.first;

    // I => ENTRY
    if (t.inputType == TestInputType.entry) {
      final v = (_entryCtrls[0]?.text ?? "").trim();
      return v.isEmpty ? null : v;
    }

    // L => YES/NO
    if (t.inputType == TestInputType.yesNo) {
      if (t.valueYesNo == null) return null;
      return t.valueYesNo! ? "Yes" : "No";
    }

    // R => RANGE
    if (t.inputType == TestInputType.range) {
      final minV = _rangeMinValues[0];
      final maxV = _rangeMaxValues[0];

      if (minV == null && maxV == null) return null;
      if (minV != null && maxV != null) return "$minV-$maxV";
      return (minV ?? maxV).toString();
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final focusColor = const Color(0xFF2563EB);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        ..._tests.asMap().entries.map((entry) {
          final i = entry.key;
          final t = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x140EA5A0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x330EA5A0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.testName ?? "",
                  style: textTheme.bodyMedium!.copyWith(
                    color: appTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // ✅ L => YES/NO
                if (t.inputType == TestInputType.yesNo)
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text("Yes"),
                        selected: t.valueYesNo == true,
                        selectedColor: _yes,
                        backgroundColor: _yesBg,
                        labelStyle: TextStyle(
                          color: t.valueYesNo == true
                              ? Colors.white
                              : const Color(0xFF166534),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _tests[i] =
                                t.copyWith(valueYesNo: selected ? true : null);
                          });
                        },
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text("No"),
                        selected: t.valueYesNo == false,
                        selectedColor: _no,
                        backgroundColor: _noBg,
                        labelStyle: TextStyle(
                          color: t.valueYesNo == false
                              ? Colors.white
                              : const Color(0xFF991B1B),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _tests[i] =
                                t.copyWith(valueYesNo: selected ? false : null);
                          });
                        },
                      ),
                    ],
                  ),

                // ✅ I => ENTRY
                if (t.inputType == TestInputType.entry)
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: _entryCtrls[i]!,
                      maxLines: 1,
                      textAlignVertical: TextAlignVertical.center,
                      onChanged: (v) {
                        setState(() {
                          _tests[i] = t.copyWith(valueEntry: v);
                        });
                      },
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: _inputFill,
                        constraints: const BoxConstraints.tightFor(height: 40),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 0),
                        border: _border(_panelStroke),
                        enabledBorder: _border(_panelStroke),
                        focusedBorder: _border(focusColor),
                        hintText: "Enter ${t.testName ?? ""}",
                      ),
                    ),
                  ),

                // ✅ R => RANGE
                if (t.inputType == TestInputType.range)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Allowed Min: ${t.minValue ?? "-"}  |  Allowed Max: ${t.maxValue ?? "-"}",
                        style: textTheme.bodySmall!
                            .copyWith(color: appTheme.primary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _rangeMinCtrls[i]!,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (v) {
                                _rangeMinValues[i] = _tryParseDouble(v);
                                _validateRange(i, t);
                              },
                              decoration: InputDecoration(
                                isDense: true,
                                filled: true,
                                fillColor: _inputFill,
                                border: _border(_panelStroke),
                                enabledBorder: _border(_panelStroke),
                                focusedBorder: _border(focusColor),
                                hintText: "Min value",
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _rangeMaxCtrls[i]!,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (v) {
                                _rangeMaxValues[i] = _tryParseDouble(v);
                                _validateRange(i, t);
                              },
                              decoration: InputDecoration(
                                isDense: true,
                                filled: true,
                                fillColor: _inputFill,
                                border: _border(_panelStroke),
                                enabledBorder: _border(_panelStroke),
                                focusedBorder: _border(focusColor),
                                hintText: "Max value",
                              ),
                            ),
                          ),
                        ],
                      ),
                      if ((_rangeErrors[i] ?? "").isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border:
                            Border.all(color: const Color(0x33DC2626)),
                          ),
                          child: Text(
                            _rangeErrors[i]!,
                            style: textTheme.bodySmall!
                                .copyWith(color: const Color(0xFFDC2626)),
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}










