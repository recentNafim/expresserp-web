

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

import '../../../../app_data/models/user_info_model.dart';
import '../../../../app_dependency/di_container.dart';
import '../../../../config/app_config.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC43Screen extends StatelessWidget {
  const OpmC43Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-43-SCREEN";
  static const String routePath = "/OPM-C-43-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC43Body(fromName: fromName);
  }
}

class _OpmC43Body extends StatefulWidget {
  const _OpmC43Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC43Body> createState() => _OpmC43BodyState();
}

class _OpmC43BodyState extends State<_OpmC43Body> {

  UserInfoModel? loggedUser;



  @override
  void initState() {

    final UserInfoModel? user =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;
    super.initState();

  }

  @override
  void dispose() {

    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: Text("data")
      ),
    );
  }


}




