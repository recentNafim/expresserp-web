

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_on_hand_qty_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/inv_c15_pdf_service.dart';

import '../../../../core/utils/healper_functions.dart';

class InvC15Screen extends StatelessWidget {
  const InvC15Screen({super.key, required this.fromName});
  static const String routeName = "INV-C-15-SCREEN";
  static const String routePath = "/INV-C-15-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GrnRcvBloc(getService())),
        BlocProvider(create: (context) => RackQrCubit()),
        BlocProvider(create: (context) => ItemQrCubit()),
      ],
      child: InvC15ScreenBody(fromName: fromName),
    );
  }
}

class InvC15ScreenBody extends StatefulWidget {
  const InvC15ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<InvC15ScreenBody> createState() => _InvC15ScreenBodyState();
}

class _InvC15ScreenBodyState extends State<InvC15ScreenBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ===== Controllers =====
  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController itemCodeController = TextEditingController();
  final TextEditingController unitPerBoxController = TextEditingController();
  final TextEditingController perUnitWeightController = TextEditingController();
  final TextEditingController dimensionController = TextEditingController();
  final TextEditingController locatorController = TextEditingController();

  // ===== FocusNodes =====
  final FocusNode itemNameFocus = FocusNode();
  final FocusNode itemCodeFocus = FocusNode();
  final FocusNode unitPerBoxFocus = FocusNode();
  final FocusNode perUnitWeightFocus = FocusNode();
  final FocusNode dimensionFocus = FocusNode();
  final FocusNode locatorFocus = FocusNode();

  bool _isSubmitting = false;

  // ===== existing =====
  TextEditingController lotNoController = TextEditingController();
  FocusNode lotNoFocusNode = FocusNode();
  UserBatchQrData? grnQr;
  MobileScannerController controller = MobileScannerController();

  List<String> rackQrData = [];
  late UserInfoModel loggedUser;

  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();
  }

  @override
  void dispose() {
    itemNameController.dispose();
    itemCodeController.dispose();
    unitPerBoxController.dispose();
    perUnitWeightController.dispose();
    dimensionController.dispose();
    locatorController.dispose();

    itemNameFocus.dispose();
    itemCodeFocus.dispose();
    unitPerBoxFocus.dispose();
    perUnitWeightFocus.dispose();
    dimensionFocus.dispose();
    locatorFocus.dispose();

    lotNoController.dispose();
    lotNoFocusNode.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() => _isSubmitting = false);
    itemNameController.clear();
    itemCodeController.clear();
    unitPerBoxController.clear();
    perUnitWeightController.clear();
    dimensionController.clear();
    locatorController.clear();

    itemNameFocus.unfocus();
    itemCodeFocus.unfocus();
    unitPerBoxFocus.unfocus();
    perUnitWeightFocus.unfocus();
    dimensionFocus.unfocus();
    locatorFocus.unfocus();
  }





  Future<void> _submit() async {
    if (_isSubmitting) return;

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isSubmitting = true);

    try {
      // ✅ Build data from form fields
      final data = InvC15LabelData(
        itemName: itemNameController.text.trim(),
        itemCode: itemCodeController.text.trim(),
        unitsPerBox: unitPerBoxController.text.trim(),
        perUnitPrice: perUnitWeightController.text.trim(),
        dimension: dimensionController.text.trim(),
        locator: locatorController.text.trim(),
      );

      log("INV-C-15 FORM DATA => ${data.toJson()}");

      // ✅ Option B: Preview + Print (No file save, No open_filex)
      await InvC15PdfService.previewAndPrint(data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Print Preview Opened ✅")),
      );

      // চাইলে preview/print এর পরে form reset করতে পারো
      // _resetForm();
    } catch (e, st) {
      log("INV-C-15 PDF/PRINT ERROR => $e", stackTrace: st);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("PDF/Print Failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }








  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: BlocListener<GrnRcvBloc, GrnRcvState>(
        listener: (context, state) {
          if (state.isSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("Receive Successful"),
                backgroundColor: appTheme.primary,
              ),
            );

            lotNoController.clear();
            lotNoFocusNode.unfocus();

            context.read<ItemQrCubit>().resetItemData();
            context.read<RackQrCubit>().resetRackData();

            _resetForm();
          } else if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Receive Failed: ${state.error.toString()}"),
                backgroundColor: Colors.red,
              ),
            );
            setState(() => _isSubmitting = false);
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // ===== Item Name =====
                  CommonTextFieldWidget(
                    controller: itemNameController,
                    focusNode: itemNameFocus,
                    labelText: "Item Name",
                    hintText: "Enter item name",
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Item Name required";
                      }
                      return null;
                    },
                    onChanged: (v) {
                      // optional auto-next when user types enough
                      // (এটা চাইলে remove করতে পারো)
                    },
                  ),
                  const SizedBox(height: 12),

                  // ===== Item Code =====
                  CommonTextFieldWidget(
                    controller: itemCodeController,
                    focusNode: itemCodeFocus,
                    labelText: "Item Code",
                    hintText: "Enter item code",
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Item Code required";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // ===== Units per box =====
                  CommonTextFieldWidget(
                    controller: unitPerBoxController,
                    focusNode: unitPerBoxFocus,
                    labelText: "Number of Unit in One Box",
                    hintText: "e.g. 12",
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Units per box required";
                      }
                      final n = int.tryParse(v.trim());
                      if (n == null || n <= 0) return "Enter valid units";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // ===== Per unit weight =====
                  CommonTextFieldWidget(
                    controller: perUnitWeightController,
                    focusNode: perUnitWeightFocus,
                    labelText: "Per Unit Price",
                    hintText: "price",
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,4}'),
                      ),
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Per unit weight required";
                      }
                      final d = double.tryParse(v.trim());
                      if (d == null || d <= 0) return "Enter valid weight";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // ===== Dimension (Optional) =====
                  CommonTextFieldWidget(
                    controller: dimensionController,
                    focusNode: dimensionFocus,
                    labelText: "Dimension (Optional)",
                    hintText: "e.g. 20x10x5 cm",
                    validator: (_) => null,
                  ),
                  const SizedBox(height: 12),

                  // ===== Locator =====
                  CommonTextFieldWidget(
                    controller: locatorController,
                    focusNode: locatorFocus,
                    labelText: "Locator",
                    hintText: "Enter locator",
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return "Locator required";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // ===== Submit button =====
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text(
                        "Submit",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),



                  // InvC15LabelPrintButton(
                  //   validate: () => _formKey.currentState?.validate() ?? false,
                  //   dataBuilder: () => InvC15LabelData(
                  //     itemName: itemNameController.text.trim(),
                  //     itemCode: itemCodeController.text.trim(),
                  //     unitsPerBox: unitPerBoxController.text.trim(),
                  //     perUnitWeight: perUnitWeightController.text.trim(),
                  //     dimension: dimensionController.text.trim(), // optional
                  //     locator: locatorController.text.trim(),
                  //   ),
                  //   onPrinted: _resetForm, // print হওয়ার পরে form clear
                  //   buttonText: "Submit & Print",
                  // ),






                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

