import 'package:pran_rfl_erp/presentations/factory_dashboard/factory_dashboard_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/smpl_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/presentations/company_select_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/energy/energy_c_2_screen/energy_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/inv_c_10_screen.dart'
    show InvC10Screen;
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/inv_c_11_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_12_screen/inv_c_12_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_13_screen/inv_c_13_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_14_screen/inv_c_14_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_1_screen/inv_c_1_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_2_screen/inv_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_3_screen/inv_c_3_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_6_screen/inv_c_6_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_7_screen/inv_c_7_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_8_screen/inv_c_8_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_9_screen/inv_c_9_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_10_A_screen/om_c_10_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_1_screen/om_c_1_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_2_screen/om_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_3_screen/om_c_3_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/om_c_9_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_25_screen/opm_c_25_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_26_screen/opm_c_26_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_27_screen/opm_c_27_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_28_screen/opm_c_28_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_30_screen/opm_c_30_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_4_screen/po_c_4_screen.dart';
import 'package:pran_rfl_erp/presentations/print_smpl_qr_screen/print_smpl_qr_screen.dart';
import 'package:pran_rfl_erp/presentations/smpl_qr_list_screen/smpl_qr_list_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_3_screen/po_c_3_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_2_screen/project_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_8_screen/om_c_8_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_9_screen/project_c_9_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/opm_c_10_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_15_screen/opm_c_15_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_17_screen/opm_c_17_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_19_screen/opm_c_19_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_1_screen/opm_c_1_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_21_screen/opm_c_21_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_22_screen/opm_c_22_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/opm_c_24_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/opm_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_4_screen/opm_c_4_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_3_screen/opm_c_3_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_8_screen/opm_c_8_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/opm_c_9_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/po_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_7_screen/project_c_7_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/project_forms/project_c_8_screen/project_c_8_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_1_screen/sys_admin_c_1_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_2_screen/sys_admin_c_2_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_3_screen/sys_admin_c_3_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_5_screen/sys_admin_c_5_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_6_screen/sys_admin_c_6_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_7_screen/sys_admin_c_7_screen.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
import 'package:pran_rfl_erp/presentations/opm_dash_details_screen.dart/opm_dash_details_screen.dart';
import 'package:pran_rfl_erp/presentations/opm_prod_supervisor_screen/opm_prod_supervisor_screen.dart';
import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
import 'package:pran_rfl_erp/presentations/print_grn_qr_screen/print_grn_qr_screen.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';

import 'package:pran_rfl_erp/presentations/splash_screen/splash_screen.dart';
import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';
import 'package:pran_rfl_erp/presentations/user_profile/user_profile_update_screen/user_profile_update_screen.dart';

import '../../presentations/company_switch/company_select_login_screen.dart';
import '../../presentations/forms/energy/energy_c_3_screen/energy_c_3_screen.dart';
import '../../presentations/forms/energy/energy_c_4_screen/energy_c_4_screen.dart';
import '../../presentations/forms/energy/energy_c_5_screen/energy_c_5_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_15_screen/inv_c_15_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_16_screen/inv_c_16_screen.dart';
// import '../../presentations/forms/inv_forms/inv_c_18_screen/inv_c_18_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_19_screen/inv_c_19_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_20_screen/inv_c_20_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_21_screen/inv_c_21_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_22_screen/inv_c_22_screen.dart';
import '../../presentations/forms/inv_forms/inv_c_39_screen/inv_c_39_screen.dart';
import '../../presentations/forms/om_forms/om_c_10_screen/om_c_10_screen.dart';
import '../../presentations/forms/om_forms/om_c_11_screen/om_c_11_screen.dart';
import '../../presentations/forms/om_forms/om_c_12_screen/om_c_12_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_11_screen/opm_c_11_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_31_screen/opm_c_31_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_32_screen/opm_c_32_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_35_screen/opm_c_35_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_36_screen/opm_c_36_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_37_screen/opm_c_37_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_38_screen/opm_c_38_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_39_screen/opm_c_39_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_40_screen/opm_c_40_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_41_screen/opm_c_41_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_42_screen/opm_c_42_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_43_screen/opm_c_43_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_44_screen/opm_c_44_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_45_screen/opm_c_45_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_46_screen/opm_c_46_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_47_screen/opm_c_47_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_48_screen/opm_c_48_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_49_screen/opm_c_49_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_50_screen/opm_c_50_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_51_screen/opm_c_51_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_52_screen/opm_c_52_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_53_screen/opm_c_53_screen.dart';
import '../../presentations/forms/opm_forms/opm_c_54_screen/opm_c_54_screen.dart';
import '../../presentations/forms/po_forms/po_c_10_screen/po_c_10_screen.dart';
import '../../presentations/forms/po_forms/po_c_11_screen/po_c_11_screen.dart';
import '../../presentations/forms/po_forms/po_c_5_screen/po_c_5_screen.dart';
import '../../presentations/forms/po_forms/po_c_6_screen/po_c_6_screen.dart';
import '../../presentations/forms/po_forms/po_c_7_screen/po_c_7_screen.dart';
import '../../presentations/forms/po_forms/po_c_8_screen/po_c_8_screen.dart';
import '../../presentations/forms/po_forms/po_c_9_screen/po_c_9_screen.dart';
import '../../presentations/forms/sys_admin_forms/sys_admin_c_10_screen/sys_admin_c_10_screen.dart';
import '../../presentations/forms/sys_admin_forms/sys_admin_c_8_screen/sys_admin_c_8_screen.dart';
import '../../presentations/forms/sys_admin_forms/sys_admin_c_9_screen/sys_admin_c_9_screen.dart';

class AppNavigation {
  AppNavigation._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    // initialLocation: ModulesDashboardScreen.routePath,
    initialLocation: SplashScreen.routePath,
    overridePlatformDefaultLocation: kIsWeb,
    redirect: (context, state) async {
      if (!kIsWeb) return null;
      final path = state.uri.path;
      // Login owns company selection in adaptive_mobile_tablet.
      // It must be reachable before a company or user has been saved.
      if (path == SplashScreen.routePath ||
          path == LoginScreen.routePath ||
          path == CompanySelectScreen.routePath) {
        return null;
      }
      final repository = getService<LocalDataRepository>();
      final company = await repository.getCompany();
      final user = await repository.getLoggedUser();
      if (company == null || user == null) {
        return LoginScreen.routePath;
      }
      return null;
    },
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SplashScreen.routePath,
        name: SplashScreen.routeName,
        builder: (context, state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: LoginScreen.routePath,
        name: LoginScreen.routeName,
        builder: (context, state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: CompanySelectScreen.routePath,
        name: CompanySelectScreen.routeName,
        builder: (context, state) {
          return const CompanySelectScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: ModulesDashboardScreen.routePath,
        name: ModulesDashboardScreen.routeName,
        builder: (context, state) {
          return const ModulesDashboardScreen();
        },
        routes: [
          GoRoute(
            parentNavigatorKey: _rootNavigatorKey,
            path: UserProfileScreen.routePath,
            name: UserProfileScreen.routeName,
            builder: (context, state) {
              return const UserProfileScreen();
            },
            routes: [
              GoRoute(
                parentNavigatorKey: _rootNavigatorKey,
                path: UserProfileUpdateScreen.routePath,
                name: UserProfileUpdateScreen.routeName,
                builder: (context, state) {
                  return const UserProfileUpdateScreen();
                },
              ),
            ],
          ),
        ],
      ),
      if (kIsWeb)
        GoRoute(
          parentNavigatorKey: _rootNavigatorKey,
          path: FactoryDashboardScreen.routePath,
          name: FactoryDashboardScreen.routeName,
          builder: (context, state) => const FactoryDashboardScreen(),
        ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: ModuleScreen.routePath,
        name: ModuleScreen.routeName,
        builder: (context, state) {
          return ModuleScreen(moduleName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SmplQrListScreen.routePath,
        name: SmplQrListScreen.routeName,
        builder: (context, state) {
          return const SmplQrListScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PrintQrScreen.routePath,
        name: PrintQrScreen.routeName,
        builder: (context, state) {
          var map = state.extra as Map<String, dynamic>;

          return PrintQrScreen(
            userBatchQrData: map["userBatchQrData"] as UserBatchQrData,
            userQrPrintBlocCtx: map["userQrPrintBlocCtx"] as BuildContext,
            userOrg: map["userOrg"] as UserOrg,
            type: map["type"] as String,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PrintSmplQrScreen.routePath,
        name: PrintSmplQrScreen.routeName,
        builder: (context, state) {
          var map = state.extra as Map<String, dynamic>;

          return PrintSmplQrScreen(
            sampleColQr: map["sampleColQr"] as SampleColQr,
            qrPrintListBlocCtx: map["qrPrintListBlocCtx"] as BuildContext,
          );
        },
      ),




      // GoRoute(
      //   parentNavigatorKey: _rootNavigatorKey,
      //   path: PrintGrnQrScreen.routePath,
      //   name: PrintGrnQrScreen.routeName,
      //   builder: (context, state) {
      //     var map = state.extra as Map<String, dynamic>;
      //     return PrintGrnQrScreen(
      //       grnQrData: map["grnQrData"] as GrnQr,
      //       grnQrPrintBlocCtx: map["grnQrPrintBlocCtx"] as BuildContext,
      //     );
      //   },
      // ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PrintGrnQrScreen.routePath,
        name: PrintGrnQrScreen.routeName,
        builder: (context, state) {
          final map = state.extra as Map<String, dynamic>;

          return PrintGrnQrScreen(
            grnQrData: map["grnQrData"] as GrnQr,

            grnQrPrintBlocCtx:
            map["grnQrPrintBlocCtx"] as BuildContext,

            // PO Number previous screen থেকে আসবে
            poNo: map["poNo"]?.toString() ?? "",

            // GRN Number previous screen থেকে আসবে
            grnNo: map["grnNo"]?.toString() ?? "",
          );
        },
      ),




      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmDashDetailsScreen.routePath,
        name: OpmDashDetailsScreen.routeName,
        builder: (context, state) {
          return const OpmDashDetailsScreen();
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmProdSupervisorScreen.routePath,
        name: OpmProdSupervisorScreen.routeName,
        builder: (context, state) {
          return const OpmProdSupervisorScreen();
        },
      ),


      GoRoute(
        path: CompanySelectLoginScreen.routePath,
        name: CompanySelectLoginScreen.routeName,
        builder: (context, state) => const CompanySelectLoginScreen(),
      ),



      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC1Screen.routePath,
        name: OpmC1Screen.routeName,
        builder: (context, state) {
          return OpmC1Screen(fromName: state.extra as String);
        },
      ),



      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC2Screen.routePath,
        name: OpmC2Screen.routeName,
        builder: (context, state) {
          return OpmC2Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC3Screen.routePath,
        name: OpmC3Screen.routeName,
        builder: (context, state) {
          return OpmC3Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC25Screen.routePath,
        name: OpmC25Screen.routeName,
        builder: (context, state) {
          return OpmC25Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC4Screen.routePath,
        name: OpmC4Screen.routeName,
        builder: (context, state) {
          return OpmC4Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC8Screen.routePath,
        name: OpmC8Screen.routeName,
        builder: (context, state) {
          return OpmC8Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC9Screen.routePath,
        name: OpmC9Screen.routeName,
        builder: (context, state) {
          return OpmC9Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC10Screen.routePath,
        name: OpmC10Screen.routeName,
        builder: (context, state) {
          return OpmC10Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC11Screen.routePath,
        name: OpmC11Screen.routeName,
        builder: (context, state) {
          return OpmC11Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC15Screen.routePath,
        name: OpmC15Screen.routeName,
        builder: (context, state) {
          return OpmC15Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC17Screen.routePath,
        name: OpmC17Screen.routeName,
        builder: (context, state) {
          return OpmC17Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC19Screen.routePath,
        name: OpmC19Screen.routeName,
        builder: (context, state) {
          return OpmC19Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC21Screen.routePath,
        name: OpmC21Screen.routeName,
        builder: (context, state) {
          return OpmC21Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC22Screen.routePath,
        name: OpmC22Screen.routeName,
        builder: (context, state) {
          return OpmC22Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC24Screen.routePath,
        name: OpmC24Screen.routeName,
        builder: (context, state) {
          return OpmC24Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC26Screen.routePath,
        name: OpmC26Screen.routeName,
        builder: (context, state) {
          return OpmC26Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC27Screen.routePath,
        name: OpmC27Screen.routeName,
        builder: (context, state) {
          return OpmC27Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC28Screen.routePath,
        name: OpmC28Screen.routeName,
        builder: (context, state) {
          return OpmC28Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC30Screen.routePath,
        name: OpmC30Screen.routeName,
        builder: (context, state) {
          return OpmC30Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC31Screen.routePath,
        name: OpmC31Screen.routeName,
        builder: (context, state) {
          return OpmC31Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC32Screen.routePath,
        name: OpmC32Screen.routeName,
        builder: (context, state) {
          return OpmC32Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC35Screen.routePath,
        name: OpmC35Screen.routeName,
        builder: (context, state) {
          return OpmC35Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC36Screen.routePath,
        name: OpmC36Screen.routeName,
        builder: (context, state) {
          return OpmC36Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC37Screen.routePath,
        name: OpmC37Screen.routeName,
        builder: (context, state) {
          return OpmC37Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC38Screen.routePath,
        name: OpmC38Screen.routeName,
        builder: (context, state) {
          return OpmC38Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC39Screen.routePath,
        name: OpmC39Screen.routeName,
        builder: (context, state) {
          return OpmC39Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC40Screen.routePath,
        name: OpmC40Screen.routeName,
        builder: (context, state) {
          return OpmC40Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC41Screen.routePath,
        name: OpmC41Screen.routeName,
        builder: (context, state) {
          return OpmC41Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC42Screen.routePath,
        name: OpmC42Screen.routeName,
        builder: (context, state) {
          return OpmC42Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC43Screen.routePath,
        name: OpmC43Screen.routeName,
        builder: (context, state) {
          return OpmC43Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC44Screen.routePath,
        name: OpmC44Screen.routeName,
        builder: (context, state) {
          return OpmC44Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC45Screen.routePath,
        name: OpmC45Screen.routeName,
        builder: (context, state) {
          return OpmC45Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC46Screen.routePath,
        name: OpmC46Screen.routeName,
        builder: (context, state) {
          return OpmC46Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC47Screen.routePath,
        name: OpmC47Screen.routeName,
        builder: (context, state) {
          return OpmC47Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC48Screen.routePath,
        name: OpmC48Screen.routeName,
        builder: (context, state) {
          return OpmC48Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC49Screen.routePath,
        name: OpmC49Screen.routeName,
        builder: (context, state) {
          return OpmC49Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC50Screen.routePath,
        name: OpmC50Screen.routeName,
        builder: (context, state) {
          return OpmC50Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC51Screen.routePath,
        name: OpmC51Screen.routeName,
        builder: (context, state) {
          return OpmC51Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC52Screen.routePath,
        name: OpmC52Screen.routeName,
        builder: (context, state) {
          return OpmC52Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC53Screen.routePath,
        name: OpmC53Screen.routeName,
        builder: (context, state) {
          return OpmC53Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OpmC54Screen.routePath,
        name: OpmC54Screen.routeName,
        builder: (context, state) {
          return OpmC54Screen(fromName: state.extra as String);
        },
      ),





      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: EnergyC2Screen.routePath,
        name: EnergyC2Screen.routeName,
        builder: (context, state) {
          return EnergyC2Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: EnergyC3Screen.routePath,
        name: EnergyC3Screen.routeName,
        builder: (context, state) {
          return EnergyC3Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: EnergyC4Screen.routePath,
        name: EnergyC4Screen.routeName,
        builder: (context, state) {
          return EnergyC4Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: EnergyC5Screen.routePath,
        name: EnergyC5Screen.routeName,
        builder: (context, state) {
          return EnergyC5Screen(fromName: state.extra as String);
        },
      ),



      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC1Screen.routePath,
        name: OmC1Screen.routeName,
        builder: (context, state) {
          return OmC1Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC2Screen.routePath,
        name: OmC2Screen.routeName,
        builder: (context, state) {
          return OmC2Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC3Screen.routePath,
        name: OmC3Screen.routeName,
        builder: (context, state) {
          return OmC3Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC8Screen.routePath,
        name: OmC8Screen.routeName,
        builder: (context, state) {
          return OmC8Screen(fromName: state.extra as String);
        },
      ),
      // GoRoute(
      //   parentNavigatorKey: _rootNavigatorKey,
      //   path: OmC9Screen.routePath,
      //   name: OmC9Screen.routeName,
      //   builder: (context, state) {
      //     return OmC9Screen(fromName: state.extra as String);
      //   },
      // ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC10Screen.routePath,
        name: OmC10Screen.routeName,
        builder: (context, state) {
          return OmC10Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC10AScreen.routePath,
        name: OmC10AScreen.routeName,
        builder: (context, state) {
          return OmC10AScreen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC11Screen.routePath,
        name: OmC11Screen.routeName,
        builder: (context, state) {
          return OmC11Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: OmC12Screen.routePath,
        name: OmC12Screen.routeName,
        builder: (context, state) {
          return OmC12Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC1Screen.routePath,
        name: InvC1Screen.routeName,
        builder: (context, state) {
          return InvC1Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC2Screen.routePath,
        name: InvC2Screen.routeName,
        builder: (context, state) {
          return InvC2Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC3Screen.routePath,
        name: InvC3Screen.routeName,
        builder: (context, state) {
          return InvC3Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC8Screen.routePath,
        name: InvC8Screen.routeName,
        builder: (context, state) {
          return InvC8Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC6Screen.routePath,
        name: InvC6Screen.routeName,
        builder: (context, state) {
          return InvC6Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC7Screen.routePath,
        name: InvC7Screen.routeName,
        builder: (context, state) {
          return InvC7Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC9Screen.routePath,
        name: InvC9Screen.routeName,
        builder: (context, state) {
          return InvC9Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC10Screen.routePath,
        name: InvC10Screen.routeName,
        builder: (context, state) {
          return InvC10Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC11Screen.routePath,
        name: InvC11Screen.routeName,
        builder: (context, state) {
          return InvC11Screen(fromName: state.extra as String);
        },
      ),




      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC12Screen.routePath,
        name: InvC12Screen.routeName,
        builder: (context, state) {
          return InvC12Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC19Screen.routePath,
        name: InvC19Screen.routeName,
        builder: (context, state) {
          return InvC19Screen(fromName: state.extra as String);
        },
      ),









      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC13Screen.routePath,
        name: InvC13Screen.routeName,
        builder: (context, state) {
          return InvC13Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC14Screen.routePath,
        name: InvC14Screen.routeName,
        builder: (context, state) {
          return InvC14Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC16Screen.routePath,
        name: InvC16Screen.routeName,
        builder: (context, state) {
          return InvC16Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: "/INV-C-18-SCREEN",//InvC18Screen.routePath,
        name: "INV-C-18-SCREEN",//InvC18Screen.routeName,
        builder: (context, state) {
          return OpmC19Screen(fromName: state.extra as String);
        },
      ),




      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: "/INV-C-17-SCREEN",
        name: "INV-C-17-SCREEN",
        builder: (context, state) {
          return OmC10AScreen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC15Screen.routePath,
        name: InvC15Screen.routeName,
        builder: (context, state) {
          return InvC15Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC39Screen.routePath,
        name: InvC39Screen.routeName,
        builder: (context, state) {
          return InvC39Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC20Screen.routePath,
        name: InvC20Screen.routeName,
        builder: (context, state) {
          return InvC20Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC21Screen.routePath,
        name: InvC21Screen.routeName,
        builder: (context, state) {
          return InvC21Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: InvC22Screen.routePath,
        name: InvC22Screen.routeName,
        builder: (context, state) {
          return InvC22Screen(fromName: state.extra as String);
        },
      ),



      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC1Screen.routePath,
        name: SysAdminC1Screen.routeName,
        builder: (context, state) {
          return SysAdminC1Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC2Screen.routePath,
        name: SysAdminC2Screen.routeName,
        builder: (context, state) {
          return SysAdminC2Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC3Screen.routePath,
        name: SysAdminC3Screen.routeName,
        builder: (context, state) {
          return SysAdminC3Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC5Screen.routePath,
        name: SysAdminC5Screen.routeName,
        builder: (context, state) {
          return SysAdminC5Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC6Screen.routePath,
        name: SysAdminC6Screen.routeName,
        builder: (context, state) {
          return SysAdminC6Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC7Screen.routePath,
        name: SysAdminC7Screen.routeName,
        builder: (context, state) {
          return SysAdminC7Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC8Screen.routePath,
        name: SysAdminC8Screen.routeName,
        builder: (context, state) {
          return SysAdminC8Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC9Screen.routePath,
        name: SysAdminC9Screen.routeName,
        builder: (context, state) {
          return SysAdminC9Screen(fromName: state.extra as String);
        },
      ),



      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: SysAdminC10Screen.routePath,
        name: SysAdminC10Screen.routeName,
        builder: (context, state) {
          return SysAdminC10Screen(fromName: state.extra as String);
        },
      ),



      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC2Screen.routePath,
        name: PoC2Screen.routeName,
        builder: (context, state) {
          return PoC2Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC3Screen.routePath,
        name: PoC3Screen.routeName,
        builder: (context, state) {
          return PoC3Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC4Screen.routePath,
        name: PoC4Screen.routeName,
        builder: (context, state) {
          return PoC4Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC5Screen.routePath,
        name: PoC5Screen.routeName,
        builder: (context, state) {
          return PoC5Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC6Screen.routePath,
        name: PoC6Screen.routeName,
        builder: (context, state) {
          return PoC6Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC7Screen.routePath,
        name: PoC7Screen.routeName,
        builder: (context, state) {
          return PoC7Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC8Screen.routePath,
        name: PoC8Screen.routeName,
        builder: (context, state) {
          return PoC8Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC9Screen.routePath,
        name: PoC9Screen.routeName,
        builder: (context, state) {
          return PoC9Screen(fromName: state.extra as String);
        },
      ),


      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC10Screen.routePath,
        name: PoC10Screen.routeName,
        builder: (context, state) {
          return PoC10Screen(fromName: state.extra as String);
        },
      ),

      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: PoC11Screen.routePath,
        name: PoC11Screen.routeName,
        builder: (context, state) {
          return PoC11Screen(fromName: state.extra as String);
        },
      ),




      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: ProjectC7Screen.routePath,
        name: ProjectC7Screen.routeName,
        builder: (context, state) {
          return ProjectC7Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: ProjectC8Screen.routePath,
        name: ProjectC8Screen.routeName,
        builder: (context, state) {
          return ProjectC8Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: ProjectC9Screen.routePath,
        name: ProjectC9Screen.routeName,
        builder: (context, state) {
          return ProjectC9Screen(fromName: state.extra as String);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: ProjectC2Screen.routePath,
        name: ProjectC2Screen.routeName,
        builder: (context, state) {
          return ProjectC2Screen(fromName: state.extra as String);
        },
      ),
    ],
  );
}
