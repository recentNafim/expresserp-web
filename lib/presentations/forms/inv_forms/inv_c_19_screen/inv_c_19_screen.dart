//
//
// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:http/http.dart' as http;
//
// import '../../../../app_data/models/user_info_model.dart';
// import '../../../../app_dependency/di_container.dart';
// import '../../../../common_widgets/common_app_bar_widget.dart';
// import '../../../../common_widgets/read_qr_widget.dart';
// import '../../../../common_widgets/user_details_widget.dart';
// import '../../../../config/app_config.dart';
// import '../../../../core/theme/app_theme.dart';
// import '../../../../core/utils/healper_functions.dart';
// import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
//
// class InvC19Screen extends StatefulWidget {
//   const InvC19Screen({super.key, required this.fromName});
//
//   static const String routeName = "INV-C-19-SCREEN";
//   static const String routePath = "/INV-C-19-SCREEN";
//
//   final String fromName;
//
//   @override
//   State<InvC19Screen> createState() => _InvC19ScreenState();
// }
//
// class _InvC19ScreenState extends State<InvC19Screen> {
//   final MobileScannerController controller = MobileScannerController();
//
//
//
//
//
//   late UserInfoModel loggedUser;
//
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//
//   }
//
//   @override
//   void dispose() {
//
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         child: Column(
//           children: [
//
//
//           ],
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
//
//
//
//
// }
//








import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../../../../app_data/models/user_info_model.dart';
import '../../../../common_widgets/common_app_bar_widget.dart';
import '../../../../common_widgets/user_details_widget.dart';
import '../../../../config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
import 'cylinder_qr_pdf_print_service.dart';

class InvC19Screen extends StatefulWidget {
  const InvC19Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-19-SCREEN";
  static const String routePath = "/INV-C-19-SCREEN";

  final String fromName;

  @override
  State<InvC19Screen> createState() => _InvC19ScreenState();
}

class _InvC19ScreenState extends State<InvC19Screen> {
  late UserInfoModel loggedUser;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<CylinderDataModel> _cylinderList = [];

  bool _isLoading = false;
  bool _isMoreLoading = false;
  bool _hasMoreData = true;

  String? _errorMessage;

  int _page = 1;
  final int _limit = 20;

  /// If your AppConfig variable name is different,
  /// only change this line.
  String get _apiUrl => 'https://bpro.prangroup.com:8022/ords/rpro/cylinder/cylinder-list';

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _fetchCylinderList(isInitialLoad: true);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isLoading &&
          !_isMoreLoading &&
          _hasMoreData) {
        _fetchCylinderList(isLoadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchCylinderList({
    bool isInitialLoad = false,
    bool isRefresh = false,
    bool isLoadMore = false,
  }) async {
    if (_isLoading || _isMoreLoading) return;

    if (isInitialLoad || isRefresh) {
      setState(() {
        _page = 1;
        _hasMoreData = true;
        _errorMessage = null;
        _isLoading = true;

        if (isRefresh || isInitialLoad) {
          _cylinderList.clear();
        }
      });
    } else if (isLoadMore) {
      setState(() {
        _isMoreLoading = true;
      });
    }

    try {
      final searchText = _searchController.text.trim();

      final uri = Uri.parse(_apiUrl).replace(
        queryParameters: {
          'p_page': _page.toString(),
          'p_limit': _limit.toString(),
          if (searchText.isNotEmpty) 'p_search': searchText,
        },
      );

      log('Cylinder List API URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      log('Cylinder List API Status: ${response.statusCode}');
      log('Cylinder List API Response: ${response.body}');

      final decodedData = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          decodedData['status_code'].toString() == '200') {
        final List dataList = decodedData['cylinder_list'] ?? [];

        final newList =
        dataList.map((e) => CylinderDataModel.fromJson(e)).toList();

        setState(() {
          if (_page == 1) {
            _cylinderList.clear();
          }

          _cylinderList.addAll(newList);

          if (newList.length < _limit) {
            _hasMoreData = false;
          } else {
            _page++;
          }

          _errorMessage = null;
        });
      } else {
        setState(() {
          _errorMessage =
              decodedData['message']?.toString() ?? 'Cylinder list load failed';
        });
      }
    } catch (e) {
      log('Cylinder List API Error: $e');

      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isMoreLoading = false;
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    await _fetchCylinderList(isRefresh: true);
  }

  void _onSearch() {
    FocusScope.of(context).unfocus();
    _fetchCylinderList(isRefresh: true);
  }

  void _clearSearch() {
    _searchController.clear();
    _fetchCylinderList(isRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            const SizedBox(height: 12),

            _buildSearchSection(),

            const SizedBox(height: 12),

            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }

  Widget _buildSearchSection() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _onSearch(),
            decoration: InputDecoration(
              hintText: 'Search by item, base, BU, address...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.trim().isEmpty
                  ? null
                  : IconButton(
                onPressed: _clearSearch,
                icon: const Icon(Icons.clear),
              ),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: appTheme.tertiary, width: 1.5),
              ),
            ),
            onChanged: (_) {
              setState(() {});
            },
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: _onSearch,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            width: 52,
            decoration: BoxDecoration(
              color: appTheme.tertiary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.search,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading && _cylinderList.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null && _cylinderList.isEmpty) {
      return _buildErrorWidget();
    }

    if (_cylinderList.isEmpty) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160),
            Center(
              child: Text(
                'No cylinder data found',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _cylinderList.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == _cylinderList.length) {
            if (_isMoreLoading) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (!_hasMoreData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No more data',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }

            return const SizedBox(height: 16);
          }

          final item = _cylinderList[index];

          return _CylinderCard(item: item);
        },
      ),
    );
  }

  Widget _buildErrorWidget() {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          Icon(
            Icons.error_outline,
            color: Colors.red.shade400,
            size: 48,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Failed to load cylinder list',
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _errorMessage ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton.icon(
              onPressed: () => _fetchCylinderList(isRefresh: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CylinderCard extends StatelessWidget {
  const _CylinderCard({required this.item});

  final CylinderDataModel item;

  Future<void> _printCylinderQr(BuildContext context) async {
    try {
      await CylinderQrPdfPrintService.printCylinderQr(
        CylinderQrPrintData(
          name: item.itemName,
          id: item.sl,
          cylinderItemCode: item.cylinderItemCode,
          baseCode: item.baseCode,
          bu: item.bu,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF print failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),

        title: Expanded(
          child: Text(
            item.itemName.isEmpty ? 'Unknown Item' : item.itemName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: appTheme.tertiary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoText('ID', item.sl),
              _infoText('Cylinder Item Code', item.cylinderItemCode),
              _infoText('Base Code', item.baseCode),
              _infoText('BU', item.bu),
            ],
          ),
        ),

        children: [
          const Divider(),

          _infoRow('SL', item.sl),
          _infoRow('Parent ID', item.parentId),
          _infoRow('Cylinder Item Code', item.cylinderItemCode),
          _infoRow('Item Name', item.itemName),
          _infoRow('Base Code', item.baseCode),
          _infoRow('BU', item.bu),
          _infoRow('Address', item.address),
          _infoRow('Cylinder Size', item.cylinderSize),
          _infoRow('Circum', item.circum),
          _infoRow('Film Size', item.flimSize),
          _infoRow('Image Size', item.imageSize),
          _infoRow('Image Width', item.imageWith),
          _infoRow('Width UPS', item.withUps),
          _infoRow('Height Length', item.hightLength),
          _infoRow('Height UPS', item.hightUps),
          _infoRow('Quantity', item.quantity),
          _infoRow('Link CY Black', item.linkCyBlack),
          _infoRow('Arrival Date', item.arrivalDate),
          _infoRow('Make By', item.makeBy),
          _infoRow('Depart Date', item.departDate),
          _infoRow('Base No', item.baseNo),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Cylinder Colour Codes',
              style: TextStyle(
                color: appTheme.tertiary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(height: 6),

          _infoRow('Colour Code 01', item.cylinderColourCode01),
          _infoRow('Colour Code 02', item.cylinderColourCode02),
          _infoRow('Colour Code 03', item.cylinderColourCode03),
          _infoRow('Colour Code 04', item.cylinderColourCode04),
          _infoRow('Colour Code 05', item.cylinderColourCode05),
          _infoRow('Colour Code 06', item.cylinderColourCode06),
          _infoRow('Colour Code 07', item.cylinderColourCode07),
          _infoRow('Colour Code 08', item.cylinderColourCode08),
          _infoRow('Colour Code 09', item.cylinderColourCode09),

          const SizedBox(height: 8),

          _infoRow('Remarks', item.remarks2),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _printCylinderQr(context),
              icon: const Icon(Icons.qr_code_2),
              label: const Text('Print Cylinder QR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: appTheme.tertiary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoText(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        '$title: ${value.isEmpty ? '-' : value}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Text(
            ':  ',
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CylinderDataModel {
  final String sl;
  final String baseCode;
  final String parentId;
  final String cylinderItemCode;
  final String itemName;
  final String bu;
  final String address;
  final String cylinderSize;
  final String circum;
  final String flimSize;
  final String imageSize;
  final String imageWith;
  final String withUps;
  final String hightLength;
  final String hightUps;
  final String quantity;
  final String linkCyBlack;
  final String arrivalDate;
  final String makeBy;
  final String departDate;
  final String baseNo;

  final String cylinderColourCode01;
  final String cylinderColourCode02;
  final String cylinderColourCode03;
  final String cylinderColourCode04;
  final String cylinderColourCode05;
  final String cylinderColourCode06;
  final String cylinderColourCode07;
  final String cylinderColourCode08;
  final String cylinderColourCode09;

  final String remarks2;

  CylinderDataModel({
    required this.sl,
    required this.baseCode,
    required this.parentId,
    required this.cylinderItemCode,
    required this.itemName,
    required this.bu,
    required this.address,
    required this.cylinderSize,
    required this.circum,
    required this.flimSize,
    required this.imageSize,
    required this.imageWith,
    required this.withUps,
    required this.hightLength,
    required this.hightUps,
    required this.quantity,
    required this.linkCyBlack,
    required this.arrivalDate,
    required this.makeBy,
    required this.departDate,
    required this.baseNo,
    required this.cylinderColourCode01,
    required this.cylinderColourCode02,
    required this.cylinderColourCode03,
    required this.cylinderColourCode04,
    required this.cylinderColourCode05,
    required this.cylinderColourCode06,
    required this.cylinderColourCode07,
    required this.cylinderColourCode08,
    required this.cylinderColourCode09,
    required this.remarks2,
  });

  factory CylinderDataModel.fromJson(Map<String, dynamic> json) {
    return CylinderDataModel(
      sl: _toStr(json['SL']),
      baseCode: _toStr(json['BASE_CODE']),
      parentId: _toStr(json['PARENT_ID']),
      cylinderItemCode: _toStr(json['CYLINDER_ITEM_CODE']),
      itemName: _toStr(json['ITEM_NAME']),
      bu: _toStr(json['BU']),
      address: _toStr(json['ADDRESS']),
      cylinderSize: _toStr(json['CYLINDER_SIZE']),
      circum: _toStr(json['CIRCUM']),
      flimSize: _toStr(json['FLIM_SIZE']),
      imageSize: _toStr(json['IMAGE_SIZE']),
      imageWith: _toStr(json['IMAGE_WITH']),
      withUps: _toStr(json['WITH_UPS']),
      hightLength: _toStr(json['HIGHT_LENGTH']),
      hightUps: _toStr(json['HIGHT_UPS']),
      quantity: _toStr(json['QUNTITY']),
      linkCyBlack: _toStr(json['LINK_CY_BLACK']),
      arrivalDate: _toStr(json['ARRAIVAL_DATE']),
      makeBy: _toStr(json['MAKE_BY']),
      departDate: _toStr(json['DEPART_DATE']),
      baseNo: _toStr(json['BASE_NO']),
      cylinderColourCode01: _toStr(json['CYLINDER_COLOUR_CODE_01']),
      cylinderColourCode02: _toStr(json['CYLINDER_COLOUR_CODE_02']),
      cylinderColourCode03: _toStr(json['CYLINDER_COLOUR_CODE_03']),
      cylinderColourCode04: _toStr(json['CYLINDER_COLOUR_CODE_04']),
      cylinderColourCode05: _toStr(json['CYLINDER_COLOUR_CODE_05']),
      cylinderColourCode06: _toStr(json['CYLINDER_COLOUR_CODE_06']),
      cylinderColourCode07: _toStr(json['CYLINDER_COLOUR_CODE_07']),
      cylinderColourCode08: _toStr(json['CYLINDER_COLOUR_CODE_08']),
      cylinderColourCode09: _toStr(json['CYLINDER_COLOUR_CODE_09']),
      remarks2: _toStr(json['REMAKS_2']),
    );
  }

  static String _toStr(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}