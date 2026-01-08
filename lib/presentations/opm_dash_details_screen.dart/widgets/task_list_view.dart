//
//
// import 'package:flutter/material.dart';
//
// import '../../../app_data/models/task_info_response.dart';
// import '../../../core/theme/app_theme.dart';
// import 'info_row.dart';
// import 'status_chip.dart';
//
// // ✅ OPTION A: Extension গুলো এই ফাইলেই রাখলাম
// extension TaskInfoX on TaskInfo {
//   bool get isPending => (taskStatus ?? '').toLowerCase().trim() == 'pending';
//   bool get isOverDue => (taskStatus ?? '').toLowerCase().trim() == 'over due';
//
//   String get startDateShort =>
//       (taskStartDate != null && taskStartDate!.length >= 10)
//           ? taskStartDate!.substring(0, 10)
//           : "-";
//
//   String get dueDateShort =>
//       (taskCompletionDate != null && taskCompletionDate!.length >= 10)
//           ? taskCompletionDate!.substring(0, 10)
//           : "-";
// }
//
// class TaskListView extends StatelessWidget {
//   const TaskListView({super.key, required this.tasks});
//
//   final List<TaskInfo> tasks;
//
//   @override
//   Widget build(BuildContext context) {
//     if (tasks.isEmpty) {
//       return ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         children: const [
//           SizedBox(height: 80),
//           Center(child: Text("No tasks found")),
//         ],
//       );
//     }
//
//     return ListView.separated(
//       physics: const AlwaysScrollableScrollPhysics(),
//       itemCount: tasks.length,
//       padding: const EdgeInsets.only(bottom: 16),
//       separatorBuilder: (_, __) => const SizedBox(height: 10),
//       itemBuilder: (context, i) {
//         final t = tasks[i];
//         final status = (t.taskStatus ?? "-").toString();
//
//         final borderColor = t.isOverDue
//             ? Colors.redAccent.withOpacity(0.6)
//             : t.isPending
//             ? Colors.orangeAccent.withOpacity(0.6)
//             : appTheme.primary.withOpacity(0.25);
//
//         return Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: borderColor),
//             boxShadow: [
//               BoxShadow(
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//                 color: Colors.black.withOpacity(0.05),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Title + Status chip
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       t.taskName ?? "-",
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   StatusChip(status: status),
//                 ],
//               ),
//
//               const SizedBox(height: 8),
//
//               InfoRow(label: "Parent", value: t.parentTaskName ?? "-"),
//               InfoRow(label: "Task Name", value: t.taskName ?? "-"),
//
//               InfoRow(label: "Dept", value: t.taskDept ?? "-"),
//               InfoRow(label: "Assigned", value: t.assignedTo ?? "-"),
//               InfoRow(label: "Order", value: t.jobOrderNo ?? "-"),
//               InfoRow(label: "Start", value: t.startDateShort),
//               InfoRow(label: "Due", value: t.dueDateShort),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }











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
  const TaskListView({
    super.key,
    required this.tasks,
    this.onTaskTap,
  });

  final List<TaskInfo> tasks;
  final ValueChanged<TaskInfo>? onTaskTap;

  Color _accentColor(TaskInfo t) {
    if (t.isOverDue) return appTheme.primary;//Colors.redAccent;
    if (t.isPending) return appTheme.primary;//Colors.orangeAccent;
    return appTheme.primary;
  }

  Color _borderColor(TaskInfo t) {
    final c = _accentColor(t);
    return c.withOpacity(t.isOverDue || t.isPending ? 0.55 : 0.22);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (tasks.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
        children: [
          Icon(Icons.task_alt_rounded,
              size: 48, color: Colors.black.withOpacity(0.35)),
          const SizedBox(height: 12),
          Text(
            "No tasks found",
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            "Try changing filters or pull to refresh.",
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium
                ?.copyWith(color: Colors.black.withOpacity(0.55)),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: tasks.length,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final t = tasks[i];
        final status = (t.taskStatus ?? "-").toString().trim();

        final accent = _accentColor(t);
        final borderColor = _borderColor(t);

        return Material(
          color: Colors.white,
          elevation: 0.0,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTaskTap == null ? null : () => onTaskTap!(t),
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                    color: Colors.black.withOpacity(0.06),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // ✅ Left accent bar (premium look)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 6,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.9),
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ✅ Title + Status chip
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [




                            // Expanded(
                            //   child: Text(
                            //     t.taskName ?? "-",
                            //     maxLines: 2,
                            //     overflow: TextOverflow.ellipsis,
                            //     style: textTheme.titleSmall?.copyWith(
                            //       fontWeight: FontWeight.w800,
                            //       height: 1.2,
                            //     ),
                            //   ),
                            // ),



                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.14),//const Color(0xFF42D3F2).withOpacity(0.14), // ✅ highlight bg
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.green.withOpacity(0.35),
                                  ),
                                ),
                                child: Text(
                                  t.taskName ?? "-",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                                    fontSize: 18, // ✅ bigger text
                                    fontWeight: FontWeight.w900,
                                    color:  Colors.black, // ✅ highlight color
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ),







                            const SizedBox(width: 8),
                            StatusChip(status: status),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ✅ Quick meta line (clean + readable)
                        Row(
                          children: [
                            Icon(Icons.account_tree_outlined,
                                size: 16,
                                color: Colors.black.withOpacity(0.55)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                t.parentTaskName?.trim().isNotEmpty == true
                                    ? t.parentTaskName!.trim()
                                    : "-",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.black.withOpacity(0.70),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),
                        Divider(height: 1, color: Colors.black.withOpacity(0.06)),
                        const SizedBox(height: 10),

                        // ✅ Details (InfoRow unchanged)
                        // InfoRow(label: "Task Name", value: t.taskName ?? "-"),
                        const SizedBox(height: 6),
                        InfoRow(label: "Dept", value: t.taskDept ?? "-"),
                        const SizedBox(height: 6),
                        InfoRow(label: "Assigned", value: t.assignedTo ?? "-"),
                        const SizedBox(height: 6),
                        InfoRow(label: "Order", value: t.jobOrderNo ?? "-"),

                        const SizedBox(height: 10),

                        // ✅ Dates row (more premium look)
                        Row(
                          children: [
                            Expanded(
                              child: _DatePill(
                                icon: Icons.play_circle_outline_rounded,
                                label: "Start",
                                value: t.startDateShort,
                                tint: appTheme.primary.withOpacity(0.10),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _DatePill(
                                icon: Icons.event_available_outlined,
                                label: "End",
                                value: t.dueDateShort,
                                tint: accent.withOpacity(0.12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black.withOpacity(0.70)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.black.withOpacity(0.55),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.black.withOpacity(0.80),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

