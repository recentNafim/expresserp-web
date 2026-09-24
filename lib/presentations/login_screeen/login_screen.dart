
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/image_constant.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const String routePath = "/login-screen";
  static const String routeName = "login-screen";

  @override
  Widget build(BuildContext context) {
    /*
     * এখানে আর LoginBloc সরাসরি create করছি না।
     *
     * কারণ প্রথমবার app open করলে company select করার আগে
     * dynamic API/baseUrl configure করা থাকবে না।
     *
     * Company configure হওয়ার পর LoginBloc create হবে।
     */
    return const LoginScreenBody();
  }
}

class LoginScreenBody extends StatefulWidget {
  const LoginScreenBody({super.key});

  @override
  State<LoginScreenBody> createState() => _LoginScreenBodyState();
}

class _LoginScreenBodyState extends State<LoginScreenBody> {
  /// ------------------------------------------------------------
  /// COMPANY API
  /// ------------------------------------------------------------

  static const String _companyListUrl =
      'https://e102.ideolive.com:8020/ords/rpro/copmanylist/add_company';

  final List<CompanyListItem> _companyList = [];

  CompanyListItem? selectedCompany;

  bool isCompanyLoading = true;
  bool isCompanyConfiguring = false;

  String? companyErrorMessage;

  /// যে base URL বর্তমানে LoginBloc-এর জন্য configured।
  String? _configuredBaseUrl;

  /// Company configure হওয়ার পর create হবে।
  LoginBloc? _loginBloc;

  /// ------------------------------------------------------------
  /// LOGIN FORM
  /// ------------------------------------------------------------

  final TextEditingController staffIDTextController =
  TextEditingController();

  final TextEditingController passwordTextController =
  TextEditingController();

  final FocusNode staffIDFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  /// ------------------------------------------------------------
  /// SLEEP / IDLE MODE
  /// ------------------------------------------------------------
  static const Duration _sleepAfter = Duration(seconds: 15);
  Timer? _sleepTimer;
  bool _isSleeping = false;

  late final VideoPlayerController _sleepVideoController;
  bool _isSleepVideoReady = false;

  @override
  void initState() {
    super.initState();

    _sleepVideoController = VideoPlayerController.asset(
      'assets/animations/production.mp4',
    );

    _sleepVideoController
        .initialize()
        .then((_) async {
      if (!mounted) return;

      await _sleepVideoController.setLooping(true);
      await _sleepVideoController.setVolume(0);

      if (!mounted) return;
      setState(() {
        _isSleepVideoReady = true;
      });

      if (_isSleeping) {
        await _sleepVideoController.seekTo(Duration.zero);
        await _sleepVideoController.play();
      }
    })
        .catchError((error) {
      debugPrint('Sleep video initialize error: $error');
    });

    staffIDTextController.addListener(_resetSleepTimer);
    passwordTextController.addListener(_resetSleepTimer);
    staffIDFocusNode.addListener(_resetSleepTimer);
    passwordFocusNode.addListener(_resetSleepTimer);

    _resetSleepTimer();

    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        _loadCompanyList();
      },
    );
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();

    staffIDTextController.removeListener(_resetSleepTimer);
    passwordTextController.removeListener(_resetSleepTimer);
    staffIDFocusNode.removeListener(_resetSleepTimer);
    passwordFocusNode.removeListener(_resetSleepTimer);

    unawaited(_sleepVideoController.dispose());

    staffIDTextController.dispose();
    passwordTextController.dispose();

    staffIDFocusNode.dispose();
    passwordFocusNode.dispose();

    if (_loginBloc != null) {
      unawaited(
        _loginBloc!.close(),
      );
    }

    super.dispose();
  }

  /// ============================================================
  /// SLEEP / IDLE MODE
  /// ============================================================

  void _resetSleepTimer() {
    if (!mounted || _isSleeping) return;

    _sleepTimer?.cancel();
    _sleepTimer = Timer(_sleepAfter, _enterSleepMode);
  }

  Future<void> _enterSleepMode() async {
    if (!mounted || _isSleeping) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isSleeping = true;
    });

    if (_isSleepVideoReady) {
      try {
        await _sleepVideoController.seekTo(Duration.zero);
        await _sleepVideoController.play();
      } catch (error) {
        debugPrint('Sleep video play error: $error');
      }
    }
  }

  Future<void> _wakeFromSleep() async {
    if (!_isSleeping) {
      _resetSleepTimer();
      return;
    }

    try {
      if (_isSleepVideoReady) {
        await _sleepVideoController.pause();
        await _sleepVideoController.seekTo(Duration.zero);
      }
    } catch (error) {
      debugPrint('Sleep video pause error: $error');
    }

    if (!mounted) return;

    setState(() {
      _isSleeping = false;
    });

    _resetSleepTimer();
  }

  Widget _buildSleepOverlay() {
    return Positioned.fill(
      child: Material(
        color: Colors.black,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _wakeFromSleep,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_isSleepVideoReady &&
                  _sleepVideoController.value.isInitialized)
                FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: _sleepVideoController.value.size.width,
                    height: _sleepVideoController.value.size.height,
                    child: VideoPlayer(_sleepVideoController),
                  ),
                )
              else
                const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 28,
                child: SafeArea(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.38),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text(
                        'Tap anywhere to wake up',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ============================================================
  /// LOAD COMPANY LIST
  /// ============================================================

  Future<void> _loadCompanyList() async {
    if (!mounted) return;

    setState(() {
      isCompanyLoading = true;
      companyErrorMessage = null;
      _companyList.clear();
    });

    try {
      final Uri uri =
      Uri.parse(_companyListUrl);

      debugPrint(
        '=========================================',
      );

      debugPrint(
        'COMPANY LIST API : $uri',
      );

      final http.Response response =
      await http
          .get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      )
          .timeout(
        const Duration(
          seconds: 30,
        ),
      );

      debugPrint(
        'COMPANY API STATUS : ${response.statusCode}',
      );

      debugPrint(
        'COMPANY API RESPONSE : ${response.body}',
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned status code ${response.statusCode}',
        );
      }

      final String responseBody =
      response.body.trim();

      if (responseBody.isEmpty) {
        throw Exception(
          'Server returned an empty response',
        );
      }

      final dynamic decodedResponse =
      jsonDecode(responseBody);

      if (decodedResponse is! Map) {
        throw Exception(
          'Invalid API response format',
        );
      }

      final Map<String, dynamic> responseMap =
      Map<String, dynamic>.from(
        decodedResponse,
      );

      final int apiStatusCode =
      _toInt(
        responseMap['status_code'],
      );

      if (apiStatusCode != 200) {
        throw Exception(
          responseMap['message']
              ?.toString() ??
              'Failed to load company list',
        );
      }

      final dynamic companySetupData =
      responseMap[
      'company_setup_list'];

      if (companySetupData is! List) {
        throw Exception(
          'company_setup_list not found in API response',
        );
      }

      final List<CompanyListItem>
      loadedCompanies = [];

      for (final dynamic item
      in companySetupData) {
        if (item is! Map) {
          continue;
        }

        final CompanyListItem company =
        CompanyListItem.fromJson(
          Map<String, dynamic>.from(
            item,
          ),
        );

        final bool isActive =
            company.activeFlag
                .toUpperCase() ==
                'Y';

        final bool hasCompanyName =
            company.companyName
                .trim()
                .isNotEmpty;

        final bool hasBaseUrl =
            company.baseUrl
                .trim()
                .isNotEmpty;

        if (isActive &&
            hasCompanyName &&
            hasBaseUrl) {
          loadedCompanies.add(
            company,
          );
        }
      }

      /// Duplicate company remove
      final Map<String, CompanyListItem>
      uniqueCompanies = {};

      for (final CompanyListItem company
      in loadedCompanies) {
        uniqueCompanies.putIfAbsent(
          company.companyName
              .trim()
              .toUpperCase(),
              () => company,
        );
      }

      final List<CompanyListItem>
      finalCompanyList =
      uniqueCompanies.values
          .toList()
        ..sort(
              (
              CompanyListItem a,
              CompanyListItem b,
              ) {
            return a.companyName
                .toLowerCase()
                .compareTo(
              b.companyName
                  .toLowerCase(),
            );
          },
        );

      if (!mounted) return;

      /// --------------------------------------------------------
      /// Saved company থাকলে dropdown-এ automatically select
      /// --------------------------------------------------------

      final savedCompany =
          context
              .read<
              LoggedUserInfoCubit>()
              .state
              .companyModel;

      CompanyListItem?
      savedMatchedCompany;

      if (savedCompany != null) {
        for (final company
        in finalCompanyList) {
          final String apiCompanyName =
          company.companyName
              .trim()
              .toUpperCase();

          final String savedCompanyName =
          savedCompany.comName
              .trim()
              .toUpperCase();

          final String apiBaseUrl =
          CompanyListItem
              .normalizeBaseUrl(
            company.baseUrl,
          );

          final String savedBaseUrl =
          CompanyListItem
              .normalizeBaseUrl(
            savedCompany.baseUrl,
          );

          if (apiCompanyName ==
              savedCompanyName ||
              apiBaseUrl ==
                  savedBaseUrl) {
            savedMatchedCompany =
                company;

            break;
          }
        }
      }

      setState(() {
        _companyList
          ..clear()
          ..addAll(
            finalCompanyList,
          );

        selectedCompany =
            savedMatchedCompany;

        isCompanyLoading = false;

        if (_companyList.isEmpty) {
          companyErrorMessage =
          'No active company found';
        }
      });

      /// Saved company থাকলে service ready করে দিচ্ছি।
      if (savedMatchedCompany != null) {
        await _configureCompany(
          savedMatchedCompany,
          showSuccessMessage: false,
        );
      }
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        isCompanyLoading = false;

        companyErrorMessage =
        'Company list request timed out.\n'
            'Please check your internet connection.';
      });
    } on FormatException catch (error) {
      debugPrint(
        'COMPANY JSON ERROR : $error',
      );

      if (!mounted) return;

      setState(() {
        isCompanyLoading = false;

        companyErrorMessage =
        'Invalid JSON response received from server.';
      });
    } catch (error, stackTrace) {
      debugPrint(
        'COMPANY LIST ERROR : $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        isCompanyLoading = false;

        companyErrorMessage =
        'Company list load failed.\n'
            '${_cleanError(error)}';
      });
    }
  }

  /// ============================================================
  /// COMPANY SELECTION
  /// ============================================================

  Future<void> _onCompanyChanged(
      String? companyName,
      ) async {
    _resetSleepTimer();
    if (companyName == null ||
        companyName.trim().isEmpty) {
      return;
    }

    if (isCompanyConfiguring) {
      return;
    }

    final String normalizedName =
    companyName
        .trim()
        .toUpperCase();

    CompanyListItem? company;

    for (final item
    in _companyList) {
      if (item.companyName
          .trim()
          .toUpperCase() ==
          normalizedName) {
        company = item;

        break;
      }
    }

    if (company == null) {
      return;
    }

    /// Same company already configured হলে আবার configure করার দরকার নেই।
    final String newBaseUrl =
    CompanyListItem
        .normalizeBaseUrl(
      company.baseUrl,
    );

    final bool alreadyConfigured =
        selectedCompany
            ?.companyName ==
            company.companyName &&
            _configuredBaseUrl ==
                newBaseUrl &&
            _loginBloc != null;

    setState(() {
      selectedCompany = company;

      companyErrorMessage = null;
    });

    if (alreadyConfigured) {
      return;
    }

    await _configureCompany(
      company,
    );
  }

  /// ============================================================
  /// CONFIGURE SELECTED COMPANY
  /// ============================================================

  Future<bool> _configureCompany(
      CompanyListItem company, {
        bool showSuccessMessage = false,
      }) async {
    if (isCompanyConfiguring) {
      return false;
    }

    final String companyName =
    company.companyName.trim();

    final String baseUrl =
    CompanyListItem
        .normalizeBaseUrl(
      company.baseUrl,
    );

    if (companyName.isEmpty) {
      _showMessage(
        'Selected company name is empty.',
        isError: true,
      );

      return false;
    }

    if (baseUrl.isEmpty) {
      _showMessage(
        'Selected company base URL is empty.',
        isError: true,
      );

      return false;
    }

    final Uri? parsedUrl =
    Uri.tryParse(baseUrl);

    final bool isValidUrl =
        parsedUrl != null &&
            parsedUrl.hasScheme &&
            parsedUrl.hasAuthority &&
            (
                parsedUrl.scheme
                    .toLowerCase() ==
                    'http' ||
                    parsedUrl.scheme
                        .toLowerCase() ==
                        'https'
            );

    if (!isValidUrl) {
      _showMessage(
        'Selected company base URL is invalid.',
        isError: true,
      );

      return false;
    }

    /// Already configured
    if (_configuredBaseUrl ==
        baseUrl &&
        _loginBloc != null) {
      return true;
    }

    setState(() {
      isCompanyConfiguring = true;
      companyErrorMessage = null;
    });

    try {
      debugPrint(
        '=========================================',
      );

      debugPrint(
        'SELECTED COMPANY : $companyName',
      );

      debugPrint(
        'SELECTED BASE URL : $baseUrl',
      );

      /// --------------------------------------------------------
      /// Dynamic API configure
      /// --------------------------------------------------------

      await DIContainer
          .configureRemoteServices(
        baseUrl: baseUrl,
      );

      /// --------------------------------------------------------
      /// Company local database-এ save
      /// --------------------------------------------------------

      await getIt<
          LocalDataRepository>()
          .saveCompanyToLocal(
        comModel: CompanyModel(
          baseUrl: baseUrl,
          comName: companyName,
        ),
      );

      /// --------------------------------------------------------
      /// পুরোনো LoginBloc থাকলে close
      /// --------------------------------------------------------

      final LoginBloc?
      previousLoginBloc =
          _loginBloc;

      if (previousLoginBloc != null) {
        await previousLoginBloc
            .close();
      }

      if (!mounted) {
        return false;
      }

      /// --------------------------------------------------------
      /// এখন dynamic base URL configure হয়েছে।
      /// তাই এখন LoginBloc তৈরি করা safe.
      /// --------------------------------------------------------

      final LoginBloc newLoginBloc =
      LoginBloc(
        getService(),
      );

      setState(() {
        _loginBloc =
            newLoginBloc;

        _configuredBaseUrl =
            baseUrl;

        isCompanyConfiguring =
        false;
      });

      if (showSuccessMessage) {
        _showMessage(
          '$companyName selected successfully.',
        );
      }

      debugPrint(
        'COMPANY CONFIGURATION SUCCESS',
      );

      return true;
    } catch (error, stackTrace) {
      debugPrint(
        'COMPANY CONFIGURATION ERROR : $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return false;
      }

      setState(() {
        isCompanyConfiguring =
        false;

        _configuredBaseUrl = null;

        _loginBloc = null;
      });

      _showMessage(
        'Company configuration failed.\n'
            '${_cleanError(error)}',
        isError: true,
      );

      return false;
    }
  }

  /// ============================================================
  /// LOGIN
  /// ============================================================

  Future<void> _submitLogin() async {
    _resetSleepTimer();
    FocusScope.of(context).unfocus();

    if (!formKey.currentState!
        .validate()) {
      return;
    }

    final CompanyListItem?
    company =
        selectedCompany;

    if (company == null) {
      _showMessage(
        'Please select your company.',
        isError: true,
      );

      return;
    }

    if (isCompanyConfiguring) {
      return;
    }

    final String selectedBaseUrl =
    CompanyListItem
        .normalizeBaseUrl(
      company.baseUrl,
    );

    /// Company configure না থাকলে login-এর আগে configure করবে।
    if (_loginBloc == null ||
        _configuredBaseUrl !=
            selectedBaseUrl) {
      final bool configured =
      await _configureCompany(
        company,
      );

      if (!configured ||
          !mounted) {
        return;
      }
    }

    final LoginBloc? bloc =
        _loginBloc;

    if (bloc == null) {
      _showMessage(
        'Login service is not ready.',
        isError: true,
      );

      return;
    }

    bloc.add(
      Login(
        staffId:
        staffIDTextController
            .text
            .trim(),
        password:
        passwordTextController
            .text,
      ),
    );
  }

  /// ============================================================
  /// LOGIN STATE LISTENER
  /// ============================================================

  void _loginStateListener(
      BuildContext context,
      LoginState state,
      ) {
    if (state is LoginSuccess) {
      /// আগে user state save হবে।
      context
          .read<
          LoggedUserInfoCubit>()
          .setLoggedUser(
        userInfoModel:
        state.userInfoModel,
      );

      /// তারপর Dashboard
      context.goNamed(
        ModulesDashboardScreen
            .routeName,
      );

      return;
    }

    if (state is LoginError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        CustomSnackBar.errorSnackber(
          message:
          state.error.toString(),
        ),
      );
    }
  }

  /// ============================================================
  /// MESSAGE
  /// ============================================================

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
          ),
          backgroundColor:
          isError
              ? Colors.red
              : Colors.green,
          behavior:
          SnackBarBehavior
              .floating,
        ),
      );
  }

  /// ============================================================
  /// HELPERS
  /// ============================================================

  static int _toInt(
      dynamic value,
      ) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value
          ?.toString()
          .trim() ??
          '',
    ) ??
        0;
  }

  static String _cleanError(
      Object error,
      ) {
    return error
        .toString()
        .replaceFirst(
      'Exception: ',
      '',
    )
        .trim();
  }

  /// ============================================================
  /// UI
  /// ============================================================

  @override
  Widget build(BuildContext context) {
    final List<String> companyNameList = _companyList
        .map((company) => company.companyName.trim())
        .toList();

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth >= 600;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetSleepTimer(),
      onPointerMove: (_) => _resetSleepTimer(),
      child: Stack(
        children: [
          Scaffold(
            resizeToAvoidBottomInset: true,
            body: Container(
              width: double.infinity,
              height: double.infinity,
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
              child: SafeArea(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 28 : 15,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height -
                          MediaQuery.of(context).padding.vertical -
                          40,
                    ),
                    child: Center(
                      child: Material(
                        elevation: 25,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            maxWidth: isTablet ? 520 : double.infinity,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 24 : 15,
                            vertical: isTablet ? 24 : 15,
                          ),
                          decoration: BoxDecoration(
                            color: appTheme.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image(
                                image: AssetImage(ImageConstant.companylogoImg),
                                height: isTablet ? 72 : 60,
                                width: isTablet ? 144 : 120,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(height: isTablet ? 8 : 4),
                              Text(
                                'Login',
                                style: textTheme.bodyMedium!.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: isTablet ? 18 : null,
                                ),
                              ),
                              Divider(
                                height: isTablet ? 30 : 22,
                                indent: 10,
                                endIndent: 10,
                                color: appTheme.secondary,
                              ),
                              SizedBox(height: isTablet ? 20 : 16),

                              /// Company selector
                              if (isCompanyLoading)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: isTablet ? 22 : 20,
                                        height: isTablet ? 22 : 20,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Loading companies...',
                                        style: TextStyle(
                                          fontSize: isTablet ? 15 : 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (companyErrorMessage != null)
                                _CompanyErrorWidget(
                                  message: companyErrorMessage!,
                                  onRetry: _loadCompanyList,
                                )
                              else
                                DropdownButtonFormField<String>(
                                  value: selectedCompany?.companyName,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Select Company',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 16 : 12,
                                      vertical: isTablet ? 18 : 15,
                                    ),
                                  ),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: Colors.black87,
                                    fontSize: isTablet ? 16 : null,
                                  ),
                                  items: companyNameList
                                      .map(
                                        (companyName) => DropdownMenuItem<String>(
                                      value: companyName,
                                      child: Text(
                                        companyName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                      .toList(),
                                  onChanged: isCompanyConfiguring
                                      ? null
                                      : (value) {
                                    _onCompanyChanged(value);
                                  },
                                ),

                              if (isCompanyConfiguring) ...[
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      height: isTablet ? 18 : 16,
                                      width: isTablet ? 18 : 16,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Connecting company...',
                                      style: TextStyle(
                                        fontSize: isTablet ? 14 : 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],

                              SizedBox(height: isTablet ? 28 : 25),

                              Form(
                                key: formKey,
                                child: Column(
                                  children: [
                                    CommonTextFieldWidget(
                                      focusNode: staffIDFocusNode,
                                      controller: staffIDTextController,
                                      keyboardType: TextInputType.text,
                                      labelText: 'Staff Id',
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Please Enter Your Staff ID';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: isTablet ? 25 : 25),
                                    CommonTextFieldWidget(
                                      focusNode: passwordFocusNode,
                                      controller: passwordTextController,
                                      keyboardType: TextInputType.text,
                                      obscureText: true,
                                      labelText: 'Password',
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please Enter Your Password';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: isTablet ? 28 : 25),

                              _buildLoginButton(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_isSleeping) _buildSleepOverlay(),
        ],
      ),
    );
  }

  /// ============================================================
  /// LOGIN BUTTON
  /// ============================================================

  Widget _buildLoginButton() {
    final LoginBloc? bloc =
        _loginBloc;

    /// Company এখনো configure হয়নি।
    if (bloc == null) {
      return ElevatedButton(
        onPressed:
        isCompanyLoading ||
            isCompanyConfiguring
            ? null
            : _submitLogin,
        child: isCompanyConfiguring
            ? const SizedBox(
          width: 22,
          height: 22,
          child:
          CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Text(
          'Login',
          textAlign:
          TextAlign.center,
          style: textTheme
              .bodyMedium!
              .copyWith(
            color:
            appTheme.white,
          ),
        ),
      );
    }

    return BlocConsumer<
        LoginBloc,
        LoginState>(
      bloc: bloc,
      listener:
      _loginStateListener,
      builder:
          (
          context,
          state,
          ) {
        final bool isLoading =
        state is LoginLoading;

        return ElevatedButton(
          onPressed:
          isLoading ||
              isCompanyConfiguring
              ? null
              : _submitLogin,
          child: isLoading
              ? const Row(
            mainAxisAlignment:
            MainAxisAlignment
                .center,
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child:
                CircularProgressIndicator(
                  strokeWidth:
                  2,
                  color:
                  Colors.white,
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                'Logging...',
              ),
            ],
          )
              : Text(
            'Login',
            textAlign:
            TextAlign.center,
            style: textTheme
                .bodyMedium!
                .copyWith(
              color:
              appTheme.white,
            ),
          ),
        );
      },
    );
  }
}

/// ================================================================
/// COMPANY ERROR WIDGET
/// ================================================================

class _CompanyErrorWidget
    extends StatelessWidget {
  const _CompanyErrorWidget({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(
        12,
      ),
      decoration: BoxDecoration(
        color:
        Colors.red.shade50,
        borderRadius:
        BorderRadius.circular(
          8,
        ),
        border: Border.all(
          color:
          Colors.red.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            color:
            Colors.red.shade700,
          ),
          const SizedBox(
            height: 6,
          ),
          Text(
            message,
            textAlign:
            TextAlign.center,
            style: TextStyle(
              color:
              Colors.red.shade700,
            ),
          ),
          const SizedBox(
            height: 8,
          ),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon:
            const Icon(
              Icons.refresh,
            ),
            label:
            const Text(
              'Retry',
            ),
          ),
        ],
      ),
    );
  }
}

/// ================================================================
/// COMPANY MODEL
/// ================================================================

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
      companyId:
      _toInt(
        json['company_id'],
      ),
      companyName:
      json['company_name']
          ?.toString()
          .trim() ??
          '',
      baseUrl:
      normalizeBaseUrl(
        json['base_url']
            ?.toString() ??
            '',
      ),
      createdBy:
      _toNullableInt(
        json['created_by'],
      ),
      creationDate:
      json['creation_date']
          ?.toString()
          .trim() ??
          '',
      activeFlag:
      json['active_flag']
          ?.toString()
          .trim() ??
          'N',
    );
  }

  static String normalizeBaseUrl(
      String value,
      ) {
    String normalizedUrl =
    value.trim();

    while (
    normalizedUrl.endsWith(
      '/',
    )) {
      normalizedUrl =
          normalizedUrl.substring(
            0,
            normalizedUrl.length -
                1,
          );
    }

    return normalizedUrl;
  }

  static int _toInt(
      dynamic value,
      ) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value
          ?.toString()
          .trim() ??
          '',
    ) ??
        0;
  }

  static int?
  _toNullableInt(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value
          .toString()
          .trim(),
    );
  }
}

