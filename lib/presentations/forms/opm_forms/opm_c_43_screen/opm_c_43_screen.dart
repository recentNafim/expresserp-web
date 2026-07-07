


import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

import '../../../../app_data/models/user_info_model.dart';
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

  bool _isLoading = false;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();

  List<FirmPlanOrderItem> _joList = [];
  List<FirmPlanOrderItem> _filteredJoList = [];

  static const String _baseUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro";

  @override
  void initState() {
    super.initState();

    final UserInfoModel? user =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    _searchController.addListener(_filterList);

    _loadFirmPlanOrderData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFirmPlanOrderData() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      /*
        আপাতত আপনার API অনুযায়ী 506618 দেওয়া হলো।
        যদি loggedUser থেকে user id নিতে চান,
        তাহলে নিচের pUserName value আপনার UserInfoModel field অনুযায়ী change করবেন।
      */
      const String pUserName = "506618";

      final Uri url = Uri.parse(
        "$_baseUrl/opm/batch/firm_plan_order_get_data?p_user_name=$pUserName",
      );

      debugPrint("OPM-C-43 API URL => $url");

      final http.Response response = await http.get(url);

      debugPrint("OPM-C-43 STATUS => ${response.statusCode}");
      debugPrint("OPM-C-43 BODY => ${response.body}");

      if (response.statusCode == 200) {
        final List<FirmPlanOrderItem> data = await compute(
          parseFirmPlanOrderList,
          response.body,
        );

        if (!mounted) return;

        setState(() {
          _joList = data;
          _filteredJoList = data;
          _isLoading = false;
        });
      } else {
        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _errorMessage = "Server error: ${response.statusCode}";
        });
      }
    } catch (e, stackTrace) {
      debugPrint("OPM-C-43 API ERROR => $e");
      debugPrint("OPM-C-43 STACKTRACE => $stackTrace");

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = "Something went wrong. Please try again.";
      });
    }
  }

  void _filterList() {
    final String query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      setState(() {
        _filteredJoList = _joList;
      });
      return;
    }

    final List<FirmPlanOrderItem> result = _joList.where((item) {
      return item.jobOrderNo.toLowerCase().contains(query) ||
          item.orgCode.toLowerCase().contains(query) ||
          item.itemCode.toLowerCase().contains(query) ||
          item.itemUom.toLowerCase().contains(query) ||
          item.fileId.toString().contains(query) ||
          item.orderQty.toString().contains(query);
    }).toList();

    setState(() {
      _filteredJoList = result;
    });
  }

  Future<void> _onRefresh() async {
    await _loadFirmPlanOrderData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opm43"+widget.fromName),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _joList.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null && _joList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadFirmPlanOrderData,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        _buildSearchField(),
        _buildCountHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: _filteredJoList.isEmpty
                ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Center(
                  child: Text(
                    "No data found",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
                : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              itemCount: _filteredJoList.length,
              itemBuilder: (context, index) {
                final FirmPlanOrderItem item = _filteredJoList[index];
                return _buildJoCard(item, index);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: TextFormField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: "Search JO / Org / Item Code",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
            onPressed: () {
              _searchController.clear();
            },
            icon: const Icon(Icons.close),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildCountHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "Total: ${_filteredJoList.length}",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (_isLoading)
            const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildJoCard(FirmPlanOrderItem item, int index) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  child: Text(
                    "${index + 1}",
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "JO: ${item.jobOrderNo}",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    item.orgCode,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade800,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _infoRow("File ID", item.fileId.toString()),
            _infoRow("Item Code", item.itemCode),
            _infoRow("UOM", item.itemUom),
            _infoRow("Order Qty", _formatQty(item.orderQty)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatQty(num value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toString();
  }
}

class FirmPlanOrderItem {
  final int fileId;
  final String jobOrderNo;
  final String orgCode;
  final String itemCode;
  final String itemUom;
  final num orderQty;

  FirmPlanOrderItem({
    required this.fileId,
    required this.jobOrderNo,
    required this.orgCode,
    required this.itemCode,
    required this.itemUom,
    required this.orderQty,
  });

  factory FirmPlanOrderItem.fromJson(Map<String, dynamic> json) {
    return FirmPlanOrderItem(
      fileId: _toInt(json["FILE_ID"]),
      jobOrderNo: _toStringValue(json["JOB_ORDER_NO"]),
      orgCode: _toStringValue(json["ORG_CODE"]),
      itemCode: _toStringValue(json["ITEM_CODE"]),
      itemUom: _toStringValue(json["ITEM_UOM"]),
      orderQty: _toNum(json["ORDER_QTY"]),
    );
  }

  static String _toStringValue(dynamic value) {
    if (value == null) return "";
    return value.toString();
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static num _toNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString()) ?? 0;
  }
}

List<FirmPlanOrderItem> parseFirmPlanOrderList(String responseBody) {
  final dynamic decoded = jsonDecode(responseBody);

  if (decoded is! Map<String, dynamic>) {
    return [];
  }

  final dynamic list = decoded["jo_list"];

  if (list is! List) {
    return [];
  }

  return list
      .whereType<Map<String, dynamic>>()
      .map(FirmPlanOrderItem.fromJson)
      .toList();
}