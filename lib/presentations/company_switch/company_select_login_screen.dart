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
//     try {
//       await getIt.popScope();
//     } catch (_) {}
//     getIt.pushNewScope(scopeName: "remote");
//   }
//
//   Future<void> _prepareCompany(String env) async {
//     final reqId = ++_configReqId;
//
//     setState(() => _isConfiguring = true);
//
//     try {
//       await _resetRemoteScope();
//       await DIContainer.configureRemoteServices(env: env);
//
//       debugPrint("Selected Env=$env");
//       debugPrint("Injected baseUrl=${getIt<AppConfig>().baseUrl}");
//
//       final baseUrl = _resolveBaseUrl(env);
//       await getIt<LocalDataRepository>().saveCompanyToLocal(
//         comModel: CompanyModel(baseUrl: baseUrl, comName: env),
//       );
//
//       if (mounted) {
//         context.read<LoggedUserInfoCubit>().checkLoggedUser();
//       }
//
//       if (!mounted || reqId != _configReqId) return;
//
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
//     // final staffId = int.tryParse(staffIDTextController.text.trim());
//     final staffId = staffIDTextController.text.trim();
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
//     final blocReady = _switchBloc != null && _configuredCompany == selectedCompany;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//
//       // ✅ KEY FIX: SafeArea + LayoutBuilder + SingleChildScrollView
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             stops: const [0.5, 0.5],
//             colors: [appTheme.primary, appTheme.white],
//           ),
//         ),
//         child: SafeArea(
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final bottomInset = MediaQuery.of(context).viewInsets.bottom;
//
//               return SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 padding: EdgeInsets.only(bottom: bottomInset),
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(minHeight: constraints.maxHeight),
//                   child: IntrinsicHeight(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 15),
//                           child: Material(
//                             elevation: 25,
//                             borderRadius: BorderRadius.circular(10),
//                             child: Container(
//                               width: double.infinity,
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 15,
//                                 vertical: 15,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: appTheme.white,
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min, // ✅ helps
//                                 children: [
//                                   Image(
//                                     image: AssetImage(ImageConstant.companylogoImg),
//                                     height: 60,
//                                     width: 120,
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Text(
//                                     "Welcome To",
//                                     style: textTheme.bodyLarge!.copyWith(
//                                       fontSize: 22,
//                                       fontWeight: FontWeight.bold,
//                                       color: appTheme.tertiary,
//                                     ),
//                                   ),
//                                   Text(
//                                     "ExpressERP",
//                                     style: textTheme.bodyLarge!.copyWith(
//                                       fontWeight: FontWeight.bold,
//                                       color: appTheme.tertiary,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 10),
//                                   Divider(
//                                     indent: 10,
//                                     endIndent: 10,
//                                     color: appTheme.secondary,
//                                   ),
//                                   const SizedBox(height: 12),
//                                   Align(
//                                     alignment: Alignment.centerLeft,
//                                     child: Text(
//                                       "Please Select Your Company",
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         fontWeight: FontWeight.bold,
//                                         color: appTheme.tertiary,
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(height: 10),
//
//                                   CommonDropdownButton<String>(
//                                     hintText: "Select (PRAN / RFL)",
//                                     items: const ["PRAN", "RFL"],
//                                     value: selectedCompany,
//                                     onChanged: (v) {
//                                       if (v == null) return;
//                                       setState(() => selectedCompany = v);
//                                       _prepareCompany(v);
//                                     },
//                                   ),
//
//                                   const SizedBox(height: 18),
//
//                                   Form(
//                                     key: formKey,
//                                     child: Column(
//                                       children: [
//                                         CommonTextFieldWidget(
//                                           focusNode: staffIDFocusNode,
//                                           controller: staffIDTextController,
//                                           keyboardType: TextInputType.text,
//                                           labelText: "Staff Id",
//                                           validator: (value) {
//                                             final v = value?.trim() ?? "";
//                                             if (v.isEmpty) return "Please Enter Your Staff ID";
//                                             // if (int.tryParse(v) == null) return "Staff Id must be numeric";
//                                             return null;
//                                           },
//                                         ),
//                                         const SizedBox(height: 18),
//                                         CommonTextFieldWidget(
//                                           focusNode: passwordFocusNode,
//                                           controller: passwordTextController,
//                                           keyboardType: TextInputType.text,
//                                           obscureText: true,
//                                           labelText: "Password",
//                                           validator: (value) {
//                                             if (value == null || value.isEmpty) {
//                                               return "Please Enter Your Password";
//                                             }
//                                             return null;
//                                           },
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//
//                                   const SizedBox(height: 22),
//
//                                   if (blocReady)
//                                     BlocProvider.value(
//                                       value: _switchBloc!,
//                                       child: BlocConsumer<SwitchBloc, SwitchState>(
//                                         listener: (context, state) {
//                                           if (state is SwitchSuccess) {
//                                             context.read<LoggedUserInfoCubit>().checkLoggedUser();
//
//                                             context.pushReplacementNamed(
//                                               ModulesDashboardScreen.routeName,
//                                             );
//
//                                             context.read<LoggedUserInfoCubit>().setLoggedUser(
//                                               userInfoModel: state.userInfoModel,
//                                             );
//                                           }
//
//                                           if (state is SwitchError) {
//                                             _showError(state.error.toString());
//                                           }
//                                         },
//                                         builder: (context, state) {
//                                           return SizedBox(
//                                             width: double.infinity,
//                                             child: ElevatedButton(
//                                               onPressed: _isConfiguring ? null : _onLoginPressed,
//                                               child: Text(
//                                                 _isConfiguring
//                                                     ? "Preparing..."
//                                                     : (state is SwitchLoading ? "Logging..." : "Login"),
//                                                 style: textTheme.bodyMedium!
//                                                     .copyWith(color: appTheme.white),
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                     )
//                                   else
//                                     SizedBox(
//                                       width: double.infinity,
//                                       child: ElevatedButton(
//                                         onPressed: _isConfiguring ? null : _onLoginPressed,
//                                         child: Text(
//                                           _isConfiguring ? "Preparing..." : "Login",
//                                           style: textTheme.bodyMedium!
//                                               .copyWith(color: appTheme.white),
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(height: 16),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/image_constant.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';

import 'bloc/switch_bloc.dart';

class CompanySelectLoginScreen extends StatelessWidget {
  const CompanySelectLoginScreen({super.key});

  static const String routePath =
      "/company-select-login-screen";

  static const String routeName =
      "company-select-login-screen";

  @override
  Widget build(BuildContext context) {
    return const _CompanySelectLoginBody();
  }
}

class _CompanySelectLoginBody extends StatefulWidget {
  const _CompanySelectLoginBody();

  @override
  State<_CompanySelectLoginBody> createState() =>
      _CompanySelectLoginBodyState();
}

class _CompanySelectLoginBodyState
    extends State<_CompanySelectLoginBody> {
  static const String _companyListApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/"
      "copmanylist/add_company";

  final List<CompanyListItem> _companyList = [];

  CompanyListItem? selectedCompany;

  int? _configuredCompanyId;

  bool _isLoadingCompanyList = true;
  bool _isConfiguringCompany = false;

  String? _companyListError;

  final TextEditingController staffIDTextController =
  TextEditingController();

  final TextEditingController passwordTextController =
  TextEditingController();

  final FocusNode staffIDFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  SwitchBloc? _switchBloc;

  int _configurationRequestId = 0;

  @override
  void initState() {
    super.initState();
    _loadCompanyList();
  }

  @override
  void dispose() {
    staffIDTextController.dispose();
    passwordTextController.dispose();

    staffIDFocusNode.dispose();
    passwordFocusNode.dispose();

    _switchBloc?.close();

    super.dispose();
  }

  Future<void> _loadCompanyList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingCompanyList = true;
      _companyListError = null;
      _companyList.clear();
      selectedCompany = null;
    });

    try {
      final http.Response response = await http
          .get(
        Uri.parse(_companyListApiUrl),
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(
        const Duration(seconds: 30),
      );

      if (response.statusCode != 200) {
        throw Exception(
          "Server returned status code "
              "${response.statusCode}",
        );
      }

      final dynamic decodedResponse =
      jsonDecode(response.body);

      if (decodedResponse
      is! Map<String, dynamic>) {
        throw Exception(
          "Invalid API response format",
        );
      }

      final int apiStatusCode = int.tryParse(
        decodedResponse["status_code"]
            ?.toString() ??
            "",
      ) ??
          0;

      if (apiStatusCode != 200) {
        throw Exception(
          decodedResponse["message"]?.toString() ??
              "Failed to load company list",
        );
      }

      final dynamic companySetupList =
      decodedResponse["company_setup_list"];

      if (companySetupList is! List) {
        throw Exception(
          "Company list not found in API response",
        );
      }

      final List<CompanyListItem> loadedCompanies =
      companySetupList
          .whereType<Map<String, dynamic>>()
          .map(CompanyListItem.fromJson)
          .where(
            (company) =>
        company.activeFlag.toUpperCase() ==
            "Y" &&
            company.companyName.isNotEmpty &&
            company.baseUrl.isNotEmpty,
      )
          .toList();

      loadedCompanies.sort(
            (first, second) =>
            first.companyName.toLowerCase().compareTo(
              second.companyName.toLowerCase(),
            ),
      );

      if (!mounted) return;

      setState(() {
        _companyList.addAll(loadedCompanies);
        _isLoadingCompanyList = false;

        if (_companyList.isEmpty) {
          _companyListError =
          "No active company found";
        }
      });

      /*
       * আগে থেকে locally saved company থাকলে
       * dropdown-এ সেটি selected দেখাবে।
       */
      final CompanyModel? savedCompany = context
          .read<LoggedUserInfoCubit>()
          .state
          .companyModel;

      if (savedCompany != null &&
          savedCompany.baseUrl.trim().isNotEmpty) {
        CompanyListItem? matchedCompany;

        for (final CompanyListItem company
        in _companyList) {
          final bool sameBaseUrl =
              _normalizeBaseUrl(company.baseUrl) ==
                  _normalizeBaseUrl(
                    savedCompany.baseUrl,
                  );

          final bool sameCompanyName =
              company.companyName.toLowerCase() ==
                  savedCompany.comName
                      .trim()
                      .toLowerCase();

          if (sameBaseUrl || sameCompanyName) {
            matchedCompany = company;
            break;
          }
        }

        if (matchedCompany != null && mounted) {
          setState(() {
            selectedCompany = matchedCompany;
          });

          await _prepareCompany(
            matchedCompany,
            saveToLocal: false,
          );
        }
      }
    } on FormatException {
      if (!mounted) return;

      setState(() {
        _isLoadingCompanyList = false;
        _companyListError =
        "Server returned invalid JSON data";
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingCompanyList = false;
        _companyListError =
        "Company list load failed.\n$error";
      });
    }
  }

  void _onCompanyChanged(
      String? companyName,
      ) {
    if (companyName == null ||
        companyName.trim().isEmpty) {
      return;
    }

    if (_isConfiguringCompany) {
      _showError(
        "Please wait. Company configuration "
            "is in progress.",
      );
      return;
    }

    CompanyListItem? matchedCompany;

    for (final CompanyListItem company
    in _companyList) {
      if (company.companyName == companyName) {
        matchedCompany = company;
        break;
      }
    }

    if (matchedCompany == null) {
      _showError(
        "Selected company information not found.",
      );
      return;
    }

    if (selectedCompany?.companyId ==
        matchedCompany.companyId &&
        _configuredCompanyId ==
            matchedCompany.companyId &&
        _switchBloc != null) {
      return;
    }

    setState(() {
      selectedCompany = matchedCompany;

      // Company change হলে পুরোনো password clear হবে।
      passwordTextController.clear();
    });

    _prepareCompany(matchedCompany);
  }

  Future<void> _prepareCompany(
      CompanyListItem company, {
        bool saveToLocal = true,
      }) async {
    if (_isConfiguringCompany) return;

    final int requestId =
    ++_configurationRequestId;

    final SwitchBloc? previousBloc =
        _switchBloc;

    if (mounted) {
      setState(() {
        _isConfiguringCompany = true;
        _switchBloc = null;
        _configuredCompanyId = null;
      });
    }

    try {
      /*
       * BlocProvider থেকে পুরোনো bloc সরানোর পরে
       * আগের bloc close করা হচ্ছে।
       */
      await previousBloc?.close();

      if (!mounted ||
          requestId != _configurationRequestId) {
        return;
      }

      /*
       * API থেকে পাওয়া selected company base URL
       * দিয়ে AppConfig, HttpService এবং DataRepo
       * configure হবে।
       */
      await DIContainer.configureRemoteServices(
        baseUrl: company.baseUrl,
      );

      if (!mounted ||
          requestId != _configurationRequestId) {
        return;
      }

      if (saveToLocal) {
        await getIt<LocalDataRepository>()
            .saveCompanyToLocal(
          comModel: CompanyModel(
            baseUrl: company.baseUrl,
            comName: company.companyName,
          ),
        );

        if (!mounted ||
            requestId !=
                _configurationRequestId) {
          return;
        }

        /*
         * Global cubit-এর companyModel refresh করবে।
         * এই page-এ কোনো navigation listener নেই,
         * তাই stale user থাকলেও auto-navigation হবে না।
         */
        context
            .read<LoggedUserInfoCubit>()
            .checkLoggedUser();
      }

      final SwitchBloc newSwitchBloc =
      SwitchBloc(
        getService<DataRepo>(),
      );

      if (!mounted ||
          requestId != _configurationRequestId) {
        await newSwitchBloc.close();
        return;
      }

      setState(() {
        _switchBloc = newSwitchBloc;
        _configuredCompanyId =
            company.companyId;
      });

      debugPrint(
        "Company configured: "
            "${company.companyName}",
      );

      debugPrint(
        "Dynamic base URL: ${company.baseUrl}",
      );
    } catch (error, stackTrace) {
      debugPrint(
        "Company configuration error: $error",
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted ||
          requestId != _configurationRequestId) {
        return;
      }

      _showError(
        "Company configuration failed: $error",
      );
    } finally {
      if (!mounted ||
          requestId != _configurationRequestId) {
        return;
      }

      setState(() {
        _isConfiguringCompany = false;
      });
    }
  }

  Future<void> _onLoginPressed() async {
    final CompanyListItem? company =
        selectedCompany;

    if (company == null) {
      _showError(
        "Please select your company.",
      );
      return;
    }

    if (_isConfiguringCompany) {
      _showError(
        "Company service is preparing. "
            "Please try again.",
      );
      return;
    }

    final bool isValid =
        formKey.currentState?.validate() ??
            false;

    if (!isValid) return;

    if (_configuredCompanyId !=
        company.companyId ||
        _switchBloc == null) {
      await _prepareCompany(company);

      if (!mounted) return;
    }

    final SwitchBloc? bloc = _switchBloc;

    if (bloc == null) {
      _showError(
        "Login service is not ready. "
            "Please try again.",
      );
      return;
    }

    final String staffId =
    staffIDTextController.text.trim();

    final String password =
        passwordTextController.text;

    bloc.add(
      SwitchLogin(
        staffId: staffId,
        password: password,
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        CustomSnackBar.errorSnackber(
          message: message,
        ),
      );
  }

  static String _normalizeBaseUrl(
      String baseUrl,
      ) {
    String normalizedUrl =
    baseUrl.trim();

    while (normalizedUrl.endsWith("/")) {
      normalizedUrl =
          normalizedUrl.substring(
            0,
            normalizedUrl.length - 1,
          );
    }

    return normalizedUrl;
  }

  @override
  Widget build(BuildContext context) {
    final bool blocReady =
        _switchBloc != null &&
            selectedCompany != null &&
            _configuredCompanyId ==
                selectedCompany!.companyId;

    final List<String> companyNameList =
    _companyList
        .map(
          (company) =>
      company.companyName,
    )
        .toSet()
        .toList();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [
              0.5,
              0.5,
            ],
            colors: [
              appTheme.primary,
              appTheme.white,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (
                context,
                constraints,
                ) {
              final double bottomInset =
                  MediaQuery.of(context)
                      .viewInsets
                      .bottom;

              return SingleChildScrollView(
                physics:
                const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: bottomInset,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                    constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 15,
                          ),
                          child: Material(
                            elevation: 25,
                            borderRadius:
                            BorderRadius.circular(
                              10,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding:
                              const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 15,
                              ),
                              decoration:
                              BoxDecoration(
                                color: appTheme.white,
                                borderRadius:
                                BorderRadius.circular(
                                  10,
                                ),
                              ),
                              child: Column(
                                mainAxisSize:
                                MainAxisSize.min,
                                children: [
                                  Image(
                                    image: AssetImage(
                                      ImageConstant
                                          .companylogoImg,
                                    ),
                                    height: 60,
                                    width: 120,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text(
                                    "Welcome To",
                                    style: textTheme
                                        .bodyLarge!
                                        .copyWith(
                                      fontSize: 22,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                      color: appTheme
                                          .tertiary,
                                    ),
                                  ),
                                  Text(
                                    "ExpressERP",
                                    style: textTheme
                                        .bodyLarge!
                                        .copyWith(
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                      color: appTheme
                                          .tertiary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Divider(
                                    indent: 10,
                                    endIndent: 10,
                                    color: appTheme
                                        .secondary,
                                  ),
                                  const SizedBox(
                                    height: 12,
                                  ),
                                  Align(
                                    alignment: Alignment
                                        .centerLeft,
                                    child: Text(
                                      "Please Select "
                                          "Your Company",
                                      style: textTheme
                                          .bodyMedium!
                                          .copyWith(
                                        fontWeight:
                                        FontWeight
                                            .bold,
                                        color: appTheme
                                            .tertiary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),

                                  _buildCompanySection(
                                    companyNameList,
                                  ),

                                  if (selectedCompany !=
                                      null) ...[
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    _SelectedCompanyInfo(
                                      company:
                                      selectedCompany!,
                                    ),
                                  ],

                                  const SizedBox(
                                    height: 18,
                                  ),

                                  Form(
                                    key: formKey,
                                    child: Column(
                                      children: [
                                        CommonTextFieldWidget(
                                          focusNode:
                                          staffIDFocusNode,
                                          controller:
                                          staffIDTextController,
                                          keyboardType:
                                          TextInputType
                                              .text,
                                          labelText:
                                          "Staff Id",
                                          validator:
                                              (value) {
                                            final String
                                            staffId =
                                                value
                                                    ?.trim() ??
                                                    "";

                                            if (staffId
                                                .isEmpty) {
                                              return "Please Enter "
                                                  "Your Staff ID";
                                            }

                                            return null;
                                          },
                                        ),
                                        const SizedBox(
                                          height: 18,
                                        ),
                                        CommonTextFieldWidget(
                                          focusNode:
                                          passwordFocusNode,
                                          controller:
                                          passwordTextController,
                                          keyboardType:
                                          TextInputType
                                              .text,
                                          obscureText:
                                          true,
                                          labelText:
                                          "Password",
                                          validator:
                                              (value) {
                                            if (value ==
                                                null ||
                                                value
                                                    .isEmpty) {
                                              return "Please Enter "
                                                  "Your Password";
                                            }

                                            return null;
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 22,
                                  ),

                                  if (blocReady)
                                    BlocProvider.value(
                                      value:
                                      _switchBloc!,
                                      child: BlocConsumer<
                                          SwitchBloc,
                                          SwitchState>(
                                        listener: (
                                            context,
                                            state,
                                            ) {
                                          if (state
                                          is SwitchSuccess) {
                                            /*
                                             * আগে global user
                                             * update হবে, তারপর
                                             * dashboard-এ যাবে।
                                             */
                                            context
                                                .read<
                                                LoggedUserInfoCubit>()
                                                .setLoggedUser(
                                              userInfoModel:
                                              state
                                                  .userInfoModel,
                                            );

                                            context
                                                .read<
                                                LoggedUserInfoCubit>()
                                                .checkLoggedUser();

                                            context
                                                .pushReplacementNamed(
                                              ModulesDashboardScreen
                                                  .routeName,
                                            );
                                          }

                                          if (state
                                          is SwitchError) {
                                            _showError(
                                              state.error
                                                  .toString(),
                                            );
                                          }
                                        },
                                        builder: (
                                            context,
                                            state,
                                            ) {
                                          final bool
                                          isLoggingIn =
                                          state
                                          is SwitchLoading;

                                          return SizedBox(
                                            width: double
                                                .infinity,
                                            child:
                                            ElevatedButton(
                                              onPressed:
                                              _isConfiguringCompany ||
                                                  isLoggingIn
                                                  ? null
                                                  : _onLoginPressed,
                                              child:
                                              isLoggingIn
                                                  ? const SizedBox(
                                                height:
                                                22,
                                                width:
                                                22,
                                                child:
                                                CircularProgressIndicator(
                                                  strokeWidth:
                                                  2,
                                                  color:
                                                  Colors.white,
                                                ),
                                              )
                                                  : Text(
                                                "Login",
                                                style: textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                  color:
                                                  appTheme.white,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  else
                                    SizedBox(
                                      width:
                                      double.infinity,
                                      child:
                                      ElevatedButton(
                                        onPressed:
                                        _isLoadingCompanyList ||
                                            _isConfiguringCompany
                                            ? null
                                            : _onLoginPressed,
                                        child:
                                        _isConfiguringCompany
                                            ? const SizedBox(
                                          height:
                                          22,
                                          width:
                                          22,
                                          child:
                                          CircularProgressIndicator(
                                            strokeWidth:
                                            2,
                                            color:
                                            Colors.white,
                                          ),
                                        )
                                            : Text(
                                          "Login",
                                          style: textTheme
                                              .bodyMedium!
                                              .copyWith(
                                            color:
                                            appTheme.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 16,
                        ),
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

  Widget _buildCompanySection(
      List<String> companyNameList,
      ) {
    if (_isLoadingCompanyList) {
      return const Padding(
        padding: EdgeInsets.symmetric(
          vertical: 15,
        ),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 8),
            Text(
              "Loading company list...",
            ),
          ],
        ),
      );
    }

    if (_companyListError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius:
          BorderRadius.circular(8),
          border: Border.all(
            color: Colors.red.shade200,
          ),
        ),
        child: Column(
          children: [
            Text(
              _companyListError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _loadCompanyList,
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                "Retry",
              ),
            ),
          ],
        ),
      );
    }

    return CommonDropdownButton<String>(
      hintText: "Select Company",
      items: companyNameList,
      value: selectedCompany?.companyName,
      onChanged: _onCompanyChanged,
    );
  }
}

class _SelectedCompanyInfo
    extends StatelessWidget {
  const _SelectedCompanyInfo({
    required this.company,
  });

  final CompanyListItem company;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: appTheme.tertiary.withValues(
          alpha: 0.07,
        ),
        borderRadius:
        BorderRadius.circular(8),
        border: Border.all(
          color: appTheme.tertiary.withValues(
            alpha: 0.20,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.business,
            color: appTheme.tertiary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              company.companyName,
              style:
              textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: appTheme.tertiary,
              ),
            ),
          ),
          Icon(
            Icons.check_circle,
            color: Colors.green.shade600,
          ),
        ],
      ),
    );
  }
}

class CompanyListItem {
  const CompanyListItem({
    required this.companyId,
    required this.companyName,
    required this.baseUrl,
    required this.createdBy,
    required this.creationDate,
    required this.activeFlag,
  });

  final int companyId;
  final String companyName;
  final String baseUrl;
  final int? createdBy;
  final String creationDate;
  final String activeFlag;

  factory CompanyListItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return CompanyListItem(
      companyId: int.tryParse(
        json["company_id"]
            ?.toString() ??
            "",
      ) ??
          0,
      companyName: json["company_name"]
          ?.toString()
          .trim() ??
          "",
      baseUrl: _normalizeUrl(
        json["base_url"]?.toString() ?? "",
      ),
      createdBy: int.tryParse(
        json["created_by"]
            ?.toString() ??
            "",
      ),
      creationDate: json["creation_date"]
          ?.toString()
          .trim() ??
          "",
      activeFlag: json["active_flag"]
          ?.toString()
          .trim() ??
          "N",
    );
  }

  static String _normalizeUrl(
      String url,
      ) {
    String normalizedUrl = url.trim();

    while (normalizedUrl.endsWith("/")) {
      normalizedUrl =
          normalizedUrl.substring(
            0,
            normalizedUrl.length - 1,
          );
    }

    return normalizedUrl;
  }
}
