// //
// //
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:go_router/go_router.dart';
// //
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// // import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/core/utils/image_constant.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
// //
// // class LoginScreen extends StatelessWidget {
// //   const LoginScreen({super.key});
// //
// //   static const String routePath = "/login-screen";
// //   static const String routeName = "login-screen";
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocProvider(
// //       create: (context) => LoginBloc(getService()),
// //       child: const LoginScreenBody(),
// //     );
// //   }
// // }
// //
// // class LoginScreenBody extends StatefulWidget {
// //   const LoginScreenBody({super.key});
// //
// //   @override
// //   State<LoginScreenBody> createState() => _LoginScreenBodyState();
// // }
// //
// // class _LoginScreenBodyState extends State<LoginScreenBody> {
// //   final TextEditingController staffIDTextController =
// //   TextEditingController();
// //
// //   final TextEditingController passwordTextController =
// //   TextEditingController();
// //
// //   final FocusNode staffIDFocusNode = FocusNode();
// //   final FocusNode passwordFocusNode = FocusNode();
// //
// //   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
// //
// //   @override
// //   void dispose() {
// //     staffIDTextController.dispose();
// //     passwordTextController.dispose();
// //
// //     staffIDFocusNode.dispose();
// //     passwordFocusNode.dispose();
// //
// //     super.dispose();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       resizeToAvoidBottomInset: true,
// //       body: LayoutBuilder(
// //         builder: (context, constraints) {
// //           final double width = constraints.maxWidth;
// //
// //           // Tablet
// //           if (width >= 700) {
// //             return _buildTabletLayout(
// //               context,
// //               constraints,
// //             );
// //           }
// //
// //           // Mobile
// //           return _buildMobileLayout(context);
// //         },
// //       ),
// //     );
// //   }
// //
// //   // ============================================================
// //   // TABLET LAYOUT
// //   // ============================================================
// //
// //   // Widget _buildTabletLayout(
// //   //     BuildContext context,
// //   //     BoxConstraints screenConstraints,
// //   //     ) {
// //   //   // Fixed/bounded card height prevents unbounded Flex error.
// //   //   //
// //   //   // Landscape tablet normally gets 540.
// //   //   // Portrait / taller tablet gets 600.
// //   //   final double cardHeight =
// //   //   screenConstraints.maxHeight >= 750 ? 600 : 540;
// //   //
// //   //   return Container(
// //   //     width: double.infinity,
// //   //     height: double.infinity,
// //   //     decoration: BoxDecoration(
// //   //       gradient: LinearGradient(
// //   //         begin: Alignment.topLeft,
// //   //         end: Alignment.bottomRight,
// //   //         colors: [
// //   //           appTheme.primary,
// //   //           appTheme.primary.withValues(alpha: 0.88),
// //   //           appTheme.white,
// //   //         ],
// //   //         stops: const [
// //   //           0.0,
// //   //           0.47,
// //   //           1.0,
// //   //         ],
// //   //       ),
// //   //     ),
// //   //     child: SafeArea(
// //   //       child: SingleChildScrollView(
// //   //         keyboardDismissBehavior:
// //   //         ScrollViewKeyboardDismissBehavior.onDrag,
// //   //         padding: const EdgeInsets.symmetric(
// //   //           horizontal: 35,
// //   //           vertical: 30,
// //   //         ),
// //   //         child: Center(
// //   //           child: ConstrainedBox(
// //   //             constraints: const BoxConstraints(
// //   //               maxWidth: 1050,
// //   //             ),
// //   //             child: Material(
// //   //               elevation: 25,
// //   //               shadowColor: Colors.black.withValues(
// //   //                 alpha: 0.22,
// //   //               ),
// //   //               borderRadius: BorderRadius.circular(28),
// //   //               clipBehavior: Clip.antiAlias,
// //   //               child: SizedBox(
// //   //                 width: double.infinity,
// //   //
// //   //                 // IMPORTANT
// //   //                 // Finite height fixes the layout issue.
// //   //                 height: cardHeight,
// //   //
// //   //                 child: Row(
// //   //                   crossAxisAlignment:
// //   //                   CrossAxisAlignment.stretch,
// //   //                   children: [
// //   //                     // Left branding area
// //   //                     Expanded(
// //   //                       flex: 5,
// //   //                       child: _buildTabletLeftSection(),
// //   //                     ),
// //   //
// //   //                     // Right login area
// //   //                     Expanded(
// //   //                       flex: 5,
// //   //                       child: _buildTabletLoginSection(
// //   //                         context,
// //   //                       ),
// //   //                     ),
// //   //                   ],
// //   //                 ),
// //   //               ),
// //   //             ),
// //   //           ),
// //   //         ),
// //   //       ),
// //   //     ),
// //   //   );
// //   // }
// //
// //   Widget _buildTabletLayout(
// //       BuildContext context,
// //       BoxConstraints screenConstraints,
// //       ) {
// //     return Container(
// //       width: double.infinity,
// //       height: double.infinity,
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //           colors: [
// //             appTheme.primary,
// //             appTheme.primary.withValues(alpha: 0.78),
// //             appTheme.white,
// //           ],
// //           stops: const [
// //             0.0,
// //             0.45,
// //             1.0,
// //           ],
// //         ),
// //       ),
// //       child: SafeArea(
// //         child: LayoutBuilder(
// //           builder: (context, constraints) {
// //             return SingleChildScrollView(
// //               keyboardDismissBehavior:
// //               ScrollViewKeyboardDismissBehavior.onDrag,
// //               padding: const EdgeInsets.symmetric(
// //                 horizontal: 30,
// //                 vertical: 30,
// //               ),
// //               child: ConstrainedBox(
// //                 constraints: BoxConstraints(
// //                   // এটা খুব important
// //                   // পুরো available screen height নেয়
// //                   // যার কারণে Center আসলেই vertical center করবে
// //                   minHeight: constraints.maxHeight - 60,
// //                 ),
// //                 child: Center(
// //                   child: ConstrainedBox(
// //                     constraints: const BoxConstraints(
// //                       maxWidth: 520,
// //                     ),
// //                     child: Material(
// //                       elevation: 28,
// //                       shadowColor:
// //                       Colors.black.withValues(alpha: 0.20),
// //                       borderRadius: BorderRadius.circular(28),
// //                       clipBehavior: Clip.antiAlias,
// //                       child: _buildTabletLoginSection(context),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             );
// //           },
// //         ),
// //       ),
// //     );
// //   }
// //
// //
// //
// //
// //   // ============================================================
// //   // TABLET LEFT SECTION
// //   // ============================================================
// //
// //   Widget _buildTabletLeftSection() {
// //     return Container(
// //       width: double.infinity,
// //       padding: const EdgeInsets.symmetric(
// //         horizontal: 38,
// //         vertical: 35,
// //       ),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //           colors: [
// //             appTheme.primary,
// //             appTheme.primary.withValues(alpha: 0.78),
// //           ],
// //         ),
// //       ),
// //       child: Stack(
// //         clipBehavior: Clip.hardEdge,
// //         children: [
// //           // =====================================================
// //           // DECORATION CIRCLE - TOP
// //           // =====================================================
// //
// //           Positioned(
// //             right: -95,
// //             top: -100,
// //             child: Container(
// //               height: 240,
// //               width: 240,
// //               decoration: BoxDecoration(
// //                 shape: BoxShape.circle,
// //                 color: appTheme.white.withValues(
// //                   alpha: 0.06,
// //                 ),
// //               ),
// //             ),
// //           ),
// //
// //           // =====================================================
// //           // DECORATION CIRCLE - BOTTOM
// //           // =====================================================
// //
// //           Positioned(
// //             left: -100,
// //             bottom: -120,
// //             child: Container(
// //               height: 280,
// //               width: 280,
// //               decoration: BoxDecoration(
// //                 shape: BoxShape.circle,
// //                 color: appTheme.white.withValues(
// //                   alpha: 0.05,
// //                 ),
// //               ),
// //             ),
// //           ),
// //
// //           // =====================================================
// //           // CONTENT
// //           // =====================================================
// //
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               // Logo
// //               Container(
// //                 padding: const EdgeInsets.symmetric(
// //                   horizontal: 18,
// //                   vertical: 12,
// //                 ),
// //                 decoration: BoxDecoration(
// //                   color: appTheme.white,
// //                   borderRadius: BorderRadius.circular(16),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: Colors.black.withValues(
// //                         alpha: 0.10,
// //                       ),
// //                       blurRadius: 15,
// //                       offset: const Offset(
// //                         0,
// //                         6,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 child: Image(
// //                   image: AssetImage(
// //                     ImageConstant.companylogoImg,
// //                   ),
// //                   height: 50,
// //                   width: 110,
// //                   fit: BoxFit.contain,
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 50),
// //
// //               Text(
// //                 "Welcome Back!",
// //                 style: TextStyle(
// //                   color: appTheme.white,
// //                   fontSize: 30,
// //                   fontWeight: FontWeight.w800,
// //                   height: 1.15,
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 12),
// //
// //               Text(
// //                 "Sign in to access your ERP dashboard and manage your daily operations.",
// //                 style: TextStyle(
// //                   color: appTheme.white.withValues(
// //                     alpha: 0.82,
// //                   ),
// //                   fontSize: 14,
// //                   height: 1.55,
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 28),
// //
// //               _buildFeatureItem(
// //                 icon: Icons.dashboard_rounded,
// //                 title: "Unified Dashboard",
// //               ),
// //
// //               const SizedBox(height: 14),
// //
// //               _buildFeatureItem(
// //                 icon: Icons.security_rounded,
// //                 title: "Secure Access",
// //               ),
// //
// //               const SizedBox(height: 14),
// //
// //               _buildFeatureItem(
// //                 icon: Icons.speed_rounded,
// //                 title: "Fast & Reliable",
// //               ),
// //
// //               const SizedBox(height: 35),
// //
// //               Text(
// //                 "PRAN-RFL ERP",
// //                 style: TextStyle(
// //                   color: appTheme.white.withValues(
// //                     alpha: 0.55,
// //                   ),
// //                   fontSize: 11,
// //                   fontWeight: FontWeight.w700,
// //                   letterSpacing: 1.5,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // ============================================================
// //   // TABLET FEATURE ITEM
// //   // ============================================================
// //
// //   Widget _buildFeatureItem({
// //     required IconData icon,
// //     required String title,
// //   }) {
// //     return Row(
// //       children: [
// //         Container(
// //           height: 39,
// //           width: 39,
// //           decoration: BoxDecoration(
// //             color: appTheme.white.withValues(
// //               alpha: 0.12,
// //             ),
// //             borderRadius: BorderRadius.circular(11),
// //           ),
// //           child: Icon(
// //             icon,
// //             color: appTheme.white,
// //             size: 20,
// //           ),
// //         ),
// //
// //         const SizedBox(width: 13),
// //
// //         Expanded(
// //           child: Text(
// //             title,
// //             maxLines: 1,
// //             overflow: TextOverflow.ellipsis,
// //             style: TextStyle(
// //               color: appTheme.white,
// //               fontSize: 14,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   // ============================================================
// //   // TABLET RIGHT LOGIN SECTION
// //   // ============================================================
// //
// //   Widget _buildTabletLoginSection(
// //       BuildContext context,
// //       ) {
// //     return Container(
// //       width: double.infinity,
// //       color: appTheme.white,
// //       padding: const EdgeInsets.symmetric(
// //         horizontal: 35,
// //         vertical: 30,
// //       ),
// //       child: Center(
// //         child: ConstrainedBox(
// //           constraints: const BoxConstraints(
// //             maxWidth: 380,
// //           ),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             crossAxisAlignment: CrossAxisAlignment.stretch,
// //             children: [
// //               // Login Icon
// //               Align(
// //                 alignment: Alignment.center,
// //                 child: Container(
// //                   height: 55,
// //                   width: 55,
// //                   decoration: BoxDecoration(
// //                     color: appTheme.primary.withValues(
// //                       alpha: 0.10,
// //                     ),
// //                     borderRadius: BorderRadius.circular(16),
// //                   ),
// //                   child: Icon(
// //                     Icons.lock_person_rounded,
// //                     color: appTheme.primary,
// //                     size: 29,
// //                   ),
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 20),
// //
// //               // Title
// //               Text(
// //                 "Login",
// //                 textAlign: TextAlign.center,
// //                 style: TextStyle(
// //                   color: Colors.grey.shade900,
// //                   fontSize: 30,
// //                   fontWeight: FontWeight.w800,
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 7),
// //
// //               // Subtitle
// //               Text(
// //                 "Enter your credentials to continue",
// //                 textAlign: TextAlign.center,
// //                 style: TextStyle(
// //                   color: Colors.grey.shade600,
// //                   fontSize: 13,
// //                 ),
// //               ),
// //
// //               const SizedBox(height: 30),
// //
// //               // Login Form
// //               _buildLoginForm(context),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //
// //
// //   // Widget _buildTabletLoginSection(
// //   //     BuildContext context,
// //   //     ) {
// //   //   return Container(
// //   //     width: double.infinity,
// //   //     color: appTheme.white,
// //   //     padding: const EdgeInsets.symmetric(
// //   //       horizontal: 45,
// //   //       vertical: 35,
// //   //     ),
// //   //     child: Column(
// //   //       mainAxisAlignment: MainAxisAlignment.center,
// //   //       crossAxisAlignment:
// //   //       CrossAxisAlignment.start,
// //   //       children: [
// //   //         // Login icon
// //   //         Container(
// //   //           height: 50,
// //   //           width: 50,
// //   //           decoration: BoxDecoration(
// //   //             color: appTheme.primary.withValues(
// //   //               alpha: 0.10,
// //   //             ),
// //   //             borderRadius: BorderRadius.circular(15),
// //   //           ),
// //   //           child: Icon(
// //   //             Icons.lock_person_rounded,
// //   //             color: appTheme.primary,
// //   //             size: 27,
// //   //           ),
// //   //         ),
// //   //
// //   //         const SizedBox(height: 20),
// //   //
// //   //         Text(
// //   //           "Login",
// //   //           style: TextStyle(
// //   //             color: Colors.grey.shade900,
// //   //             fontSize: 29,
// //   //             fontWeight: FontWeight.w800,
// //   //           ),
// //   //         ),
// //   //
// //   //         const SizedBox(height: 6),
// //   //
// //   //         Text(
// //   //           "Enter your credentials to continue",
// //   //           style: TextStyle(
// //   //             color: Colors.grey.shade600,
// //   //             fontSize: 13,
// //   //           ),
// //   //         ),
// //   //
// //   //         const SizedBox(height: 28),
// //   //
// //   //         _buildLoginForm(context),
// //   //       ],
// //   //     ),
// //   //   );
// //   // }
// //
// //   // ============================================================
// //   // MOBILE LAYOUT
// //   // ============================================================
// //
// //   Widget _buildMobileLayout(
// //       BuildContext context,
// //       ) {
// //     return Container(
// //       width: double.infinity,
// //       height: double.infinity,
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           begin: Alignment.topCenter,
// //           end: Alignment.bottomCenter,
// //           stops: const [
// //             0.45,
// //             1.0,
// //           ],
// //           colors: [
// //             appTheme.primary,
// //             appTheme.white,
// //           ],
// //         ),
// //       ),
// //       child: SafeArea(
// //         child: SingleChildScrollView(
// //           keyboardDismissBehavior:
// //           ScrollViewKeyboardDismissBehavior.onDrag,
// //           padding: const EdgeInsets.symmetric(
// //             horizontal: 18,
// //             vertical: 25,
// //           ),
// //           child: Center(
// //             child: Material(
// //               elevation: 22,
// //               shadowColor: Colors.black.withValues(
// //                 alpha: 0.20,
// //               ),
// //               borderRadius: BorderRadius.circular(20),
// //               child: Container(
// //                 width: double.infinity,
// //                 padding: const EdgeInsets.symmetric(
// //                   horizontal: 22,
// //                   vertical: 25,
// //                 ),
// //                 decoration: BoxDecoration(
// //                   color: appTheme.white,
// //                   borderRadius: BorderRadius.circular(
// //                     20,
// //                   ),
// //                 ),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     Container(
// //                       padding: const EdgeInsets.symmetric(
// //                         horizontal: 18,
// //                         vertical: 10,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: appTheme.white,
// //                         borderRadius:
// //                         BorderRadius.circular(15),
// //                         boxShadow: [
// //                           BoxShadow(
// //                             color: Colors.black
// //                                 .withValues(
// //                               alpha: 0.08,
// //                             ),
// //                             blurRadius: 12,
// //                             offset: const Offset(
// //                               0,
// //                               4,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       child: Image(
// //                         image: AssetImage(
// //                           ImageConstant.companylogoImg,
// //                         ),
// //                         height: 55,
// //                         width: 120,
// //                         fit: BoxFit.contain,
// //                       ),
// //                     ),
// //
// //                     const SizedBox(height: 20),
// //
// //                     Text(
// //                       "Welcome Back",
// //                       style: TextStyle(
// //                         fontSize: 25,
// //                         fontWeight: FontWeight.w800,
// //                         color: Colors.grey.shade900,
// //                       ),
// //                     ),
// //
// //                     const SizedBox(height: 5),
// //
// //                     Text(
// //                       "Login to your ERP account",
// //                       style: TextStyle(
// //                         fontSize: 13,
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //
// //                     const SizedBox(height: 28),
// //
// //                     _buildLoginForm(context),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   // ============================================================
// //   // COMMON LOGIN FORM
// //   // ============================================================
// //
// //   Widget _buildLoginForm(
// //       BuildContext context,
// //       ) {
// //     return Form(
// //       key: formKey,
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment:
// //         CrossAxisAlignment.stretch,
// //         children: [
// //           // =====================================================
// //           // STAFF ID
// //           // =====================================================
// //
// //           Text(
// //             "Staff ID",
// //             style: TextStyle(
// //               fontSize: 13,
// //               fontWeight: FontWeight.w600,
// //               color: Colors.grey.shade800,
// //             ),
// //           ),
// //
// //           const SizedBox(height: 8),
// //
// //           CommonTextFieldWidget(
// //             focusNode: staffIDFocusNode,
// //             controller: staffIDTextController,
// //             keyboardType: TextInputType.text,
// //             labelText: "Enter Staff ID",
// //             validator: (value) {
// //               if (value == null ||
// //                   value.trim().isEmpty) {
// //                 return "Please Enter Your Staff ID";
// //               }
// //
// //               return null;
// //             },
// //           ),
// //
// //           const SizedBox(height: 20),
// //
// //           // =====================================================
// //           // PASSWORD
// //           // =====================================================
// //
// //           Text(
// //             "Password",
// //             style: TextStyle(
// //               fontSize: 13,
// //               fontWeight: FontWeight.w600,
// //               color: Colors.grey.shade800,
// //             ),
// //           ),
// //
// //           const SizedBox(height: 8),
// //
// //           CommonTextFieldWidget(
// //             focusNode: passwordFocusNode,
// //             controller: passwordTextController,
// //             keyboardType:
// //             TextInputType.visiblePassword,
// //             obscureText: true,
// //             labelText: "Enter Password",
// //             validator: (value) {
// //               if (value == null ||
// //                   value.isEmpty) {
// //                 return "Please Enter Your Password";
// //               }
// //
// //               return null;
// //             },
// //           ),
// //
// //           const SizedBox(height: 28),
// //
// //           // =====================================================
// //           // LOGIN BLOC
// //           // =====================================================
// //
// //           BlocConsumer<LoginBloc, LoginState>(
// //             listener: (context, state) {
// //               if (state is LoginSuccess) {
// //                 // Save logged user before navigation
// //                 context
// //                     .read<LoggedUserInfoCubit>()
// //                     .setLoggedUser(
// //                   userInfoModel:
// //                   state.userInfoModel,
// //                 );
// //
// //                 context.pushReplacementNamed(
// //                   ModulesDashboardScreen.routeName,
// //                   extra: {
// //                     // "menuItems": state.menuItems,
// //                   },
// //                 );
// //               }
// //
// //               if (state is LoginError) {
// //                 ScaffoldMessenger.of(context)
// //                     .showSnackBar(
// //                   CustomSnackBar.errorSnackber(
// //                     message:
// //                     state.error.toString(),
// //                   ),
// //                 );
// //               }
// //             },
// //             builder: (context, state) {
// //               final bool isLoading =
// //               state is LoginLoading;
// //
// //               return SizedBox(
// //                 height: 50,
// //                 width: double.infinity,
// //                 child: ElevatedButton(
// //                   onPressed: isLoading
// //                       ? null
// //                       : () {
// //                     FocusScope.of(context)
// //                         .unfocus();
// //
// //                     if (formKey
// //                         .currentState!
// //                         .validate()) {
// //                       context
// //                           .read<LoginBloc>()
// //                           .add(
// //                         Login(
// //                           staffId:
// //                           staffIDTextController
// //                               .text
// //                               .trim(),
// //                           password:
// //                           passwordTextController
// //                               .text,
// //                         ),
// //                       );
// //                     }
// //                   },
// //                   style:
// //                   ElevatedButton.styleFrom(
// //                     backgroundColor:
// //                     appTheme.primary,
// //                     disabledBackgroundColor:
// //                     appTheme.primary.withValues(
// //                       alpha: 0.60,
// //                     ),
// //                     foregroundColor:
// //                     appTheme.white,
// //                     elevation: 0,
// //                     shape:
// //                     RoundedRectangleBorder(
// //                       borderRadius:
// //                       BorderRadius.circular(
// //                         13,
// //                       ),
// //                     ),
// //                   ),
// //                   child: isLoading
// //                       ? SizedBox(
// //                     height: 21,
// //                     width: 21,
// //                     child:
// //                     CircularProgressIndicator(
// //                       strokeWidth: 2.3,
// //                       color: appTheme.white,
// //                     ),
// //                   )
// //                       : Row(
// //                     mainAxisAlignment:
// //                     MainAxisAlignment
// //                         .center,
// //                     mainAxisSize:
// //                     MainAxisSize.min,
// //                     children: [
// //                       Text(
// //                         "Login",
// //                         style: TextStyle(
// //                           color:
// //                           appTheme.white,
// //                           fontSize: 15,
// //                           fontWeight:
// //                           FontWeight.w700,
// //                         ),
// //                       ),
// //
// //                       const SizedBox(width: 8),
// //
// //                       Icon(
// //                         Icons
// //                             .arrow_forward_rounded,
// //                         size: 19,
// //                         color:
// //                         appTheme.white,
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //
// //           const SizedBox(height: 18),
// //
// //           // =====================================================
// //           // FOOTER
// //           // =====================================================
// //
// //           Row(
// //             mainAxisAlignment:
// //             MainAxisAlignment.center,
// //             children: [
// //               Icon(
// //                 Icons.lock_outline_rounded,
// //                 size: 14,
// //                 color: Colors.grey.shade500,
// //               ),
// //
// //               const SizedBox(width: 6),
// //
// //               Text(
// //                 "Secure ERP Login",
// //                 style: TextStyle(
// //                   fontSize: 11,
// //                   color: Colors.grey.shade500,
// //                   fontWeight: FontWeight.w500,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
//
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/login_screeen/bloc/login_bloc.dart';
// import 'package:pran_rfl_erp/presentations/modules_dashboard_screen/modules_dashboard_screen.dart';
//
// class LoginScreen extends StatelessWidget {
//   const LoginScreen({super.key});
//
//   static const String routePath = "/login-screen";
//   static const String routeName = "login-screen";
//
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
// class _LoginScreenBodyState extends State<LoginScreenBody>
//     with TickerProviderStateMixin {
//   // ============================================================
//   // FORM
//   // ============================================================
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
//   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
//
//   // ============================================================
//   // ANIMATION CONTROLLERS
//   // ============================================================
//
//   late AnimationController _productionController;
//   late AnimationController _loginController;
//
//   late Animation<double> _loginAnimation;
//
//   bool _showLogin = false;
//
//   // ============================================================
//   // INIT
//   // ============================================================
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Production animation
//     _productionController = AnimationController(
//       vsync: this,
//       duration: const Duration(
//         milliseconds: 2800,
//       ),
//     );
//
//     _productionController.repeat();
//
//     // Login card animation
//     _loginController = AnimationController(
//       vsync: this,
//       duration: const Duration(
//         milliseconds: 850,
//       ),
//     );
//
//     _loginAnimation = CurvedAnimation(
//       parent: _loginController,
//       curve: Curves.easeOutCubic,
//     );
//   }
//
//   // ============================================================
//   // OPEN LOGIN
//   // ============================================================
//
//   void _openLogin() {
//     if (_showLogin) return;
//
//     setState(() {
//       _showLogin = true;
//     });
//
//     // Production animation stop
//     _productionController.stop();
//
//     // Login card comes from bottom
//     _loginController.forward();
//   }
//
//   // ============================================================
//   // DISPOSE
//   // ============================================================
//
//   @override
//   void dispose() {
//     staffIDTextController.dispose();
//     passwordTextController.dispose();
//
//     staffIDFocusNode.dispose();
//     passwordFocusNode.dispose();
//
//     _productionController.dispose();
//     _loginController.dispose();
//
//     super.dispose();
//   }
//
//   // ============================================================
//   // MAIN BUILD
//   // ============================================================
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       body: LayoutBuilder(
//         builder: (
//             context,
//             constraints,
//             ) {
//           return Container(
//             width: double.infinity,
//             height: double.infinity,
//             decoration: _backgroundDecoration(),
//             child: SafeArea(
//               child: Stack(
//                 children: [
//                   // =================================================
//                   // PRODUCTION INTRO SCREEN
//                   // =================================================
//
//                   Positioned.fill(
//                     child: AnimatedOpacity(
//                       duration: const Duration(
//                         milliseconds: 400,
//                       ),
//                       curve: Curves.easeOut,
//                       opacity: _showLogin ? 0 : 1,
//                       child: IgnorePointer(
//                         ignoring: _showLogin,
//                         child: _buildProductionIntro(
//                           context,
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   // =================================================
//                   // LOGIN SCREEN
//                   // =================================================
//
//                   if (_showLogin)
//                     Positioned.fill(
//                       child: AnimatedBuilder(
//                         animation: _loginAnimation,
//                         builder: (
//                             context,
//                             child,
//                             ) {
//                           final double value =
//                               _loginAnimation.value;
//
//                           final double translateY =
//                               (1 - value) *
//                                   constraints.maxHeight *
//                                   0.85;
//
//                           return Transform.translate(
//                             offset: Offset(
//                               0,
//                               translateY,
//                             ),
//                             child: Opacity(
//                               opacity: value,
//                               child: child,
//                             ),
//                           );
//                         },
//                         child: _buildLoginArea(
//                           context,
//                           constraints,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   // ============================================================
//   // BACKGROUND
//   // ============================================================
//
//   BoxDecoration _backgroundDecoration() {
//     return BoxDecoration(
//       gradient: LinearGradient(
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//         colors: [
//           appTheme.primary,
//           appTheme.primary.withValues(
//             alpha: 0.82,
//           ),
//           appTheme.white,
//         ],
//         stops: const [
//           0.0,
//           0.46,
//           1.0,
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // PRODUCTION INTRO
//   // ============================================================
//
//
//
//
//   Widget _buildProductionIntro(
//       BuildContext context,
//       ) {
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: _openLogin,
//       child: LayoutBuilder(
//         builder: (
//             context,
//             constraints,
//             ) {
//           final bool isTablet =
//               constraints.maxWidth >= 700;
//
//           return Container(
//             width: double.infinity,
//             height: double.infinity,
//             padding: EdgeInsets.symmetric(
//               horizontal: isTablet ? 50 : 22,
//               vertical: 25,
//             ),
//             child: Center(
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(
//                   maxWidth: isTablet ? 700 : 500,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // =============================================
//                     // FACTORY ICON
//                     // =============================================
//
//                     Container(
//                       width: isTablet ? 90 : 75,
//                       height: isTablet ? 90 : 75,
//                       decoration: BoxDecoration(
//                         color: appTheme.white.withValues(
//                           alpha: 0.12,
//                         ),
//                         borderRadius: BorderRadius.circular(
//                           25,
//                         ),
//                         border: Border.all(
//                           color: appTheme.white.withValues(
//                             alpha: 0.20,
//                           ),
//                         ),
//                       ),
//                       child: Icon(
//                         Icons.factory_rounded,
//                         size: isTablet ? 47 : 39,
//                         color: appTheme.white,
//                       ),
//                     ),
//
//                     SizedBox(
//                       height: isTablet ? 45 : 35,
//                     ),
//
//                     // =============================================
//                     // PRODUCTION ANIMATION
//                     // =============================================
//
//                     _buildProductionAnimation(
//                       isTablet,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//
//
//
//
//
//   // Widget _buildProductionIntro(
//   //     BuildContext context,
//   //     ) {
//   //   return GestureDetector(
//   //     behavior: HitTestBehavior.opaque,
//   //     onTap: _openLogin,
//   //     child: LayoutBuilder(
//   //       builder: (
//   //           context,
//   //           constraints,
//   //           ) {
//   //         final bool isTablet =
//   //             constraints.maxWidth >= 700;
//   //
//   //         final double availableHeight =
//   //         constraints.maxHeight > 40
//   //             ? constraints.maxHeight - 40
//   //             : constraints.maxHeight;
//   //
//   //         return SingleChildScrollView(
//   //           physics:
//   //           const ClampingScrollPhysics(),
//   //           padding: EdgeInsets.symmetric(
//   //             horizontal: isTablet ? 40 : 20,
//   //             vertical: 20,
//   //           ),
//   //           child: ConstrainedBox(
//   //             constraints: BoxConstraints(
//   //               minHeight: availableHeight,
//   //             ),
//   //             child: Center(
//   //               child: ConstrainedBox(
//   //                 constraints: BoxConstraints(
//   //                   maxWidth:
//   //                   isTablet ? 650 : 500,
//   //                 ),
//   //                 child: Column(
//   //                   mainAxisSize:
//   //                   MainAxisSize.min,
//   //                   children: [
//   //                     // =============================================
//   //                     // FACTORY ICON
//   //                     // =============================================
//   //
//   //                     Container(
//   //                       width:
//   //                       isTablet ? 82 : 70,
//   //                       height:
//   //                       isTablet ? 82 : 70,
//   //                       decoration:
//   //                       BoxDecoration(
//   //                         color: appTheme.white
//   //                             .withValues(
//   //                           alpha: 0.12,
//   //                         ),
//   //                         borderRadius:
//   //                         BorderRadius.circular(
//   //                           23,
//   //                         ),
//   //                         border: Border.all(
//   //                           color: appTheme.white
//   //                               .withValues(
//   //                             alpha: 0.20,
//   //                           ),
//   //                         ),
//   //                       ),
//   //                       child: Icon(
//   //                         Icons.factory_rounded,
//   //                         size:
//   //                         isTablet ? 42 : 36,
//   //                         color: appTheme.white,
//   //                       ),
//   //                     ),
//   //
//   //                     SizedBox(
//   //                       height:
//   //                       isTablet ? 24 : 18,
//   //                     ),
//   //
//   //                     // =============================================
//   //                     // TITLE
//   //                     // =============================================
//   //
//   //                     Text(
//   //                       "Production Management",
//   //                       textAlign:
//   //                       TextAlign.center,
//   //                       style: TextStyle(
//   //                         color:
//   //                         appTheme.white,
//   //                         fontSize:
//   //                         isTablet ? 30 : 25,
//   //                         fontWeight:
//   //                         FontWeight.w800,
//   //                         letterSpacing: 0.3,
//   //                       ),
//   //                     ),
//   //
//   //                     const SizedBox(height: 7),
//   //
//   //                     Text(
//   //                       "Smart • Connected • Efficient",
//   //                       textAlign:
//   //                       TextAlign.center,
//   //                       style: TextStyle(
//   //                         color: appTheme.white
//   //                             .withValues(
//   //                           alpha: 0.73,
//   //                         ),
//   //                         fontSize:
//   //                         isTablet ? 14 : 13,
//   //                         fontWeight:
//   //                         FontWeight.w500,
//   //                         letterSpacing: 0.5,
//   //                       ),
//   //                     ),
//   //
//   //                     SizedBox(
//   //                       height:
//   //                       isTablet ? 40 : 30,
//   //                     ),
//   //
//   //                     // =============================================
//   //                     // PRODUCTION ANIMATION
//   //                     // =============================================
//   //
//   //                     _buildProductionAnimation(
//   //                       isTablet,
//   //                     ),
//   //
//   //                     SizedBox(
//   //                       height:
//   //                       isTablet ? 32 : 25,
//   //                     ),
//   //
//   //                     // =============================================
//   //                     // SYSTEM STATUS
//   //                     // =============================================
//   //
//   //                     _buildProductionStatus(),
//   //
//   //                     SizedBox(
//   //                       height:
//   //                       isTablet ? 25 : 20,
//   //                     ),
//   //
//   //                     // =============================================
//   //                     // TAP TO CONTINUE
//   //                     // =============================================
//   //
//   //                     _buildTapToContinue(),
//   //
//   //                     const SizedBox(height: 8),
//   //
//   //                     Text(
//   //                       "Tap anywhere to login",
//   //                       textAlign:
//   //                       TextAlign.center,
//   //                       style: TextStyle(
//   //                         color: appTheme.white
//   //                             .withValues(
//   //                           alpha: 0.50,
//   //                         ),
//   //                         fontSize: 11,
//   //                         fontWeight:
//   //                         FontWeight.w400,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //         );
//   //       },
//   //     ),
//   //   );
//   // }
//
//   // ============================================================
//   // PRODUCTION ANIMATION
//   // ============================================================
//
//   Widget _buildProductionAnimation(
//       bool isTablet,
//       ) {
//     return AnimatedBuilder(
//       animation: _productionController,
//       builder: (
//           context,
//           child,
//           ) {
//         final double progress =
//             _productionController.value;
//
//         return Container(
//           width: double.infinity,
//           height: isTablet ? 245 : 210,
//           decoration: BoxDecoration(
//             color: appTheme.white.withValues(
//               alpha: 0.08,
//             ),
//             borderRadius:
//             BorderRadius.circular(28),
//             border: Border.all(
//               color: appTheme.white.withValues(
//                 alpha: 0.16,
//               ),
//             ),
//           ),
//           child: LayoutBuilder(
//             builder: (
//                 context,
//                 constraints,
//                 ) {
//               final double width =
//                   constraints.maxWidth;
//
//               final double machineWidth =
//               isTablet ? 105 : 85;
//
//               final double horizontalMargin =
//               isTablet ? 30 : 18;
//
//               final double productWidth =
//               isTablet ? 58 : 48;
//
//               double travelDistance =
//                   width -
//                       (horizontalMargin * 2) -
//                       productWidth;
//
//               if (travelDistance < 0) {
//                 travelDistance = 0;
//               }
//
//               final double productX =
//                   horizontalMargin +
//                       (progress *
//                           travelDistance);
//
//               final double machineTop =
//               isTablet ? 35 : 27;
//
//               final double productTop =
//               isTablet ? 122 : 104;
//
//               final double conveyorTop =
//               isTablet ? 176 : 150;
//
//               return Stack(
//                 clipBehavior:
//                 Clip.hardEdge,
//                 children: [
//                   // ===============================================
//                   // LEFT MACHINE
//                   // ===============================================
//
//                   Positioned(
//                     left: horizontalMargin,
//                     top: machineTop,
//                     child:
//                     _buildProductionMachine(
//                       progress,
//                       machineWidth,
//                       isTablet,
//                     ),
//                   ),
//
//                   // ===============================================
//                   // RIGHT INSPECTION
//                   // ===============================================
//
//                   Positioned(
//                     right: horizontalMargin,
//                     top: machineTop,
//                     child:
//                     _buildInspectionMachine(
//                       progress,
//                       machineWidth,
//                       isTablet,
//                     ),
//                   ),
//
//                   // ===============================================
//                   // MOVING PRODUCT
//                   // ===============================================
//
//                   Positioned(
//                     left: productX,
//                     top: productTop,
//                     child: _buildMovingProduct(
//                       progress,
//                       productWidth,
//                       isTablet,
//                     ),
//                   ),
//
//                   // ===============================================
//                   // CONVEYOR BELT
//                   // ===============================================
//
//                   Positioned(
//                     left: horizontalMargin,
//                     right: horizontalMargin,
//                     top: conveyorTop,
//                     child: _buildConveyor(
//                       progress,
//                       isTablet,
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
//
//   // ============================================================
//   // PRODUCTION MACHINE
//   // ============================================================
//
//   Widget _buildProductionMachine(
//       double progress,
//       double width,
//       bool isTablet,
//       ) {
//     return SizedBox(
//       width: width,
//       height: isTablet ? 95 : 80,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Container(
//             width: isTablet ? 88 : 72,
//             height: isTablet ? 74 : 62,
//             decoration: BoxDecoration(
//               color: appTheme.white
//                   .withValues(
//                 alpha: 0.12,
//               ),
//               borderRadius:
//               BorderRadius.circular(
//                 18,
//               ),
//               border: Border.all(
//                 color: appTheme.white
//                     .withValues(
//                   alpha: 0.20,
//                 ),
//               ),
//             ),
//             child: Icon(
//               Icons
//                   .precision_manufacturing_rounded,
//               size: isTablet ? 47 : 39,
//               color: appTheme.white,
//             ),
//           ),
//
//           // Rotating gear
//           Positioned(
//             right: 0,
//             bottom: 0,
//             child: Transform.rotate(
//               angle:
//               progress * 6.28318530718,
//               child: Container(
//                 width: isTablet ? 33 : 28,
//                 height:
//                 isTablet ? 33 : 28,
//                 decoration: BoxDecoration(
//                   color: appTheme.white,
//                   borderRadius:
//                   BorderRadius.circular(
//                     9,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black
//                           .withValues(
//                         alpha: 0.10,
//                       ),
//                       blurRadius: 8,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   Icons.settings_rounded,
//                   size:
//                   isTablet ? 23 : 19,
//                   color: appTheme.primary,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // INSPECTION MACHINE
//   // ============================================================
//
//   Widget _buildInspectionMachine(
//       double progress,
//       double width,
//       bool isTablet,
//       ) {
//     final bool checking =
//         progress > 0.68 &&
//             progress < 0.94;
//
//     return SizedBox(
//       width: width,
//       height: isTablet ? 95 : 80,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           AnimatedContainer(
//             duration: const Duration(
//               milliseconds: 200,
//             ),
//             width: isTablet ? 88 : 72,
//             height: isTablet ? 74 : 62,
//             decoration: BoxDecoration(
//               color: appTheme.white
//                   .withValues(
//                 alpha:
//                 checking ? 0.18 : 0.10,
//               ),
//               borderRadius:
//               BorderRadius.circular(
//                 18,
//               ),
//               border: Border.all(
//                 color: appTheme.white
//                     .withValues(
//                   alpha: checking
//                       ? 0.35
//                       : 0.18,
//                 ),
//               ),
//             ),
//             child: Icon(
//               checking
//                   ? Icons
//                   .fact_check_rounded
//                   : Icons
//                   .qr_code_scanner_rounded,
//               size:
//               isTablet ? 42 : 35,
//               color: appTheme.white,
//             ),
//           ),
//
//           Positioned(
//             top: 2,
//             right: 4,
//             child: AnimatedContainer(
//               duration: const Duration(
//                 milliseconds: 180,
//               ),
//               width:
//               isTablet ? 14 : 12,
//               height:
//               isTablet ? 14 : 12,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: checking
//                     ? Colors.greenAccent
//                     : appTheme.white
//                     .withValues(
//                   alpha: 0.40,
//                 ),
//                 boxShadow: checking
//                     ? [
//                   BoxShadow(
//                     color:
//                     Colors.greenAccent
//                         .withValues(
//                       alpha: 0.45,
//                     ),
//                     blurRadius: 9,
//                   ),
//                 ]
//                     : [],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // MOVING PRODUCT
//   // ============================================================
//
//   Widget _buildMovingProduct(
//       double progress,
//       double productWidth,
//       bool isTablet,
//       ) {
//     final double bounce =
//         3 *
//             (1 -
//                 ((progress * 2) - 1)
//                     .abs());
//
//     return Transform.translate(
//       offset: Offset(
//         0,
//         -bounce,
//       ),
//       child: Container(
//         width: productWidth,
//         height: isTablet ? 49 : 41,
//         decoration: BoxDecoration(
//           color: appTheme.white,
//           borderRadius:
//           BorderRadius.circular(8),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black
//                   .withValues(
//                 alpha: 0.14,
//               ),
//               blurRadius: 10,
//               offset:
//               const Offset(0, 5),
//             ),
//           ],
//         ),
//         child: Icon(
//           Icons.inventory_2_rounded,
//           color: appTheme.primary,
//           size: isTablet ? 28 : 23,
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // CONVEYOR
//   // ============================================================
//
//   Widget _buildConveyor(
//       double progress,
//       bool isTablet,
//       ) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         // Conveyor main belt
//         Container(
//           height: isTablet ? 12 : 10,
//           decoration: BoxDecoration(
//             color: appTheme.white
//                 .withValues(
//               alpha: 0.85,
//             ),
//             borderRadius:
//             BorderRadius.circular(
//               20,
//             ),
//           ),
//         ),
//
//         const SizedBox(height: 5),
//
//         // Rollers
//         SizedBox(
//           height: isTablet ? 28 : 23,
//           child: LayoutBuilder(
//             builder: (
//                 context,
//                 constraints,
//                 ) {
//               final double spacing =
//               isTablet ? 42 : 34;
//
//               final int count =
//                   (constraints.maxWidth /
//                       spacing)
//                       .ceil() +
//                       3;
//
//               final double offset =
//                   progress * spacing;
//
//               return ClipRect(
//                 child: Stack(
//                   children:
//                   List.generate(
//                     count,
//                         (index) {
//                       double x =
//                           index *
//                               spacing +
//                               offset;
//
//                       while (x >
//                           constraints
//                               .maxWidth +
//                               spacing) {
//                         x -=
//                             count *
//                                 spacing;
//                       }
//
//                       return Positioned(
//                         left: x,
//                         top: 2,
//                         child:
//                         Transform.rotate(
//                           angle: progress *
//                               6.28318530718 *
//                               2,
//                           child: Container(
//                             width: isTablet
//                                 ? 22
//                                 : 18,
//                             height: isTablet
//                                 ? 22
//                                 : 18,
//                             decoration:
//                             BoxDecoration(
//                               color: appTheme
//                                   .white
//                                   .withValues(
//                                 alpha: 0.16,
//                               ),
//                               shape:
//                               BoxShape.circle,
//                               border:
//                               Border.all(
//                                 color: appTheme
//                                     .white
//                                     .withValues(
//                                   alpha: 0.48,
//                                 ),
//                               ),
//                             ),
//                             child: Center(
//                               child: Container(
//                                 width: 5,
//                                 height: 5,
//                                 decoration:
//                                 BoxDecoration(
//                                   color:
//                                   appTheme
//                                       .white,
//                                   shape:
//                                   BoxShape
//                                       .circle,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ============================================================
//   // PRODUCTION STATUS
//   // ============================================================
//
//   Widget _buildProductionStatus() {
//     return Container(
//       padding:
//       const EdgeInsets.symmetric(
//         horizontal: 16,
//         vertical: 9,
//       ),
//       decoration: BoxDecoration(
//         color: appTheme.white
//             .withValues(
//           alpha: 0.08,
//         ),
//         borderRadius:
//         BorderRadius.circular(30),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: Colors.greenAccent,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.greenAccent
//                       .withValues(
//                     alpha: 0.45,
//                   ),
//                   blurRadius: 8,
//                 ),
//               ],
//             ),
//           ),
//
//           const SizedBox(width: 9),
//
//           Text(
//             "Production System Ready",
//             style: TextStyle(
//               color: appTheme.white
//                   .withValues(
//                 alpha: 0.82,
//               ),
//               fontSize: 12,
//               fontWeight:
//               FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // TAP TO CONTINUE
//   // ============================================================
//
//   Widget _buildTapToContinue() {
//     return Container(
//       padding:
//       const EdgeInsets.symmetric(
//         horizontal: 24,
//         vertical: 13,
//       ),
//       decoration: BoxDecoration(
//         color: appTheme.white
//             .withValues(
//           alpha: 0.13,
//         ),
//         borderRadius:
//         BorderRadius.circular(30),
//         border: Border.all(
//           color: appTheme.white
//               .withValues(
//             alpha: 0.26,
//           ),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             Icons.touch_app_rounded,
//             color: appTheme.white,
//             size: 21,
//           ),
//
//           const SizedBox(width: 9),
//
//           Text(
//             "Tap to Continue",
//             style: TextStyle(
//               color: appTheme.white,
//               fontSize: 14,
//               fontWeight:
//               FontWeight.w600,
//             ),
//           ),
//
//           const SizedBox(width: 8),
//
//           Icon(
//             Icons.arrow_forward_rounded,
//             color: appTheme.white,
//             size: 18,
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // LOGIN AREA
//   // ============================================================
//
//   Widget _buildLoginArea(
//       BuildContext context,
//       BoxConstraints constraints,
//       ) {
//     final bool isTablet =
//         constraints.maxWidth >= 700;
//
//     final double minHeight =
//     constraints.maxHeight > 50
//         ? constraints.maxHeight - 50
//         : constraints.maxHeight;
//
//     return SingleChildScrollView(
//       keyboardDismissBehavior:
//       ScrollViewKeyboardDismissBehavior
//           .onDrag,
//       padding: EdgeInsets.symmetric(
//         horizontal:
//         isTablet ? 30 : 18,
//         vertical: 25,
//       ),
//       child: ConstrainedBox(
//         constraints: BoxConstraints(
//           minHeight: minHeight,
//         ),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               maxWidth:
//               isTablet ? 520 : 440,
//             ),
//             child: Material(
//               elevation: 28,
//               shadowColor:
//               Colors.black.withValues(
//                 alpha: 0.20,
//               ),
//               borderRadius:
//               BorderRadius.circular(
//                 28,
//               ),
//               clipBehavior:
//               Clip.antiAlias,
//               child: _buildLoginCard(
//                 context,
//                 isTablet,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // LOGIN CARD
//   // ============================================================
//
//   Widget _buildLoginCard(
//       BuildContext context,
//       bool isTablet,
//       ) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(
//         horizontal:
//         isTablet ? 48 : 25,
//         vertical:
//         isTablet ? 42 : 30,
//       ),
//       decoration: BoxDecoration(
//         color: appTheme.white,
//         borderRadius:
//         BorderRadius.circular(28),
//       ),
//       child: Column(
//         mainAxisSize:
//         MainAxisSize.min,
//         crossAxisAlignment:
//         CrossAxisAlignment.stretch,
//         children: [
//           // =====================================================
//           // GENERIC PRODUCTION ICON
//           // No company logo
//           // =====================================================
//
//           Align(
//             alignment:
//             Alignment.center,
//             child: Container(
//               width:
//               isTablet ? 66 : 58,
//               height:
//               isTablet ? 66 : 58,
//               decoration: BoxDecoration(
//                 color: appTheme.primary
//                     .withValues(
//                   alpha: 0.10,
//                 ),
//                 borderRadius:
//                 BorderRadius.circular(
//                   19,
//                 ),
//               ),
//               child: Icon(
//                 Icons
//                     .precision_manufacturing_rounded,
//                 color:
//                 appTheme.primary,
//                 size:
//                 isTablet ? 34 : 30,
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 18),
//
//           Text(
//             "Login",
//             textAlign:
//             TextAlign.center,
//             style: TextStyle(
//               color:
//               Colors.grey.shade900,
//               fontSize:
//               isTablet ? 30 : 27,
//               fontWeight:
//               FontWeight.w800,
//             ),
//           ),
//
//           const SizedBox(height: 7),
//
//           Text(
//             "Enter your credentials to continue",
//             textAlign:
//             TextAlign.center,
//             style: TextStyle(
//               color:
//               Colors.grey.shade600,
//               fontSize: 13,
//             ),
//           ),
//
//           const SizedBox(height: 30),
//
//           _buildLoginForm(
//             context,
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // LOGIN FORM
//   // ============================================================
//
//   Widget _buildLoginForm(
//       BuildContext context,
//       ) {
//     return Form(
//       key: formKey,
//       child: Column(
//         mainAxisSize:
//         MainAxisSize.min,
//         crossAxisAlignment:
//         CrossAxisAlignment.stretch,
//         children: [
//           // =====================================================
//           // STAFF ID LABEL
//           // =====================================================
//
//           Text(
//             "Staff ID",
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight:
//               FontWeight.w600,
//               color:
//               Colors.grey.shade800,
//             ),
//           ),
//
//           const SizedBox(height: 8),
//
//           // =====================================================
//           // STAFF ID FIELD
//           // =====================================================
//
//           CommonTextFieldWidget(
//             focusNode:
//             staffIDFocusNode,
//             controller:
//             staffIDTextController,
//             keyboardType:
//             TextInputType.text,
//             labelText:
//             "Enter Staff ID",
//             validator: (value) {
//               if (value == null ||
//                   value.trim().isEmpty) {
//                 return "Please Enter Your Staff ID";
//               }
//
//               return null;
//             },
//           ),
//
//           const SizedBox(height: 20),
//
//           // =====================================================
//           // PASSWORD LABEL
//           // =====================================================
//
//           Text(
//             "Password",
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight:
//               FontWeight.w600,
//               color:
//               Colors.grey.shade800,
//             ),
//           ),
//
//           const SizedBox(height: 8),
//
//           // =====================================================
//           // PASSWORD FIELD
//           // =====================================================
//
//           CommonTextFieldWidget(
//             focusNode:
//             passwordFocusNode,
//             controller:
//             passwordTextController,
//             keyboardType:
//             TextInputType
//                 .visiblePassword,
//             obscureText: true,
//             labelText:
//             "Enter Password",
//             validator: (value) {
//               if (value == null ||
//                   value.isEmpty) {
//                 return "Please Enter Your Password";
//               }
//
//               return null;
//             },
//           ),
//
//           const SizedBox(height: 28),
//
//           // =====================================================
//           // LOGIN BLOC
//           // =====================================================
//
//           BlocConsumer<
//               LoginBloc,
//               LoginState>(
//             listener: (
//                 context,
//                 state,
//                 ) {
//               // -----------------------------------------------
//               // SUCCESS
//               // -----------------------------------------------
//
//               if (state
//               is LoginSuccess) {
//                 context
//                     .read<
//                     LoggedUserInfoCubit>()
//                     .setLoggedUser(
//                   userInfoModel:
//                   state.userInfoModel,
//                 );
//
//                 context
//                     .pushReplacementNamed(
//                   ModulesDashboardScreen
//                       .routeName,
//                   extra: {
//                     // "menuItems": state.menuItems,
//                   },
//                 );
//               }
//
//               // -----------------------------------------------
//               // ERROR
//               // -----------------------------------------------
//
//               if (state
//               is LoginError) {
//                 ScaffoldMessenger.of(
//                   context,
//                 ).showSnackBar(
//                   CustomSnackBar
//                       .errorSnackber(
//                     message:
//                     state.error
//                         .toString(),
//                   ),
//                 );
//               }
//             },
//             builder: (
//                 context,
//                 state,
//                 ) {
//               final bool isLoading =
//               state
//               is LoginLoading;
//
//               return SizedBox(
//                 height: 52,
//                 width: double.infinity,
//                 child:
//                 ElevatedButton(
//                   onPressed: isLoading
//                       ? null
//                       : () {
//                     FocusScope.of(
//                       context,
//                     ).unfocus();
//
//                     if (formKey
//                         .currentState!
//                         .validate()) {
//                       context
//                           .read<
//                           LoginBloc>()
//                           .add(
//                         Login(
//                           staffId:
//                           staffIDTextController
//                               .text
//                               .trim(),
//                           password:
//                           passwordTextController
//                               .text,
//                         ),
//                       );
//                     }
//                   },
//                   style:
//                   ElevatedButton
//                       .styleFrom(
//                     backgroundColor:
//                     appTheme.primary,
//                     disabledBackgroundColor:
//                     appTheme.primary
//                         .withValues(
//                       alpha: 0.60,
//                     ),
//                     foregroundColor:
//                     appTheme.white,
//                     elevation: 0,
//                     shape:
//                     RoundedRectangleBorder(
//                       borderRadius:
//                       BorderRadius
//                           .circular(
//                         14,
//                       ),
//                     ),
//                   ),
//                   child: isLoading
//                       ? SizedBox(
//                     width: 22,
//                     height: 22,
//                     child:
//                     CircularProgressIndicator(
//                       strokeWidth:
//                       2.4,
//                       color:
//                       appTheme
//                           .white,
//                     ),
//                   )
//                       : Row(
//                     mainAxisSize:
//                     MainAxisSize
//                         .min,
//                     mainAxisAlignment:
//                     MainAxisAlignment
//                         .center,
//                     children: [
//                       Text(
//                         "Login",
//                         style:
//                         TextStyle(
//                           color:
//                           appTheme
//                               .white,
//                           fontSize:
//                           15,
//                           fontWeight:
//                           FontWeight
//                               .w700,
//                         ),
//                       ),
//
//                       const SizedBox(
//                         width: 8,
//                       ),
//
//                       Icon(
//                         Icons
//                             .arrow_forward_rounded,
//                         color:
//                         appTheme
//                             .white,
//                         size: 19,
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//
//           const SizedBox(height: 18),
//
//           // =====================================================
//           // SECURE LOGIN
//           // =====================================================
//
//           Row(
//             mainAxisAlignment:
//             MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons
//                     .lock_outline_rounded,
//                 size: 14,
//                 color:
//                 Colors.grey.shade500,
//               ),
//
//               const SizedBox(width: 6),
//
//               Text(
//                 "Secure ERP Login",
//                 style: TextStyle(
//                   fontSize: 11,
//                   color:
//                   Colors.grey.shade500,
//                   fontWeight:
//                   FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }






import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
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

class _LoginScreenBodyState extends State<LoginScreenBody>
    with SingleTickerProviderStateMixin {
  // ============================================================
  // FORM CONTROLLERS
  // ============================================================

  final TextEditingController staffIDTextController =
  TextEditingController();

  final TextEditingController passwordTextController =
  TextEditingController();

  final FocusNode staffIDFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // ============================================================
  // VIDEO
  // ============================================================

  late final VideoPlayerController _videoController;

  bool _videoInitialized = false;
  bool _videoError = false;

  // ============================================================
  // LOGIN ANIMATION
  // ============================================================

  late final AnimationController _loginController;
  late final Animation<double> _loginAnimation;

  bool _showLogin = false;

  // ============================================================
  // IDLE / SLEEP TIMER
  // ============================================================

  Timer? _idleTimer;

  // ------------------------------------------------------------
  // CHANGE SLEEPING TIME HERE
  // ------------------------------------------------------------

  static const Duration _idleDuration = Duration(
    seconds: 15,
  );

  bool _isLoginSubmitting = false;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    // ----------------------------------------------------------
    // VIDEO
    // ----------------------------------------------------------

    _videoController = VideoPlayerController.asset(
      'assets/animations/production.mp4',
    );

    _initializeVideo();

    // ----------------------------------------------------------
    // LOGIN ANIMATION
    // ----------------------------------------------------------

    _loginController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 900,
      ),
    );

    _loginAnimation = CurvedAnimation(
      parent: _loginController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    // ----------------------------------------------------------
    // TYPING LISTENERS
    // ----------------------------------------------------------

    staffIDTextController.addListener(
      _onUserTyping,
    );

    passwordTextController.addListener(
      _onUserTyping,
    );
  }

  // ============================================================
  // INITIALIZE VIDEO
  // ============================================================

  Future<void> _initializeVideo() async {
    try {
      await _videoController.initialize();

      await _videoController.setLooping(true);

      // Video sound off
      await _videoController.setVolume(0);

      // Login screen visible না থাকলে video play করবে
      if (!_showLogin) {
        await _videoController.play();
      }

      if (!mounted) return;

      setState(() {
        _videoInitialized = true;
      });
    } catch (e) {
      debugPrint(
        'Production video initialize error => $e',
      );

      if (!mounted) return;

      setState(() {
        _videoError = true;
      });
    }
  }

  // ============================================================
  // ANY SCREEN INTERACTION
  // ============================================================

  void _handleScreenInteraction() {
    if (_showLogin) {
      return;
    }

    _openLogin();
  }

  // ============================================================
  // OPEN LOGIN
  // ============================================================

  void _openLogin() {
    if (_showLogin) return;

    setState(() {
      _showLogin = true;
    });

    // ----------------------------------------------------------
    // VIDEO PAUSE
    // ----------------------------------------------------------

    if (_videoInitialized &&
        _videoController.value.isPlaying) {
      _videoController.pause();
    }

    // ----------------------------------------------------------
    // LOGIN CARD BOTTOM -> MIDDLE
    // ----------------------------------------------------------

    _loginController.forward(
      from: 0,
    );

    // ----------------------------------------------------------
    // START IDLE TIMER
    // ----------------------------------------------------------

    _startIdleTimer();
  }

  // ============================================================
  // USER TYPING
  // ============================================================

  void _onUserTyping() {
    if (!_showLogin) return;

    if (_isLoginSubmitting) return;

    // ----------------------------------------------------------
    // User প্রতিবার type করলে timer reset হবে
    // ----------------------------------------------------------

    _startIdleTimer();
  }

  // ============================================================
  // START / RESET IDLE TIMER
  // ============================================================

  void _startIdleTimer() {
    // Previous timer cancel
    _idleTimer?.cancel();

    if (!_showLogin) return;

    if (_isLoginSubmitting) return;

    _idleTimer = Timer(
      _idleDuration,
          () {
        if (!mounted) return;

        if (!_showLogin) return;

        if (_isLoginSubmitting) return;

        _goBackToAnimation();
      },
    );
  }

  // ============================================================
  // GO BACK TO VIDEO
  // ============================================================

  Future<void> _goBackToAnimation() async {
    _idleTimer?.cancel();

    // ----------------------------------------------------------
    // KEYBOARD CLOSE
    // ----------------------------------------------------------

    FocusManager.instance.primaryFocus?.unfocus();

    // ----------------------------------------------------------
    // LOGIN CARD MIDDLE -> BOTTOM
    // ----------------------------------------------------------

    if (_loginController.status !=
        AnimationStatus.dismissed) {
      await _loginController.reverse();
    }

    if (!mounted) return;

    // Login request শুরু হয়ে গেলে video-তে ফিরে যাবে না
    if (_isLoginSubmitting) {
      return;
    }

    setState(() {
      _showLogin = false;
    });

    // ----------------------------------------------------------
    // VIDEO START AGAIN
    // ----------------------------------------------------------

    if (_videoInitialized) {
      try {
        await _videoController.play();
      } catch (e) {
        debugPrint(
          'Video restart error => $e',
        );
      }
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    // ----------------------------------------------------------
    // IDLE TIMER
    // ----------------------------------------------------------

    _idleTimer?.cancel();

    // ----------------------------------------------------------
    // REMOVE LISTENERS
    // ----------------------------------------------------------

    staffIDTextController.removeListener(
      _onUserTyping,
    );

    passwordTextController.removeListener(
      _onUserTyping,
    );

    // ----------------------------------------------------------
    // FORM CONTROLLERS
    // ----------------------------------------------------------

    staffIDTextController.dispose();
    passwordTextController.dispose();

    // ----------------------------------------------------------
    // FOCUS
    // ----------------------------------------------------------

    staffIDFocusNode.dispose();
    passwordFocusNode.dispose();

    // ----------------------------------------------------------
    // VIDEO
    // ----------------------------------------------------------

    _videoController.dispose();

    // ----------------------------------------------------------
    // LOGIN ANIMATION
    // ----------------------------------------------------------

    _loginController.dispose();

    super.dispose();
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (
            context,
            constraints,
            ) {
          return Listener(
            // ----------------------------------------------------
            // IMPORTANT
            //
            // GestureDetector এর onTap না।
            //
            // Raw pointer event detect করছি।
            //
            // তাই:
            //
            // Touch
            // Click
            // Swipe start
            // Drag start
            //
            // সব ক্ষেত্রেই immediately login আসবে।
            // ----------------------------------------------------

            behavior: HitTestBehavior.translucent,

            onPointerDown: (event) {
              _handleScreenInteraction();
            },

            // ----------------------------------------------------
            // DESKTOP MOUSE WHEEL / TRACKPAD
            // ----------------------------------------------------

            onPointerSignal: (event) {
              if (event is PointerScrollEvent) {
                _handleScreenInteraction();
              }
            },

            child: Stack(
              fit: StackFit.expand,
              children: [
                // =================================================
                // BACKGROUND
                // =================================================

                Container(
                  decoration: _buildBackground(),
                ),

                // =================================================
                // FULL SCREEN VIDEO
                // =================================================

                AnimatedOpacity(
                  opacity: _showLogin ? 0 : 1,
                  duration: const Duration(
                    milliseconds: 450,
                  ),
                  curve: Curves.easeOut,
                  child: IgnorePointer(
                    ignoring: _showLogin,
                    child: _buildFullScreenVideo(),
                  ),
                ),

                // =================================================
                // LOGIN FORM
                // =================================================

                if (_showLogin)
                  SafeArea(
                    child: AnimatedBuilder(
                      animation: _loginAnimation,
                      builder: (
                          context,
                          child,
                          ) {
                        final double value =
                            _loginAnimation.value;

                        // -----------------------------------------
                        // Bottom থেকে middle পর্যন্ত travel
                        // -----------------------------------------

                        final double translateY =
                            (1 - value) *
                                constraints.maxHeight *
                                0.90;

                        return Transform.translate(
                          offset: Offset(
                            0,
                            translateY,
                          ),
                          child: Opacity(
                            opacity: value,
                            child: child,
                          ),
                        );
                      },
                      child: _buildLoginArea(
                        context,
                        constraints,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // BACKGROUND
  // ============================================================

  BoxDecoration _buildBackground() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          appTheme.primary,
          appTheme.primary.withValues(
            alpha: 0.82,
          ),
          appTheme.white,
        ],
        stops: const [
          0.0,
          0.46,
          1.0,
        ],
      ),
    );
  }

  // ============================================================
  // FULL SCREEN VIDEO
  // ============================================================

  Widget _buildFullScreenVideo() {
    return SizedBox.expand(
      child: _buildVideo(),
    );
  }

  // ============================================================
  // VIDEO
  // ============================================================

  Widget _buildVideo() {
    // ----------------------------------------------------------
    // VIDEO ERROR
    // ----------------------------------------------------------

    if (_videoError) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: appTheme.primary,
        child: Center(
          child: Icon(
            Icons.precision_manufacturing_rounded,
            size: 100,
            color: appTheme.white,
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // VIDEO LOADING
    // ----------------------------------------------------------

    if (!_videoInitialized) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: appTheme.primary,
        child: Center(
          child: CircularProgressIndicator(
            color: appTheme.white,
            strokeWidth: 3,
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // VIDEO SIZE
    // ----------------------------------------------------------

    final Size videoSize =
        _videoController.value.size;

    // ----------------------------------------------------------
    // FULL SCREEN COVER VIDEO
    // ----------------------------------------------------------

    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          // ----------------------------------------------------
          // Full screen fill
          //
          // Aspect ratio match না করলে প্রয়োজনমতো crop হবে।
          // Empty/black area থাকবে না।
          // ----------------------------------------------------

          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,

          child: SizedBox(
            width: videoSize.width,
            height: videoSize.height,
            child: VideoPlayer(
              _videoController,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOGIN AREA
  // ============================================================

  Widget _buildLoginArea(
      BuildContext context,
      BoxConstraints constraints,
      ) {
    final bool isTablet =
        constraints.maxWidth >= 700;

    final double horizontalPadding =
    isTablet ? 30 : 18;

    const double verticalPadding = 25;

    final double availableHeight =
        constraints.maxHeight -
            (verticalPadding * 2);

    return SingleChildScrollView(
      keyboardDismissBehavior:
      ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
          availableHeight > 0
              ? availableHeight
              : 0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth:
              isTablet ? 520 : 440,
            ),
            child: Material(
              elevation: 28,
              shadowColor:
              Colors.black.withValues(
                alpha: 0.20,
              ),
              borderRadius:
              BorderRadius.circular(
                28,
              ),
              clipBehavior:
              Clip.antiAlias,
              child: _buildLoginCard(
                context,
                isTablet,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOGIN CARD
  // ============================================================

  Widget _buildLoginCard(
      BuildContext context,
      bool isTablet,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal:
        isTablet ? 48 : 25,
        vertical:
        isTablet ? 42 : 30,
      ),
      color: appTheme.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
        CrossAxisAlignment.stretch,
        children: [
          // =====================================================
          // PRODUCTION ICON
          // =====================================================

          Align(
            alignment: Alignment.center,
            child: Container(
              width:
              isTablet ? 66 : 58,
              height:
              isTablet ? 66 : 58,
              decoration: BoxDecoration(
                color: appTheme.primary
                    .withValues(
                  alpha: 0.10,
                ),
                borderRadius:
                BorderRadius.circular(
                  19,
                ),
              ),
              child: Icon(
                Icons
                    .precision_manufacturing_rounded,
                color:
                appTheme.primary,
                size:
                isTablet ? 34 : 30,
              ),
            ),
          ),

          const SizedBox(height: 18),

          // =====================================================
          // LOGIN TITLE
          // =====================================================

          Text(
            "Login",
            textAlign:
            TextAlign.center,
            style: TextStyle(
              color:
              Colors.grey.shade900,
              fontSize:
              isTablet ? 30 : 27,
              fontWeight:
              FontWeight.w800,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            "Enter your credentials to continue",
            textAlign:
            TextAlign.center,
            style: TextStyle(
              color:
              Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 30),

          // =====================================================
          // FORM
          // =====================================================

          _buildLoginForm(
            context,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOGIN FORM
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
              fontWeight:
              FontWeight.w600,
              color:
              Colors.grey.shade800,
            ),
          ),

          const SizedBox(height: 8),

          CommonTextFieldWidget(
            focusNode:
            staffIDFocusNode,
            controller:
            staffIDTextController,
            keyboardType:
            TextInputType.text,
            labelText:
            "Enter Staff ID",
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
              fontWeight:
              FontWeight.w600,
              color:
              Colors.grey.shade800,
            ),
          ),

          const SizedBox(height: 8),

          CommonTextFieldWidget(
            focusNode:
            passwordFocusNode,
            controller:
            passwordTextController,
            keyboardType:
            TextInputType.visiblePassword,
            obscureText: true,
            labelText:
            "Enter Password",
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

          BlocConsumer<
              LoginBloc,
              LoginState>(
            listener: (
                context,
                state,
                ) {
              // ===============================================
              // LOGIN SUCCESS
              // ===============================================

              if (state is LoginSuccess) {
                // Idle timer stop
                _idleTimer?.cancel();

                _isLoginSubmitting = false;

                // Save user
                context
                    .read<
                    LoggedUserInfoCubit>()
                    .setLoggedUser(
                  userInfoModel:
                  state.userInfoModel,
                );

                // Navigate
                context.pushReplacementNamed(
                  ModulesDashboardScreen
                      .routeName,
                  extra: {
                    // "menuItems": state.menuItems,
                  },
                );
              }

              // ===============================================
              // LOGIN ERROR
              // ===============================================

              if (state is LoginError) {
                _isLoginSubmitting = false;

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(
                  CustomSnackBar.errorSnackber(
                    message:
                    state.error.toString(),
                  ),
                );

                // Error-এর পর আবার idle timer start
                _startIdleTimer();
              }
            },
            builder: (
                context,
                state,
                ) {
              final bool isLoading =
              state is LoginLoading;

              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                    // Keyboard hide
                    FocusScope.of(
                      context,
                    ).unfocus();

                    // -------------------------------------
                    // VALIDATE
                    // -------------------------------------

                    if (formKey
                        .currentState!
                        .validate()) {
                      // -----------------------------------
                      // Login request চলার সময় idle timer
                      // বন্ধ থাকবে।
                      // -----------------------------------

                      _idleTimer?.cancel();

                      _isLoginSubmitting = true;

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
                    appTheme.primary
                        .withValues(
                      alpha: 0.60,
                    ),

                    foregroundColor:
                    appTheme.white,

                    elevation: 0,

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                    width: 22,
                    height: 22,
                    child:
                    CircularProgressIndicator(
                      strokeWidth:
                      2.4,
                      color:
                      appTheme.white,
                    ),
                  )
                      : Row(
                    mainAxisSize:
                    MainAxisSize.min,
                    mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                    children: [
                      Text(
                        "Login",
                        style:
                        TextStyle(
                          color:
                          appTheme.white,
                          fontSize: 15,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      const SizedBox(
                        width: 8,
                      ),

                      Icon(
                        Icons
                            .arrow_forward_rounded,
                        color:
                        appTheme.white,
                        size: 19,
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
                color:
                Colors.grey.shade500,
              ),

              const SizedBox(width: 6),

              Text(
                "Secure ERP Login",
                style: TextStyle(
                  fontSize: 11,
                  color:
                  Colors.grey.shade500,
                  fontWeight:
                  FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}