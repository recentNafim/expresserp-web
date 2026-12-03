// import 'dart:convert';
// import 'dart:math' as math;
//
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:http/http.dart' as http;
// import 'package:url_launcher/url_launcher.dart';
// import 'package:pran_rfl_erp/app_data/models/user_menu_item_response.dart';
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
// // Palette from the navy / sky-blue / clean-white dashboard reference.
// const Color _dashPrimary = Color(0xFF08649E);
// const Color _dashSecondary = Color(0xFF3287C7);
// const Color _dashPrimaryDark = Color(0xFF052747);
// const Color _dashBg = Color(0xFFF3F6FC);
// const Color _dashCardBg = Color(0xFFFFFFFF);
// const Color _dashModuleBg = Color(0xFFFFFFFF);
// const Color _dashBorder = Color(0xFFE8EDF5);
// const Color _dashTextDark = Color(0xFF182438);
// const Color _dashTextMuted = Color(0xFF8995A6);
//
// const String _aiAssistantRouteName = 'OPM-C-21-SCREEN';
// const String _aiAssistantGifAsset =
//     'assets/images/genie_hi_then_click.gif';
//
// const String _pranLogoAsset = 'assets/images/company_logo_pran.png';
// const String _rflLogoAsset = 'assets/images/company_logo_rfl.png';
// const String _pranRflCombinedLogoAsset =
//     'assets/images/company_logo_pran_rfl.png';
//
// const LinearGradient _dashMainGradient = LinearGradient(
//   begin: Alignment.centerLeft,
//   end: Alignment.centerRight,
//   colors: [Color(0xFF062947), Color(0xFF12568B), Color(0xFF3289CA)],
// );
//
// const LinearGradient _dashHeaderGradient = LinearGradient(
//   begin: Alignment.centerLeft,
//   end: Alignment.centerRight,
//   colors: [Color(0xFF113A60), Color(0xFF245F96)],
// );
//
// bool _isTablet(BuildContext context) =>
//     MediaQuery.sizeOf(context).shortestSide >= 600;
//
// bool _isLargeTablet(BuildContext context) =>
//     MediaQuery.sizeOf(context).shortestSide >= 900;
//
// class TabletModulesDashboardScreen extends StatelessWidget {
//   const TabletModulesDashboardScreen({super.key});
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
//       child: const TabletDashboardScreenBody(),
//     );
//   }
// }
//
// class TabletDashboardScreenBody extends StatefulWidget {
//   const TabletDashboardScreenBody({super.key});
//
//   @override
//   State<TabletDashboardScreenBody> createState() => _DashboardScreenBodyState();
// }
//
// class _DashboardScreenBodyState extends State<TabletDashboardScreenBody> {
//   late UserInfoModel loggedUser;
//   late final String _baseUrl;
//
//   bool _goCompanySelectAfterLogout = false;
//
//   bool _isDashboardLoading = true;
//   String? _dashboardError;
//   List<_DashboardCardItem> _cards = const [];
//
//   // Independent batch summary from the new GET endpoint.
//   _BatchSummary? _batchSummary;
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
//     _refreshDashboard();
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
//   // Refresh both endpoints without coupling the batch summary to the
//   // existing dashboard API. Pull-to-refresh updates all displayed data.
//   Future<void> _refreshDashboard() async {
//     await Future.wait<void>([
//       _loadDashboard(),
//       _loadBatchSummary(),
//     ]);
//   }
//
//   Future<void> _loadBatchSummary() async {
//     // Clear the previous user's counts while a new request is in progress.
//     if (mounted) {
//       setState(() => _batchSummary = null);
//     }
//
//     try {
//       // This endpoint is explicitly hosted on E501, independent of the
//       // existing company-specific dashboard API.
//       final uri = Uri.parse(
//         'https://e501.sihirbox.com:8071/ords/rpro/opm/batch/summery',
//       ).replace(queryParameters: {
//         'p_user_id': loggedUser.userId.toString(),
//       });
//
//       debugPrint('Batch summary GET API: $uri');
//
//       final response = await http.get(
//         uri,
//         headers: const {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 30));
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           'Batch summary API failed (${response.statusCode}): ${response.body}',
//         );
//       }
//
//       final decoded = jsonDecode(response.body);
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Invalid batch summary response');
//       }
//       if (decoded['status_code']?.toString() != '200') {
//         throw FormatException(
//           'Batch summary returned status: ${decoded['status_code']}',
//         );
//       }
//
//       final summary = _BatchSummary.fromJson(decoded);
//       if (!mounted) return;
//
//       setState(() => _batchSummary = summary);
//     } catch (error, stackTrace) {
//       debugPrint('Batch summary load error: $error');
//       debugPrintStack(stackTrace: stackTrace);
//       // A failed summary does not affect menu, quick links, carousel or
//       // the existing dashboard API; unavailable counts display as "—".
//     }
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
//
//   List<_QuickLinkItem> _getQuickLinks() {
//     return const [
//       // 1) Firm Plan
//       // _QuickLinkItem(
//       //   title: 'Firm Plan',
//       //   routeName: 'OPM-C-40-SCREEN',
//       //   icon: Icons.precision_manufacturing_outlined,
//       //   color: Color(0xFF0EA5E9),
//       // ),
//
//       // 2) Convert FPO to Batch
//       // _QuickLinkItem(
//       //   title: 'Convert FPO to Batch',
//       //   routeName: 'OPM-C-42-SCREEN',
//       //   icon: Icons.settings_suggest_outlined,
//       //   color: Color(0xFF0891B2),
//       // ),
//
//       // 3) Create Batch (General)
//       _QuickLinkItem(
//         title: 'Create Batch (General)',
//         routeName: 'OPM-C-51-SCREEN',
//         icon: Icons.add_box_outlined,
//         color: Color(0xFF2563EB),
//       ),
//
//       // 4) Batch Ingredient Change
//       _QuickLinkItem(
//         title: 'Batch Ingredient Change',
//         routeName: 'OPM-C-36-SCREEN',
//         icon: Icons.science_outlined,
//         color: Color(0xFF7C3AED),
//       ),
//
//       // 5) Batch Release
//       // _QuickLinkItem(
//       //   title: 'Batch Release',
//       //   routeName: 'OPM-C-46-SCREEN',
//       //   icon: Icons.play_circle_outline_rounded,
//       //   color: Color(0xFF16A34A),
//       // ),
//
//       // 6) New Production(No Lot)
//       _QuickLinkItem(
//         title: 'New Production(No Lot)',
//         routeName: 'OPM-C-49-SCREEN',
//         icon: Icons.factory_outlined,
//         color: Color(0xFF2563EB),
//       ),
//
//       // 7) Batch Complete
//       // _QuickLinkItem(
//       //   title: 'Batch Complete',
//       //   routeName: 'OPM-C-9-SCREEN',
//       //   icon: Icons.task_alt_outlined,
//       //   color: Color(0xFF059669),
//       // ),
//
//       // 8) Batch Close
//       // _QuickLinkItem(
//       //   title: 'Batch Close',
//       //   routeName: 'OPM-C-10-SCREEN',
//       //   icon: Icons.lock_outline_rounded,
//       //   color: Color(0xFFDC2626),
//       // ),
//
//       // 9) GRN Receive (Multiple)
//       // _QuickLinkItem(
//       //   title: 'GRN Receive (Multiple)',
//       //   routeName: 'PO-C-8-SCREEN',
//       //   icon: Icons.receipt_long_outlined,
//       //   color: Color(0xFF7C3AED),
//       // ),
//
//       // 10) GRN Accept (Multiple)
//       // _QuickLinkItem(
//       //   title: 'GRN Accept (Multiple)',
//       //   routeName: 'PO-C-9-SCREEN',
//       //   icon: Icons.shopping_bag_outlined,
//       //   color: Color(0xFF9333EA),
//       // ),
//
//       // 11) GRN Delivery Multiple(No Lot)
//       // _QuickLinkItem(
//       //   title: 'GRN Delivery Multiple(No Lot)',
//       //   routeName: 'PO-C-11-SCREEN',
//       //   icon: Icons.local_shipping_outlined,
//       //   color: Color(0xFFDC2626),
//       // ),
//     ];
//   }
//
//
//   // A single IR / ISO action opens the company-specific Smart QR link.
//   // Other companies have no configured Smart QR URL, so the action is hidden.
//   List<_QuickLinkItem> _getSmartQrQuickLinks() {
//     final String? companyUrl;
//     switch (_companyIdentityKey()) {
//       case 'pran':
//         companyUrl =
//         'https://e102.ideolive.com:8020/ords/r/rpro/smartqr105/login?session=14657044627331';
//         break;
//       case 'rfl':
//         companyUrl =
//         'https://e501.sihirbox.com:8071/ords/r/rpro/smartqr/login';
//         break;
//       default:
//         companyUrl = null;
//     }
//
//     if (companyUrl == null) return const [];
//
//     return [
//       _QuickLinkItem(
//         title: 'IR / ISO / GRN',
//         url: companyUrl,
//         icon: Icons.verified_outlined,
//         color: const Color(0xFF0C8CB8),
//       ),
//     ];
//   }
//
//   Future<void> _openSmartQrLink(String rawUrl) async {
//     try {
//       final uri = Uri.parse(rawUrl);
//       final launched = await launchUrl(
//         uri,
//         mode: LaunchMode.externalApplication,
//       );
//       if (!launched) {
//         throw Exception('Unable to open Smart QR link');
//       }
//     } catch (error) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Could not open Smart QR: $error')),
//       );
//     }
//   }
//
//
//   // The same permission source used by ModuleScreen: a screen is available
//   // only when its linkAddrs appears inside the signed-in user's child menus.
//   Set<String> _getPermittedScreenRoutes(List<UserMenuItem> userMenuItems) {
//     final permittedRoutes = <String>{};
//
//     for (final module in userMenuItems) {
//       for (final parentMenu in module.userPmenuItems ?? <UserPmenuItem>[]) {
//         for (final childMenu in parentMenu.userCmenuItems ?? <UserCmenuItem>[]) {
//           final route = childMenu.linkAddrs?.trim().toUpperCase();
//           if (route != null && route.isNotEmpty) {
//             permittedRoutes.add(route);
//           }
//         }
//       }
//     }
//
//     return permittedRoutes;
//   }
//
//   // Keep the original quick-link permissions, routes and ordering.
//   // This changes only their presentation: horizontal gradient actions.
//   Widget _buildQuickLinks(List<UserMenuItem> userMenuItems) {
//     final permittedRoutes = _getPermittedScreenRoutes(userMenuItems);
//     final quickLinks = <_QuickLinkItem>[
//       // Existing ERP routes: keep their current permission filtering.
//       ..._getQuickLinks().where((link) =>
//           permittedRoutes.contains(link.routeName.trim().toUpperCase())),
//       // IR / ISO is a single action for configured 102 or 501 companies.
//       ..._getSmartQrQuickLinks(),
//     ];
//
//     if (quickLinks.isEmpty) return const SizedBox.shrink();
//
//     final isTablet = _isTablet(context);
//     final isLargeTablet = _isLargeTablet(context);
//
//     return LayoutBuilder(
//       builder: (context, _) {
//         final horizontalPadding = isLargeTablet ? 24.0 : isTablet ? 18.0 : 16.0;
//         // Use the reference dashboard's shared quick-action dimensions.
//         final double actionWidth = isLargeTablet ? 215.0 : 185.0;
//
//         return Padding(
//           padding: EdgeInsets.only(top: isTablet ? 18 : 20, bottom: 18),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
//                 child: Row(
//                   children: [
//                     Text(
//                       'Quick Actions',
//                       style: textTheme.titleMedium?.copyWith(
//                         color: _dashTextDark,
//                         fontSize: isTablet ? 17 : 16,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     const Spacer(),
//                     // if (isTablet)
//                     //   Text(
//                     //     'Save time with common tasks',
//                     //     style: textTheme.bodySmall?.copyWith(
//                     //       color: _dashTextMuted,
//                     //       fontSize: 11,
//                     //     ),
//                     //   ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               SizedBox(
//                 height: 86,
//                 child: ListView.separated(
//                   scrollDirection: Axis.horizontal,
//                   padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
//                   itemCount: quickLinks.length,
//                   separatorBuilder: (_, __) => const SizedBox(width: 9),
//                   itemBuilder: (context, index) {
//                     final item = quickLinks[index];
//                     return SizedBox(
//                       // Keep widths, permission checks and navigation intact.
//                       width: item.url != null ? actionWidth + 30 : actionWidth,
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 5),
//                         child: _QuickLinkCard(
//                           title: item.title,
//                           icon: item.icon,
//                           color: item.color,
//                           paletteIndex: index,
//                           onTap: () {
//                             if (item.url != null) {
//                               _openSmartQrLink(item.url!);
//                               return;
//                             }
//                             context.pushNamed(item.routeName, extra: item.title);
//                           },
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildAllModulesTitle() {
//     final isTablet = _isTablet(context);
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: isTablet ? 20 : 16),
//       child: Text(
//         'Modules',
//         style: textTheme.titleMedium?.copyWith(
//           color: _dashTextDark,
//           fontSize: isTablet ? 17 : 16,
//           fontWeight: FontWeight.w800,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildModuleGrid(List<UserMenuItem> menuItems) {
//     final isTablet = _isTablet(context);
//     if (menuItems.isEmpty) {
//       return Padding(
//         padding: EdgeInsets.symmetric(
//           horizontal: isTablet ? 20 : 16,
//           vertical: isTablet ? 14 : 10,
//         ),
//         child: Container(
//           padding: const EdgeInsets.all(22),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(18),
//             border: Border.all(color: _dashBorder),
//           ),
//           child: const Center(child: Text('No module found')),
//         ),
//       );
//     }
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final width = constraints.maxWidth;
//         final columns = width >= 1250 ? 3 : 2;
//         final horizontalPadding = width >= 950 ? 24.0 : isTablet ? 18.0 : 16.0;
//         final spacing = isTablet ? 14.0 : 11.0;
//
//         return GridView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           padding: EdgeInsets.fromLTRB(
//             horizontalPadding, 12, horizontalPadding, isTablet ? 26 : 20,
//           ),
//           itemCount: menuItems.length,
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: columns,
//             crossAxisSpacing: spacing,
//             mainAxisSpacing: spacing,
//             mainAxisExtent: isTablet ? 119 : 130,
//           ),
//           itemBuilder: (context, index) {
//             final item = menuItems[index];
//             final moduleName = (item.moduleName ?? '').toString();
//             return _ModuleGridCard(
//               title: moduleName,
//               onTap: () {
//                 context.pushNamed(ModuleScreen.routeName, extra: moduleName);
//               },
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildMainBody(List<UserMenuItem> menuItems) {
//     return RefreshIndicator(
//       color: _dashPrimary,
//       onRefresh: _refreshDashboard,
//       child: ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: EdgeInsets.zero,
//         children: [
//           // All actions remain protected by the existing menu permissions.
//           _buildQuickLinks(menuItems),
//           _buildAllModulesTitle(),
//           _buildModuleGrid(menuItems),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatChip({
//     required IconData icon,
//     required Color accent,
//     required String label,
//     required String value,
//   }) {
//     final isTablet = _isTablet(context);
//     return Expanded(
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: isTablet ? 37 : 31,
//             height: isTablet ? 37 : 31,
//             decoration: BoxDecoration(
//               color: accent,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [BoxShadow(color: accent.withOpacity(0.36), blurRadius: 10)],
//             ),
//             child: Icon(icon, color: Colors.white, size: isTablet ? 19 : 16),
//           ),
//           SizedBox(width: isTablet ? 10 : 6),
//           Flexible(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   label,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.70),
//                     fontSize: isTablet ? 10.5 : 9,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: isTablet ? 13 : 11,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHeaderMetrics() {
//     // Keep the original header layout and its existing details-page tap.
//     // Only the three displayed counts now come from the new summary API.
//     final hasTaskDetails = _cards.any((card) => card.label == 'Task Status');
//     final summary = _batchSummary;
//
//     final isTablet = _isTablet(context);
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: !hasTaskDetails
//           ? null
//           : () => context.pushNamed(OpmDashDetailsScreen.routeName),
//       child: Container(
//         height: isTablet ? 64 : 61,
//         padding: EdgeInsets.symmetric(horizontal: isTablet ? 11 : 4),
//         decoration: BoxDecoration(
//           color: const Color(0xFF062441).withOpacity(0.65),
//           borderRadius: BorderRadius.circular(17),
//           border: Border.all(color: Colors.white.withOpacity(0.12)),
//         ),
//         child: Row(
//           children: [
//             _buildStatChip(
//               icon: Icons.assignment_outlined,
//               accent: const Color(0xFF10B992),
//               label: 'Pending Batch',
//               value: summary?.totalPendingBatch.toString() ?? '—',
//             ),
//             Container(height: 35, width: 1, color: Colors.white24),
//             _buildStatChip(
//               icon: Icons.access_time_rounded,
//               accent: const Color(0xFFF3A919),
//               label: 'WIP Batch',
//               value: summary?.totalWipBatch.toString() ?? '—',
//             ),
//             Container(height: 35, width: 1, color: Colors.white24),
//             _buildStatChip(
//               icon: Icons.check_box_outlined,
//               accent: const Color(0xFF4788F7),
//               label: 'Complete Batch',
//               value: summary?.totalCompleteBatch.toString() ?? '—',
//             ),
//           ],
//         ),
//       ),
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
//     // Move the Genie a little higher than the default FAB position.
//     final double moveUp = isLargeTablet
//         ? 30
//         : isTablet
//         ? 26
//         : 22;
//
//     return Transform.translate(
//       offset: Offset(0, -moveUp),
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
//   // Read the selected company's host. Other environments get the combined logo.
//   String _companyIdentityKey() {
//     final selectedCompanyUrl =
//         context.read<LoggedUserInfoCubit>().state.companyModel?.baseUrl.trim() ?? '';
//     final selectedHost = Uri.tryParse(selectedCompanyUrl)?.host ?? '';
//     final fallbackHost = Uri.tryParse(_baseUrl)?.host ?? '';
//     final host = (selectedHost.isNotEmpty ? selectedHost : fallbackHost)
//         .toLowerCase();
//
//     if (RegExp(r'(^|[.-])e?501([.-]|$)').hasMatch(host)) {
//       return 'rfl';
//     }
//     if (RegExp(r'(^|[.-])e?102([.-]|$)').hasMatch(host)) {
//       return 'pran';
//     }
//     return 'combined';
//   }
//
//   String _companyLogoAssetPath() {
//     switch (_companyIdentityKey()) {
//       case 'rfl':
//         return _rflLogoAsset;
//       case 'pran':
//         return _pranLogoAsset;
//       default:
//         return _pranRflCombinedLogoAsset;
//     }
//   }
//
//   String _companyLogoFallbackText() {
//     switch (_companyIdentityKey()) {
//       case 'rfl':
//         return 'RFL';
//       case 'pran':
//         return 'PRAN';
//       default:
//         return 'PRAN  •  RFL';
//     }
//   }
//
//   double _companyLogoPillWidth(BuildContext context) {
//     final isTablet = _isTablet(context);
//     final isLargeTablet = _isLargeTablet(context);
//
//     switch (_companyIdentityKey()) {
//       case 'rfl':
//       case 'pran':
//         return isLargeTablet ? 170 : isTablet ? 150 : 128;
//       default:
//         return isLargeTablet ? 250 : isTablet ? 220 : 188;
//     }
//   }
//
//   double _companyLogoImageHeight(BuildContext context) {
//     final isTablet = _isTablet(context);
//     final isLargeTablet = _isLargeTablet(context);
//
//     switch (_companyIdentityKey()) {
//       case 'rfl':
//       case 'pran':
//         return isLargeTablet ? 40 : isTablet ? 36 : 30;
//       default:
//         return isLargeTablet ? 42 : isTablet ? 38 : 31;
//     }
//   }
//
//   Widget _buildCompanyLogoPill() {
//     final double logoWidth = _companyLogoPillWidth(context);
//     final double logoHeight = _companyLogoImageHeight(context);
//     final String logoAsset = _companyLogoAssetPath();
//     final String fallbackText = _companyLogoFallbackText();
//
//     // The PNG assets already have transparent backgrounds. Draw the logo
//     // directly over the header gradient (no white pill, border or shadow).
//     return SizedBox(
//       width: logoWidth,
//       height: 46,
//       child: Center(
//         child: Image.asset(
//           logoAsset,
//           fit: BoxFit.contain,
//           height: logoHeight,
//           errorBuilder: (context, error, stackTrace) {
//             return Text(
//               fallbackText,
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w900,
//                 color: Colors.white,
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isTablet = _isTablet(context);
//     final isLargeTablet = _isLargeTablet(context);
//     final avatarSize = isTablet ? 58.0 : 51.0;
//     final headerSidePadding = isLargeTablet ? 26.0 : isTablet ? 20.0 : 16.0;
//
//     return Scaffold(
//       backgroundColor: _dashBg,
//       floatingActionButton: _buildAiFloatingButton(),
//       floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//       body: Column(
//         children: [
//           ClipPath(
//             clipper: _DashboardHeaderClipper(),
//             child: Container(
//               width: double.infinity,
//               decoration: const BoxDecoration(gradient: _dashMainGradient),
//               padding: EdgeInsets.fromLTRB(
//                 headerSidePadding,
//                 MediaQuery.of(context).viewPadding.top + 8,
//                 headerSidePadding,
//                 isTablet ? 32 : 30,
//               ),
//               child: Column(
//                 children: [
//                   SizedBox(
//                     height: 46,
//                     child: Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         // Align(
//                         //   alignment: Alignment.centerLeft,
//                         //   child: Material(
//                         //     color: Colors.white.withOpacity(0.13),
//                         //     borderRadius: BorderRadius.circular(24),
//                         //     child: InkWell(
//                         //       onTap: () {
//                         //         if (context.canPop()) context.pop();
//                         //       },
//                         //       borderRadius: BorderRadius.circular(24),
//                         //       child: const SizedBox(
//                         //         width: 39,
//                         //         height: 39,
//                         //         child: Icon(
//                         //           Icons.arrow_back_ios_new_rounded,
//                         //           size: 17,
//                         //           color: Colors.white,
//                         //         ),
//                         //       ),
//                         //     ),
//                         //   ),
//                         // ),
//                         _buildCompanyLogoPill(),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: isTablet ? 14 : 13),
//                   Row(
//                     children: [
//                       GestureDetector(
//                         onTap: () => context.pushNamed(UserProfileScreen.routeName),
//                         child: Stack(
//                           clipBehavior: Clip.none,
//                           children: [
//                             Container(
//                               height: avatarSize,
//                               width: avatarSize,
//                               decoration: BoxDecoration(
//                                 border: Border.all(color: Colors.white54, width: 1.5),
//                                 image: DecorationImage(
//                                   fit: BoxFit.cover,
//                                   image: AssetImage(ImageConstant.malePlaceholder),
//                                 ),
//                                 shape: BoxShape.circle,
//                               ),
//                             ),
//                             Positioned(
//                               right: 0,
//                               bottom: 1,
//                               child: Container(
//                                 width: 14,
//                                 height: 14,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: const Color(0xFF1FCB93),
//                                   border: Border.all(color: Colors.white, width: 2),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
//                           builder: (context, state) {
//                             final hour = DateTime.now().hour;
//                             final greeting = hour < 12
//                                 ? 'Good morning'
//                                 : hour < 17
//                                 ? 'Good afternoon'
//                                 : 'Good evening';
//                             return Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   greeting,
//                                   style: TextStyle(
//                                     color: Colors.white.withOpacity(0.70),
//                                     fontSize: isTablet ? 12 : 11,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 3),
//                                 Text(
//                                   state.userInfoModel?.userName ?? '',
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: isTablet ? 18 : 16,
//                                     fontWeight: FontWeight.w800,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 2),
//                                 Text(
//                                   'ID: ${state.userInfoModel?.userId ?? ''}  •  ${state.companyModel?.comName ?? ''}',
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: TextStyle(
//                                     color: Colors.white.withOpacity(0.68),
//                                     fontSize: isTablet ? 11 : 10,
//                                   ),
//                                 ),
//                               ],
//                             );
//                           },
//                         ),
//                       ),
//                       BlocConsumer<LoginBloc, LoginState>(
//                         listener: (context, state) {
//                           if (state is LoginInitial) {
//                             if (!mounted) return;
//                             final goCompany = _goCompanySelectAfterLogout;
//                             _goCompanySelectAfterLogout = false;
//                             context.pushReplacementNamed(
//                               goCompany
//                                   ? CompanySelectLoginScreen.routeName
//                                   : LoginScreen.routeName,
//                             );
//                           }
//                         },
//                         builder: (context, state) {
//                           if (state is LoginLoading) {
//                             return const SizedBox(
//                               width: 35,
//                               height: 35,
//                               child: Padding(
//                                 padding: EdgeInsets.all(7),
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2, color: Colors.white,
//                                 ),
//                               ),
//                             );
//                           }
//                           return Builder(
//                             builder: (buttonContext) => IconButton(
//                               tooltip: 'Options',
//                               onPressed: () => _showAccountOptionMenu(buttonContext),
//                               icon: const Icon(
//                                 Icons.more_vert_rounded,
//                                 size: 28,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: isTablet ? 15 : 13),
//                   _buildHeaderMetrics(),
//                 ],
//               ),
//             ),
//           ),
//           Expanded(
//             child: BlocBuilder<UserMenuBloc, UserMenuState>(
//               builder: (context, state) {
//                 final menuItems = state is UserMenuSuccess
//                     ? state.menuItems
//                     .where((e) => (e.moduleName ?? '').trim().isNotEmpty)
//                     .toList()
//                     : <UserMenuItem>[];
//                 return _buildMainBody(menuItems);
//               },
//             ),
//           ),
//         ],
//       ),
//       // The version display is preserved, only the visual chrome changes.
//       bottomNavigationBar: SafeArea(
//         top: false,
//         child: Container(
//           height: isTablet ? 38 : 34,
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             border: Border(top: BorderSide(color: _dashBorder)),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.verified_outlined, color: _dashPrimary, size: 15),
//               const SizedBox(width: 7),
//               Text(
//                 'Express ERP  •  Version',
//                 style: textTheme.bodySmall?.copyWith(
//                   color: _dashTextMuted,
//                   fontSize: isTablet ? 12 : 11,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(width: 6),
//               BlocBuilder<AppInfoCubitCubit, String?>(
//                 builder: (context, state) => Text(
//                   state ?? '',
//                   style: textTheme.bodySmall?.copyWith(
//                     color: _dashPrimaryDark,
//                     fontSize: isTablet ? 12 : 11,
//                     fontWeight: FontWeight.w800,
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
// class _DashboardHeaderClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     return Path()
//       ..lineTo(size.width, 0)
//       ..lineTo(size.width, size.height - 15)
//       ..quadraticBezierTo(size.width * 0.68, size.height + 3,
//           size.width * 0.40, size.height - 3)
//       ..quadraticBezierTo(size.width * 0.18, size.height - 10,
//           0, size.height - 13)
//       ..close();
//   }
//
//   @override
//   bool shouldReclip(covariant _DashboardHeaderClipper oldClipper) => false;
// }
//
//
//
// class _QuickLinkItem {
//   const _QuickLinkItem({
//     required this.title,
//     this.routeName = '',
//     this.url,
//     required this.icon,
//     required this.color,
//   });
//
//   final String title;
//   final String routeName;
//   final String? url;
//   final IconData icon;
//   final Color color;
// }
//
//
//
// class _QuickLinkCard extends StatelessWidget {
//   const _QuickLinkCard({
//     required this.title,
//     required this.icon,
//     required this.color,
//     required this.onTap,
//     this.paletteIndex = 0,
//   });
//
//   final String title;
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//   final int paletteIndex;
//
//   @override
//   Widget build(BuildContext context) {
//     // Keep the existing vibrant theme but give the tiles more depth.
//     const gradients = <List<Color>>[
//       [Color(0xFF10BE98), Color(0xFF078D78)],
//       [Color(0xFFFFB12D), Color(0xFFE27C08)],
//       [Color(0xFF13C9D9), Color(0xFF0875BA)],
//     ];
//     final gradientColors = gradients[paletteIndex % gradients.length];
//
//     return Tooltip(
//       message: title,
//       child: Material(
//         color: Colors.transparent,
//         elevation: 3,
//         shadowColor: gradientColors.last.withOpacity(0.38),
//         borderRadius: BorderRadius.circular(16),
//         clipBehavior: Clip.antiAlias,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: onTap,
//           child: Ink(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: gradientColors,
//               ),
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(
//                 color: Colors.white.withOpacity(0.48),
//                 width: 1,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: gradientColors.last.withOpacity(0.28),
//                   blurRadius: 13,
//                   offset: const Offset(0, 5),
//                 ),
//               ],
//             ),
//             child: Stack(
//               fit: StackFit.expand,
//               children: [
//                 Positioned(
//                   right: -19,
//                   top: -32,
//                   child: Container(
//                     width: 82,
//                     height: 82,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: Colors.white.withOpacity(0.10),
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   right: 26,
//                   bottom: -30,
//                   child: Container(
//                     width: 54,
//                     height: 54,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: Colors.white.withOpacity(0.12),
//                         width: 2,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 9,
//                   ),
//                   child: Row(
//                     children: [
//                       Container(
//                         width: 38,
//                         height: 38,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.22),
//                           borderRadius: BorderRadius.circular(11),
//                           border: Border.all(
//                             color: Colors.white.withOpacity(0.35),
//                           ),
//                         ),
//                         child: Icon(
//                           icon,
//                           color: Colors.white,
//                           size: 22,
//                         ),
//                       ),
//                       SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           title,
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           textAlign: TextAlign.left,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 13.2,
//                             fontWeight: FontWeight.w800,
//                             height: 1.22,
//                             shadows: [
//                               Shadow(
//                                 color: Colors.black.withOpacity(0.10),
//                                 blurRadius: 2,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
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
//     final isTablet = _isTablet(context);
//     final iconData = _iconForTitle(title);
//     final iconColor = _iconBgColor(title);
//     final radius = BorderRadius.circular(isTablet ? 20 : 16);
//
//     return Material(
//       color: Colors.transparent,
//       elevation: 3,
//       shadowColor: const Color(0xFF1B466A).withOpacity(0.18),
//       borderRadius: radius,
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         borderRadius: radius,
//         onTap: onTap,
//         child: Ink(
//           decoration: BoxDecoration(
//             color: _dashModuleBg,
//             borderRadius: radius,
//             border: Border.all(color: _dashBorder, width: 1),
//             boxShadow: [
//               BoxShadow(
//                 color: const Color(0xFF1B466A).withOpacity(0.09),
//                 blurRadius: 16,
//                 offset: const Offset(0, 6),
//               ),
//             ],
//           ),
//           child: Stack(
//             fit: StackFit.expand,
//             children: [
//               Positioned(
//                 top: -22,
//                 right: -22,
//                 child: Container(
//                   width: isTablet ? 86 : 75,
//                   height: isTablet ? 86 : 75,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: iconColor.withOpacity(0.055),
//                   ),
//                 ),
//               ),
//               Positioned(
//                 right: 22,
//                 bottom: -30,
//                 child: Container(
//                   width: 54,
//                   height: 54,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     border: Border.all(
//                       color: iconColor.withOpacity(0.12),
//                       width: 2,
//                     ),
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.fromLTRB(
//                   isTablet ? 14 : 11,
//                   isTablet ? 13 : 11,
//                   isTablet ? 12 : 10,
//                   isTablet ? 12 : 11,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       width: isTablet ? 40 : 37,
//                       height: isTablet ? 40 : 37,
//                       decoration: BoxDecoration(
//                         color: iconColor,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: Colors.white.withOpacity(0.35),
//                           width: 1,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: iconColor.withOpacity(0.22),
//                             blurRadius: 9,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Icon(iconData, color: Colors.white, size: isTablet ? 21 : 19),
//                     ),
//                     const Spacer(),
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Text(
//                                 title,
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: TextStyle(
//                                   color: _dashTextDark,
//                                   fontSize: isTablet ? 13 : 12,
//                                   fontWeight: FontWeight.w800,
//                                 ),
//                               ),
//                               const SizedBox(height: 3),
//                               Text(
//                                 'Open module',
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: TextStyle(
//                                   color: _dashTextMuted,
//                                   fontSize: isTablet ? 10.5 : 10,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 4),
//                         Icon(Icons.arrow_forward_rounded, color: iconColor, size: 17),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
// }
//
// // Response model for GET /ords/rpro/opm/batch/summery?p_user_id=...
// class _BatchSummary {
//   final int totalPendingBatch;
//   final int totalWipBatch;
//   final int totalCompleteBatch;
//
//   const _BatchSummary({
//     required this.totalPendingBatch,
//     required this.totalWipBatch,
//     required this.totalCompleteBatch,
//   });
//
//   factory _BatchSummary.fromJson(Map<String, dynamic> json) {
//     const keys = [
//       'total_pending_batch',
//       'total_wip_batch',
//       'total_complete_batch',
//     ];
//     for (final key in keys) {
//       if (json[key] == null || num.tryParse(json[key].toString()) == null) {
//         throw FormatException('Invalid or missing batch count: $key');
//       }
//     }
//
//     return _BatchSummary(
//       totalPendingBatch: _toInt(json['total_pending_batch']),
//       totalWipBatch: _toInt(json['total_wip_batch']),
//       totalCompleteBatch: _toInt(json['total_complete_batch']),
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
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         // On some tablets the dashboard card gives this widget around
//         // 115px height. The old 70px chart + gaps + two legend rows could
//         // overflow by 1-2px. Compact automatically when height is tight.
//         final bool compact =
//             constraints.hasBoundedHeight && constraints.maxHeight < 122;
//
//         final double chartSize = isLargeTablet
//             ? (compact ? 66 : 78)
//             : isTablet
//             ? (compact ? 60 : 70)
//             : (compact ? 48 : 55);
//
//         final double centerFontSize = isLargeTablet
//             ? (compact ? 12.5 : 14)
//             : isTablet
//             ? (compact ? 11.5 : 13)
//             : (compact ? 10 : 11);
//
//         final double firstGap = compact
//             ? 5
//             : isTablet
//             ? 9
//             : 6;
//
//         final double secondGap = compact
//             ? 3
//             : isTablet
//             ? 6
//             : 4;
//
//         final double legendDotSize = compact
//             ? (isTablet ? 9 : 8)
//             : (isTablet ? 11 : 9);
//
//         final double legendGap = compact
//             ? (isTablet ? 7 : 6)
//             : (isTablet ? 9 : 7);
//
//         final double legendFontSize = compact
//             ? (isTablet ? 12 : 11)
//             : (isTablet ? 13.5 : 12);
//
//         return Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             SizedBox(
//               width: chartSize,
//               height: chartSize,
//               child: CustomPaint(
//                 painter: _PiePainter(
//                   made: made,
//                   due: due,
//                   madeColor: madeColor,
//                   dueColor: dueColor,
//                   centerFontSize: centerFontSize,
//                 ),
//                 child: const SizedBox.expand(),
//               ),
//             ),
//             SizedBox(height: firstGap),
//             _LegendRow(
//               color: madeColor,
//               text: "Complete",
//               dotSize: legendDotSize,
//               gap: legendGap,
//               fontSize: legendFontSize,
//             ),
//             SizedBox(height: secondGap),
//             _LegendRow(
//               color: dueColor,
//               text: "Pending",
//               dotSize: legendDotSize,
//               gap: legendGap,
//               fontSize: legendFontSize,
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
//
// class _LegendRow extends StatelessWidget {
//   const _LegendRow({
//     required this.color,
//     required this.text,
//     this.dotSize,
//     this.gap,
//     this.fontSize,
//   });
//
//   final Color color;
//   final String text;
//   final double? dotSize;
//   final double? gap;
//   final double? fontSize;
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isTablet = _isTablet(context);
//
//     final double resolvedDotSize = dotSize ?? (isTablet ? 11 : 9);
//     final double resolvedGap = gap ?? (isTablet ? 9 : 7);
//     final double resolvedFontSize = fontSize ?? (isTablet ? 13.5 : 12);
//
//     return Row(
//       mainAxisSize: MainAxisSize.max,
//       children: [
//         Container(
//           width: resolvedDotSize,
//           height: resolvedDotSize,
//           decoration: BoxDecoration(
//             color: color,
//             shape: BoxShape.circle,
//           ),
//         ),
//         SizedBox(width: resolvedGap),
//         Expanded(
//           child: Text(
//             text,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: textTheme.bodySmall!.copyWith(
//               fontSize: resolvedFontSize,
//               fontWeight: FontWeight.w700,
//               color: _dashTextDark,
//               height: 1.05,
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
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:pran_rfl_erp/app_data/models/user_menu_item_response.dart';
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

// Palette from the navy / sky-blue / clean-white dashboard reference.
const Color _dashPrimary = Color(0xFF08649E);
const Color _dashSecondary = Color(0xFF3287C7);
const Color _dashPrimaryDark = Color(0xFF052747);
const Color _dashBg = Color(0xFFF3F6FC);
const Color _dashCardBg = Color(0xFFFFFFFF);
const Color _dashModuleBg = Color(0xFFFFFFFF);
const Color _dashBorder = Color(0xFFE8EDF5);
const Color _dashTextDark = Color(0xFF182438);
const Color _dashTextMuted = Color(0xFF8995A6);

const String _aiAssistantRouteName = 'OPM-C-21-SCREEN';
const String _aiAssistantGifAsset =
    'assets/images/genie_hi_then_click.gif';

const String _pranLogoAsset = 'assets/images/company_logo_pran.png';
const String _rflLogoAsset = 'assets/images/company_logo_rfl.png';
const String _pranRflCombinedLogoAsset =
    'assets/images/company_logo_pran_rfl.png';

const LinearGradient _dashMainGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [Color(0xFF062947), Color(0xFF12568B), Color(0xFF3289CA)],
);

const LinearGradient _dashHeaderGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [Color(0xFF113A60), Color(0xFF245F96)],
);

bool _isTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 600;

bool _isLargeTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide >= 900;

class TabletModulesDashboardScreen extends StatelessWidget {
  const TabletModulesDashboardScreen({super.key});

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
      child: const TabletDashboardScreenBody(),
    );
  }
}

class TabletDashboardScreenBody extends StatefulWidget {
  const TabletDashboardScreenBody({super.key});

  @override
  State<TabletDashboardScreenBody> createState() => _DashboardScreenBodyState();
}

class _DashboardScreenBodyState extends State<TabletDashboardScreenBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _headerWaveController;

  late UserInfoModel loggedUser;
  late final String _baseUrl;

  bool _goCompanySelectAfterLogout = false;

  bool _isDashboardLoading = true;
  String? _dashboardError;
  List<_DashboardCardItem> _cards = const [];

  // Independent batch summary from the new GET endpoint.
  _BatchSummary? _batchSummary;

  int _currentCarouselIndex = 0;

  @override
  void initState() {
    super.initState();

    _headerWaveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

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

    _refreshDashboard();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Respect the system's reduced-motion accessibility preference.
    if (MediaQuery.disableAnimationsOf(context)) {
      _headerWaveController.stop();
      _headerWaveController.value = 0.0;
    } else if (!_headerWaveController.isAnimating) {
      _headerWaveController.repeat();
    }
  }

  @override
  void dispose() {
    _headerWaveController.dispose();
    super.dispose();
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

  // Refresh both endpoints without coupling the batch summary to the
  // existing dashboard API. Pull-to-refresh updates all displayed data.
  Future<void> _refreshDashboard() async {
    await Future.wait<void>([
      _loadDashboard(),
      _loadBatchSummary(),
    ]);
  }

  Future<void> _loadBatchSummary() async {
    // Clear the previous user's counts while a new request is in progress.
    if (mounted) {
      setState(() => _batchSummary = null);
    }

    try {
      // This endpoint is explicitly hosted on E501, independent of the
      // existing company-specific dashboard API.
      final uri = Uri.parse(
        'https://e501.sihirbox.com:8071/ords/rpro/opm/batch/summery',
      ).replace(queryParameters: {
        'p_user_id': loggedUser.userId.toString(),
      });

      debugPrint('Batch summary GET API: $uri');

      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception(
          'Batch summary API failed (${response.statusCode}): ${response.body}',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid batch summary response');
      }
      if (decoded['status_code']?.toString() != '200') {
        throw FormatException(
          'Batch summary returned status: ${decoded['status_code']}',
        );
      }

      final summary = _BatchSummary.fromJson(decoded);
      if (!mounted) return;

      setState(() => _batchSummary = summary);
    } catch (error, stackTrace) {
      debugPrint('Batch summary load error: $error');
      debugPrintStack(stackTrace: stackTrace);
      // A failed summary does not affect menu, quick links, carousel or
      // the existing dashboard API; unavailable counts display as "—".
    }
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
      // 1) Firm Plan
      // _QuickLinkItem(
      //   title: 'Firm Plan',
      //   routeName: 'OPM-C-40-SCREEN',
      //   icon: Icons.precision_manufacturing_outlined,
      //   color: Color(0xFF0EA5E9),
      // ),

      // 2) Convert FPO to Batch
      // _QuickLinkItem(
      //   title: 'Convert FPO to Batch',
      //   routeName: 'OPM-C-42-SCREEN',
      //   icon: Icons.settings_suggest_outlined,
      //   color: Color(0xFF0891B2),
      // ),

      // 3) Create Batch (General)
      _QuickLinkItem(
        title: 'Create Batch (General)',
        routeName: 'OPM-C-51-SCREEN',
        icon: Icons.add_box_outlined,
        color: Color(0xFF2563EB),
      ),

      // 4) Batch Ingredient Change
      _QuickLinkItem(
        title: 'Batch Ingredient Change',
        routeName: 'OPM-C-36-SCREEN',
        icon: Icons.science_outlined,
        color: Color(0xFF7C3AED),
      ),

      // 5) Batch Release
      // _QuickLinkItem(
      //   title: 'Batch Release',
      //   routeName: 'OPM-C-46-SCREEN',
      //   icon: Icons.play_circle_outline_rounded,
      //   color: Color(0xFF16A34A),
      // ),

      // 6) New Production(No Lot)
      _QuickLinkItem(
        title: 'New Production(No Lot)',
        routeName: 'OPM-C-49-SCREEN',
        icon: Icons.factory_outlined,
        color: Color(0xFF2563EB),
      ),

      // 7) Batch Complete
      // _QuickLinkItem(
      //   title: 'Batch Complete',
      //   routeName: 'OPM-C-9-SCREEN',
      //   icon: Icons.task_alt_outlined,
      //   color: Color(0xFF059669),
      // ),

      // 8) Batch Close
      // _QuickLinkItem(
      //   title: 'Batch Close',
      //   routeName: 'OPM-C-10-SCREEN',
      //   icon: Icons.lock_outline_rounded,
      //   color: Color(0xFFDC2626),
      // ),

      // 9) GRN Receive (Multiple)
      // _QuickLinkItem(
      //   title: 'GRN Receive (Multiple)',
      //   routeName: 'PO-C-8-SCREEN',
      //   icon: Icons.receipt_long_outlined,
      //   color: Color(0xFF7C3AED),
      // ),

      // 10) GRN Accept (Multiple)
      // _QuickLinkItem(
      //   title: 'GRN Accept (Multiple)',
      //   routeName: 'PO-C-9-SCREEN',
      //   icon: Icons.shopping_bag_outlined,
      //   color: Color(0xFF9333EA),
      // ),

      // 11) GRN Delivery Multiple(No Lot)
      // _QuickLinkItem(
      //   title: 'GRN Delivery Multiple(No Lot)',
      //   routeName: 'PO-C-11-SCREEN',
      //   icon: Icons.local_shipping_outlined,
      //   color: Color(0xFFDC2626),
      // ),
    ];
  }


  // A single IR / ISO action opens the company-specific Smart QR link.
  // Other companies have no configured Smart QR URL, so the action is hidden.
  List<_QuickLinkItem> _getSmartQrQuickLinks() {
    final String? companyUrl;
    switch (_companyIdentityKey()) {
      case 'pran':
        companyUrl =
        'https://e102.ideolive.com:8020/ords/r/rpro/smartqr105/login?session=14657044627331';
        break;
      case 'rfl':
        companyUrl =
        'https://e501.sihirbox.com:8071/ords/r/rpro/smartqr/login';
        break;
      default:
        companyUrl = null;
    }

    if (companyUrl == null) return const [];

    return [
      _QuickLinkItem(
        title: 'IR / ISO / GRN',
        url: companyUrl,
        icon: Icons.verified_outlined,
        color: const Color(0xFF0C8CB8),
      ),
    ];
  }

  Future<void> _openSmartQrLink(String rawUrl) async {
    try {
      final uri = Uri.parse(rawUrl);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw Exception('Unable to open Smart QR link');
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open Smart QR: $error')),
      );
    }
  }


  // The same permission source used by ModuleScreen: a screen is available
  // only when its linkAddrs appears inside the signed-in user's child menus.
  Set<String> _getPermittedScreenRoutes(List<UserMenuItem> userMenuItems) {
    final permittedRoutes = <String>{};

    for (final module in userMenuItems) {
      for (final parentMenu in module.userPmenuItems ?? <UserPmenuItem>[]) {
        for (final childMenu in parentMenu.userCmenuItems ?? <UserCmenuItem>[]) {
          final route = childMenu.linkAddrs?.trim().toUpperCase();
          if (route != null && route.isNotEmpty) {
            permittedRoutes.add(route);
          }
        }
      }
    }

    return permittedRoutes;
  }

  // Keep the original quick-link permissions, routes and ordering.
  // This changes only their presentation: horizontal gradient actions.
  Widget _buildQuickLinks(List<UserMenuItem> userMenuItems) {
    final permittedRoutes = _getPermittedScreenRoutes(userMenuItems);
    final quickLinks = <_QuickLinkItem>[
      // Existing ERP routes: keep their current permission filtering.
      ..._getQuickLinks().where((link) =>
          permittedRoutes.contains(link.routeName.trim().toUpperCase())),
      // IR / ISO is a single action for configured 102 or 501 companies.
      ..._getSmartQrQuickLinks(),
    ];

    if (quickLinks.isEmpty) return const SizedBox.shrink();

    final isTablet = _isTablet(context);
    final isLargeTablet = _isLargeTablet(context);

    return LayoutBuilder(
      builder: (context, _) {
        final horizontalPadding = isLargeTablet ? 24.0 : isTablet ? 18.0 : 16.0;
        // Use the reference dashboard's shared quick-action dimensions.
        final double actionWidth = isLargeTablet ? 215.0 : 185.0;

        return Padding(
          padding: EdgeInsets.only(top: isTablet ? 18 : 20, bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Row(
                  children: [
                    Text(
                      'Quick Actions',
                      style: textTheme.titleMedium?.copyWith(
                        color: _dashTextDark,
                        fontSize: isTablet ? 17 : 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    // if (isTablet)
                    //   Text(
                    //     'Save time with common tasks',
                    //     style: textTheme.bodySmall?.copyWith(
                    //       color: _dashTextMuted,
                    //       fontSize: 11,
                    //     ),
                    //   ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 86,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  itemCount: quickLinks.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 9),
                  itemBuilder: (context, index) {
                    final item = quickLinks[index];
                    return SizedBox(
                      // Keep widths, permission checks and navigation intact.
                      width: item.url != null ? actionWidth + 30 : actionWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: _QuickLinkCard(
                          title: item.title,
                          icon: item.icon,
                          color: item.color,
                          paletteIndex: index,
                          onTap: () {
                            if (item.url != null) {
                              _openSmartQrLink(item.url!);
                              return;
                            }
                            context.pushNamed(item.routeName, extra: item.title);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAllModulesTitle() {
    final isTablet = _isTablet(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 20 : 16),
      child: Text(
        'Modules',
        style: textTheme.titleMedium?.copyWith(
          color: _dashTextDark,
          fontSize: isTablet ? 17 : 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildModuleGrid(List<UserMenuItem> menuItems) {
    final isTablet = _isTablet(context);
    if (menuItems.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 14 : 10,
        ),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _dashBorder),
          ),
          child: const Center(child: Text('No module found')),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = kIsWeb && width >= 1000 ? 4 : width >= 1250 ? 3 : 2;
        final horizontalPadding = width >= 950 ? 24.0 : isTablet ? 18.0 : 16.0;
        final spacing = isTablet ? 14.0 : 11.0;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding, 12, horizontalPadding, isTablet ? 26 : 20,
          ),
          itemCount: menuItems.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: isTablet ? 119 : 130,
          ),
          itemBuilder: (context, index) {
            final item = menuItems[index];
            final moduleName = (item.moduleName ?? '').toString();
            return _ModuleGridCard(
              title: moduleName,
              onTap: () {
                context.pushNamed(ModuleScreen.routeName, extra: moduleName);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildMainBody(List<UserMenuItem> menuItems) {
    if (kIsWeb && MediaQuery.sizeOf(context).width >= 1024) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 260,
            child: Material(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                    child: Text(
                      'Express ERP / Modules',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.refresh),
                    title: const Text('Refresh dashboard'),
                    onTap: () async { await _refreshDashboard(); },
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: menuItems.length,
                      itemBuilder: (context, index) {
                        final name = (menuItems[index].moduleName ?? '').toString();
                        return ListTile(
                          leading: const Icon(Icons.apps_outlined),
                          title: Text(name),
                          trailing: const Icon(Icons.chevron_right, size: 18),
                          onTap: () => context.pushNamed(
                            ModuleScreen.routeName,
                            extra: name,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _buildDashboardContent(menuItems)),
        ],
      );
    }
    return _buildDashboardContent(menuItems);
  }

  Widget _buildDashboardContent(List<UserMenuItem> menuItems) {
    return RefreshIndicator(
      color: _dashPrimary,
      onRefresh: _refreshDashboard,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          // All actions remain protected by the existing menu permissions.
          _buildQuickLinks(menuItems),
          _buildAllModulesTitle(),
          _buildModuleGrid(menuItems),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required Color accent,
    required String label,
    required String value,
  }) {
    final isTablet = _isTablet(context);
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: isTablet ? 37 : 31,
            height: isTablet ? 37 : 31,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: accent.withOpacity(0.36), blurRadius: 10)],
            ),
            child: Icon(icon, color: Colors.white, size: isTablet ? 19 : 16),
          ),
          SizedBox(width: isTablet ? 10 : 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.70),
                    fontSize: isTablet ? 10.5 : 9,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 13 : 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMetrics() {
    // Keep the original header layout and its existing details-page tap.
    // Only the three displayed counts now come from the new summary API.
    final hasTaskDetails = _cards.any((card) => card.label == 'Task Status');
    final summary = _batchSummary;

    final isTablet = _isTablet(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: !hasTaskDetails
          ? null
          : () => context.pushNamed(OpmDashDetailsScreen.routeName),
      child: Container(
        height: isTablet ? 64 : 61,
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 11 : 4),
        decoration: BoxDecoration(
          color: const Color(0xFF062441).withOpacity(0.65),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            _buildStatChip(
              icon: Icons.assignment_outlined,
              accent: const Color(0xFF10B992),
              label: 'Pending Batch',
              value: summary?.totalPendingBatch.toString() ?? '—',
            ),
            Container(height: 35, width: 1, color: Colors.white24),
            _buildStatChip(
              icon: Icons.access_time_rounded,
              accent: const Color(0xFFF3A919),
              label: 'WIP Batch',
              value: summary?.totalWipBatch.toString() ?? '—',
            ),
            Container(height: 35, width: 1, color: Colors.white24),
            _buildStatChip(
              icon: Icons.check_box_outlined,
              accent: const Color(0xFF4788F7),
              label: 'Complete Batch',
              value: summary?.totalCompleteBatch.toString() ?? '—',
            ),
          ],
        ),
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

  // Read the selected company's host. Other environments get the combined logo.
  String _companyIdentityKey() {
    final selectedCompanyUrl =
        context.read<LoggedUserInfoCubit>().state.companyModel?.baseUrl.trim() ?? '';
    final selectedHost = Uri.tryParse(selectedCompanyUrl)?.host ?? '';
    final fallbackHost = Uri.tryParse(_baseUrl)?.host ?? '';
    final host = (selectedHost.isNotEmpty ? selectedHost : fallbackHost)
        .toLowerCase();

    if (RegExp(r'(^|[.-])e?501([.-]|$)').hasMatch(host)) {
      return 'rfl';
    }
    if (RegExp(r'(^|[.-])e?102([.-]|$)').hasMatch(host)) {
      return 'pran';
    }
    return 'combined';
  }

  String _companyLogoAssetPath() {
    switch (_companyIdentityKey()) {
      case 'rfl':
        return _rflLogoAsset;
      case 'pran':
        return _pranLogoAsset;
      default:
        return _pranRflCombinedLogoAsset;
    }
  }

  String _companyLogoFallbackText() {
    switch (_companyIdentityKey()) {
      case 'rfl':
        return 'RFL';
      case 'pran':
        return 'PRAN';
      default:
        return 'PRAN  •  RFL';
    }
  }

  double _companyLogoPillWidth(BuildContext context) {
    final isTablet = _isTablet(context);
    final isLargeTablet = _isLargeTablet(context);

    switch (_companyIdentityKey()) {
      case 'rfl':
      case 'pran':
        return isLargeTablet ? 170 : isTablet ? 150 : 128;
      default:
        return isLargeTablet ? 250 : isTablet ? 220 : 188;
    }
  }

  double _companyLogoImageHeight(BuildContext context) {
    final isTablet = _isTablet(context);
    final isLargeTablet = _isLargeTablet(context);

    switch (_companyIdentityKey()) {
      case 'rfl':
      case 'pran':
        return isLargeTablet ? 40 : isTablet ? 36 : 30;
      default:
        return isLargeTablet ? 42 : isTablet ? 38 : 31;
    }
  }

  Widget _buildCompanyLogoPill() {
    final double logoWidth = _companyLogoPillWidth(context);
    final double logoHeight = _companyLogoImageHeight(context);
    final String logoAsset = _companyLogoAssetPath();
    final String fallbackText = _companyLogoFallbackText();

    // The PNG assets already have transparent backgrounds. Draw the logo
    // directly over the header gradient (no white pill, border or shadow).
    return SizedBox(
      width: logoWidth,
      height: 46,
      child: Center(
        child: Image.asset(
          logoAsset,
          fit: BoxFit.contain,
          height: logoHeight,
          errorBuilder: (context, error, stackTrace) {
            return Text(
              fallbackText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = _isTablet(context);
    final isLargeTablet = _isLargeTablet(context);
    final avatarSize = isTablet ? 58.0 : 51.0;
    final headerSidePadding = isLargeTablet ? 26.0 : isTablet ? 20.0 : 16.0;

    return Scaffold(
      backgroundColor: _dashBg,
      floatingActionButton: _buildAiFloatingButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Column(
        children: [
          ClipPath(
            clipper: _DashboardHeaderClipper(_headerWaveController),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(gradient: _dashMainGradient),
              padding: EdgeInsets.fromLTRB(
                headerSidePadding,
                MediaQuery.of(context).viewPadding.top + 8,
                headerSidePadding,
                isTablet ? 32 : 30,
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 46,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Align(
                        //   alignment: Alignment.centerLeft,
                        //   child: Material(
                        //     color: Colors.white.withOpacity(0.13),
                        //     borderRadius: BorderRadius.circular(24),
                        //     child: InkWell(
                        //       onTap: () {
                        //         if (context.canPop()) context.pop();
                        //       },
                        //       borderRadius: BorderRadius.circular(24),
                        //       child: const SizedBox(
                        //         width: 39,
                        //         height: 39,
                        //         child: Icon(
                        //           Icons.arrow_back_ios_new_rounded,
                        //           size: 17,
                        //           color: Colors.white,
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        _buildCompanyLogoPill(),
                      ],
                    ),
                  ),
                  SizedBox(height: isTablet ? 14 : 13),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pushNamed(UserProfileScreen.routeName),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: avatarSize,
                              width: avatarSize,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white54, width: 1.5),
                                image: DecorationImage(
                                  fit: BoxFit.cover,
                                  image: AssetImage(ImageConstant.malePlaceholder),
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 1,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF1FCB93),
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BlocBuilder<LoggedUserInfoCubit, LoggedUserState>(
                          builder: (context, state) {
                            final hour = DateTime.now().hour;
                            final greeting = hour < 12
                                ? 'Good morning'
                                : hour < 17
                                ? 'Good afternoon'
                                : 'Good evening';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  greeting,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.70),
                                    fontSize: isTablet ? 12 : 11,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  state.userInfoModel?.userName ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 18 : 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ID: ${state.userInfoModel?.userId ?? ''}  •  ${state.companyModel?.comName ?? ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.68),
                                    fontSize: isTablet ? 11 : 10,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      BlocConsumer<LoginBloc, LoginState>(
                        listener: (context, state) {
                          if (state is LoginInitial) {
                            if (!mounted) return;
                            final goCompany = _goCompanySelectAfterLogout;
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
                            return const SizedBox(
                              width: 35,
                              height: 35,
                              child: Padding(
                                padding: EdgeInsets.all(7),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white,
                                ),
                              ),
                            );
                          }
                          return Builder(
                            builder: (buttonContext) => IconButton(
                              tooltip: 'Options',
                              onPressed: () => _showAccountOptionMenu(buttonContext),
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                size: 28,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: isTablet ? 15 : 13),
                  _buildHeaderMetrics(),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<UserMenuBloc, UserMenuState>(
              builder: (context, state) {
                final menuItems = state is UserMenuSuccess
                    ? state.menuItems
                    .where((e) => (e.moduleName ?? '').trim().isNotEmpty)
                    .toList()
                    : <UserMenuItem>[];
                return _buildMainBody(menuItems);
              },
            ),
          ),
        ],
      ),
      // The version display is preserved, only the visual chrome changes.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: isTablet ? 38 : 34,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: _dashBorder)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_outlined, color: _dashPrimary, size: 15),
              const SizedBox(width: 7),
              Text(
                'Express ERP  •  Version',
                style: textTheme.bodySmall?.copyWith(
                  color: _dashTextMuted,
                  fontSize: isTablet ? 12 : 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              BlocBuilder<AppInfoCubitCubit, String?>(
                builder: (context, state) => Text(
                  state ?? '',
                  style: textTheme.bodySmall?.copyWith(
                    color: _dashPrimaryDark,
                    fontSize: isTablet ? 12 : 11,
                    fontWeight: FontWeight.w800,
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

class _DashboardHeaderClipper extends CustomClipper<Path> {
  _DashboardHeaderClipper(this.animation) : super(reclip: animation);

  final Animation<double> animation;

  @override
  Path getClip(Size size) {
    if (size.isEmpty) return Path();

    const double amplitude = 7.0;
    const double bottomInset = 12.0;
    const int segments = 64;
    final double phase = animation.value * 2 * math.pi;
    final double baseline = size.height - bottomInset;

    double waveY(double fraction) =>
        baseline + amplitude * math.sin(2 * math.pi * fraction - phase);

    // Only the clip updates each frame; the header widgets do not rebuild.
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(0, waveY(0));

    for (int i = 1; i <= segments; i++) {
      final double fraction = i / segments;
      path.lineTo(size.width * fraction, waveY(fraction));
    }

    return path
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _DashboardHeaderClipper oldClipper) =>
      oldClipper.animation != animation;
}



class _QuickLinkItem {
  const _QuickLinkItem({
    required this.title,
    this.routeName = '',
    this.url,
    required this.icon,
    required this.color,
  });

  final String title;
  final String routeName;
  final String? url;
  final IconData icon;
  final Color color;
}



class _QuickLinkCard extends StatelessWidget {
  const _QuickLinkCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.paletteIndex = 0,
  });

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final int paletteIndex;

  @override
  Widget build(BuildContext context) {
    // Keep the existing vibrant theme but give the tiles more depth.
    const gradients = <List<Color>>[
      [Color(0xFF10BE98), Color(0xFF078D78)],
      [Color(0xFFFFB12D), Color(0xFFE27C08)],
      [Color(0xFF13C9D9), Color(0xFF0875BA)],
    ];
    final gradientColors = gradients[paletteIndex % gradients.length];

    return Tooltip(
      message: title,
      child: Material(
        color: Colors.transparent,
        elevation: 3,
        shadowColor: gradientColors.last.withOpacity(0.38),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.48),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.last.withOpacity(0.28),
                  blurRadius: 13,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  right: -19,
                  top: -32,
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.10),
                    ),
                  ),
                ),
                Positioned(
                  right: 26,
                  bottom: -30,
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.12),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.2,
                            fontWeight: FontWeight.w800,
                            height: 1.22,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.10),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
    final isTablet = _isTablet(context);
    final iconData = _iconForTitle(title);
    final iconColor = _iconBgColor(title);
    final radius = BorderRadius.circular(isTablet ? 20 : 16);

    return Material(
      color: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0xFF1B466A).withOpacity(0.18),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: _dashModuleBg,
            borderRadius: radius,
            border: Border.all(color: _dashBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B466A).withOpacity(0.09),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -22,
                right: -22,
                child: Container(
                  width: isTablet ? 86 : 75,
                  height: isTablet ? 86 : 75,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withOpacity(0.055),
                  ),
                ),
              ),
              Positioned(
                right: 22,
                bottom: -30,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: iconColor.withOpacity(0.12),
                      width: 2,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isTablet ? 14 : 11,
                  isTablet ? 13 : 11,
                  isTablet ? 12 : 10,
                  isTablet ? 12 : 11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: isTablet ? 40 : 37,
                      height: isTablet ? 40 : 37,
                      decoration: BoxDecoration(
                        color: iconColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.35),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: iconColor.withOpacity(0.22),
                            blurRadius: 9,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(iconData, color: Colors.white, size: isTablet ? 21 : 19),
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _dashTextDark,
                                  fontSize: isTablet ? 13 : 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Open module',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _dashTextMuted,
                                  fontSize: isTablet ? 10.5 : 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, color: iconColor, size: 17),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


}

// Response model for GET /ords/rpro/opm/batch/summery?p_user_id=...
class _BatchSummary {
  final int totalPendingBatch;
  final int totalWipBatch;
  final int totalCompleteBatch;

  const _BatchSummary({
    required this.totalPendingBatch,
    required this.totalWipBatch,
    required this.totalCompleteBatch,
  });

  factory _BatchSummary.fromJson(Map<String, dynamic> json) {
    const keys = [
      'total_pending_batch',
      'total_wip_batch',
      'total_complete_batch',
    ];
    for (final key in keys) {
      if (json[key] == null || num.tryParse(json[key].toString()) == null) {
        throw FormatException('Invalid or missing batch count: $key');
      }
    }

    return _BatchSummary(
      totalPendingBatch: _toInt(json['total_pending_batch']),
      totalWipBatch: _toInt(json['total_wip_batch']),
      totalCompleteBatch: _toInt(json['total_complete_batch']),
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
