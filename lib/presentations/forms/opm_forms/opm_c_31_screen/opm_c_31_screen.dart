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
import '../../../../app_data/models/task_info_response.dart';
import '../../../../global_blocs/cubit/variable_state_handler_cubit.dart';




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
        // 🔹 TaskInfoBloc o ekhane provide korlam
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

/// ekhaner form er list item model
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


  List<TaskInfo> dummyTaskList = [
    TaskInfo(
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
    ),
    TaskInfo(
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
    ),
    TaskInfo(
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
    ),
  ];

  String? _selectedOrganization;

  late TextEditingController _SampleNoController;
  late FocusNode _SampleNoFocusNode;

  final List<String> _organizationList = [
    'PRAN Factory',
    'RFL Factory',
    'Corporate Office',
    'Other Org',
  ];

  /// ekhane shob search entry rakhbo
  final List<SampleSearchInfo> _sampleList = [];

  /// Task list er jonno state holder map
  final Map<int, VariableStateHandlerCubit<TaskStatusType>> taskStatusTypeCubits =
  {};

  bool get _isCreateButtonEnabled {
    if (_selectedOrganization == null) {
      return false;
    }

    // sample number must filled
    if (_SampleNoController.text.trim().isEmpty) {
      return false;
    }

    return true;
  }

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<TestListBloc>().add(GetTestList());

    _SampleNoController = TextEditingController();
    _SampleNoFocusNode = FocusNode();

    _SampleNoController.addListener(() {
      setState(() {});
    });

    // jodi TaskInfoBloc er initial load event thake, ekhane dispatch korte paro
    // context.read<TaskInfoBloc>().add(GetTaskInfo());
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

            /// SAMPLE INFO FORM
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Sample Info",
                    style: textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 👉 Organization dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedOrganization,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Organization',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _organizationList
                        .map(
                          (org) => DropdownMenuItem<String>(
                        value: org,
                        child: Text(org),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedOrganization = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  CommonTextFieldWidget(
                    controller: _SampleNoController,
                    focusNode: _SampleNoFocusNode,
                    hintText: "Enter sample Number",
                  ),

                  const SizedBox(height: 12),

                  // 👉 search button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isCreateButtonEnabled
                          ? () {
                        final sample = SampleSearchInfo(
                          organization: _selectedOrganization!,
                          sampleNo: _SampleNoController.text.trim(),
                        );

                        setState(() {
                          _sampleList.add(sample);
                        });

                        // field clear
                        _SampleNoController.clear();
                      }
                          : null,

                      // 🔹 ALWAYS black text (enabled + disabled)
                      style: ButtonStyle(
                        foregroundColor:
                        MaterialStateProperty.resolveWith<Color>(
                              (states) {
                            // enabled or disabled — sob somoy black
                            return Colors.black;
                          },
                        ),
                      ),
                      child: Text(
                        'search',
                        style: TextStyle(
                          color: _isCreateButtonEnabled == true
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// NICHE - SAMPLE LIST + TASK LIST (ekta Expanded er moddhe)
            Expanded(
              child: Column(
                children: [
                  // choto height e sample list dekhabo jodi data thake
                  if (_sampleList.isNotEmpty) ...[
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        padding: const EdgeInsets.only(top: 4),
                        itemCount: _sampleList.length,
                        separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final sample = _sampleList[index];
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${index + 1}. ${sample.organization}",
                                  style: textTheme.bodyMedium!.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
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

                  /// 🔹 TASK LIST (BlocBuilder diye)



                  // Expanded(
                  //   child: BlocBuilder<TaskInfoBloc, TaskInfoState>(
                  //     builder: (context, state) {
                  //       if (state is TaskInfoLoading) {
                  //         return const Center(
                  //           child: CircularProgressIndicator(),
                  //         );
                  //       }
                  //
                  //       /// 🔹 dummy TaskInfo list (only for UI show)
                  //
                  //
                  //       /// 🔹 kon list dekhabo? real data thakle oita, na thakle dummy
                  //       late List<TaskInfo> listToShow;
                  //
                  //       if (state is TaskInfoSuccess && state.taskInfoFilterList.isNotEmpty) {
                  //         listToShow = state.taskInfoFilterList;
                  //       } else {
                  //         // jodi success na ba empty hoy -> dummy dekhabo
                  //         listToShow = dummyTaskList;
                  //       }
                  //
                  //       return ListView.separated(
                  //         itemBuilder: (context, index) {
                  //           final data = listToShow[index];
                  //           print("TASK ROW => $data");
                  //
                  //           return TaskWidgetQualityManager(
                  //             taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
                  //               data.tasksid ?? index, // tasksid null holeo fallback
                  //                   () => VariableStateHandlerCubit<TaskStatusType>(),
                  //             ),
                  //             index: index,
                  //             data: data,
                  //           );
                  //         },
                  //         separatorBuilder: (context, index) => const SizedBox(
                  //           height: 10,
                  //         ),
                  //         itemCount: listToShow.length,
                  //       );
                  //     },
                  //   ),
                  // ),




                  Expanded(
                    child: BlocBuilder<TaskInfoBloc, TaskInfoState>(
                      builder: (context, state) {
                        if (state is TaskInfoLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        /// 🔹 kon list use hobe? real data paile oita, naile dummy
                        final bool useRealData =
                            state is TaskInfoSuccess && state.taskInfoFilterList.isNotEmpty;

                        final List<TaskInfo> listToShow =
                        useRealData ? state.taskInfoFilterList : dummyTaskList;

                        return ListView.separated(
                          itemBuilder: (context, index) {
                            final data = listToShow[index];
                            print("TASK ROW => $data");

                            return TaskWidgetQualityManager(
                              data: data,
                              index: index,
                              taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
                                data.tasksid ?? index,
                                    () => VariableStateHandlerCubit<TaskStatusType>(),
                              ),

                              /// 🔹 real vs dummy info pathacchi
                              isDummy: !useRealData,

                              /// 🔹 jodi dummy hoy tahole swipe success e dummy list theke remove korbo
                              onDummyDismiss: !useRealData
                                  ? () {
                                setState(() {
                                  dummyTaskList.removeAt(index);
                                });
                              }
                                  : null,
                            );
                          },
                          separatorBuilder: (context, index) => const SizedBox(
                            height: 10,
                          ),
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


