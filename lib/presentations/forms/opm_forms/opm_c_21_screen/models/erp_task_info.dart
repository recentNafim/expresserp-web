class ErpTaskInfo {
  const ErpTaskInfo({
    required this.orderType,
    required this.assignedTo,
    required this.taskId,
    required this.taskName,
    required this.taskDept,
    required this.parentTaskName,
    required this.jobOrderNo,
    required this.startDate,
    required this.creationDate,
    required this.completionDate,
    required this.taskStatus,
    required this.projectName,
  });

  final String orderType;
  final String assignedTo;
  final int taskId;
  final String taskName;
  final String taskDept;
  final String parentTaskName;
  final String jobOrderNo;
  final String startDate;
  final String creationDate;
  final String completionDate;
  final String taskStatus;
  final String projectName;

  factory ErpTaskInfo.fromJson(Map<String, dynamic> json) {
    return ErpTaskInfo(
      orderType: json['Order_Type']?.toString().trim() ?? '',
      assignedTo: json['Assigned_To']?.toString().trim() ?? '',
      taskId: int.tryParse(json['TASKSID']?.toString() ?? '') ?? 0,
      taskName: json['TASK_NAME']?.toString().trim() ?? '',
      taskDept: json['TASK_DEPT']?.toString().trim() ?? '',
      parentTaskName: json['PARENT_TASK_NAME']?.toString().trim() ?? '',
      jobOrderNo: json['JOB_ORDER_NO']?.toString().trim() ?? '',
      startDate: json['TASK_START_DATE']?.toString().trim() ?? '',
      creationDate: json['TASK_CREACTION_DATE']?.toString().trim() ?? '',
      completionDate: json['TASK_COMPLETION_DATE']?.toString().trim() ?? '',
      taskStatus: json['TASK_STATUS']?.toString().trim() ?? '',
      projectName: json['PROJECT_NAME']?.toString().trim() ?? '',
    );
  }
}
