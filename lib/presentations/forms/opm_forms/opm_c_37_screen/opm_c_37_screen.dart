//
//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
//
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// import '../opm_c_26_screen/widget/opm_c26_pdf_service.dart';
//
// const String SAMPLE_LIST_PATH = '/ords/rpro/Sample_Customer/Sample_List';
//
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
//   final String headerId;
//   final String detailId;
//   final String weight;
//   final String dimension;
//   final String packaging;
//
//   const SampleListItem({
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
//     required this.headerId,
//     required this.detailId,
//     required this.weight,
//     required this.dimension,
//     required this.packaging,
//   });
//
//   factory SampleListItem.fromJson(Map<String, dynamic> json) {
//     return SampleListItem(
//       creatingOrg: _s(json['CREATING_ORG']),
//       org: _s(json['ORG']),
//       customerCode: _s(json['CUSTOMER_CODE']),
//       customerName: _s(json['CUSTOMER_NAME']),
//       sampleCreateDate: _parseDate(_s(json['SAMPLE_CREATE_DATE'])),
//       note: _s(json['NOTE']).isNotEmpty ? _s(json['NOTE']) : _s(json['REMARK']),
//       responsible: _s(json['RESPONSIBLE']),
//       itemCode: _s(json['ITEM_CODE']),
//       itemName: _s(json['ITEM_NAME']),
//       unit: _s(json['UNIT']),
//       qty: _parseNum(json['QTY']),
//       headerId: _s(json['HEADER_ID']),
//       detailId: _s(json['DETAIL_ID']),
//       packaging: _s(json['PACKAGING']),
//       weight: _s(json['WEIGHT']),
//       dimension: _s(json['DIMENSION']),
//     );
//   }
//
//   static String _s(dynamic v) {
//     if (v == null) return '';
//     final s = v.toString().trim();
//     if (s.isEmpty || s.toLowerCase() == 'null') return '';
//     return s;
//   }
//
//   static num _parseNum(dynamic v) {
//     if (v == null) return 0;
//     if (v is num) return v;
//     return num.tryParse(v.toString().trim()) ?? 0;
//   }
//
//   static DateTime? _parseDate(String raw) {
//     if (raw.trim().isEmpty) return null;
//
//     final direct = DateTime.tryParse(raw);
//     if (direct != null) return direct;
//
//     const patterns = [
//       'yyyy-MM-dd',
//       'yyyy-MM-dd HH:mm:ss',
//       'dd/MM/yyyy',
//       'dd-MM-yyyy',
//       'dd MMM yyyy',
//       'dd-MMM-yyyy',
//     ];
//
//     for (final pattern in patterns) {
//       try {
//         return DateFormat(pattern).parseStrict(raw);
//       } catch (_) {}
//     }
//     return null;
//   }
//
//   String get displayDate {
//     if (sampleCreateDate == null) return '';
//     return DateFormat('dd MMM yyyy').format(sampleCreateDate!.toLocal());
//   }
//
//   String get displayItemName {
//     if (itemName.isNotEmpty) return itemName;
//     if (itemCode.isNotEmpty) return 'Item ($itemCode)';
//     return 'Item';
//   }
//
//   String get displayCustomer {
//     if (customerName.isNotEmpty) return customerName;
//     if (customerCode.isNotEmpty) return customerCode;
//     return 'Client';
//   }
//
//   String get displayQtyText {
//     if (qty is int) return qty.toString();
//
//     final d = qty.toDouble();
//     if (d == d.truncateToDouble()) {
//       return d.toInt().toString();
//     }
//     return qty.toString();
//   }
//
//   String get displayCodeQtyLine {
//     final code = itemCode.isNotEmpty ? itemCode : '-';
//     final u = unit.isNotEmpty ? unit : '';
//     final qtyText = u.isEmpty ? displayQtyText : '$displayQtyText $u';
//     return 'Code: $code  •  Qty: $qtyText';
//   }
//
//   OpmC26LabelData toLabelData() {
//     return OpmC26LabelData(
//       itemCode: itemCode.isNotEmpty ? itemCode : '-',
//       itemName: displayItemName,
//       retailer: displayCustomer,
//       receivedDate: displayDate.isNotEmpty ? displayDate : '-',
//       qty: displayQtyText,
//       uom: unit.isNotEmpty ? unit : '-',
//       weight: weight.isNotEmpty ? weight : '-',
//       dimension: dimension.isNotEmpty ? dimension : '-',
//       packaging: packaging.isNotEmpty ? packaging : '-',
//       headerId: headerId.isNotEmpty ? headerId : '-',
//       detailId: detailId.isNotEmpty ? detailId : '-',
//     );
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
//     return _OpmC37Body(fromName: fromName);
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
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   bool _loadingSamples = false;
//   final List<SampleListItem> _allSamples = [];
//   final List<SampleListItem> _filteredSamples = [];
//   final TextEditingController _searchCtrl = TextEditingController();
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
//   @override
//   void initState() {
//     super.initState();
//
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//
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
//     _searchCtrl.dispose();
//     super.dispose();
//   }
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
//       return _norm(e.customerName).contains(q) ||
//           _norm(e.customerCode).contains(q) ||
//           _norm(e.itemName).contains(q) ||
//           _norm(e.itemCode).contains(q) ||
//           _norm(e.org).contains(q) ||
//           _norm(e.headerId).contains(q) ||
//           _norm(e.detailId).contains(q) ||
//           _norm(e.packaging).contains(q) ||
//           _norm(e.weight).contains(q) ||
//           _norm(e.dimension).contains(q);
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
//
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
//       items.sort((a, b) {
//         final da = a.sampleCreateDate ?? DateTime(1970);
//         final db = b.sampleCreateDate ?? DateTime(1970);
//         return db.compareTo(da);
//       });
//
//       if (!mounted) return;
//
//       setState(() {
//         _allSamples
//           ..clear()
//           ..addAll(items);
//
//         _filteredSamples
//           ..clear()
//           ..addAll(items);
//       });
//
//       _applyFilter(_searchCtrl.text);
//     } catch (e) {
//       _showError(e.toString().replaceAll("Exception: ", ""));
//       if (!mounted) return;
//       setState(() {
//         _allSamples.clear();
//         _filteredSamples.clear();
//       });
//     } finally {
//       if (mounted) {
//         setState(() => _loadingSamples = false);
//       }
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
//   Widget _buildSearchBar() {
//     return TextField(
//       controller: _searchCtrl,
//       textInputAction: TextInputAction.search,
//       decoration: InputDecoration(
//         hintText: "Search: customer / item / code / org / id / packaging",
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
//         contentPadding:
//         const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//       ),
//     );
//   }
//
//   Widget _buildSampleListUi() {
//     final t = Theme.of(context).textTheme;
//
//     if (_loadingSamples) {
//       return const Padding(
//         padding: EdgeInsets.only(bottom: 6),
//         child: Row(
//           children: [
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
//                 ),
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
//                     child: Icon(
//                       Icons.inventory_2_outlined,
//                       color: appTheme.primary,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               e.displayItemName,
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
//                       const SizedBox(height: 4),
//                       Text(
//                         e.displayCustomer,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: t.bodySmall?.copyWith(
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black.withOpacity(0.75),
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         e.displayCodeQtyLine,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: t.bodySmall?.copyWith(
//                           color: Colors.black.withOpacity(0.75),
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Wrap(
//                         spacing: 8,
//                         runSpacing: 6,
//                         children: [
//                           _chip(
//                             context,
//                             e.org.isEmpty ? "ORG: -" : "ORG: ${e.org}",
//                             Colors.green,
//                           ),
//                           _chip(
//                             context,
//                             e.detailId.isEmpty
//                                 ? "Detail: -"
//                                 : "Detail: ${e.detailId}",
//                             Colors.blue,
//                           ),
//                           if (e.packaging.isNotEmpty)
//                             _chip(context, e.packaging, Colors.orange),
//                         ],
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
//   Widget _chip(BuildContext context, String text, Color color) {
//     final t = Theme.of(context).textTheme;
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.12),
//         borderRadius: BorderRadius.circular(999),
//       ),
//       child: Text(
//         text,
//         style: t.bodySmall?.copyWith(
//           color: color,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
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
//             child: Column(
//               children: [
//                 const SizedBox(height: 10),
//                 _SectionCard(
//                   title: "Sample List",
//                   trailing: Text(
//                     _loadingSamples ? "" : "${_filteredSamples.length} items",
//                     style: t.bodySmall?.copyWith(color: appTheme.primary),
//                   ),
//                   child: Column(
//                     children: [
//                       _buildSearchBar(),
//                       const SizedBox(height: 10),
//                       _buildSampleListUi(),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 18),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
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
//           ),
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
// class _SampleApiDetailsSheet extends StatelessWidget {
//   const _SampleApiDetailsSheet({required this.item});
//
//   final SampleListItem item;
//
//   Future<void> _onReprint(BuildContext context) async {
//     try {
//       await OpmC26PdfService.previewAndPrint(item.toLabelData());
//     } catch (e) {
//       if (!context.mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         CustomSnackBar.errorSnackber(
//           message: e.toString().replaceAll("Exception: ", ""),
//         ),
//       );
//     }
//   }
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
//             _kv(context, "Product", item.displayItemName),
//             _kv(context, "Qty", item.displayQtyText),
//             _kv(context, "Unit", item.unit),
//             _kv(context, "Item Code", item.itemCode),
//             _kv(context, "Header ID", item.headerId),
//             _kv(context, "Detail ID", item.detailId),
//             _kv(context, "ORG", item.org),
//             _kv(context, "Customer Name", item.displayCustomer),
//             _kv(context, "Creating Org", item.creatingOrg),
//             _kv(context, "Create Date", item.displayDate),
//             _kv(context, "Responsible", item.responsible),
//             if (item.weight.isNotEmpty) _kv(context, "Weight", item.weight),
//             if (item.dimension.isNotEmpty)
//               _kv(context, "Dimension", item.dimension),
//             if (item.packaging.isNotEmpty)
//               _kv(context, "Packaging", item.packaging),
//             if (item.note.isNotEmpty) _kv(context, "Note", item.note),
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: () => _onReprint(context),
//                 icon: const Icon(Icons.print),
//                 label: const Text("Re-print"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: appTheme.primary,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 13),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 40),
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
//               style: t.bodySmall?.copyWith(
//                 color: Colors.black.withOpacity(0.85),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

import '../opm_c_26_screen/widget/opm_c26_pdf_service.dart';

const String SAMPLE_LIST_PATH = '/ords/rpro/Sample_Customer/Sample_List';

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

  final String headerId;
  final String detailId;
  final String weight;
  final String dimension;
  final String packaging;
  final String productDepartment;

  const SampleListItem({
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
    required this.productDepartment,
  });

  factory SampleListItem.fromJson(Map<String, dynamic> json) {
    return SampleListItem(
      creatingOrg: _s(json['CREATING_ORG']),
      org: _s(json['ORG']),
      customerCode: _s(json['CUSTOMER_CODE']),
      customerName: _s(json['CUSTOMER_NAME']),
      sampleCreateDate: _parseDate(_s(json['SAMPLE_CREATE_DATE'])),
      note: _s(json['NOTE']).isNotEmpty ? _s(json['NOTE']) : _s(json['REMARK']),
      responsible: _s(json['RESPONSIBLE']),
      itemCode: _s(json['ITEM_CODE']),
      itemName: _s(json['ITEM_NAME']),
      unit: _s(json['UNIT']),
      qty: _parseNum(json['QTY']),
      headerId: _s(json['HEADER_ID']),
      detailId: _s(json['DETAIL_ID']),
      packaging: _s(json['PACKAGING']),
      weight: _s(json['WEIGHT']),
      dimension: _s(json['DIMENSION']),
      productDepartment: _s(json['PRODUCT_DEPARTMENT']),
    );
  }

  static String _s(dynamic v) {
    if (v == null) return '';
    final s = v.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return '';
    return s;
  }

  static num _parseNum(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    return num.tryParse(v.toString().trim()) ?? 0;
  }

  static DateTime? _parseDate(String raw) {
    if (raw.trim().isEmpty) return null;

    final direct = DateTime.tryParse(raw);
    if (direct != null) return direct;

    const patterns = [
      'yyyy-MM-dd',
      'yyyy-MM-dd HH:mm:ss',
      'dd/MM/yyyy',
      'dd-MM-yyyy',
      'dd MMM yyyy',
      'dd-MMM-yyyy',
    ];

    for (final pattern in patterns) {
      try {
        return DateFormat(pattern).parseStrict(raw);
      } catch (_) {}
    }
    return null;
  }

  String get displayDate {
    if (sampleCreateDate == null) return '';
    return DateFormat('dd MMM yyyy').format(sampleCreateDate!.toLocal());
  }

  String get displayItemName {
    if (itemName.isNotEmpty) return itemName;
    if (itemCode.isNotEmpty) return 'Item ($itemCode)';
    return 'Item';
  }

  String get displayCustomer {
    if (customerName.isNotEmpty) return customerName;
    if (customerCode.isNotEmpty) return customerCode;
    return 'Client';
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
    final code = itemCode.isNotEmpty ? itemCode : '-';
    final u = unit.isNotEmpty ? unit : '';
    final qtyText = u.isEmpty ? displayQtyText : '$displayQtyText $u';
    return 'Code: $code  •  Qty: $qtyText';
  }

  OpmC26LabelData toLabelData() {
    return OpmC26LabelData(
      itemCode: itemCode.isNotEmpty ? itemCode : '-',
      itemName: displayItemName,
      retailer: displayCustomer,
      receivedDate: displayDate.isNotEmpty ? displayDate : '-',
      qty: displayQtyText,
      uom: unit.isNotEmpty ? unit : '-',
      weight: weight.isNotEmpty ? weight : '-',
      dimension: dimension.isNotEmpty ? dimension : '-',
      packaging: packaging.isNotEmpty ? packaging : '-',
      headerId: headerId.isNotEmpty ? headerId : '-',
      detailId: detailId.isNotEmpty ? detailId : '-',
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
    return _OpmC37Body(fromName: fromName);
  }
}

class _OpmC37Body extends StatefulWidget {
  const _OpmC37Body({required this.fromName});
  final String fromName;

  @override
  State<_OpmC37Body> createState() => _OpmC37BodyState();
}

class _OpmC37BodyState extends State<_OpmC37Body> {
  late final AppConfig _config;
  late final String _baseUrl;

  bool _loadingSamples = false;
  final List<SampleListItem> _allSamples = [];
  final List<SampleListItem> _filteredSamples = [];
  final TextEditingController _searchCtrl = TextEditingController();

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");
    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  @override
  void initState() {
    super.initState();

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
    _searchCtrl.dispose();
    super.dispose();
  }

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
      return _norm(e.customerName).contains(q) ||
          _norm(e.customerCode).contains(q) ||
          _norm(e.itemName).contains(q) ||
          _norm(e.itemCode).contains(q) ||
          _norm(e.org).contains(q) ||
          _norm(e.headerId).contains(q) ||
          _norm(e.detailId).contains(q) ||
          _norm(e.packaging).contains(q) ||
          _norm(e.weight).contains(q) ||
          _norm(e.dimension).contains(q) ||
          _norm(e.productDepartment).contains(q);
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

      items.sort((a, b) {
        final da = a.sampleCreateDate ?? DateTime(1970);
        final db = b.sampleCreateDate ?? DateTime(1970);
        return db.compareTo(da);
      });

      if (!mounted) return;

      setState(() {
        _allSamples
          ..clear()
          ..addAll(items);

        _filteredSamples
          ..clear()
          ..addAll(items);
      });

      _applyFilter(_searchCtrl.text);
    } catch (e) {
      _showError(e.toString().replaceAll("Exception: ", ""));
      if (!mounted) return;
      setState(() {
        _allSamples.clear();
        _filteredSamples.clear();
      });
    } finally {
      if (mounted) {
        setState(() => _loadingSamples = false);
      }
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

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchCtrl,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: "Search: customer / item / code / org / department / id / packaging",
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildSampleListUi() {
    final t = Theme.of(context).textTheme;

    if (_loadingSamples) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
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
                ),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _chip(
                            context,
                            e.org.isEmpty ? "ORG: -" : "ORG: ${e.org}",
                            Colors.green,
                          ),
                          _chip(
                            context,
                            e.detailId.isEmpty
                                ? "Detail: -"
                                : "Detail: ${e.detailId}",
                            Colors.blue,
                          ),
                          if (e.packaging.isNotEmpty)
                            _chip(context, e.packaging, Colors.orange),
                          if (e.productDepartment.isNotEmpty)
                            _chip(
                              context,
                              "Dept: ${e.productDepartment}",
                              Colors.purple,
                            ),
                        ],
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

  Widget _chip(BuildContext context, String text, Color color) {
    final t = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: t.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm37'+widget.fromName),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchSampleList,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
    );
  }
}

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
          ),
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
            _kv(context, "Product", item.displayItemName),
            _kv(context, "Qty", item.displayQtyText),
            _kv(context, "Unit", item.unit),
            _kv(context, "Item Code", item.itemCode),
            _kv(context, "Header ID", item.headerId),
            _kv(context, "Detail ID", item.detailId),
            _kv(context, "ORG", item.org),
            _kv(context, "Customer Name", item.displayCustomer),
            _kv(context, "Creating Org", item.creatingOrg),
            _kv(context, "Create Date", item.displayDate),
            _kv(context, "Responsible", item.responsible),
            if (item.weight.isNotEmpty) _kv(context, "Weight", item.weight),
            if (item.dimension.isNotEmpty)
              _kv(context, "Dimension", item.dimension),
            if (item.packaging.isNotEmpty)
              _kv(context, "Packaging", item.packaging),
            if (item.productDepartment.isNotEmpty)
              _kv(context, "Product Department", item.productDepartment),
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