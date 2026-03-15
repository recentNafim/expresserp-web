// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_17_screen/bloc/opm_dash_sm_bloc.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
// import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/cubit/app_info_cubit_cubit.dart';
// import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';
//
// import '../../app_data/repositories/local_data_repository/local_data_repository.dart';
// import '../about/about_page.dart';
//
// import '../company_switch/company_select_login_screen.dart';
// import '../opm_dash_details_screen.dart/opm_dash_details_screen.dart';
// import 'widgets/opm_dash_sm_widget.dart';
//
// class ModulesDashboardScreen extends StatelessWidget {
//   const ModulesDashboardScreen({
//     super.key,
//   });
//   static const String routePath = "/dashboard-screen";
//   static const String routeName = "dashboard-screen";
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => LoginBloc(getService()),
//         ),
//         BlocProvider(
//           create: (context) => AppInfoCubitCubit()..getInfo(),
//         ),
//         BlocProvider(
//           create: (context) => OpmDashSmBloc(getService()),
//         )
//       ],
//       child: const DashboardScreenBody(),
//     );
//   }
// }
//
// class DashboardScreenBody extends StatefulWidget {
//   const DashboardScreenBody({
//     super.key,
//   });
//
//   @override
//   State<DashboardScreenBody> createState() => _DashboardScreenBodyState();
// }
//
// class _DashboardScreenBodyState extends State<DashboardScreenBody> {
//   Map<String, List<String>> groupedModule = {};
//   late UserInfoModel loggedUser;
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<UserMenuBloc>().add(UserMenuGet(userId: loggedUser.userId));
//     context
//         .read<UserOrgBloc>()
//         .add(UserOrgGet(userId: loggedUser.userId, orgType: "prod"));
//     context.read<OpmDashSmBloc>().add(GetOpmDashSm(userId: loggedUser.userId));
//     super.initState();
//   }
//
//
//
//
//
//
//
//   bool _goCompanySelectAfterLogout = false;
//
//   Future<void> _logout({required bool switchCompany}) async {
//     _goCompanySelectAfterLogout = switchCompany;
//
//     // ✅ Switch করলে company local থেকে remove
//     if (switchCompany) {
//       try {
//         await getIt<LocalDataRepository>().clearCompanyFrmLocal();
//       } catch (e) {
//         if (!mounted) return;
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to clear company: $e")),
//         );
//       }
//     }
//
//     if (!mounted) return;
//     context.read<LoginBloc>().add(Logout());
//   }
//
//
//
//
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return RefreshIndicator(
//       onRefresh: () async {
//         // context.read<UserMenuBloc>().add(UserMenuGet(userId: loggedUser.userId));
//
//         context.read<OpmDashSmBloc>().add(GetOpmDashSm(userId: loggedUser.userId));
//
//       },
//       child: Scaffold(
//         body: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 color: appTheme.primary,
//                 borderRadius: const BorderRadius.only(
//                   bottomLeft: Radius.circular(15),
//                   bottomRight: Radius.circular(15),
//                 ),
//               ),
//               padding: const EdgeInsets.all(8),
//               child: Column(
//                 children: [
//                   SizedBox(
//                     height: MediaQuery.of(context).viewPadding.top,
//                   ),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       GestureDetector(
//                         onTap: () {
//                           context.pushNamed(UserProfileScreen.routeName);
//                         },
//                         child: Container(
//                           height: 80,
//                           width: 80,
//                           padding: const EdgeInsets.all(5),
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                               color: appTheme.white,
//                               width: 2,
//                             ),
//                             image: DecorationImage(
//                               fit: BoxFit.fill,
//                               image: AssetImage(
//                                 ImageConstant.malePlaceholder,
//                               ),
//                             ),
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(
//                         width: 10,
//                       ),
//                       Expanded(
//                         child:
//                             BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
//                           builder: (context, state) {
//                             return Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Flexible(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         state.userInfoModel != null
//                                             ? state.userInfoModel!.userName
//                                             : "",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Text(
//                                         "ID: ${state.userInfoModel != null ? state.userInfoModel!.userId : ""}",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Text(
//                                         "Company: ${state.companyModel != null ? state.companyModel!.comName : ""}",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//
//
//
//
//
//
//                                 BlocConsumer<LoginBloc, LoginState>(
//                                   listener: (context, state) {
//                                     if (state is LoginInitial) {
//                                       final goCompany = _goCompanySelectAfterLogout;
//                                       _goCompanySelectAfterLogout = false;
//
//                                       context.pushReplacementNamed(
//                                         goCompany
//                                             ? CompanySelectLoginScreen.routeName
//                                             : LoginScreen.routeName,
//                                       );
//                                     }
//                                   },
//                                   builder: (context, state) {
//                                     return Column(
//                                       mainAxisSize: MainAxisSize.min,
//                                       crossAxisAlignment: CrossAxisAlignment.end,
//                                       children: [
//                                         // ✅ Logout Button
//                                         // ElevatedButton(
//                                         //   style: ElevatedButton.styleFrom().copyWith(
//                                         //     padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
//                                         //       EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                                         //     ),
//                                         //     minimumSize: WidgetStateProperty.all<Size>(
//                                         //       const Size(80, 30),
//                                         //     ),
//                                         //     backgroundColor: const WidgetStatePropertyAll(
//                                         //       Color.fromARGB(255, 151, 21, 11),
//                                         //     ),
//                                         //   ),
//                                         //   onPressed: () {
//                                         //     context.read<LoginBloc>().add(Logout());
//                                         //   },
//                                         //   child: Text(
//                                         //     state is LoginLoading ? "Logging Out.." : "Logout",
//                                         //     style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                                         //   ),
//                                         // ),
//                                         //
//                                         // const SizedBox(height: 6),
//                                         //
//                                         //
//                                         // // ✅ Company Switch Button (Logout-এর নিচে)
//                                         // ElevatedButton(
//                                         //   style: ElevatedButton.styleFrom().copyWith(
//                                         //     padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
//                                         //       EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                                         //     ),
//                                         //     minimumSize: WidgetStateProperty.all<Size>(
//                                         //       const Size(80, 30),
//                                         //     ),
//                                         //     backgroundColor: const WidgetStatePropertyAll(
//                                         //       Color.fromARGB(255, 151, 21, 11),
//                                         //     ),
//                                         //   ),
//                                         //   onPressed: () {
//                                         //
//                                         //     context.pushReplacementNamed(CompanySelectLoginScreen.routeName);
//                                         //
//                                         //   },
//                                         //   child: Text(
//                                         //     "Switch",
//                                         //     style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                                         //   ),
//                                         // ),
//
//
//
//                                         // ✅ Logout Button
//                                         ElevatedButton(
//                                           style: ElevatedButton.styleFrom().copyWith(
//                                             padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
//                                               EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                                             ),
//                                             minimumSize: WidgetStateProperty.all<Size>(const Size(80, 30)),
//                                             backgroundColor: const WidgetStatePropertyAll(Color.fromARGB(255, 151, 21, 11)),
//                                           ),
//                                           onPressed: () async {
//                                             await _logout(switchCompany: false);
//                                           },
//                                           child: Text(
//                                             state is LoginLoading ? "Logging Out.." : "Logout",
//                                             style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                                           ),
//                                         ),
//
//                                         const SizedBox(height: 6),
//
// // ✅ Switch Button
//                                         ElevatedButton(
//                                           style: ElevatedButton.styleFrom().copyWith(
//                                             padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
//                                               EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                                             ),
//                                             minimumSize: WidgetStateProperty.all<Size>(const Size(80, 30)),
//                                             backgroundColor: const WidgetStatePropertyAll(Color.fromARGB(255, 151, 21, 11)),
//                                           ),
//                                           onPressed: () async {
//                                             await _logout(switchCompany: true);
//                                           },
//                                           child: Text(
//                                             "Switch",
//                                             style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                                           ),
//                                         ),
//
//
//
//
//
//                                       ],
//                                     );
//                                   },
//                                 ),
//                               ],
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//
//
//
//
//             BlocBuilder<UserMenuBloc, UserMenuState>(
//               builder: (context, state) {
//                 return Align(
//                   alignment: Alignment.centerRight,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//
//
//                       // IconButton(
//                       //   tooltip: "About",
//                       //   icon: const Icon(Icons.info_outline),
//                       //   onPressed: () {
//                       //
//                       //
//                       //     Navigator.push(
//                       //       context,
//                       //       MaterialPageRoute<void>(
//                       //         builder: (context) =>  const ExpressErpAboutScreen(),
//                       //       ),
//                       //     );
//                       //
//                       //
//                       //
//                       //   },
//                       // ),
//
//                       SizedBox(width: 10,),
//
//
//
//                       PopupMenuButton(
//                         itemBuilder: (context) {
//                           if (state is UserMenuSuccess) {
//                             return [
//                               ...List.generate(state.menuItems.length, (index) {
//                                 return PopupMenuItem(
//                                   child: OPMSubModuleWidget(
//                                     title: state.menuItems
//                                             .elementAt(index)
//                                             .moduleName ??
//                                         "",
//                                     onTap: () {
//                                       // context.pop();
//                                       if (state.menuItems
//                                           .elementAt(index)
//                                           .moduleName!
//                                           .isNotEmpty) {
//                                         context.pushNamed(
//                                           ModuleScreen.routeName,
//                                           extra: state.menuItems
//                                               .elementAt(index)
//                                               .moduleName,
//                                         );
//                                       }
//                                     },
//                                   ),
//                                 );
//                               })
//                             ];
//                           }
//                           return [];
//                         },
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//
//
//
//
//             Expanded(
//               child: BlocBuilder<OpmDashSmBloc, OpmDashSmState>(
//                 builder: (context, state) {
//                   if (state is OpmDashSmLoading) {
//                     return const Center(
//                       child: CircularProgressIndicator(),
//                     );
//                   }
//                   if (state is OpmDashSmSuccess) {
//                     List<Map<String, Map<String, dynamic>>> list = [];
//
//                     var prodSts = state.dashReport.prodDtlStatus?.first;
//                     var jobSts = state.dashReport.jobDetailsStatus?.first;
//                     var batchSts = state.dashReport.batchStatus?.first;
//                     var exportSts = state.dashReport.extDtlStatus?.first;
//                     if (jobSts != null) {
//                       list.add({"Task Status": jobSts.toTabMap()});
//                     }
//                     if (prodSts != null) {
//                       list.add({"Product Status": prodSts.toTabMap()});
//                     }
//
//                     if (batchSts != null) {
//                       list.add({"Batch Status": batchSts.toTabMap()});
//                     }
//                     if (exportSts != null) {
//                       list.add({"Export Status": exportSts.toTabMap()});
//                     }
//                     return GridView.builder(
//                       itemCount: list.length,
//                       padding: const EdgeInsets.symmetric(horizontal: 10),
//
//                       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 10,
//                         mainAxisSpacing: 10,
//                         mainAxisExtent: MediaQuery.of(context).size.height * .25, // ✅ 0.185 → 0.28/0.30
//                       ),
//
//                       // gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                       //     crossAxisCount: 2,
//                       //     crossAxisSpacing: 15,
//                       //     mainAxisSpacing: 15,
//                       //     mainAxisExtent:
//                       //         MediaQuery.of(context).size.height * 0.185
//                       //     // childAspectRatio: (itemWidth / itemHeight),
//                       //     ),
//
//
//
//                       itemBuilder: (context, index) {
//                         return OpmDashSmWidget(
//                           data: list[index].entries.first.value,
//                           lable: list[index].entries.first.key,
//                           onTap: () {
//
//                             if(list[index].entries.first.key=="Task Status") {
//                               context.pushNamed(OpmDashDetailsScreen.routeName);
//                             }
//
//                             debugPrint("+++++++++++++++++${list[index].entries.first.key}++++++++++++++++++++++");
//
//
//                             // Navigator.push(
//                             //   context,
//                             //   MaterialPageRoute<void>(builder: (context) => OpmDashDetailsScreen ()),
//                             // );
//
//
//
//                           },
//                         );
//                       },
//                     );
//                   }
//                   return Container();
//                 },
//               ),
//             )
//           ],
//         ),
//         bottomNavigationBar: Container(
//           height: 30,
//           decoration: BoxDecoration(
//             color: appTheme.primary,
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(8),
//               topRight: Radius.circular(8),
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 "Version:",
//                 style: textTheme.bodyMedium!.copyWith(
//                   color: appTheme.white,
//                 ),
//               ),
//               const SizedBox(
//                 width: 10,
//               ),
//               BlocBuilder<AppInfoCubitCubit, String?>(
//                 builder: (context, state) {
//                   if (state != null) {
//                     return Text(
//                       state,
//                       style: textTheme.bodyMedium!.copyWith(
//                         color: appTheme.white,
//                       ),
//                     );
//                   }
//                   return const SizedBox.shrink();
//                 },
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
//
//
//
//
//
//


















import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/image_constant.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_17_screen/bloc/opm_dash_sm_bloc.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/cubit/app_info_cubit_cubit.dart';
import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';

import '../company_switch/company_select_login_screen.dart';
import '../opm_dash_details_screen.dart/opm_dash_details_screen.dart';
import 'widgets/opm_dash_sm_widget.dart';

class ModulesDashboardScreen extends StatelessWidget {
  const ModulesDashboardScreen({super.key});

  static const String routePath = "/dashboard-screen";
  static const String routeName = "dashboard-screen";

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => LoginBloc(getService()),
        ),
        BlocProvider(
          create: (context) => AppInfoCubitCubit()..getInfo(),
        ),
        BlocProvider(
          create: (context) => OpmDashSmBloc(getService()),
        ),
      ],
      child: const DashboardScreenBody(),
    );
  }
}

class DashboardScreenBody extends StatefulWidget {
  const DashboardScreenBody({super.key});

  @override
  State<DashboardScreenBody> createState() => _DashboardScreenBodyState();
}

class _DashboardScreenBodyState extends State<DashboardScreenBody> {
  late UserInfoModel loggedUser;
  bool _goCompanySelectAfterLogout = false;

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<UserMenuBloc>().add(UserMenuGet(userId: loggedUser.userId));
    context
        .read<UserOrgBloc>()
        .add(UserOrgGet(userId: loggedUser.userId, orgType: "prod"));
    context.read<OpmDashSmBloc>().add(GetOpmDashSm(userId: loggedUser.userId));
  }

  Future<void> _logout({required bool switchCompany}) async {
    _goCompanySelectAfterLogout = switchCompany;

    if (switchCompany) {
      try {
        await getIt<LocalDataRepository>().clearCompanyFrmLocal();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to clear company: $e")),
        );
      }
    }

    if (!mounted) return;
    context.read<LoginBloc>().add(Logout());
  }

  List<_DashboardCardItem> _buildDashboardCards(dynamic dashReport) {
    final raw = _safeToMap(dashReport);
    final List<_DashboardCardItem> list = [];

    final List<Map<String, dynamic>> jobList =
    _asMapList(raw['job_details_status']);
    final List<Map<String, dynamic>> dc1List = _asMapList(raw['DC1']);
    final List<Map<String, dynamic>> dc2List = _asMapList(raw['DC2']);
    final List<Map<String, dynamic>> dc3List = _asMapList(raw['DC3']);
    final List<Map<String, dynamic>> dc4List = _asMapList(raw['DC4']);

    if (jobList.isNotEmpty) {
      final job = jobList.first;
      list.add(
        _DashboardCardItem(
          label: "Task Status",
          data: {
            "Total Task": _toInt(job['Total_Task']),
            "Complete": _toInt(job['Complate_Task']),
            "Pending": _toInt(job['Pending_Task']),
            "Complete %": _toDouble(job['Task_Com_p']),
            "Pending %": _toDouble(job['Task_Pending_P']),
          },
        ),
      );
    }

    void addDcCard(List<Map<String, dynamic>> dcList, String fallbackTitle) {
      if (dcList.isEmpty) return;

      final dc = dcList.first;
      list.add(
        _DashboardCardItem(
          label: (dc['title']?.toString().trim().isNotEmpty ?? false)
              ? dc['title'].toString()
              : fallbackTitle,
          data: {
            "PO": _toInt(dc['TOTAL_PO']),
            "Item Code": _toInt(dc['TOTAL_ITEM_CODE']),
            "Qty": _toInt(dc['TOTAL_QTY']),
            "CTN Qty": _toInt(dc['TOTAL_CTN_QTY']),
          },
        ),
      );
    }

    addDcCard(dc1List, "W1");
    addDcCard(dc2List, "W2");
    addDcCard(dc3List, "W3");
    addDcCard(dc4List, "W4");

    return list;
  }

  Map<String, dynamic> _safeToMap(dynamic value) {
    if (value == null) return {};

    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    try {
      final dynamic jsonMap = value.toJson();
      if (jsonMap is Map<String, dynamic>) {
        return jsonMap;
      }
      if (jsonMap is Map) {
        return Map<String, dynamic>.from(jsonMap);
      }
    } catch (_) {}

    try {
      final statusCode = _readProperty(value, 'statusCode');
      final message = _readProperty(value, 'message');

      final jobDetailsStatus = _readProperty(value, 'jobDetailsStatus');
      final dc1 = _readProperty(value, 'dc1');
      final dc2 = _readProperty(value, 'dc2');
      final dc3 = _readProperty(value, 'dc3');
      final dc4 = _readProperty(value, 'dc4');

      return {
        'status_code': statusCode,
        'message': message,
        'job_details_status': _safeListToMapList(jobDetailsStatus),
        'DC1': _safeListToMapList(dc1),
        'DC2': _safeListToMapList(dc2),
        'DC3': _safeListToMapList(dc3),
        'DC4': _safeListToMapList(dc4),
      };
    } catch (_) {
      return {};
    }
  }

  dynamic _readProperty(dynamic obj, String key) {
    try {
      switch (key) {
        case 'statusCode':
          return obj.statusCode;
        case 'message':
          return obj.message;
        case 'jobDetailsStatus':
          return obj.jobDetailsStatus;
        case 'dc1':
          return obj.dc1;
        case 'dc2':
          return obj.dc2;
        case 'dc3':
          return obj.dc3;
        case 'dc4':
          return obj.dc4;
      }
    } catch (_) {}
    return null;
  }

  List<Map<String, dynamic>> _safeListToMapList(dynamic value) {
    if (value == null) return [];
    if (value is! List) return [];

    return value.map<Map<String, dynamic>>((e) {
      if (e is Map<String, dynamic>) return e;
      if (e is Map) return Map<String, dynamic>.from(e);

      try {
        final json = e.toJson();
        if (json is Map<String, dynamic>) return json;
        if (json is Map) return Map<String, dynamic>.from(json);
      } catch (_) {}

      return {};
    }).toList();
  }

  List<Map<String, dynamic>> _asMapList(dynamic value) {
    if (value == null) return [];
    if (value is! List) return [];

    return value.map<Map<String, dynamic>>((e) {
      if (e is Map<String, dynamic>) return e;
      if (e is Map) return Map<String, dynamic>.from(e);
      return {};
    }).toList();
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<OpmDashSmBloc>().add(GetOpmDashSm(userId: loggedUser.userId));
      },
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: appTheme.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
              ),
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).viewPadding.top,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          context.pushNamed(UserProfileScreen.routeName);
                        },
                        child: Container(
                          height: 80,
                          width: 80,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: appTheme.white,
                              width: 2,
                            ),
                            image: DecorationImage(
                              fit: BoxFit.fill,
                              image: AssetImage(
                                ImageConstant.malePlaceholder,
                              ),
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
                          builder: (context, state) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.userInfoModel != null
                                            ? state.userInfoModel!.userName
                                            : "",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.white,
                                        ),
                                      ),
                                      Text(
                                        "ID: ${state.userInfoModel != null ? state.userInfoModel!.userId : ""}",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.white,
                                        ),
                                      ),
                                      Text(
                                        "Company: ${state.companyModel != null ? state.companyModel!.comName : ""}",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                BlocConsumer<LoginBloc, LoginState>(
                                  listener: (context, state) {
                                    if (state is LoginInitial) {
                                      final goCompany = _goCompanySelectAfterLogout;
                                      _goCompanySelectAfterLogout = false;

                                      context.pushReplacementNamed(
                                        goCompany
                                            ? CompanySelectLoginScreen.routeName
                                            : LoginScreen.routeName,
                                      );
                                    }
                                  },
                                  builder: (context, state) {
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom().copyWith(
                                            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                                              EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                            ),
                                            minimumSize: WidgetStateProperty.all<Size>(
                                              const Size(80, 30),
                                            ),
                                            backgroundColor: const WidgetStatePropertyAll(
                                              Color.fromARGB(255, 151, 21, 11),
                                            ),
                                          ),
                                          onPressed: () async {
                                            await _logout(switchCompany: false);
                                          },
                                          child: Text(
                                            state is LoginLoading ? "Logging Out.." : "Logout",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom().copyWith(
                                            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                                              EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                            ),
                                            minimumSize: WidgetStateProperty.all<Size>(
                                              const Size(80, 30),
                                            ),
                                            backgroundColor: const WidgetStatePropertyAll(
                                              Color.fromARGB(255, 151, 21, 11),
                                            ),
                                          ),
                                          onPressed: () async {
                                            await _logout(switchCompany: true);
                                          },
                                          child: Text(
                                            "Switch",
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            BlocBuilder<UserMenuBloc, UserMenuState>(
              builder: (context, state) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 10),
                      PopupMenuButton(
                        itemBuilder: (context) {
                          if (state is UserMenuSuccess) {
                            return [
                              ...List.generate(state.menuItems.length, (index) {
                                return PopupMenuItem(
                                  child: OPMSubModuleWidget(
                                    title: state.menuItems.elementAt(index).moduleName ?? "",
                                    onTap: () {
                                      if (state.menuItems
                                          .elementAt(index)
                                          .moduleName!
                                          .isNotEmpty) {
                                        context.pushNamed(
                                          ModuleScreen.routeName,
                                          extra: state.menuItems.elementAt(index).moduleName,
                                        );
                                      }
                                    },
                                  ),
                                );
                              }),
                            ];
                          }
                          return [];
                        },
                      ),
                    ],
                  ),
                );
              },
            ),

            Expanded(
              child: BlocBuilder<OpmDashSmBloc, OpmDashSmState>(
                builder: (context, state) {
                  if (state is OpmDashSmLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is OpmDashSmSuccess) {
                    final cards = _buildDashboardCards(state.dashReport);

                    if (cards.isEmpty) {
                      return const Center(
                        child: Text("No dashboard data found"),
                      );
                    }

                    return GridView.builder(
                      itemCount: cards.length,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: MediaQuery.of(context).size.height * .25,
                      ),
                      itemBuilder: (context, index) {
                        final item = cards[index];

                        return OpmDashSmWidget(
                          data: item.data,
                          lable: item.label,
                          onTap: () {
                            if (item.label == "Task Status") {
                              context.pushNamed(OpmDashDetailsScreen.routeName);
                            }
                          },
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          height: 30,
          decoration: BoxDecoration(
            color: appTheme.primary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Version:",
                style: textTheme.bodyMedium!.copyWith(
                  color: appTheme.white,
                ),
              ),
              const SizedBox(width: 10),
              BlocBuilder<AppInfoCubitCubit, String?>(
                builder: (context, state) {
                  if (state != null) {
                    return Text(
                      state,
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.white,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardCardItem {
  final String label;
  final Map<String, dynamic> data;

  const _DashboardCardItem({
    required this.label,
    required this.data,
  });
}