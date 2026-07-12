// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
//
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/company_select_screen.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
//
// class SplashScreen extends StatelessWidget {
//   const SplashScreen({super.key});
//   static const String routePath = "/splash-screen";
//   static const String routeName = "splash-screen";
//   @override
//   Widget build(BuildContext context) {
//     return const SplashScreenBody();
//   }
// }
//
// class SplashScreenBody extends StatefulWidget {
//   const SplashScreenBody({super.key});
//
//   @override
//   State<SplashScreenBody> createState() => _SplashScreenBodyState();
// }
//
// class _SplashScreenBodyState extends State<SplashScreenBody> {
//   @override
//   void initState() {
//     context.read<LoggedUserInfoCubit>().checkLoggedUser();
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<LoggedUserInfoCubit, LoggedUserState>(
//       listener: (context, state) async {
//         if (state.userInfoModel != null && state.companyModel != null) {
//           await DIContainer.configureRemoteServices(
//               env: state.companyModel!.comName);
//           if (context.mounted) {
//             context.pushReplacementNamed(ModulesDashboardScreen.routeName);
//           }
//         } else if (state.userInfoModel == null && state.companyModel != null) {
//           await DIContainer.configureRemoteServices(
//               env: state.companyModel!.comName);
//           if (context.mounted) {
//             context.pushReplacementNamed(LoginScreen.routeName);
//           }
//         } else {
//           context.pushReplacementNamed(CompanySelectScreen.routeName);
//         }
//       },
//       child: Scaffold(
//         body: Center(
//           child: Image(
//             image: AssetImage(
//               ImageConstant.companylogoImg,
//             ),
//             height: 150,
//             width: 150,
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/core/utils/image_constant.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/company_select_screen.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const String routePath = "/splash-screen";
  static const String routeName = "splash-screen";

  @override
  Widget build(BuildContext context) {
    return const SplashScreenBody();
  }
}

class SplashScreenBody extends StatefulWidget {
  const SplashScreenBody({super.key});

  @override
  State<SplashScreenBody> createState() => _SplashScreenBodyState();
}

class _SplashScreenBodyState extends State<SplashScreenBody> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSplash();
    });
  }

  Future<void> _initializeSplash() async {
    try {
      final LoggedUserInfoCubit loggedUserCubit =
      context.read<LoggedUserInfoCubit>();

      /*
       * Local database থেকে saved user এবং company data load করবে।
       *
       * checkLoggedUser() method-এর return type Future<void> হওয়া উচিত।
       */
      await loggedUserCubit.checkLoggedUser();

      if (!mounted) return;

      await _handleNavigation(
        loggedUserCubit.state,
      );
    } catch (error, stackTrace) {
      debugPrint(
        "Splash initialization error: $error",
      );
      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      _goToCompanySelectScreen();
    }
  }

  Future<void> _handleNavigation(
      LoggedUserState state,
      ) async {
    if (_isNavigating || !mounted) {
      return;
    }

    _isNavigating = true;

    final companyModel = state.companyModel;
    final userInfoModel = state.userInfoModel;

    /*
     * Saved company না থাকলে company selection page-এ যাবে।
     */
    if (companyModel == null) {
      _goToCompanySelectScreen();
      return;
    }

    final String baseUrl =
    companyModel.baseUrl.trim();

    /*
     * পুরোনো local data-তে baseUrl empty থাকলে
     * নতুন করে company select করতে হবে।
     */
    if (baseUrl.isEmpty) {
      debugPrint(
        "Saved company base URL is empty.",
      );

      _goToCompanySelectScreen();
      return;
    }

    final Uri? parsedBaseUrl =
    Uri.tryParse(baseUrl);

    final bool isValidBaseUrl =
        parsedBaseUrl != null &&
            parsedBaseUrl.hasScheme &&
            parsedBaseUrl.hasAuthority &&
            (parsedBaseUrl.scheme == "http" ||
                parsedBaseUrl.scheme == "https");

    if (!isValidBaseUrl) {
      debugPrint(
        "Saved company base URL is invalid: $baseUrl",
      );

      _goToCompanySelectScreen();
      return;
    }

    try {
      /*
       * Saved company-এর dynamic base URL দিয়ে
       * AppConfig, HttpService এবং DataRepo configure হবে।
       */
      await DIContainer.configureRemoteServices(
        baseUrl: baseUrl,
      );

      if (!mounted) return;

      /*
       * User এবং company দুটোই থাকলে Dashboard।
       */
      if (userInfoModel != null) {
        context.pushReplacementNamed(
          ModulesDashboardScreen.routeName,
        );
        return;
      }

      /*
       * Company আছে কিন্তু logged user নেই।
       */
      context.pushReplacementNamed(
        LoginScreen.routeName,
      );
    } catch (error, stackTrace) {
      debugPrint(
        "Remote service configuration error: $error",
      );
      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      _goToCompanySelectScreen();
    }
  }

  void _goToCompanySelectScreen() {
    if (!mounted) return;

    context.pushReplacementNamed(
      CompanySelectScreen.routeName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image(
          image: AssetImage(
            ImageConstant.companylogoImg,
          ),
          height: 150,
          width: 150,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
