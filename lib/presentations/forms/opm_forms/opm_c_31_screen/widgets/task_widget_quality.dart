//
//
//
//
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';

import '../opm_c_31_screen.dart';

// ✅ TestTaskInfo + TaskTestItem + TestInputType
import 'package:pran_rfl_erp/app_data/models/test_task_info.dart';

// ✅ CreateSampleTaskInfo model
import 'package:pran_rfl_erp/app_data/models/create_sample_response.dart';
//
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
//
//   /// dummy হলে parent থেকে remove করার callback
//   final VoidCallback? onDummyDismiss;
//
//   /// real list (API) হলে parent থেকে remove করার callback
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
// class TaskWidgetQualityManagerContent extends StatelessWidget {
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
//   @override
//   Widget build(BuildContext context) {
//     // ✅ CreateSampleTaskInfo থেকে ১টা test item বানাচ্ছি
//     final inputType = _mapTypeToInputType(data.type);
//
//     final testItem = TaskTestItem(
//       testName: data.testName ?? "QC Test",
//       inputType: inputType,
//       minValue: inputType == TestInputType.range ? _toDouble(data.qcMinValue) : null,
//       maxValue: inputType == TestInputType.range ? _toDouble(data.qcMaxValue) : null,
//     );
//
//     final List<TaskTestItem> tests = [testItem];
//
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(10),
//       child: Dismissible(
//         key: Key((data.tasksid ?? index).toString()),
//         direction: DismissDirection.startToEnd,
//
//         // context.watch<VariableStateHandlerCubit<TaskStatusType>>().state != null
//         //     ? DismissDirection.startToEnd
//         //     : DismissDirection.none,
//         dismissThresholds: const {DismissDirection.startToEnd: 0.8},
//
//         confirmDismiss: (direction) async {
//           // 1️⃣ Dummy: শুধু remove
//           if (isDummy) {
//             final result = await showDialog<bool>(
//               context: context,
//               barrierDismissible: false,
//               builder: (BuildContext context) {
//                 return AlertDialog(
//                   title: const Text("Are You Sure"),
//                   actions: <Widget>[
//                     TextButton(
//                       child: const Text("Cancel"),
//                       onPressed: () => Navigator.pop(context, false),
//                     ),
//                     TextButton(
//                       child: const Text("OK"),
//                       onPressed: () => Navigator.pop(context, true),
//                     ),
//                   ],
//                 );
//               },
//             ) ??
//                 false;
//
//             if (result) onDummyDismiss?.call();
//             return result;
//           }
//
//           // 2️⃣ Real: save via blocs
//           final confirm = await showDialog<bool>(
//             context: context,
//             barrierDismissible: false,
//             builder: (BuildContext context) {
//               return AlertDialog(
//                 title: const Text("Are You Sure"),
//                 actions: <Widget>[
//                   TextButton(
//                     child: const Text("Cancel"),
//                     onPressed: () => Navigator.pop(context, false),
//                   ),
//                   TextButton(
//                     child: const Text("OK"),
//                     onPressed: () => Navigator.pop(context, true),
//                   ),
//                 ],
//               );
//             },
//           ) ??
//               false;
//
//           if (!confirm || !context.mounted) return false;
//
//           final status = context.read<VariableStateHandlerCubit<TaskStatusType>>().state;
//           if (status == null) return false;
//
//           final loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//           // ✅ main task update
//           context.read<TaskSaveBloc>().add(
//             TaskSave(
//               userId: loggedUser.userId,
//               taskStatus: status.value,
//               taskId: data.tasksid ?? 0,
//             ),
//           );
//
//           // ✅ extra auto save (field mapping: org/sampleNo)
//           context.read<ExAutoTaskSaveBloc>().add(
//             ExAutoTaskSave(
//               taskId: data.tasksid ?? 0,
//               vUser: loggedUser.userId,
//               vCustomerPo: data.org ?? "",
//               vJobOrderNo: data.sampleNo ?? "",
//               vStatus: status.value,
//               vAdate: data.taskCreactionDate ?? "",
//               vFdate: data.taskCompletionDate ?? "",
//               vTdate: data.taskStartDate ?? "",
//               vNote: "",
//             ),
//           );
//
//           final completer = Completer<bool>();
//           final subscription = context.read<TaskSaveBloc>().stream.listen((state) {
//             if (state is TaskSaveSuccess) {
//               completer.complete(true);
//             } else if (state is TaskSaveError) {
//               completer.complete(false);
//             }
//           });
//
//           final isSuccess = await completer.future;
//           await subscription.cancel();
//           return isSuccess;
//         },
//
//         onDismissed: (direction) {
//           if (isDummy) return;
//
//           // ✅ এখন TaskInfoBloc নাই, parent list থেকে remove করবে
//           onRealDismiss?.call();
//
//           context.read<VariableStateHandlerCubit<TaskStatusType>>().reset();
//         },
//
//         background: Container(
//           decoration: const BoxDecoration(
//             color: Color.fromARGB(255, 106, 165, 66),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               const SizedBox(width: 10),
//               Icon(Icons.save, color: appTheme.white),
//             ],
//           ),
//         ),
//
//         child: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//               colors: [
//                 Color.fromARGB(255, 106, 165, 66),
//                 Color.fromARGB(255, 106, 165, 66),
//               ],
//             ),
//           ),
//           child: Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: Colors.blue.shade100,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // parent task title
//                 Container(
//                   padding: const EdgeInsets.all(3),
//                   decoration: BoxDecoration(
//                     color: appTheme.tertiary,
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           data.parentTaskName ?? "",
//                           textAlign: TextAlign.center,
//                           style: textTheme.bodyMedium!.copyWith(
//                             color: appTheme.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 6),
//
//                 // Org + Sample No
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _infoPill(title: "Org", value: _safeText(data.org)),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: _infoPill(title: "Sample No", value: _safeText(data.sampleNo)),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 6),
//
//                 // status badge
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const SizedBox(width: 10),
//                     Flexible(
//                       child: Container(
//                         padding: const EdgeInsets.all(5),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10),
//                           color: _getStatusColor(data.taskStatus ?? ""),
//                         ),
//                         child: Text(
//                           data.taskStatus ?? "",
//                           style: textTheme.bodyMedium!.copyWith(
//                             color: appTheme.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 6),
//
//                 // Test Name
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       "Test Name:",
//                       style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                     ),
//                     Flexible(
//                       child: Text(
//                         data.testName ?? "",
//                         style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 // Department
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       "Department:",
//                       style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                     ),
//                     Flexible(
//                       child: Text(
//                         data.taskDept ?? "",
//                         style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 // Assigned
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       "Assigned To:",
//                       style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                     ),
//                     Flexible(
//                       child: Text(
//                         data.assignedTo ?? "",
//                         style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 6),
//
//                 // Dates
//                 // Table(
//                 //   textDirection: TextDirection.ltr,
//                 //   defaultVerticalAlignment: TableCellVerticalAlignment.middle,
//                 //   border: TableBorder.all(width: 1, color: Colors.black),
//                 //   children: [
//                 //     TableRow(
//                 //       decoration: const BoxDecoration(color: Color.fromARGB(255, 163, 176, 214)),
//                 //       children: [
//                 //         const Padding(
//                 //           padding: EdgeInsets.all(5.0),
//                 //           child: Text("Max Value"),
//                 //         ),
//                 //         Padding(
//                 //           padding: const EdgeInsets.all(5.0),
//                 //           child: Text(_safeFormatDate(data.qcMaxValue), style: textTheme.bodyMedium),
//                 //         ),
//                 //       ],
//                 //     ),
//                 //     TableRow(
//                 //       decoration: const BoxDecoration(color: Color.fromARGB(255, 120, 139, 207)),
//                 //       children: [
//                 //         const Padding(
//                 //           padding: EdgeInsets.all(5.0),
//                 //           child: Text("Min Value"),
//                 //         ),
//                 //         Padding(
//                 //           padding: const EdgeInsets.all(5.0),
//                 //           child: Text(_safeFormatDate(data.qcMinValue), style: textTheme.bodyMedium),
//                 //         ),
//                 //       ],
//                 //     ),
//                 //   ],
//                 // ),
//
//                 Text("Max(${_safeFormatDate(data.qcMaxValue)}) - Min(${_safeFormatDate(data.qcMinValue)})", style: textTheme.bodyMedium),
//
//
//
//
//                 // Tests UI (I/R/L)
//                 if (tests.isNotEmpty) ...[
//                   const SizedBox(height: 8),
//                   TaskTestsSection(
//                     tests: tests,
//                     taskId: data.tasksid ?? index,
//                   ),
//                 ],
//
//                 const SizedBox(height: 8),
//
//                 // Change Status
//                 // Row(
//                 //   children: [
//                 //     Expanded(
//                 //       child: CommonDropdownButton<TaskStatusType>(
//                 //         value: context.watch<VariableStateHandlerCubit<TaskStatusType>>().state,
//                 //         onChanged: (value) {
//                 //           if (value != null) {
//                 //             context.read<VariableStateHandlerCubit<TaskStatusType>>().update(value);
//                 //           }
//                 //         },
//                 //         hintText: "Change Status",
//                 //         items: TaskStatusType.values,
//                 //       ),
//                 //     ),
//                 //   ],
//                 // ),
//
//
//
//
//
//
//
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
//   String _safeText(String? v) {
//     final s = (v ?? "").trim();
//     return s.isEmpty ? "-" : s;
//   }
//
//   Widget _infoPill({required String title, required String value}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.black12),
//       ),
//       child: Row(
//         children: [
//           Text(
//             "$title: ",
//             style: textTheme.bodySmall!.copyWith(
//               color: appTheme.primary,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: textTheme.bodySmall!.copyWith(color: appTheme.primary),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Color _getStatusColor(String taskStatus) {
//     if (taskStatus == "Completed") return Colors.green;
//     if (taskStatus == "Pending") return Colors.pink.shade500;
//     return Colors.pink.shade500;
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
//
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
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SizedBox(height: 6),
//
//         ..._tests.asMap().entries.map((entry) {
//           final i = entry.key;
//           final t = entry.value;
//
//           return Container(
//             margin: const EdgeInsets.only(bottom: 8),
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: Colors.blue.shade100,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.black, width: 1),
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
//                 const SizedBox(height: 6),
//
//                 // ✅ L => YES/NO (optional clear)
//                 if (t.inputType == TestInputType.yesNo)
//                   Row(
//                     children: [
//                       ChoiceChip(
//                         label: const Text("Yes"),
//                         selected: t.valueYesNo == true,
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
//                   TextField(
//                     controller: _entryCtrls[i]!,
//                     onChanged: (v) {
//                       setState(() {
//                         _tests[i] = t.copyWith(valueEntry: v);
//                       });
//                     },
//                     decoration:  InputDecoration(
//                       isDense: true,
//                       border: OutlineInputBorder(),
//                       hintText: "Enter ${t.testName ?? ""}",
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
//                       const SizedBox(height: 6),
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
//                               decoration: const InputDecoration(
//                                 isDense: true,
//                                 border: OutlineInputBorder(),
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
//                               decoration: const InputDecoration(
//                                 isDense: true,
//                                 border: OutlineInputBorder(),
//                                 hintText: "Max value",
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       if ((_rangeErrors[i] ?? "").isNotEmpty) ...[
//                         const SizedBox(height: 6),
//                         Text(
//                           _rangeErrors[i]!,
//                           style: textTheme.bodySmall!.copyWith(color: Colors.red),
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















/// ✅ এখানেই enum রাখো
/// ⚠️ Screen file থেকে enum টা remove করো (duplicate থাকলে mismatch হবে)
enum TaskStatusType {
  pending("Pending"),
  completed("Completed");

  const TaskStatusType(this.value);
  final String value;

  @override
  String toString() => value;
}

/// ===============================
/// ✅ Wrapper (এইটাই তোমার Screen এ call হবে)
/// ===============================
class TaskWidgetQualityManager extends StatelessWidget {
  const TaskWidgetQualityManager({
    super.key,
    required this.data,
    required this.index,
    required this.taskStatusTypeCubit,
    required this.isDummy,
    this.onDummyDismiss,
    this.onRealDismiss,
  });

  final CreateSampleTaskInfo data;
  final int index;
  final VariableStateHandlerCubit<TaskStatusType> taskStatusTypeCubit;

  final bool isDummy;
  final VoidCallback? onDummyDismiss;
  final VoidCallback? onRealDismiss;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: taskStatusTypeCubit,
      child: TaskWidgetQualityManagerContent(
        data: data,
        index: index,
        isDummy: isDummy,
        onDummyDismiss: onDummyDismiss,
        onRealDismiss: onRealDismiss,
      ),
    );
  }
}

/// ===============================
/// ✅ Main Card Content
/// ===============================
class TaskWidgetQualityManagerContent extends StatelessWidget {
  const TaskWidgetQualityManagerContent({
    super.key,
    required this.data,
    required this.index,
    required this.isDummy,
    this.onDummyDismiss,
    this.onRealDismiss,
  });

  final CreateSampleTaskInfo data;
  final int index;
  final bool isDummy;

  final VoidCallback? onDummyDismiss;
  final VoidCallback? onRealDismiss;

  // 🎨 Attractive palette (tweak if needed)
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

  @override
  Widget build(BuildContext context) {
    final inputType = _mapTypeToInputType(data.type);

    final testItem = TaskTestItem(
      testName: data.testName ?? "QC Test",
      inputType: inputType,
      minValue: inputType == TestInputType.range ? _toDouble(data.qcMinValue) : null,
      maxValue: inputType == TestInputType.range ? _toDouble(data.qcMaxValue) : null,
    );

    final List<TaskTestItem> tests = [testItem];

    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: Dismissible(
        key: Key((data.tasksid ?? index).toString()),
        direction: DismissDirection.startToEnd,
        dismissThresholds: const {DismissDirection.startToEnd: 0.8},

        confirmDismiss: (direction) async {
          // 1️⃣ Dummy: শুধু remove
          if (isDummy) {
            final result = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text("Are You Sure"),
                  actions: <Widget>[
                    TextButton(
                      child: const Text("Cancel"),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                    TextButton(
                      child: const Text("OK"),
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ],
                );
              },
            ) ??
                false;

            if (result) onDummyDismiss?.call();
            return result;
          }

          // 2️⃣ Real: save via blocs
          final confirm = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Are You Sure"),
                actions: <Widget>[
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              );
            },
          ) ??
              false;

          if (!confirm || !context.mounted) return false;

          final status = context.read<VariableStateHandlerCubit<TaskStatusType>>().state;
          if (status == null) return false;

          final loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
          final taskId = data.tasksid ?? 0;

          // ✅ main task update
          context.read<TaskSaveBloc>().add(
            TaskSave(
              userId: loggedUser.userId,
              taskStatus: status.value,
              taskId: taskId,
            ),
          );

          // ✅ extra auto save
          context.read<ExAutoTaskSaveBloc>().add(
            ExAutoTaskSave(
              taskId: taskId,
              vUser: loggedUser.userId,
              vCustomerPo: data.org ?? "",
              vJobOrderNo: data.sampleNo ?? "",
              vStatus: status.value,
              vAdate: data.taskCreactionDate ?? "",
              vFdate: data.taskCompletionDate ?? "",
              vTdate: data.taskStartDate ?? "",
              vNote: "",
            ),
          );

          // ✅ Wait for TaskSave result
          final completer = Completer<bool>();
          late final StreamSubscription sub;

          sub = context.read<TaskSaveBloc>().stream.listen((state) {
            if (state is TaskSaveSuccess) {
              if (!completer.isCompleted) completer.complete(true);
            } else if (state is TaskSaveError) {
              if (!completer.isCompleted) completer.complete(false);
            }
          });

          final ok = await completer.future;
          await sub.cancel();
          return ok;
        },

        onDismissed: (direction) {
          if (isDummy) return;

          // ✅ parent list থেকে remove করবে
          onRealDismiss?.call();

          // ✅ reset status cubit
          context.read<VariableStateHandlerCubit<TaskStatusType>>().reset();
        },

        // ✅ Swipe background (attractive)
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
          // ✅ Gradient frame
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
                // ✅ parent task title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                          data.parentTaskName ?? "",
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

                // Org + Sample No
                Row(
                  children: [
                    Expanded(
                        child:
                        _infoPill(title: "Org", value: _safeText(data.org)
                        )),

                    Expanded(child: _infoPill(title: "Sample No", value: _safeText(data.sampleNo))),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: _getStatusColor(data.taskStatus ?? ""),
                        boxShadow: const [
                          BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Text(
                        data.taskStatus ?? "",
                        style: textTheme.bodySmall!.copyWith(
                          color: appTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),




                    // Flexible(
                    //   child: Container(
                    //     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    //     decoration: BoxDecoration(
                    //       borderRadius: BorderRadius.circular(999),
                    //       color: _getStatusColor(data.taskStatus ?? ""),
                    //       boxShadow: const [
                    //         BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
                    //       ],
                    //     ),
                    //     child: Text(
                    //       data.taskStatus ?? "",
                    //       style: textTheme.bodySmall!.copyWith(
                    //         color: appTheme.white,
                    //         fontWeight: FontWeight.bold,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),

                const SizedBox(height: 10),

                // status badge
                // Row(
                //   children: [
                //     const SizedBox(width: 6),
                //     Flexible(
                //       child: Container(
                //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                //         decoration: BoxDecoration(
                //           borderRadius: BorderRadius.circular(999),
                //           color: _getStatusColor(data.taskStatus ?? ""),
                //           boxShadow: const [
                //             BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2)),
                //           ],
                //         ),
                //         child: Text(
                //           data.taskStatus ?? "",
                //           style: textTheme.bodySmall!.copyWith(
                //             color: appTheme.white,
                //             fontWeight: FontWeight.bold,
                //           ),
                //         ),
                //       ),
                //     ),
                //   ],
                // ),

                const SizedBox(height: 10),

                // _kvRow("Test Name:", data.testName ?? ""),
                _kvRow("Department:", data.taskDept ?? ""),
                // _kvRow("Assigned To:", data.assignedTo ?? ""),

                // const SizedBox(height: 8),

                Text(
                  "Standard: Min(${_safeFormatDate(data.qcMinValue)})- Max(${_safeFormatDate(data.qcMaxValue)})",
                  style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
                ),

                // if (tests.isNotEmpty) ...[
                //   const SizedBox(height: 10),
                //   TaskTestsSection(tests: tests, taskId: data.tasksid ?? index),
                // ],




                if (tests.isNotEmpty) ...[

                  TaskTestsSection(
                    tests: tests,
                    taskId: data.tasksid ?? index,
                  ),
                ],



                // _kvRow("Assigned To:", data.assignedTo ?? ""),

                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text("Assigned To:", style: textTheme.bodyMedium!.copyWith(color: appTheme.primary)),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          data.assignedTo ?? "",
                          textAlign: TextAlign.right,
                          style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
                        ),
                      ),
                    ],
                  ),
                )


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
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 2)),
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
    if (s.contains("complete")) return const Color(0xFF16A34A); // green
    if (s.contains("pend")) return const Color(0xFFF59E0B); // amber
    if (s.contains("progress") || s.contains("running")) return const Color(0xFF2563EB); // blue
    return const Color(0xFF64748B); // slate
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

  // 🎨 Tests palette
  static const Color _panelBg = Color(0xFFFFFFFF);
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
              color: const Color(0x140EA5A0), // ✅ soft highlight (teal tint)
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x330EA5A0)), // ✅ optional border for clarity
            ),
            // decoration: BoxDecoration(
            //   color: _panelBg,
            //   borderRadius: BorderRadius.circular(12),
            //   border: Border.all(color: _panelStroke),
            //   boxShadow: const [
            //     BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 3)),
            //   ],
            // ),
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
                          color: t.valueYesNo == true ? Colors.white : const Color(0xFF166534),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _tests[i] = t.copyWith(valueYesNo: selected ? true : null);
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
                          color: t.valueYesNo == false ? Colors.white : const Color(0xFF991B1B),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _tests[i] = t.copyWith(valueYesNo: selected ? false : null);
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

                        // ✅ height control (works well)
                        constraints: const BoxConstraints.tightFor(height: 50),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),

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
                        style: textTheme.bodySmall!.copyWith(color: appTheme.primary),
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
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0x33DC2626)),
                          ),
                          child: Text(
                            _rangeErrors[i]!,
                            style: textTheme.bodySmall!.copyWith(color: const Color(0xFFDC2626)),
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






