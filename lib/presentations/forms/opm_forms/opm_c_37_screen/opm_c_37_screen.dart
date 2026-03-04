







import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:image_picker/image_picker.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// ✅ project imports
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/item_stock_list_response.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';

import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/item_stock_list_bloc.dart';

import '../../../../config/app_config.dart';

// ✅ তোমার ORDS অনুযায়ী এটা ঠিক করে দিও
const String MOLD_REGISTER_PATH = '/ords/rpro/MOLD/register';

class OpmC37Screen extends StatelessWidget {
  const OpmC37Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-37-SCREEN";
  static const String routePath = "/OPM-C-37-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(create: (_) => ItemStockListBloc(getService())),
      ],
      child: _OpmC37Body(fromName: fromName),
    );
  }
}

class _OpmC37Body extends StatefulWidget {
  const _OpmC37Body({required this.fromName});
  final String fromName;

  @override
  State<_OpmC37Body> createState() => _OpmC37BodyState();
}

class _OpmC37BodyState extends State<_OpmC37Body> {
  late final UserInfoModel loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");
    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  // ===== Form state =====
  final _formKey = GlobalKey<FormState>();

  // ✅ mold_code auto generate => no field
  String? generatedMoldCode; // from API response (if returns)
  String? moldId;
  String? qrData;

  // ✅ keep only required inputs
  final moldNameCtrl = TextEditingController();
  final supplierCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  DateTime? purchaseDate;

  final List<File> photos = [];
  bool isSubmitting = false;

  // ✅ MULTIPLE products
  final List<ItemStock> selectedProducts = [];

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
  }

  @override
  void dispose() {
    moldNameCtrl.dispose();
    supplierCtrl.dispose();
    notesCtrl.dispose();
    super.dispose();
  }










  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "Mold Register ${widget.fromName}"),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // _sectionTitle("Select Organization & Add Multiple Products"),
                // const SizedBox(height: 12),


                // const SizedBox(height: 16),






              ],
            ),
          ),
        ),
      ),
    );
  }
}
