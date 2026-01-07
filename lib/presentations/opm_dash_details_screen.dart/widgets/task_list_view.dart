

import 'package:flutter/material.dart';

import '../../../app_data/models/task_info_response.dart';
import '../../../core/theme/app_theme.dart';
import 'info_row.dart';
import 'status_chip.dart';

// ✅ OPTION A: Extension গুলো এই ফাইলেই রাখলাম
extension TaskInfoX on TaskInfo {
  bool get isPending => (taskStatus ?? '').toLowerCase().trim() == 'pending';
  bool get isOverDue => (taskStatus ?? '').toLowerCase().trim() == 'over due';

  String get startDateShort =>
      (taskStartDate != null && taskStartDate!.length >= 10)
          ? taskStartDate!.substring(0, 10)
          : "-";

  String get dueDateShort =>
      (taskCompletionDate != null && taskCompletionDate!.length >= 10)
          ? taskCompletionDate!.substring(0, 10)
          : "-";
}

class TaskListView extends StatelessWidget {
  const TaskListView({super.key, required this.tasks});

  final List<TaskInfo> tasks;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 80),
          Center(child: Text("No tasks found")),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: tasks.length,
      padding: const EdgeInsets.only(bottom: 16),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final t = tasks[i];
        final status = (t.taskStatus ?? "-").toString();

        final borderColor = t.isOverDue
            ? Colors.redAccent.withOpacity(0.6)
            : t.isPending
            ? Colors.orangeAccent.withOpacity(0.6)
            : appTheme.primary.withOpacity(0.25);

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                offset: const Offset(0, 4),
                color: Colors.black.withOpacity(0.05),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + Status chip
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.taskName ?? "-",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(status: status),
                ],
              ),

              const SizedBox(height: 8),

              InfoRow(label: "Parent", value: t.parentTaskName ?? "-"),
              InfoRow(label: "Dept", value: t.taskDept ?? "-"),
              InfoRow(label: "Assigned", value: t.assignedTo ?? "-"),
              InfoRow(label: "Order", value: t.jobOrderNo ?? "-"),
              InfoRow(label: "Start", value: t.startDateShort),
              InfoRow(label: "Due", value: t.dueDateShort),
            ],
          ),
        );
      },
    );
  }
}
