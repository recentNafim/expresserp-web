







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

class OpmC35Screen extends StatelessWidget {
  const OpmC35Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-35-SCREEN";
  static const String routePath = "/OPM-C-35-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(create: (_) => ItemStockListBloc(getService())),
      ],
      child: _OpmC35Body(fromName: fromName),
    );
  }
}

class _OpmC35Body extends StatefulWidget {
  const _OpmC35Body({required this.fromName});
  final String fromName;

  @override
  State<_OpmC35Body> createState() => _OpmC35BodyState();
}

class _OpmC35BodyState extends State<_OpmC35Body> {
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

  String _createdByName() {
    final u = loggedUser as dynamic;
    try {
      final v = u.userName;
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    } catch (_) {}
    try {
      final v = u.fullName;
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    } catch (_) {}
    return "UNKNOWN";
  }

  String _fmtDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return "$y-$m-$day";
  }

  bool _alreadyAdded(ItemStock x) {
    final id = x.inventoryItemId ?? -1;
    final code = (x.itemCode ?? "").toString().trim();
    return selectedProducts.any((e) {
      final eid = e.inventoryItemId ?? -2;
      final ecode = (e.itemCode ?? "").toString().trim();
      return (id > 0 && eid == id) || (code.isNotEmpty && ecode == code);
    });
  }

  Future<void> pickPurchaseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
      initialDate: now,
    );
    if (picked == null) return;
    setState(() => purchaseDate = picked);
  }

  Future<void> pickPhoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
    );
    if (x == null) return;
    setState(() => photos.add(File(x.path)));
  }

  Future<String> _fileToBase64(File f) async {
    final bytes = await f.readAsBytes();
    return base64Encode(bytes);
  }

  Future<void> submit() async {
    if (isSubmitting) return;

    // ✅ org required
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (selectedOrg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Organization"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final orgId = selectedOrg.organizationId ?? 0;

    // ✅ at least 1 product required
    if (selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please add at least 1 Product/Item"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ validate remaining fields
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => isSubmitting = true);

    try {
      final photoList = <String>[];
      for (final p in photos) {
        photoList.add(await _fileToBase64(p));
      }

      final productsForApi = selectedProducts.map((e) {
        return {
          "inventory_item_id": e.inventoryItemId ?? 0,
          "item_code": (e.itemCode ?? "").toString().trim(),
          "item_name": (e.itemName ?? "").toString().trim(),
        };
      }).toList();

      final body = {
        "organization_id": orgId,

        // ✅ mold_code auto generate => send null (or omit if your ORDS accepts)
        "mold_code": null,

        "mold_name": moldNameCtrl.text.trim(),

        // ✅ multiple products
        "product_items": productsForApi,
        "product_item_codes": selectedProducts
            .map((e) => (e.itemCode ?? "").toString().trim())
            .where((s) => s.isNotEmpty)
            .toList(),

        // ✅ only required fields kept
        "supplier": supplierCtrl.text.trim(),
        "purchase_date": purchaseDate == null ? null : purchaseDate!.toIso8601String(),
        "notes": notesCtrl.text.trim(),

        // ✅ audit
        "created_by": _createdByName(),
        "created_by_id": loggedUser.userId,

        // ✅ optional photos
        "photos_base64": photoList,
      };

      final uri = _u(MOLD_REGISTER_PATH);

      final res = await http
          .post(
        uri,
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 25));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception("HTTP ${res.statusCode}: ${res.body}");
      }

      final data = jsonDecode(res.body);

      String? id = data["mold_id"]?.toString();
      id ??= data["id"]?.toString();
      id ??= data["MOLD_ID"]?.toString();

      String? code = data["mold_code"]?.toString();
      code ??= data["code"]?.toString();
      code ??= data["MOLD_CODE"]?.toString();

      if (id == null || id.isEmpty) {
        throw Exception("mold_id missing in response: ${res.body}");
      }

      setState(() {
        moldId = id;
        generatedMoldCode = (code != null && code.trim().isNotEmpty) ? code.trim() : null;

        qrData = jsonEncode({
          "mid": id,
          "code": generatedMoldCode ?? "",
          "org": orgId.toString(),
        });
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Mold registered. Now print label.")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Mold submit failed: $e")),
      );
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> printLabel(String qr) async {
    final pdf = pw.Document();
    const double qrSize = 80;

    final itemCount = selectedProducts.length;
    final firstItemCode = itemCount == 0
        ? "-"
        : (selectedProducts.first.itemCode ?? "").toString().trim().isEmpty
        ? "-"
        : (selectedProducts.first.itemCode ?? "").toString().trim();

    pw.Widget kv(String k, String v) {
      final vv = v.trim().isEmpty ? "-" : v.trim();
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 34,
            child: pw.Text("$k:", style: const pw.TextStyle(fontSize: 6.4)),
          ),
          pw.Expanded(
            child: pw.Text(
              vv,
              style: const pw.TextStyle(fontSize: 6.4),
              maxLines: 1,
            ),
          ),
        ],
      );
    }

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,
          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,
          marginTop: 0.05 * PdfPageFormat.cm,
        ),
        build: (_) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(right: 9, left: 9, top: 3, bottom: 3),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    height: qrSize,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black, width: 1),
                      color: PdfColors.white,
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          "MOLD: ${(generatedMoldCode ?? "-").isEmpty ? "-" : (generatedMoldCode ?? "-")}",
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 1,
                        ),
                        pw.Text(
                          moldNameCtrl.text.trim().isEmpty ? "-" : moldNameCtrl.text.trim(),
                          style: pw.TextStyle(
                            fontSize: 7,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black,
                          ),
                          maxLines: 2,
                        ),
                        kv("ID", moldId ?? "-"),
                        kv("Items", itemCount.toString()),
                        kv("1st", firstItemCode),
                        kv("Supplier", supplierCtrl.text.trim()),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 7),
                pw.Container(
                  height: qrSize,
                  width: qrSize,
                  alignment: pw.Alignment.topCenter,
                  child: pw.BarcodeWidget(
                    color: PdfColors.black,
                    barcode: pw.Barcode.qrCode(),
                    width: qrSize,
                    height: qrSize,
                    data: qr,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: "MOLD-${(generatedMoldCode ?? "AUTO").isEmpty ? "AUTO" : (generatedMoldCode ?? "AUTO")}.pdf",
      onLayout: (_) async => pdf.save(),
    );
  }

  Widget _sectionTitle(String t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }

  Widget _productsChips() {
    if (selectedProducts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Text(
          "No product added yet",
          style: TextStyle(color: Colors.grey.shade700),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Added Products (${selectedProducts.length})",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              TextButton(
                onPressed: isSubmitting
                    ? null
                    : () {
                  setState(() => selectedProducts.clear());
                  context.read<ItemStockListBloc>().add(ItemStockListDeselect());
                },
                child: const Text("Clear"),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedProducts.map((e) {
              final code = (e.itemCode ?? "").toString().trim();
              final name = (e.itemName ?? "").toString().trim();
              final label = [
                if (code.isNotEmpty) code,
                if (name.isNotEmpty) name,
              ].join(" - ");

              return Chip(
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Text(
                    label.isEmpty ? "-" : label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                onDeleted: isSubmitting
                    ? null
                    : () {
                  setState(() {
                    selectedProducts.removeWhere((x) {
                      final xid = x.inventoryItemId ?? -1;
                      final id = e.inventoryItemId ?? -2;
                      final xcode = (x.itemCode ?? "").toString().trim();
                      return (id > 0 && xid == id) ||
                          (code.isNotEmpty && xcode == code);
                    });
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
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

                /// ✅ Organization dropdown (INV-C15 style)
                BlocBuilder<UserOrgBloc, UserOrgState>(
                  builder: (context, state) {
                    final orgList =
                    (state is UserOrgSuccess) ? state.userOrg : <UserOrg>[];
                    final enabled = (state is UserOrgSuccess) &&
                        orgList.isNotEmpty &&
                        !isSubmitting;

                    return BlocBuilder<VariableStateHandlerCubit<UserOrg>, UserOrg?>(
                      builder: (context, selectedOrg) {
                        return CustomDropdownSearch<UserOrg>(
                          hintText: "Select Organization",
                          value: selectedOrg,
                          enabled: enabled,
                          items: orgList,
                          validator: (value) =>
                          value == null ? "Please Select Organization" : null,
                          onChanged: (value) {
                            if (value == null) return;

                            context
                                .read<VariableStateHandlerCubit<UserOrg>>()
                                .update(value);

                            // ✅ org change => clear products + reload items
                            setState(() => selectedProducts.clear());
                            context.read<ItemStockListBloc>().add(ItemStockListDeselect());
                            context
                                .read<ItemStockListBloc>()
                                .add(ItemStockListGet(orgId: value.organizationId ?? 0));
                          },
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 12),

                /// ✅ Product dropdown: select করলে list এ ADD হবে (multiple)
                BlocBuilder<ItemStockListBloc, ItemStockListState>(
                  builder: (context, state) {
                    return CustomDropdownSearch<ItemStock>(
                      hintText: "Select Product/Item (Tap to add)",
                      value: null, // ✅ always null so user can add repeatedly
                      enabled: !isSubmitting &&
                          state.isSuccess &&
                          (state.itemStockList?.isNotEmpty ?? false),
                      items: state.itemStockList ?? const [],
                      onChanged: (value) {
                        if (value == null) return;

                        if (_alreadyAdded(value)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("This product already added"),
                              backgroundColor: Colors.orange,
                            ),
                          );
                          return;
                        }

                        setState(() {
                          selectedProducts.add(value);

                          // ✅ if mold name empty, fill once (not overwrite)
                          if (moldNameCtrl.text.trim().isEmpty) {
                            moldNameCtrl.text =
                                (value.itemName ?? "").toString().trim();
                          }
                        });

                        context.read<ItemStockListBloc>().add(ItemStockListDeselect());
                      },
                    );
                  },
                ),

                const SizedBox(height: 10),
                _productsChips(),

                // const SizedBox(height: 16),
                // _sectionTitle("Mold Information"),
                const SizedBox(height: 12),

                /// ✅ Mold Name (required)
                TextFormField(
                  controller: moldNameCtrl,
                  decoration: const InputDecoration(labelText: "Mold Name *"),
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                ),

                const SizedBox(height: 12),

                /// ✅ Supplier + Purchase Date একই row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: supplierCtrl,
                        decoration: const InputDecoration(labelText: "Supplier (optional)"),
                        inputFormatters: [LengthLimitingTextInputFormatter(80)],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isSubmitting ? null : pickPurchaseDate,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            purchaseDate == null
                                ? "Pick Purchase Date"
                                : "Purchase: ${_fmtDate(purchaseDate!)}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: "Notes"),
                  inputFormatters: [LengthLimitingTextInputFormatter(250)],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSubmitting ? null : pickPhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: Text("Add Photo (${photos.length})"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : submit,
                    child: Text(isSubmitting ? "Submitting..." : "Submit Mold", style: TextStyle(color: Colors.white,) ),
                  ),
                ),

                if (moldId != null && qrData != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    "✅ Registered ID: $moldId",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (generatedMoldCode != null && generatedMoldCode!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      "✅ Generated Mold Code: $generatedMoldCode",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => printLabel(qrData!),
                      icon: const Icon(Icons.print,color: Colors.white,),
                      label: const Text("Print Label (PDF + QR)",
                        style: TextStyle(color: Colors.white,),),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
