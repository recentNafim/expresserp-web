//
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
//
// // ✅ project imports
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_data/models/item_stock_list_response.dart';
//
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
//
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/item_stock_list_bloc.dart';
//
// import '../../../../config/app_config.dart';
//
// // ✅ তোমার ORDS অনুযায়ী এটা ঠিক করে দিও
// const String MOLD_REGISTER_PATH = '/ords/rpro/MOLD/register';
//
// // ✅ Sample list path (baseUrl + path)
// const String SAMPLE_LIST_PATH = '/ords/rpro/Sample_Customer/Sample_List';
//
// /// =======================================================
// /// ✅ API Model (Sample List Item)
// /// =======================================================
// class SampleListItem {
//   final String creatingOrg;
//   final String org;
//   final String customerCode;
//   final String customerName;
//   final DateTime? sampleCreateDate;
//   final String note;
//   final String responsible;
//   final String itemCode;
//   final String itemName;
//   final String unit;
//   final num qty;
//
//   SampleListItem({
//     required this.creatingOrg,
//     required this.org,
//     required this.customerCode,
//     required this.customerName,
//     required this.sampleCreateDate,
//     required this.note,
//     required this.responsible,
//     required this.itemCode,
//     required this.itemName,
//     required this.unit,
//     required this.qty,
//   });
//
//   factory SampleListItem.fromJson(Map<String, dynamic> j) {
//     DateTime? dt;
//     final rawDate = (j['SAMPLE_CREATE_DATE'] ?? '').toString().trim();
//     if (rawDate.isNotEmpty) {
//       dt = DateTime.tryParse(rawDate); // ISO with Z supported
//     }
//
//     num parseNum(dynamic v) {
//       if (v == null) return 0;
//       if (v is num) return v;
//       return num.tryParse(v.toString()) ?? 0;
//     }
//
//     String s(dynamic v) => (v ?? '').toString().trim();
//
//     return SampleListItem(
//       creatingOrg: s(j['CREATING_ORG']),
//       org: s(j['ORG']),
//       customerCode: s(j['CUSTOMER_CODE']),
//       customerName: s(j['CUSTOMER_NAME']),
//       sampleCreateDate: dt,
//       note: s(j['NOTE']),
//       responsible: s(j['RESPONSIBLE']),
//       itemCode: s(j['ITEM_CODE']),
//       itemName: s(j['ITEM_NAME']),
//       unit: s(j['UNIT']),
//       qty: parseNum(j['QTY']),
//     );
//   }
//
//   String get displayDate {
//     if (sampleCreateDate == null) return '';
//     final local = sampleCreateDate!.toLocal();
//     return DateFormat('dd MMM yyyy').format(local);
//   }
//
//   String get displayItemName {
//     if (itemName.isNotEmpty) return itemName;
//     if (itemCode.isNotEmpty) return "Item ($itemCode)";
//     return "Item";
//   }
//
//   String get displayCustomer {
//     if (customerName.isNotEmpty) return customerName;
//     if (customerCode.isNotEmpty) return customerCode;
//     return "Client";
//   }
//
//   String get displayCodeQtyLine {
//     final code = itemCode.isNotEmpty ? itemCode : "-";
//     final u = unit.isNotEmpty ? unit : "";
//     final qtyTxt = u.isEmpty ? qty.toString() : "${qty.toString()} $u";
//     return "Code: $code  •  Qty: $qtyTxt";
//   }
// }
//
// class OpmC37Screen extends StatelessWidget {
//   const OpmC37Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-37-SCREEN";
//   static const String routePath = "/OPM-C-37-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (_) => VariableStateHandlerCubit<UserOrg>()),
//         BlocProvider(create: (_) => ItemStockListBloc(getService())),
//       ],
//       child: _OpmC37Body(fromName: fromName),
//     );
//   }
// }
//
// class _OpmC37Body extends StatefulWidget {
//   const _OpmC37Body({required this.fromName});
//   final String fromName;
//
//   @override
//   State<_OpmC37Body> createState() => _OpmC37BodyState();
// }
//
// class _OpmC37BodyState extends State<_OpmC37Body> {
//   late final UserInfoModel loggedUser;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final safePath = path.startsWith('/') ? path : '/$path';
//     final uri = Uri.parse("$_baseUrl$safePath");
//     if (query == null) return uri;
//     return uri.replace(
//       queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
//     );
//   }
//
//   // ===== Form state =====
//   final _formKey = GlobalKey<FormState>();
//
//   // ✅ mold_code auto generate => no field
//   String? generatedMoldCode; // from API response (if returns)
//   String? moldId;
//   String? qrData;
//
//   // ✅ keep only required inputs
//   final moldNameCtrl = TextEditingController();
//   final supplierCtrl = TextEditingController();
//   final notesCtrl = TextEditingController();
//
//   DateTime? purchaseDate;
//
//   final List<File> photos = [];
//   bool isSubmitting = false;
//
//   // ✅ MULTIPLE products
//   final List<ItemStock> selectedProducts = [];
//
//   // ============================
//   // ✅ Sample List + Search
//   // ============================
//   bool _loadingSamples = false;
//   final List<SampleListItem> _allSamples = [];
//   final List<SampleListItem> _filteredSamples = [];
//
//   final TextEditingController _searchCtrl = TextEditingController();
//
//   void _showError(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       CustomSnackBar.errorSnackber(message: msg),
//     );
//   }
//
//   Map<String, dynamic> _safeJson(String body) {
//     try {
//       final decoded = jsonDecode(body);
//       if (decoded is Map<String, dynamic>) return decoded;
//       return {"data": decoded};
//     } catch (_) {
//       return {"raw": body};
//     }
//   }
//
//   String _norm(String s) => s.trim().toLowerCase();
//
//   void _applyFilter(String query) {
//     final q = _norm(query);
//
//     if (q.isEmpty) {
//       setState(() {
//         _filteredSamples
//           ..clear()
//           ..addAll(_allSamples);
//       });
//       return;
//     }
//
//     bool containsAny(SampleListItem e) {
//       final customer = _norm(e.customerName);
//       final customerCode = _norm(e.customerCode);
//       final itemName = _norm(e.itemName);
//       final itemCode = _norm(e.itemCode);
//       final org = _norm(e.org);
//
//       return customer.contains(q) ||
//           customerCode.contains(q) ||
//           itemName.contains(q) ||
//           itemCode.contains(q) ||
//           org.contains(q);
//     }
//
//     setState(() {
//       _filteredSamples
//         ..clear()
//         ..addAll(_allSamples.where(containsAny));
//     });
//   }
//
//   Future<void> _fetchSampleList() async {
//     if (_loadingSamples) return;
//     setState(() => _loadingSamples = true);
//
//     try {
//       final res = await http.get(
//         _u(SAMPLE_LIST_PATH),
//         headers: const {"Accept": "application/json"},
//       );
//
//       final j = _safeJson(res.body);
//
//       if (res.statusCode != 200) {
//         throw Exception(
//           "Sample list failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
//         );
//       }
//
//       final List data = (j["data"] is List) ? (j["data"] as List) : [];
//
//       final items = <SampleListItem>[];
//       for (final row in data) {
//         if (row is Map<String, dynamic>) {
//           items.add(SampleListItem.fromJson(row));
//         } else if (row is Map) {
//           items.add(SampleListItem.fromJson(row.cast<String, dynamic>()));
//         }
//       }
//
//       // ✅ latest first (by date)
//       items.sort((a, b) {
//         final da = a.sampleCreateDate ?? DateTime(1970);
//         final db = b.sampleCreateDate ?? DateTime(1970);
//         return db.compareTo(da);
//       });
//
//       _allSamples
//         ..clear()
//         ..addAll(items);
//
//       // ✅ keep current search filter after refresh
//       _applyFilter(_searchCtrl.text);
//     } catch (e) {
//       _showError(e.toString().replaceAll("Exception: ", ""));
//       setState(() {
//         _allSamples.clear();
//         _filteredSamples.clear();
//       });
//     } finally {
//       if (mounted) setState(() => _loadingSamples = false);
//     }
//   }
//
//   void _openSampleDetails(SampleListItem item) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _SampleApiDetailsSheet(item: item),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchSampleList();
//     });
//
//     _searchCtrl.addListener(() {
//       _applyFilter(_searchCtrl.text);
//     });
//   }
//
//   @override
//   void dispose() {
//     moldNameCtrl.dispose();
//     supplierCtrl.dispose();
//     notesCtrl.dispose();
//     _searchCtrl.dispose();
//     super.dispose();
//   }
//
//   Widget _buildSearchBar() {
//     return TextField(
//       controller: _searchCtrl,
//       textInputAction: TextInputAction.search,
//       decoration: InputDecoration(
//         hintText: "Search: customer / item name / item code / org",
//         prefixIcon: const Icon(Icons.search),
//         suffixIcon: _searchCtrl.text.trim().isEmpty
//             ? null
//             : IconButton(
//           onPressed: () {
//             _searchCtrl.clear();
//             FocusScope.of(context).unfocus();
//             _applyFilter("");
//           },
//           icon: const Icon(Icons.close),
//         ),
//         filled: true,
//         fillColor: Colors.black.withOpacity(0.03),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.black.withOpacity(0.10)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.black.withOpacity(0.10)),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//       ),
//     );
//   }
//
//   Widget _buildSampleListUi() {
//     final t = Theme.of(context).textTheme;
//
//     if (_loadingSamples) {
//       return Padding(
//         padding: const EdgeInsets.only(bottom: 6),
//         child: Row(
//           children: const [
//             SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 8),
//             Text("Loading sample list..."),
//           ],
//         ),
//       );
//     }
//
//     if (_filteredSamples.isEmpty) {
//       final isSearching = _searchCtrl.text.trim().isNotEmpty;
//
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: appTheme.primary.withOpacity(0.06),
//           border: Border.all(color: appTheme.primary.withOpacity(0.12)),
//         ),
//         child: Row(
//           children: [
//             Icon(Icons.list_alt, color: appTheme.primary),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 isSearching ? "No match found" : "Sample list empty",
//                 style: t.bodyMedium?.copyWith(color: appTheme.primary),
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return ListView.separated(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _filteredSamples.length,
//       separatorBuilder: (_, __) => const SizedBox(height: 10),
//       itemBuilder: (context, i) {
//         final e = _filteredSamples[i];
//
//         final bg = Colors.green.withOpacity(0.12);
//         final fg = Colors.green;
//
//         return InkWell(
//           onTap: () => _openSampleDetails(e),
//           borderRadius: BorderRadius.circular(12),
//           child: Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               color: appTheme.white,
//               border: Border.all(color: Colors.black.withOpacity(0.06)),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.03),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 )
//               ],
//             ),
//             child: Row(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: Container(
//                     width: 44,
//                     height: 44,
//                     color: Colors.black.withOpacity(0.06),
//                     child: Icon(Icons.inventory_2_outlined, color: appTheme.primary),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // ✅ Title = Item Name, Date right
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               e.displayItemName, // ✅ title
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: t.titleSmall?.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: appTheme.primary,
//                               ),
//                             ),
//                           ),
//                           Text(
//                             e.displayDate.isEmpty ? "-" : e.displayDate,
//                             style: t.bodySmall?.copyWith(
//                               color: Colors.black.withOpacity(0.55),
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       const SizedBox(height: 4),
//
//                       // ✅ Subtitle = Client Name
//                       Text(
//                         e.displayCustomer,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: t.bodySmall?.copyWith(
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black.withOpacity(0.75),
//                         ),
//                       ),
//
//                       const SizedBox(height: 6),
//
//                       // ✅ Code + Qty line (kept)
//                       Text(
//                         e.displayCodeQtyLine,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: t.bodySmall?.copyWith(
//                           color: Colors.black.withOpacity(0.75),
//                         ),
//                       ),
//
//                       const SizedBox(height: 6),
//
//                       // ✅ ORG chip (kept)
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                           decoration: BoxDecoration(
//                             color: bg,
//                             borderRadius: BorderRadius.circular(999),
//                           ),
//                           child: Text(
//                             e.org.isEmpty ? "ORG: -" : "ORG: ${e.org}",
//                             style: t.bodySmall?.copyWith(
//                               color: fg,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Icon(Icons.chevron_right),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: RefreshIndicator(
//           onRefresh: _fetchSampleList,
//           child: SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   // ==========================
//                   // ✅ তোমার existing form widgets এখানে থাকবে
//                   // (আমি list+search integrate করে দিলাম)
//                   // ==========================
//                   // ... organization/product fields etc.
//
//                   const SizedBox(height: 10),
//
//                   // ==========================
//                   // ✅ Sample List section + Search
//                   // ==========================
//                   _SectionCard(
//                     title: "Sample List",
//                     trailing: Text(
//                       _loadingSamples ? "" : "${_filteredSamples.length} items",
//                       style: t.bodySmall?.copyWith(color: appTheme.primary),
//                     ),
//                     child: Column(
//                       children: [
//                         _buildSearchBar(),
//                         const SizedBox(height: 10),
//                         _buildSampleListUi(),
//                       ],
//                     ),
//                   ),
//
//                   const SizedBox(height: 18),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /// =======================================================
// /// ✅ Section card (same style)
// /// =======================================================
// class _SectionCard extends StatelessWidget {
//   const _SectionCard({
//     required this.title,
//     required this.child,
//     this.trailing,
//   });
//
//   final String title;
//   final Widget child;
//   final Widget? trailing;
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: appTheme.white,
//         border: Border.all(color: Colors.black.withOpacity(0.06)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   title,
//                   style: t.titleSmall?.copyWith(fontWeight: FontWeight.bold),
//                 ),
//               ),
//               if (trailing != null) trailing!,
//             ],
//           ),
//           const SizedBox(height: 10),
//           child,
//         ],
//       ),
//     );
//   }
// }
//
// /// =======================================================
// /// ✅ Bottom sheet details (tap on list item)
// /// =======================================================
// class _SampleApiDetailsSheet extends StatelessWidget {
//   const _SampleApiDetailsSheet({required this.item});
//   final SampleListItem item;
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     return Container(
//       margin: const EdgeInsets.only(top: 60),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: appTheme.white,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     "Sample Details",
//                     style: t.titleMedium?.copyWith(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 InkWell(
//                   onTap: () => Navigator.pop(context),
//                   child: Container(
//                     padding: const EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: Colors.black.withOpacity(0.06),
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(Icons.close, size: 18),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             _kv(context, "Product", item.itemName),
//             _kv(context, "Qty", item.qty.toString()),
//             _kv(context, "Unit", item.unit),
//             _kv(context, "Item Code", item.itemCode),
//             _kv(context, "ORG", item.org),
//             _kv(context, "Customer Name", item.customerName),
//             _kv(context, "Creating Org", item.creatingOrg),
//             // _kv(context, "Customer Code", item.customerCode),
//             _kv(context, "Create Date", item.displayDate),
//             _kv(context, "Responsible", item.responsible),
//
//             if (item.note.isNotEmpty) _kv(context, "Note", item.note),
//             const SizedBox(height: 50),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _kv(BuildContext context, String k, String v) {
//     final t = Theme.of(context).textTheme;
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 110,
//             child: Text(
//               k,
//               style: t.bodySmall?.copyWith(
//                 color: Colors.black.withOpacity(0.55),
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               v.trim().isEmpty ? "-" : v,
//               style: t.bodySmall?.copyWith(color: Colors.black.withOpacity(0.85)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }















import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// ✅ project imports
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/item_stock_list_response.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';

import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/item_stock_list_bloc.dart';

import '../../../../config/app_config.dart';

// ✅ IMPORTANT:
// এই import path টা তোমার file location অনুযায়ী ঠিক করে নিও
import '../opm_c_26_screen/widget/opm_c26_pdf_service.dart';


// ✅ তোমার ORDS অনুযায়ী এটা ঠিক করে দিও
const String MOLD_REGISTER_PATH = '/ords/rpro/MOLD/register';

// ✅ Sample list path (baseUrl + path)
const String SAMPLE_LIST_PATH = '/ords/rpro/Sample_Customer/Sample_List';

/// =======================================================
/// ✅ API Model (Sample List Item)
/// =======================================================
class SampleListItem {
  final String creatingOrg;
  final String org;
  final String customerCode;
  final String customerName;
  final DateTime? sampleCreateDate;
  final String note;
  final String responsible;
  final String itemCode;
  final String itemName;
  final String unit;
  final num qty;

  // ✅ optional printable fields
  final String headerId;
  final String detailId;
  final String weight;
  final String dimension;
  final String packaging;

  SampleListItem({
    required this.creatingOrg,
    required this.org,
    required this.customerCode,
    required this.customerName,
    required this.sampleCreateDate,
    required this.note,
    required this.responsible,
    required this.itemCode,
    required this.itemName,
    required this.unit,
    required this.qty,
    required this.headerId,
    required this.detailId,
    required this.weight,
    required this.dimension,
    required this.packaging,
  });

  factory SampleListItem.fromJson(Map<String, dynamic> j) {
    DateTime? dt;
    final rawDate = (j['SAMPLE_CREATE_DATE'] ?? '').toString().trim();
    if (rawDate.isNotEmpty) {
      dt = DateTime.tryParse(rawDate);
    }

    num parseNum(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v;
      return num.tryParse(v.toString()) ?? 0;
    }

    String s(dynamic v) => (v ?? '').toString().trim();

    return SampleListItem(
      creatingOrg: s(j['CREATING_ORG']),
      org: s(j['ORG']),
      customerCode: s(j['CUSTOMER_CODE']),
      customerName: s(j['CUSTOMER_NAME']),
      sampleCreateDate: dt,
      note: s(j['NOTE']),
      responsible: s(j['RESPONSIBLE']),
      itemCode: s(j['ITEM_CODE']),
      itemName: s(j['ITEM_NAME']),
      unit: s(j['UNIT']),
      qty: parseNum(j['QTY']),

      // ✅ optional API fields for re-print label
      headerId: s(
        j['HEADER_ID'] ??
            j['HDR_ID'] ??
            j['ID'] ??
            j['MASTER_ID'] ??
            '',
      ),
      detailId: s(
        j['DETAIL_ID'] ??
            j['DTL_ID'] ??
            j['SL'] ??
            '',
      ),
      weight: s(j['WEIGHT']),
      dimension: s(j['DIMENSION']),
      packaging: s(j['PACKAGING']),
    );
  }

  String get displayDate {
    if (sampleCreateDate == null) return '';
    final local = sampleCreateDate!.toLocal();
    return DateFormat('dd MMM yyyy').format(local);
  }

  String get displayItemName {
    if (itemName.isNotEmpty) return itemName;
    if (itemCode.isNotEmpty) return "Item ($itemCode)";
    return "Item";
  }

  String get displayCustomer {
    if (customerName.isNotEmpty) return customerName;
    if (customerCode.isNotEmpty) return customerCode;
    return "Client";
  }

  String get displayQtyText {
    if (qty is int) return qty.toString();

    final d = qty.toDouble();
    if (d == d.truncateToDouble()) {
      return d.toInt().toString();
    }
    return qty.toString();
  }

  String get displayCodeQtyLine {
    final code = itemCode.isNotEmpty ? itemCode : "-";
    final u = unit.isNotEmpty ? unit : "";
    final qtyTxt = u.isEmpty ? displayQtyText : "$displayQtyText $u";
    return "Code: $code  •  Qty: $qtyTxt";
  }

  OpmC26LabelData toLabelData() {
    return OpmC26LabelData(
      itemCode: itemCode.isNotEmpty ? itemCode : "-",
      itemName: displayItemName,
      retailer: customerName.isNotEmpty ? customerName : displayCustomer,
      receivedDate: displayDate.isNotEmpty ? displayDate : "-",
      qty: displayQtyText,
      uom: unit.isNotEmpty ? unit : "-",
      weight: weight.isNotEmpty ? weight : "-",
      dimension: dimension.isNotEmpty ? dimension : "-",
      packaging: packaging.isNotEmpty ? packaging : "-",
      headerId: headerId.isNotEmpty ? headerId : "-",
      detailId: detailId.isNotEmpty ? detailId : "-",
    );
  }
}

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
  String? generatedMoldCode;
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

  // ============================
  // ✅ Sample List + Search
  // ============================
  bool _loadingSamples = false;
  final List<SampleListItem> _allSamples = [];
  final List<SampleListItem> _filteredSamples = [];

  final TextEditingController _searchCtrl = TextEditingController();

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      CustomSnackBar.errorSnackber(message: msg),
    );
  }

  Map<String, dynamic> _safeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {"data": decoded};
    } catch (_) {
      return {"raw": body};
    }
  }

  String _norm(String s) => s.trim().toLowerCase();

  void _applyFilter(String query) {
    final q = _norm(query);

    if (q.isEmpty) {
      setState(() {
        _filteredSamples
          ..clear()
          ..addAll(_allSamples);
      });
      return;
    }

    bool containsAny(SampleListItem e) {
      final customer = _norm(e.customerName);
      final customerCode = _norm(e.customerCode);
      final itemName = _norm(e.itemName);
      final itemCode = _norm(e.itemCode);
      final org = _norm(e.org);

      return customer.contains(q) ||
          customerCode.contains(q) ||
          itemName.contains(q) ||
          itemCode.contains(q) ||
          org.contains(q);
    }

    setState(() {
      _filteredSamples
        ..clear()
        ..addAll(_allSamples.where(containsAny));
    });
  }

  Future<void> _fetchSampleList() async {
    if (_loadingSamples) return;
    setState(() => _loadingSamples = true);

    try {
      final res = await http.get(
        _u(SAMPLE_LIST_PATH),
        headers: const {"Accept": "application/json"},
      );

      final j = _safeJson(res.body);

      if (res.statusCode != 200) {
        throw Exception(
          "Sample list failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
        );
      }

      final List data = (j["data"] is List) ? (j["data"] as List) : [];

      final items = <SampleListItem>[];
      for (final row in data) {
        if (row is Map<String, dynamic>) {
          items.add(SampleListItem.fromJson(row));
        } else if (row is Map) {
          items.add(SampleListItem.fromJson(row.cast<String, dynamic>()));
        }
      }

      // ✅ latest first (by date)
      items.sort((a, b) {
        final da = a.sampleCreateDate ?? DateTime(1970);
        final db = b.sampleCreateDate ?? DateTime(1970);
        return db.compareTo(da);
      });

      _allSamples
        ..clear()
        ..addAll(items);

      _applyFilter(_searchCtrl.text);
    } catch (e) {
      _showError(e.toString().replaceAll("Exception: ", ""));
      setState(() {
        _allSamples.clear();
        _filteredSamples.clear();
      });
    } finally {
      if (mounted) setState(() => _loadingSamples = false);
    }
  }

  void _openSampleDetails(SampleListItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SampleApiDetailsSheet(item: item),
    );
  }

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSampleList();
    });

    _searchCtrl.addListener(() {
      _applyFilter(_searchCtrl.text);
    });
  }

  @override
  void dispose() {
    moldNameCtrl.dispose();
    supplierCtrl.dispose();
    notesCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchCtrl,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: "Search: customer / item name / item code / org",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchCtrl.text.trim().isEmpty
            ? null
            : IconButton(
          onPressed: () {
            _searchCtrl.clear();
            FocusScope.of(context).unfocus();
            _applyFilter("");
          },
          icon: const Icon(Icons.close),
        ),
        filled: true,
        fillColor: Colors.black.withOpacity(0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.black.withOpacity(0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.black.withOpacity(0.10)),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildSampleListUi() {
    final t = Theme.of(context).textTheme;

    if (_loadingSamples) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: const [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text("Loading sample list..."),
          ],
        ),
      );
    }

    if (_filteredSamples.isEmpty) {
      final isSearching = _searchCtrl.text.trim().isNotEmpty;

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: appTheme.primary.withOpacity(0.06),
          border: Border.all(color: appTheme.primary.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Icon(Icons.list_alt, color: appTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isSearching ? "No match found" : "Sample list empty",
                style: t.bodyMedium?.copyWith(color: appTheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredSamples.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final e = _filteredSamples[i];

        final bg = Colors.green.withOpacity(0.12);
        final fg = Colors.green;

        return InkWell(
          onTap: () => _openSampleDetails(e),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: appTheme.white,
              border: Border.all(color: Colors.black.withOpacity(0.06)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 44,
                    height: 44,
                    color: Colors.black.withOpacity(0.06),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: appTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.displayItemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: appTheme.primary,
                              ),
                            ),
                          ),
                          Text(
                            e.displayDate.isEmpty ? "-" : e.displayDate,
                            style: t.bodySmall?.copyWith(
                              color: Colors.black.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        e.displayCustomer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.black.withOpacity(0.75),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        e.displayCodeQtyLine,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(
                          color: Colors.black.withOpacity(0.75),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            e.org.isEmpty ? "ORG: -" : "ORG: ${e.org}",
                            style: t.bodySmall?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchSampleList,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  _SectionCard(
                    title: "Sample List",
                    trailing: Text(
                      _loadingSamples ? "" : "${_filteredSamples.length} items",
                      style: t.bodySmall?.copyWith(color: appTheme.primary),
                    ),
                    child: Column(
                      children: [
                        _buildSearchBar(),
                        const SizedBox(height: 10),
                        _buildSampleListUi(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// =======================================================
/// ✅ Section card (same style)
/// =======================================================
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: appTheme.white,
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// =======================================================
/// ✅ Bottom sheet details (tap on list item)
/// =======================================================
class _SampleApiDetailsSheet extends StatelessWidget {
  const _SampleApiDetailsSheet({required this.item});
  final SampleListItem item;

  Future<void> _onReprint(BuildContext context) async {
    try {
      await OpmC26PdfService.previewAndPrint(item.toLabelData());
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.errorSnackber(
          message: e.toString().replaceAll("Exception: ", ""),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Sample Details",
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.06),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _kv(context, "Product", item.itemName),
            _kv(context, "Qty", item.displayQtyText),
            _kv(context, "Unit", item.unit),
            _kv(context, "Item Code", item.itemCode),
            _kv(context, "ORG", item.org),
            _kv(context, "Customer Name", item.customerName),
            _kv(context, "Creating Org", item.creatingOrg),
            _kv(context, "Create Date", item.displayDate),
            _kv(context, "Responsible", item.responsible),
            if (item.weight.isNotEmpty) _kv(context, "Weight", item.weight),
            if (item.dimension.isNotEmpty) _kv(context, "Dimension", item.dimension),
            if (item.packaging.isNotEmpty) _kv(context, "Packaging", item.packaging),
            if (item.note.isNotEmpty) _kv(context, "Note", item.note),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _onReprint(context),
                icon: const Icon(Icons.print),
                label: const Text("Re-print"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: appTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    final t = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              k,
              style: t.bodySmall?.copyWith(
                color: Colors.black.withOpacity(0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v.trim().isEmpty ? "-" : v,
              style: t.bodySmall?.copyWith(
                color: Colors.black.withOpacity(0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}