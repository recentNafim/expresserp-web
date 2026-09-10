//
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import 'package:pran_rfl_erp/app_data/models/apps_user_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_drop_down_menu_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_lable_wth_textfield.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_2_screen/bloc/apps_user_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_2_screen/bloc/user_create_bloc.dart';
//
// class SysAdminC2Screen extends StatelessWidget {
//   const SysAdminC2Screen({super.key, required this.fromName});
//
//   static const String routeName = "SYSTEM-ADMINISTRATOR-C-2-SCREEN";
//   static const String routePath = "/SYSTEM-ADMINISTRATOR-C-2-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => AppsUserBloc(getService())),
//         BlocProvider(
//           create: (context) => VariableStateHandlerCubit<AppsUserData>(),
//         ),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<bool>()),
//         BlocProvider(create: (context) => UserCreateBloc(getService())),
//       ],
//       child: SysAdminC2ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class SysAdminC2ScreenBody extends StatefulWidget {
//   const SysAdminC2ScreenBody({
//     super.key,
//     required this.fromName,
//   });
//
//   final String fromName;
//
//   @override
//   State<SysAdminC2ScreenBody> createState() => _SysAdminC2ScreenBodyState();
// }
//
// class _SysAdminC2ScreenBodyState extends State<SysAdminC2ScreenBody> {
//   final TextEditingController userNameTextController = TextEditingController();
//   final FocusNode userNameFocusNode = FocusNode();
//
//   final TextEditingController desigTextController = TextEditingController();
//   final FocusNode desigFocusNode = FocusNode();
//
//   final TextEditingController deptTextController = TextEditingController();
//   final FocusNode deptFocusNode = FocusNode();
//
//   final TextEditingController userIdTextController = TextEditingController();
//   final FocusNode userIdFocusNode = FocusNode();
//
//   final TextEditingController appUserTextController = TextEditingController();
//   final FocusNode appUserFocusNode = FocusNode();
//
//   final TextEditingController mobileTextController = TextEditingController();
//   final FocusNode mobileFocusNode = FocusNode();
//
//   final TextEditingController passTextController = TextEditingController();
//   final FocusNode passFocusNode = FocusNode();
//
//   final TextEditingController dropDownTextController = TextEditingController();
//
//   late UserInfoModel loggedUser;
//
//   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     context.read<AppsUserBloc>().add(GetAppsUserEvent());
//     context.read<VariableStateHandlerCubit<bool>>().update(true);
//   }
//
//   @override
//   void dispose() {
//     userNameTextController.dispose();
//     userNameFocusNode.dispose();
//
//     userIdTextController.dispose();
//     userIdFocusNode.dispose();
//
//     appUserTextController.dispose();
//     appUserFocusNode.dispose();
//
//     mobileTextController.dispose();
//     mobileFocusNode.dispose();
//
//     passTextController.dispose();
//     passFocusNode.dispose();
//
//     deptTextController.dispose();
//     deptFocusNode.dispose();
//
//     desigTextController.dispose();
//     desigFocusNode.dispose();
//
//     dropDownTextController.dispose();
//
//     super.dispose();
//   }
//
//   void _clearForm() {
//     userIdTextController.clear();
//     userNameTextController.clear();
//     desigTextController.clear();
//     deptTextController.clear();
//     mobileTextController.clear();
//     passTextController.clear();
//     appUserTextController.clear();
//     dropDownTextController.clear();
//
//     context.read<VariableStateHandlerCubit<AppsUserData>>().reset();
//     context.read<VariableStateHandlerCubit<bool>>().update(true);
//   }
//
//   void _submitUser() {
//     final selectedAppsUser =
//         context.read<VariableStateHandlerCubit<AppsUserData>>().state;
//
//     if (!formKey.currentState!.validate()) return;
//
//     if (selectedAppsUser == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         CustomSnackBar.errorSnackber(
//           message: "Please Select Apps User",
//         ),
//       );
//       return;
//     }
//
//     FocusManager.instance.primaryFocus?.unfocus();
//
//     context.read<UserCreateBloc>().add(
//       CreateUser(
//         userId: loggedUser.userId,
//         appUser: selectedAppsUser.userId.toString(),
//         deptName: deptTextController.text.trim(),
//         desigName: desigTextController.text.trim(),
//         mobileNo: mobileTextController.text.trim(),
//         newUserId: userIdTextController.text.trim(),
//         newUserName: userNameTextController.text.trim(),
//         passw: passTextController.text,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: "admin2"+widget.fromName),
//       bottomNavigationBar: const UserDetailsWidget(),
//       body: BlocListener<UserCreateBloc, UserCreateState>(
//         listener: (context, state) {
//           if (state is UserCreateSuccess) {
//             _clearForm();
//
//             ScaffoldMessenger.of(context).showSnackBar(
//               CustomSnackBar.successSnackber(
//                 message: "User Created Successfully",
//               ),
//             );
//           }
//
//           if (state is UserCreateError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               CustomSnackBar.errorSnackber(
//                 message: state.error.toString(),
//               ),
//             );
//           }
//         },
//         child: SafeArea(
//           child: SingleChildScrollView(
//             keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Column(
//               children: [
//                 const SizedBox(height: 10),
//
//                 Form(
//                   key: formKey,
//                   child: Column(
//                     children: [
//                       CommonLableWthTextField(
//                         lableName: "User Id",
//                         focusNode: userIdFocusNode,
//                         textController: userIdTextController,
//                         keyboardType: TextInputType.text,
//                         // inputFormatters: [
//                         //   FilteringTextInputFormatter.digitsOnly,
//                         // ],
//                         onChanged: (value) {},
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter User Id";
//                           }
//                           return null;
//                         },
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       CommonLableWthTextField(
//                         lableName: "User Name",
//                         focusNode: userNameFocusNode,
//                         textController: userNameTextController,
//                         keyboardType: TextInputType.text,
//                         onChanged: (value) {},
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter User Name";
//                           }
//                           return null;
//                         },
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       CommonLableWthTextField(
//                         lableName: "Designation",
//                         focusNode: desigFocusNode,
//                         textController: desigTextController,
//                         keyboardType: TextInputType.text,
//                         onChanged: (value) {},
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter Designation";
//                           }
//                           return null;
//                         },
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       CommonLableWthTextField(
//                         lableName: "Department",
//                         focusNode: deptFocusNode,
//                         textController: deptTextController,
//                         keyboardType: TextInputType.text,
//                         onChanged: (value) {},
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter dept Name";
//                           }
//                           return null;
//                         },
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       CommonLableWthTextField(
//                         lableName: "Mobile No",
//                         focusNode: mobileFocusNode,
//                         textController: mobileTextController,
//                         keyboardType: TextInputType.phone,
//                         inputFormatters: [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         onChanged: (value) {},
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter Mobile";
//                           }
//                           return null;
//                         },
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       CommonLableWthTextField(
//                         lableName: "Password",
//                         obscureText: context
//                             .watch<VariableStateHandlerCubit<bool>>()
//                             .state!,
//                         focusNode: passFocusNode,
//                         keyboardType: TextInputType.text,
//                         textController: passTextController,
//                         onChanged: (value) {},
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return "Please Enter Password";
//                           }
//                           return null;
//                         },
//                         suffixIcon: GestureDetector(
//                           onTap: () {
//                             final isObtext = context
//                                 .read<VariableStateHandlerCubit<bool>>()
//                                 .state!;
//
//                             context
//                                 .read<VariableStateHandlerCubit<bool>>()
//                                 .update(!isObtext);
//                           },
//                           child: Icon(
//                             color: appTheme.primary,
//                             context
//                                 .watch<VariableStateHandlerCubit<bool>>()
//                                 .state!
//                                 ? Icons.remove_red_eye_outlined
//                                 : Icons.remove_red_eye,
//                           ),
//                         ),
//                       ),
//
//                       const SizedBox(height: 10),
//
//                       Row(
//                         children: [
//                           Expanded(
//                             child: BlocBuilder<AppsUserBloc, AppsUserState>(
//                               builder: (context, state) {
//                                 return CommonDropDownMenuWidget<AppsUserData>(
//                                   enabled: state is AppsUserSuccess
//                                       ? state.appsDataList.isNotEmpty
//                                       : false,
//                                   controller: dropDownTextController,
//                                   hintText: "Select User",
//                                   onSelected: (value) {
//                                     FocusManager.instance.primaryFocus
//                                         ?.unfocus();
//
//                                     if (value == null) return;
//
//                                     context
//                                         .read<
//                                         VariableStateHandlerCubit<
//                                             AppsUserData>>()
//                                         .update(value);
//
//                                     appUserTextController.text =
//                                         value.description ?? "";
//
//                                     FocusManager.instance.primaryFocus
//                                         ?.unfocus();
//                                   },
//                                   dropdownMenuEntries:
//                                   state is AppsUserSuccess
//                                       ? state.appsDataList
//                                       : [],
//                                 );
//                               },
//                             ),
//                           ),
//
//                           const SizedBox(width: 10),
//
//                           Expanded(
//                             child: CommonTextFieldWidget(
//                               readOnly: true,
//                               controller: appUserTextController,
//                               focusNode: appUserFocusNode,
//                               labelText: "Apps User Name",
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       const SizedBox(height: 10),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 BlocBuilder<UserCreateBloc, UserCreateState>(
//                   builder: (context, state) {
//                     return ElevatedButton(
//                       onPressed: state is UserCreateLoading ? null : _submitUser,
//                       child: Text(
//                         state is UserCreateLoading ? "Saving..." : "Save",
//                         style: textTheme.bodyMedium!.copyWith(
//                           color: appTheme.white,
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 BlocBuilder<UserCreateBloc, UserCreateState>(
//                   builder: (context, state) {
//                     if (state is UserCreateSuccess) {
//                       return ListView.separated(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: state.createdUserList.length,
//                         separatorBuilder: (context, index) =>
//                         const SizedBox(height: 10),
//                         itemBuilder: (context, index) {
//                           final createdUser = state.createdUserList[index];
//
//                           return Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 5,
//                             ),
//                             decoration: BoxDecoration(
//                               borderRadius: const BorderRadius.only(
//                                 bottomLeft: Radius.circular(10),
//                                 bottomRight: Radius.circular(10),
//                               ),
//                               border: Border(
//                                 bottom: BorderSide(
//                                   color: appTheme.primary,
//                                   width: 3,
//                                 ),
//                               ),
//                             ),
//                             child: Column(
//                               children: [
//                                 Row(
//                                   mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       "User ID",
//                                       style: textTheme.bodyMedium!,
//                                     ),
//                                     Flexible(
//                                       child: Text(
//                                         createdUser.userId ?? "",
//                                         textAlign: TextAlign.right,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: textTheme.bodySmall!.copyWith(
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 5),
//
//                                 Row(
//                                   mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       "User Name",
//                                       style: textTheme.bodyMedium!,
//                                     ),
//                                     Flexible(
//                                       child: Text(
//                                         createdUser.userName ?? "",
//                                         textAlign: TextAlign.right,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: textTheme.bodySmall!,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 5),
//
//                                 Row(
//                                   mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       "Apps User ID",
//                                       style: textTheme.bodyMedium!,
//                                     ),
//                                     Flexible(
//                                       child: Text(
//                                         createdUser.appUserId ?? "",
//                                         textAlign: TextAlign.right,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: textTheme.bodySmall!,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 5),
//
//                                 Row(
//                                   mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       "Mobile No",
//                                       style: textTheme.bodyMedium!,
//                                     ),
//                                     Flexible(
//                                       child: Text(
//                                         createdUser.mobileNo ?? "",
//                                         textAlign: TextAlign.right,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: textTheme.bodySmall!,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       );
//                     }
//
//                     return const SizedBox.shrink();
//                   },
//                 ),
//
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }





import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_lable_wth_textfield.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_2_screen/bloc/user_create_bloc.dart';

class SysAdminC2Screen extends StatelessWidget {
  const SysAdminC2Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "SYSTEM-ADMINISTRATOR-C-2-SCREEN";
  static const String routePath = "/SYSTEM-ADMINISTRATOR-C-2-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Password show/hide
        BlocProvider(
          create: (context) => VariableStateHandlerCubit<bool>(),
        ),

        // Create user
        BlocProvider(
          create: (context) => UserCreateBloc(getService()),
        ),
      ],
      child: SysAdminC2ScreenBody(
        fromName: fromName,
      ),
    );
  }
}

class SysAdminC2ScreenBody extends StatefulWidget {
  const SysAdminC2ScreenBody({
    super.key,
    required this.fromName,
  });

  final String fromName;

  @override
  State<SysAdminC2ScreenBody> createState() =>
      _SysAdminC2ScreenBodyState();
}

class _SysAdminC2ScreenBodyState
    extends State<SysAdminC2ScreenBody> {
  // ============================================================
  // USER NAME
  // ============================================================
  final TextEditingController userNameTextController =
  TextEditingController();

  final FocusNode userNameFocusNode = FocusNode();

  // ============================================================
  // DESIGNATION
  // ============================================================
  final TextEditingController desigTextController =
  TextEditingController();

  final FocusNode desigFocusNode = FocusNode();

  // ============================================================
  // DEPARTMENT
  // ============================================================
  final TextEditingController deptTextController =
  TextEditingController();

  final FocusNode deptFocusNode = FocusNode();

  // ============================================================
  // USER ID
  // ============================================================
  final TextEditingController userIdTextController =
  TextEditingController();

  final FocusNode userIdFocusNode = FocusNode();

  // ============================================================
  // SELECT USER - LOGGED USER
  // ============================================================
  final TextEditingController selectUserTextController =
  TextEditingController();

  final FocusNode selectUserFocusNode = FocusNode();

  // ============================================================
  // APPS USER NAME - LOGGED USER
  // ============================================================
  final TextEditingController appUserTextController =
  TextEditingController();

  final FocusNode appUserFocusNode = FocusNode();

  // ============================================================
  // MOBILE
  // ============================================================
  final TextEditingController mobileTextController =
  TextEditingController();

  final FocusNode mobileFocusNode = FocusNode();

  // ============================================================
  // PASSWORD
  // ============================================================
  final TextEditingController passTextController =
  TextEditingController();

  final FocusNode passFocusNode = FocusNode();

  // ============================================================
  // LOGGED USER
  // ============================================================
  late UserInfoModel loggedUser;

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  // ============================================================
  // INIT STATE
  // ============================================================
  @override
  void initState() {
    super.initState();

    // ----------------------------------------------------------
    // GET CURRENT LOGGED-IN USER
    // ----------------------------------------------------------
    loggedUser =
    context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    // ----------------------------------------------------------
    // SET LOGGED USER DATA
    // ----------------------------------------------------------

    // Select User
    selectUserTextController.text =
        loggedUser.userId.toString();

    // Apps User Name
    appUserTextController.text =
        loggedUser.userName.toString();

    debugPrint(
      "==========================================",
    );
    debugPrint(
      "LOGGED USER ID   => ${loggedUser.userId}",
    );
    debugPrint(
      "LOGGED USER NAME => ${loggedUser.userName}",
    );
    debugPrint(
      "==========================================",
    );

    // Password initially hidden
    context
        .read<VariableStateHandlerCubit<bool>>()
        .update(true);
  }

  // ============================================================
  // DISPOSE
  // ============================================================
  @override
  void dispose() {
    userNameTextController.dispose();
    userNameFocusNode.dispose();

    userIdTextController.dispose();
    userIdFocusNode.dispose();

    selectUserTextController.dispose();
    selectUserFocusNode.dispose();

    appUserTextController.dispose();
    appUserFocusNode.dispose();

    mobileTextController.dispose();
    mobileFocusNode.dispose();

    passTextController.dispose();
    passFocusNode.dispose();

    deptTextController.dispose();
    deptFocusNode.dispose();

    desigTextController.dispose();
    desigFocusNode.dispose();

    super.dispose();
  }

  // ============================================================
  // CLEAR FORM
  // ============================================================
  void _clearForm() {
    // New user information clear হবে
    userIdTextController.clear();
    userNameTextController.clear();
    desigTextController.clear();
    deptTextController.clear();
    mobileTextController.clear();
    passTextController.clear();

    // ----------------------------------------------------------
    // LOGGED USER INFORMATION CLEAR হবে না
    // ----------------------------------------------------------
    selectUserTextController.text =
        loggedUser.userId.toString();

    appUserTextController.text =
        loggedUser.userName.toString();

    // Password আবার hidden
    context
        .read<VariableStateHandlerCubit<bool>>()
        .update(true);
  }

  // ============================================================
  // SUBMIT USER
  // ============================================================
  void _submitUser() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    debugPrint(
      "==========================================",
    );
    debugPrint("CREATE USER REQUEST");
    debugPrint(
      "LOGGED USER ID => ${loggedUser.userId}",
    );
    debugPrint(
      "APP USER       => ${loggedUser.userId}",
    );
    debugPrint(
      "NEW USER ID    => ${userIdTextController.text.trim()}",
    );
    debugPrint(
      "NEW USER NAME  => ${userNameTextController.text.trim()}",
    );
    debugPrint(
      "==========================================",
    );

    context.read<UserCreateBloc>().add(
      CreateUser(
        // ------------------------------------------------------
        // CURRENT LOGGED USER
        // ------------------------------------------------------
        userId: loggedUser.userId,

        // Previously selectedAppsUser.userId ছিল
        // এখন current logged-in user ID যাবে
        appUser: loggedUser.userId.toString(),

        // ------------------------------------------------------
        // NEW USER INFORMATION
        // ------------------------------------------------------
        deptName: deptTextController.text.trim(),
        desigName: desigTextController.text.trim(),
        mobileNo: mobileTextController.text.trim(),
        newUserId: userIdTextController.text.trim(),
        newUserName:
        userNameTextController.text.trim(),
        passw: passTextController.text,
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: CommonAppBar(
        appBartitle: "admin2${widget.fromName}",
      ),

      bottomNavigationBar:
      const UserDetailsWidget(),

      body: BlocListener<
          UserCreateBloc,
          UserCreateState>(
        listener: (context, state) {
          // ====================================================
          // SUCCESS
          // ====================================================
          if (state is UserCreateSuccess) {
            _clearForm();

            ScaffoldMessenger.of(context)
                .showSnackBar(
              CustomSnackBar.successSnackber(
                message:
                "User Created Successfully",
              ),
            );
          }

          // ====================================================
          // ERROR
          // ====================================================
          if (state is UserCreateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(
              CustomSnackBar.errorSnackber(
                message:
                state.error.toString(),
              ),
            );
          }
        },

        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior
                .onDrag,

            padding:
            const EdgeInsets.symmetric(
              horizontal: 15,
            ),

            child: Column(
              children: [
                const SizedBox(height: 10),

                // =================================================
                // FORM
                // =================================================
                Form(
                  key: formKey,

                  child: Column(
                    children: [
                      // =============================================
                      // USER ID
                      // =============================================
                      CommonLableWthTextField(
                        lableName: "User Id",
                        focusNode:
                        userIdFocusNode,
                        textController:
                        userIdTextController,
                        keyboardType:
                        TextInputType.text,
                        onChanged: (value) {},
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return "Please Enter User Id";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // =============================================
                      // USER NAME
                      // =============================================
                      CommonLableWthTextField(
                        lableName: "User Name",
                        focusNode:
                        userNameFocusNode,
                        textController:
                        userNameTextController,
                        keyboardType:
                        TextInputType.text,
                        onChanged: (value) {},
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return "Please Enter User Name";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // =============================================
                      // DESIGNATION
                      // =============================================
                      CommonLableWthTextField(
                        lableName:
                        "Designation",
                        focusNode:
                        desigFocusNode,
                        textController:
                        desigTextController,
                        keyboardType:
                        TextInputType.text,
                        onChanged: (value) {},
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return "Please Enter Designation";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // =============================================
                      // DEPARTMENT
                      // =============================================
                      CommonLableWthTextField(
                        lableName:
                        "Department",
                        focusNode:
                        deptFocusNode,
                        textController:
                        deptTextController,
                        keyboardType:
                        TextInputType.text,
                        onChanged: (value) {},
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return "Please Enter dept Name";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // =============================================
                      // MOBILE
                      // =============================================
                      CommonLableWthTextField(
                        lableName:
                        "Mobile No",
                        focusNode:
                        mobileFocusNode,
                        textController:
                        mobileTextController,
                        keyboardType:
                        TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter
                              .digitsOnly,
                        ],
                        onChanged: (value) {},
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return "Please Enter Mobile";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // =============================================
                      // PASSWORD
                      // =============================================
                      CommonLableWthTextField(
                        lableName: "Password",

                        obscureText: context
                            .watch<
                            VariableStateHandlerCubit<
                                bool>>()
                            .state!,

                        focusNode:
                        passFocusNode,

                        keyboardType:
                        TextInputType.text,

                        textController:
                        passTextController,

                        onChanged:
                            (value) {},

                        validator: (value) {
                          if (value == null ||
                              value.isEmpty) {
                            return "Please Enter Password";
                          }

                          return null;
                        },

                        suffixIcon:
                        GestureDetector(
                          onTap: () {
                            final bool
                            isObtext =
                            context
                                .read<
                                VariableStateHandlerCubit<
                                    bool>>()
                                .state!;

                            context
                                .read<
                                VariableStateHandlerCubit<
                                    bool>>()
                                .update(
                              !isObtext,
                            );
                          },

                          child: Icon(
                            color:
                            appTheme.primary,

                            context
                                .watch<
                                VariableStateHandlerCubit<
                                    bool>>()
                                .state!
                                ? Icons
                                .remove_red_eye_outlined
                                : Icons
                                .remove_red_eye,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      // =============================================
                      // LOGGED USER INFORMATION
                      // =============================================
                      Row(
                        children: [
                          // -----------------------------------------
                          // SELECT USER
                          // Logged user ID
                          // -----------------------------------------
                          Expanded(
                            child:
                            CommonTextFieldWidget(
                              readOnly: true,
                              controller:
                              selectUserTextController,
                              focusNode:
                              selectUserFocusNode,
                              labelText:
                              "Select User",
                            ),
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          // -----------------------------------------
                          // APPS USER NAME
                          // Logged user name
                          // -----------------------------------------
                          Expanded(
                            child:
                            CommonTextFieldWidget(
                              readOnly: true,
                              controller:
                              appUserTextController,
                              focusNode:
                              appUserFocusNode,
                              labelText:
                              "Apps User Name",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                // =================================================
                // SAVE BUTTON
                // =================================================
                BlocBuilder<
                    UserCreateBloc,
                    UserCreateState>(
                  builder: (context, state) {
                    return ElevatedButton(
                      onPressed:
                      state
                      is UserCreateLoading
                          ? null
                          : _submitUser,

                      child: Text(
                        state
                        is UserCreateLoading
                            ? "Saving..."
                            : "Save",

                        style: textTheme
                            .bodyMedium!
                            .copyWith(
                          color:
                          appTheme.white,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(
                  height: 15,
                ),

                // =================================================
                // CREATED USER LIST
                // =================================================
                BlocBuilder<
                    UserCreateBloc,
                    UserCreateState>(
                  builder: (context, state) {
                    if (state
                    is UserCreateSuccess) {
                      return ListView
                          .separated(
                        shrinkWrap: true,

                        physics:
                        const NeverScrollableScrollPhysics(),

                        itemCount: state
                            .createdUserList
                            .length,

                        separatorBuilder:
                            (context, index) =>
                        const SizedBox(
                          height: 10,
                        ),

                        itemBuilder:
                            (context, index) {
                          final createdUser =
                          state
                              .createdUserList[
                          index];

                          return Container(
                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),

                            decoration:
                            BoxDecoration(
                              borderRadius:
                              const BorderRadius
                                  .only(
                                bottomLeft:
                                Radius
                                    .circular(
                                  10,
                                ),
                                bottomRight:
                                Radius
                                    .circular(
                                  10,
                                ),
                              ),

                              border: Border(
                                bottom:
                                BorderSide(
                                  color:
                                  appTheme
                                      .primary,
                                  width: 3,
                                ),
                              ),
                            ),

                            child: Column(
                              children: [
                                // =================================
                                // USER ID
                                // =================================
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                                  children: [
                                    Text(
                                      "User ID",
                                      style:
                                      textTheme
                                          .bodyMedium!,
                                    ),

                                    Flexible(
                                      child:
                                      Text(
                                        createdUser
                                            .userId ??
                                            "",
                                        textAlign:
                                        TextAlign
                                            .right,
                                        overflow:
                                        TextOverflow
                                            .ellipsis,
                                        style:
                                        textTheme
                                            .bodySmall!
                                            .copyWith(
                                          fontWeight:
                                          FontWeight
                                              .bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height: 5,
                                ),

                                // =================================
                                // USER NAME
                                // =================================
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                                  children: [
                                    Text(
                                      "User Name",
                                      style:
                                      textTheme
                                          .bodyMedium!,
                                    ),

                                    Flexible(
                                      child:
                                      Text(
                                        createdUser
                                            .userName ??
                                            "",
                                        textAlign:
                                        TextAlign
                                            .right,
                                        overflow:
                                        TextOverflow
                                            .ellipsis,
                                        style:
                                        textTheme
                                            .bodySmall!,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height: 5,
                                ),

                                // =================================
                                // APPS USER ID
                                // =================================
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                                  children: [
                                    Text(
                                      "Apps User ID",
                                      style:
                                      textTheme
                                          .bodyMedium!,
                                    ),

                                    Flexible(
                                      child:
                                      Text(
                                        createdUser
                                            .appUserId ??
                                            "",
                                        textAlign:
                                        TextAlign
                                            .right,
                                        overflow:
                                        TextOverflow
                                            .ellipsis,
                                        style:
                                        textTheme
                                            .bodySmall!,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                  height: 5,
                                ),

                                // =================================
                                // MOBILE NO
                                // =================================
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceBetween,
                                  children: [
                                    Text(
                                      "Mobile No",
                                      style:
                                      textTheme
                                          .bodyMedium!,
                                    ),

                                    Flexible(
                                      child:
                                      Text(
                                        createdUser
                                            .mobileNo ??
                                            "",
                                        textAlign:
                                        TextAlign
                                            .right,
                                        overflow:
                                        TextOverflow
                                            .ellipsis,
                                        style:
                                        textTheme
                                            .bodySmall!,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }

                    return const SizedBox
                        .shrink();
                  },
                ),

                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}