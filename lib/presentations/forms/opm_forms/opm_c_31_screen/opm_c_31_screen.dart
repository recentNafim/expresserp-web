




import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_info_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/task_widget_quality.dart';

import '../../../../app_data/models/task_info_response.dart'; // ✅ ONLY TaskInfo source
import '../../../../app_data/models/test_task_info.dart'; // ✅ TestTaskInfo + TaskTestItem
import '../../../../common_widgets/custom_dropdown_search.dart';
import '../../../../global_blocs/cubit/variable_state_handler_cubit.dart';
 // ✅ shared enum

enum TaskStatusType {
  pending("Pending"),
  start("Start"),
  completed("Completed");

  const TaskStatusType(this.value);

  final String value;
  @override
  String toString() {
    return value;
  }
}






class OpmC31Screen extends StatelessWidget {
  const OpmC31Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-31-SCREEN";
  static const String routePath = "/OPM-C-31-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => TestListBloc(getService())),
        BlocProvider(create: (context) => TaskInfoBloc(getService())),
        BlocProvider(create: (context) => TaskSaveBloc(getService())),
        BlocProvider(create: (context) => ExAutoTaskSaveBloc(getService())),
      ],
      child: OpmC24ScreenBody(fromName: fromName),
    );
  }
}

class OpmC24ScreenBody extends StatefulWidget {
  const OpmC24ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC24ScreenBody> createState() => _OpmC24ScreenBodyState();
}

class SampleSearchInfo {
  final String organization;
  final String sampleNo;

  SampleSearchInfo({
    required this.organization,
    required this.sampleNo,
  });
}

class _OpmC24ScreenBodyState extends State<OpmC24ScreenBody> {
  late UserInfoModel loggedUser;
  MobileScannerController? controller = MobileScannerController();

  /// ✅ helper: make sure list always uses TaskInfo type but can carry tests
  TaskInfo _ensureTestTask(TaskInfo t) {
    if (t is TestTaskInfo) return t;
    return TestTaskInfo(
      assignedTo: t.assignedTo,
      tasksid: t.tasksid,
      taskName: t.taskName,
      taskDept: t.taskDept,
      parentTaskName: t.parentTaskName,
      jobOrderNo: t.jobOrderNo,
      taskStartDate: t.taskStartDate,
      taskCreactionDate: t.taskCreactionDate,
      taskCompletionDate: t.taskCompletionDate,
      taskStatus: t.taskStatus,
      projectName: t.projectName,
      refNo: t.refNo,
      testList: const [],
    );
  }

  /// ✅ IMPORTANT: List<TaskInfo> (NOT List<TestTaskInfo>)
  List<TaskInfo> dummyTaskList = [
    TestTaskInfo(
      assignedTo: "Mr. QA User",
      tasksid: 1001,
      taskName: "Dummy - Check raw material quality",
      taskDept: "QA Department",
      parentTaskName: "Quality Inspection",
      jobOrderNo: "JO-2025-0001",
      taskStartDate: "2025-01-01",
      taskCreactionDate: "2024-12-28",
      taskCompletionDate: "2025-01-05",
      taskStatus: "Pending",
      projectName: "OPM Demo Project",
      refNo: 1,
      testList: [
        TaskTestItem(testName: "Visual OK?", inputType: TestInputType.yesNo),
        TaskTestItem(testName: "Remarks", inputType: TestInputType.entry),
        TaskTestItem(
          testName: "Moisture (%)",
          inputType: TestInputType.range,
          minValue: 1,
          maxValue: 10,
        ),
      ],
    ),
    TestTaskInfo(
      assignedTo: "Production Incharge",
      tasksid: 1002,
      taskName: "Dummy - Line inspection of Product A",
      taskDept: "Production",
      parentTaskName: "Line Inspection",
      jobOrderNo: "JO-2025-0002",
      taskStartDate: "2025-01-03",
      taskCreactionDate: "2024-12-29",
      taskCompletionDate: "2025-01-06",
      taskStatus: "Start",
      projectName: "OPM Demo Project",
      refNo: 2,
      testList: [
        TaskTestItem(testName: "Machine Running?", inputType: TestInputType.yesNo),
        TaskTestItem(testName: "Line Note", inputType: TestInputType.entry),
        TaskTestItem(
          testName: "Output Rate",
          inputType: TestInputType.range,
          minValue: 50,
          maxValue: 200,
        ),
      ],
    ),
    TestTaskInfo(
      assignedTo: "Final QA Officer",
      tasksid: 1003,
      taskName: "Dummy - Approve final batch",
      taskDept: "QA Department",
      parentTaskName: "Final Approval",
      jobOrderNo: "JO-2025-0003",
      taskStartDate: "2025-01-04",
      taskCreactionDate: "2024-12-30",
      taskCompletionDate: "2025-01-07",
      taskStatus: "Completed",
      projectName: "OPM Demo Project",
      refNo: 3,
      testList: [
        TaskTestItem(testName: "Packaging OK?", inputType: TestInputType.yesNo),
        TaskTestItem(testName: "Final Comment", inputType: TestInputType.entry),
        TaskTestItem(
          testName: "Weight (gm)",
          inputType: TestInputType.range,
          minValue: 950,
          maxValue: 1050,
        ),
      ],
    ),
  ];

  String _taskSearchQuery = "";

  void _applyTaskSearch() {
    setState(() {
      _taskSearchQuery = _SampleNoController.text.trim();
    });

    FocusScope.of(context).unfocus(); // keyboard hide
  }


  String? _selectedOrganization;

  late TextEditingController _SampleNoController;
  late FocusNode _SampleNoFocusNode;

  final List<SampleSearchInfo> _sampleList = [];

  final Map<int, VariableStateHandlerCubit<TaskStatusType>> taskStatusTypeCubits = {};

  bool get _isCreateButtonEnabled {
    if (_selectedOrganization == null) return false;
    if (_SampleNoController.text.trim().isEmpty) return false;
    return true;
  }

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<TestListBloc>().add(GetTestList());

    _SampleNoController = TextEditingController();
    _SampleNoFocusNode = FocusNode();
    _SampleNoController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    controller?.dispose();
    _SampleNoController.dispose();
    _SampleNoFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const SizedBox(height: 5),

            TextField(
              controller: _SampleNoController,
              focusNode: _SampleNoFocusNode,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _applyTaskSearch(), // keyboard search press
              decoration: InputDecoration(
                hintText: "Search tasks (sample/job/task)...",
                isDense: true,
                border: OutlineInputBorder(

                  borderRadius: BorderRadius.circular(8),
                ),
                // ✅ suffix search icon (clickable)
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _applyTaskSearch, // ✅ icon click => filter apply
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: Column(
                children: [
                  if (_sampleList.isNotEmpty) ...[
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        padding: const EdgeInsets.only(top: 4),
                        itemCount: _sampleList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final sample = _sampleList[index];
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${index + 1}. ${sample.organization}",
                                  style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text("Sample No: ${sample.sampleNo}"),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  Expanded(
                    child: BlocBuilder<TaskInfoBloc, TaskInfoState>(
                      builder: (context, state) {
                        if (state is TaskInfoLoading) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final bool useRealData =
                            state is TaskInfoSuccess && state.taskInfoFilterList.isNotEmpty;

                        // ✅ keep everything as List<TaskInfo>
                        final List<TaskInfo> listToShow = useRealData
                            ? (state as TaskInfoSuccess)
                            .taskInfoFilterList
                            .map<TaskInfo>(_ensureTestTask)
                            .toList()
                            : dummyTaskList;

                        return ListView.separated(
                          itemBuilder: (context, index) {
                            final data = listToShow[index];

                            return TaskWidgetQualityManager(
                              data: data, // ✅ TaskInfo from task_info_response.dart
                              index: index,
                              taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
                                data.tasksid ?? index,
                                    () => VariableStateHandlerCubit<TaskStatusType>(),
                              ),
                              isDummy: !useRealData,
                              onDummyDismiss: !useRealData
                                  ? () {
                                setState(() => dummyTaskList.removeAt(index));
                              }
                                  : null,
                            );
                          },
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemCount: listToShow.length,
                        );




                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
