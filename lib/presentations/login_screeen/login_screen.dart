// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
//
// class LoginScreen extends StatelessWidget {
//   const LoginScreen({super.key});
//   static const String routePath = "/login-screen";
//   static const String routeName = "login-screen";
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => LoginBloc(getService()),
//       child: const LoginScreenBody(),
//     );
//   }
// }
//
// class LoginScreenBody extends StatefulWidget {
//   const LoginScreenBody({super.key});
//
//   @override
//   State<LoginScreenBody> createState() => _LoginScreenBodyState();
// }
//
// class _LoginScreenBodyState extends State<LoginScreenBody> {
//   TextEditingController staffIDTextController = TextEditingController();
//   TextEditingController passwordTextController = TextEditingController();
//   FocusNode staffIDFocusNode = FocusNode();
//   FocusNode passwordFocusNode = FocusNode();
//   GlobalKey<FormState> formKey = GlobalKey();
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
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             stops: const [0.5, 0.5],
//             colors: [
//               appTheme.primary,
//               appTheme.white,
//             ],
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
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 15,
//                     vertical: 15,
//                   ),
//                   decoration: BoxDecoration(
//                       color: appTheme.white,
//                       borderRadius: BorderRadius.circular(10)),
//                   child: Column(
//                     children: [
//                       Image(
//                         image: AssetImage(ImageConstant.companylogoImg),
//                         height: 60,
//                         width: 120,
//                       ),
//                       Text(
//                         "Login",
//                         style: textTheme.bodyMedium!.copyWith(
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Divider(
//                         indent: 10,
//                         endIndent: 10,
//                         color: appTheme.secondary,
//                       ),
//                       const SizedBox(
//                         height: 25,
//                       ),
//                       Form(
//                         key: formKey,
//                         child: Column(
//                           children: [
//                             CommonTextFieldWidget(
//                               focusNode: staffIDFocusNode,
//                               controller: staffIDTextController,
//                               keyboardType: TextInputType.text,
//                               labelText: "Staff Id",
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return "Please Enter Your Staff ID";
//                                 }
//                                 return null;
//                               },
//                             ),
//                             const SizedBox(
//                               height: 25,
//                             ),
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
//                       const SizedBox(
//                         height: 25,
//                       ),
//                       BlocConsumer<LoginBloc, LoginState>(
//                         listener: (context, state) {
//                           if (state is LoginSuccess) {
//                             context.pushReplacementNamed(
//                                 ModulesDashboardScreen.routeName,
//                                 extra: {
//                                   // "menuItems": state.menuItems,
//                                 });
//                             context.read<LoggedUserInfoCubit>().setLoggedUser(
//                                 userInfoModel: state.userInfoModel);
//                           }
//                           if (state is LoginError) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               CustomSnackBar.errorSnackber(
//                                 message: state.error.toString(),
//                               ),
//                             );
//                           }
//                         },
//                         builder: (context, state) {
//                           return ElevatedButton(
//                             onPressed: () {
//                               if (formKey.currentState!.validate()) {
//                                 context.read<LoginBloc>().add(
//                                       Login(
//                                         staffId: staffIDTextController.text,
//                                         // int.parse(
//                                         //     staffIDTextController.text),
//                                         password: passwordTextController.text,
//                                       ),
//                                     );
//                               }
//                             },
//
//                             child: Text(
//                               state is LoginLoading ? "Logging..." : "Login",
//                               textAlign: TextAlign.center,
//                               style: textTheme.bodyMedium!.copyWith(
//                                 color: appTheme.white,
//                               ),
//                             ),
//                           );
//                         },
//                       )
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
    return BlocProvider(
      create: (context) => LoginBloc(getService()),
      child: const LoginScreenBody(),
    );
  }
}

class LoginScreenBody extends StatefulWidget {
  const LoginScreenBody({super.key});

  @override
  State<LoginScreenBody> createState() => _LoginScreenBodyState();
}

class _LoginScreenBodyState extends State<LoginScreenBody> {
  final TextEditingController staffIDTextController =
  TextEditingController();

  final TextEditingController passwordTextController =
  TextEditingController();

  final FocusNode staffIDFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    staffIDTextController.dispose();
    passwordTextController.dispose();

    staffIDFocusNode.dispose();
    passwordFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;

          // Tablet
          if (width >= 700) {
            return _buildTabletLayout(
              context,
              constraints,
            );
          }

          // Mobile
          return _buildMobileLayout(context);
        },
      ),
    );
  }

  // ============================================================
  // TABLET LAYOUT
  // ============================================================

  // Widget _buildTabletLayout(
  //     BuildContext context,
  //     BoxConstraints screenConstraints,
  //     ) {
  //   // Fixed/bounded card height prevents unbounded Flex error.
  //   //
  //   // Landscape tablet normally gets 540.
  //   // Portrait / taller tablet gets 600.
  //   final double cardHeight =
  //   screenConstraints.maxHeight >= 750 ? 600 : 540;
  //
  //   return Container(
  //     width: double.infinity,
  //     height: double.infinity,
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //         colors: [
  //           appTheme.primary,
  //           appTheme.primary.withValues(alpha: 0.88),
  //           appTheme.white,
  //         ],
  //         stops: const [
  //           0.0,
  //           0.47,
  //           1.0,
  //         ],
  //       ),
  //     ),
  //     child: SafeArea(
  //       child: SingleChildScrollView(
  //         keyboardDismissBehavior:
  //         ScrollViewKeyboardDismissBehavior.onDrag,
  //         padding: const EdgeInsets.symmetric(
  //           horizontal: 35,
  //           vertical: 30,
  //         ),
  //         child: Center(
  //           child: ConstrainedBox(
  //             constraints: const BoxConstraints(
  //               maxWidth: 1050,
  //             ),
  //             child: Material(
  //               elevation: 25,
  //               shadowColor: Colors.black.withValues(
  //                 alpha: 0.22,
  //               ),
  //               borderRadius: BorderRadius.circular(28),
  //               clipBehavior: Clip.antiAlias,
  //               child: SizedBox(
  //                 width: double.infinity,
  //
  //                 // IMPORTANT
  //                 // Finite height fixes the layout issue.
  //                 height: cardHeight,
  //
  //                 child: Row(
  //                   crossAxisAlignment:
  //                   CrossAxisAlignment.stretch,
  //                   children: [
  //                     // Left branding area
  //                     Expanded(
  //                       flex: 5,
  //                       child: _buildTabletLeftSection(),
  //                     ),
  //
  //                     // Right login area
  //                     Expanded(
  //                       flex: 5,
  //                       child: _buildTabletLoginSection(
  //                         context,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildTabletLayout(
      BuildContext context,
      BoxConstraints screenConstraints,
      ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            appTheme.primary,
            appTheme.primary.withValues(alpha: 0.78),
            appTheme.white,
          ],
          stops: const [
            0.0,
            0.45,
            1.0,
          ],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 30,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  // এটা খুব important
                  // পুরো available screen height নেয়
                  // যার কারণে Center আসলেই vertical center করবে
                  minHeight: constraints.maxHeight - 60,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 520,
                    ),
                    child: Material(
                      elevation: 28,
                      shadowColor:
                      Colors.black.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(28),
                      clipBehavior: Clip.antiAlias,
                      child: _buildTabletLoginSection(context),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }




  // ============================================================
  // TABLET LEFT SECTION
  // ============================================================

  Widget _buildTabletLeftSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 38,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            appTheme.primary,
            appTheme.primary.withValues(alpha: 0.78),
          ],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // =====================================================
          // DECORATION CIRCLE - TOP
          // =====================================================

          Positioned(
            right: -95,
            top: -100,
            child: Container(
              height: 240,
              width: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: appTheme.white.withValues(
                  alpha: 0.06,
                ),
              ),
            ),
          ),

          // =====================================================
          // DECORATION CIRCLE - BOTTOM
          // =====================================================

          Positioned(
            left: -100,
            bottom: -120,
            child: Container(
              height: 280,
              width: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: appTheme.white.withValues(
                  alpha: 0.05,
                ),
              ),
            ),
          ),

          // =====================================================
          // CONTENT
          // =====================================================

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: appTheme.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.10,
                      ),
                      blurRadius: 15,
                      offset: const Offset(
                        0,
                        6,
                      ),
                    ),
                  ],
                ),
                child: Image(
                  image: AssetImage(
                    ImageConstant.companylogoImg,
                  ),
                  height: 50,
                  width: 110,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 50),

              Text(
                "Welcome Back!",
                style: TextStyle(
                  color: appTheme.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                "Sign in to access your ERP dashboard and manage your daily operations.",
                style: TextStyle(
                  color: appTheme.white.withValues(
                    alpha: 0.82,
                  ),
                  fontSize: 14,
                  height: 1.55,
                ),
              ),

              const SizedBox(height: 28),

              _buildFeatureItem(
                icon: Icons.dashboard_rounded,
                title: "Unified Dashboard",
              ),

              const SizedBox(height: 14),

              _buildFeatureItem(
                icon: Icons.security_rounded,
                title: "Secure Access",
              ),

              const SizedBox(height: 14),

              _buildFeatureItem(
                icon: Icons.speed_rounded,
                title: "Fast & Reliable",
              ),

              const SizedBox(height: 35),

              Text(
                "PRAN-RFL ERP",
                style: TextStyle(
                  color: appTheme.white.withValues(
                    alpha: 0.55,
                  ),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TABLET FEATURE ITEM
  // ============================================================

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          height: 39,
          width: 39,
          decoration: BoxDecoration(
            color: appTheme.white.withValues(
              alpha: 0.12,
            ),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: appTheme.white,
            size: 20,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: appTheme.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TABLET RIGHT LOGIN SECTION
  // ============================================================

  Widget _buildTabletLoginSection(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      color: appTheme.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 35,
        vertical: 30,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 380,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Login Icon
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: appTheme.primary.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.lock_person_rounded,
                    color: appTheme.primary,
                    size: 29,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                "Login",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade900,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 7),

              // Subtitle
              Text(
                "Enter your credentials to continue",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 30),

              // Login Form
              _buildLoginForm(context),
            ],
          ),
        ),
      ),
    );
  }



  // Widget _buildTabletLoginSection(
  //     BuildContext context,
  //     ) {
  //   return Container(
  //     width: double.infinity,
  //     color: appTheme.white,
  //     padding: const EdgeInsets.symmetric(
  //       horizontal: 45,
  //       vertical: 35,
  //     ),
  //     child: Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       crossAxisAlignment:
  //       CrossAxisAlignment.start,
  //       children: [
  //         // Login icon
  //         Container(
  //           height: 50,
  //           width: 50,
  //           decoration: BoxDecoration(
  //             color: appTheme.primary.withValues(
  //               alpha: 0.10,
  //             ),
  //             borderRadius: BorderRadius.circular(15),
  //           ),
  //           child: Icon(
  //             Icons.lock_person_rounded,
  //             color: appTheme.primary,
  //             size: 27,
  //           ),
  //         ),
  //
  //         const SizedBox(height: 20),
  //
  //         Text(
  //           "Login",
  //           style: TextStyle(
  //             color: Colors.grey.shade900,
  //             fontSize: 29,
  //             fontWeight: FontWeight.w800,
  //           ),
  //         ),
  //
  //         const SizedBox(height: 6),
  //
  //         Text(
  //           "Enter your credentials to continue",
  //           style: TextStyle(
  //             color: Colors.grey.shade600,
  //             fontSize: 13,
  //           ),
  //         ),
  //
  //         const SizedBox(height: 28),
  //
  //         _buildLoginForm(context),
  //       ],
  //     ),
  //   );
  // }

  // ============================================================
  // MOBILE LAYOUT
  // ============================================================

  Widget _buildMobileLayout(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [
            0.45,
            1.0,
          ],
          colors: [
            appTheme.primary,
            appTheme.white,
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 25,
          ),
          child: Center(
            child: Material(
              elevation: 22,
              shadowColor: Colors.black.withValues(
                alpha: 0.20,
              ),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 25,
                ),
                decoration: BoxDecoration(
                  color: appTheme.white,
                  borderRadius: BorderRadius.circular(
                    20,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: appTheme.white,
                        borderRadius:
                        BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(
                              alpha: 0.08,
                            ),
                            blurRadius: 12,
                            offset: const Offset(
                              0,
                              4,
                            ),
                          ),
                        ],
                      ),
                      child: Image(
                        image: AssetImage(
                          ImageConstant.companylogoImg,
                        ),
                        height: 55,
                        width: 120,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "Welcome Back",
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade900,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      "Login to your ERP account",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 28),

                    _buildLoginForm(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // COMMON LOGIN FORM
  // ============================================================

  Widget _buildLoginForm(
      BuildContext context,
      ) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
        CrossAxisAlignment.stretch,
        children: [
          // =====================================================
          // STAFF ID
          // =====================================================

          Text(
            "Staff ID",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),

          const SizedBox(height: 8),

          CommonTextFieldWidget(
            focusNode: staffIDFocusNode,
            controller: staffIDTextController,
            keyboardType: TextInputType.text,
            labelText: "Enter Staff ID",
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return "Please Enter Your Staff ID";
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // =====================================================
          // PASSWORD
          // =====================================================

          Text(
            "Password",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),

          const SizedBox(height: 8),

          CommonTextFieldWidget(
            focusNode: passwordFocusNode,
            controller: passwordTextController,
            keyboardType:
            TextInputType.visiblePassword,
            obscureText: true,
            labelText: "Enter Password",
            validator: (value) {
              if (value == null ||
                  value.isEmpty) {
                return "Please Enter Your Password";
              }

              return null;
            },
          ),

          const SizedBox(height: 28),

          // =====================================================
          // LOGIN BLOC
          // =====================================================

          BlocConsumer<LoginBloc, LoginState>(
            listener: (context, state) {
              if (state is LoginSuccess) {
                // Save logged user before navigation
                context
                    .read<LoggedUserInfoCubit>()
                    .setLoggedUser(
                  userInfoModel:
                  state.userInfoModel,
                );

                context.pushReplacementNamed(
                  ModulesDashboardScreen.routeName,
                  extra: {
                    // "menuItems": state.menuItems,
                  },
                );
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
            },
            builder: (context, state) {
              final bool isLoading =
              state is LoginLoading;

              return SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                    FocusScope.of(context)
                        .unfocus();

                    if (formKey
                        .currentState!
                        .validate()) {
                      context
                          .read<LoginBloc>()
                          .add(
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
                  },
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    appTheme.primary,
                    disabledBackgroundColor:
                    appTheme.primary.withValues(
                      alpha: 0.60,
                    ),
                    foregroundColor:
                    appTheme.white,
                    elevation: 0,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        13,
                      ),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                    height: 21,
                    width: 21,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2.3,
                      color: appTheme.white,
                    ),
                  )
                      : Row(
                    mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [
                      Text(
                        "Login",
                        style: TextStyle(
                          color:
                          appTheme.white,
                          fontSize: 15,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      const SizedBox(width: 8),

                      Icon(
                        Icons
                            .arrow_forward_rounded,
                        size: 19,
                        color:
                        appTheme.white,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 18),

          // =====================================================
          // FOOTER
          // =====================================================

          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: Colors.grey.shade500,
              ),

              const SizedBox(width: 6),

              Text(
                "Secure ERP Login",
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}