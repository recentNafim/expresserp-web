// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
//
// import 'bloc/switch_bloc.dart';
//
// class CompanySelectLoginScreen extends StatelessWidget {
//   const CompanySelectLoginScreen({super.key});
//
//   static const String routePath =
//       "/company-select-login-screen";
//
//   static const String routeName =
//       "company-select-login-screen";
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
//   State<_CompanySelectLoginBody> createState() =>
//       _CompanySelectLoginBodyState();
// }
//
// class _CompanySelectLoginBodyState
//     extends State<_CompanySelectLoginBody> {
//   static const String _companyListApiUrl =
//       // "https://ego.rflgroupbd.com:8077/ords/rpro/"
//       "https://e102.ideolive.com:8020/ords/rpro/"
//       "copmanylist/add_company";
//
//   final List<CompanyListItem> _companyList = [];
//
//   CompanyListItem? selectedCompany;
//
//   int? _configuredCompanyId;
//
//   bool _isLoadingCompanyList = true;
//   bool _isConfiguringCompany = false;
//
//   String? _companyListError;
//
//   final TextEditingController staffIDTextController =
//   TextEditingController();
//
//   final TextEditingController passwordTextController =
//   TextEditingController();
//
//   final FocusNode staffIDFocusNode = FocusNode();
//   final FocusNode passwordFocusNode = FocusNode();
//
//   final GlobalKey<FormState> formKey =
//   GlobalKey<FormState>();
//
//   SwitchBloc? _switchBloc;
//
//   int _configurationRequestId = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadCompanyList();
//   }
//
//   @override
//   void dispose() {
//     staffIDTextController.dispose();
//     passwordTextController.dispose();
//
//     staffIDFocusNode.dispose();
//     passwordFocusNode.dispose();
//
//     _switchBloc?.close();
//
//     super.dispose();
//   }
//
//   Future<void> _loadCompanyList() async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingCompanyList = true;
//       _companyListError = null;
//       _companyList.clear();
//       selectedCompany = null;
//     });
//
//     try {
//       final http.Response response = await http
//           .get(
//         Uri.parse(_companyListApiUrl),
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(
//         const Duration(seconds: 30),
//       );
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           "Server returned status code "
//               "${response.statusCode}",
//         );
//       }
//
//       final dynamic decodedResponse =
//       jsonDecode(response.body);
//
//       if (decodedResponse
//       is! Map<String, dynamic>) {
//         throw Exception(
//           "Invalid API response format",
//         );
//       }
//
//       final int apiStatusCode = int.tryParse(
//         decodedResponse["status_code"]
//             ?.toString() ??
//             "",
//       ) ??
//           0;
//
//       if (apiStatusCode != 200) {
//         throw Exception(
//           decodedResponse["message"]?.toString() ??
//               "Failed to load company list",
//         );
//       }
//
//       final dynamic companySetupList =
//       decodedResponse["company_setup_list"];
//
//       if (companySetupList is! List) {
//         throw Exception(
//           "Company list not found in API response",
//         );
//       }
//
//       final List<CompanyListItem> loadedCompanies =
//       companySetupList
//           .whereType<Map<String, dynamic>>()
//           .map(CompanyListItem.fromJson)
//           .where(
//             (company) =>
//         company.activeFlag.toUpperCase() ==
//             "Y" &&
//             company.companyName.isNotEmpty &&
//             company.baseUrl.isNotEmpty,
//       )
//           .toList();
//
//       loadedCompanies.sort(
//             (first, second) =>
//             first.companyName.toLowerCase().compareTo(
//               second.companyName.toLowerCase(),
//             ),
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _companyList.addAll(loadedCompanies);
//         _isLoadingCompanyList = false;
//
//         if (_companyList.isEmpty) {
//           _companyListError =
//           "No active company found";
//         }
//       });
//
//       /*
//        * আগে থেকে locally saved company থাকলে
//        * dropdown-এ সেটি selected দেখাবে।
//        */
//       final CompanyModel? savedCompany = context
//           .read<LoggedUserInfoCubit>()
//           .state
//           .companyModel;
//
//       if (savedCompany != null &&
//           savedCompany.baseUrl.trim().isNotEmpty) {
//         CompanyListItem? matchedCompany;
//
//         for (final CompanyListItem company
//         in _companyList) {
//           final bool sameBaseUrl =
//               _normalizeBaseUrl(company.baseUrl) ==
//                   _normalizeBaseUrl(
//                     savedCompany.baseUrl,
//                   );
//
//           final bool sameCompanyName =
//               company.companyName.toLowerCase() ==
//                   savedCompany.comName
//                       .trim()
//                       .toLowerCase();
//
//           if (sameBaseUrl || sameCompanyName) {
//             matchedCompany = company;
//             break;
//           }
//         }
//
//         if (matchedCompany != null && mounted) {
//           setState(() {
//             selectedCompany = matchedCompany;
//           });
//
//           await _prepareCompany(
//             matchedCompany,
//             saveToLocal: false,
//           );
//         }
//       }
//     } on FormatException {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingCompanyList = false;
//         _companyListError =
//         "Server returned invalid JSON data";
//       });
//     } catch (error) {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingCompanyList = false;
//         _companyListError =
//         "Company list load failed.\n$error";
//       });
//     }
//   }
//
//   void _onCompanyChanged(
//       String? companyName,
//       ) {
//     if (companyName == null ||
//         companyName.trim().isEmpty) {
//       return;
//     }
//
//     if (_isConfiguringCompany) {
//       _showError(
//         "Please wait. Company configuration "
//             "is in progress.",
//       );
//       return;
//     }
//
//     CompanyListItem? matchedCompany;
//
//     for (final CompanyListItem company
//     in _companyList) {
//       if (company.companyName == companyName) {
//         matchedCompany = company;
//         break;
//       }
//     }
//
//     if (matchedCompany == null) {
//       _showError(
//         "Selected company information not found.",
//       );
//       return;
//     }
//
//     if (selectedCompany?.companyId ==
//         matchedCompany.companyId &&
//         _configuredCompanyId ==
//             matchedCompany.companyId &&
//         _switchBloc != null) {
//       return;
//     }
//
//     setState(() {
//       selectedCompany = matchedCompany;
//
//       // Company change হলে পুরোনো password clear হবে।
//       passwordTextController.clear();
//     });
//
//     _prepareCompany(matchedCompany);
//   }
//
//   Future<void> _prepareCompany(
//       CompanyListItem company, {
//         bool saveToLocal = true,
//       }) async {
//     if (_isConfiguringCompany) return;
//
//     final int requestId =
//     ++_configurationRequestId;
//
//     final SwitchBloc? previousBloc =
//         _switchBloc;
//
//     if (mounted) {
//       setState(() {
//         _isConfiguringCompany = true;
//         _switchBloc = null;
//         _configuredCompanyId = null;
//       });
//     }
//
//     try {
//       /*
//        * BlocProvider থেকে পুরোনো bloc সরানোর পরে
//        * আগের bloc close করা হচ্ছে।
//        */
//       await previousBloc?.close();
//
//       if (!mounted ||
//           requestId != _configurationRequestId) {
//         return;
//       }
//
//       /*
//        * API থেকে পাওয়া selected company base URL
//        * দিয়ে AppConfig, HttpService এবং DataRepo
//        * configure হবে।
//        */
//       await DIContainer.configureRemoteServices(
//         baseUrl: company.baseUrl,
//       );
//
//       if (!mounted ||
//           requestId != _configurationRequestId) {
//         return;
//       }
//
//       if (saveToLocal) {
//         await getIt<LocalDataRepository>()
//             .saveCompanyToLocal(
//           comModel: CompanyModel(
//             baseUrl: company.baseUrl,
//             comName: company.companyName,
//           ),
//         );
//
//         if (!mounted ||
//             requestId !=
//                 _configurationRequestId) {
//           return;
//         }
//
//         /*
//          * Global cubit-এর companyModel refresh করবে।
//          * এই page-এ কোনো navigation listener নেই,
//          * তাই stale user থাকলেও auto-navigation হবে না।
//          */
//         context
//             .read<LoggedUserInfoCubit>()
//             .checkLoggedUser();
//       }
//
//       final SwitchBloc newSwitchBloc =
//       SwitchBloc(
//         getService<DataRepo>(),
//       );
//
//       if (!mounted ||
//           requestId != _configurationRequestId) {
//         await newSwitchBloc.close();
//         return;
//       }
//
//       setState(() {
//         _switchBloc = newSwitchBloc;
//         _configuredCompanyId =
//             company.companyId;
//       });
//
//       debugPrint(
//         "Company configured: "
//             "${company.companyName}",
//       );
//
//       debugPrint(
//         "Dynamic base URL: ${company.baseUrl}",
//       );
//     } catch (error, stackTrace) {
//       debugPrint(
//         "Company configuration error: $error",
//       );
//
//       debugPrintStack(
//         stackTrace: stackTrace,
//       );
//
//       if (!mounted ||
//           requestId != _configurationRequestId) {
//         return;
//       }
//
//       _showError(
//         "Company configuration failed: $error",
//       );
//     } finally {
//       if (!mounted ||
//           requestId != _configurationRequestId) {
//         return;
//       }
//
//       setState(() {
//         _isConfiguringCompany = false;
//       });
//     }
//   }
//
//   Future<void> _onLoginPressed() async {
//     final CompanyListItem? company =
//         selectedCompany;
//
//     if (company == null) {
//       _showError(
//         "Please select your company.",
//       );
//       return;
//     }
//
//     if (_isConfiguringCompany) {
//       _showError(
//         "Company service is preparing. "
//             "Please try again.",
//       );
//       return;
//     }
//
//     final bool isValid =
//         formKey.currentState?.validate() ??
//             false;
//
//     if (!isValid) return;
//
//     if (_configuredCompanyId !=
//         company.companyId ||
//         _switchBloc == null) {
//       await _prepareCompany(company);
//
//       if (!mounted) return;
//     }
//
//     final SwitchBloc? bloc = _switchBloc;
//
//     if (bloc == null) {
//       _showError(
//         "Login service is not ready. "
//             "Please try again.",
//       );
//       return;
//     }
//
//     final String staffId =
//     staffIDTextController.text.trim();
//
//     final String password =
//         passwordTextController.text;
//
//     bloc.add(
//       SwitchLogin(
//         staffId: staffId,
//         password: password,
//       ),
//     );
//   }
//
//   void _showError(String message) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         CustomSnackBar.errorSnackber(
//           message: message,
//         ),
//       );
//   }
//
//   static String _normalizeBaseUrl(
//       String baseUrl,
//       ) {
//     String normalizedUrl =
//     baseUrl.trim();
//
//     while (normalizedUrl.endsWith("/")) {
//       normalizedUrl =
//           normalizedUrl.substring(
//             0,
//             normalizedUrl.length - 1,
//           );
//     }
//
//     return normalizedUrl;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool blocReady =
//         _switchBloc != null &&
//             selectedCompany != null &&
//             _configuredCompanyId ==
//                 selectedCompany!.companyId;
//
//     final List<String> companyNameList =
//     _companyList
//         .map(
//           (company) =>
//       company.companyName,
//     )
//         .toSet()
//         .toList();
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             stops: const [
//               0.5,
//               0.5,
//             ],
//             colors: [
//               appTheme.primary,
//               appTheme.white,
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: LayoutBuilder(
//             builder: (
//                 context,
//                 constraints,
//                 ) {
//               final double bottomInset =
//                   MediaQuery.of(context)
//                       .viewInsets
//                       .bottom;
//
//               return SingleChildScrollView(
//                 physics:
//                 const BouncingScrollPhysics(),
//                 padding: EdgeInsets.only(
//                   bottom: bottomInset,
//                 ),
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(
//                     minHeight:
//                     constraints.maxHeight,
//                   ),
//                   child: IntrinsicHeight(
//                     child: Column(
//                       mainAxisAlignment:
//                       MainAxisAlignment.center,
//                       children: [
//                         Padding(
//                           padding:
//                           const EdgeInsets.symmetric(
//                             horizontal: 15,
//                           ),
//                           child: Material(
//                             elevation: 25,
//                             borderRadius:
//                             BorderRadius.circular(
//                               10,
//                             ),
//                             child: Container(
//                               width: double.infinity,
//                               padding:
//                               const EdgeInsets.symmetric(
//                                 horizontal: 15,
//                                 vertical: 15,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color: appTheme.white,
//                                 borderRadius:
//                                 BorderRadius.circular(
//                                   10,
//                                 ),
//                               ),
//                               child: Column(
//                                 mainAxisSize:
//                                 MainAxisSize.min,
//                                 children: [
//                                   Image(
//                                     image: AssetImage(
//                                       ImageConstant
//                                           .companylogoImg,
//                                     ),
//                                     height: 60,
//                                     width: 120,
//                                     fit: BoxFit.contain,
//                                   ),
//                                   const SizedBox(
//                                     height: 8,
//                                   ),
//                                   Text(
//                                     "Welcome To",
//                                     style: textTheme
//                                         .bodyLarge!
//                                         .copyWith(
//                                       fontSize: 22,
//                                       fontWeight:
//                                       FontWeight
//                                           .bold,
//                                       color: appTheme
//                                           .tertiary,
//                                     ),
//                                   ),
//                                   Text(
//                                     "ExpressERP",
//                                     style: textTheme
//                                         .bodyLarge!
//                                         .copyWith(
//                                       fontWeight:
//                                       FontWeight
//                                           .bold,
//                                       color: appTheme
//                                           .tertiary,
//                                     ),
//                                   ),
//                                   const SizedBox(
//                                     height: 10,
//                                   ),
//                                   Divider(
//                                     indent: 10,
//                                     endIndent: 10,
//                                     color: appTheme
//                                         .secondary,
//                                   ),
//                                   const SizedBox(
//                                     height: 12,
//                                   ),
//                                   Align(
//                                     alignment: Alignment
//                                         .centerLeft,
//                                     child: Text(
//                                       "Please Select "
//                                           "Your Company",
//                                       style: textTheme
//                                           .bodyMedium!
//                                           .copyWith(
//                                         fontWeight:
//                                         FontWeight
//                                             .bold,
//                                         color: appTheme
//                                             .tertiary,
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(
//                                     height: 10,
//                                   ),
//
//                                   _buildCompanySection(
//                                     companyNameList,
//                                   ),
//
//
//
//                                   const SizedBox(
//                                     height: 18,
//                                   ),
//
//                                   Form(
//                                     key: formKey,
//                                     child: Column(
//                                       children: [
//                                         CommonTextFieldWidget(
//                                           focusNode:
//                                           staffIDFocusNode,
//                                           controller:
//                                           staffIDTextController,
//                                           keyboardType:
//                                           TextInputType
//                                               .text,
//                                           labelText:
//                                           "Staff Id",
//                                           validator:
//                                               (value) {
//                                             final String
//                                             staffId =
//                                                 value
//                                                     ?.trim() ??
//                                                     "";
//
//                                             if (staffId
//                                                 .isEmpty) {
//                                               return "Please Enter "
//                                                   "Your Staff ID";
//                                             }
//
//                                             return null;
//                                           },
//                                         ),
//                                         const SizedBox(
//                                           height: 18,
//                                         ),
//                                         CommonTextFieldWidget(
//                                           focusNode:
//                                           passwordFocusNode,
//                                           controller:
//                                           passwordTextController,
//                                           keyboardType:
//                                           TextInputType
//                                               .text,
//                                           obscureText:
//                                           true,
//                                           labelText:
//                                           "HRIS Password",
//                                           validator:
//                                               (value) {
//                                             if (value ==
//                                                 null ||
//                                                 value
//                                                     .isEmpty) {
//                                               return "Please Enter "
//                                                   "Your HRIS Password";
//                                             }
//
//                                             return null;
//                                           },
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//
//                                   const SizedBox(
//                                     height: 22,
//                                   ),
//
//                                   if (blocReady)
//                                     BlocProvider.value(
//                                       value:
//                                       _switchBloc!,
//                                       child: BlocConsumer<
//                                           SwitchBloc,
//                                           SwitchState>(
//                                         listener: (
//                                             context,
//                                             state,
//                                             ) {
//                                           if (state
//                                           is SwitchSuccess) {
//                                             /*
//                                              * আগে global user
//                                              * update হবে, তারপর
//                                              * dashboard-এ যাবে।
//                                              */
//                                             context
//                                                 .read<
//                                                 LoggedUserInfoCubit>()
//                                                 .setLoggedUser(
//                                               userInfoModel:
//                                               state
//                                                   .userInfoModel,
//                                             );
//
//                                             context
//                                                 .read<
//                                                 LoggedUserInfoCubit>()
//                                                 .checkLoggedUser();
//
//                                             context
//                                                 .pushReplacementNamed(
//                                               ModulesDashboardScreen
//                                                   .routeName,
//                                             );
//                                           }
//
//                                           if (state
//                                           is SwitchError) {
//                                             _showError(
//                                               state.error
//                                                   .toString(),
//                                             );
//                                           }
//                                         },
//                                         builder: (
//                                             context,
//                                             state,
//                                             ) {
//                                           final bool
//                                           isLoggingIn =
//                                           state
//                                           is SwitchLoading;
//
//                                           return SizedBox(
//                                             width: double
//                                                 .infinity,
//                                             child:
//                                             ElevatedButton(
//                                               onPressed:
//                                               _isConfiguringCompany ||
//                                                   isLoggingIn
//                                                   ? null
//                                                   : _onLoginPressed,
//                                               child:
//                                               isLoggingIn
//                                                   ? const SizedBox(
//                                                 height:
//                                                 22,
//                                                 width:
//                                                 22,
//                                                 child:
//                                                 CircularProgressIndicator(
//                                                   strokeWidth:
//                                                   2,
//                                                   color:
//                                                   Colors.white,
//                                                 ),
//                                               )
//                                                   : Text(
//                                                 "Login",
//                                                 style: textTheme
//                                                     .bodyMedium!
//                                                     .copyWith(
//                                                   color:
//                                                   appTheme.white,
//                                                 ),
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                     )
//                                   else
//                                     SizedBox(
//                                       width:
//                                       double.infinity,
//                                       child:
//                                       ElevatedButton(
//                                         onPressed:
//                                         _isLoadingCompanyList ||
//                                             _isConfiguringCompany
//                                             ? null
//                                             : _onLoginPressed,
//                                         child:
//                                         _isConfiguringCompany
//                                             ? const SizedBox(
//                                           height:
//                                           22,
//                                           width:
//                                           22,
//                                           child:
//                                           CircularProgressIndicator(
//                                             strokeWidth:
//                                             2,
//                                             color:
//                                             Colors.white,
//                                           ),
//                                         )
//                                             : Text(
//                                           "Login",
//                                           style: textTheme
//                                               .bodyMedium!
//                                               .copyWith(
//                                             color:
//                                             appTheme.white,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(
//                           height: 16,
//                         ),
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
//
//   Widget _buildCompanySection(
//       List<String> companyNameList,
//       ) {
//     if (_isLoadingCompanyList) {
//       return const Padding(
//         padding: EdgeInsets.symmetric(
//           vertical: 15,
//         ),
//         child: Column(
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 8),
//             Text(
//               "Loading company list...",
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_companyListError != null) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.red.shade50,
//           borderRadius:
//           BorderRadius.circular(8),
//           border: Border.all(
//             color: Colors.red.shade200,
//           ),
//         ),
//         child: Column(
//           children: [
//             Text(
//               _companyListError!,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Colors.red.shade700,
//               ),
//             ),
//             const SizedBox(height: 8),
//             OutlinedButton.icon(
//               onPressed: _loadCompanyList,
//               icon: const Icon(
//                 Icons.refresh,
//               ),
//               label: const Text(
//                 "Retry",
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return CommonDropdownButton<String>(
//       hintText: "Select Company",
//       items: companyNameList,
//       value: selectedCompany?.companyName,
//       onChanged: _onCompanyChanged,
//     );
//   }
// }
//
//
//
// class CompanyListItem {
//   const CompanyListItem({
//     required this.companyId,
//     required this.companyName,
//     required this.baseUrl,
//     required this.createdBy,
//     required this.creationDate,
//     required this.activeFlag,
//   });
//
//   final int companyId;
//   final String companyName;
//   final String baseUrl;
//   final int? createdBy;
//   final String creationDate;
//   final String activeFlag;
//
//   factory CompanyListItem.fromJson(
//       Map<String, dynamic> json,
//       ) {
//     return CompanyListItem(
//       companyId: int.tryParse(
//         json["company_id"]
//             ?.toString() ??
//             "",
//       ) ??
//           0,
//       companyName: json["company_name"]
//           ?.toString()
//           .trim() ??
//           "",
//       baseUrl: _normalizeUrl(
//         json["base_url"]?.toString() ?? "",
//       ),
//       createdBy: int.tryParse(
//         json["created_by"]
//             ?.toString() ??
//             "",
//       ),
//       creationDate: json["creation_date"]
//           ?.toString()
//           .trim() ??
//           "",
//       activeFlag: json["active_flag"]
//           ?.toString()
//           .trim() ??
//           "N",
//     );
//   }
//
//   static String _normalizeUrl(
//       String url,
//       ) {
//     String normalizedUrl = url.trim();
//
//     while (normalizedUrl.endsWith("/")) {
//       normalizedUrl =
//           normalizedUrl.substring(
//             0,
//             normalizedUrl.length - 1,
//           );
//     }
//
//     return normalizedUrl;
//   }
// }




import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_39_screen/inv_c_39_screen.dart';

class CompanySelectLoginScreen extends StatelessWidget {
  const CompanySelectLoginScreen({super.key});

  static const String routePath = "/company-select-login-screen";
  static const String routeName = "company-select-login-screen";

  @override
  Widget build(BuildContext context) {
    return const _NotificationBody();
  }
}

class _NotificationBody extends StatefulWidget {
  const _NotificationBody();

  @override
  State<_NotificationBody> createState() => _NotificationBodyState();
}

class _NotificationBodyState extends State<_NotificationBody> {
  // ============================================================
  // USER + BASE URL
  // ============================================================

  late UserInfoModel loggedUser;
  late final String _baseUrl;

  // ============================================================
  // CONTROLLER
  // ============================================================

  final TextEditingController _searchController =
  TextEditingController();

  // ============================================================
  // DATA
  // ============================================================

  final List<Map<String, dynamic>> _shipmentList = [];

  List<Map<String, dynamic>> _filteredList = [];

  bool _isLoading = true;

  String? _errorMessage;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    loggedUser = context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    _baseUrl = _resolveDynamicBaseUrl();

    debugPrint(
      "Notification User ID : ${loggedUser.userId}",
    );

    debugPrint(
      "Notification Base URL: $_baseUrl",
    );

    _searchController.addListener(_filterList);

    _loadIntransitList();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.removeListener(_filterList);
    _searchController.dispose();

    super.dispose();
  }

  // ============================================================
  // REMOVE TRAILING SLASH
  // ============================================================

  String _removeTrailingSlashes(String value) {
    return value.trim().replaceAll(
      RegExp(r'/+$'),
      '',
    );
  }

  // ============================================================
  // DYNAMIC BASE URL
  // ============================================================

  String _resolveDynamicBaseUrl() {
    final loggedState =
        context.read<LoggedUserInfoCubit>().state;

    final String savedCompanyBaseUrl =
        loggedState.companyModel?.baseUrl.trim() ?? '';

    try {
      final String injectedBaseUrl =
      getService<AppConfig>().baseUrl.trim();

      if (injectedBaseUrl.isNotEmpty) {
        debugPrint(
          "Injected Base URL: $injectedBaseUrl",
        );

        return _removeTrailingSlashes(
          injectedBaseUrl,
        );
      }
    } catch (error) {
      debugPrint(
        "AppConfig base URL read failed: $error",
      );
    }

    if (savedCompanyBaseUrl.isNotEmpty) {
      debugPrint(
        "Saved Company Base URL: $savedCompanyBaseUrl",
      );

      return _removeTrailingSlashes(
        savedCompanyBaseUrl,
      );
    }

    return '';
  }

  // ============================================================
  // VALID BASE URL
  // ============================================================

  bool _isValidBaseUrl(String value) {
    final Uri? parsedUrl = Uri.tryParse(value);

    return parsedUrl != null &&
        parsedUrl.hasScheme &&
        parsedUrl.hasAuthority &&
        (parsedUrl.scheme == 'http' ||
            parsedUrl.scheme == 'https');
  }

  // ============================================================
  // BUILD API URL
  // ============================================================

  Uri _buildApiUri(
      String path, {
        Map<String, dynamic>? queryParameters,
      }) {
    final String safePath =
    path.startsWith('/') ? path : '/$path';

    final Uri uri = Uri.parse(
      '$_baseUrl$safePath',
    );

    if (queryParameters == null ||
        queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: queryParameters.map(
            (key, value) => MapEntry(
          key,
          value.toString(),
        ),
      ),
    );
  }

  // ============================================================
  // LOAD NOTIFICATIONS
  // ============================================================

  Future<void> _loadIntransitList() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_baseUrl.isEmpty) {
        throw Exception(
          "Selected company base URL not found.",
        );
      }

      if (!_isValidBaseUrl(_baseUrl)) {
        throw Exception(
          "Selected company base URL is invalid: $_baseUrl",
        );
      }

      final Uri uri = _buildApiUri(
        '/ords/rpro/invtran/Intransit_receive',
        queryParameters: {
          'p_user_id': loggedUser.userId,
        },
      );

      debugPrint("");
      debugPrint(
        "==============================================",
      );
      debugPrint("NOTIFICATION API");
      debugPrint("METHOD      : PUT");
      debugPrint("BASE URL    : $_baseUrl");
      debugPrint("USER ID     : ${loggedUser.userId}");
      debugPrint("REQUEST URL : $uri");
      debugPrint(
        "==============================================",
      );

      final http.Response response =
      await http
          .put(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 30),
      );

      debugPrint(
        "STATUS CODE : ${response.statusCode}",
      );

      debugPrint(
        "RESPONSE    : ${response.body}",
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          "Server returned HTTP ${response.statusCode}",
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception(
          "Server returned empty response.",
        );
      }

      final dynamic decodedResponse =
      jsonDecode(response.body);

      if (decodedResponse is! Map) {
        throw Exception(
          "Invalid API response format.",
        );
      }

      final Map<String, dynamic> responseJson =
      Map<String, dynamic>.from(
        decodedResponse,
      );

      // ========================================================
      // API ERROR CHECK
      // ========================================================

      if (responseJson.containsKey("status_code")) {
        final int? apiStatusCode = int.tryParse(
          responseJson["status_code"]?.toString() ?? "",
        );

        if (apiStatusCode != null &&
            apiStatusCode >= 400) {
          final String message =
              responseJson["message"]?.toString() ??
                  responseJson["error_message"]?.toString() ??
                  responseJson["error"]?.toString() ??
                  "Failed to load data.";

          throw Exception(message);
        }
      }

      // ========================================================
      // LIST
      // ========================================================

      dynamic rawList =
      responseJson["Intransit_shipment"];

      rawList ??=
      responseJson["intransit_shipment"];

      if (rawList == null) {
        throw Exception(
          "Intransit_shipment list not found.",
        );
      }

      if (rawList is! List) {
        throw Exception(
          "Invalid Intransit_shipment format.",
        );
      }

      final List<Map<String, dynamic>>
      loadedList = [];

      for (final dynamic item in rawList) {
        if (item is Map) {
          loadedList.add(
            Map<String, dynamic>.from(item),
          );
        }
      }

      if (!mounted) return;

      setState(() {
        _shipmentList
          ..clear()
          ..addAll(loadedList);

        _filteredList =
        List<Map<String, dynamic>>.from(
          _shipmentList,
        );

        _isLoading = false;
      });

      debugPrint(
        "TOTAL RECORD : ${_shipmentList.length}",
      );
    } on FormatException catch (error) {
      debugPrint(
        "JSON FORMAT ERROR : $error",
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;

        _errorMessage =
        "Server returned invalid JSON data.";
      });
    } catch (error, stackTrace) {
      debugPrint(
        "NOTIFICATION API ERROR : $error",
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;

        _errorMessage = error
            .toString()
            .replaceFirst(
          "Exception: ",
          "",
        );
      });
    }
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _filterList() {
    final String searchText =
    _searchController.text
        .trim()
        .toLowerCase();

    if (!mounted) return;

    if (searchText.isEmpty) {
      setState(() {
        _filteredList =
        List<Map<String, dynamic>>.from(
          _shipmentList,
        );
      });

      return;
    }

    final List<Map<String, dynamic>> result =
    _shipmentList.where(
          (Map<String, dynamic> item) {
        final String description = _getValue(
          item,
          [
            "item_description",
            "description",
          ],
        ).toLowerCase();

        final String qty = _getValue(
          item,
          [
            "pending_quantity",
            "Quantity",
            "quantity",
          ],
        ).toLowerCase();

        final String status = _getValue(
          item,
          [
            "shipment_line_status_code",
            "status",
          ],
        ).toLowerCase();

        final String displayStatus =
        status == "expected"
            ? "pending receive"
            : status;

        return description.contains(searchText) ||
            qty.contains(searchText) ||
            status.contains(searchText) ||
            displayStatus.contains(searchText);
      },
    ).toList();

    setState(() {
      _filteredList = result;
    });
  }

  // ============================================================
  // JSON VALUE HELPER
  // ============================================================

  String _getValue(
      Map<String, dynamic> json,
      List<String> possibleKeys,
      ) {
    for (final String requestedKey
    in possibleKeys) {
      if (json.containsKey(requestedKey)) {
        final dynamic value =
        json[requestedKey];

        if (_isValidValue(value)) {
          return value.toString();
        }
      }

      for (final MapEntry<String, dynamic>
      entry in json.entries) {
        if (entry.key.toLowerCase() ==
            requestedKey.toLowerCase()) {
          if (_isValidValue(entry.value)) {
            return entry.value.toString();
          }
        }
      }
    }

    return "";
  }

  bool _isValidValue(dynamic value) {
    if (value == null) {
      return false;
    }

    final String text =
    value.toString().trim();

    if (text.isEmpty) {
      return false;
    }

    if (text.toLowerCase() == "null") {
      return false;
    }

    return true;
  }

  // ============================================================
  // STATUS DISPLAY NAME
  // ============================================================

  String _getDisplayStatus(
      String status,
      ) {
    if (status.trim().toUpperCase() ==
        "EXPECTED") {
      return "Pending Receive";
    }

    return status;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Colors.grey.shade100,

      appBar: AppBar(
        elevation: 0,
        backgroundColor:
        appTheme.primary,
        foregroundColor:
        appTheme.white,

        title: const Text(
          "Notification",
          style: TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),

            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _buildSearchBar() {
    return Container(
      width: double.infinity,
      color: appTheme.white,
      padding:
      const EdgeInsets.all(12),

      child: TextField(
        controller:
        _searchController,

        decoration: InputDecoration(
          hintText: "Search...",

          prefixIcon:
          const Icon(
            Icons.search,
          ),

          suffixIcon:
          _searchController
              .text
              .isNotEmpty
              ? IconButton(
            onPressed: () {
              _searchController
                  .clear();
            },
            icon:
            const Icon(
              Icons.clear,
            ),
          )
              : null,

          filled: true,

          fillColor:
          Colors.grey.shade100,

          contentPadding:
          const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 12,
          ),

          enabledBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10),
            borderSide:
            BorderSide(
              color:
              Colors.grey.shade300,
            ),
          ),

          focusedBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10),
            borderSide:
            BorderSide(
              color:
              appTheme.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child:
        CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child:
        SingleChildScrollView(
          padding:
          const EdgeInsets.all(20),

          child: Column(
            mainAxisSize:
            MainAxisSize.min,

            children: [
              Icon(
                Icons.error_outline,
                size: 60,
                color:
                Colors.red.shade400,
              ),

              const SizedBox(
                height: 12,
              ),

              const Text(
                "Failed to load data",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              Text(
                _errorMessage!,
                textAlign:
                TextAlign.center,
              ),

              const SizedBox(
                height: 15,
              ),

              ElevatedButton.icon(
                onPressed:
                _loadIntransitList,
                icon: const Icon(
                  Icons.refresh,
                ),
                label: const Text(
                  "Retry",
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_shipmentList.isEmpty) {
      return RefreshIndicator(
        onRefresh:
        _loadIntransitList,

        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),

          children: const [
            SizedBox(
              height: 160,
            ),

            Icon(
              Icons.notifications_none,
              size: 70,
              color: Colors.grey,
            ),

            SizedBox(
              height: 12,
            ),

            Center(
              child: Text(
                "No notification found",
              ),
            ),
          ],
        ),
      );
    }

    if (_filteredList.isEmpty) {
      return RefreshIndicator(
        onRefresh:
        _loadIntransitList,

        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),

          children: const [
            SizedBox(
              height: 160,
            ),

            Icon(
              Icons.search_off,
              size: 70,
              color: Colors.grey,
            ),

            SizedBox(
              height: 12,
            ),

            Center(
              child: Text(
                "No matching data found",
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh:
      _loadIntransitList,

      child:
      ListView.separated(
        padding:
        const EdgeInsets.all(12),

        physics:
        const AlwaysScrollableScrollPhysics(),

        itemCount:
        _filteredList.length,

        separatorBuilder:
            (context, index) =>
        const SizedBox(
          height: 8,
        ),

        itemBuilder:
            (context, index) {
          final Map<String, dynamic> item =
          _filteredList[index];

          return _buildShipmentCard(
            item,
            index,
          );
        },
      ),
    );
  }

  // ============================================================
  // NOTIFICATION CARD
  // ONLY:
  // DESCRIPTION
  // QTY
  // STATUS
  // ============================================================

  Widget _buildShipmentCard(
      Map<String, dynamic> item,
      int index,
      ) {
    final String description =
    _getValue(
      item,
      [
        "item_description",
        "description",
      ],
    );

    final String qty = _getValue(
      item,
      [
        "pending_quantity",
        "Quantity",
        "quantity",
      ],
    );

    final String status =
    _getValue(
      item,
      [
        "shipment_line_status_code",
        "status",
      ],
    );

    final String displayStatus =
    _getDisplayStatus(
      status,
    );

    return Card(
      elevation: 1.5,
      margin: EdgeInsets.zero,
      color: appTheme.white,

      clipBehavior:
      Clip.antiAlias,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(10),
      ),

      child: InkWell(
        // ======================================================
        // CLICK -> INV-C-39
        // ======================================================

        onTap: () {
          context.pushNamed(
            InvC39Screen.routeName,

            // InvC39Screen-এর fromName required
            extra: "Notification",
          );
        },

        child: Padding(
          padding:
          const EdgeInsets.all(14),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              // =================================================
              // DESCRIPTION
              // =================================================

              Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  const SizedBox(
                    width: 95,

                    child: Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),

                  const Text(
                    ": ",
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      description.isNotEmpty
                          ? description
                          : "-",

                      style:
                      const TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 10,
              ),

              // =================================================
              // QTY
              // =================================================

              Row(
                children: [
                  const SizedBox(
                    width: 95,

                    child: Text(
                      "Qty",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),

                  const Text(
                    ": ",
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  Expanded(
                    child: Text(
                      qty.isNotEmpty
                          ? qty
                          : "-",

                      style:
                      const TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 10,
              ),

              // =================================================
              // STATUS
              // =================================================

              Row(
                children: [
                  const SizedBox(
                    width: 95,

                    child: Text(
                      "Status",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),

                  const Text(
                    ": ",
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  Expanded(
                    child: Align(
                      alignment:
                      Alignment.centerLeft,

                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),

                        decoration:
                        BoxDecoration(
                          color:
                          _getStatusColor(
                            status,
                          ).withOpacity(
                            0.10,
                          ),

                          borderRadius:
                          BorderRadius.circular(
                            20,
                          ),
                        ),

                        child: Text(
                          displayStatus.isNotEmpty
                              ? displayStatus
                              : "-",

                          style:
                          TextStyle(
                            fontSize: 12,
                            fontWeight:
                            FontWeight.bold,
                            color:
                            _getStatusColor(
                              status,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 4,
              ),

              Align(
                alignment:
                Alignment.centerRight,

                child: Icon(
                  Icons
                      .arrow_forward_ios_rounded,
                  size: 14,
                  color:
                  Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // STATUS COLOR
  // ============================================================

  Color _getStatusColor(
      String status,
      ) {
    switch (status
        .trim()
        .toUpperCase()) {
      case "EXPECTED":
        return Colors.orange.shade700;

      case "PARTIALLY RECEIVED":
        return Colors.blue.shade700;

      case "RECEIVED":
        return Colors.green.shade700;

      default:
        return Colors.grey.shade700;
    }
  }
}
