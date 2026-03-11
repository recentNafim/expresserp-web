

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';


class EnergyC2Screen extends StatefulWidget {
  const EnergyC2Screen({super.key, required this.fromName});

  static const String routeName = "ENERGY-C-2-SCREEN";
  static const String routePath = "/ENERGY-C-2-SCREEN";

  final String fromName;

  @override
  State<EnergyC2Screen> createState() => _EnergyC2Screen();
}

class _EnergyC2Screen extends State<EnergyC2Screen> {



  late UserInfoModel loggedUser;




  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();
  }

  @override
  void dispose() {

    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    return Builder(
      // ✅ ctx is under BlocProvider<DisplayRoomBloc>
      builder: (ctx) {
        return Scaffold(
          appBar: CommonAppBar(appBartitle: widget.fromName),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [

              ],
            ),





          ),
          bottomNavigationBar: const UserDetailsWidget(),
        );
      },
    );
  }


}




