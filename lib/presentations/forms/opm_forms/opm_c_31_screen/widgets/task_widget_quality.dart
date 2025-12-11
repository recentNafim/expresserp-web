import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_info_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/note_dialog_widget_quality.dart';
import '../opm_c_31_screen.dart';

class TaskWidgetQualityManager extends StatelessWidget {
  const TaskWidgetQualityManager({
    super.key,
    required this.data,
    required this.index,
    required this.taskStatusTypeCubit,
    required this.isDummy,
    this.onDummyDismiss,
  });

  final TaskInfo data;
  final int index;
  final VariableStateHandlerCubit<TaskStatusType> taskStatusTypeCubit;

  /// 🔹 real naki dummy item
  final bool isDummy;

  /// 🔹 dummy hole parent theke ashbe, jekhane setState diye list theke remove korbo
  final VoidCallback? onDummyDismiss;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: taskStatusTypeCubit,
      child: TaskWidgetQualityManagerContent(
        data: data,
        index: index,
        isDummy: isDummy,
        onDummyDismiss: onDummyDismiss,
      ),
    );
  }
}



















class TaskWidgetQualityManagerContent extends StatelessWidget {
  const TaskWidgetQualityManagerContent({
    super.key,
    required this.data,
    required this.index,
    required this.isDummy,
    this.onDummyDismiss,
  });

  final TaskInfo data;
  final int index;

  /// true => dummy list theke asche
  final bool isDummy;

  /// dummy hole parent theke pathano callback – ekhane call korle parent
  /// `_dummyTaskList.removeAt(index)` kore dibe
  final VoidCallback? onDummyDismiss;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Dismissible(
        key: Key(data.tasksid.toString()),
        direction: context
            .watch<VariableStateHandlerCubit<TaskStatusType>>()
            .state !=
            null
            ? DismissDirection.startToEnd
            : DismissDirection.none,
        dismissThresholds: const {DismissDirection.startToEnd: 0.8},

        /// 🔹 dummy vs real duita case alada handle
        confirmDismiss: (direction) async {
          // 1️⃣ Dummy case: sudhu local list theke remove, kono API call na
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
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                    ),
                    TextButton(
                      child: const Text("OK"),
                      onPressed: () {
                        Navigator.pop(context, true);
                      },
                    ),
                  ],
                );
              },
            ) ??
                false;

            if (result) {
              // parent-er dummy list theke remove
              onDummyDismiss?.call();
            }

            // true => Dismissible o tree theke remove korbe
            return result;
          }

          // 2️⃣ Real case: ager moto TaskSaveBloc + ExAutoTaskSaveBloc diye save
          final confirm = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Are You Sure"),
                actions: <Widget>[
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                  ),
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                  ),
                ],
              );
            },
          ) ??
              false;

          if (!confirm || !context.mounted) {
            return false;
          }

          final status =
              context.read<VariableStateHandlerCubit<TaskStatusType>>().state;
          if (status == null) {
            // status select na korle dismiss korbo na
            return false;
          }

          final loggedUser =
          context.read<LoggedUserInfoCubit>().state.userInfoModel!;

          // 🔹 main task update
          context.read<TaskSaveBloc>().add(
            TaskSave(
              userId: loggedUser.userId,
              taskStatus: status.value,
              taskId: data.tasksid ?? 0,
            ),
          );

          // 🔹 extra auto save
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

          // 🔹 TaskSaveBloc er result er opor depend kore dismiss korbo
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
          await subscription.cancel();

          return isSuccess;
        },

        onDismissed: (direction) {
          // dummy case: parent already list theke remove koreche
          if (isDummy) return;

          // real case: bloc thekeo remove kore dibo
          context.read<TaskInfoBloc>().add(RemoveTaskInfo(index: index));
          context
              .read<VariableStateHandlerCubit<TaskStatusType>>()
              .reset();
        },

        background: Container(
          decoration: const BoxDecoration(
            color: Color.fromARGB(255, 106, 165, 66),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 10),
              Icon(
                Icons.save,
                color: appTheme.white,
              ),
            ],
          ),
        ),

        /// 🔹 main card UI – TaskWidget er moto
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color.fromARGB(255, 106, 165, 66),
                Color.fromARGB(255, 106, 165, 66),
              ],
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 201, 208, 247),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // parent task title
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: appTheme.tertiary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          data.parentTaskName ?? "",
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium!.copyWith(
                            color: appTheme.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        data.jobOrderNo ?? "",
                        style: textTheme.bodyMedium!.copyWith(
                          color: appTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: _getStatusColor(data.taskStatus ?? ""),
                        ),
                        child: Text(
                          data.taskStatus ?? "",
                          style: textTheme.bodyMedium!.copyWith(
                            color: appTheme.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Text(
                  data.taskName ?? "",
                  style: textTheme.bodyMedium!.copyWith(
                    color: appTheme.primary,
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Department:",
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.primary,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        data.taskDept ?? "",
                        style: textTheme.bodyMedium!.copyWith(
                          color: appTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Assigned To:",
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.primary,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        data.assignedTo ?? "",
                        style: textTheme.bodyMedium!.copyWith(
                          color: appTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Table(
                  textDirection: TextDirection.ltr,
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  border: TableBorder.all(width: 1, color: Colors.black),
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(
                        color: Color.fromARGB(255, 217, 224, 243),
                      ),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text("Creatn Date"),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Text(
                            _safeFormatDate(data.taskCreactionDate),
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    TableRow(
                      decoration: const BoxDecoration(
                        color: Color.fromARGB(255, 163, 176, 214),
                      ),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text("Start Date"),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Text(
                            _safeFormatDate(data.taskStartDate),
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    TableRow(
                      decoration: const BoxDecoration(
                        color: Color.fromARGB(255, 120, 139, 207),
                      ),
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text("StCm Date"),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Text(
                            _safeFormatDate(data.taskCompletionDate),
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    Expanded(
                      child: CommonDropdownButton<TaskStatusType>(
                        value: context
                            .watch<VariableStateHandlerCubit<TaskStatusType>>()
                            .state,
                        onChanged: (value) {
                          if (value != null) {
                            context
                                .read<
                                VariableStateHandlerCubit<TaskStatusType>>()
                                .update(value);
                          }
                        },
                        hintText: "Change Status",
                        items: TaskStatusType.values,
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

  Color _getStatusColor(String taskStatus) {
    if (taskStatus == "Start") {
      return Colors.green;
    } else if (taskStatus == "Pending") {
      return Colors.pink.shade500;
    } else {
      return Colors.pink.shade500;
    }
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

