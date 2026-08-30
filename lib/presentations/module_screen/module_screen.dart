//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
//
// class ModuleScreen extends StatelessWidget {
//   const ModuleScreen({
//     super.key,
//     required this.moduleName,
//   });
//
//   final String moduleName;
//
//   static const String routePath = "/module-screen";
//   static const String routeName = "module-screen";
//
//   @override
//   Widget build(BuildContext context) {
//     return ModuleScreenBody(
//       moduleName: moduleName,
//     );
//   }
// }
//
// const Color _modulePrimary = Color(0xFF1D4ED8);
// const Color _moduleSecondary = Color(0xFF0EA5E9);
// const Color _moduleBg = Color(0xFFF6F8FC);
// const Color _moduleCardBg = Color(0xFFFFFFFF);
// const Color _moduleSoftBg = Color(0xFFF1F7FF);
// const Color _moduleBorder = Color(0xFFD6E6F8);
// const Color _moduleTextDark = Color(0xFF0F172A);
// const Color _moduleTextGrey = Color(0xFF64748B);
//
// const LinearGradient _moduleHeaderGradient = LinearGradient(
//   begin: Alignment.topLeft,
//   end: Alignment.bottomRight,
//   colors: [
//     _modulePrimary,
//     _moduleSecondary,
//   ],
// );
//
// class ModuleScreenBody extends StatefulWidget {
//   const ModuleScreenBody({
//     super.key,
//     required this.moduleName,
//   });
//
//   final String moduleName;
//
//   @override
//   State<ModuleScreenBody> createState() => _ModuleScreenBodyState();
// }
//
// class _ModuleScreenBodyState extends State<ModuleScreenBody> {
//   TextStyle _safeTextStyle({
//     TextStyle? primaryStyle,
//     TextStyle? fallbackStyle,
//     double? fontSize,
//     FontWeight? fontWeight,
//     Color? color,
//   }) {
//     return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
//       fontSize: fontSize,
//       fontWeight: fontWeight,
//       color: color,
//     );
//   }
//
//   Widget _buildHeader() {
//     return SizedBox(
//       height: MediaQuery.of(context).viewPadding.top + 105,
//       width: double.infinity,
//       child: Stack(
//         children: [
//           Positioned.fill(
//             child: ClipPath(
//               clipper: _ModuleHeaderWaveClipper(),
//               child: Container(
//                 decoration: const BoxDecoration(
//                   gradient: _moduleHeaderGradient,
//                 ),
//               ),
//             ),
//           ),
//           Positioned(
//             top: MediaQuery.of(context).viewPadding.top + 8,
//             left: 8,
//             right: 16,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 IconButton(
//                   onPressed: () {
//                     context.pop();
//                   },
//                   icon: const Icon(
//                     Icons.arrow_back_rounded,
//                     color: Colors.white,
//                     size: 30,
//                   ),
//                 ),
//                 const SizedBox(width: 4),
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.only(top: 8),
//                     child: Text(
//                       widget.moduleName,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: _safeTextStyle(
//                         primaryStyle: Theme.of(context).textTheme.headlineSmall,
//                         fallbackStyle: Theme.of(context).textTheme.titleLarge,
//                         fontSize: 24,
//                         fontWeight: FontWeight.w800,
//                         color: Colors.white,
//                       ),
//                     ),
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
//   Widget _buildEmptyBody(String message) {
//     return Expanded(
//       child: Center(
//         child: Container(
//           margin: const EdgeInsets.symmetric(horizontal: 20),
//           padding: const EdgeInsets.all(18),
//           decoration: BoxDecoration(
//             color: _moduleCardBg,
//             borderRadius: BorderRadius.circular(18),
//             border: Border.all(
//               color: _moduleBorder,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: _modulePrimary.withOpacity(0.06),
//                 blurRadius: 14,
//                 offset: const Offset(0, 5),
//               ),
//             ],
//           ),
//           child: Text(
//             message,
//             textAlign: TextAlign.center,
//             style: _safeTextStyle(
//               primaryStyle: textTheme.bodyMedium,
//               fallbackStyle: Theme.of(context).textTheme.bodyMedium,
//               color: _moduleTextDark,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _moduleBg,
//       resizeToAvoidBottomInset: false,
//       body: BlocBuilder<UserMenuBloc, UserMenuState>(
//         builder: (context, state) {
//           if (state is! UserMenuSuccess) {
//             return Column(
//               children: [
//                 _buildHeader(),
//                 const Expanded(
//                   child: Center(
//                     child: CircularProgressIndicator(
//                       color: _modulePrimary,
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           }
//
//           final moduleMenus = state.menuItems
//               .where(
//                 (element) => element.moduleName == widget.moduleName,
//           )
//               .toList();
//
//           if (moduleMenus.isEmpty) {
//             return Column(
//               children: [
//                 _buildHeader(),
//                 _buildEmptyBody("No menu found"),
//               ],
//             );
//           }
//
//           final moduleMenu = moduleMenus.first;
//           final parentMenus = moduleMenu.userPmenuItems ?? [];
//
//           return Column(
//             children: [
//               _buildHeader(),
//               Expanded(
//                 child: parentMenus.isEmpty
//                     ? Center(
//                   child: Text(
//                     "No menu found",
//                     style: _safeTextStyle(
//                       primaryStyle: textTheme.bodyMedium,
//                       fallbackStyle:
//                       Theme.of(context).textTheme.bodyMedium,
//                       color: _moduleTextDark,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 )
//                     : ListView.separated(
//                   padding: const EdgeInsets.fromLTRB(14, 0, 14, 40),
//                   itemCount: parentMenus.length,
//                   separatorBuilder: (context, index) {
//                     return const SizedBox(height: 10);
//                   },
//                   itemBuilder: (context, index) {
//                     final pMenuItem = parentMenus[index];
//                     final childMenus = pMenuItem.userCmenuItems ?? [];
//
//                     return _ParentMenuCard(
//                       title: pMenuItem.menuName ?? "",
//                       optionCount: childMenus.length,
//                       children: List.generate(
//                         childMenus.length,
//                             (childIndex) {
//                           final cMenuItem = childMenus[childIndex];
//
//                           return OPMSubModuleWidget(
//                             title: cMenuItem.menuName ?? "",
//                             onTap: () {
//                               final routeName = cMenuItem.linkAddrs;
//
//                               if (routeName == null || routeName.trim().isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                     content: Text("Route not found"),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               context.pushNamed(
//                                 routeName,
//                                 extra: cMenuItem.menuName ?? "",
//                               );
//                             },
//                           );
//                         },
//                       ),
//                     );
//                   },
//                 )
//
//
//                 // ListView.separated(
//                 //   padding: const EdgeInsets.fromLTRB(14, 0, 14, 40),
//                 //   itemCount: parentMenus.length,
//                 //   separatorBuilder: (context, index) {
//                 //     return const SizedBox(height: 10);
//                 //   },
//                 //   itemBuilder: (context, index) {
//                 //     final pMenuItem = parentMenus[index];
//                 //     final childMenus = pMenuItem.userCmenuItems ?? [];
//                 //
//                 //     return _ParentMenuCard(
//                 //       title: pMenuItem.menuName ?? "",
//                 //       optionCount: childMenus.length,
//                 //       children: List.generate(
//                 //         childMenus.length,
//                 //             (childIndex) {
//                 //           final cMenuItem = childMenus[childIndex];
//                 //
//                 //           return OPMSubModuleWidget(
//                 //             title: cMenuItem.menuName ?? "",
//                 //             onTap: () {
//                 //               final routeName = cMenuItem.linkAddrs;
//                 //
//                 //               if (routeName == null ||
//                 //                   routeName.trim().isEmpty) {
//                 //                 ScaffoldMessenger.of(context)
//                 //                     .showSnackBar(
//                 //                   const SnackBar(
//                 //                     content: Text("Route not found"),
//                 //                   ),
//                 //                 );
//                 //                 return;
//                 //               }
//                 //
//                 //               context.pushNamed(
//                 //                 routeName,
//                 //                 extra: cMenuItem.menuName ?? "",
//                 //               );
//                 //             },
//                 //           );
//                 //         },
//                 //       ),
//                 //     );
//                 //   },
//                 // ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
//
// class _ModuleHeaderWaveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     final path = Path();
//
//     path.lineTo(0, size.height * 0.78);
//
//     path.cubicTo(
//       size.width * 0.22,
//       size.height * 0.62,
//       size.width * 0.55,
//       size.height * 0.88,
//       size.width,
//       size.height * 0.68,
//     );
//
//     path.lineTo(size.width, 0);
//     path.close();
//
//     return path;
//   }
//
//   @override
//   bool shouldReclip(covariant _ModuleHeaderWaveClipper oldClipper) {
//     return false;
//   }
// }
//
// class _ParentMenuCard extends StatelessWidget {
//   const _ParentMenuCard({
//     required this.title,
//     required this.optionCount,
//     required this.children,
//   });
//
//   final String title;
//   final int optionCount;
//   final List<Widget> children;
//
//   TextStyle _safeTextStyle(
//       BuildContext context, {
//         TextStyle? primaryStyle,
//         TextStyle? fallbackStyle,
//         double? fontSize,
//         FontWeight? fontWeight,
//         Color? color,
//       }) {
//     return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
//       fontSize: fontSize,
//       fontWeight: fontWeight,
//       color: color,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: _moduleCardBg,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(
//           color: _moduleBorder,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: _modulePrimary.withOpacity(0.07),
//             blurRadius: 14,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Theme(
//         data: Theme.of(context).copyWith(
//           dividerColor: Colors.transparent,
//           splashColor: _modulePrimary.withOpacity(0.06),
//           highlightColor: _modulePrimary.withOpacity(0.04),
//         ),
//         child: ExpansionTile(
//           tilePadding: const EdgeInsets.symmetric(
//             horizontal: 16,
//             vertical: 6,
//           ),
//           childrenPadding: children.isEmpty
//               ? EdgeInsets.zero
//               : const EdgeInsets.fromLTRB(12, 0, 12, 12),
//           title: Text(
//             title,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: _safeTextStyle(
//               context,
//               primaryStyle: textTheme.bodyLarge,
//               fallbackStyle: Theme.of(context).textTheme.bodyLarge,
//               fontSize: 16,
//               fontWeight: FontWeight.w800,
//               color: _moduleTextDark,
//             ),
//           ),
//           subtitle: Padding(
//             padding: const EdgeInsets.only(top: 3),
//             child: Text(
//               "$optionCount ${optionCount == 1 ? "option" : "options"}",
//               style: _safeTextStyle(
//                 context,
//                 primaryStyle: textTheme.bodySmall,
//                 fallbackStyle: Theme.of(context).textTheme.bodySmall,
//                 color: _modulePrimary,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//           trailing: const Icon(
//             Icons.keyboard_arrow_down_rounded,
//             color: _moduleTextGrey,
//             size: 28,
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(18),
//           ),
//           collapsedShape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(18),
//           ),
//           children: children.isEmpty
//               ? [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
//               child: Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   "No option found",
//                   style: _safeTextStyle(
//                     context,
//                     primaryStyle: textTheme.bodySmall,
//                     fallbackStyle: Theme.of(context).textTheme.bodySmall,
//                     color: _moduleTextGrey,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ]
//               : children,
//         ),
//       ),
//     );
//   }
// }
//
// class OPMSubModuleWidget extends StatelessWidget {
//   const OPMSubModuleWidget({
//     super.key,
//     required this.title,
//     this.onTap,
//   });
//
//   final String title;
//   final void Function()? onTap;
//
//   TextStyle _safeTextStyle(
//       BuildContext context, {
//         TextStyle? primaryStyle,
//         TextStyle? fallbackStyle,
//         double? fontSize,
//         FontWeight? fontWeight,
//         Color? color,
//       }) {
//     return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
//       fontSize: fontSize,
//       fontWeight: fontWeight,
//       color: color,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(top: 8),
//       decoration: BoxDecoration(
//         color: _moduleSoftBg,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: _moduleBorder,
//         ),
//       ),
//       child: ListTile(
//         onTap: onTap,
//         dense: true,
//         minLeadingWidth: 0,
//         horizontalTitleGap: 0,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 3,
//         ),
//         title: Text(
//           title,
//           maxLines: 2,
//           overflow: TextOverflow.ellipsis,
//           style: _safeTextStyle(
//             context,
//             primaryStyle: textTheme.bodyMedium,
//             fallbackStyle: Theme.of(context).textTheme.bodyMedium,
//             fontWeight: FontWeight.w700,
//             color: _moduleTextDark,
//           ),
//         ),
//         trailing: const Icon(
//           Icons.chevron_right_rounded,
//           color: _moduleTextGrey,
//           size: 24,
//         ),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(14),
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';

class ModuleScreen extends StatelessWidget {
  const ModuleScreen({
    super.key,
    required this.moduleName,
  });

  final String moduleName;

  // IMPORTANT:
  // Existing route contract unchanged.
  static const String routePath = "/module-screen";
  static const String routeName = "module-screen";

  @override
  Widget build(BuildContext context) {
    return ModuleScreenBody(
      moduleName: moduleName,
    );
  }
}

const Color _modulePrimary = Color(0xFF1D4ED8);
const Color _moduleSecondary = Color(0xFF0EA5E9);
const Color _moduleBg = Color(0xFFF6F8FC);
const Color _moduleCardBg = Color(0xFFFFFFFF);
const Color _moduleSoftBg = Color(0xFFF1F7FF);
const Color _moduleBorder = Color(0xFFD6E6F8);
const Color _moduleTextDark = Color(0xFF0F172A);
const Color _moduleTextGrey = Color(0xFF64748B);

const LinearGradient _moduleHeaderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    _modulePrimary,
    _moduleSecondary,
  ],
);

/// ===============================================================
/// RESPONSIVE SIZING
/// ===============================================================
///
/// Mobile:
///   - Compact text / icon / spacing
///
/// Tablet:
///   - Larger text / icon / spacing
///
/// Device type is detected using shortestSide.
/// shortestSide >= 600 => Tablet
///
class _ModuleResponsive {
  const _ModuleResponsive({
    required this.scale,
    required this.textScale,
    required this.isTablet,
    required this.screenWidth,
    required this.screenHeight,
  });

  final double scale;
  final double textScale;
  final bool isTablet;
  final double screenWidth;
  final double screenHeight;

  factory _ModuleResponsive.of(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double shortestSide = size.shortestSide;

    final bool isTablet = shortestSide >= 600;

    final double scale = isTablet
        ? (shortestSide / 600).clamp(1.08, 1.35).toDouble()
        : (shortestSide / 390).clamp(0.90, 1.08).toDouble();

    final double textScale = isTablet
        ? (shortestSide / 600).clamp(1.12, 1.42).toDouble()
        : (shortestSide / 390).clamp(0.94, 1.08).toDouble();

    return _ModuleResponsive(
      scale: scale,
      textScale: textScale,
      isTablet: isTablet,
      screenWidth: size.width,
      screenHeight: size.height,
    );
  }

  double size(double value) => value * scale;

  double font(double value) => value * textScale;

  double get horizontalPadding {
    if (isTablet) {
      return (screenWidth * 0.035).clamp(18.0, 34.0).toDouble();
    }

    return (screenWidth * 0.036).clamp(12.0, 18.0).toDouble();
  }

  double get listBottomPadding => isTablet ? size(44) : size(40);

  double get contentMaxWidth {
    if (!isTablet) {
      return screenWidth;
    }

    // Tablet landscape-এ menu card অতিরিক্ত stretch হওয়া আটকায়।
    if (screenWidth >= 1200) return 1050;
    if (screenWidth >= 900) return screenWidth * 0.92;

    return screenWidth;
  }
}

class ModuleScreenBody extends StatefulWidget {
  const ModuleScreenBody({
    super.key,
    required this.moduleName,
  });

  // Existing input parameter unchanged.
  final String moduleName;

  @override
  State<ModuleScreenBody> createState() => _ModuleScreenBodyState();
}

class _ModuleScreenBodyState extends State<ModuleScreenBody> {
  TextStyle _safeTextStyle({
    TextStyle? primaryStyle,
    TextStyle? fallbackStyle,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  Widget _buildHeader() {
    final responsive = _ModuleResponsive.of(context);
    final double safeTop = MediaQuery.paddingOf(context).top;

    final double headerBodyHeight =
    responsive.isTablet ? responsive.size(118) : responsive.size(105);

    return SizedBox(
      height: safeTop + headerBodyHeight,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _ModuleHeaderWaveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: _moduleHeaderGradient,
                ),
              ),
            ),
          ),
          Positioned(
            top: safeTop + responsive.size(7),
            left: responsive.size(6),
            right: responsive.horizontalPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: responsive.size(48),
                  height: responsive.size(48),
                  child: IconButton(
                    tooltip: "Back",
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      context.pop();
                    },
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: responsive.size(30),
                    ),
                  ),
                ),
                SizedBox(width: responsive.size(4)),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: responsive.size(9),
                    ),
                    child: Text(
                      widget.moduleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _safeTextStyle(
                        primaryStyle:
                        Theme.of(context).textTheme.headlineSmall,
                        fallbackStyle: Theme.of(context).textTheme.titleLarge,
                        fontSize: responsive.font(24),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingBody() {
    final responsive = _ModuleResponsive.of(context);

    return Expanded(
      child: Center(
        child: SizedBox(
          height: responsive.size(36),
          width: responsive.size(36),
          child: CircularProgressIndicator(
            color: _modulePrimary,
            strokeWidth: responsive.size(3),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyBody(String message) {
    final responsive = _ModuleResponsive.of(context);

    return Expanded(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.isTablet ? 600 : double.infinity,
          ),
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: responsive.horizontalPadding,
            ),
            padding: EdgeInsets.all(
              responsive.size(18),
            ),
            decoration: BoxDecoration(
              color: _moduleCardBg,
              borderRadius: BorderRadius.circular(
                responsive.size(18),
              ),
              border: Border.all(
                color: _moduleBorder,
                width: responsive.size(1),
              ),
              boxShadow: [
                BoxShadow(
                  color: _modulePrimary.withOpacity(0.06),
                  blurRadius: responsive.size(14),
                  offset: Offset(
                    0,
                    responsive.size(5),
                  ),
                ),
              ],
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: _safeTextStyle(
                primaryStyle: textTheme.bodyMedium,
                fallbackStyle: Theme.of(context).textTheme.bodyMedium,
                fontSize: responsive.font(14),
                color: _moduleTextDark,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showRouteNotFound() {
    final responsive = _ModuleResponsive.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Route not found",
          style: TextStyle(
            fontSize: responsive.font(13),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = _ModuleResponsive.of(context);

    return Scaffold(
      backgroundColor: _moduleBg,
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<UserMenuBloc, UserMenuState>(
        builder: (context, state) {
          if (state is! UserMenuSuccess) {
            return Column(
              children: [
                _buildHeader(),
                _buildLoadingBody(),
              ],
            );
          }

          final moduleMenus = state.menuItems
              .where(
                (element) => element.moduleName == widget.moduleName,
          )
              .toList();

          if (moduleMenus.isEmpty) {
            return Column(
              children: [
                _buildHeader(),
                _buildEmptyBody("No menu found"),
              ],
            );
          }

          final moduleMenu = moduleMenus.first;
          final parentMenus = moduleMenu.userPmenuItems ?? [];

          return Column(
            children: [
              _buildHeader(),
              Expanded(
                child: parentMenus.isEmpty
                    ? Center(
                  child: Text(
                    "No menu found",
                    style: _safeTextStyle(
                      primaryStyle: textTheme.bodyMedium,
                      fallbackStyle:
                      Theme.of(context).textTheme.bodyMedium,
                      fontSize: responsive.font(14),
                      color: _moduleTextDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                    : Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: responsive.contentMaxWidth,
                    ),
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        responsive.horizontalPadding,
                        responsive.size(2),
                        responsive.horizontalPadding,
                        responsive.listBottomPadding,
                      ),
                      itemCount: parentMenus.length,
                      separatorBuilder: (context, index) {
                        return SizedBox(
                          height: responsive.size(10),
                        );
                      },
                      itemBuilder: (context, index) {
                        final pMenuItem = parentMenus[index];
                        final childMenus =
                            pMenuItem.userCmenuItems ?? [];

                        return _ParentMenuCard(
                          title: pMenuItem.menuName ?? "",
                          optionCount: childMenus.length,
                          children: List.generate(
                            childMenus.length,
                                (childIndex) {
                              final cMenuItem =
                              childMenus[childIndex];

                              return OPMSubModuleWidget(
                                title: cMenuItem.menuName ?? "",
                                onTap: () {
                                  final routeName =
                                      cMenuItem.linkAddrs;

                                  if (routeName == null ||
                                      routeName.trim().isEmpty) {
                                    _showRouteNotFound();
                                    return;
                                  }

                                  // IMPORTANT:
                                  // Existing navigation input unchanged.
                                  context.pushNamed(
                                    routeName,
                                    extra:
                                    cMenuItem.menuName ?? "",
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModuleHeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(
      0,
      size.height * 0.78,
    );

    path.cubicTo(
      size.width * 0.22,
      size.height * 0.62,
      size.width * 0.55,
      size.height * 0.88,
      size.width,
      size.height * 0.68,
    );

    path.lineTo(
      size.width,
      0,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(
      covariant _ModuleHeaderWaveClipper oldClipper,
      ) {
    return false;
  }
}

class _ParentMenuCard extends StatelessWidget {
  const _ParentMenuCard({
    required this.title,
    required this.optionCount,
    required this.children,
  });

  final String title;
  final int optionCount;
  final List<Widget> children;

  TextStyle _safeTextStyle(
      BuildContext context, {
        TextStyle? primaryStyle,
        TextStyle? fallbackStyle,
        double? fontSize,
        FontWeight? fontWeight,
        Color? color,
        double? height,
      }) {
    return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = _ModuleResponsive.of(context);

    return Container(
      decoration: BoxDecoration(
        color: _moduleCardBg,
        borderRadius: BorderRadius.circular(
          responsive.size(18),
        ),
        border: Border.all(
          color: _moduleBorder,
          width: responsive.size(1),
        ),
        boxShadow: [
          BoxShadow(
            color: _modulePrimary.withOpacity(0.07),
            blurRadius: responsive.size(14),
            offset: Offset(
              0,
              responsive.size(5),
            ),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: _modulePrimary.withOpacity(0.06),
          highlightColor: _modulePrimary.withOpacity(0.04),
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(
            horizontal: responsive.size(16),
            vertical: responsive.size(6),
          ),
          childrenPadding: children.isEmpty
              ? EdgeInsets.zero
              : EdgeInsets.fromLTRB(
            responsive.size(12),
            0,
            responsive.size(12),
            responsive.size(12),
          ),
          title: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _safeTextStyle(
              context,
              primaryStyle: textTheme.bodyLarge,
              fallbackStyle: Theme.of(context).textTheme.bodyLarge,
              fontSize: responsive.font(16),
              fontWeight: FontWeight.w800,
              color: _moduleTextDark,
              height: 1.18,
            ),
          ),
          subtitle: Padding(
            padding: EdgeInsets.only(
              top: responsive.size(3),
            ),
            child: Text(
              "$optionCount ${optionCount == 1 ? "option" : "options"}",
              style: _safeTextStyle(
                context,
                primaryStyle: textTheme.bodySmall,
                fallbackStyle: Theme.of(context).textTheme.bodySmall,
                fontSize: responsive.font(12),
                color: _modulePrimary,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ),
          trailing: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _moduleTextGrey,
            size: responsive.size(28),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              responsive.size(18),
            ),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              responsive.size(18),
            ),
          ),
          children: children.isEmpty
              ? [
            Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.size(16),
                0,
                responsive.size(16),
                responsive.size(14),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "No option found",
                  style: _safeTextStyle(
                    context,
                    primaryStyle: textTheme.bodySmall,
                    fallbackStyle:
                    Theme.of(context).textTheme.bodySmall,
                    fontSize: responsive.font(12),
                    color: _moduleTextGrey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ]
              : children,
        ),
      ),
    );
  }
}

class OPMSubModuleWidget extends StatelessWidget {
  const OPMSubModuleWidget({
    super.key,
    required this.title,
    this.onTap,
  });

  final String title;
  final void Function()? onTap;

  TextStyle _safeTextStyle(
      BuildContext context, {
        TextStyle? primaryStyle,
        TextStyle? fallbackStyle,
        double? fontSize,
        FontWeight? fontWeight,
        Color? color,
        double? height,
      }) {
    return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = _ModuleResponsive.of(context);

    return Container(
      margin: EdgeInsets.only(
        top: responsive.size(8),
      ),
      decoration: BoxDecoration(
        color: _moduleSoftBg,
        borderRadius: BorderRadius.circular(
          responsive.size(14),
        ),
        border: Border.all(
          color: _moduleBorder,
          width: responsive.size(1),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        minLeadingWidth: 0,
        horizontalTitleGap: 0,
        contentPadding: EdgeInsets.symmetric(
          horizontal: responsive.size(14),
          vertical: responsive.size(4),
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _safeTextStyle(
            context,
            primaryStyle: textTheme.bodyMedium,
            fallbackStyle: Theme.of(context).textTheme.bodyMedium,
            fontSize: responsive.font(14),
            fontWeight: FontWeight.w700,
            color: _moduleTextDark,
            height: 1.18,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: _moduleTextGrey,
          size: responsive.size(24),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            responsive.size(14),
          ),
        ),
      ),
    );
  }
}

