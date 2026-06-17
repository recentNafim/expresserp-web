

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class EnergyC5Screen extends StatefulWidget {
  const EnergyC5Screen({super.key, required this.fromName});

  static const String routeName = "ENERGY-C-5-SCREEN";
  static const String routePath = "/ENERGY-C-5-SCREEN";

  final String fromName;

  @override
  State<EnergyC5Screen> createState() => _EnergyC5Screen();
}

class _EnergyC5Screen extends State<EnergyC5Screen> {
  late UserInfoModel loggedUser;



  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();

  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Text("data"),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

