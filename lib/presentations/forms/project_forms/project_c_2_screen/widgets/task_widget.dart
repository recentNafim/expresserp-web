// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/core/extentions/extentions.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/app_modal.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/exAuto_task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/task_info_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/project_c_2_screen.dart';
// import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/widgets/note_dialog_widget.dart';
//
// class TaskWidget extends StatelessWidget {
//   const TaskWidget({
//     super.key,
//     required this.data,
//     required this.index,
//     required this.taskStatusTypeCubit,
//   });
//
//   final TaskInfo data;
//   final int index;
//   final VariableStateHandlerCubit<TaskStatusType> taskStatusTypeCubit;
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(
//       value: taskStatusTypeCubit,
//       child: TaskWidgetContent(
//         data: data,
//         index: index,
//       ),
//     );
//   }
// }
//
// class TaskWidgetContent extends StatelessWidget {
//   const TaskWidgetContent({super.key, required this.data, required this.index});
//
//   final TaskInfo data;
//   final int index;
//
//   @override
//   Widget build(BuildContext context) {
//     final selectedStatus =
//         context.watch<VariableStateHandlerCubit<TaskStatusType>>().state;
//
//     final statusText = (data.taskStatus ?? "").trim();
//     final statusColor = _getColorsStatus(statusText) ?? Colors.grey;
//
//     String safeDate(String? raw) {
//       if (raw == null || raw.trim().isEmpty) return "-";
//       try {
//         return DateTime.parse(raw).toFormatedString("dd-MMM-yyyy");
//       } catch (_) {
//         return "-";
//       }
//     }
//
//     Widget infoRow({
//       required IconData icon,
//       required String label,
//       required String value,
//     }) {
//       return Padding(
//         padding: const EdgeInsets.only(top: 6),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Icon(icon, size: 18, color: appTheme.primary),
//             const SizedBox(width: 8),
//             Expanded(
//               child: RichText(
//                 text: TextSpan(
//                   style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//                   children: [
//                     TextSpan(
//                       text: "$label ",
//                       style: textTheme.bodyMedium!.copyWith(
//                         color: appTheme.primary.withOpacity(.75),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     TextSpan(
//                       text: value.isEmpty ? "-" : value,
//                       style: textTheme.bodyMedium!.copyWith(
//                         color: appTheme.primary,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     Widget datePill({
//       required String title,
//       required String date,
//     }) {
//       return Expanded(
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//           decoration: BoxDecoration(
//             color: appTheme.white.withOpacity(.65),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.black12),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: textTheme.bodySmall!.copyWith(
//                   color: appTheme.primary.withOpacity(.7),
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 date,
//                 style: textTheme.bodyMedium!.copyWith(
//                   color: appTheme.primary,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(16),
//       child: Dismissible(
//         key: Key(data.tasksid.toString()),
//         direction: selectedStatus != null
//             ? DismissDirection.startToEnd
//             : DismissDirection.none,
//         dismissThresholds: const {DismissDirection.startToEnd: 0.8},
//
//         // ✅ same functionality
//         confirmDismiss: (direction) async {
//           var result = await showDialog<bool>(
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
//           if (result && context.mounted) {
//             var status = context
//                 .read<VariableStateHandlerCubit<TaskStatusType>>()
//                 .state!;
//             var loggedUser =
//             context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//             context.read<TaskSaveBloc>().add(
//               TaskSave(
//                 userId: loggedUser.userId,
//                 taskStatus: status.value,
//                 taskId: data.tasksid ?? 0,
//               ),
//             );
//
//             context.read<ExAutoTaskSaveBloc>().add(
//               ExAutoTaskSave(
//                 taskId: data.refNo ?? 0,
//                 vUser: loggedUser.userId,
//                 vCustomerPo: data.projectName ?? "",
//                 vJobOrderNo: data.jobOrderNo ?? "",
//                 vStatus: status.value,
//                 vAdate: data.taskCreactionDate ?? "",
//                 vFdate: data.taskCompletionDate ?? "",
//                 vTdate: data.taskStartDate ?? "",
//                 vNote: "",
//               ),
//             );
//
//             final completer = Completer<bool>();
//             final subscription =
//             context.read<TaskSaveBloc>().stream.listen((state) {
//               if (state is TaskSaveSuccess) {
//                 completer.complete(true);
//               } else if (state is TaskSaveError) {
//                 completer.complete(false);
//               }
//             });
//
//             final isSuccess = await completer.future;
//             subscription.cancel();
//             return isSuccess;
//           }
//
//           return false;
//         },
//
//         // ✅ same functionality
//         onDismissed: (direction) {
//           context.read<TaskInfoBloc>().add(RemoveTaskInfo(index: index));
//           context.read<VariableStateHandlerCubit<TaskStatusType>>().reset();
//         },
//
//         // ✅ nicer swipe background
//         background: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           decoration: const BoxDecoration(
//             color: Color.fromARGB(255, 106, 165, 66),
//           ),
//           child: Row(
//             children: [
//               Icon(Icons.save_rounded, color: Colors.white),
//               const SizedBox(width: 10),
//               Text(
//                 "Save",
//                 style: textTheme.bodyMedium!.copyWith(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//         // ✅ redesigned card
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [
//                 const Color.fromARGB(255, 106, 165, 66).withOpacity(.18),
//                 const Color.fromARGB(255, 201, 208, 247).withOpacity(.85),
//               ],
//             ),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(10),
//             child: Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(.85),
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(.08),
//                     blurRadius: 16,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//                 border: Border.all(color: Colors.black12),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // शीर्ष header row
//                   Row(
//                     children: [
//
//
//
//
//                       Expanded(
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 10, vertical: 8),
//                           decoration: BoxDecoration(
//                             color: appTheme.tertiary,
//                             borderRadius: BorderRadius.circular(999),
//                           ),
//                           child: Text(
//                             (data.parentTaskName ?? "").isEmpty
//                                 ? "Task"
//                                 : data.parentTaskName!,
//                             textAlign: TextAlign.center,
//                             style: textTheme.bodyMedium!.copyWith(
//                               color: appTheme.white,
//                               fontWeight: FontWeight.w900,
//                             ),
//                           ),
//                         ),
//                       ),
//
//
//                       // Expanded(
//                       //   child: Container(
//                       //     height: 36, // 🔒 one-line height fixed
//                       //     padding: const EdgeInsets.symmetric(horizontal: 10),
//                       //     decoration: BoxDecoration(
//                       //       color: appTheme.tertiary,
//                       //       borderRadius: BorderRadius.circular(999),
//                       //     ),
//                       //     child: _MarqueeText(
//                       //       text: (data.parentTaskName ?? "").isEmpty
//                       //           ? "Task"
//                       //           : data.parentTaskName!,
//                       //       textStyle: textTheme.bodyMedium!.copyWith(
//                       //         color: appTheme.white,
//                       //         fontWeight: FontWeight.w900,
//                       //       ),
//                       //     ),
//                       //   ),
//                       // ),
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
//                       const SizedBox(width: 10),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 10, vertical: 8),
//                         decoration: BoxDecoration(
//                           color: statusColor,
//                           borderRadius: BorderRadius.circular(999),
//                         ),
//                         child: Text(
//                           statusText.isEmpty ? "-" : statusText,
//                           style: textTheme.bodySmall!.copyWith(
//                             color: appTheme.white,
//                             fontWeight: FontWeight.w900,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   // Job Order + Task name
//                   if ((data.jobOrderNo ?? "").isNotEmpty)
//                     Text(
//                       data.jobOrderNo ?? "",
//                       style: textTheme.bodyMedium!.copyWith(
//                         color: appTheme.primary,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   const SizedBox(height: 4),
//
//
//                   // Text(
//                   //   data.taskName ?? "",
//                   //   style: textTheme.titleMedium!.copyWith(
//                   //     color: appTheme.primary,
//                   //     fontWeight: FontWeight.w900,
//                   //   ),
//                   // ),
//
//
//                   // ✅ Task name with highlighted background
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF18F608).withOpacity(.22), // highlight bg
//                       // color: const Color(0xFFFFD230).withOpacity(.22), // highlight bg
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: appTheme.tertiary.withOpacity(.35)),
//                     ),
//                     child: Text(
//                       data.taskName ?? "",
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: textTheme.titleMedium!.copyWith(
//                         color: appTheme.primary,
//                         fontWeight: FontWeight.w900,
//                       ),
//                     ),
//                   ),
//
//
//                   // Info rows
//                   infoRow(
//                     icon: Icons.apartment_rounded,
//                     label: "Department:",
//                     value: data.taskDept ?? "",
//                   ),
//                   infoRow(
//                     icon: Icons.person_rounded,
//                     label: "Assigned To:",
//                     value: data.assignedTo ?? "",
//                   ),
//
//                   const SizedBox(height: 12),
//
//                   // Dates (more beautiful than table)
//                   Row(
//                     children: [
//                       // datePill(
//                       //   title: "Create",
//                       //   date: safeDate(data.taskCreactionDate),
//                       // ),
//                       // const SizedBox(width: 8),
//                       datePill(
//                         title: "Start",
//                         date: safeDate(data.taskStartDate),
//                       ),
//                       const SizedBox(width: 8),
//                       datePill(
//                         title: "Complete",
//                         date: safeDate(data.taskCompletionDate),
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 12),
//
//                   // Actions row
//                   Row(
//                     children: [
//                       Expanded(
//                         child: SizedBox(
//                           height: 46,
//                           child: CommonDropdownButton<TaskStatusType>(
//                             value: selectedStatus,
//                             onChanged: (value) {
//                               if (value != null) {
//                                 context
//                                     .read<
//                                     VariableStateHandlerCubit<
//                                         TaskStatusType>>()
//                                     .update(value);
//                               }
//                             },
//                             hintText: "Change Status",
//                             items: TaskStatusType.values,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       SizedBox(
//                         height: 46,
//                         width: 46,
//                         child: IconButton.filledTonal(
//                           onPressed: () {
//                             var loggedUser = context
//                                 .read<LoggedUserInfoCubit>()
//                                 .state
//                                 .userInfoModel!;
//                             AppModal.showCustomModal(
//                               context,
//                               content: NoteDialogWidget(
//                                 taskInfo: data,
//                                 userId: loggedUser.userId,
//                               ),
//                             );
//                           },
//                           icon: Icon(Icons.note_add_rounded,
//                               color: appTheme.white),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Color? _getColorsStatus(String taskStatus) {
//     if (taskStatus == "Start") {
//       return Colors.green;
//     } else if (taskStatus == "Pending") {
//       return Colors.pink.shade500;
//     } else {
//       return Colors.pink.shade500;
//     }
//   }
// }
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
// class _MarqueeText extends StatefulWidget {
//   const _MarqueeText({
//     required this.text,
//     required this.textStyle,
//     this.gap = 30,
//     this.speed = 40, // px per second
//   });
//
//   final String text;
//   final TextStyle textStyle;
//   final double gap;
//   final double speed;
//
//   @override
//   State<_MarqueeText> createState() => _MarqueeTextState();
// }
//
// class _MarqueeTextState extends State<_MarqueeText> {
//   final ScrollController _controller = ScrollController();
//
//   double _textWidth = 0;
//   double _boxWidth = 0;
//   bool _shouldScroll = false;
//
//   Timer? _timer;
//
//   void _measureText() {
//     final painter = TextPainter(
//       text: TextSpan(text: widget.text, style: widget.textStyle),
//       maxLines: 1,
//       textDirection: TextDirection.ltr,
//     )..layout();
//
//     _textWidth = painter.width;
//   }
//
//   void _startScroll() {
//     if (!_shouldScroll || !_controller.hasClients) return;
//
//     _timer?.cancel();
//
//     const frame = Duration(milliseconds: 16); // ~60fps
//
//     _timer = Timer.periodic(frame, (_) {
//       if (!_controller.hasClients) return;
//
//       final delta = widget.speed * (frame.inMilliseconds / 1000);
//       final next = _controller.offset + delta;
//
//       final loopLength = _textWidth + widget.gap;
//
//       if (next >= loopLength) {
//         _controller.jumpTo(next - loopLength);
//       } else {
//         _controller.jumpTo(next);
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         _boxWidth = constraints.maxWidth;
//
//         _measureText();
//         _shouldScroll = _textWidth > _boxWidth;
//
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           _startScroll();
//         });
//
//         if (!_shouldScroll) {
//           return Center(
//             child: Text(
//               widget.text,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: widget.textStyle,
//               textAlign: TextAlign.center,
//             ),
//           );
//         }
//
//         return ClipRect(
//           child: SingleChildScrollView(
//             controller: _controller,
//             scrollDirection: Axis.horizontal,
//             physics: const NeverScrollableScrollPhysics(),
//             child: Row(
//               children: [
//                 Text(
//                   widget.text,
//                   maxLines: 1,
//                   softWrap: false,
//                   overflow: TextOverflow.visible,
//                   style: widget.textStyle,
//                 ),
//                 SizedBox(width: widget.gap),
//                 Text(
//                   widget.text,
//                   maxLines: 1,
//                   softWrap: false,
//                   overflow: TextOverflow.visible,
//                   style: widget.textStyle,
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//
//
//











import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/exAuto_task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/task_info_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/project_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/widgets/note_dialog_widget.dart';

import 'mold_qr_scanned_screen.dart';

class TaskWidget extends StatelessWidget {
  const TaskWidget({
    super.key,
    required this.data,
    required this.index,
    required this.taskStatusTypeCubit,
  });

  final TaskInfo data;
  final int index;
  final VariableStateHandlerCubit<TaskStatusType> taskStatusTypeCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: taskStatusTypeCubit,
      child: TaskWidgetContent(
        data: data,
        index: index,
      ),
    );
  }
}

class TaskWidgetContent extends StatelessWidget {
  const TaskWidgetContent({super.key, required this.data, required this.index});

  final TaskInfo data;
  final int index;

  @override
  Widget build(BuildContext context) {
    final selectedStatus =
        context.watch<VariableStateHandlerCubit<TaskStatusType>>().state;

    final statusText = (data.taskStatus ?? "").trim();
    final statusColor = _getColorsStatus(statusText) ?? Colors.grey;

    // ✅ Only show QR Scanner button when Order_Type == "MOLD"
    final isMoldOrder = (data.orderType ?? "").trim().toUpperCase() == "MOLD ORDER";

    String safeDate(String? raw) {
      if (raw == null || raw.trim().isEmpty) return "-";
      try {
        return DateTime.parse(raw).toFormatedString("dd-MMM-yyyy");
      } catch (_) {
        return "-";
      }
    }

    Widget infoRow({
      required IconData icon,
      required String label,
      required String value,
    }) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: appTheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
                  children: [
                    TextSpan(
                      text: "$label ",
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.primary.withOpacity(.75),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(
                      text: value.isEmpty ? "-" : value,
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget datePill({
      required String title,
      required String date,
    }) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: appTheme.white.withOpacity(.65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodySmall!.copyWith(
                  color: appTheme.primary.withOpacity(.7),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                date,
                style: textTheme.bodyMedium!.copyWith(
                  color: appTheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Dismissible(
        key: Key(data.tasksid.toString()),
        direction: selectedStatus != null
            ? DismissDirection.startToEnd
            : DismissDirection.none,
        dismissThresholds: const {DismissDirection.startToEnd: 0.8},

        confirmDismiss: (direction) async {
          var result = await showDialog<bool>(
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

          if (result && context.mounted) {
            var status = context
                .read<VariableStateHandlerCubit<TaskStatusType>>()
                .state!;
            var loggedUser =
            context.read<LoggedUserInfoCubit>().state.userInfoModel!;

            context.read<TaskSaveBloc>().add(
              TaskSave(
                userId: loggedUser.userId,
                taskStatus: status.value,
                taskId: data.tasksid ?? 0,
              ),
            );

            context.read<ExAutoTaskSaveBloc>().add(
              ExAutoTaskSave(
                taskId: data.refNo ?? 0,
                vUser: loggedUser.userId,
                vCustomerPo: data.projectName ?? "",
                vJobOrderNo: data.jobOrderNo ?? "",
                vStatus: status.value,
                vAdate: data.taskCreactionDate ?? "",
                vFdate: data.taskCompletionDate ?? "",
                vTdate: data.taskStartDate ?? "",
                vNote: "",
              ),
            );

            final completer = Completer<bool>();
            final subscription =
            context.read<TaskSaveBloc>().stream.listen((state) {
              if (state is TaskSaveSuccess) {
                completer.complete(true);
              } else if (state is TaskSaveError) {
                completer.complete(false);
              }
            });

            final isSuccess = await completer.future;
            subscription.cancel();
            return isSuccess;
          }

          return false;
        },

        onDismissed: (direction) {
          context.read<TaskInfoBloc>().add(RemoveTaskInfo(index: index));
          context.read<VariableStateHandlerCubit<TaskStatusType>>().reset();
        },

        background: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            color: Color.fromARGB(255, 106, 165, 66),
          ),
          child: Row(
            children: [
              const Icon(Icons.save_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Text(
                "Save",
                style: textTheme.bodyMedium!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color.fromARGB(255, 106, 165, 66).withOpacity(.18),
                const Color.fromARGB(255, 201, 208, 247).withOpacity(.85),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.85),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.08),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: appTheme.tertiary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            (data.parentTaskName ?? "").isEmpty
                                ? "Task"
                                : data.parentTaskName!,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium!.copyWith(
                              color: appTheme.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          statusText.isEmpty ? "-" : statusText,
                          style: textTheme.bodySmall!.copyWith(
                            color: appTheme.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  if ((data.jobOrderNo ?? "").isNotEmpty)
                    Text(
                      data.jobOrderNo ?? "",
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: 4),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF18F608).withOpacity(.22),
                      borderRadius: BorderRadius.circular(12),
                      border:
                      Border.all(color: appTheme.tertiary.withOpacity(.35)),
                    ),
                    child: Text(
                      data.taskName ?? "",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium!.copyWith(
                        color: appTheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  infoRow(
                    icon: Icons.apartment_rounded,
                    label: "Department:",
                    value: data.taskDept ?? "",
                  ),
                  infoRow(
                    icon: Icons.person_rounded,
                    label: "Assigned To:",
                    value: data.assignedTo ?? "",
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      datePill(
                        title: "Start",
                        date: safeDate(data.taskStartDate),
                      ),
                      const SizedBox(width: 8),
                      datePill(
                        title: "Complete",
                        date: safeDate(data.taskCompletionDate),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: CommonDropdownButton<TaskStatusType>(
                            value: selectedStatus,
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<
                                    VariableStateHandlerCubit<
                                        TaskStatusType>>()
                                    .update(value);
                              }
                            },
                            hintText: "Change Status",
                            items: TaskStatusType.values,
                          ),
                        ),
                      ),

                      // ✅ QR Scanner button only for MOLD order type
                      if (isMoldOrder) ...[
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 46,
                          width: 46,
                          child: IconButton.filledTonal(
                            onPressed: () async {
                              final scanned = await Navigator.push<String>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MoldQrScannerScreen(),
                                ),
                              );

                              if (scanned != null &&
                                  scanned.trim().isNotEmpty &&
                                  context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Scanned: $scanned")),
                                );


                                debugPrint("++++++++++++++++++Scanned: $scanned+++++++++++++++");

                                // ✅ if you want: use scanned value anywhere (bloc/api/etc)
                                // example: context.read<YourBloc>().add(YourEvent(scanned));
                              }
                            },
                            icon: Icon(Icons.qr_code_scanner_rounded,
                                color: appTheme.white),
                          ),
                        ),
                      ],

                      const SizedBox(width: 10),
                      SizedBox(
                        height: 46,
                        width: 46,
                        child: IconButton.filledTonal(
                          onPressed: () {
                            var loggedUser = context
                                .read<LoggedUserInfoCubit>()
                                .state
                                .userInfoModel!;
                            AppModal.showCustomModal(
                              context,
                              content: NoteDialogWidget(
                                taskInfo: data,
                                userId: loggedUser.userId,
                              ),
                            );
                          },
                          icon: Icon(Icons.note_add_rounded,
                              color: appTheme.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color? _getColorsStatus(String taskStatus) {
    if (taskStatus == "Start") {
      return Colors.green;
    } else if (taskStatus == "Pending") {
      return Colors.pink.shade500;
    } else {
      return Colors.pink.shade500;
    }
  }
}

class _MarqueeText extends StatefulWidget {
  const _MarqueeText({
    required this.text,
    required this.textStyle,
    this.gap = 30,
    this.speed = 40, // px per second
  });

  final String text;
  final TextStyle textStyle;
  final double gap;
  final double speed;

  @override
  State<_MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<_MarqueeText> {
  final ScrollController _controller = ScrollController();

  double _textWidth = 0;
  double _boxWidth = 0;
  bool _shouldScroll = false;

  Timer? _timer;

  void _measureText() {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.textStyle),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();

    _textWidth = painter.width;
  }

  void _startScroll() {
    if (!_shouldScroll || !_controller.hasClients) return;

    _timer?.cancel();

    const frame = Duration(milliseconds: 16); // ~60fps

    _timer = Timer.periodic(frame, (_) {
      if (!_controller.hasClients) return;

      final delta = widget.speed * (frame.inMilliseconds / 1000);
      final next = _controller.offset + delta;

      final loopLength = _textWidth + widget.gap;

      if (next >= loopLength) {
        _controller.jumpTo(next - loopLength);
      } else {
        _controller.jumpTo(next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _boxWidth = constraints.maxWidth;

        _measureText();
        _shouldScroll = _textWidth > _boxWidth;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _startScroll();
        });

        if (!_shouldScroll) {
          return Center(
            child: Text(
              widget.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: widget.textStyle,
              textAlign: TextAlign.center,
            ),
          );
        }

        return ClipRect(
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              children: [
                Text(
                  widget.text,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: widget.textStyle,
                ),
                SizedBox(width: widget.gap),
                Text(
                  widget.text,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: widget.textStyle,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ✅ QR Scanner screen (mobile_scanner)






