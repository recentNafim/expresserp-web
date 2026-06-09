


import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

import '../../../../app_data/models/user_info_model.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC44Screen extends StatelessWidget {
  const OpmC44Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-44-SCREEN";
  static const String routePath = "/OPM-C-44-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC44Body(fromName: fromName);
  }
}

class _OpmC44Body extends StatefulWidget {
  const _OpmC44Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC44Body> createState() => _OpmC44BodyState();
}

class _OpmC44BodyState extends State<_OpmC44Body> {
  UserInfoModel? loggedUser;

  @override
  void initState() {
    super.initState();
    final UserInfoModel? user =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;
    loggedUser = user;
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
        child: Text("data"),
      ),
    );
  }
}

