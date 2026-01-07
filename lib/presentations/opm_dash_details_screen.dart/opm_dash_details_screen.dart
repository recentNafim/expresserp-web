//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// // ✅ তোমার model file (path ঠিক করে নিও)
// import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';
//
// import 'widgets/info_row.dart';
// import 'widgets/status_chip.dart';
// import 'widgets/task_list_view.dart';
//
// // ===============================
// // ✅ EXTENSIONS (Filter + Date helper)
// // ===============================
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
// // ===============================
// // ✅ API SERVICE
// // ===============================
// class TaskApiService {
//   static const String _url =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/taskapi/taskupdt";
//
//   static Future<TaskInfoResponse> fetchTasks({required String userId}) async {
//     final res = await http.post(
//       Uri.parse(_url),
//       headers: const {"Content-Type": "application/json"},
//       body: jsonEncode({"userid": userId}),
//     );
//
//     if (res.statusCode != 200) {
//       throw Exception("HTTP ${res.statusCode}: ${res.body}");
//     }
//
//     final parsed = TaskInfoResponse.fromJson(res.body);
//
//     if ((parsed.statusCode ?? 0) != 200) {
//       throw Exception(parsed.message ?? "API Error");
//     }
//
//     return parsed;
//   }
// }
//
// // ===============================
// // ✅ SCREEN
// // ===============================
// class OpmDashDetailsScreen extends StatelessWidget {
//   const OpmDashDetailsScreen({super.key});
//   static const String routeName = "OPM-Dash-Dtl-SCREEN";
//   static const String routePath = "/OPM-Dash-Dtl-SCREEN";
//
//   @override
//   Widget build(BuildContext context) {
//     return const OpmDashDetailsBody();
//   }
// }
//
// class OpmDashDetailsBody extends StatefulWidget {
//   const OpmDashDetailsBody({super.key});
//
//   @override
//   State<OpmDashDetailsBody> createState() => _OpmDashDetailsBodyState();
// }
//
// class _OpmDashDetailsBodyState extends State<OpmDashDetailsBody>
//     with TickerProviderStateMixin {
//   late TabController _tabController;
//
//   bool _loading = true;
//   String? _error;
//
//   List<TaskInfo> _all = [];
//
//   // ✅ তোমার user id (প্রয়োজনে constructor দিয়ে pass করো)
//   final String _userId = "506618";
//
//   @override
//   void initState() {
//     _tabController = TabController(length: 3, vsync: this);
//     super.initState();
//     _load();
//   }
//
//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//
//     try {
//       final resp = await TaskApiService.fetchTasks(userId: _userId);
//       setState(() {
//         _all = resp.taskInfo;
//       });
//     } catch (e) {
//       setState(() => _error = e.toString());
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   List<TaskInfo> get _pending => _all.where((t) => t.isPending).toList();
//   List<TaskInfo> get _overDue => _all.where((t) => t.isOverDue).toList();
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: const CommonAppBar(appBartitle: "Dash Details"),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         child: Column(
//           children: [
//             const SizedBox(height: 10),
//
//             // ✅ TAB BAR
//             SizedBox(
//               height: 34,
//               child: TabBar(
//                 controller: _tabController,
//                 dividerColor: Colors.transparent,
//                 indicatorSize: TabBarIndicatorSize.tab,
//                 labelColor: appTheme.primary,
//                 unselectedLabelColor: Colors.black87,
//                 indicator: BoxDecoration(
//                   color: appTheme.white,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: appTheme.primary),
//                 ),
//                 tabs: [
//                   Tab(text: "All (${_all.length})"),
//                   Tab(text: "Pending (${_pending.length})"),
//                   Tab(text: "Over Due (${_overDue.length})"),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 10),
//
//             // ✅ BODY
//             Expanded(
//               child: _loading
//                   ? const Center(child: CircularProgressIndicator())
//                   : _error != null
//                   ? _ErrorView(message: _error!, onRetry: _load)
//                   : RefreshIndicator(
//                 onRefresh: _load,
//                 child: TabBarView(
//                   controller: _tabController,
//                   children: [
//                     TaskListView(tasks: _all),
//                     TaskListView(tasks: _pending),
//                     TaskListView(tasks: _overDue),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ===============================
// // ✅ LIST VIEW
// // ===============================
//
//
//
//
//
//
// class _ErrorView extends StatelessWidget {
//   const _ErrorView({required this.message, required this.onRetry});
//   final String message;
//   final VoidCallback onRetry;
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView(
//       physics: const AlwaysScrollableScrollPhysics(),
//       children: [
//         const SizedBox(height: 80),
//         Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               const Text(
//                 "Failed to load data",
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 message,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.black.withOpacity(0.7)),
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: onRetry,
//                 child: const Text("Retry"),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }















import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';

import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/bloc/task_info_bloc.dart';

import 'widgets/task_list_view.dart';

class OpmDashDetailsScreen extends StatelessWidget {
  const OpmDashDetailsScreen({super.key});
  static const String routeName = "OPM-Dash-Dtl-SCREEN";
  static const String routePath = "/OPM-Dash-Dtl-SCREEN";

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TaskInfoBloc(getService()),
        ),
        BlocProvider(
          create: (context) =>
          VariableStateHandlerCubit<String>()..update("All"),
        ),
      ],
      child: const OpmDashDetailsBody(),
    );
  }
}

class OpmDashDetailsBody extends StatefulWidget {
  const OpmDashDetailsBody({super.key});

  @override
  State<OpmDashDetailsBody> createState() => _OpmDashDetailsBodyState();
}

class _OpmDashDetailsBodyState extends State<OpmDashDetailsBody>
    with TickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();
  late UserInfoModel loggedUser;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    final filterValue =
        context.read<VariableStateHandlerCubit<String>>().state ?? "All";

    context.read<TaskInfoBloc>().add(
      TaskInfoGet(
        userId: loggedUser.userId,
        searchValue: _searchController.text,
        filterValue: filterValue,
      ),
    );
  }

  Future<void> _reload() async {
    final filterValue =
        context.read<VariableStateHandlerCubit<String>>().state ?? "All";

    context.read<TaskInfoBloc>().add(
      TaskInfoGet(
        userId: loggedUser.userId,
        searchValue: _searchController.text,
        filterValue: filterValue,
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(appBartitle: "Dash Details"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // ✅ Tab title counts
            BlocBuilder<TaskInfoBloc, TaskInfoState>(
              builder: (context, state) {
                final all = _getAllList(state);

                // ✅ isPending/isOverDue এখন TaskListView ফাইলের extension থেকে আসবে
                final pending = all.where((e) => e.isPending).toList();
                final overDue = all.where((e) => e.isOverDue).toList();

                return SizedBox(
                  height: 34,
                  child: TabBar(
                    controller: _tabController,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: appTheme.primary,
                    unselectedLabelColor: Colors.black87,
                    indicator: BoxDecoration(
                      color: appTheme.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: appTheme.primary),
                    ),
                    tabs: [
                      Tab(text: "All (${all.length})"),
                      Tab(text: "Pending (${pending.length})"),
                      Tab(text: "Over Due (${overDue.length})"),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            Expanded(
              child: BlocBuilder<TaskInfoBloc, TaskInfoState>(
                builder: (context, state) {
                  if (state is TaskInfoLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // ⚠️ যদি তোমার error state নাম TaskInfoError না হয়ে অন্য কিছু হয়
                  // তাহলে নিচের অংশটা তোমার state নাম অনুযায়ী change করো।
                  if (state is TaskInfoError) {
                    return _ErrorView(
                      message: state.error.toString(),
                      onRetry: _reload,
                    );
                  }

                  if (state is TaskInfoSuccess) {
                    final all = state.taskInfoList;
                    final pending = all.where((e) => e.isPending).toList();
                    final overDue = all.where((e) => e.isOverDue).toList();

                    return RefreshIndicator(
                      onRefresh: _reload,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          TaskListView(tasks: all),
                          TaskListView(tasks: pending),
                          TaskListView(tasks: overDue),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
            const SizedBox(height: 35,)
          ],
        ),
      ),
    );
  }

  List<TaskInfo> _getAllList(TaskInfoState state) {
    if (state is TaskInfoSuccess) {
      return state.taskInfoList;
    }
    return const [];
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                "Failed to load data",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black.withOpacity(0.7)),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
