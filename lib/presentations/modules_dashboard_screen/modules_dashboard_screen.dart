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

















import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/image_constant.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/cubit/app_info_cubit_cubit.dart';
import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';

import '../company_switch/company_select_login_screen.dart';
import '../opm_dash_details_screen.dart/opm_dash_details_screen.dart';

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

  bool _isDashboardLoading = true;
  String? _dashboardError;
  List<_DashboardCardItem> _cards = const [];

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<UserMenuBloc>().add(UserMenuGet(userId: loggedUser.userId));
    context
        .read<UserOrgBloc>()
        .add(UserOrgGet(userId: loggedUser.userId, orgType: "prod"));

    _loadDashboard();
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

  Future<void> _loadDashboard() async {
    if (mounted) {
      setState(() {
        _isDashboardLoading = true;
        _dashboardError = null;
      });
    }

    try {
      final uri = Uri.parse(
        'https://ego.rflgroupbd.com:8077/ords/rpro/batch/opmDashboardSM?userid=${loggedUser.userId}',
      );

      final response = await http.post(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load dashboard data');
      }

      final Map<String, dynamic> jsonMap =
      jsonDecode(response.body) as Map<String, dynamic>;

      final parsed = _DashboardApiResponse.fromJson(jsonMap);

      if (!mounted) return;
      setState(() {
        _cards = parsed.toCards();
        _isDashboardLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dashboardError = e.toString();
        _isDashboardLoading = false;
        _cards = const [];
      });
    }
  }

  Widget _buildScrollableDashboardBody() {
    if (_isDashboardLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (_dashboardError != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 80),
          Center(
            child: Text(
              _dashboardError!,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }

    if (_cards.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(child: Text("No dashboard data found")),
        ],
      );
    }

    return GridView.builder(
      // padding: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 30),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: MediaQuery.of(context).size.height * .25,
      ),
      itemBuilder: (context, index) {
        final item = _cards[index];

        return _DashboardStatCard(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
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
                SizedBox(height: MediaQuery.of(context).viewPadding.top),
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
                            image: AssetImage(ImageConstant.malePlaceholder),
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
                                      state.userInfoModel?.userName ?? "",
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: appTheme.white,
                                      ),
                                    ),
                                    Text(
                                      "ID: ${state.userInfoModel?.userId ?? ""}",
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: appTheme.white,
                                      ),
                                    ),
                                    Text(
                                      "Company: ${state.companyModel?.comName ?? ""}",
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
                                    final goCompany =
                                        _goCompanySelectAfterLogout;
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
                                        style: ElevatedButton.styleFrom()
                                            .copyWith(
                                          padding: const WidgetStatePropertyAll<
                                              EdgeInsetsGeometry>(
                                            EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                          ),
                                          minimumSize:
                                          WidgetStateProperty.all<Size>(
                                            const Size(80, 30),
                                          ),
                                          backgroundColor:
                                          const WidgetStatePropertyAll(
                                            Color.fromARGB(255, 151, 21, 11),
                                          ),
                                        ),
                                        onPressed: () async {
                                          await _logout(
                                            switchCompany: false,
                                          );
                                        },
                                        child: Text(
                                          state is LoginLoading
                                              ? "Logging Out.."
                                              : "Logout",
                                          style: textTheme.bodyMedium!.copyWith(
                                            color: appTheme.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom()
                                            .copyWith(
                                          padding: const WidgetStatePropertyAll<
                                              EdgeInsetsGeometry>(
                                            EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                          ),
                                          minimumSize:
                                          WidgetStateProperty.all<Size>(
                                            const Size(80, 30),
                                          ),
                                          backgroundColor:
                                          const WidgetStatePropertyAll(
                                            Color.fromARGB(255, 151, 21, 11),
                                          ),
                                        ),
                                        onPressed: () async {
                                          await _logout(
                                            switchCompany: true,
                                          );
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
              final menuItems = state is UserMenuSuccess
                  ? state.menuItems
                  .where((e) => (e.moduleName ?? "").trim().isNotEmpty)
                  .toList()
                  : [];

              return Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 10),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        context.pushNamed(
                          ModuleScreen.routeName,
                          extra: value,
                        );
                      },
                      itemBuilder: (context) {
                        return menuItems
                            .map(
                              (item) => PopupMenuItem<String>(
                            value: item.moduleName!,
                            child: Text(
                              item.moduleName!,
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        )
                            .toList();
                      },
                    ),
                  ],
                ),
              );
            },
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadDashboard,
              child: _buildScrollableDashboardBody(),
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
    );
  }
}

class _DashboardApiResponse {
  final _TaskStatus? taskStatus;
  final List<_DcStatus> dc1;
  final List<_DcStatus> dc2;
  final List<_DcStatus> dc3;
  final List<_DcStatus> dc4;

  const _DashboardApiResponse({
    required this.taskStatus,
    required this.dc1,
    required this.dc2,
    required this.dc3,
    required this.dc4,
  });

  factory _DashboardApiResponse.fromJson(Map<String, dynamic> json) {
    final jobList = (json['job_details_status'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return _DashboardApiResponse(
      taskStatus:
      jobList.isNotEmpty ? _TaskStatus.fromJson(jobList.first) : null,
      dc1: (json['DC1'] as List? ?? [])
          .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      dc2: (json['DC2'] as List? ?? [])
          .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      dc3: (json['DC3'] as List? ?? [])
          .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      dc4: (json['DC4'] as List? ?? [])
          .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  List<_DashboardCardItem> toCards() {
    final list = <_DashboardCardItem>[];

    if (taskStatus != null) {
      list.add(
        _DashboardCardItem(
          label: "Task Status",
          data: taskStatus!.toTabMap(),
        ),
      );
    }

    void addDc(List<_DcStatus> source, String fallback) {
      if (source.isEmpty) return;
      final first = source.first;
      list.add(
        _DashboardCardItem(
          label: first.title.trim().isNotEmpty ? first.title : fallback,
          data: first.toTabMap(),
        ),
      );
    }

    addDc(dc1, "W1");
    addDc(dc2, "W2");
    addDc(dc3, "W3");
    addDc(dc4, "W4");

    return list;
  }
}

class _TaskStatus {
  final int totalTask;
  final int completeTask;
  final int pendingTask;
  final double completePercent;
  final double pendingPercent;

  const _TaskStatus({
    required this.totalTask,
    required this.completeTask,
    required this.pendingTask,
    required this.completePercent,
    required this.pendingPercent,
  });

  factory _TaskStatus.fromJson(Map<String, dynamic> json) {
    return _TaskStatus(
      totalTask: _toInt(json['Total_Task']),
      completeTask: _toInt(json['Complate_Task']),
      pendingTask: _toInt(json['Pending_Task']),
      completePercent: _toDouble(json['Task_Com_p']),
      pendingPercent: _toDouble(json['Task_Pending_P']),
    );
  }

  Map<String, dynamic> toTabMap() {
    return {
      "Total Task": totalTask,
      "Complete": completeTask,
      "Pending": pendingTask,
      "Complete %": completePercent,
      "Pending %": pendingPercent,
    };
  }
}

class _DcStatus {
  final String title;
  final int totalPo;
  final int totalItemCode;
  final int totalQty;
  final int totalCtnQty;

  const _DcStatus({
    required this.title,
    required this.totalPo,
    required this.totalItemCode,
    required this.totalQty,
    required this.totalCtnQty,
  });

  factory _DcStatus.fromJson(Map<String, dynamic> json) {
    return _DcStatus(
      title: json['title']?.toString() ?? '',
      totalPo: _toInt(json['TOTAL_PO']),
      totalItemCode: _toInt(json['TOTAL_ITEM_CODE']),
      totalQty: _toInt(json['TOTAL_QTY']),
      totalCtnQty: _toInt(json['TOTAL_CTN_QTY']),
    );
  }

  Map<String, dynamic> toTabMap() {
    return {
      "PO": totalPo,
      "Item Code": totalItemCode,
      "Qty": totalQty,
      "CTN Qty": totalCtnQty,
    };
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

class _DashboardStatCard extends StatelessWidget {
  const _DashboardStatCard({
    required this.data,
    required this.lable,
    this.onTap,
    this.height = 240,
  });

  final Map<String, dynamic> data;
  final String lable;
  final VoidCallback? onTap;
  final double height;

  double _readDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().replaceAll('%', '').trim()) ?? 0.0;
  }

  bool _isPercentKey(String key) {
    final k = key.trim().toLowerCase();
    return k == 'complete %' || k == 'pending %';
  }

  String _formatValue(dynamic value) {
    if (value == null) return "0";

    if (value is int) return _comma(value);
    if (value is double) {
      if (value == value.roundToDouble()) return _comma(value.toInt());
      return value.toStringAsFixed(2);
    }
    if (value is num) {
      final d = value.toDouble();
      if (d == d.roundToDouble()) return _comma(d.toInt());
      return d.toStringAsFixed(2);
    }

    final parsed = num.tryParse(value.toString().replaceAll(',', ''));
    if (parsed != null) {
      if (parsed == parsed.roundToDouble()) return _comma(parsed.toInt());
      return parsed.toStringAsFixed(2);
    }

    return value.toString();
  }

  String _comma(int value) {
    final str = value.toString();
    final chars = str.split('').reversed.toList();
    final buffer = StringBuffer();
    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) buffer.write(',');
      buffer.write(chars[i]);
    }
    return buffer.toString().split('').reversed.join();
  }

  @override
  Widget build(BuildContext context) {
    final complete = _readDouble(data['Complete %']);
    final pending = _readDouble(data['Pending %']);
    final showChart = lable == "Task Status" && (complete + pending) > 0;

    final visibleEntries =
    data.entries.where((e) => !_isPercentKey(e.key)).toList();

    return SizedBox(
      height: height,
      child: Material(
        borderRadius: BorderRadius.circular(8),
        elevation: 15,
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: appTheme.primary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: appTheme.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(color: appTheme.primary),
                    child: Center(
                      child: Text(
                        lable,
                        style: textTheme.bodyMedium!.copyWith(
                          color: appTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            ...List.generate(
                              visibleEntries.length,
                                  (index) {
                                final entry = visibleEntries[index];
                                return Padding(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          entry.key,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall!.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _formatValue(entry.value),
                                        style: textTheme.bodySmall!.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            if (showChart) ...[
                              const SizedBox(height: 10),
                              _MadeDuePieChart(
                                made: complete,
                                due: pending,
                                madeColor: Colors.green,
                                dueColor: Colors.amber,
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MadeDuePieChart extends StatelessWidget {
  const _MadeDuePieChart({
    required this.made,
    required this.due,
    required this.madeColor,
    required this.dueColor,
  });

  final double made;
  final double due;
  final Color madeColor;
  final Color dueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CustomPaint(
            painter: _PiePainter(
              made: made,
              due: due,
              madeColor: madeColor,
              dueColor: dueColor,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _LegendRow(color: Colors.green, text: "Complete"),
              SizedBox(height: 6),
              _LegendRow(color: Colors.amber, text: "Pending"),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodySmall!.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({
    required this.made,
    required this.due,
    required this.madeColor,
    required this.dueColor,
  });

  final double made;
  final double due;
  final Color madeColor;
  final Color dueColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = made + due;
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final strokeWidth = radius * 0.35;
    final rect =
    Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final madeSweep = (made / total) * math.pi * 2;
    final dueSweep = (due / total) * math.pi * 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double start = -math.pi / 2;

    paint.color = madeColor;
    canvas.drawArc(rect, start, madeSweep, false, paint);

    start += madeSweep;
    paint.color = dueColor;
    canvas.drawArc(rect, start, dueSweep, false, paint);

    final tp = TextPainter(
      text: TextSpan(
        text: "${made.toStringAsFixed(0)}%",
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w900,
          fontSize: 12,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) {
    return oldDelegate.made != made ||
        oldDelegate.due != due ||
        oldDelegate.madeColor != madeColor ||
        oldDelegate.dueColor != dueColor;
  }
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