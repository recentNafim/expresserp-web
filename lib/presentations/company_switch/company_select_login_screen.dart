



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

  // ✅ Scope control
  bool _remoteScopeActive = false;

  @override
  void dispose() {
    staffIDTextController.dispose();
    passwordTextController.dispose();

    passwordFocusNode.unfocus();
    staffIDFocusNode.unfocus();
    staffIDFocusNode.dispose();
    passwordFocusNode.dispose();

    _switchBloc?.close();

    // ✅ dispose screen -> remove remote scope
    _popRemoteScopeIfNeeded();

    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      CustomSnackBar.errorSnackber(message: msg),
    );
  }

  String _resolveBaseUrl(String env) {
    final upper = env.toUpperCase();
    if (upper == "PRAN") return AppConfigImplPran.instance.baseUrl;
    if (upper == "RFL") return AppConfigImplRfl.instance.baseUrl;
    return "";
  }

  void _popRemoteScopeIfNeeded() {
    if (_remoteScopeActive) {
      try {
        getIt.popScope();
      } catch (_) {}
      _remoteScopeActive = false;
    }
  }

  void _pushFreshRemoteScope() {
    // আগের remote scope থাকলে remove
    _popRemoteScopeIfNeeded();

    // ✅ নতুন remote scope (এখানে DIContainer যা যা register করবে সব এই scope-এ যাবে)
    getIt.pushNewScope();
    _remoteScopeActive = true;
  }


















  // Future<void> _prepareCompany(String env) async {
  //   setState(() => _isConfiguring = true);
  //
  //   try {
  //     // ✅ KEY FIX: DIContainer call করার আগে নতুন scope
  //     _pushFreshRemoteScope();
  //
  //     // এখন DIContainer যত টাইপই register করুক — "already registered" হবে না
  //     await DIContainer.configureRemoteServices(env: env);
  //
  //     // Save company to local (আগের মতোই)
  //     final baseUrl = _resolveBaseUrl(env);
  //     await getIt<LocalDataRepository>().saveCompanyToLocal(
  //       comModel: CompanyModel(
  //         baseUrl: baseUrl,
  //         comName: env,
  //       ),
  //     );
  //
  //     // Re-create bloc with NEW configured service
  //     await _switchBloc?.close();
  //     _switchBloc = SwitchBloc(getService());
  //     _configuredCompany = env;
  //
  //     if (mounted) setState(() {});
  //   } catch (e) {
  //     // configure fail হলে scope remove করে দেই যাতে broken scope না থাকে
  //     _popRemoteScopeIfNeeded();
  //
  //     if (!mounted) return;
  //     _showError("Company configuration failed: $e");
  //   } finally {
  //     if (!mounted) return;
  //     setState(() => _isConfiguring = false);
  //   }
  // }





  Future<void> _prepareCompany(String env) async {
    setState(() => _isConfiguring = true);

    try {
      // ✅ KEY FIX: DIContainer call করার আগে নতুন scope
      _pushFreshRemoteScope();

      // এখন DIContainer যত টাইপই register করুক — "already registered" হবে না
      await DIContainer.configureRemoteServices(env: env);

      // Save company to local (আগের মতোই)
      final baseUrl = _resolveBaseUrl(env);
      final company = CompanyModel(
        baseUrl: baseUrl,
        comName: env,
      );

      await getIt<LocalDataRepository>().saveCompanyToLocal(comModel: company);

      // ✅ IMPORTANT: LoggedUserInfoCubit state update
      // না দিলে dashboard এ Company text change হবে না
      if (mounted) {
        context.read<LoggedUserInfoCubit>().setCompany(companyModel: company);
      }

      // Re-create bloc with NEW configured service
      await _switchBloc?.close();
      _switchBloc = SwitchBloc(getService());
      _configuredCompany = env;

      if (mounted) setState(() {});
    } catch (e) {
      // configure fail হলে scope remove করে দেই যাতে broken scope না থাকে
      _popRemoteScopeIfNeeded();

      if (!mounted) return;
      _showError("Company configuration failed: $e");
    } finally {
      if (!mounted) return;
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

    // Ensure configured + bloc ready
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.5, 0.5],
            colors: [
              appTheme.primary,
              appTheme.white,
            ],
          ),
        ),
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
                        onChanged: (value) {
                          if (value == null) return;
                          if (_isConfiguring) return; // configuring চললে ignore

                          setState(() {
                            selectedCompany = value;
                          });

                          // ✅ async call without await (কারণ onChanged void চায়)
                          _prepareCompany(value);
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
                              return ElevatedButton(
                                onPressed: _isConfiguring ? null : _onLoginPressed,
                                child: Text(
                                  _isConfiguring
                                      ? "Preparing..."
                                      : (state is SwitchLoading ? "Logging..." : "Login"),
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: appTheme.white,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      else
                        ElevatedButton(
                          onPressed: _isConfiguring ? null : _onLoginPressed,
                          child: Text(
                            _isConfiguring ? "Preparing..." : "Login",
                            style: textTheme.bodyMedium!.copyWith(
                              color: appTheme.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}