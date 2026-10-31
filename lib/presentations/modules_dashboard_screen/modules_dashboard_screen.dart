// //
// // import 'dart:convert';
// // import 'dart:math' as math;
// //
// // import 'package:carousel_slider/carousel_slider.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:go_router/go_router.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// // import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// // import 'package:pran_rfl_erp/config/app_config.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// // import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
// // import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/login_screeen/login_screen.dart';
// // import 'package:pran_rfl_erp/presentations/module_screen/module_screen.dart';
// // import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/cubit/app_info_cubit_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/user_profile/user_profile_screen/user_profile_screen.dart';
// //
// // import '../company_switch/company_select_login_screen.dart';
// // import '../opm_dash_details_screen.dart/opm_dash_details_screen.dart';
// //
// // const Color _dashPrimary = Color(0xFF1D4ED8);
// // const Color _dashSecondary = Color(0xFF0EA5E9);
// // const Color _dashPrimaryDark = Color(0xFF0F2F6B);
// // const Color _dashBg = Color(0xFFF6F8FC);
// // const Color _dashCardBg = Color(0xFFFFFFFF);
// // const Color _dashModuleBg = Color(0xFFF1F7FF);
// // const Color _dashBorder = Color(0xFFD6E6F8);
// // const Color _dashTextDark = Color(0xFF0F172A);
// //
// // const String _aiAssistantRouteName = 'OPM-C-21-SCREEN';
// // const String _aiAssistantGifAsset =
// //     'assets/images/genie_hi_then_click.gif';
// //
// // bool _isTablet(BuildContext context) =>
// //     MediaQuery.sizeOf(context).shortestSide >= 600;
// //
// // bool _isLargeTablet(BuildContext context) =>
// //     MediaQuery.sizeOf(context).shortestSide >= 900;
// //
// // const LinearGradient _dashMainGradient = LinearGradient(
// //   begin: Alignment.topLeft,
// //   end: Alignment.bottomRight,
// //   colors: [
// //     _dashPrimary,
// //     _dashSecondary,
// //   ],
// // );
// //
// // const LinearGradient _dashHeaderGradient = LinearGradient(
// //   begin: Alignment.centerLeft,
// //   end: Alignment.centerRight,
// //   colors: [
// //     _dashPrimary,
// //     _dashSecondary,
// //   ],
// // );
// //
// // class ModulesDashboardScreen extends StatelessWidget {
// //   const ModulesDashboardScreen({super.key});
// //
// //   static const String routePath = "/dashboard-screen";
// //   static const String routeName = "dashboard-screen";
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MultiBlocProvider(
// //       providers: [
// //         BlocProvider(
// //           create: (context) => LoginBloc(getService()),
// //         ),
// //         BlocProvider(
// //           create: (context) => AppInfoCubitCubit()..getInfo(),
// //         ),
// //       ],
// //       child: const DashboardScreenBody(),
// //     );
// //   }
// // }
// //
// // class DashboardScreenBody extends StatefulWidget {
// //   const DashboardScreenBody({super.key});
// //
// //   @override
// //   State<DashboardScreenBody> createState() => _DashboardScreenBodyState();
// // }
// //
// // class _DashboardScreenBodyState extends State<DashboardScreenBody> {
// //   late UserInfoModel loggedUser;
// //   late final String _baseUrl;
// //
// //   bool _goCompanySelectAfterLogout = false;
// //
// //   bool _isDashboardLoading = true;
// //   String? _dashboardError;
// //   List<_DashboardCardItem> _cards = const [];
// //
// //   int _currentCarouselIndex = 0;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //     _baseUrl = _resolveDynamicBaseUrl();
// //
// //     debugPrint('Dashboard dynamic base URL: $_baseUrl');
// //
// //     context.read<UserMenuBloc>().add(
// //       UserMenuGet(userId: loggedUser.userId),
// //     );
// //
// //     context.read<UserOrgBloc>().add(
// //       UserOrgGet(
// //         userId: loggedUser.userId,
// //         orgType: "prod",
// //       ),
// //     );
// //
// //     _loadDashboard();
// //   }
// //
// //
// //   Future<void> _showAccountOptionMenu(
// //       BuildContext buttonContext,
// //       ) async {
// //     final RenderBox button =
// //     buttonContext.findRenderObject() as RenderBox;
// //
// //     final RenderBox overlay =
// //     Overlay.of(buttonContext)
// //         .context
// //         .findRenderObject() as RenderBox;
// //
// //     final Offset buttonPosition =
// //     button.localToGlobal(
// //       Offset.zero,
// //       ancestor: overlay,
// //     );
// //
// //     final String? selected =
// //     await showMenu<String>(
// //       context: buttonContext,
// //       color: appTheme.white,
// //       shape: RoundedRectangleBorder(
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       position: RelativeRect.fromRect(
// //         Rect.fromLTWH(
// //           buttonPosition.dx,
// //           buttonPosition.dy + button.size.height,
// //           button.size.width,
// //           button.size.height,
// //         ),
// //         Offset.zero & overlay.size,
// //       ),
// //       items: [
// //         PopupMenuItem<String>(
// //           value: "logout",
// //           child: Row(
// //             children: [
// //               const Icon(
// //                 Icons.logout,
// //                 color: _dashPrimary,
// //                 size: 20,
// //               ),
// //               const SizedBox(width: 10),
// //               Text(
// //                 "Logout",
// //                 style: textTheme.bodyMedium!.copyWith(
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //
// //         PopupMenuItem<String>(
// //           value: "notification",
// //           child: Row(
// //             children: [
// //               const Icon(
// //                 Icons.notifications,
// //                 color: _dashPrimary,
// //                 size: 22,
// //               ),
// //               const SizedBox(width: 10),
// //               Text(
// //                 "Notifications",
// //                 style: textTheme.bodyMedium!.copyWith(
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ],
// //     );
// //
// //     if (!mounted || selected == null) {
// //       return;
// //     }
// //
// //     await Future<void>.delayed(
// //       const Duration(milliseconds: 80),
// //     );
// //
// //     if (!mounted) return;
// //
// //     if (selected == "logout") {
// //       await _logout(
// //         switchCompany: false,
// //       );
// //     } else if (selected == "notification") {
// //       context.pushNamed(
// //         CompanySelectLoginScreen.routeName,
// //       );
// //     }
// //   }
// //
// //   // Future<void> _showAccountOptionMenu(BuildContext buttonContext) async {
// //   //   final RenderBox button = buttonContext.findRenderObject() as RenderBox;
// //   //
// //   //   final RenderBox overlay =
// //   //   Overlay.of(buttonContext).context.findRenderObject() as RenderBox;
// //   //
// //   //   final Offset buttonPosition = button.localToGlobal(
// //   //     Offset.zero,
// //   //     ancestor: overlay,
// //   //   );
// //   //
// //   //   final String? selected = await showMenu<String>(
// //   //     context: buttonContext,
// //   //     color: appTheme.white,
// //   //     shape: RoundedRectangleBorder(
// //   //       borderRadius: BorderRadius.circular(12),
// //   //     ),
// //   //     position: RelativeRect.fromRect(
// //   //       Rect.fromLTWH(
// //   //         buttonPosition.dx,
// //   //         buttonPosition.dy + button.size.height,
// //   //         button.size.width,
// //   //         button.size.height,
// //   //       ),
// //   //       Offset.zero & overlay.size,
// //   //     ),
// //   //     items: [
// //   //       PopupMenuItem<String>(
// //   //         value: "logout",
// //   //         child: Row(
// //   //           children: [
// //   //             const Icon(
// //   //               Icons.logout,
// //   //               color: _dashPrimary,
// //   //               size: 20,
// //   //             ),
// //   //             const SizedBox(width: 10),
// //   //             Text(
// //   //               "Logout",
// //   //               style: textTheme.bodyMedium!.copyWith(
// //   //                 fontWeight: FontWeight.bold,
// //   //               ),
// //   //             ),
// //   //           ],
// //   //         ),
// //   //       ),
// //   //       PopupMenuItem<String>(
// //   //         value: "Switch",
// //   //         child: Row(
// //   //           children: [
// //   //             const Icon(
// //   //               Icons.notifications,
// //   //               color: _dashPrimary,
// //   //               size: 22,
// //   //             ),
// //   //             const SizedBox(width: 10),
// //   //             Text(
// //   //               "Notifications",
// //   //               style: textTheme.bodyMedium!.copyWith(
// //   //                 fontWeight: FontWeight.bold,
// //   //               ),
// //   //             ),
// //   //           ],
// //   //         ),
// //   //       ),
// //   //     ],
// //   //   );
// //   //
// //   //   if (!mounted || selected == null) return;
// //   //
// //   //   await Future<void>.delayed(const Duration(milliseconds: 80));
// //   //
// //   //   if (!mounted) return;
// //   //
// //   //   if (selected == "logout") {
// //   //     await _logout(switchCompany: false);
// //   //   } else if (selected == "switch") {
// //   //     // await _logout(switchCompany: true);
// //   //     context.pushNamed(
// //   //        CompanySelectLoginScreen.routeName
// //   //     );
// //   //   }
// //   // }
// //
// //   Future<void> _logout({required bool switchCompany}) async {
// //     _goCompanySelectAfterLogout = switchCompany;
// //
// //     if (switchCompany) {
// //       try {
// //         await getIt<LocalDataRepository>().clearCompanyFrmLocal();
// //       } catch (e) {
// //         if (!mounted) return;
// //
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("Failed to clear company: $e")),
// //         );
// //       }
// //     }
// //
// //     if (!mounted) return;
// //     context.read<LoginBloc>().add(Logout());
// //   }
// //
// //   String _removeTrailingSlashes(String value) {
// //     return value.trim().replaceAll(RegExp(r'/+$'), '');
// //   }
// //
// //   String _resolveDynamicBaseUrl() {
// //     final loggedState = context.read<LoggedUserInfoCubit>().state;
// //     final String savedCompanyBaseUrl =
// //         loggedState.companyModel?.baseUrl.trim() ?? '';
// //
// //     try {
// //       final String injectedBaseUrl = getService<AppConfig>().baseUrl.trim();
// //
// //       if (injectedBaseUrl.isNotEmpty) {
// //         return _removeTrailingSlashes(injectedBaseUrl);
// //       }
// //     } catch (error) {
// //       debugPrint('AppConfig base URL read failed: $error');
// //     }
// //
// //     if (savedCompanyBaseUrl.isNotEmpty) {
// //       return _removeTrailingSlashes(savedCompanyBaseUrl);
// //     }
// //
// //     return '';
// //   }
// //
// //   Uri _buildApiUri(
// //       String path, {
// //         Map<String, dynamic>? queryParameters,
// //       }) {
// //     final String safePath = path.startsWith('/') ? path : '/$path';
// //     final Uri uri = Uri.parse('$_baseUrl$safePath');
// //
// //     if (queryParameters == null || queryParameters.isEmpty) {
// //       return uri;
// //     }
// //
// //     return uri.replace(
// //       queryParameters: queryParameters.map(
// //             (key, value) => MapEntry(key, value.toString()),
// //       ),
// //     );
// //   }
// //
// //   bool _isValidBaseUrl(String value) {
// //     final Uri? parsedUrl = Uri.tryParse(value);
// //
// //     return parsedUrl != null &&
// //         parsedUrl.hasScheme &&
// //         parsedUrl.hasAuthority &&
// //         (parsedUrl.scheme == 'http' || parsedUrl.scheme == 'https');
// //   }
// //
// //   Future<void> _loadDashboard() async {
// //     if (mounted) {
// //       setState(() {
// //         _isDashboardLoading = true;
// //         _dashboardError = null;
// //       });
// //     }
// //
// //     try {
// //       if (_baseUrl.isEmpty) {
// //         throw Exception('Selected company base URL not found');
// //       }
// //
// //       if (!_isValidBaseUrl(_baseUrl)) {
// //         throw Exception('Selected company base URL is invalid: $_baseUrl');
// //       }
// //
// //       final Uri uri = _buildApiUri(
// //         '/ords/rpro/batch/opmDashboardSM',
// //         queryParameters: {
// //           'userid': loggedUser.userId,
// //         },
// //       );
// //
// //       debugPrint('Dashboard API URL: $uri');
// //
// //       final http.Response response = await http
// //           .post(
// //         uri,
// //         headers: const {
// //           'Accept': 'application/json',
// //         },
// //       )
// //           .timeout(const Duration(seconds: 30));
// //
// //       if (response.statusCode != 200) {
// //         throw Exception(
// //           'Dashboard API failed. Status: ${response.statusCode}, '
// //               'Response: ${response.body}',
// //         );
// //       }
// //
// //       final dynamic decodedResponse = jsonDecode(response.body);
// //
// //       if (decodedResponse is! Map<String, dynamic>) {
// //         throw const FormatException('Invalid dashboard API response');
// //       }
// //
// //       final _DashboardApiResponse parsed =
// //       _DashboardApiResponse.fromJson(decodedResponse);
// //
// //       if (!mounted) return;
// //
// //       setState(() {
// //         _cards = parsed.toCards();
// //         _isDashboardLoading = false;
// //         _currentCarouselIndex = 0;
// //       });
// //     } catch (error, stackTrace) {
// //       debugPrint('Dashboard load error: $error');
// //       debugPrintStack(stackTrace: stackTrace);
// //
// //       if (!mounted) return;
// //
// //       setState(() {
// //         _dashboardError = error.toString().replaceFirst('Exception: ', '');
// //         _isDashboardLoading = false;
// //         _cards = const [];
// //         _currentCarouselIndex = 0;
// //       });
// //     }
// //   }
// //
// //   Widget _buildDashboardSection() {
// //     if (_isDashboardLoading) {
// //       return const SizedBox(
// //         height: 185,
// //         child: Center(child: CircularProgressIndicator()),
// //       );
// //     }
// //
// //     if (_dashboardError != null) {
// //       return SizedBox(
// //         height: 185,
// //         child: Padding(
// //           padding: const EdgeInsets.all(16),
// //           child: Center(
// //             child: Text(
// //               _dashboardError!,
// //               textAlign: TextAlign.center,
// //             ),
// //           ),
// //         ),
// //       );
// //     }
// //
// //     if (_cards.isEmpty) {
// //       return const SizedBox.shrink();
// //     }
// //
// //     final screenHeight = MediaQuery.of(context).size.height;
// //     final double carouselHeight =
// //     (screenHeight * 0.22).clamp(165.0, 195.0).toDouble();
// //
// //     return Column(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         CarouselSlider.builder(
// //           itemCount: _cards.length,
// //           itemBuilder: (context, index, realIndex) {
// //             final item = _cards[index];
// //
// //             return _DashboardStatCard(
// //               data: item.data,
// //               lable: item.label,
// //               height: carouselHeight,
// //               onTap: () {
// //                 if (item.label == "Task Status") {
// //                   context.pushNamed(OpmDashDetailsScreen.routeName);
// //                 }
// //               },
// //             );
// //           },
// //           options: CarouselOptions(
// //             height: carouselHeight,
// //             viewportFraction: 1.0,
// //             padEnds: false,
// //             enlargeCenterPage: false,
// //             autoPlay: _cards.length > 1,
// //             autoPlayInterval: const Duration(seconds: 4),
// //             autoPlayAnimationDuration: const Duration(milliseconds: 700),
// //             enableInfiniteScroll: _cards.length > 1,
// //             scrollDirection: Axis.horizontal,
// //             onPageChanged: (index, reason) {
// //               setState(() {
// //                 _currentCarouselIndex = index;
// //               });
// //             },
// //           ),
// //         ),
// //         const SizedBox(height: 8),
// //         if (_cards.length > 1)
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: List.generate(
// //               _cards.length,
// //                   (index) {
// //                 final isActive = index == _currentCarouselIndex;
// //
// //                 return AnimatedContainer(
// //                   duration: const Duration(milliseconds: 250),
// //                   margin: const EdgeInsets.symmetric(horizontal: 4),
// //                   height: 7,
// //                   width: isActive ? 20 : 7,
// //                   decoration: BoxDecoration(
// //                     color: isActive
// //                         ? _dashPrimary
// //                         : _dashPrimary.withOpacity(0.25),
// //                     borderRadius: BorderRadius.circular(20),
// //                   ),
// //                 );
// //               },
// //             ),
// //           ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildModuleGrid(List<dynamic> menuItems) {
// //     if (menuItems.isEmpty) {
// //       return ListView(
// //         physics: const AlwaysScrollableScrollPhysics(),
// //         padding: const EdgeInsets.symmetric(horizontal: 12),
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: _dashModuleBg,
// //               borderRadius: BorderRadius.circular(14),
// //               border: Border.all(
// //                 color: _dashBorder,
// //               ),
// //             ),
// //             child: Center(
// //               child: Text(
// //                 "No module found",
// //                 style: textTheme.bodyMedium,
// //               ),
// //             ),
// //           ),
// //         ],
// //       );
// //     }
// //
// //     return GridView.builder(
// //       padding: const EdgeInsets.fromLTRB(12, 8, 12, 30),
// //       physics: const AlwaysScrollableScrollPhysics(),
// //       itemCount: menuItems.length,
// //       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
// //         crossAxisCount: 3,
// //         crossAxisSpacing: 10,
// //         mainAxisSpacing: 10,
// //         childAspectRatio: 0.82,
// //       ),
// //       itemBuilder: (context, index) {
// //         final item = menuItems[index];
// //         final moduleName = (item.moduleName ?? "").toString();
// //
// //         return _ModuleGridCard(
// //           title: moduleName,
// //           onTap: () {
// //             context.pushNamed(
// //               ModuleScreen.routeName,
// //               extra: moduleName,
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }
// //
// //   Widget _buildMainBody(List<dynamic> menuItems) {
// //     final bool showDashboardArea =
// //         _isDashboardLoading || _dashboardError != null || _cards.isNotEmpty;
// //
// //     return Column(
// //       children: [
// //         if (showDashboardArea) ...[
// //           const SizedBox(height: 8),
// //           _buildDashboardSection(),
// //           const SizedBox(height: 10),
// //         ],
// //         Expanded(
// //           child: RefreshIndicator(
// //             onRefresh: _loadDashboard,
// //             child: _buildModuleGrid(menuItems),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildAiFloatingButton() {
// //     final bool isTablet = _isTablet(context);
// //     final bool isLargeTablet = _isLargeTablet(context);
// //
// //     final double size = isLargeTablet
// //         ? 150
// //         : isTablet
// //         ? 140
// //         : 130;
// //
// //     // Keep the Genie slightly above the bottom navigation bar.
// //     final double moveUp = isLargeTablet
// //         ? 30
// //         : isTablet
// //         ? 26
// //         : 22;
// //
// //     return Transform.translate(
// //       // Move the FAB 40 px lower than its previous position.
// //       offset: Offset(0, 50 - moveUp),
// //       child: Semantics(
// //         button: true,
// //         label: 'Open AI Assistant',
// //         child: Tooltip(
// //           message: 'AI Assistant',
// //           child: GestureDetector(
// //             behavior: HitTestBehavior.opaque,
// //             onTap: () {
// //               context.pushNamed(
// //                 _aiAssistantRouteName,
// //                 extra: 'AI Assistant',
// //               );
// //             },
// //             child: SizedBox(
// //               width: size,
// //               height: size,
// //               child: Image.asset(
// //                 _aiAssistantGifAsset,
// //                 fit: BoxFit.contain,
// //                 gaplessPlayback: true,
// //                 filterQuality: FilterQuality.high,
// //                 errorBuilder: (context, error, stackTrace) {
// //                   debugPrint('AI assistant GIF load failed: $error');
// //
// //                   return Container(
// //                     width: size,
// //                     height: size,
// //                     decoration: BoxDecoration(
// //                       color: Colors.white,
// //                       shape: BoxShape.circle,
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.12),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: const Icon(
// //                       Icons.smart_toy_outlined,
// //                       color: _dashPrimary,
// //                     ),
// //                   );
// //                 },
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: _dashBg,
// //       floatingActionButton: _buildAiFloatingButton(),
// //       floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
// //       body: Column(
// //         children: [
// //           Container(
// //             decoration: const BoxDecoration(
// //               gradient: _dashMainGradient,
// //               borderRadius: BorderRadius.only(
// //                 bottomLeft: Radius.circular(20),
// //                 bottomRight: Radius.circular(20),
// //               ),
// //             ),
// //             padding: const EdgeInsets.all(8),
// //             child: Column(
// //               children: [
// //                 SizedBox(height: MediaQuery.of(context).viewPadding.top),
// //                 Row(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     GestureDetector(
// //                       onTap: () {
// //                         context.pushNamed(UserProfileScreen.routeName);
// //                       },
// //                       child: Container(
// //                         height: 80,
// //                         width: 80,
// //                         padding: const EdgeInsets.all(5),
// //                         decoration: BoxDecoration(
// //                           border: Border.all(
// //                             color: appTheme.white,
// //                             width: 2,
// //                           ),
// //                           image: DecorationImage(
// //                             fit: BoxFit.fill,
// //                             image: AssetImage(ImageConstant.malePlaceholder),
// //                           ),
// //                           shape: BoxShape.circle,
// //                         ),
// //                       ),
// //                     ),
// //                     const SizedBox(width: 10),
// //                     Expanded(
// //                       child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
// //                         builder: (context, state) {
// //                           return Row(
// //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                             children: [
// //                               Flexible(
// //                                 child: Column(
// //                                   crossAxisAlignment: CrossAxisAlignment.start,
// //                                   children: [
// //                                     Text(
// //                                       state.userInfoModel?.userName ?? "",
// //                                       style: textTheme.bodyMedium!.copyWith(
// //                                         color: appTheme.white,
// //                                       ),
// //                                     ),
// //                                     Text(
// //                                       "ID: ${state.userInfoModel?.userId ?? ""}",
// //                                       style: textTheme.bodyMedium!.copyWith(
// //                                         color: appTheme.white,
// //                                       ),
// //                                     ),
// //                                     Text(
// //                                       "Company: ${state.companyModel?.comName ?? ""}",
// //                                       style: textTheme.bodyMedium!.copyWith(
// //                                         color: appTheme.white,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ),
// //                               BlocConsumer<LoginBloc, LoginState>(
// //                                 listener: (context, state) {
// //                                   if (state is LoginInitial) {
// //                                     if (!mounted) return;
// //
// //                                     final goCompany =
// //                                         _goCompanySelectAfterLogout;
// //                                     _goCompanySelectAfterLogout = false;
// //
// //                                     context.pushReplacementNamed(
// //                                       goCompany
// //                                           ? CompanySelectLoginScreen.routeName
// //                                           : LoginScreen.routeName,
// //                                     );
// //                                   }
// //                                 },
// //                                 builder: (context, state) {
// //                                   if (state is LoginLoading) {
// //                                     return const SizedBox(
// //                                       height: 36,
// //                                       width: 36,
// //                                       child: Padding(
// //                                         padding: EdgeInsets.all(7),
// //                                         child: CircularProgressIndicator(
// //                                           strokeWidth: 2,
// //                                           color: Colors.white,
// //                                         ),
// //                                       ),
// //                                     );
// //                                   }
// //
// //                                   return Builder(
// //                                     builder: (buttonContext) {
// //                                       return IconButton(
// //                                         tooltip: "Options",
// //                                         onPressed: () async {
// //                                           await _showAccountOptionMenu(
// //                                             buttonContext,
// //                                           );
// //                                         },
// //                                         icon: Icon(
// //                                           Icons.more_vert,
// //                                           color: appTheme.white,
// //                                           size: 32,
// //                                         ),
// //                                       );
// //                                     },
// //                                   );
// //                                 },
// //                               ),
// //                             ],
// //                           );
// //                         },
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Expanded(
// //             child: BlocBuilder<UserMenuBloc, UserMenuState>(
// //               builder: (context, state) {
// //                 final menuItems = state is UserMenuSuccess
// //                     ? state.menuItems
// //                     .where((e) => (e.moduleName ?? "").trim().isNotEmpty)
// //                     .toList()
// //                     : [];
// //
// //                 return _buildMainBody(menuItems);
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //       bottomNavigationBar: Container(
// //         height: 30,
// //         decoration: const BoxDecoration(
// //           gradient: LinearGradient(
// //             begin: Alignment.centerLeft,
// //             end: Alignment.centerRight,
// //             colors: [
// //               _dashPrimaryDark,
// //               _dashPrimary,
// //             ],
// //           ),
// //           borderRadius: BorderRadius.only(
// //             topLeft: Radius.circular(8),
// //             topRight: Radius.circular(8),
// //           ),
// //         ),
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Text(
// //               "Version:",
// //               style: textTheme.bodyMedium!.copyWith(
// //                 color: appTheme.white,
// //               ),
// //             ),
// //             const SizedBox(width: 10),
// //             BlocBuilder<AppInfoCubitCubit, String?>(
// //               builder: (context, state) {
// //                 if (state != null) {
// //                   return Text(
// //                     state,
// //                     style: textTheme.bodyMedium!.copyWith(
// //                       color: appTheme.white,
// //                     ),
// //                   );
// //                 }
// //
// //                 return const SizedBox.shrink();
// //               },
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class _ModuleGridCard extends StatelessWidget {
// //   const _ModuleGridCard({
// //     required this.title,
// //     required this.onTap,
// //   });
// //
// //   final String title;
// //   final VoidCallback onTap;
// //
// //   IconData _iconForTitle(String value) {
// //     final text = value.toLowerCase().trim();
// //
// //     if (text == "opm" || text.contains("production")) {
// //       return Icons.factory_outlined;
// //     }
// //
// //     if (text.contains("task")) {
// //       return Icons.task_alt_outlined;
// //     }
// //
// //     if (text == "po" || text.contains("purchase")) {
// //       return Icons.receipt_long_outlined;
// //     }
// //
// //     if (text == "om" || text.contains("order")) {
// //       return Icons.shopping_cart_checkout_outlined;
// //     }
// //
// //     if (text.contains("system") || text.contains("admin")) {
// //       return Icons.admin_panel_settings_outlined;
// //     }
// //
// //     if (text.contains("project")) {
// //       return Icons.account_tree_outlined;
// //     }
// //
// //     if (text == "inv" || text.contains("inventory")) {
// //       return Icons.inventory_2_outlined;
// //     }
// //
// //     if (text.contains("energy")) {
// //       return Icons.bolt_outlined;
// //     }
// //
// //     return Icons.apps_outlined;
// //   }
// //
// //   Color _iconBgColor(String value) {
// //     final text = value.toLowerCase().trim();
// //
// //     if (text == "opm" || text.contains("production")) {
// //       return const Color(0xFF2563EB);
// //     }
// //
// //     if (text.contains("task")) {
// //       return const Color(0xFF16A34A);
// //     }
// //
// //     if (text == "po" || text.contains("purchase")) {
// //       return const Color(0xFF7C3AED);
// //     }
// //
// //     if (text == "om" || text.contains("order")) {
// //       return const Color(0xFF0891B2);
// //     }
// //
// //     if (text.contains("system") || text.contains("admin")) {
// //       return const Color(0xFFDC2626);
// //     }
// //
// //     if (text.contains("project")) {
// //       return const Color(0xFFF97316);
// //     }
// //
// //     if (text == "inv" || text.contains("inventory")) {
// //       return const Color(0xFF0284C7);
// //     }
// //
// //     if (text.contains("energy")) {
// //       return const Color(0xFFF59E0B);
// //     }
// //
// //     return _dashPrimary;
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final iconData = _iconForTitle(title);
// //     final iconColor = _iconBgColor(title);
// //
// //     return Material(
// //       color: Colors.transparent,
// //       borderRadius: BorderRadius.circular(16),
// //       child: InkWell(
// //         borderRadius: BorderRadius.circular(16),
// //         onTap: onTap,
// //         child: Container(
// //           padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
// //           decoration: BoxDecoration(
// //             color: _dashModuleBg,
// //             borderRadius: BorderRadius.circular(16),
// //             border: Border.all(
// //               color: _dashBorder,
// //               width: 1.2,
// //             ),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: _dashPrimary.withOpacity(0.08),
// //                 blurRadius: 12,
// //                 offset: const Offset(0, 4),
// //               ),
// //             ],
// //           ),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               Container(
// //                 height: 46,
// //                 width: 46,
// //                 decoration: BoxDecoration(
// //                   color: iconColor,
// //                   shape: BoxShape.circle,
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: iconColor.withOpacity(0.22),
// //                       blurRadius: 7,
// //                       offset: const Offset(0, 3),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Icon(
// //                   iconData,
// //                   color: Colors.white,
// //                   size: 24,
// //                 ),
// //               ),
// //               const SizedBox(height: 7),
// //               Flexible(
// //                 child: Text(
// //                   title,
// //                   maxLines: 2,
// //                   textAlign: TextAlign.center,
// //                   overflow: TextOverflow.ellipsis,
// //                   style: textTheme.bodySmall!.copyWith(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.w800,
// //                     color: _dashTextDark,
// //                     height: 1.15,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class _DashboardApiResponse {
// //   final _TaskStatus? taskStatus;
// //   final List<_DcStatus> dc1;
// //   final List<_DcStatus> dc2;
// //   final List<_DcStatus> dc3;
// //   final List<_DcStatus> dc4;
// //
// //   const _DashboardApiResponse({
// //     required this.taskStatus,
// //     required this.dc1,
// //     required this.dc2,
// //     required this.dc3,
// //     required this.dc4,
// //   });
// //
// //   factory _DashboardApiResponse.fromJson(Map<String, dynamic> json) {
// //     final jobList = (json['job_details_status'] as List? ?? [])
// //         .map((e) => Map<String, dynamic>.from(e as Map))
// //         .toList();
// //
// //     return _DashboardApiResponse(
// //       taskStatus:
// //       jobList.isNotEmpty ? _TaskStatus.fromJson(jobList.first) : null,
// //       dc1: (json['DC1'] as List? ?? [])
// //           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
// //           .toList(),
// //       dc2: (json['DC2'] as List? ?? [])
// //           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
// //           .toList(),
// //       dc3: (json['DC3'] as List? ?? [])
// //           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
// //           .toList(),
// //       dc4: (json['DC4'] as List? ?? [])
// //           .map((e) => _DcStatus.fromJson(Map<String, dynamic>.from(e as Map)))
// //           .toList(),
// //     );
// //   }
// //
// //   List<_DashboardCardItem> toCards() {
// //     final list = <_DashboardCardItem>[];
// //
// //     if (taskStatus != null) {
// //       list.add(
// //         _DashboardCardItem(
// //           label: "Task Status",
// //           data: taskStatus!.toTabMap(),
// //         ),
// //       );
// //     }
// //
// //     void addDc(List<_DcStatus> source, String fallback) {
// //       if (source.isEmpty) return;
// //
// //       final first = source.first;
// //
// //       list.add(
// //         _DashboardCardItem(
// //           label: first.title.trim().isNotEmpty ? first.title : fallback,
// //           data: first.toTabMap(),
// //         ),
// //       );
// //     }
// //
// //     addDc(dc1, "W1");
// //     addDc(dc2, "W2");
// //     addDc(dc3, "W3");
// //     addDc(dc4, "W4");
// //
// //     return list;
// //   }
// // }
// //
// // class _TaskStatus {
// //   final int totalTask;
// //   final int completeTask;
// //   final int pendingTask;
// //   final double completePercent;
// //   final double pendingPercent;
// //
// //   const _TaskStatus({
// //     required this.totalTask,
// //     required this.completeTask,
// //     required this.pendingTask,
// //     required this.completePercent,
// //     required this.pendingPercent,
// //   });
// //
// //   factory _TaskStatus.fromJson(Map<String, dynamic> json) {
// //     return _TaskStatus(
// //       totalTask: _toInt(json['Total_Task']),
// //       completeTask: _toInt(json['Complate_Task']),
// //       pendingTask: _toInt(json['Pending_Task']),
// //       completePercent: _toDouble(json['Task_Com_p']),
// //       pendingPercent: _toDouble(json['Task_Pending_P']),
// //     );
// //   }
// //
// //   Map<String, dynamic> toTabMap() {
// //     return {
// //       "Total Task": totalTask,
// //       "Complete": completeTask,
// //       "Pending": pendingTask,
// //       "Complete %": completePercent,
// //       "Pending %": pendingPercent,
// //     };
// //   }
// // }
// //
// // class _DcStatus {
// //   final String title;
// //   final int totalPo;
// //   final int totalItemCode;
// //   final int totalQty;
// //   final int totalCtnQty;
// //
// //   const _DcStatus({
// //     required this.title,
// //     required this.totalPo,
// //     required this.totalItemCode,
// //     required this.totalQty,
// //     required this.totalCtnQty,
// //   });
// //
// //   factory _DcStatus.fromJson(Map<String, dynamic> json) {
// //     return _DcStatus(
// //       title: json['title']?.toString() ?? '',
// //       totalPo: _toInt(json['TOTAL_PO']),
// //       totalItemCode: _toInt(json['TOTAL_ITEM_CODE']),
// //       totalQty: _toInt(json['TOTAL_QTY']),
// //       totalCtnQty: _toInt(json['TOTAL_CTN_QTY']),
// //     );
// //   }
// //
// //   Map<String, dynamic> toTabMap() {
// //     return {
// //       "PO": totalPo,
// //       "Item Code": totalItemCode,
// //       "Qty": totalQty,
// //       "CTN Qty": totalCtnQty,
// //     };
// //   }
// // }
// //
// // class _DashboardCardItem {
// //   final String label;
// //   final Map<String, dynamic> data;
// //
// //   const _DashboardCardItem({
// //     required this.label,
// //     required this.data,
// //   });
// // }
// //
// // class _DashboardStatCard extends StatelessWidget {
// //   const _DashboardStatCard({
// //     required this.data,
// //     required this.lable,
// //     this.onTap,
// //     this.height = 240,
// //   });
// //
// //   final Map<String, dynamic> data;
// //   final String lable;
// //   final VoidCallback? onTap;
// //   final double height;
// //
// //   double _readDouble(dynamic v) {
// //     if (v == null) return 0.0;
// //     if (v is num) return v.toDouble();
// //
// //     return double.tryParse(v.toString().replaceAll('%', '').trim()) ?? 0.0;
// //   }
// //
// //   bool _isPercentKey(String key) {
// //     final k = key.trim().toLowerCase();
// //
// //     return k == 'complete %' || k == 'pending %';
// //   }
// //
// //   String _formatValue(dynamic value) {
// //     if (value == null) return "0";
// //
// //     if (value is int) return _comma(value);
// //
// //     if (value is double) {
// //       if (value == value.roundToDouble()) return _comma(value.toInt());
// //
// //       return value.toStringAsFixed(2);
// //     }
// //
// //     if (value is num) {
// //       final d = value.toDouble();
// //
// //       if (d == d.roundToDouble()) return _comma(d.toInt());
// //
// //       return d.toStringAsFixed(2);
// //     }
// //
// //     final parsed = num.tryParse(value.toString().replaceAll(',', ''));
// //
// //     if (parsed != null) {
// //       if (parsed == parsed.roundToDouble()) return _comma(parsed.toInt());
// //
// //       return parsed.toStringAsFixed(2);
// //     }
// //
// //     return value.toString();
// //   }
// //
// //   String _comma(int value) {
// //     final str = value.toString();
// //     final chars = str.split('').reversed.toList();
// //     final buffer = StringBuffer();
// //
// //     for (int i = 0; i < chars.length; i++) {
// //       if (i > 0 && i % 3 == 0) buffer.write(',');
// //       buffer.write(chars[i]);
// //     }
// //
// //     return buffer.toString().split('').reversed.join();
// //   }
// //
// //   Widget _valueRows(List<MapEntry<String, dynamic>> visibleEntries) {
// //     return Column(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: List.generate(
// //         visibleEntries.length,
// //             (index) {
// //           final entry = visibleEntries[index];
// //
// //           return Padding(
// //             padding: const EdgeInsets.symmetric(vertical: 3),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     entry.key,
// //                     maxLines: 1,
// //                     overflow: TextOverflow.ellipsis,
// //                     style: textTheme.bodySmall!.copyWith(
// //                       fontSize: 12,
// //                       fontWeight: FontWeight.bold,
// //                       color: _dashTextDark,
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 Text(
// //                   _formatValue(entry.value),
// //                   style: textTheme.bodySmall!.copyWith(
// //                     fontSize: 12,
// //                     fontWeight: FontWeight.bold,
// //                     color: _dashTextDark,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final complete = _readDouble(data['Complete %']);
// //     final pending = _readDouble(data['Pending %']);
// //     final showChart = lable == "Task Status" && (complete + pending) > 0;
// //
// //     final visibleEntries =
// //     data.entries.where((e) => !_isPercentKey(e.key)).toList();
// //
// //     return SizedBox(
// //       height: height,
// //       width: double.infinity,
// //       child: Padding(
// //         padding: const EdgeInsets.symmetric(horizontal: 10),
// //         child: Material(
// //           borderRadius: BorderRadius.circular(12),
// //           elevation: 10,
// //           clipBehavior: Clip.antiAlias,
// //           child: GestureDetector(
// //             onTap: onTap,
// //             child: Container(
// //               padding: const EdgeInsets.all(5),
// //               decoration: BoxDecoration(
// //                 color: _dashPrimary.withOpacity(0.14),
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //               child: Container(
// //                 decoration: BoxDecoration(
// //                   color: _dashCardBg,
// //                   borderRadius: BorderRadius.circular(10),
// //                 ),
// //                 child: Column(
// //                   children: [
// //                     Container(
// //                       width: double.infinity,
// //                       padding: const EdgeInsets.symmetric(vertical: 7),
// //                       decoration: const BoxDecoration(
// //                         gradient: _dashHeaderGradient,
// //                         borderRadius: BorderRadius.only(
// //                           topLeft: Radius.circular(10),
// //                           topRight: Radius.circular(10),
// //                         ),
// //                       ),
// //                       child: Center(
// //                         child: Text(
// //                           lable,
// //                           style: textTheme.bodyMedium!.copyWith(
// //                             color: appTheme.white,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     Expanded(
// //                       child: Padding(
// //                         padding: const EdgeInsets.symmetric(
// //                           horizontal: 10,
// //                           vertical: 6,
// //                         ),
// //                         child: showChart
// //                             ? Row(
// //                           children: [
// //                             Expanded(
// //                               flex: 6,
// //                               child: _valueRows(visibleEntries),
// //                             ),
// //                             const SizedBox(width: 10),
// //                             SizedBox(
// //                               width: 115,
// //                               child: _MadeDuePieChart(
// //                                 made: complete,
// //                                 due: pending,
// //                                 madeColor: Colors.green,
// //                                 dueColor: Colors.amber,
// //                               ),
// //                             ),
// //                           ],
// //                         )
// //                             : _valueRows(visibleEntries),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// //
// // class _MadeDuePieChart extends StatelessWidget {
// //   const _MadeDuePieChart({
// //     required this.made,
// //     required this.due,
// //     required this.madeColor,
// //     required this.dueColor,
// //   });
// //
// //   final double made;
// //   final double due;
// //   final Color madeColor;
// //   final Color dueColor;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: [
// //         SizedBox(
// //           width: 55,
// //           height: 55,
// //           child: CustomPaint(
// //             painter: _PiePainter(
// //               made: made,
// //               due: due,
// //               madeColor: madeColor,
// //               dueColor: dueColor,
// //             ),
// //             child: const SizedBox.expand(),
// //           ),
// //         ),
// //         const SizedBox(height: 6),
// //         const _LegendRow(color: Colors.green, text: "Complete"),
// //         const SizedBox(height: 4),
// //         const _LegendRow(color: Colors.amber, text: "Pending"),
// //       ],
// //     );
// //   }
// // }
// //
// // class _LegendRow extends StatelessWidget {
// //   const _LegendRow({
// //     required this.color,
// //     required this.text,
// //   });
// //
// //   final Color color;
// //   final String text;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Row(
// //       children: [
// //         Container(
// //           width: 9,
// //           height: 9,
// //           decoration: BoxDecoration(
// //             color: color,
// //             shape: BoxShape.circle,
// //           ),
// //         ),
// //         const SizedBox(width: 7),
// //         Expanded(
// //           child: Text(
// //             text,
// //             maxLines: 1,
// //             overflow: TextOverflow.ellipsis,
// //             style: textTheme.bodySmall!.copyWith(
// //               fontSize: 12,
// //               fontWeight: FontWeight.w700,
// //               color: _dashTextDark,
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }
// //
// // class _PiePainter extends CustomPainter {
// //   _PiePainter({
// //     required this.made,
// //     required this.due,
// //     required this.madeColor,
// //     required this.dueColor,
// //   });
// //
// //   final double made;
// //   final double due;
// //   final Color madeColor;
// //   final Color dueColor;
// //
// //   @override
// //   void paint(Canvas canvas, Size size) {
// //     final total = made + due;
// //
// //     if (total <= 0) return;
// //
// //     final center = Offset(size.width / 2, size.height / 2);
// //     final radius = math.min(size.width, size.height) / 2;
// //     final strokeWidth = radius * 0.35;
// //     final rect = Rect.fromCircle(
// //       center: center,
// //       radius: radius - strokeWidth / 2,
// //     );
// //
// //     final madeSweep = (made / total) * math.pi * 2;
// //     final dueSweep = (due / total) * math.pi * 2;
// //
// //     final paint = Paint()
// //       ..style = PaintingStyle.stroke
// //       ..strokeWidth = strokeWidth
// //       ..strokeCap = StrokeCap.butt;
// //
// //     double start = -math.pi / 2;
// //
// //     paint.color = madeColor;
// //     canvas.drawArc(rect, start, madeSweep, false, paint);
// //
// //     start += madeSweep;
// //
// //     paint.color = dueColor;
// //     canvas.drawArc(rect, start, dueSweep, false, paint);
// //
// //     final tp = TextPainter(
// //       text: TextSpan(
// //         text: "${made.toStringAsFixed(0)}%",
// //         style: textTheme.bodySmall?.copyWith(
// //           fontWeight: FontWeight.w900,
// //           fontSize: 11,
// //           color: Colors.black87,
// //         ),
// //       ),
// //       textAlign: TextAlign.center,
// //       textDirection: TextDirection.ltr,
// //     )..layout();
// //
// //     tp.paint(
// //       canvas,
// //       center - Offset(tp.width / 2, tp.height / 2),
// //     );
// //   }
// //
// //   @override
// //   bool shouldRepaint(covariant _PiePainter oldDelegate) {
// //     return oldDelegate.made != made ||
// //         oldDelegate.due != due ||
// //         oldDelegate.madeColor != madeColor ||
// //         oldDelegate.dueColor != dueColor;
// //   }
// // }
// //
// // int _toInt(dynamic value) {
// //   if (value == null) return 0;
// //   if (value is int) return value;
// //   if (value is double) return value.toInt();
// //   if (value is num) return value.toInt();
// //
// //   return int.tryParse(value.toString()) ?? 0;
// // }
// //
// // double _toDouble(dynamic value) {
// //   if (value == null) return 0.0;
// //   if (value is double) return value;
// //   if (value is int) return value.toDouble();
// //   if (value is num) return value.toDouble();
// //
// //   return double.tryParse(value.toString()) ?? 0.0;
// // }
//
//
//
//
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
// const String _aiAssistantRouteName = 'OPM-C-21-SCREEN';
// const String _aiAssistantGifAsset =
//     'assets/images/genie_hi_then_click.gif';
//
// bool _isTablet(BuildContext context) =>
//     MediaQuery.sizeOf(context).shortestSide >= 600;
//
// bool _isLargeTablet(BuildContext context) =>
//     MediaQuery.sizeOf(context).shortestSide >= 900;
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
//   String _baseUrl = '';
//   String _companySignature = '';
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
//     final LoggedUserState state =
//         context.read<LoggedUserInfoCubit>().state;
//
//     loggedUser = state.userInfoModel!;
//     _baseUrl = _resolveDynamicBaseUrl();
//     _companySignature = _buildCompanySignature(state);
//
//     debugPrint('Dashboard dynamic base URL: $_baseUrl');
//
//     _reloadCompanyDependentData();
//   }
//
//   String _buildCompanySignature(LoggedUserState state) {
//     final company = state.companyModel;
//
//     return '${company?.comName.trim().toLowerCase() ?? ''}|'
//         '${_removeTrailingSlashes(company?.baseUrl ?? '')}|'
//         '${state.userInfoModel?.userId ?? ''}';
//   }
//
//   Future<void> _handleGlobalUserOrCompanyChange(
//       LoggedUserState state,
//       ) async {
//     final String newSignature =
//     _buildCompanySignature(state);
//
//     if (newSignature == _companySignature) {
//       return;
//     }
//
//     _companySignature = newSignature;
//
//     final user = state.userInfoModel;
//     if (user != null) {
//       loggedUser = user;
//     }
//
//     final String newBaseUrl =
//     _resolveDynamicBaseUrl();
//
//     if (!mounted) return;
//
//     setState(() {
//       _baseUrl = newBaseUrl;
//       _cards = const [];
//       _dashboardError = null;
//       _isDashboardLoading = true;
//       _currentCarouselIndex = 0;
//     });
//
//     debugPrint(
//       'Dashboard company changed. New base URL: $_baseUrl',
//     );
//
//     await _reloadCompanyDependentData();
//   }
//
//   Future<void> _reloadCompanyDependentData() async {
//     if (!mounted) return;
//
//     context.read<UserMenuBloc>().add(
//       UserMenuGet(
//         userId: loggedUser.userId,
//       ),
//     );
//
//     context.read<UserOrgBloc>().add(
//       UserOrgGet(
//         userId: loggedUser.userId,
//         orgType: "prod",
//       ),
//     );
//
//     await _loadDashboard();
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
//     final loggedState =
//         context.read<LoggedUserInfoCubit>().state;
//
//     final String savedCompanyBaseUrl =
//         loggedState.companyModel?.baseUrl.trim() ?? '';
//
//     // Priority 1: global selected company.
//     // Company change হলে এটিই সবচেয়ে fresh source.
//     if (savedCompanyBaseUrl.isNotEmpty) {
//       return _removeTrailingSlashes(
//         savedCompanyBaseUrl,
//       );
//     }
//
//     // Priority 2: injected AppConfig fallback.
//     try {
//       final String injectedBaseUrl =
//       getService<AppConfig>().baseUrl.trim();
//
//       if (injectedBaseUrl.isNotEmpty) {
//         return _removeTrailingSlashes(
//           injectedBaseUrl,
//         );
//       }
//     } catch (error) {
//       debugPrint(
//         'AppConfig base URL read failed: $error',
//       );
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
//   Widget _buildAiFloatingButton() {
//     final bool isTablet = _isTablet(context);
//     final bool isLargeTablet = _isLargeTablet(context);
//
//     final double size = isLargeTablet
//         ? 150
//         : isTablet
//         ? 140
//         : 130;
//
//     // Keep the Genie slightly above the bottom navigation bar.
//     final double moveUp = isLargeTablet
//         ? 30
//         : isTablet
//         ? 26
//         : 22;
//
//     return Transform.translate(
//       // Move the FAB 40 px lower than its previous position.
//       offset: Offset(0, 50 - moveUp),
//       child: Semantics(
//         button: true,
//         label: 'Open AI Assistant',
//         child: Tooltip(
//           message: 'AI Assistant',
//           child: GestureDetector(
//             behavior: HitTestBehavior.opaque,
//             onTap: () {
//               context.pushNamed(
//                 _aiAssistantRouteName,
//                 extra: 'AI Assistant',
//               );
//             },
//             child: SizedBox(
//               width: size,
//               height: size,
//               child: Image.asset(
//                 _aiAssistantGifAsset,
//                 fit: BoxFit.contain,
//                 gaplessPlayback: true,
//                 filterQuality: FilterQuality.high,
//                 errorBuilder: (context, error, stackTrace) {
//                   debugPrint('AI assistant GIF load failed: $error');
//
//                   return Container(
//                     width: size,
//                     height: size,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.12),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: const Icon(
//                       Icons.smart_toy_outlined,
//                       color: _dashPrimary,
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<
//         LoggedUserInfoCubit,
//         LoggedUserState>(
//       listenWhen: (previous, current) {
//         return _buildCompanySignature(previous) !=
//             _buildCompanySignature(current);
//       },
//       listener: (context, state) {
//         _handleGlobalUserOrCompanyChange(state);
//       },
//       child: Scaffold(
//         backgroundColor: _dashBg,
//         floatingActionButton: _buildAiFloatingButton(),
//         floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//         body: Column(
//           children: [
//             Container(
//               decoration: const BoxDecoration(
//                 gradient: _dashMainGradient,
//                 borderRadius: BorderRadius.only(
//                   bottomLeft: Radius.circular(20),
//                   bottomRight: Radius.circular(20),
//                 ),
//               ),
//               padding: const EdgeInsets.all(8),
//               child: Column(
//                 children: [
//                   SizedBox(height: MediaQuery.of(context).viewPadding.top),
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
//                               image: AssetImage(ImageConstant.malePlaceholder),
//                             ),
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
//                           builder: (context, state) {
//                             return Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Flexible(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         state.userInfoModel?.userName ?? "",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Text(
//                                         "ID: ${state.userInfoModel?.userId ?? ""}",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                       Text(
//                                         "Company: ${state.companyModel?.comName ?? ""}",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.white,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 BlocConsumer<LoginBloc, LoginState>(
//                                   listener: (context, state) {
//                                     if (state is LoginInitial) {
//                                       if (!mounted) return;
//
//                                       final goCompany =
//                                           _goCompanySelectAfterLogout;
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
//                                     if (state is LoginLoading) {
//                                       return const SizedBox(
//                                         height: 36,
//                                         width: 36,
//                                         child: Padding(
//                                           padding: EdgeInsets.all(7),
//                                           child: CircularProgressIndicator(
//                                             strokeWidth: 2,
//                                             color: Colors.white,
//                                           ),
//                                         ),
//                                       );
//                                     }
//
//                                     return Builder(
//                                       builder: (buttonContext) {
//                                         return IconButton(
//                                           tooltip: "Options",
//                                           onPressed: () async {
//                                             await _showAccountOptionMenu(
//                                               buttonContext,
//                                             );
//                                           },
//                                           icon: Icon(
//                                             Icons.more_vert,
//                                             color: appTheme.white,
//                                             size: 32,
//                                           ),
//                                         );
//                                       },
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
//             Expanded(
//               child: BlocBuilder<UserMenuBloc, UserMenuState>(
//                 builder: (context, state) {
//                   final menuItems = state is UserMenuSuccess
//                       ? state.menuItems
//                       .where((e) => (e.moduleName ?? "").trim().isNotEmpty)
//                       .toList()
//                       : [];
//
//                   return _buildMainBody(menuItems);
//                 },
//               ),
//             ),
//           ],
//         ),
//         bottomNavigationBar: Container(
//           height: 30,
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//               colors: [
//                 _dashPrimaryDark,
//                 _dashPrimary,
//               ],
//             ),
//             borderRadius: BorderRadius.only(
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
//               const SizedBox(width: 10),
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
//
//                   return const SizedBox.shrink();
//                 },
//               ),
//             ],
//           ),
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

bool _isTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600;

bool _isLargeTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 900;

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
  String _baseUrl = '';
  String _companySignature = '';

  bool _goCompanySelectAfterLogout = false;

  bool _isDashboardLoading = true;
  String? _dashboardError;
  List<_DashboardCardItem> _cards = const [];

  int _currentCarouselIndex = 0;
  int _dashboardRequestId = 0;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();

    final LoggedUserState state =
        context.read<LoggedUserInfoCubit>().state;

    loggedUser = state.userInfoModel!;
    _baseUrl = _resolveDynamicBaseUrl();
    _companySignature = _buildCompanySignature(state);

    debugPrint('Dashboard dynamic base URL: $_baseUrl');

    // A delayed session read can temporarily leave companyModel empty.
    // Recover the selected company from local storage before loading API data.
    _initializeDashboardCompany();
  }

  Future<void> _initializeDashboardCompany() async {
    if (!mounted || _isLoggingOut) return;

    final initialState = context.read<LoggedUserInfoCubit>().state;
    final company = initialState.companyModel;
    if (company != null &&
        company.comName.trim().isNotEmpty &&
        company.baseUrl.trim().isNotEmpty) {
      await _reloadCompanyDependentData();
      return;
    }

    final initialUserId = initialState.userInfoModel?.userId.toString();
    try {
      final savedCompany =
      await getIt<LocalDataRepository>().getCompany();
      if (!mounted || _isLoggingOut) return;

      final latestState = context.read<LoggedUserInfoCubit>().state;
      if (latestState.userInfoModel?.userId.toString() != initialUserId) {
        return; // Another session has started while the DB read was in flight.
      }

      if (savedCompany != null &&
          savedCompany.comName.trim().isNotEmpty &&
          savedCompany.baseUrl.trim().isNotEmpty) {
        // The existing BlocListener reacts and reloads dashboard/carousel
        // with the recovered company base URL.
        context.read<LoggedUserInfoCubit>().setCompany(
          companyModel: savedCompany,
        );
        return;
      }
      debugPrint('Dashboard: no saved company found.');
    } catch (error) {
      debugPrint('Dashboard company restore failed: $error');
    }

    if (mounted && !_isLoggingOut) {
      // Show a meaningful missing-company error rather than stale API data.
      await _reloadCompanyDependentData();
    }
  }

  String _buildCompanySignature(LoggedUserState state) {
    final company = state.companyModel;

    return '${company?.comName.trim().toLowerCase() ?? ''}|'
        '${_removeTrailingSlashes(company?.baseUrl ?? '')}|'
        '${state.userInfoModel?.userId ?? ''}';
  }

  Future<void> _handleGlobalUserOrCompanyChange(
      LoggedUserState state,
      ) async {
    // Ignore intermediate company/user updates while signing out.
    if (_isLoggingOut) return;

    final String newSignature = _buildCompanySignature(state);

    if (newSignature == _companySignature) {
      return;
    }

    _companySignature = newSignature;
    ++_dashboardRequestId; // Old company response must never update UI.

    final user = state.userInfoModel;
    if (user != null) {
      loggedUser = user;
    }

    final String newBaseUrl =
    _resolveDynamicBaseUrl();

    if (!mounted) return;

    setState(() {
      _baseUrl = newBaseUrl;
      _cards = const [];
      _dashboardError = null;
      _isDashboardLoading = true;
      _currentCarouselIndex = 0;
    });

    debugPrint(
      'Dashboard company changed. New base URL: $_baseUrl',
    );

    await _reloadCompanyDependentData();
  }

  Future<void> _reloadCompanyDependentData() async {
    if (!mounted) return;

    context.read<UserMenuBloc>().add(
      UserMenuGet(
        userId: loggedUser.userId,
      ),
    );

    context.read<UserOrgBloc>().add(
      UserOrgGet(
        userId: loggedUser.userId,
        orgType: "prod",
      ),
    );

    await _loadDashboard();
  }


  Future<void> _showAccountOptionMenu(
      BuildContext buttonContext,
      ) async {
    final RenderBox button =
    buttonContext.findRenderObject() as RenderBox;

    final RenderBox overlay =
    Overlay.of(buttonContext)
        .context
        .findRenderObject() as RenderBox;

    final Offset buttonPosition =
    button.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );

    final String? selected =
    await showMenu<String>(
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
          value: "notification",
          child: Row(
            children: [
              const Icon(
                Icons.notifications,
                color: _dashPrimary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                "Notifications",
                style: textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (!mounted || selected == null) {
      return;
    }

    await Future<void>.delayed(
      const Duration(milliseconds: 80),
    );

    if (!mounted) return;

    if (selected == "logout") {
      await _logout(
        switchCompany: true,
      );
    } else if (selected == "notification") {
      // Existing navigation preserved. This currently points to the
      // company-select screen, not an actual notifications screen.
      context.pushNamed(CompanySelectLoginScreen.routeName);
    }
  }

  // Future<void> _showAccountOptionMenu(BuildContext buttonContext) async {
  //   final RenderBox button = buttonContext.findRenderObject() as RenderBox;
  //
  //   final RenderBox overlay =
  //   Overlay.of(buttonContext).context.findRenderObject() as RenderBox;
  //
  //   final Offset buttonPosition = button.localToGlobal(
  //     Offset.zero,
  //     ancestor: overlay,
  //   );
  //
  //   final String? selected = await showMenu<String>(
  //     context: buttonContext,
  //     color: appTheme.white,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     position: RelativeRect.fromRect(
  //       Rect.fromLTWH(
  //         buttonPosition.dx,
  //         buttonPosition.dy + button.size.height,
  //         button.size.width,
  //         button.size.height,
  //       ),
  //       Offset.zero & overlay.size,
  //     ),
  //     items: [
  //       PopupMenuItem<String>(
  //         value: "logout",
  //         child: Row(
  //           children: [
  //             const Icon(
  //               Icons.logout,
  //               color: _dashPrimary,
  //               size: 20,
  //             ),
  //             const SizedBox(width: 10),
  //             Text(
  //               "Logout",
  //               style: textTheme.bodyMedium!.copyWith(
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       PopupMenuItem<String>(
  //         value: "Switch",
  //         child: Row(
  //           children: [
  //             const Icon(
  //               Icons.notifications,
  //               color: _dashPrimary,
  //               size: 22,
  //             ),
  //             const SizedBox(width: 10),
  //             Text(
  //               "Notifications",
  //               style: textTheme.bodyMedium!.copyWith(
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  //
  //   if (!mounted || selected == null) return;
  //
  //   await Future<void>.delayed(const Duration(milliseconds: 80));
  //
  //   if (!mounted) return;
  //
  //   if (selected == "logout") {
  //     await _logout(switchCompany: false);
  //   } else if (selected == "switch") {
  //     // await _logout(switchCompany: true);
  //     context.pushNamed(
  //        CompanySelectLoginScreen.routeName
  //     );
  //   }
  // }

  Future<void> _logout({required bool switchCompany}) async {
    if (_isLoggingOut) return;

    _isLoggingOut = true;
    _goCompanySelectAfterLogout = switchCompany;
    ++_dashboardRequestId; // Invalidate ongoing carousel API requests.

    if (mounted) {
      setState(() {
        _cards = const [];
        _currentCarouselIndex = 0;
        _dashboardError = null;
        _isDashboardLoading = false;
      });
    }

    // Wait for LoginBloc to clear the saved user. Company is cleared in
    // the LoginInitial listener so no user/company combination is left stale.
    context.read<LoginBloc>().add(Logout());
  }

  Future<void> _finishLogout() async {
    try {
      if (_goCompanySelectAfterLogout) {
        await getIt<LocalDataRepository>().clearCompanyFrmLocal();
        AppConfigImpl.instance.clearBaseUrl();
        if (!mounted) return;
        context.read<LoggedUserInfoCubit>().clearCompany();
      }

      if (!mounted) return;

      // After LoginBloc's Logout succeeded, refresh the global session
      // from local storage; both old user and old company must be absent.
      await context.read<LoggedUserInfoCubit>().checkLoggedUser();
      if (!mounted) return;

      _goCompanySelectAfterLogout = false;
      _isLoggingOut = false;

      // goNamed removes the old dashboard route/history.
      // LoginScreen already has the company dropdown.
      // CompanySelectLoginScreen currently mounts _NotificationBodyState,
      // which requires a logged-in user and crashes after logout.
      context.goNamed(LoginScreen.routeName);
    } catch (error) {
      if (!mounted) return;
      _isLoggingOut = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout cleanup failed: $error')),
      );
      // The user has already been logged out. Do not keep showing the
      // authenticated dashboard after an exceptional cleanup failure.
      context.goNamed(LoginScreen.routeName);
    }
  }

  String _removeTrailingSlashes(String value) {
    return value.trim().replaceAll(RegExp(r'/+$'), '');
  }

  String _resolveDynamicBaseUrl() {
    final state = context.read<LoggedUserInfoCubit>().state;
    final String companyUrl =
        state.companyModel?.baseUrl.trim() ?? '';

    // Never fall back to AppConfig's previous company URL. It may still
    // point to the last login while a new company is being selected.
    return _removeTrailingSlashes(companyUrl);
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
    if (!mounted || _isLoggingOut) return;

    final int requestId = ++_dashboardRequestId;
    final String requestSignature = _companySignature;
    final String requestBaseUrl = _baseUrl;
    final String requestUserId = loggedUser.userId.toString();

    bool isCurrentRequest() => mounted &&
        !_isLoggingOut &&
        requestId == _dashboardRequestId &&
        requestSignature == _companySignature &&
        requestBaseUrl == _baseUrl;

    setState(() {
      _isDashboardLoading = true;
      _dashboardError = null;
      _cards = const [];
      _currentCarouselIndex = 0;
    });

    try {
      if (requestBaseUrl.isEmpty) {
        throw Exception('Selected company base URL not found');
      }

      if (!_isValidBaseUrl(requestBaseUrl)) {
        throw Exception('Selected company base URL is invalid: $requestBaseUrl');
      }

      final Uri uri = Uri.parse(
        '$requestBaseUrl/ords/rpro/batch/opmDashboardSM',
      ).replace(queryParameters: {'userid': requestUserId});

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

      if (!isCurrentRequest()) return;

      setState(() {
        _cards = parsed.toCards();
        _isDashboardLoading = false;
        _currentCarouselIndex = 0;
      });
    } catch (error, stackTrace) {
      debugPrint('Dashboard load error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!isCurrentRequest()) return;

      setState(() {
        _dashboardError = error.toString().replaceFirst('Exception: ', '');
        _isDashboardLoading = false;
        _cards = const [];
        _currentCarouselIndex = 0;
      });
    }
  }

  Widget _buildDashboardSection() {
    if (_isDashboardLoading) {
      return const SizedBox(
        height: 185,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_dashboardError != null) {
      return SizedBox(
        height: 185,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              _dashboardError!,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_cards.isEmpty) {
      return const SizedBox.shrink();
    }

    final screenHeight = MediaQuery.of(context).size.height;
    final double carouselHeight =
    (screenHeight * 0.22).clamp(165.0, 195.0).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarouselSlider.builder(
          key: ValueKey<String>(_companySignature),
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
            initialPage: 0,
            height: carouselHeight,
            viewportFraction: 1.0,
            padEnds: false,
            enlargeCenterPage: false,
            autoPlay: _cards.length > 1,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 700),
            enableInfiniteScroll: _cards.length > 1,
            scrollDirection: Axis.horizontal,
            onPageChanged: (index, reason) {
              if (!mounted || _isLoggingOut) return;
              setState(() => _currentCarouselIndex = index);
            },
          ),
        ),
        const SizedBox(height: 8),
        if (_cards.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _cards.length,
                  (index) {
                final isActive = index == _currentCarouselIndex;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 7,
                  width: isActive ? 20 : 7,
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

  Widget _buildModuleGrid(List<dynamic> menuItems) {
    if (menuItems.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _dashModuleBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _dashBorder,
              ),
            ),
            child: Center(
              child: Text(
                "No module found",
                style: textTheme.bodyMedium,
              ),
            ),
          ),
        ],
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 30),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: menuItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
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
  }

  Widget _buildMainBody(List<dynamic> menuItems) {
    final bool showDashboardArea =
        _isDashboardLoading || _dashboardError != null || _cards.isNotEmpty;

    return Column(
      children: [
        if (showDashboardArea) ...[
          const SizedBox(height: 8),
          _buildDashboardSection(),
          const SizedBox(height: 10),
        ],
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadDashboard,
            child: _buildModuleGrid(menuItems),
          ),
        ),
      ],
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

    // Keep the Genie slightly above the bottom navigation bar.
    final double moveUp = isLargeTablet
        ? 30
        : isTablet
        ? 26
        : 22;

    return Transform.translate(
      // Move the FAB 40 px lower than its previous position.
      offset: Offset(0, 50 - moveUp),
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
    return BlocListener<
        LoggedUserInfoCubit,
        LoggedUserState>(
      listenWhen: (previous, current) {
        return _buildCompanySignature(previous) !=
            _buildCompanySignature(current);
      },
      listener: (context, state) {
        _handleGlobalUserOrCompanyChange(state);
      },
      child: Scaffold(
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
                                        "Company: ${state.companyModel?.comName.trim().isNotEmpty == true ? state.companyModel!.comName.trim() : 'Not selected'}",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                BlocConsumer<LoginBloc, LoginState>(
                                  listener: (context, state) {
                                    if (state is LoginInitial && _isLoggingOut) {
                                      _finishLogout();
                                    } else if (state is LoginError && _isLoggingOut) {
                                      _isLoggingOut = false;
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Logout failed: ${state.error}')),
                                        );
                                      }
                                    }
                                  },
                                  builder: (context, state) {
                                    if (state is LoginLoading) {
                                      return const SizedBox(
                                        height: 36,
                                        width: 36,
                                        child: Padding(
                                          padding: EdgeInsets.all(7),
                                          child: CircularProgressIndicator(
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
                                          onPressed: () async {
                                            await _showAccountOptionMenu(
                                              buttonContext,
                                            );
                                          },
                                          icon: Icon(
                                            Icons.more_vert,
                                            color: appTheme.white,
                                            size: 32,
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
                      .where((e) => (e.moduleName ?? "").trim().isNotEmpty)
                      .toList()
                      : [];

                  return _buildMainBody(menuItems);
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          height: 30,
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
    final iconData = _iconForTitle(title);
    final iconColor = _iconBgColor(title);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: _dashModuleBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _dashBorder,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _dashPrimary.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withOpacity(0.22),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  iconData,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 7),
              Flexible(
                child: Text(
                  title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall!.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: _dashTextDark,
                    height: 1.15,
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

  Widget _valueRows(List<MapEntry<String, dynamic>> visibleEntries) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        visibleEntries.length,
            (index) {
          final entry = visibleEntries[index];

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall!.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _dashTextDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatValue(entry.value),
                  style: textTheme.bodySmall!.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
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
    final complete = _readDouble(data['Complete %']);
    final pending = _readDouble(data['Pending %']);
    final showChart = lable == "Task Status" && (complete + pending) > 0;

    final visibleEntries =
    data.entries.where((e) => !_isPercentKey(e.key)).toList();

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Material(
          borderRadius: BorderRadius.circular(12),
          elevation: 10,
          clipBehavior: Clip.antiAlias,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: _dashPrimary.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: _dashCardBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: const BoxDecoration(
                        gradient: _dashHeaderGradient,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                      ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: showChart
                            ? Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: _valueRows(visibleEntries),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 115,
                              child: _MadeDuePieChart(
                                made: complete,
                                due: pending,
                                madeColor: Colors.green,
                                dueColor: Colors.amber,
                              ),
                            ),
                          ],
                        )
                            : _valueRows(visibleEntries),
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 55,
          height: 55,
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
        const SizedBox(height: 6),
        const _LegendRow(color: Colors.green, text: "Complete"),
        const SizedBox(height: 4),
        const _LegendRow(color: Colors.amber, text: "Pending"),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.text,
  });

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall!.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _dashTextDark,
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
          fontSize: 11,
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
