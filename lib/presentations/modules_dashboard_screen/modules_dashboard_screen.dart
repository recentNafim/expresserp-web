//
//
// import 'dart:convert';
// import 'dart:math' as math;
//
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
// import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/cubit/app_info_cubit_cubit.dart';
// import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';
//
// import '../company_switch/company_select_login_screen.dart';
// import '../opm_dash_details_screen.dart/opm_dash_details_screen.dart';
//
// const Color _dashPrimary = Color(0xFF1D4ED8);
// const Color _dashSecondary = Color(0xFF0EA5E9);
// const Color _dashPrimaryDark = Color(0xFF0F2F6B);
// const Color _dashBg = Color(0xFFF6F8FC);
// const Color _dashCardBg = Color(0xFFFFFFFF);
// const Color _dashModuleBg = Color(0xFFF1F7FF);
// const Color _dashBorder = Color(0xFFD6E6F8);
// const Color _dashTextDark = Color(0xFF0F172A);
//
// const LinearGradient _dashMainGradient = LinearGradient(
//   begin: Alignment.topLeft,
//   end: Alignment.bottomRight,
//   colors: [
//     _dashPrimary,
//     _dashSecondary,
//   ],
// );
//
// const LinearGradient _dashHeaderGradient = LinearGradient(
//   begin: Alignment.centerLeft,
//   end: Alignment.centerRight,
//   colors: [
//     _dashPrimary,
//     _dashSecondary,
//   ],
// );
//
// class ModulesDashboardScreen extends StatelessWidget {
//   const ModulesDashboardScreen({super.key});
//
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
//       ],
//       child: const DashboardScreenBody(),
//     );
//   }
// }
//
// class DashboardScreenBody extends StatefulWidget {
//   const DashboardScreenBody({super.key});
//
//   @override
//   State<DashboardScreenBody> createState() => _DashboardScreenBodyState();
// }
//
// class _DashboardScreenBodyState extends State<DashboardScreenBody> {
//   late UserInfoModel loggedUser;
//   late final String _baseUrl;
//
//   bool _goCompanySelectAfterLogout = false;
//
//   bool _isDashboardLoading = true;
//   String? _dashboardError;
//   List<_DashboardCardItem> _cards = const [];
//
//   int _currentCarouselIndex = 0;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     _baseUrl = _resolveDynamicBaseUrl();
//
//     debugPrint('Dashboard dynamic base URL: $_baseUrl');
//
//     context.read<UserMenuBloc>().add(
//       UserMenuGet(userId: loggedUser.userId),
//     );
//
//     context.read<UserOrgBloc>().add(
//       UserOrgGet(
//         userId: loggedUser.userId,
//         orgType: "prod",
//       ),
//     );
//
//     _loadDashboard();
//   }
//
//
//   Future<void> _showAccountOptionMenu(
//       BuildContext buttonContext,
//       ) async {
//     final RenderBox button =
//     buttonContext.findRenderObject() as RenderBox;
//
//     final RenderBox overlay =
//     Overlay.of(buttonContext)
//         .context
//         .findRenderObject() as RenderBox;
//
//     final Offset buttonPosition =
//     button.localToGlobal(
//       Offset.zero,
//       ancestor: overlay,
//     );
//
//     final String? selected =
//     await showMenu<String>(
//       context: buttonContext,
//       color: appTheme.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       position: RelativeRect.fromRect(
//         Rect.fromLTWH(
//           buttonPosition.dx,
//           buttonPosition.dy + button.size.height,
//           button.size.width,
//           button.size.height,
//         ),
//         Offset.zero & overlay.size,
//       ),
//       items: [
//         PopupMenuItem<String>(
//           value: "logout",
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.logout,
//                 color: _dashPrimary,
//                 size: 20,
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 "Logout",
//                 style: textTheme.bodyMedium!.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//         PopupMenuItem<String>(
//           value: "notification",
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.notifications,
//                 color: _dashPrimary,
//                 size: 22,
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 "Notifications",
//                 style: textTheme.bodyMedium!.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//
//     if (!mounted || selected == null) {
//       return;
//     }
//
//     await Future<void>.delayed(
//       const Duration(milliseconds: 80),
//     );
//
//     if (!mounted) return;
//
//     if (selected == "logout") {
//       await _logout(
//         switchCompany: false,
//       );
//     } else if (selected == "notification") {
//       context.pushNamed(
//         CompanySelectLoginScreen.routeName,
//       );
//     }
//   }
//
//   // Future<void> _showAccountOptionMenu(BuildContext buttonContext) async {
//   //   final RenderBox button = buttonContext.findRenderObject() as RenderBox;
//   //
//   //   final RenderBox overlay =
//   //   Overlay.of(buttonContext).context.findRenderObject() as RenderBox;
//   //
//   //   final Offset buttonPosition = button.localToGlobal(
//   //     Offset.zero,
//   //     ancestor: overlay,
//   //   );
//   //
//   //   final String? selected = await showMenu<String>(
//   //     context: buttonContext,
//   //     color: appTheme.white,
//   //     shape: RoundedRectangleBorder(
//   //       borderRadius: BorderRadius.circular(12),
//   //     ),
//   //     position: RelativeRect.fromRect(
//   //       Rect.fromLTWH(
//   //         buttonPosition.dx,
//   //         buttonPosition.dy + button.size.height,
//   //         button.size.width,
//   //         button.size.height,
//   //       ),
//   //       Offset.zero & overlay.size,
//   //     ),
//   //     items: [
//   //       PopupMenuItem<String>(
//   //         value: "logout",
//   //         child: Row(
//   //           children: [
//   //             const Icon(
//   //               Icons.logout,
//   //               color: _dashPrimary,
//   //               size: 20,
//   //             ),
//   //             const SizedBox(width: 10),
//   //             Text(
//   //               "Logout",
//   //               style: textTheme.bodyMedium!.copyWith(
//   //                 fontWeight: FontWeight.bold,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //       ),
//   //       PopupMenuItem<String>(
//   //         value: "Switch",
//   //         child: Row(
//   //           children: [
//   //             const Icon(
//   //               Icons.notifications,
//   //               color: _dashPrimary,
//   //               size: 22,
//   //             ),
//   //             const SizedBox(width: 10),
//   //             Text(
//   //               "Notifications",
//   //               style: textTheme.bodyMedium!.copyWith(
//   //                 fontWeight: FontWeight.bold,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   //
//   //   if (!mounted || selected == null) return;
//   //
//   //   await Future<void>.delayed(const Duration(milliseconds: 80));
//   //
//   //   if (!mounted) return;
//   //
//   //   if (selected == "logout") {
//   //     await _logout(switchCompany: false);
//   //   } else if (selected == "switch") {
//   //     // await _logout(switchCompany: true);
//   //     context.pushNamed(
//   //        CompanySelectLoginScreen.routeName
//   //     );
//   //   }
//   // }
//
//   Future<void> _logout({required bool switchCompany}) async {
//     _goCompanySelectAfterLogout = switchCompany;
//
//     if (switchCompany) {
//       try {
//         await getIt<LocalDataRepository>().clearCompanyFrmLocal();
//       } catch (e) {
//         if (!mounted) return;
//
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
//   String _removeTrailingSlashes(String value) {
//     return value.trim().replaceAll(RegExp(r'/+$'), '');
//   }
//
//   String _resolveDynamicBaseUrl() {
//     final loggedState = context.read<LoggedUserInfoCubit>().state;
//     final String savedCompanyBaseUrl =
//         loggedState.companyModel?.baseUrl.trim() ?? '';
//
//     try {
//       final String injectedBaseUrl = getService<AppConfig>().baseUrl.trim();
//
//       if (injectedBaseUrl.isNotEmpty) {
//         return _removeTrailingSlashes(injectedBaseUrl);
//       }
//     } catch (error) {
//       debugPrint('AppConfig base URL read failed: $error');
//     }
//
//     if (savedCompanyBaseUrl.isNotEmpty) {
//       return _removeTrailingSlashes(savedCompanyBaseUrl);
//     }
//
//     return '';
//   }
//
//   Uri _buildApiUri(
//       String path, {
//         Map<String, dynamic>? queryParameters,
//       }) {
//     final String safePath = path.startsWith('/') ? path : '/$path';
//     final Uri uri = Uri.parse('$_baseUrl$safePath');
//
//     if (queryParameters == null || queryParameters.isEmpty) {
//       return uri;
//     }
//
//     return uri.replace(
//       queryParameters: queryParameters.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//   }
//
//   bool _isValidBaseUrl(String value) {
//     final Uri? parsedUrl = Uri.tryParse(value);
//
//     return parsedUrl != null &&
//         parsedUrl.hasScheme &&
//         parsedUrl.hasAuthority &&
//         (parsedUrl.scheme == 'http' || parsedUrl.scheme == 'https');
//   }
//
//   Future<void> _loadDashboard() async {
//     if (mounted) {
//       setState(() {
//         _isDashboardLoading = true;
//         _dashboardError = null;
//       });
//     }
//
//     try {
//       if (_baseUrl.isEmpty) {
//         throw Exception('Selected company base URL not found');
//       }
//
//       if (!_isValidBaseUrl(_baseUrl)) {
//         throw Exception('Selected company base URL is invalid: $_baseUrl');
//       }
//
//       final Uri uri = _buildApiUri(
//         '/ords/rpro/batch/opmDashboardSM',
//         queryParameters: {
//           'userid': loggedUser.userId,
//         },
//       );
//
//       debugPrint('Dashboard API URL: $uri');
//
//       final http.Response response = await http
//           .post(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           'Dashboard API failed. Status: ${response.statusCode}, '
//               'Response: ${response.body}',
//         );
//       }
//
//       final dynamic decodedResponse = jsonDecode(response.body);
//
//       if (decodedResponse is! Map<String, dynamic>) {
//         throw const FormatException('Invalid dashboard API response');
//       }
//
//       final _DashboardApiResponse parsed =
//       _DashboardApiResponse.fromJson(decodedResponse);
//
//       if (!mounted) return;
//
//       setState(() {
//         _cards = parsed.toCards();
//         _isDashboardLoading = false;
//         _currentCarouselIndex = 0;
//       });
//     } catch (error, stackTrace) {
//       debugPrint('Dashboard load error: $error');
//       debugPrintStack(stackTrace: stackTrace);
//
//       if (!mounted) return;
//
//       setState(() {
//         _dashboardError = error.toString().replaceFirst('Exception: ', '');
//         _isDashboardLoading = false;
//         _cards = const [];
//         _currentCarouselIndex = 0;
//       });
//     }
//   }
//
//   Widget _buildDashboardSection() {
//     if (_isDashboardLoading) {
//       return const SizedBox(
//         height: 185,
//         child: Center(child: CircularProgressIndicator()),
//       );
//     }
//
//     if (_dashboardError != null) {
//       return SizedBox(
//         height: 185,
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Center(
//             child: Text(
//               _dashboardError!,
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ),
//       );
//     }
//
//     if (_cards.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     final screenHeight = MediaQuery.of(context).size.height;
//     final double carouselHeight =
//     (screenHeight * 0.22).clamp(165.0, 195.0).toDouble();
//
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         CarouselSlider.builder(
//           itemCount: _cards.length,
//           itemBuilder: (context, index, realIndex) {
//             final item = _cards[index];
//
//             return _DashboardStatCard(
//               data: item.data,
//               lable: item.label,
//               height: carouselHeight,
//               onTap: () {
//                 if (item.label == "Task Status") {
//                   context.pushNamed(OpmDashDetailsScreen.routeName);
//                 }
//               },
//             );
//           },
//           options: CarouselOptions(
//             height: carouselHeight,
//             viewportFraction: 1.0,
//             padEnds: false,
//             enlargeCenterPage: false,
//             autoPlay: _cards.length > 1,
//             autoPlayInterval: const Duration(seconds: 4),
//             autoPlayAnimationDuration: const Duration(milliseconds: 700),
//             enableInfiniteScroll: _cards.length > 1,
//             scrollDirection: Axis.horizontal,
//             onPageChanged: (index, reason) {
//               setState(() {
//                 _currentCarouselIndex = index;
//               });
//             },
//           ),
//         ),
//         const SizedBox(height: 8),
//         if (_cards.length > 1)
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: List.generate(
//               _cards.length,
//                   (index) {
//                 final isActive = index == _currentCarouselIndex;
//
//                 return AnimatedContainer(
//                   duration: const Duration(milliseconds: 250),
//                   margin: const EdgeInsets.symmetric(horizontal: 4),
//                   height: 7,
//                   width: isActive ? 20 : 7,
//                   decoration: BoxDecoration(
//                     color: isActive
//                         ? _dashPrimary
//                         : _dashPrimary.withOpacity(0.25),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildModuleGrid(List<dynamic> menuItems) {
//     if (menuItems.isEmpty) {
//       return ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: _dashModuleBg,
//               borderRadius: BorderRadius.circular(14),
//               border: Border.all(
//                 color: _dashBorder,
//               ),
//             ),
//             child: Center(
//               child: Text(
//                 "No module found",
//                 style: textTheme.bodyMedium,
//               ),
//             ),
//           ),
//         ],
//       );
//     }
//
//     return GridView.builder(
//       padding: const EdgeInsets.fromLTRB(12, 8, 12, 30),
//       physics: const AlwaysScrollableScrollPhysics(),
//       itemCount: menuItems.length,
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 3,
//         crossAxisSpacing: 10,
//         mainAxisSpacing: 10,
//         childAspectRatio: 0.82,
//       ),
//       itemBuilder: (context, index) {
//         final item = menuItems[index];
//         final moduleName = (item.moduleName ?? "").toString();
//
//         return _ModuleGridCard(
//           title: moduleName,
//           onTap: () {
//             context.pushNamed(
//               ModuleScreen.routeName,
//               extra: moduleName,
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildMainBody(List<dynamic> menuItems) {
//     final bool showDashboardArea =
//         _isDashboardLoading || _dashboardError != null || _cards.isNotEmpty;
//
//     return Column(
//       children: [
//         if (showDashboardArea) ...[
//           const SizedBox(height: 8),
//           _buildDashboardSection(),
//           const SizedBox(height: 10),
//         ],
//         Expanded(
//           child: RefreshIndicator(
//             onRefresh: _loadDashboard,
//             child: _buildModuleGrid(menuItems),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _dashBg,
//       body: Column(
//         children: [
//           Container(
//             decoration: const BoxDecoration(
//               gradient: _dashMainGradient,
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(20),
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//             padding: const EdgeInsets.all(8),
//             child: Column(
//               children: [
//                 SizedBox(height: MediaQuery.of(context).viewPadding.top),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     GestureDetector(
//                       onTap: () {
//                         context.pushNamed(UserProfileScreen.routeName);
//                       },
//                       child: Container(
//                         height: 80,
//                         width: 80,
//                         padding: const EdgeInsets.all(5),
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: appTheme.white,
//                             width: 2,
//                           ),
//                           image: DecorationImage(
//                             fit: BoxFit.fill,
//                             image: AssetImage(ImageConstant.malePlaceholder),
//                           ),
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
//                         builder: (context, state) {
//                           return Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Flexible(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       state.userInfoModel?.userName ?? "",
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white,
//                                       ),
//                                     ),
//                                     Text(
//                                       "ID: ${state.userInfoModel?.userId ?? ""}",
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white,
//                                       ),
//                                     ),
//                                     Text(
//                                       "Company: ${state.companyModel?.comName ?? ""}",
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               BlocConsumer<LoginBloc, LoginState>(
//                                 listener: (context, state) {
//                                   if (state is LoginInitial) {
//                                     if (!mounted) return;
//
//                                     final goCompany =
//                                         _goCompanySelectAfterLogout;
//                                     _goCompanySelectAfterLogout = false;
//
//                                     context.pushReplacementNamed(
//                                       goCompany
//                                           ? CompanySelectLoginScreen.routeName
//                                           : LoginScreen.routeName,
//                                     );
//                                   }
//                                 },
//                                 builder: (context, state) {
//                                   if (state is LoginLoading) {
//                                     return const SizedBox(
//                                       height: 36,
//                                       width: 36,
//                                       child: Padding(
//                                         padding: EdgeInsets.all(7),
//                                         child: CircularProgressIndicator(
//                                           strokeWidth: 2,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     );
//                                   }
//
//                                   return Builder(
//                                     builder: (buttonContext) {
//                                       return IconButton(
//                                         tooltip: "Options",
//                                         onPressed: () async {
//                                           await _showAccountOptionMenu(
//                                             buttonContext,
//                                           );
//                                         },
//                                         icon: Icon(
//                                           Icons.more_vert,
//                                           color: appTheme.white,
//                                           size: 32,
//                                         ),
//                                       );
//                                     },
//                                   );
//                                 },
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: BlocBuilder<UserMenuBloc, UserMenuState>(
//               builder: (context, state) {
//                 final menuItems = state is UserMenuSuccess
//                     ? state.menuItems
//                     .where((e) => (e.moduleName ?? "").trim().isNotEmpty)
//                     .toList()
//                     : [];
//
//                 return _buildMainBody(menuItems);
//               },
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         height: 30,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//             colors: [
//               _dashPrimaryDark,
//               _dashPrimary,
//             ],
//           ),
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(8),
//             topRight: Radius.circular(8),
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               "Version:",
//               style: textTheme.bodyMedium!.copyWith(
//                 color: appTheme.white,
//               ),
//             ),
//             const SizedBox(width: 10),
//             BlocBuilder<AppInfoCubitCubit, String?>(
//               builder: (context, state) {
//                 if (state != null) {
//                   return Text(
//                     state,
//                     style: textTheme.bodyMedium!.copyWith(
//                       color: appTheme.white,
//                     ),
//                   );
//                 }
//
//                 return const SizedBox.shrink();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _ModuleGridCard extends StatelessWidget {
//   const _ModuleGridCard({
//     required this.title,
//     required this.onTap,
//   });
//
//   final String title;
//   final VoidCallback onTap;
//
//   IconData _iconForTitle(String value) {
//     final text = value.toLowerCase().trim();
//
//     if (text == "opm" || text.contains("production")) {
//       return Icons.factory_outlined;
//     }
//
//     if (text.contains("task")) {
//       return Icons.task_alt_outlined;
//     }
//
//     if (text == "po" || text.contains("purchase")) {
//       return Icons.receipt_long_outlined;
//     }
//
//     if (text == "om" || text.contains("order")) {
//       return Icons.shopping_cart_checkout_outlined;
//     }
//
//     if (text.contains("system") || text.contains("admin")) {
//       return Icons.admin_panel_settings_outlined;
//     }
//
//     if (text.contains("project")) {
//       return Icons.account_tree_outlined;
//     }
//
//     if (text == "inv" || text.contains("inventory")) {
//       return Icons.inventory_2_outlined;
//     }
//
//     if (text.contains("energy")) {
//       return Icons.bolt_outlined;
//     }
//
//     return Icons.apps_outlined;
//   }
//
//   Color _iconBgColor(String value) {
//     final text = value.toLowerCase().trim();
//
//     if (text == "opm" || text.contains("production")) {
//       return const Color(0xFF2563EB);
//     }
//
//     if (text.contains("task")) {
//       return const Color(0xFF16A34A);
//     }
//
//     if (text == "po" || text.contains("purchase")) {
//       return const Color(0xFF7C3AED);
//     }
//
//     if (text == "om" || text.contains("order")) {
//       return const Color(0xFF0891B2);
//     }
//
//     if (text.contains("system") || text.contains("admin")) {
//       return const Color(0xFFDC2626);
//     }
//
//     if (text.contains("project")) {
//       return const Color(0xFFF97316);
//     }
//
//     if (text == "inv" || text.contains("inventory")) {
//       return const Color(0xFF0284C7);
//     }
//
//     if (text.contains("energy")) {
//       return const Color(0xFFF59E0B);
//     }
//
//     return _dashPrimary;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final iconData = _iconForTitle(title);
//     final iconColor = _iconBgColor(title);
//
//     return Material(
//       color: Colors.transparent,
//       borderRadius: BorderRadius.circular(16),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(16),
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
//           decoration: BoxDecoration(
//             color: _dashModuleBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(
//               color: _dashBorder,
//               width: 1.2,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: _dashPrimary.withOpacity(0.08),
//                 blurRadius: 12,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 height: 46,
//                 width: 46,
//                 decoration: BoxDecoration(
//                   color: iconColor,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: iconColor.withOpacity(0.22),
//                       blurRadius: 7,
//                       offset: const Offset(0, 3),
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   iconData,
//                   color: Colors.white,
//                   size: 24,
//                 ),
//               ),
//               const SizedBox(height: 7),
//               Flexible(
//                 child: Text(
//                   title,
//                   maxLines: 2,
//                   textAlign: TextAlign.center,
//                   overflow: TextOverflow.ellipsis,
//                   style: textTheme.bodySmall!.copyWith(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w800,
//                     color: _dashTextDark,
//                     height: 1.15,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _DashboardApiResponse {
//   final _TaskStatus? taskStatus;
//   final List<_DcStatus> dc1;
//   final List<_DcStatus> dc2;
//   final List<_DcStatus> dc3;
//   final List<_DcStatus> dc4;
//
//   const _DashboardApiResponse({
//     required this.taskStatus,
//     required this.dc1,
//     required this.dc2,
//     required this.dc3,
//     required this.dc4,
//   });
//
//   factory _DashboardApiResponse.fromJson(Map<String, dynamic> json) {
//     final jobList = (json['job_details_status'] as List? ?? [])
//         .map((e) => Map<String, dynamic>.from(e as Map))
//         .toList();
//
//     return _DashboardApiResponse(
//       taskStatus:
//       jobList.isNotEmpty ? _TaskStatus.fromJson(jobList.first) : null,
//       dc1: (json['DC1'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//       dc2: (json['DC2'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//       dc3: (json['DC3'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//       dc4: (json['DC4'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//     );
//   }
//
//   List<_DashboardCardItem> toCards() {
//     final list = <_DashboardCardItem>[];
//
//     if (taskStatus != null) {
//       list.add(
//         _DashboardCardItem(
//           label: "Task Status",
//           data: taskStatus!.toTabMap(),
//         ),
//       );
//     }
//
//     void addDc(List<_DcStatus> source, String fallback) {
//       if (source.isEmpty) return;
//
//       final first = source.first;
//
//       list.add(
//         _DashboardCardItem(
//           label: first.title.trim().isNotEmpty ? first.title : fallback,
//           data: first.toTabMap(),
//         ),
//       );
//     }
//
//     addDc(dc1, "W1");
//     addDc(dc2, "W2");
//     addDc(dc3, "W3");
//     addDc(dc4, "W4");
//
//     return list;
//   }
// }
//
// class _TaskStatus {
//   final int totalTask;
//   final int completeTask;
//   final int pendingTask;
//   final double completePercent;
//   final double pendingPercent;
//
//   const _TaskStatus({
//     required this.totalTask,
//     required this.completeTask,
//     required this.pendingTask,
//     required this.completePercent,
//     required this.pendingPercent,
//   });
//
//   factory _TaskStatus.fromJson(Map<String, dynamic> json) {
//     return _TaskStatus(
//       totalTask: _toInt(json['Total_Task']),
//       completeTask: _toInt(json['Complate_Task']),
//       pendingTask: _toInt(json['Pending_Task']),
//       completePercent: _toDouble(json['Task_Com_p']),
//       pendingPercent: _toDouble(json['Task_Pending_P']),
//     );
//   }
//
//   Map<String, dynamic> toTabMap() {
//     return {
//       "Total Task": totalTask,
//       "Complete": completeTask,
//       "Pending": pendingTask,
//       "Complete %": completePercent,
//       "Pending %": pendingPercent,
//     };
//   }
// }
//
// class _DcStatus {
//   final String title;
//   final int totalPo;
//   final int totalItemCode;
//   final int totalQty;
//   final int totalCtnQty;
//
//   const _DcStatus({
//     required this.title,
//     required this.totalPo,
//     required this.totalItemCode,
//     required this.totalQty,
//     required this.totalCtnQty,
//   });
//
//   factory _DcStatus.fromJson(Map<String, dynamic> json) {
//     return _DcStatus(
//       title: json['title']?.toString() ?? '',
//       totalPo: _toInt(json['TOTAL_PO']),
//       totalItemCode: _toInt(json['TOTAL_ITEM_CODE']),
//       totalQty: _toInt(json['TOTAL_QTY']),
//       totalCtnQty: _toInt(json['TOTAL_CTN_QTY']),
//     );
//   }
//
//   Map<String, dynamic> toTabMap() {
//     return {
//       "PO": totalPo,
//       "Item Code": totalItemCode,
//       "Qty": totalQty,
//       "CTN Qty": totalCtnQty,
//     };
//   }
// }
//
// class _DashboardCardItem {
//   final String label;
//   final Map<String, dynamic> data;
//
//   const _DashboardCardItem({
//     required this.label,
//     required this.data,
//   });
// }
//
// class _DashboardStatCard extends StatelessWidget {
//   const _DashboardStatCard({
//     required this.data,
//     required this.lable,
//     this.onTap,
//     this.height = 240,
//   });
//
//   final Map<String, dynamic> data;
//   final String lable;
//   final VoidCallback? onTap;
//   final double height;
//
//   double _readDouble(dynamic v) {
//     if (v == null) return 0.0;
//     if (v is num) return v.toDouble();
//
//     return double.tryParse(v.toString().replaceAll('%', '').trim()) ?? 0.0;
//   }
//
//   bool _isPercentKey(String key) {
//     final k = key.trim().toLowerCase();
//
//     return k == 'complete %' || k == 'pending %';
//   }
//
//   String _formatValue(dynamic value) {
//     if (value == null) return "0";
//
//     if (value is int) return _comma(value);
//
//     if (value is double) {
//       if (value == value.roundToDouble()) return _comma(value.toInt());
//
//       return value.toStringAsFixed(2);
//     }
//
//     if (value is num) {
//       final d = value.toDouble();
//
//       if (d == d.roundToDouble()) return _comma(d.toInt());
//
//       return d.toStringAsFixed(2);
//     }
//
//     final parsed = num.tryParse(value.toString().replaceAll(',', ''));
//
//     if (parsed != null) {
//       if (parsed == parsed.roundToDouble()) return _comma(parsed.toInt());
//
//       return parsed.toStringAsFixed(2);
//     }
//
//     return value.toString();
//   }
//
//   String _comma(int value) {
//     final str = value.toString();
//     final chars = str.split('').reversed.toList();
//     final buffer = StringBuffer();
//
//     for (int i = 0; i < chars.length; i++) {
//       if (i > 0 && i % 3 == 0) buffer.write(',');
//       buffer.write(chars[i]);
//     }
//
//     return buffer.toString().split('').reversed.join();
//   }
//
//   Widget _valueRows(List<MapEntry<String, dynamic>> visibleEntries) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(
//         visibleEntries.length,
//             (index) {
//           final entry = visibleEntries[index];
//
//           return Padding(
//             padding: const EdgeInsets.symmetric(vertical: 3),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     entry.key,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: textTheme.bodySmall!.copyWith(
//                       fontSize: 12,
//                       fontWeight: FontWeight.bold,
//                       color: _dashTextDark,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   _formatValue(entry.value),
//                   style: textTheme.bodySmall!.copyWith(
//                     fontSize: 12,
//                     fontWeight: FontWeight.bold,
//                     color: _dashTextDark,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final complete = _readDouble(data['Complete %']);
//     final pending = _readDouble(data['Pending %']);
//     final showChart = lable == "Task Status" && (complete + pending) > 0;
//
//     final visibleEntries =
//     data.entries.where((e) => !_isPercentKey(e.key)).toList();
//
//     return SizedBox(
//       height: height,
//       width: double.infinity,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 10),
//         child: Material(
//           borderRadius: BorderRadius.circular(12),
//           elevation: 10,
//           clipBehavior: Clip.antiAlias,
//           child: GestureDetector(
//             onTap: onTap,
//             child: Container(
//               padding: const EdgeInsets.all(5),
//               decoration: BoxDecoration(
//                 color: _dashPrimary.withOpacity(0.14),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: _dashCardBg,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(vertical: 7),
//                       decoration: const BoxDecoration(
//                         gradient: _dashHeaderGradient,
//                         borderRadius: BorderRadius.only(
//                           topLeft: Radius.circular(10),
//                           topRight: Radius.circular(10),
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           lable,
//                           style: textTheme.bodyMedium!.copyWith(
//                             color: appTheme.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Expanded(
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 6,
//                         ),
//                         child: showChart
//                             ? Row(
//                           children: [
//                             Expanded(
//                               flex: 6,
//                               child: _valueRows(visibleEntries),
//                             ),
//                             const SizedBox(width: 10),
//                             SizedBox(
//                               width: 115,
//                               child: _MadeDuePieChart(
//                                 made: complete,
//                                 due: pending,
//                                 madeColor: Colors.green,
//                                 dueColor: Colors.amber,
//                               ),
//                             ),
//                           ],
//                         )
//                             : _valueRows(visibleEntries),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _MadeDuePieChart extends StatelessWidget {
//   const _MadeDuePieChart({
//     required this.made,
//     required this.due,
//     required this.madeColor,
//     required this.dueColor,
//   });
//
//   final double made;
//   final double due;
//   final Color madeColor;
//   final Color dueColor;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: 55,
//           height: 55,
//           child: CustomPaint(
//             painter: _PiePainter(
//               made: made,
//               due: due,
//               madeColor: madeColor,
//               dueColor: dueColor,
//             ),
//             child: const SizedBox.expand(),
//           ),
//         ),
//         const SizedBox(height: 6),
//         const _LegendRow(color: Colors.green, text: "Complete"),
//         const SizedBox(height: 4),
//         const _LegendRow(color: Colors.amber, text: "Pending"),
//       ],
//     );
//   }
// }
//
// class _LegendRow extends StatelessWidget {
//   const _LegendRow({
//     required this.color,
//     required this.text,
//   });
//
//   final Color color;
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Container(
//           width: 9,
//           height: 9,
//           decoration: BoxDecoration(
//             color: color,
//             shape: BoxShape.circle,
//           ),
//         ),
//         const SizedBox(width: 7),
//         Expanded(
//           child: Text(
//             text,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: textTheme.bodySmall!.copyWith(
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//               color: _dashTextDark,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _PiePainter extends CustomPainter {
//   _PiePainter({
//     required this.made,
//     required this.due,
//     required this.madeColor,
//     required this.dueColor,
//   });
//
//   final double made;
//   final double due;
//   final Color madeColor;
//   final Color dueColor;
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final total = made + due;
//
//     if (total <= 0) return;
//
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = math.min(size.width, size.height) / 2;
//     final strokeWidth = radius * 0.35;
//     final rect = Rect.fromCircle(
//       center: center,
//       radius: radius - strokeWidth / 2,
//     );
//
//     final madeSweep = (made / total) * math.pi * 2;
//     final dueSweep = (due / total) * math.pi * 2;
//
//     final paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth
//       ..strokeCap = StrokeCap.butt;
//
//     double start = -math.pi / 2;
//
//     paint.color = madeColor;
//     canvas.drawArc(rect, start, madeSweep, false, paint);
//
//     start += madeSweep;
//
//     paint.color = dueColor;
//     canvas.drawArc(rect, start, dueSweep, false, paint);
//
//     final tp = TextPainter(
//       text: TextSpan(
//         text: "${made.toStringAsFixed(0)}%",
//         style: textTheme.bodySmall?.copyWith(
//           fontWeight: FontWeight.w900,
//           fontSize: 11,
//           color: Colors.black87,
//         ),
//       ),
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     )..layout();
//
//     tp.paint(
//       canvas,
//       center - Offset(tp.width / 2, tp.height / 2),
//     );
//   }
//
//   @override
//   bool shouldRepaint(covariant _PiePainter oldDelegate) {
//     return oldDelegate.made != made ||
//         oldDelegate.due != due ||
//         oldDelegate.madeColor != madeColor ||
//         oldDelegate.dueColor != dueColor;
//   }
// }
//
// int _toInt(dynamic value) {
//   if (value == null) return 0;
//   if (value is int) return value;
//   if (value is double) return value.toInt();
//   if (value is num) return value.toInt();
//
//   return int.tryParse(value.toString()) ?? 0;
// }
//
// double _toDouble(dynamic value) {
//   if (value == null) return 0.0;
//   if (value is double) return value;
//   if (value is int) return value.toDouble();
//   if (value is num) return value.toDouble();
//
//   return double.tryParse(value.toString()) ?? 0.0;
// }



// import 'dart:convert';
// import 'dart:math' as math;
//
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
// import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/cubit/app_info_cubit_cubit.dart';
// import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';
//
// import '../company_switch/company_select_login_screen.dart';
// import '../opm_dash_details_screen.dart/opm_dash_details_screen.dart';
//
// const Color _dashPrimary = Color(0xFF1D4ED8);
// const Color _dashSecondary = Color(0xFF0EA5E9);
// const Color _dashPrimaryDark = Color(0xFF0F2F6B);
// const Color _dashBg = Color(0xFFF6F8FC);
// const Color _dashCardBg = Color(0xFFFFFFFF);
// const Color _dashModuleBg = Color(0xFFF1F7FF);
// const Color _dashBorder = Color(0xFFD6E6F8);
// const Color _dashTextDark = Color(0xFF0F172A);
//
// const LinearGradient _dashMainGradient = LinearGradient(
//   begin: Alignment.topLeft,
//   end: Alignment.bottomRight,
//   colors: [
//     _dashPrimary,
//     _dashSecondary,
//   ],
// );
//
// const LinearGradient _dashHeaderGradient = LinearGradient(
//   begin: Alignment.centerLeft,
//   end: Alignment.centerRight,
//   colors: [
//     _dashPrimary,
//     _dashSecondary,
//   ],
// );
//
// bool _isTablet(BuildContext context) =>
//     MediaQuery.sizeOf(context).shortestSide >= 600;
//
// bool _isLargeTablet(BuildContext context) =>
//     MediaQuery.sizeOf(context).shortestSide >= 900;
//
// class ModulesDashboardScreen extends StatelessWidget {
//   const ModulesDashboardScreen({super.key});
//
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
//       ],
//       child: const DashboardScreenBody(),
//     );
//   }
// }
//
// class DashboardScreenBody extends StatefulWidget {
//   const DashboardScreenBody({super.key});
//
//   @override
//   State<DashboardScreenBody> createState() => _DashboardScreenBodyState();
// }
//
// class _DashboardScreenBodyState extends State<DashboardScreenBody> {
//   late UserInfoModel loggedUser;
//   late final String _baseUrl;
//
//   bool _goCompanySelectAfterLogout = false;
//
//   bool _isDashboardLoading = true;
//   String? _dashboardError;
//   List<_DashboardCardItem> _cards = const [];
//
//   int _currentCarouselIndex = 0;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     _baseUrl = _resolveDynamicBaseUrl();
//
//     debugPrint('Dashboard dynamic base URL: $_baseUrl');
//
//     context.read<UserMenuBloc>().add(
//       UserMenuGet(userId: loggedUser.userId),
//     );
//
//     context.read<UserOrgBloc>().add(
//       UserOrgGet(
//         userId: loggedUser.userId,
//         orgType: "prod",
//       ),
//     );
//
//     _loadDashboard();
//   }
//
//   Future<void> _showAccountOptionMenu(BuildContext buttonContext) async {
//     final RenderBox button = buttonContext.findRenderObject() as RenderBox;
//
//     final RenderBox overlay =
//     Overlay.of(buttonContext).context.findRenderObject() as RenderBox;
//
//     final Offset buttonPosition = button.localToGlobal(
//       Offset.zero,
//       ancestor: overlay,
//     );
//
//     final String? selected = await showMenu<String>(
//       context: buttonContext,
//       color: appTheme.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       position: RelativeRect.fromRect(
//         Rect.fromLTWH(
//           buttonPosition.dx,
//           buttonPosition.dy + button.size.height,
//           button.size.width,
//           button.size.height,
//         ),
//         Offset.zero & overlay.size,
//       ),
//       items: [
//         PopupMenuItem<String>(
//           value: "logout",
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.logout,
//                 color: _dashPrimary,
//                 size: 20,
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 "Logout",
//                 style: textTheme.bodyMedium!.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         PopupMenuItem<String>(
//           value: "switch",
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.swap_horiz,
//                 color: _dashPrimary,
//                 size: 22,
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 "Switch",
//                 style: textTheme.bodyMedium!.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//
//     if (!mounted || selected == null) return;
//
//     await Future<void>.delayed(const Duration(milliseconds: 80));
//
//     if (!mounted) return;
//
//     if (selected == "logout") {
//       await _logout(switchCompany: false);
//     } else if (selected == "switch") {
//       await _logout(switchCompany: true);
//     }
//   }
//
//   Future<void> _logout({required bool switchCompany}) async {
//     _goCompanySelectAfterLogout = switchCompany;
//
//     if (switchCompany) {
//       try {
//         await getIt<LocalDataRepository>().clearCompanyFrmLocal();
//       } catch (e) {
//         if (!mounted) return;
//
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
//   String _removeTrailingSlashes(String value) {
//     return value.trim().replaceAll(RegExp(r'/+$'), '');
//   }
//
//   String _resolveDynamicBaseUrl() {
//     final loggedState = context.read<LoggedUserInfoCubit>().state;
//     final String savedCompanyBaseUrl =
//         loggedState.companyModel?.baseUrl.trim() ?? '';
//
//     try {
//       final String injectedBaseUrl = getService<AppConfig>().baseUrl.trim();
//
//       if (injectedBaseUrl.isNotEmpty) {
//         return _removeTrailingSlashes(injectedBaseUrl);
//       }
//     } catch (error) {
//       debugPrint('AppConfig base URL read failed: $error');
//     }
//
//     if (savedCompanyBaseUrl.isNotEmpty) {
//       return _removeTrailingSlashes(savedCompanyBaseUrl);
//     }
//
//     return '';
//   }
//
//   Uri _buildApiUri(
//       String path, {
//         Map<String, dynamic>? queryParameters,
//       }) {
//     final String safePath = path.startsWith('/') ? path : '/$path';
//     final Uri uri = Uri.parse('$_baseUrl$safePath');
//
//     if (queryParameters == null || queryParameters.isEmpty) {
//       return uri;
//     }
//
//     return uri.replace(
//       queryParameters: queryParameters.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//   }
//
//   bool _isValidBaseUrl(String value) {
//     final Uri? parsedUrl = Uri.tryParse(value);
//
//     return parsedUrl != null &&
//         parsedUrl.hasScheme &&
//         parsedUrl.hasAuthority &&
//         (parsedUrl.scheme == 'http' || parsedUrl.scheme == 'https');
//   }
//
//   Future<void> _loadDashboard() async {
//     if (mounted) {
//       setState(() {
//         _isDashboardLoading = true;
//         _dashboardError = null;
//       });
//     }
//
//     try {
//       if (_baseUrl.isEmpty) {
//         throw Exception('Selected company base URL not found');
//       }
//
//       if (!_isValidBaseUrl(_baseUrl)) {
//         throw Exception('Selected company base URL is invalid: $_baseUrl');
//       }
//
//       final Uri uri = _buildApiUri(
//         '/ords/rpro/batch/opmDashboardSM',
//         queryParameters: {
//           'userid': loggedUser.userId,
//         },
//       );
//
//       debugPrint('Dashboard API URL: $uri');
//
//       final http.Response response = await http
//           .post(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           'Dashboard API failed. Status: ${response.statusCode}, '
//               'Response: ${response.body}',
//         );
//       }
//
//       final dynamic decodedResponse = jsonDecode(response.body);
//
//       if (decodedResponse is! Map<String, dynamic>) {
//         throw const FormatException('Invalid dashboard API response');
//       }
//
//       final _DashboardApiResponse parsed =
//       _DashboardApiResponse.fromJson(decodedResponse);
//
//       if (!mounted) return;
//
//       setState(() {
//         _cards = parsed.toCards();
//         _isDashboardLoading = false;
//         _currentCarouselIndex = 0;
//       });
//     } catch (error, stackTrace) {
//       debugPrint('Dashboard load error: $error');
//       debugPrintStack(stackTrace: stackTrace);
//
//       if (!mounted) return;
//
//       setState(() {
//         _dashboardError = error.toString().replaceFirst('Exception: ', '');
//         _isDashboardLoading = false;
//         _cards = const [];
//         _currentCarouselIndex = 0;
//       });
//     }
//   }
//
//   Widget _buildDashboardSection() {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final double placeholderHeight = isLargeTablet
//         ? 235
//         : isTablet
//         ? 220
//         : 185;
//
//     if (_isDashboardLoading) {
//       return SizedBox(
//         height: placeholderHeight,
//         child: const Center(child: CircularProgressIndicator()),
//       );
//     }
//
//     if (_dashboardError != null) {
//       return SizedBox(
//         height: placeholderHeight,
//         child: Padding(
//           padding: EdgeInsets.all(isTablet ? 20 : 16),
//           child: Center(
//             child: Text(
//               _dashboardError!,
//               textAlign: TextAlign.center,
//               style: textTheme.bodyMedium?.copyWith(
//                 fontSize: isTablet ? 15 : null,
//               ),
//             ),
//           ),
//         ),
//       );
//     }
//
//     if (_cards.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     final screenHeight = MediaQuery.sizeOf(context).height;
//     final double carouselHeight = isLargeTablet
//         ? 235
//         : isTablet
//         ? 220
//         : (screenHeight * 0.22).clamp(165.0, 195.0).toDouble();
//
//     final double viewportFraction = isLargeTablet
//         ? 0.86
//         : isTablet
//         ? 0.92
//         : 1.0;
//
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         CarouselSlider.builder(
//           itemCount: _cards.length,
//           itemBuilder: (context, index, realIndex) {
//             final item = _cards[index];
//
//             return _DashboardStatCard(
//               data: item.data,
//               lable: item.label,
//               height: carouselHeight,
//               onTap: () {
//                 if (item.label == "Task Status") {
//                   context.pushNamed(OpmDashDetailsScreen.routeName);
//                 }
//               },
//             );
//           },
//           options: CarouselOptions(
//             height: carouselHeight,
//             viewportFraction: viewportFraction,
//             padEnds: isTablet,
//             enlargeCenterPage: isTablet && _cards.length > 1,
//             autoPlay: _cards.length > 1,
//             autoPlayInterval: const Duration(seconds: 4),
//             autoPlayAnimationDuration: const Duration(milliseconds: 700),
//             enableInfiniteScroll: _cards.length > 1,
//             scrollDirection: Axis.horizontal,
//             onPageChanged: (index, reason) {
//               setState(() {
//                 _currentCarouselIndex = index;
//               });
//             },
//           ),
//         ),
//         SizedBox(height: isTablet ? 12 : 8),
//         if (_cards.length > 1)
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: List.generate(
//               _cards.length,
//                   (index) {
//                 final isActive = index == _currentCarouselIndex;
//
//                 return AnimatedContainer(
//                   duration: const Duration(milliseconds: 250),
//                   margin: EdgeInsets.symmetric(horizontal: isTablet ? 5 : 4),
//                   height: isTablet ? 8 : 7,
//                   width: isActive
//                       ? (isTablet ? 26 : 20)
//                       : (isTablet ? 8 : 7),
//                   decoration: BoxDecoration(
//                     color: isActive
//                         ? _dashPrimary
//                         : _dashPrimary.withOpacity(0.25),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 );
//               },
//             ),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildModuleGrid(List<dynamic> menuItems) {
//     final bool isTablet = _isTablet(context);
//
//     if (menuItems.isEmpty) {
//       return ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: EdgeInsets.symmetric(
//           horizontal: isTablet ? 24 : 12,
//           vertical: isTablet ? 12 : 0,
//         ),
//         children: [
//           Container(
//             padding: EdgeInsets.all(isTablet ? 22 : 16),
//             decoration: BoxDecoration(
//               color: _dashModuleBg,
//               borderRadius: BorderRadius.circular(isTablet ? 18 : 14),
//               border: Border.all(
//                 color: _dashBorder,
//               ),
//             ),
//             child: Center(
//               child: Text(
//                 "No module found",
//                 style: textTheme.bodyMedium?.copyWith(
//                   fontSize: isTablet ? 15 : null,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       );
//     }
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final double width = constraints.maxWidth;
//
//         final int crossAxisCount = width >= 1200
//             ? 6
//             : width >= 950
//             ? 5
//             : width >= 650
//             ? 4
//             : 3;
//
//         final double horizontalPadding = width >= 950
//             ? 28
//             : width >= 650
//             ? 20
//             : 12;
//
//         final double spacing = width >= 650 ? 16 : 10;
//
//         final double childAspectRatio = width >= 950
//             ? 1.12
//             : width >= 650
//             ? 1.05
//             : 0.82;
//
//         return GridView.builder(
//           padding: EdgeInsets.fromLTRB(
//             horizontalPadding,
//             isTablet ? 14 : 8,
//             horizontalPadding,
//             isTablet ? 36 : 30,
//           ),
//           physics: const AlwaysScrollableScrollPhysics(),
//           itemCount: menuItems.length,
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: crossAxisCount,
//             crossAxisSpacing: spacing,
//             mainAxisSpacing: spacing,
//             childAspectRatio: childAspectRatio,
//           ),
//           itemBuilder: (context, index) {
//             final item = menuItems[index];
//             final moduleName = (item.moduleName ?? "").toString();
//
//             return _ModuleGridCard(
//               title: moduleName,
//               onTap: () {
//                 context.pushNamed(
//                   ModuleScreen.routeName,
//                   extra: moduleName,
//                 );
//               },
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildMainBody(List<dynamic> menuItems) {
//     final bool showDashboardArea =
//         _isDashboardLoading || _dashboardError != null || _cards.isNotEmpty;
//
//     return Column(
//       children: [
//         if (showDashboardArea) ...[
//           SizedBox(height: _isTablet(context) ? 14 : 8),
//           _buildDashboardSection(),
//           SizedBox(height: _isTablet(context) ? 14 : 10),
//         ],
//         Expanded(
//           child: RefreshIndicator(
//             onRefresh: _loadDashboard,
//             child: _buildModuleGrid(menuItems),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final double headerPadding = isLargeTablet
//         ? 20
//         : isTablet
//         ? 16
//         : 8;
//
//     final double avatarSize = isLargeTablet
//         ? 100
//         : isTablet
//         ? 92
//         : 80;
//
//     final double nameFontSize = isLargeTablet
//         ? 19
//         : isTablet
//         ? 17
//         : 14;
//
//     final double detailFontSize = isLargeTablet
//         ? 15
//         : isTablet
//         ? 14
//         : 14;
//
//     return Scaffold(
//       backgroundColor: _dashBg,
//       body: Column(
//         children: [
//           Container(
//             decoration: const BoxDecoration(
//               gradient: _dashMainGradient,
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(20),
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//             padding: EdgeInsets.all(headerPadding),
//             child: Column(
//               children: [
//                 SizedBox(height: MediaQuery.of(context).viewPadding.top),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     GestureDetector(
//                       onTap: () {
//                         context.pushNamed(UserProfileScreen.routeName);
//                       },
//                       child: Container(
//                         height: avatarSize,
//                         width: avatarSize,
//                         padding: EdgeInsets.all(isTablet ? 6 : 5),
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: appTheme.white,
//                             width: isTablet ? 2.5 : 2,
//                           ),
//                           image: DecorationImage(
//                             fit: BoxFit.cover,
//                             image: AssetImage(ImageConstant.malePlaceholder),
//                           ),
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: isTablet ? 18 : 10),
//                     Expanded(
//                       child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
//                         builder: (context, state) {
//                           return Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Flexible(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       state.userInfoModel?.userName ?? "",
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white,
//                                         fontSize: nameFontSize,
//                                         fontWeight: FontWeight.w800,
//                                       ),
//                                     ),
//                                     SizedBox(height: isTablet ? 5 : 2),
//                                     Text(
//                                       "ID: ${state.userInfoModel?.userId ?? ""}",
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white.withOpacity(0.95),
//                                         fontSize: detailFontSize,
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                     ),
//                                     SizedBox(height: isTablet ? 4 : 1),
//                                     Text(
//                                       "Company: ${state.companyModel?.comName ?? ""}",
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: textTheme.bodyMedium!.copyWith(
//                                         color: appTheme.white.withOpacity(0.95),
//                                         fontSize: detailFontSize,
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(width: isTablet ? 12 : 4),
//                               BlocConsumer<LoginBloc, LoginState>(
//                                 listener: (context, state) {
//                                   if (state is LoginInitial) {
//                                     if (!mounted) return;
//
//                                     final goCompany =
//                                         _goCompanySelectAfterLogout;
//                                     _goCompanySelectAfterLogout = false;
//
//                                     context.pushReplacementNamed(
//                                       goCompany
//                                           ? CompanySelectLoginScreen.routeName
//                                           : LoginScreen.routeName,
//                                     );
//                                   }
//                                 },
//                                 builder: (context, state) {
//                                   if (state is LoginLoading) {
//                                     return SizedBox(
//                                       height: isTablet ? 46 : 36,
//                                       width: isTablet ? 46 : 36,
//                                       child: Padding(
//                                         padding: EdgeInsets.all(
//                                           isTablet ? 9 : 7,
//                                         ),
//                                         child:
//                                         const CircularProgressIndicator(
//                                           strokeWidth: 2,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     );
//                                   }
//
//                                   return Builder(
//                                     builder: (buttonContext) {
//                                       return IconButton(
//                                         tooltip: "Options",
//                                         constraints: BoxConstraints(
//                                           minWidth: isTablet ? 52 : 44,
//                                           minHeight: isTablet ? 52 : 44,
//                                         ),
//                                         onPressed: () async {
//                                           await _showAccountOptionMenu(
//                                             buttonContext,
//                                           );
//                                         },
//                                         icon: Icon(
//                                           Icons.more_vert_rounded,
//                                           color: appTheme.white,
//                                           size: isLargeTablet
//                                               ? 38
//                                               : isTablet
//                                               ? 34
//                                               : 32,
//                                         ),
//                                       );
//                                     },
//                                   );
//                                 },
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: BlocBuilder<UserMenuBloc, UserMenuState>(
//               builder: (context, state) {
//                 final menuItems = state is UserMenuSuccess
//                     ? state.menuItems
//                     .where(
//                       (e) => (e.moduleName ?? "").trim().isNotEmpty,
//                 )
//                     .toList()
//                     : [];
//
//                 return _buildMainBody(menuItems);
//               },
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         height: isLargeTablet
//             ? 44
//             : isTablet
//             ? 40
//             : 30,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//             colors: [
//               _dashPrimaryDark,
//               _dashPrimary,
//             ],
//           ),
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(8),
//             topRight: Radius.circular(8),
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               "Version:",
//               style: textTheme.bodyMedium!.copyWith(
//                 color: appTheme.white,
//                 fontSize: isTablet ? 13.5 : null,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             SizedBox(width: isTablet ? 12 : 10),
//             BlocBuilder<AppInfoCubitCubit, String?>(
//               builder: (context, state) {
//                 if (state != null) {
//                   return Text(
//                     state,
//                     style: textTheme.bodyMedium!.copyWith(
//                       color: appTheme.white,
//                       fontSize: isTablet ? 13.5 : null,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   );
//                 }
//
//                 return const SizedBox.shrink();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _ModuleGridCard extends StatelessWidget {
//   const _ModuleGridCard({
//     required this.title,
//     required this.onTap,
//   });
//
//   final String title;
//   final VoidCallback onTap;
//
//   IconData _iconForTitle(String value) {
//     final text = value.toLowerCase().trim();
//
//     if (text == "opm" || text.contains("production")) {
//       return Icons.factory_outlined;
//     }
//
//     if (text.contains("task")) {
//       return Icons.task_alt_outlined;
//     }
//
//     if (text == "po" || text.contains("purchase")) {
//       return Icons.receipt_long_outlined;
//     }
//
//     if (text == "om" || text.contains("order")) {
//       return Icons.shopping_cart_checkout_outlined;
//     }
//
//     if (text.contains("system") || text.contains("admin")) {
//       return Icons.admin_panel_settings_outlined;
//     }
//
//     if (text.contains("project")) {
//       return Icons.account_tree_outlined;
//     }
//
//     if (text == "inv" || text.contains("inventory")) {
//       return Icons.inventory_2_outlined;
//     }
//
//     if (text.contains("energy")) {
//       return Icons.bolt_outlined;
//     }
//
//     return Icons.apps_outlined;
//   }
//
//   Color _iconBgColor(String value) {
//     final text = value.toLowerCase().trim();
//
//     if (text == "opm" || text.contains("production")) {
//       return const Color(0xFF2563EB);
//     }
//
//     if (text.contains("task")) {
//       return const Color(0xFF16A34A);
//     }
//
//     if (text == "po" || text.contains("purchase")) {
//       return const Color(0xFF7C3AED);
//     }
//
//     if (text == "om" || text.contains("order")) {
//       return const Color(0xFF0891B2);
//     }
//
//     if (text.contains("system") || text.contains("admin")) {
//       return const Color(0xFFDC2626);
//     }
//
//     if (text.contains("project")) {
//       return const Color(0xFFF97316);
//     }
//
//     if (text == "inv" || text.contains("inventory")) {
//       return const Color(0xFF0284C7);
//     }
//
//     if (text.contains("energy")) {
//       return const Color(0xFFF59E0B);
//     }
//
//     return _dashPrimary;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final iconData = _iconForTitle(title);
//     final iconColor = _iconBgColor(title);
//
//     final double radius = isLargeTablet
//         ? 22
//         : isTablet
//         ? 19
//         : 16;
//
//     final double iconContainerSize = isLargeTablet
//         ? 68
//         : isTablet
//         ? 60
//         : 46;
//
//     final double iconSize = isLargeTablet
//         ? 34
//         : isTablet
//         ? 30
//         : 24;
//
//     final double fontSize = isLargeTablet
//         ? 15.5
//         : isTablet
//         ? 14.5
//         : 12;
//
//     return Material(
//       color: Colors.transparent,
//       borderRadius: BorderRadius.circular(radius),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(radius),
//         onTap: onTap,
//         child: Container(
//           padding: EdgeInsets.symmetric(
//             horizontal: isTablet ? 12 : 6,
//             vertical: isTablet ? 14 : 8,
//           ),
//           decoration: BoxDecoration(
//             color: _dashModuleBg,
//             borderRadius: BorderRadius.circular(radius),
//             border: Border.all(
//               color: _dashBorder,
//               width: isTablet ? 1.4 : 1.2,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: _dashPrimary.withOpacity(0.09),
//                 blurRadius: isTablet ? 16 : 12,
//                 offset: Offset(0, isTablet ? 6 : 4),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 height: iconContainerSize,
//                 width: iconContainerSize,
//                 decoration: BoxDecoration(
//                   color: iconColor,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: iconColor.withOpacity(0.24),
//                       blurRadius: isTablet ? 10 : 7,
//                       offset: Offset(0, isTablet ? 4 : 3),
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   iconData,
//                   color: Colors.white,
//                   size: iconSize,
//                 ),
//               ),
//               SizedBox(height: isTablet ? 11 : 7),
//               Flexible(
//                 child: Text(
//                   title,
//                   maxLines: 2,
//                   textAlign: TextAlign.center,
//                   overflow: TextOverflow.ellipsis,
//                   style: textTheme.bodySmall!.copyWith(
//                     fontSize: fontSize,
//                     fontWeight: FontWeight.w800,
//                     color: _dashTextDark,
//                     height: isTablet ? 1.22 : 1.15,
//                     letterSpacing: isTablet ? 0.1 : 0,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _DashboardApiResponse {
//   final _TaskStatus? taskStatus;
//   final List<_DcStatus> dc1;
//   final List<_DcStatus> dc2;
//   final List<_DcStatus> dc3;
//   final List<_DcStatus> dc4;
//
//   const _DashboardApiResponse({
//     required this.taskStatus,
//     required this.dc1,
//     required this.dc2,
//     required this.dc3,
//     required this.dc4,
//   });
//
//   factory _DashboardApiResponse.fromJson(Map<String, dynamic> json) {
//     final jobList = (json['job_details_status'] as List? ?? [])
//         .map((e) => Map<String, dynamic>.from(e as Map))
//         .toList();
//
//     return _DashboardApiResponse(
//       taskStatus:
//       jobList.isNotEmpty ? _TaskStatus.fromJson(jobList.first) : null,
//       dc1: (json['DC1'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//       dc2: (json['DC2'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//       dc3: (json['DC3'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//       dc4: (json['DC4'] as List? ?? [])
//           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
//           .toList(),
//     );
//   }
//
//   List<_DashboardCardItem> toCards() {
//     final list = <_DashboardCardItem>[];
//
//     if (taskStatus != null) {
//       list.add(
//         _DashboardCardItem(
//           label: "Task Status",
//           data: taskStatus!.toTabMap(),
//         ),
//       );
//     }
//
//     void addDc(List<_DcStatus> source, String fallback) {
//       if (source.isEmpty) return;
//
//       final first = source.first;
//
//       list.add(
//         _DashboardCardItem(
//           label: first.title.trim().isNotEmpty ? first.title : fallback,
//           data: first.toTabMap(),
//         ),
//       );
//     }
//
//     addDc(dc1, "W1");
//     addDc(dc2, "W2");
//     addDc(dc3, "W3");
//     addDc(dc4, "W4");
//
//     return list;
//   }
// }
//
// class _TaskStatus {
//   final int totalTask;
//   final int completeTask;
//   final int pendingTask;
//   final double completePercent;
//   final double pendingPercent;
//
//   const _TaskStatus({
//     required this.totalTask,
//     required this.completeTask,
//     required this.pendingTask,
//     required this.completePercent,
//     required this.pendingPercent,
//   });
//
//   factory _TaskStatus.fromJson(Map<String, dynamic> json) {
//     return _TaskStatus(
//       totalTask: _toInt(json['Total_Task']),
//       completeTask: _toInt(json['Complate_Task']),
//       pendingTask: _toInt(json['Pending_Task']),
//       completePercent: _toDouble(json['Task_Com_p']),
//       pendingPercent: _toDouble(json['Task_Pending_P']),
//     );
//   }
//
//   Map<String, dynamic> toTabMap() {
//     return {
//       "Total Task": totalTask,
//       "Complete": completeTask,
//       "Pending": pendingTask,
//       "Complete %": completePercent,
//       "Pending %": pendingPercent,
//     };
//   }
// }
//
// class _DcStatus {
//   final String title;
//   final int totalPo;
//   final int totalItemCode;
//   final int totalQty;
//   final int totalCtnQty;
//
//   const _DcStatus({
//     required this.title,
//     required this.totalPo,
//     required this.totalItemCode,
//     required this.totalQty,
//     required this.totalCtnQty,
//   });
//
//   factory _DcStatus.fromJson(Map<String, dynamic> json) {
//     return _DcStatus(
//       title: json['title']?.toString() ?? '',
//       totalPo: _toInt(json['TOTAL_PO']),
//       totalItemCode: _toInt(json['TOTAL_ITEM_CODE']),
//       totalQty: _toInt(json['TOTAL_QTY']),
//       totalCtnQty: _toInt(json['TOTAL_CTN_QTY']),
//     );
//   }
//
//   Map<String, dynamic> toTabMap() {
//     return {
//       "PO": totalPo,
//       "Item Code": totalItemCode,
//       "Qty": totalQty,
//       "CTN Qty": totalCtnQty,
//     };
//   }
// }
//
// class _DashboardCardItem {
//   final String label;
//   final Map<String, dynamic> data;
//
//   const _DashboardCardItem({
//     required this.label,
//     required this.data,
//   });
// }
//
// class _DashboardStatCard extends StatelessWidget {
//   const _DashboardStatCard({
//     required this.data,
//     required this.lable,
//     this.onTap,
//     this.height = 240,
//   });
//
//   final Map<String, dynamic> data;
//   final String lable;
//   final VoidCallback? onTap;
//   final double height;
//
//   double _readDouble(dynamic v) {
//     if (v == null) return 0.0;
//     if (v is num) return v.toDouble();
//
//     return double.tryParse(v.toString().replaceAll('%', '').trim()) ?? 0.0;
//   }
//
//   bool _isPercentKey(String key) {
//     final k = key.trim().toLowerCase();
//
//     return k == 'complete %' || k == 'pending %';
//   }
//
//   String _formatValue(dynamic value) {
//     if (value == null) return "0";
//
//     if (value is int) return _comma(value);
//
//     if (value is double) {
//       if (value == value.roundToDouble()) return _comma(value.toInt());
//
//       return value.toStringAsFixed(2);
//     }
//
//     if (value is num) {
//       final d = value.toDouble();
//
//       if (d == d.roundToDouble()) return _comma(d.toInt());
//
//       return d.toStringAsFixed(2);
//     }
//
//     final parsed = num.tryParse(value.toString().replaceAll(',', ''));
//
//     if (parsed != null) {
//       if (parsed == parsed.roundToDouble()) return _comma(parsed.toInt());
//
//       return parsed.toStringAsFixed(2);
//     }
//
//     return value.toString();
//   }
//
//   String _comma(int value) {
//     final str = value.toString();
//     final chars = str.split('').reversed.toList();
//     final buffer = StringBuffer();
//
//     for (int i = 0; i < chars.length; i++) {
//       if (i > 0 && i % 3 == 0) buffer.write(',');
//       buffer.write(chars[i]);
//     }
//
//     return buffer.toString().split('').reversed.join();
//   }
//
//   Widget _valueRows(
//       BuildContext context,
//       List<MapEntry<String, dynamic>> visibleEntries,
//       ) {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final double fontSize = isLargeTablet
//         ? 15
//         : isTablet
//         ? 14
//         : 12;
//
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(
//         visibleEntries.length,
//             (index) {
//           final entry = visibleEntries[index];
//
//           return Padding(
//             padding: EdgeInsets.symmetric(vertical: isTablet ? 5 : 3),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     entry.key,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: textTheme.bodySmall!.copyWith(
//                       fontSize: fontSize,
//                       fontWeight: FontWeight.w700,
//                       color: _dashTextDark,
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: isTablet ? 14 : 8),
//                 Text(
//                   _formatValue(entry.value),
//                   style: textTheme.bodySmall!.copyWith(
//                     fontSize: fontSize,
//                     fontWeight: FontWeight.w800,
//                     color: _dashTextDark,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final complete = _readDouble(data['Complete %']);
//     final pending = _readDouble(data['Pending %']);
//     final showChart = lable == "Task Status" && (complete + pending) > 0;
//
//     final visibleEntries =
//     data.entries.where((e) => !_isPercentKey(e.key)).toList();
//
//     final double outerRadius = isTablet ? 18 : 12;
//     final double innerRadius = isTablet ? 15 : 10;
//
//     return SizedBox(
//       height: height,
//       width: double.infinity,
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 10),
//         child: Material(
//           borderRadius: BorderRadius.circular(outerRadius),
//           elevation: isTablet ? 6 : 10,
//           clipBehavior: Clip.antiAlias,
//           child: InkWell(
//             onTap: onTap,
//             borderRadius: BorderRadius.circular(outerRadius),
//             child: Container(
//               padding: EdgeInsets.all(isTablet ? 6 : 5),
//               decoration: BoxDecoration(
//                 color: _dashPrimary.withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(outerRadius),
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: _dashCardBg,
//                   borderRadius: BorderRadius.circular(innerRadius),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.symmetric(
//                         vertical: isTablet ? 11 : 7,
//                         horizontal: isTablet ? 16 : 8,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: _dashHeaderGradient,
//                         borderRadius: BorderRadius.only(
//                           topLeft: Radius.circular(innerRadius),
//                           topRight: Radius.circular(innerRadius),
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           lable,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: textTheme.bodyMedium!.copyWith(
//                             color: appTheme.white,
//                             fontSize: isLargeTablet
//                                 ? 18
//                                 : isTablet
//                                 ? 16.5
//                                 : null,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Expanded(
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: isTablet ? 18 : 10,
//                           vertical: isTablet ? 10 : 6,
//                         ),
//                         child: showChart
//                             ? Row(
//                           children: [
//                             Expanded(
//                               flex: 6,
//                               child:
//                               _valueRows(context, visibleEntries),
//                             ),
//                             SizedBox(width: isTablet ? 18 : 10),
//                             SizedBox(
//                               width: isLargeTablet
//                                   ? 165
//                                   : isTablet
//                                   ? 145
//                                   : 115,
//                               child: _MadeDuePieChart(
//                                 made: complete,
//                                 due: pending,
//                                 madeColor: Colors.green,
//                                 dueColor: Colors.amber,
//                               ),
//                             ),
//                           ],
//                         )
//                             : _valueRows(context, visibleEntries),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _MadeDuePieChart extends StatelessWidget {
//   const _MadeDuePieChart({
//     required this.made,
//     required this.due,
//     required this.madeColor,
//     required this.dueColor,
//   });
//
//   final double made;
//   final double due;
//   final Color madeColor;
//   final Color dueColor;
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final double chartSize = isLargeTablet
//         ? 78
//         : isTablet
//         ? 70
//         : 55;
//
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         SizedBox(
//           width: chartSize,
//           height: chartSize,
//           child: CustomPaint(
//             painter: _PiePainter(
//               made: made,
//               due: due,
//               madeColor: madeColor,
//               dueColor: dueColor,
//               centerFontSize: isLargeTablet
//                   ? 14
//                   : isTablet
//                   ? 13
//                   : 11,
//             ),
//             child: const SizedBox.expand(),
//           ),
//         ),
//         SizedBox(height: isTablet ? 9 : 6),
//         const _LegendRow(color: Colors.green, text: "Complete"),
//         SizedBox(height: isTablet ? 6 : 4),
//         const _LegendRow(color: Colors.amber, text: "Pending"),
//       ],
//     );
//   }
// }
//
// class _LegendRow extends StatelessWidget {
//   const _LegendRow({
//     required this.color,
//     required this.text,
//   });
//
//   final Color color;
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = _isTablet(context);
//
//     return Row(
//       children: [
//         Container(
//           width: isTablet ? 11 : 9,
//           height: isTablet ? 11 : 9,
//           decoration: BoxDecoration(
//             color: color,
//             shape: BoxShape.circle,
//           ),
//         ),
//         SizedBox(width: isTablet ? 9 : 7),
//         Expanded(
//           child: Text(
//             text,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: textTheme.bodySmall!.copyWith(
//               fontSize: isTablet ? 13.5 : 12,
//               fontWeight: FontWeight.w700,
//               color: _dashTextDark,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _PiePainter extends CustomPainter {
//   _PiePainter({
//     required this.made,
//     required this.due,
//     required this.madeColor,
//     required this.dueColor,
//     required this.centerFontSize,
//   });
//
//   final double made;
//   final double due;
//   final Color madeColor;
//   final Color dueColor;
//   final double centerFontSize;
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final total = made + due;
//
//     if (total <= 0) return;
//
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = math.min(size.width, size.height) / 2;
//     final strokeWidth = radius * 0.35;
//     final rect = Rect.fromCircle(
//       center: center,
//       radius: radius - strokeWidth / 2,
//     );
//
//     final madeSweep = (made / total) * math.pi * 2;
//     final dueSweep = (due / total) * math.pi * 2;
//
//     final paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth
//       ..strokeCap = StrokeCap.butt;
//
//     double start = -math.pi / 2;
//
//     paint.color = madeColor;
//     canvas.drawArc(rect, start, madeSweep, false, paint);
//
//     start += madeSweep;
//
//     paint.color = dueColor;
//     canvas.drawArc(rect, start, dueSweep, false, paint);
//
//     final tp = TextPainter(
//       text: TextSpan(
//         text: "${made.toStringAsFixed(0)}%",
//         style: textTheme.bodySmall?.copyWith(
//           fontWeight: FontWeight.w900,
//           fontSize: centerFontSize,
//           color: Colors.black87,
//         ),
//       ),
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     )..layout();
//
//     tp.paint(
//       canvas,
//       center - Offset(tp.width / 2, tp.height / 2),
//     );
//   }
//
//   @override
//   bool shouldRepaint(covariant _PiePainter oldDelegate) {
//     return oldDelegate.made != made ||
//         oldDelegate.due != due ||
//         oldDelegate.madeColor != madeColor ||
//         oldDelegate.dueColor != dueColor ||
//         oldDelegate.centerFontSize != centerFontSize;
//   }
// }
//
// int _toInt(dynamic value) {
//   if (value == null) return 0;
//   if (value is int) return value;
//   if (value is double) return value.toInt();
//   if (value is num) return value.toInt();
//
//   return int.tryParse(value.toString()) ?? 0;
// }
//
// double _toDouble(dynamic value) {
//   if (value == null) return 0.0;
//   if (value is double) return value;
//   if (value is int) return value.toDouble();
//   if (value is num) return value.toDouble();
//
//   return double.tryParse(value.toString()) ?? 0.0;
// }



import 'dart:convert';
import 'dart:math' as math;

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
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

const Color _dashPrimary = Color(0xFF1D4ED8);
const Color _dashSecondary = Color(0xFF0EA5E9);
const Color _dashPrimaryDark = Color(0xFF0F2F6B);
const Color _dashBg = Color(0xFFF6F8FC);
const Color _dashCardBg = Color(0xFFFFFFFF);
const Color _dashModuleBg = Color(0xFFF1F7FF);
const Color _dashBorder = Color(0xFFD6E6F8);
const Color _dashTextDark = Color(0xFF0F172A);

const String _aiAssistantRouteName = 'OPM-C-21-SCREEN';
const String _aiAssistantGifAsset =
    'assets/images/genie_hi_then_click.gif';

const LinearGradient _dashMainGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    _dashPrimary,
    _dashSecondary,
  ],
);

const LinearGradient _dashHeaderGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [
    _dashPrimary,
    _dashSecondary,
  ],
);

bool _isTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600;

bool _isLargeTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 900;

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
  late final String _baseUrl;

  bool _goCompanySelectAfterLogout = false;

  bool _isDashboardLoading = true;
  String? _dashboardError;
  List<_DashboardCardItem> _cards = const [];

  int _currentCarouselIndex = 0;

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    _baseUrl = _resolveDynamicBaseUrl();

    debugPrint('Dashboard dynamic base URL: $_baseUrl');

    context.read<UserMenuBloc>().add(
      UserMenuGet(userId: loggedUser.userId),
    );

    context.read<UserOrgBloc>().add(
      UserOrgGet(
        userId: loggedUser.userId,
        orgType: "prod",
      ),
    );

    _loadDashboard();
  }

  Future<void> _showAccountOptionMenu(BuildContext buttonContext) async {
    final RenderBox button = buttonContext.findRenderObject() as RenderBox;

    final RenderBox overlay =
    Overlay.of(buttonContext).context.findRenderObject() as RenderBox;

    final Offset buttonPosition = button.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );

    final String? selected = await showMenu<String>(
      context: buttonContext,
      color: appTheme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      position: RelativeRect.fromRect(
        Rect.fromLTWH(
          buttonPosition.dx,
          buttonPosition.dy + button.size.height,
          button.size.width,
          button.size.height,
        ),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem<String>(
          value: "logout",
          child: Row(
            children: [
              const Icon(
                Icons.logout,
                color: _dashPrimary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                "Logout",
                style: textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: "switch",
          child: Row(
            children: [
              const Icon(
                Icons.swap_horiz,
                color: _dashPrimary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                "Switch",
                style: textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (!mounted || selected == null) return;

    await Future<void>.delayed(const Duration(milliseconds: 80));

    if (!mounted) return;

    if (selected == "logout") {
      await _logout(switchCompany: false);
    } else if (selected == "switch") {
      await _logout(switchCompany: true);
    }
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

  String _removeTrailingSlashes(String value) {
    return value.trim().replaceAll(RegExp(r'/+$'), '');
  }

  String _resolveDynamicBaseUrl() {
    final loggedState = context.read<LoggedUserInfoCubit>().state;
    final String savedCompanyBaseUrl =
        loggedState.companyModel?.baseUrl.trim() ?? '';

    try {
      final String injectedBaseUrl = getService<AppConfig>().baseUrl.trim();

      if (injectedBaseUrl.isNotEmpty) {
        return _removeTrailingSlashes(injectedBaseUrl);
      }
    } catch (error) {
      debugPrint('AppConfig base URL read failed: $error');
    }

    if (savedCompanyBaseUrl.isNotEmpty) {
      return _removeTrailingSlashes(savedCompanyBaseUrl);
    }

    return '';
  }

  Uri _buildApiUri(
      String path, {
        Map<String, dynamic>? queryParameters,
      }) {
    final String safePath = path.startsWith('/') ? path : '/$path';
    final Uri uri = Uri.parse('$_baseUrl$safePath');

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: queryParameters.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  bool _isValidBaseUrl(String value) {
    final Uri? parsedUrl = Uri.tryParse(value);

    return parsedUrl != null &&
        parsedUrl.hasScheme &&
        parsedUrl.hasAuthority &&
        (parsedUrl.scheme == 'http' || parsedUrl.scheme == 'https');
  }

  Future<void> _loadDashboard() async {
    if (mounted) {
      setState(() {
        _isDashboardLoading = true;
        _dashboardError = null;
      });
    }

    try {
      if (_baseUrl.isEmpty) {
        throw Exception('Selected company base URL not found');
      }

      if (!_isValidBaseUrl(_baseUrl)) {
        throw Exception('Selected company base URL is invalid: $_baseUrl');
      }

      final Uri uri = _buildApiUri(
        '/ords/rpro/batch/opmDashboardSM',
        queryParameters: {
          'userid': loggedUser.userId,
        },
      );

      debugPrint('Dashboard API URL: $uri');

      final http.Response response = await http
          .post(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception(
          'Dashboard API failed. Status: ${response.statusCode}, '
              'Response: ${response.body}',
        );
      }

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw const FormatException('Invalid dashboard API response');
      }

      final _DashboardApiResponse parsed =
      _DashboardApiResponse.fromJson(decodedResponse);

      if (!mounted) return;

      setState(() {
        _cards = parsed.toCards();
        _isDashboardLoading = false;
        _currentCarouselIndex = 0;
      });
    } catch (error, stackTrace) {
      debugPrint('Dashboard load error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _dashboardError = error.toString().replaceFirst('Exception: ', '');
        _isDashboardLoading = false;
        _cards = const [];
        _currentCarouselIndex = 0;
      });
    }
  }

  Widget _buildDashboardSection() {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    final double placeholderHeight = isLargeTablet
        ? 235
        : isTablet
        ? 220
        : 185;

    if (_isDashboardLoading) {
      return SizedBox(
        height: placeholderHeight,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_dashboardError != null) {
      return SizedBox(
        height: placeholderHeight,
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 20 : 16),
          child: Center(
            child: Text(
              _dashboardError!,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: isTablet ? 15 : null,
              ),
            ),
          ),
        ),
      );
    }

    if (_cards.isEmpty) {
      return const SizedBox.shrink();
    }

    final screenHeight = MediaQuery.sizeOf(context).height;
    final double carouselHeight = isLargeTablet
        ? 235
        : isTablet
        ? 220
        : (screenHeight * 0.22).clamp(165.0, 195.0).toDouble();

    final double viewportFraction = isLargeTablet
        ? 0.86
        : isTablet
        ? 0.92
        : 1.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarouselSlider.builder(
          itemCount: _cards.length,
          itemBuilder: (context, index, realIndex) {
            final item = _cards[index];

            return _DashboardStatCard(
              data: item.data,
              lable: item.label,
              height: carouselHeight,
              onTap: () {
                if (item.label == "Task Status") {
                  context.pushNamed(OpmDashDetailsScreen.routeName);
                }
              },
            );
          },
          options: CarouselOptions(
            height: carouselHeight,
            viewportFraction: viewportFraction,
            padEnds: isTablet,
            enlargeCenterPage: isTablet && _cards.length > 1,
            autoPlay: _cards.length > 1,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 700),
            enableInfiniteScroll: _cards.length > 1,
            scrollDirection: Axis.horizontal,
            onPageChanged: (index, reason) {
              setState(() {
                _currentCarouselIndex = index;
              });
            },
          ),
        ),
        SizedBox(height: isTablet ? 12 : 8),
        if (_cards.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _cards.length,
                  (index) {
                final isActive = index == _currentCarouselIndex;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: isTablet ? 5 : 4),
                  height: isTablet ? 8 : 7,
                  width: isActive
                      ? (isTablet ? 26 : 20)
                      : (isTablet ? 8 : 7),
                  decoration: BoxDecoration(
                    color: isActive
                        ? _dashPrimary
                        : _dashPrimary.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }


  List<_QuickLinkItem> _getQuickLinks() {
    return const [
      _QuickLinkItem(
        title: 'New Production',
        routeName: 'OPM-C-28-SCREEN',
        icon: Icons.factory_outlined,
        color: Color(0xFF2563EB),
      ),
      _QuickLinkItem(
        title: 'Firm Plan',
        routeName: 'OPM-C-40-SCREEN',
        icon: Icons.precision_manufacturing_outlined,
        color: Color(0xFF0EA5E9),
      ),
      _QuickLinkItem(
        title: 'Convert FPO To Batch',
        routeName: 'OPM-C-42-SCREEN',
        icon: Icons.settings_suggest_outlined,
        color: Color(0xFF0891B2),
      ),
      _QuickLinkItem(
        title: 'GRN Receive(Multiple)',
        routeName: 'PO-C-8-SCREEN',
        icon: Icons.receipt_long_outlined,
        color: Color(0xFF7C3AED),
      ),
      _QuickLinkItem(
        title: 'GRN Accept(Multiple)',
        routeName: 'PO-C-9-SCREEN',
        icon: Icons.shopping_bag_outlined,
        color: Color(0xFF9333EA),
      ),
      // _QuickLinkItem(
      //   title: 'PO C-2',
      //   routeName: 'PO-C-2-SCREEN',
      //   icon: Icons.description_outlined,
      //   color: Color(0xFF16A34A),
      // ),
      _QuickLinkItem(
        title: 'GRN Delivery(Multiple)',
        routeName: 'PO-C-10-SCREEN',
        icon: Icons.inventory_2_outlined,
        color: Color(0xFFF97316),
      ),
      _QuickLinkItem(
        title: 'GRN Delivery Multiple(No Lot)',
        routeName: 'PO-C-11-SCREEN',
        icon: Icons.local_shipping_outlined,
        color: Color(0xFFDC2626),
      ),
    ];
  }


  Widget _buildQuickLinks() {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);
    final List<_QuickLinkItem> quickLinks = _getQuickLinks();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isLargeTablet
            ? 28
            : isTablet
            ? 20
            : 12,
        isTablet ? 18 : 14,
        isLargeTablet
            ? 28
            : isTablet
            ? 20
            : 12,
        isTablet ? 28 : 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: isTablet ? 34 : 30,
                width: isTablet ? 34 : 30,
                decoration: BoxDecoration(
                  color: _dashPrimary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.bolt_rounded,
                  color: _dashPrimary,
                  size: isTablet ? 21 : 18,
                ),
              ),
              SizedBox(width: isTablet ? 10 : 8),
              Text(
                'Quick Links',
                style: textTheme.titleMedium?.copyWith(
                  color: _dashTextDark,
                  fontSize: isLargeTablet
                      ? 18
                      : isTablet
                      ? 16
                      : 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 14 : 10),

          // Vertical quick-link list
          ...List.generate(
            quickLinks.length,
                (index) {
              final _QuickLinkItem item = quickLinks[index];

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == quickLinks.length - 1
                      ? 0
                      : (isTablet ? 10 : 8),
                ),
                child: _QuickLinkCard(
                  title: item.title,
                  icon: item.icon,
                  color: item.color,
                  onTap: () {
                    context.pushNamed(
                      item.routeName,
                      extra: item.title,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAllModulesTitle() {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isLargeTablet
            ? 28
            : isTablet
            ? 20
            : 12,
        0,
        isLargeTablet
            ? 28
            : isTablet
            ? 20
            : 12,
        0,
      ),
      child: Row(
        children: [
          Icon(
            Icons.grid_view_rounded,
            color: _dashPrimary,
            size: isTablet ? 21 : 18,
          ),
          SizedBox(width: isTablet ? 9 : 7),
          Text(
            'All Modules',
            style: textTheme.titleMedium?.copyWith(
              color: _dashTextDark,
              fontSize: isLargeTablet
                  ? 18
                  : isTablet
                  ? 16
                  : 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildModuleGrid(List<dynamic> menuItems) {
    final bool isTablet = _isTablet(context);

    if (menuItems.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 24 : 12,
          vertical: isTablet ? 12 : 8,
        ),
        child: Container(
          padding: EdgeInsets.all(isTablet ? 22 : 16),
          decoration: BoxDecoration(
            color: _dashModuleBg,
            borderRadius: BorderRadius.circular(isTablet ? 18 : 14),
            border: Border.all(
              color: _dashBorder,
            ),
          ),
          child: Center(
            child: Text(
              "No module found",
              style: textTheme.bodyMedium?.copyWith(
                fontSize: isTablet ? 15 : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        final int crossAxisCount = width >= 1200
            ? 6
            : width >= 950
            ? 5
            : width >= 650
            ? 4
            : 3;

        final double horizontalPadding = width >= 950
            ? 28
            : width >= 650
            ? 20
            : 12;

        final double spacing = width >= 650 ? 16 : 10;

        final double childAspectRatio = width >= 950
            ? 1.12
            : width >= 650
            ? 1.05
            : 0.82;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            isTablet ? 14 : 8,
            horizontalPadding,
            isTablet ? 18 : 14,
          ),
          itemCount: menuItems.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final item = menuItems[index];
            final moduleName = (item.moduleName ?? "").toString();

            return _ModuleGridCard(
              title: moduleName,
              onTap: () {
                context.pushNamed(
                  ModuleScreen.routeName,
                  extra: moduleName,
                );
              },
            );
          },
        );
      },
    );
  }


  Widget _buildMainBody(List<dynamic> menuItems) {
    final bool showDashboardArea =
        _isDashboardLoading || _dashboardError != null || _cards.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          if (showDashboardArea) ...[
            SizedBox(height: _isTablet(context) ? 14 : 8),
            _buildDashboardSection(),
            SizedBox(height: _isTablet(context) ? 14 : 10),
          ],

          // All Modules first
          _buildAllModulesTitle(),
          SizedBox(height: _isTablet(context) ? 6 : 2),
          _buildModuleGrid(menuItems),

          // Quick Links below All Modules
          _buildQuickLinks(),
        ],
      ),
    );
  }


  Widget _buildAiFloatingButton() {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    final double size = isLargeTablet
        ? 150
        : isTablet
        ? 140
        : 130;

    // Move the Genie a little higher than the default FAB position.
    final double moveUp = isLargeTablet
        ? 30
        : isTablet
        ? 26
        : 22;

    return Transform.translate(
      offset: Offset(0, -moveUp),
      child: Semantics(
        button: true,
        label: 'Open AI Assistant',
        child: Tooltip(
          message: 'AI Assistant',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              context.pushNamed(
                _aiAssistantRouteName,
                extra: 'AI Assistant',
              );
            },
            child: SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                _aiAssistantGifAsset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('AI assistant GIF load failed: $error');

                  return Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.smart_toy_outlined,
                      color: _dashPrimary,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    final double headerPadding = isLargeTablet
        ? 20
        : isTablet
        ? 16
        : 8;

    final double avatarSize = isLargeTablet
        ? 100
        : isTablet
        ? 92
        : 80;

    final double nameFontSize = isLargeTablet
        ? 19
        : isTablet
        ? 17
        : 14;

    final double detailFontSize = isLargeTablet
        ? 15
        : isTablet
        ? 14
        : 14;

    return Scaffold(
      backgroundColor: _dashBg,
      floatingActionButton: _buildAiFloatingButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: _dashMainGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            padding: EdgeInsets.all(headerPadding),
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).viewPadding.top),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        context.pushNamed(UserProfileScreen.routeName);
                      },
                      child: Container(
                        height: avatarSize,
                        width: avatarSize,
                        padding: EdgeInsets.all(isTablet ? 6 : 5),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: appTheme.white,
                            width: isTablet ? 2.5 : 2,
                          ),
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image: AssetImage(ImageConstant.malePlaceholder),
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    SizedBox(width: isTablet ? 18 : 10),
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: appTheme.white,
                                        fontSize: nameFontSize,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: isTablet ? 5 : 2),
                                    Text(
                                      "ID: ${state.userInfoModel?.userId ?? ""}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: appTheme.white.withOpacity(0.95),
                                        fontSize: detailFontSize,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: isTablet ? 4 : 1),
                                    Text(
                                      "Company: ${state.companyModel?.comName ?? ""}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: appTheme.white.withOpacity(0.95),
                                        fontSize: detailFontSize,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: isTablet ? 12 : 4),
                              BlocConsumer<LoginBloc, LoginState>(
                                listener: (context, state) {
                                  if (state is LoginInitial) {
                                    if (!mounted) return;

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
                                  if (state is LoginLoading) {
                                    return SizedBox(
                                      height: isTablet ? 46 : 36,
                                      width: isTablet ? 46 : 36,
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                          isTablet ? 9 : 7,
                                        ),
                                        child:
                                        const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                    );
                                  }

                                  return Builder(
                                    builder: (buttonContext) {
                                      return IconButton(
                                        tooltip: "Options",
                                        constraints: BoxConstraints(
                                          minWidth: isTablet ? 52 : 44,
                                          minHeight: isTablet ? 52 : 44,
                                        ),
                                        onPressed: () async {
                                          await _showAccountOptionMenu(
                                            buttonContext,
                                          );
                                        },
                                        icon: Icon(
                                          Icons.more_vert_rounded,
                                          color: appTheme.white,
                                          size: isLargeTablet
                                              ? 38
                                              : isTablet
                                              ? 34
                                              : 32,
                                        ),
                                      );
                                    },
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
          Expanded(
            child: BlocBuilder<UserMenuBloc, UserMenuState>(
              builder: (context, state) {
                final menuItems = state is UserMenuSuccess
                    ? state.menuItems
                    .where(
                      (e) => (e.moduleName ?? "").trim().isNotEmpty,
                )
                    .toList()
                    : [];

                return _buildMainBody(menuItems);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: isLargeTablet
            ? 44
            : isTablet
            ? 40
            : 30,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              _dashPrimaryDark,
              _dashPrimary,
            ],
          ),
          borderRadius: BorderRadius.only(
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
                fontSize: isTablet ? 13.5 : null,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: isTablet ? 12 : 10),
            BlocBuilder<AppInfoCubitCubit, String?>(
              builder: (context, state) {
                if (state != null) {
                  return Text(
                    state,
                    style: textTheme.bodyMedium!.copyWith(
                      color: appTheme.white,
                      fontSize: isTablet ? 13.5 : null,
                      fontWeight: FontWeight.w600,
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


class _QuickLinkItem {
  const _QuickLinkItem({
    required this.title,
    required this.routeName,
    required this.icon,
    required this.color,
  });

  final String title;
  final String routeName;
  final IconData icon;
  final Color color;
}



class _QuickLinkCard extends StatelessWidget {
  const _QuickLinkCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 14 : 12,
            vertical: isTablet ? 13 : 11,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withOpacity(0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: isLargeTablet
                        ? 14
                        : isTablet
                        ? 13
                        : 11.5,
                    fontWeight: FontWeight.w800,
                    color: _dashTextDark,
                    height: 1.15,
                  ),
                ),
              ),
              SizedBox(width: isTablet ? 10 : 8),
              Icon(
                Icons.chevron_right_rounded,
                size: isTablet ? 19 : 16,
                color: Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleGridCard extends StatelessWidget {
  const _ModuleGridCard({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  IconData _iconForTitle(String value) {
    final text = value.toLowerCase().trim();

    if (text == "opm" || text.contains("production")) {
      return Icons.factory_outlined;
    }

    if (text.contains("task")) {
      return Icons.task_alt_outlined;
    }

    if (text == "po" || text.contains("purchase")) {
      return Icons.receipt_long_outlined;
    }

    if (text == "om" || text.contains("order")) {
      return Icons.shopping_cart_checkout_outlined;
    }

    if (text.contains("system") || text.contains("admin")) {
      return Icons.admin_panel_settings_outlined;
    }

    if (text.contains("project")) {
      return Icons.account_tree_outlined;
    }

    if (text == "inv" || text.contains("inventory")) {
      return Icons.inventory_2_outlined;
    }

    if (text.contains("energy")) {
      return Icons.bolt_outlined;
    }

    return Icons.apps_outlined;
  }

  Color _iconBgColor(String value) {
    final text = value.toLowerCase().trim();

    if (text == "opm" || text.contains("production")) {
      return const Color(0xFF2563EB);
    }

    if (text.contains("task")) {
      return const Color(0xFF16A34A);
    }

    if (text == "po" || text.contains("purchase")) {
      return const Color(0xFF7C3AED);
    }

    if (text == "om" || text.contains("order")) {
      return const Color(0xFF0891B2);
    }

    if (text.contains("system") || text.contains("admin")) {
      return const Color(0xFFDC2626);
    }

    if (text.contains("project")) {
      return const Color(0xFFF97316);
    }

    if (text == "inv" || text.contains("inventory")) {
      return const Color(0xFF0284C7);
    }

    if (text.contains("energy")) {
      return const Color(0xFFF59E0B);
    }

    return _dashPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    final iconData = _iconForTitle(title);
    final iconColor = _iconBgColor(title);

    final double radius = isLargeTablet
        ? 22
        : isTablet
        ? 19
        : 16;

    final double iconContainerSize = isLargeTablet
        ? 68
        : isTablet
        ? 60
        : 46;

    final double iconSize = isLargeTablet
        ? 34
        : isTablet
        ? 30
        : 24;

    final double fontSize = isLargeTablet
        ? 15.5
        : isTablet
        ? 14.5
        : 12;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 12 : 6,
            vertical: isTablet ? 14 : 8,
          ),
          decoration: BoxDecoration(
            color: _dashModuleBg,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: _dashBorder,
              width: isTablet ? 1.4 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _dashPrimary.withOpacity(0.09),
                blurRadius: isTablet ? 16 : 12,
                offset: Offset(0, isTablet ? 6 : 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: iconContainerSize,
                width: iconContainerSize,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withOpacity(0.24),
                      blurRadius: isTablet ? 10 : 7,
                      offset: Offset(0, isTablet ? 4 : 3),
                    ),
                  ],
                ),
                child: Icon(
                  iconData,
                  color: Colors.white,
                  size: iconSize,
                ),
              ),
              SizedBox(height: isTablet ? 11 : 7),
              Flexible(
                child: Text(
                  title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall!.copyWith(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: _dashTextDark,
                    height: isTablet ? 1.22 : 1.15,
                    letterSpacing: isTablet ? 0.1 : 0,
                  ),
                ),
              ),
            ],
          ),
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

  Widget _valueRows(
      BuildContext context,
      List<MapEntry<String, dynamic>> visibleEntries,
      ) {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    final double fontSize = isLargeTablet
        ? 15
        : isTablet
        ? 14
        : 12;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        visibleEntries.length,
            (index) {
          final entry = visibleEntries[index];

          return Padding(
            padding: EdgeInsets.symmetric(vertical: isTablet ? 5 : 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall!.copyWith(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      color: _dashTextDark,
                    ),
                  ),
                ),
                SizedBox(width: isTablet ? 14 : 8),
                Text(
                  _formatValue(entry.value),
                  style: textTheme.bodySmall!.copyWith(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: _dashTextDark,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    final complete = _readDouble(data['Complete %']);
    final pending = _readDouble(data['Pending %']);
    final showChart = lable == "Task Status" && (complete + pending) > 0;

    final visibleEntries =
    data.entries.where((e) => !_isPercentKey(e.key)).toList();

    final double outerRadius = isTablet ? 18 : 12;
    final double innerRadius = isTablet ? 15 : 10;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 10),
        child: Material(
          borderRadius: BorderRadius.circular(outerRadius),
          elevation: isTablet ? 6 : 10,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(outerRadius),
            child: Container(
              padding: EdgeInsets.all(isTablet ? 6 : 5),
              decoration: BoxDecoration(
                color: _dashPrimary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(outerRadius),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: _dashCardBg,
                  borderRadius: BorderRadius.circular(innerRadius),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 11 : 7,
                        horizontal: isTablet ? 16 : 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: _dashHeaderGradient,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(innerRadius),
                          topRight: Radius.circular(innerRadius),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          lable,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium!.copyWith(
                            color: appTheme.white,
                            fontSize: isLargeTablet
                                ? 18
                                : isTablet
                                ? 16.5
                                : null,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 18 : 10,
                          vertical: isTablet ? 10 : 6,
                        ),
                        child: showChart
                            ? Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child:
                              _valueRows(context, visibleEntries),
                            ),
                            SizedBox(width: isTablet ? 18 : 10),
                            SizedBox(
                              width: isLargeTablet
                                  ? 165
                                  : isTablet
                                  ? 145
                                  : 115,
                              child: _MadeDuePieChart(
                                made: complete,
                                due: pending,
                                madeColor: Colors.green,
                                dueColor: Colors.amber,
                              ),
                            ),
                          ],
                        )
                            : _valueRows(context, visibleEntries),
                      ),
                    ),
                  ],
                ),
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
    final bool isTablet = _isTablet(context);
    final bool isLargeTablet = _isLargeTablet(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // On some tablets the dashboard card gives this widget around
        // 115px height. The old 70px chart + gaps + two legend rows could
        // overflow by 1-2px. Compact automatically when height is tight.
        final bool compact =
            constraints.hasBoundedHeight && constraints.maxHeight < 122;

        final double chartSize = isLargeTablet
            ? (compact ? 66 : 78)
            : isTablet
            ? (compact ? 60 : 70)
            : (compact ? 48 : 55);

        final double centerFontSize = isLargeTablet
            ? (compact ? 12.5 : 14)
            : isTablet
            ? (compact ? 11.5 : 13)
            : (compact ? 10 : 11);

        final double firstGap = compact
            ? 5
            : isTablet
            ? 9
            : 6;

        final double secondGap = compact
            ? 3
            : isTablet
            ? 6
            : 4;

        final double legendDotSize = compact
            ? (isTablet ? 9 : 8)
            : (isTablet ? 11 : 9);

        final double legendGap = compact
            ? (isTablet ? 7 : 6)
            : (isTablet ? 9 : 7);

        final double legendFontSize = compact
            ? (isTablet ? 12 : 11)
            : (isTablet ? 13.5 : 12);

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: chartSize,
              height: chartSize,
              child: CustomPaint(
                painter: _PiePainter(
                  made: made,
                  due: due,
                  madeColor: madeColor,
                  dueColor: dueColor,
                  centerFontSize: centerFontSize,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            SizedBox(height: firstGap),
            _LegendRow(
              color: madeColor,
              text: "Complete",
              dotSize: legendDotSize,
              gap: legendGap,
              fontSize: legendFontSize,
            ),
            SizedBox(height: secondGap),
            _LegendRow(
              color: dueColor,
              text: "Pending",
              dotSize: legendDotSize,
              gap: legendGap,
              fontSize: legendFontSize,
            ),
          ],
        );
      },
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.text,
    this.dotSize,
    this.gap,
    this.fontSize,
  });

  final Color color;
  final String text;
  final double? dotSize;
  final double? gap;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = _isTablet(context);

    final double resolvedDotSize = dotSize ?? (isTablet ? 11 : 9);
    final double resolvedGap = gap ?? (isTablet ? 9 : 7);
    final double resolvedFontSize = fontSize ?? (isTablet ? 13.5 : 12);

    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Container(
          width: resolvedDotSize,
          height: resolvedDotSize,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: resolvedGap),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall!.copyWith(
              fontSize: resolvedFontSize,
              fontWeight: FontWeight.w700,
              color: _dashTextDark,
              height: 1.05,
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
    required this.centerFontSize,
  });

  final double made;
  final double due;
  final Color madeColor;
  final Color dueColor;
  final double centerFontSize;

  @override
  void paint(Canvas canvas, Size size) {
    final total = made + due;

    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final strokeWidth = radius * 0.35;
    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );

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
          fontSize: centerFontSize,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) {
    return oldDelegate.made != made ||
        oldDelegate.due != due ||
        oldDelegate.madeColor != madeColor ||
        oldDelegate.dueColor != dueColor ||
        oldDelegate.centerFontSize != centerFontSize;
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
