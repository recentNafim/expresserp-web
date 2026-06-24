// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/shapes/custom_shape_painter.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
//
// class ModuleScreen extends StatelessWidget {
//   const ModuleScreen({
//     super.key,
//     required this.moduleName,
//   });
//   final String moduleName;
//   static const String routePath = "/module-screen";
//   static const String routeName = "module-screen";
//   @override
//   Widget build(BuildContext context) {
//     return ModuleScreenBody(
//       moduleName: moduleName,
//     );
//   }
// }
//
// class ModuleScreenBody extends StatefulWidget {
//   const ModuleScreenBody({
//     super.key,
//     required this.moduleName,
//   });
//   final String moduleName;
//   @override
//   State<ModuleScreenBody> createState() => _ModuleScreenBodyState();
// }
//
// class _ModuleScreenBodyState extends State<ModuleScreenBody> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "modScreen"+widget.moduleName),
//       resizeToAvoidBottomInset: false,
//       body: CustomPaint(
//         painter: CustomShapePainter(),
//         child: Container(
//           padding: const EdgeInsets.symmetric(
//             horizontal: 15,
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               const SizedBox(
//                 height: 20,
//               ),
//               Expanded(
//                 child: BlocBuilder<UserMenuBloc, UserMenuState>(
//                   builder: (context, state) {
//                     if (state is UserMenuSuccess) {
//                       var moduleMenu = state.menuItems
//                           .where(
//                             (element) =>
//                                 element.moduleName == widget.moduleName,
//                           )
//                           .first;
//                       return ListView.separated(
//                         itemCount: moduleMenu.userPmenuItems?.length ?? 0,
//                         separatorBuilder: (context, index) => const SizedBox(
//                           height: 10,
//                         ),
//                         itemBuilder: (context, index) {
//                           var pMenuItem = moduleMenu.userPmenuItems?[index];
//                           return Card(
//                             elevation: 10,
//                             clipBehavior: Clip.antiAlias,
//                             child: ExpansionTile(
//                               title: Text(
//                                 pMenuItem?.menuName ?? "",
//                                 style: textTheme.bodyLarge!.copyWith(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               collapsedShape: const ContinuousRectangleBorder(
//                                 borderRadius: BorderRadius.all(
//                                   Radius.circular(
//                                     10,
//                                   ),
//                                 ),
//                               ),
//                               shape: const ContinuousRectangleBorder(
//                                 borderRadius: BorderRadius.all(
//                                   Radius.circular(10),
//                                 ),
//                               ),
//                               children: <Widget>[
//                                 ...List.generate(
//                                     pMenuItem?.userCmenuItems?.length ?? 0,
//                                     (index) {
//                                   var cMenuItem =
//                                       pMenuItem?.userCmenuItems?[index];
//                                   return OPMSubModuleWidget(
//                                     title: cMenuItem?.menuName ?? "",
//                                     onTap: () {
//                                       context.pushNamed(cMenuItem!.linkAddrs!,
//                                           extra: cMenuItem.menuName ?? "");
//                                     },
//                                   );
//                                 })
//                               ],
//                             ),
//                           );
//                         },
//                       );
//                     }
//                     return Container();
//                   },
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
// class OPMSubModuleWidget extends StatelessWidget {
//   const OPMSubModuleWidget({
//     super.key,
//     required this.title,
//     this.onTap,
//   });
//   final String title;
//   final void Function()? onTap;
//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       title: Text(title),
//       horizontalTitleGap: 0,
//       onTap: onTap,
//       titleTextStyle: textTheme.bodyMedium!.copyWith(
//         fontWeight: FontWeight.w600,
//       ),
//       trailing: const Icon(
//         Icons.keyboard_arrow_right_rounded,
//       ),
//       enableFeedback: true,
//       enabled: true,
//       shape: const ContinuousRectangleBorder(
//         borderRadius: BorderRadius.all(
//           Radius.circular(
//             10,
//           ),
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

class ModuleScreenBody extends StatefulWidget {
  const ModuleScreenBody({
    super.key,
    required this.moduleName,
  });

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
  }) {
    return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: MediaQuery.of(context).viewPadding.top + 105,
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
            top: MediaQuery.of(context).viewPadding.top + 8,
            left: 8,
            right: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {
                    context.pop();
                  },
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.moduleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _safeTextStyle(
                        primaryStyle: Theme.of(context).textTheme.headlineSmall,
                        fallbackStyle: Theme.of(context).textTheme.titleLarge,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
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

  Widget _buildEmptyBody(String message) {
    return Expanded(
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _moduleCardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _moduleBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: _modulePrimary.withOpacity(0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: _safeTextStyle(
              primaryStyle: textTheme.bodyMedium,
              fallbackStyle: Theme.of(context).textTheme.bodyMedium,
              color: _moduleTextDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _moduleBg,
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<UserMenuBloc, UserMenuState>(
        builder: (context, state) {
          if (state is! UserMenuSuccess) {
            return Column(
              children: [
                _buildHeader(),
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: _modulePrimary,
                    ),
                  ),
                ),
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
                      color: _moduleTextDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                    : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 40),
                  itemCount: parentMenus.length,
                  separatorBuilder: (context, index) {
                    return const SizedBox(height: 10);
                  },
                  itemBuilder: (context, index) {
                    final pMenuItem = parentMenus[index];
                    final childMenus = pMenuItem.userCmenuItems ?? [];

                    return _ParentMenuCard(
                      title: pMenuItem.menuName ?? "",
                      optionCount: childMenus.length,
                      children: List.generate(
                        childMenus.length,
                            (childIndex) {
                          final cMenuItem = childMenus[childIndex];

                          return OPMSubModuleWidget(
                            title: cMenuItem.menuName ?? "",
                            onTap: () {
                              final routeName = cMenuItem.linkAddrs;

                              if (routeName == null || routeName.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Route not found"),
                                  ),
                                );
                                return;
                              }

                              context.pushNamed(
                                routeName,
                                extra: cMenuItem.menuName ?? "",
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                )


                // ListView.separated(
                //   padding: const EdgeInsets.fromLTRB(14, 0, 14, 40),
                //   itemCount: parentMenus.length,
                //   separatorBuilder: (context, index) {
                //     return const SizedBox(height: 10);
                //   },
                //   itemBuilder: (context, index) {
                //     final pMenuItem = parentMenus[index];
                //     final childMenus = pMenuItem.userCmenuItems ?? [];
                //
                //     return _ParentMenuCard(
                //       title: pMenuItem.menuName ?? "",
                //       optionCount: childMenus.length,
                //       children: List.generate(
                //         childMenus.length,
                //             (childIndex) {
                //           final cMenuItem = childMenus[childIndex];
                //
                //           return OPMSubModuleWidget(
                //             title: cMenuItem.menuName ?? "",
                //             onTap: () {
                //               final routeName = cMenuItem.linkAddrs;
                //
                //               if (routeName == null ||
                //                   routeName.trim().isEmpty) {
                //                 ScaffoldMessenger.of(context)
                //                     .showSnackBar(
                //                   const SnackBar(
                //                     content: Text("Route not found"),
                //                   ),
                //                 );
                //                 return;
                //               }
                //
                //               context.pushNamed(
                //                 routeName,
                //                 extra: cMenuItem.menuName ?? "",
                //               );
                //             },
                //           );
                //         },
                //       ),
                //     );
                //   },
                // ),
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

    path.lineTo(0, size.height * 0.78);

    path.cubicTo(
      size.width * 0.22,
      size.height * 0.62,
      size.width * 0.55,
      size.height * 0.88,
      size.width,
      size.height * 0.68,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant _ModuleHeaderWaveClipper oldClipper) {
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
      }) {
    return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _moduleCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _moduleBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: _modulePrimary.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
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
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          childrenPadding: children.isEmpty
              ? EdgeInsets.zero
              : const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _safeTextStyle(
              context,
              primaryStyle: textTheme.bodyLarge,
              fallbackStyle: Theme.of(context).textTheme.bodyLarge,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _moduleTextDark,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              "$optionCount ${optionCount == 1 ? "option" : "options"}",
              style: _safeTextStyle(
                context,
                primaryStyle: textTheme.bodySmall,
                fallbackStyle: Theme.of(context).textTheme.bodySmall,
                color: _modulePrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          trailing: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _moduleTextGrey,
            size: 28,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          children: children.isEmpty
              ? [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "No option found",
                  style: _safeTextStyle(
                    context,
                    primaryStyle: textTheme.bodySmall,
                    fallbackStyle: Theme.of(context).textTheme.bodySmall,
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
      }) {
    return (primaryStyle ?? fallbackStyle ?? const TextStyle()).copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: _moduleSoftBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _moduleBorder,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        minLeadingWidth: 0,
        horizontalTitleGap: 0,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 3,
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _safeTextStyle(
            context,
            primaryStyle: textTheme.bodyMedium,
            fallbackStyle: Theme.of(context).textTheme.bodyMedium,
            fontWeight: FontWeight.w700,
            color: _moduleTextDark,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: _moduleTextGrey,
          size: 24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
