//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
//
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
//
// import '../../app_data/repositories/remote_data_repository/data_repo.dart';
//
// import 'bloc/switch_bloc.dart';
// import '../../app_dependency/di_container.dart' show getIt;
//
// class CompanySelectLoginScreen extends StatelessWidget {
//   const CompanySelectLoginScreen({super.key});
//
//   static const String routePath = "/company-select-login-screen";
//   static const String routeName = "company-select-login-screen";
//
//   @override
//   Widget build(BuildContext context) {
//     return const _CompanySelectLoginBody();
//   }
// }
//
// class _CompanySelectLoginBody extends StatefulWidget {
//   const _CompanySelectLoginBody();
//
//   @override
//   State<_CompanySelectLoginBody> createState() => _CompanySelectLoginBodyState();
// }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
// class _CompanySelectLoginBodyState extends State<_CompanySelectLoginBody> {
//   // Company
//   String? selectedCompany;
//   String? _configuredCompany;
//   bool _isConfiguring = false;
//
//   // Login form
//   final TextEditingController staffIDTextController = TextEditingController();
//   final TextEditingController passwordTextController = TextEditingController();
//   final FocusNode staffIDFocusNode = FocusNode();
//   final FocusNode passwordFocusNode = FocusNode();
//   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
//
//   SwitchBloc? _switchBloc;
//
//   // race-condition avoid
//   int _configReqId = 0;
//
//   @override
//   void dispose() {
//     staffIDTextController.dispose();
//     passwordTextController.dispose();
//
//     passwordFocusNode.unfocus();
//     staffIDFocusNode.unfocus();
//     staffIDFocusNode.dispose();
//     passwordFocusNode.dispose();
//
//     _switchBloc?.close();
//     super.dispose();
//   }
//
//   String _resolveBaseUrl(String env) {
//     final upper = env.toUpperCase();
//     if (upper == "PRAN") return AppConfigImplPran.instance.baseUrl;
//     if (upper == "RFL") return AppConfigImplRfl.instance.baseUrl;
//     return "";
//   }
//
//   void _showError(String msg) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       CustomSnackBar.errorSnackber(message: msg),
//     );
//   }
//
//   /// ✅ DIContainer change না করে: আগের remote DI registrations remove করার safest উপায় = scope pop + new scope push
//   Future<void> _resetRemoteScope() async {
//     // pop existing scope (থাকলে)
//     try {
//       await getIt.popScope();
//     } catch (_) {
//       // scope না থাকলে ignore
//     }
//
//     // push fresh scope
//     getIt.pushNewScope(scopeName: "remote");
//   }
//
//   Future<void> _prepareCompany(String env) async {
//     final reqId = ++_configReqId;
//
//     setState(() => _isConfiguring = true);
//
//     try {
//       // ✅ MUST: scope reset BEFORE DIContainer call
//       await _resetRemoteScope();
//
//       await DIContainer.configureRemoteServices(env: env);
//
//       // ✅ debug
//       debugPrint("Selected Env=$env");
//       debugPrint("Injected baseUrl=${getIt<AppConfig>().baseUrl}");
//
//       // Save company to local
//       final baseUrl = _resolveBaseUrl(env);
//       await getIt<LocalDataRepository>().saveCompanyToLocal(
//         comModel: CompanyModel(baseUrl: baseUrl, comName: env),
//       );
//
//       // ✅ UI/company text update করার জন্য cubit refresh
//       if (mounted) {
//         context.read<LoggedUserInfoCubit>().checkLoggedUser();
//       }
//
//       if (!mounted || reqId != _configReqId) return;
//
//       // Re-create bloc with NEW configured service
//       await _switchBloc?.close();
//       _switchBloc = SwitchBloc(getService());
//       _configuredCompany = env;
//
//       setState(() {});
//     } catch (e) {
//       if (!mounted || reqId != _configReqId) return;
//       _showError("Company configuration failed: $e");
//     } finally {
//       if (!mounted || reqId != _configReqId) return;
//       setState(() => _isConfiguring = false);
//     }
//   }
//
//   Future<void> _onLoginPressed() async {
//     if (selectedCompany == null || (selectedCompany?.isEmpty ?? true)) {
//       _showError("Please select your company (PRAN/RFL).");
//       return;
//     }
//
//     final isValid = formKey.currentState?.validate() ?? false;
//     if (!isValid) return;
//
//     // Ensure configured + bloc ready
//     if (_configuredCompany != selectedCompany || _switchBloc == null) {
//       await _prepareCompany(selectedCompany!);
//       if (!mounted) return;
//     }
//
//     if (_switchBloc == null) {
//       _showError("Service not ready. Please try again.");
//       return;
//     }
//
//     final staffId = int.tryParse(staffIDTextController.text.trim());
//     if (staffId == null) {
//       _showError("Staff Id must be a number.");
//       return;
//     }
//
//     _switchBloc!.add(
//       SwitchLogin(
//         staffId: staffId,
//         password: passwordTextController.text,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final blocReady =
//         _switchBloc != null && _configuredCompany == selectedCompany;
//
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             stops: const [0.5, 0.5],
//             colors: [appTheme.primary, appTheme.white],
//           ),
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 15),
//               child: Material(
//                 elevation: 25,
//                 borderRadius: BorderRadius.circular(10),
//                 child: Container(
//                   width: double.infinity,
//                   padding:
//                   const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
//                   decoration: BoxDecoration(
//                     color: appTheme.white,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Column(
//                     children: [
//                       Image(
//                         image: AssetImage(ImageConstant.companylogoImg),
//                         height: 60,
//                         width: 120,
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         "Welcome To",
//                         style: textTheme.bodyLarge!.copyWith(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: appTheme.tertiary,
//                         ),
//                       ),
//                       Text(
//                         "ExpressERP",
//                         style: textTheme.bodyLarge!.copyWith(
//                           fontWeight: FontWeight.bold,
//                           color: appTheme.tertiary,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Divider(
//                         indent: 10,
//                         endIndent: 10,
//                         color: appTheme.secondary,
//                       ),
//                       const SizedBox(height: 12),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           "Please Select Your Company",
//                           style: textTheme.bodyMedium!.copyWith(
//                             fontWeight: FontWeight.bold,
//                             color: appTheme.tertiary,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//
//                       // ✅ FIX: onChanged must be sync (async দেওয়া যাবে না)
//                       CommonDropdownButton<String>(
//                         hintText: "Select (PRAN / RFL)",
//                         items: const ["PRAN", "RFL"],
//                         value: selectedCompany,
//                         onChanged: (v) {
//                           if (v == null) return;
//
//                           setState(() => selectedCompany = v);
//
//                           // async call, but callback sync রাখলাম
//                           _prepareCompany(v);
//                         },
//                       ),
//
//                       const SizedBox(height: 18),
//
//                       Form(
//                         key: formKey,
//                         child: Column(
//                           children: [
//                             CommonTextFieldWidget(
//                               focusNode: staffIDFocusNode,
//                               controller: staffIDTextController,
//                               keyboardType: TextInputType.phone,
//                               labelText: "Staff Id",
//                               validator: (value) {
//                                 final v = value?.trim() ?? "";
//                                 if (v.isEmpty) return "Please Enter Your Staff ID";
//                                 if (int.tryParse(v) == null) return "Staff Id must be numeric";
//                                 return null;
//                               },
//                             ),
//                             const SizedBox(height: 18),
//                             CommonTextFieldWidget(
//                               focusNode: passwordFocusNode,
//                               controller: passwordTextController,
//                               keyboardType: TextInputType.text,
//                               obscureText: true,
//                               labelText: "Password",
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return "Please Enter Your Password";
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       const SizedBox(height: 22),
//
//                       if (blocReady)
//                         BlocProvider.value(
//                           value: _switchBloc!,
//                           child: BlocConsumer<SwitchBloc, SwitchState>(
//                             listener: (context, state) {
//                               if (state is SwitchSuccess) {
//                                 // ✅ companyModel refresh (important!)
//                                 context.read<LoggedUserInfoCubit>().checkLoggedUser();
//
//                                 context.pushReplacementNamed(
//                                   ModulesDashboardScreen.routeName,
//                                 );
//
//                                 context.read<LoggedUserInfoCubit>().setLoggedUser(
//                                   userInfoModel: state.userInfoModel,
//                                 );
//                               }
//
//                               if (state is SwitchError) {
//                                 _showError(state.error.toString());
//                               }
//                             },
//                             builder: (context, state) {
//                               return ElevatedButton(
//                                 onPressed:
//                                 _isConfiguring ? null : _onLoginPressed,
//                                 child: Text(
//                                   _isConfiguring
//                                       ? "Preparing..."
//                                       : (state is SwitchLoading
//                                       ? "Logging..."
//                                       : "Login"),
//                                   style: textTheme.bodyMedium!
//                                       .copyWith(color: appTheme.white),
//                                 ),
//                               );
//                             },
//                           ),
//                         )
//                       else
//                         ElevatedButton(
//                           onPressed: _isConfiguring ? null : _onLoginPressed,
//                           child: Text(
//                             _isConfiguring ? "Preparing..." : "Login",
//                             style: textTheme.bodyMedium!
//                                 .copyWith(color: appTheme.white),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }











import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/image_constant.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';

import '../../app_data/repositories/remote_data_repository/data_repo.dart';

import 'bloc/switch_bloc.dart';
import '../../app_dependency/di_container.dart' show getIt;

class CompanySelectLoginScreen extends StatelessWidget {
  const CompanySelectLoginScreen({super.key});

  static const String routePath = "/company-select-login-screen";
  static const String routeName = "company-select-login-screen";

  @override
  Widget build(BuildContext context) {
    return const _CompanySelectLoginBody();
  }
}

class _CompanySelectLoginBody extends StatefulWidget {
  const _CompanySelectLoginBody();

  @override
  State<_CompanySelectLoginBody> createState() => _CompanySelectLoginBodyState();
}

class _CompanySelectLoginBodyState extends State<_CompanySelectLoginBody> {
  // Company
  String? selectedCompany;
  String? _configuredCompany;
  bool _isConfiguring = false;

  // Login form
  final TextEditingController staffIDTextController = TextEditingController();
  final TextEditingController passwordTextController = TextEditingController();
  final FocusNode staffIDFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  SwitchBloc? _switchBloc;

  // race-condition avoid
  int _configReqId = 0;

  @override
  void dispose() {
    staffIDTextController.dispose();
    passwordTextController.dispose();

    passwordFocusNode.unfocus();
    staffIDFocusNode.unfocus();
    staffIDFocusNode.dispose();
    passwordFocusNode.dispose();

    _switchBloc?.close();
    super.dispose();
  }

  String _resolveBaseUrl(String env) {
    final upper = env.toUpperCase();
    if (upper == "PRAN") return AppConfigImplPran.instance.baseUrl;
    if (upper == "RFL") return AppConfigImplRfl.instance.baseUrl;
    return "";
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      CustomSnackBar.errorSnackber(message: msg),
    );
  }

  /// ✅ DIContainer change না করে: আগের remote DI registrations remove করার safest উপায় = scope pop + new scope push
  Future<void> _resetRemoteScope() async {
    try {
      await getIt.popScope();
    } catch (_) {}
    getIt.pushNewScope(scopeName: "remote");
  }

  Future<void> _prepareCompany(String env) async {
    final reqId = ++_configReqId;

    setState(() => _isConfiguring = true);

    try {
      await _resetRemoteScope();
      await DIContainer.configureRemoteServices(env: env);

      debugPrint("Selected Env=$env");
      debugPrint("Injected baseUrl=${getIt<AppConfig>().baseUrl}");

      final baseUrl = _resolveBaseUrl(env);
      await getIt<LocalDataRepository>().saveCompanyToLocal(
        comModel: CompanyModel(baseUrl: baseUrl, comName: env),
      );

      if (mounted) {
        context.read<LoggedUserInfoCubit>().checkLoggedUser();
      }

      if (!mounted || reqId != _configReqId) return;

      await _switchBloc?.close();
      _switchBloc = SwitchBloc(getService());
      _configuredCompany = env;

      setState(() {});
    } catch (e) {
      if (!mounted || reqId != _configReqId) return;
      _showError("Company configuration failed: $e");
    } finally {
      if (!mounted || reqId != _configReqId) return;
      setState(() => _isConfiguring = false);
    }
  }

  Future<void> _onLoginPressed() async {
    if (selectedCompany == null || (selectedCompany?.isEmpty ?? true)) {
      _showError("Please select your company (PRAN/RFL).");
      return;
    }

    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (_configuredCompany != selectedCompany || _switchBloc == null) {
      await _prepareCompany(selectedCompany!);
      if (!mounted) return;
    }

    if (_switchBloc == null) {
      _showError("Service not ready. Please try again.");
      return;
    }

    final staffId = int.tryParse(staffIDTextController.text.trim());
    if (staffId == null) {
      _showError("Staff Id must be a number.");
      return;
    }

    _switchBloc!.add(
      SwitchLogin(
        staffId: staffId,
        password: passwordTextController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocReady = _switchBloc != null && _configuredCompany == selectedCompany;

    return Scaffold(
      resizeToAvoidBottomInset: true,

      // ✅ KEY FIX: SafeArea + LayoutBuilder + SingleChildScrollView
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.5, 0.5],
            colors: [appTheme.primary, appTheme.white],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(bottom: bottomInset),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Material(
                            elevation: 25,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                color: appTheme.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min, // ✅ helps
                                children: [
                                  Image(
                                    image: AssetImage(ImageConstant.companylogoImg),
                                    height: 60,
                                    width: 120,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Welcome To",
                                    style: textTheme.bodyLarge!.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: appTheme.tertiary,
                                    ),
                                  ),
                                  Text(
                                    "ExpressERP",
                                    style: textTheme.bodyLarge!.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: appTheme.tertiary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(
                                    indent: 10,
                                    endIndent: 10,
                                    color: appTheme.secondary,
                                  ),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "Please Select Your Company",
                                      style: textTheme.bodyMedium!.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: appTheme.tertiary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  CommonDropdownButton<String>(
                                    hintText: "Select (PRAN / RFL)",
                                    items: const ["PRAN", "RFL"],
                                    value: selectedCompany,
                                    onChanged: (v) {
                                      if (v == null) return;
                                      setState(() => selectedCompany = v);
                                      _prepareCompany(v);
                                    },
                                  ),

                                  const SizedBox(height: 18),

                                  Form(
                                    key: formKey,
                                    child: Column(
                                      children: [
                                        CommonTextFieldWidget(
                                          focusNode: staffIDFocusNode,
                                          controller: staffIDTextController,
                                          keyboardType: TextInputType.phone,
                                          labelText: "Staff Id",
                                          validator: (value) {
                                            final v = value?.trim() ?? "";
                                            if (v.isEmpty) return "Please Enter Your Staff ID";
                                            if (int.tryParse(v) == null) return "Staff Id must be numeric";
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 18),
                                        CommonTextFieldWidget(
                                          focusNode: passwordFocusNode,
                                          controller: passwordTextController,
                                          keyboardType: TextInputType.text,
                                          obscureText: true,
                                          labelText: "Password",
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return "Please Enter Your Password";
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 22),

                                  if (blocReady)
                                    BlocProvider.value(
                                      value: _switchBloc!,
                                      child: BlocConsumer<SwitchBloc, SwitchState>(
                                        listener: (context, state) {
                                          if (state is SwitchSuccess) {
                                            context.read<LoggedUserInfoCubit>().checkLoggedUser();

                                            context.pushReplacementNamed(
                                              ModulesDashboardScreen.routeName,
                                            );

                                            context.read<LoggedUserInfoCubit>().setLoggedUser(
                                              userInfoModel: state.userInfoModel,
                                            );
                                          }

                                          if (state is SwitchError) {
                                            _showError(state.error.toString());
                                          }
                                        },
                                        builder: (context, state) {
                                          return SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: _isConfiguring ? null : _onLoginPressed,
                                              child: Text(
                                                _isConfiguring
                                                    ? "Preparing..."
                                                    : (state is SwitchLoading ? "Logging..." : "Login"),
                                                style: textTheme.bodyMedium!
                                                    .copyWith(color: appTheme.white),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  else
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _isConfiguring ? null : _onLoginPressed,
                                        child: Text(
                                          _isConfiguring ? "Preparing..." : "Login",
                                          style: textTheme.bodyMedium!
                                              .copyWith(color: appTheme.white),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
