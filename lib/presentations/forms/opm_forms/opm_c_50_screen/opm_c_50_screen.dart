

import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/depot_model.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';

import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC50Screen extends StatelessWidget {
  const OpmC50Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-50-SCREEN";
  static const String routePath = "/OPM-C-50-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC50Body(
      fromName: fromName,
    );
  }
}

class _OpmC50Body extends StatefulWidget {
  const _OpmC50Body({
    required this.fromName,
  });

  final String fromName;

  @override
  State<_OpmC50Body> createState() => _OpmC50BodyState();
}

class _OpmC50BodyState extends State<_OpmC50Body> {
  // ==========================================================================
  // LOGGED USER
  // ==========================================================================

  late UserInfoModel loggedUser;

  // ==========================================================================
  // APP CONFIG / DYNAMIC BASE URL
  // ==========================================================================

  late final AppConfig _config;
  late final String _baseUrl;

  // ==========================================================================
  // ORGANIZATION
  // ==========================================================================

  List<DepotModel> _orgList = [];

  DepotModel? _selectedOrganization;

  bool _isLoadingOrg = false;

  String? _orgError;

  // ==========================================================================
  // BATCH
  // ==========================================================================

  bool _isLoadingBatch = false;

  String? _batchError;

  int? _searchedOrgId;

  String? _organizationCode;

  List<BatchItemModel> _batchList = [];

  BatchItemModel? _selectedBatch;

  // ==========================================================================
  // INIT
  // ==========================================================================

  @override
  void initState() {
    super.initState();

    // ------------------------------------------------------------------------
    // Logged User
    // ------------------------------------------------------------------------

    loggedUser = context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    // ------------------------------------------------------------------------
    // Dynamic Base URL
    // ------------------------------------------------------------------------

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    // trailing slash remove
    _baseUrl = _config.baseUrl.replaceAll(
      RegExp(r'/$'),
      '',
    );

    log("==============================================");
    log("OPM-C-50 CONFIG");
    log("DYNAMIC BASE URL => $_baseUrl");
    log("USER ID => ${loggedUser.userId}");
    log("==============================================");

    // ------------------------------------------------------------------------
    // Load Organization List
    // ------------------------------------------------------------------------

    _fetchUserOrgList();
  }

  // ==========================================================================
  // URI BUILDER
  // ==========================================================================

  Uri _u(
      String path, {
        Map<String, dynamic>? query,
      }) {
    final String safePath =
    path.startsWith('/') ? path : '/$path';

    final Uri uri = Uri.parse(
      "$_baseUrl$safePath",
    );

    if (query == null) {
      log("REQUEST URI => $uri");
      return uri;
    }

    final Map<String, String> queryParameters = {};

    query.forEach((key, value) {
      if (value != null) {
        queryParameters[key] = value.toString();
      }
    });

    final Uri finalUri = uri.replace(
      queryParameters: queryParameters,
    );

    log("REQUEST URI => $finalUri");

    return finalUri;
  }

  // ==========================================================================
  // SAFE JSON DECODE
  // ==========================================================================

  dynamic _safeJsonDecode(String body) {
    final String trimmed = body.trim();

    if (trimmed.isEmpty) {
      throw const FormatException(
        "Empty response",
      );
    }

    final String lower = trimmed.toLowerCase();

    if (lower.startsWith('<!doctype') ||
        lower.startsWith('<html') ||
        lower.contains('<html')) {
      throw const FormatException(
        "Server returned HTML instead of JSON",
      );
    }

    try {
      return jsonDecode(trimmed);
    } catch (e) {
      throw FormatException(
        "Invalid JSON response: $e",
      );
    }
  }

  // ==========================================================================
  // FETCH USER ORGANIZATION LIST
  // ==========================================================================

  Future<void> _fetchUserOrgList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingOrg = true;
      _orgError = null;
    });

    try {
      // ----------------------------------------------------------------------
      // Dynamic URL
      //
      // <dynamic-base-url>/ords/rpro/batch/userorgs
      // ----------------------------------------------------------------------

      final Uri uri = _u(
        '/ords/rpro/batch/userorgs',
      );

      log("==============================================");
      log("USER ORGANIZATION API");
      log("METHOD => POST");
      log("BASE URL => $_baseUrl");
      log("URL => $uri");
      log("USER ID => ${loggedUser.userId}");
      log("==============================================");

      final http.Response response = await http.post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          "userid": loggedUser.userId,
        }),
      );

      final String responseBody = utf8.decode(
        response.bodyBytes,
      );

      log("==============================================");
      log("USER ORG RESPONSE");
      log("HTTP STATUS => ${response.statusCode}");
      log("BODY => $responseBody");
      log("==============================================");

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          "UserOrg API failed: HTTP ${response.statusCode}",
        );
      }

      final dynamic decoded = _safeJsonDecode(
        responseBody,
      );

      if (decoded is! Map) {
        throw Exception(
          "Invalid organization response format",
        );
      }

      final Map<String, dynamic> root =
      Map<String, dynamic>.from(decoded);

      final dynamic rawList = root['user_orgs'];

      if (rawList is! List) {
        throw Exception(
          "user_orgs not found in response",
        );
      }

      final List<DepotModel> organizations = rawList
          .whereType<Map>()
          .map(
            (e) => DepotModel.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList();

      // ----------------------------------------------------------------------
      // Sort Organization
      // ----------------------------------------------------------------------

      organizations.sort(
            (a, b) => a.organizationName
            .toString()
            .compareTo(
          b.organizationName.toString(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _orgList = organizations;

        // --------------------------------------------------------------------
        // Previously selected organization still exists কিনা check
        // --------------------------------------------------------------------

        if (_selectedOrganization != null) {
          final bool exists = _orgList.any(
                (org) =>
            org.organizationId ==
                _selectedOrganization!.organizationId,
          );

          if (!exists) {
            _selectedOrganization = null;

            _searchedOrgId = null;

            _organizationCode = null;

            _batchList = [];

            _selectedBatch = null;

            _batchError = null;
          }
        }
      });

      log("==============================================");
      log("USER ORG LIST SUCCESS");
      log("TOTAL ORG => ${_orgList.length}");
      log("==============================================");
    } catch (e, stackTrace) {
      log(
        "USER ORG LIST ERROR",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        _orgList = [];

        _selectedOrganization = null;

        _selectedBatch = null;

        _batchList = [];

        _orgError = e
            .toString()
            .replaceFirst(
          "Exception: ",
          "",
        );
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoadingOrg = false;
      });
    }
  }

  // ==========================================================================
  // FETCH BATCH LIST
  // ==========================================================================

  Future<void> _searchBatchList() async {
    FocusScope.of(context).unfocus();

    // ------------------------------------------------------------------------
    // Validate Organization
    // ------------------------------------------------------------------------

    if (_selectedOrganization == null) {
      _showMessage(
        "Please select Organization",
      );

      return;
    }

    final int orgId = _toInt(
      _selectedOrganization!.organizationId,
    );

    if (orgId <= 0) {
      _showMessage(
        "Invalid Organization ID",
      );

      return;
    }

    // ------------------------------------------------------------------------
    // Reset Previous Batch Data
    // ------------------------------------------------------------------------

    setState(() {
      _isLoadingBatch = true;

      _batchError = null;

      _searchedOrgId = orgId;

      _organizationCode =
          _selectedOrganization!.organizationCode.toString();

      _batchList = [];

      _selectedBatch = null;
    });

    try {
      // ----------------------------------------------------------------------
      // Dynamic Batch API
      //
      // <dynamic-base-url>
      // /ords/rpro/opm/batch/org_wise_batch?p_org_id=523
      // ----------------------------------------------------------------------

      final Uri uri = _u(
        "/ords/rpro/opm/batch/org_wise_batch",
        query: {
          "p_org_id": orgId,
        },
      );

      log("==============================================");
      log("ORG WISE BATCH API");
      log("METHOD => GET");
      log("BASE URL => $_baseUrl");
      log("URL => $uri");
      log("ORG ID => $orgId");
      log(
        "ORG CODE => "
            "${_selectedOrganization?.organizationCode}",
      );
      log(
        "ORG NAME => "
            "${_selectedOrganization?.organizationName}",
      );
      log("==============================================");

      final http.Response response = await http.get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      );

      final String responseBody = utf8.decode(
        response.bodyBytes,
      );

      log("==============================================");
      log("ORG WISE BATCH RESPONSE");
      log("HTTP STATUS => ${response.statusCode}");
      log("RESPONSE => $responseBody");
      log("==============================================");

      // ----------------------------------------------------------------------
      // HTTP Validation
      // ----------------------------------------------------------------------

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          "HTTP ${response.statusCode}: "
              "Unable to fetch batch list",
        );
      }

      // ----------------------------------------------------------------------
      // JSON Decode
      // ----------------------------------------------------------------------

      final dynamic decoded = _safeJsonDecode(
        responseBody,
      );

      if (decoded is! Map) {
        throw Exception(
          "Invalid API response",
        );
      }

      final Map<String, dynamic> json =
      Map<String, dynamic>.from(decoded);

      // ----------------------------------------------------------------------
      // API Status Validation
      // ----------------------------------------------------------------------

      final int statusCode = _toInt(
        json["status_code"],
      );

      if (statusCode != 200) {
        throw Exception(
          json["message"]?.toString() ??
              "Unable to fetch batch list",
        );
      }

      // ----------------------------------------------------------------------
      // API can return:
      //
      // data: [...]
      //
      // OR
      //
      // batch_list: [...]
      // ----------------------------------------------------------------------

      List<dynamic> rows = [];

      if (json["data"] is List) {
        rows = List<dynamic>.from(
          json["data"],
        );
      } else if (json["batch_list"] is List) {
        rows = List<dynamic>.from(
          json["batch_list"],
        );
      }

      // ----------------------------------------------------------------------
      // Unique Batch Map
      //
      // Same batch-এর multiple material line থাকলেও
      // dropdown-এ batch একবার দেখাবে।
      // ----------------------------------------------------------------------

      final Map<String, BatchItemModel> uniqueBatchMap = {};

      for (final dynamic item in rows) {
        if (item is! Map) {
          continue;
        }

        final Map<String, dynamic> row =
        Map<String, dynamic>.from(item);

        final String batchNo =
            row["batch_no"]?.toString().trim() ?? "";

        if (batchNo.isEmpty) {
          continue;
        }

        final int organizationId = _toInt(
          row["organization_id"],
        );

        final String organizationCode =
            row["organization_code"]
                ?.toString()
                .trim() ??
                "";

        if (organizationCode.isNotEmpty) {
          _organizationCode = organizationCode;
        }

        // --------------------------------------------------------------------
        // Existing batch => increase line count
        // --------------------------------------------------------------------

        if (uniqueBatchMap.containsKey(batchNo)) {
          final BatchItemModel previous =
          uniqueBatchMap[batchNo]!;

          uniqueBatchMap[batchNo] = previous.copyWith(
            lineCount: previous.lineCount + 1,
          );
        } else {
          // ------------------------------------------------------------------
          // New batch
          // ------------------------------------------------------------------

          uniqueBatchMap[batchNo] = BatchItemModel(
            organizationId: organizationId,
            organizationCode: organizationCode,
            batchNo: batchNo,
            lineCount: 1,
          );
        }
      }

      // ----------------------------------------------------------------------
      // Map -> List
      // ----------------------------------------------------------------------

      final List<BatchItemModel> batchList =
      uniqueBatchMap.values.toList();

      // ----------------------------------------------------------------------
      // Batch descending sort
      // ----------------------------------------------------------------------

      batchList.sort(
            (a, b) => _compareBatchNo(
          a.batchNo,
          b.batchNo,
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingBatch = false;

        _batchList = batchList;

        _selectedBatch = null;

        if (_batchList.isEmpty) {
          _batchError =
              json["message"]?.toString() ??
                  "No batch found for Organization ID $orgId";
        } else {
          _batchError = null;
        }
      });

      log("==============================================");
      log("BATCH PARSE SUCCESS");
      log("ORG ID => $orgId");
      log("TOTAL UNIQUE BATCH => ${_batchList.length}");
      log("==============================================");
    } catch (e, stackTrace) {
      log(
        "ORG WISE BATCH ERROR",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingBatch = false;

        _batchList = [];

        _selectedBatch = null;

        _batchError = e
            .toString()
            .replaceFirst(
          "Exception: ",
          "",
        );
      });
    }
  }

  // ==========================================================================
  // ORGANIZATION CHANGE
  // ==========================================================================

  Future<void> _onOrganizationChanged(
      DepotModel? value,
      ) async {
    if (value == null) {
      return;
    }

    setState(() {
      _selectedOrganization = value;

      // ----------------------------------------------------------------------
      // Clear previous Batch
      // ----------------------------------------------------------------------

      _searchedOrgId = null;

      _organizationCode = null;

      _batchList = [];

      _selectedBatch = null;

      _batchError = null;
    });

    log("==============================================");
    log("ORGANIZATION SELECTED");
    log("ORG ID => ${value.organizationId}");
    log("ORG CODE => ${value.organizationCode}");
    log("ORG NAME => ${value.organizationName}");
    log("==============================================");

    // ------------------------------------------------------------------------
    // Organization select হওয়ার সাথে সাথে batch API call হবে
    // ------------------------------------------------------------------------

    await _searchBatchList();
  }

  // ==========================================================================
  // BATCH CHANGE
  // ==========================================================================

  void _onBatchChanged(
      BatchItemModel? value,
      ) {
    if (value == null) {
      return;
    }

    setState(() {
      _selectedBatch = value;
    });

    log("==============================================");
    log("BATCH SELECTED");
    log("ORG ID => ${value.organizationId}");
    log("ORG CODE => ${value.organizationCode}");
    log("BATCH NO => ${value.batchNo}");
    log("LINE COUNT => ${value.lineCount}");
    log("==============================================");

    // ------------------------------------------------------------------------
    // এখান থেকে আপনার next API / next page call করতে পারবেন।
    //
    // Selected values:
    //
    // _selectedBatch!.batchNo
    // _selectedBatch!.organizationId
    // _selectedBatch!.organizationCode
    // ------------------------------------------------------------------------
  }

  // ==========================================================================
  // BATCH SORT
  // ==========================================================================

  int _compareBatchNo(
      String a,
      String b,
      ) {
    final num? aNumber = num.tryParse(a);

    final num? bNumber = num.tryParse(b);

    if (aNumber != null &&
        bNumber != null) {
      // Numeric descending
      return bNumber.compareTo(
        aNumber,
      );
    }

    // String descending
    return b.compareTo(a);
  }

  // ==========================================================================
  // TO INT
  // ==========================================================================

  int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
    ) ??
        0;
  }

  // ==========================================================================
  // MESSAGE
  // ==========================================================================

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
      ),
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: CommonAppBar(
        appBartitle: "opm50${widget.fromName}",
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _fetchUserOrgList();

            if (_selectedOrganization != null) {
              await _searchBatchList();
            }
          },

          child: CustomScrollView(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,

            physics:
            const AlwaysScrollableScrollPhysics(),

            slivers: [
              // ==============================================================
              // ORGANIZATION + BATCH DROPDOWN
              // ==============================================================

              SliverToBoxAdapter(
                child: _buildSearchSection(),
              ),

              const SliverToBoxAdapter(
                child: Divider(
                  height: 1,
                ),
              ),

              // ==============================================================
              // SELECTED BATCH INFORMATION
              // ==============================================================

              if (_selectedBatch != null)
                SliverToBoxAdapter(
                  child: _buildSelectedBatchCard(),
                )
              else
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildInitialView(),
                ),

              // ==============================================================
              // BOTTOM SPACE
              // ==============================================================

              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 30,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // SEARCH / DROPDOWN SECTION
  // ==========================================================================

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        14,
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          // ------------------------------------------------------------------
          // Title
          // ------------------------------------------------------------------

          const Text(
            "Organization Wise Batch",

            style: TextStyle(
              fontSize: 18,

              fontWeight:
              FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 5,
          ),

          Text(
            "Select Organization and then select Batch.",

            style: TextStyle(
              fontSize: 13,

              color:
              Colors.grey.shade600,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          // ==============================================================
          // ORGANIZATION LABEL
          // ==============================================================

          const Text(
            "Organization",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          // ==============================================================
          // ORGANIZATION DROPDOWN
          // ==============================================================

          CustomDropdownSearch<DepotModel>(
            hintText:
            "Select Organization",

            value:
            _selectedOrganization,

            enabled:
            !_isLoadingOrg &&
                !_isLoadingBatch &&
                _orgList.isNotEmpty,

            items:
            _orgList,

            onChanged: (
                value,
                ) {
              _onOrganizationChanged(
                value,
              );
            },

            validator: (
                value,
                ) {
              if (value == null) {
                return "Please Select Organization";
              }

              return null;
            },
          ),

          // ==============================================================
          // ORGANIZATION LOADING
          // ==============================================================

          if (_isLoadingOrg)
            const Padding(
              padding: EdgeInsets.only(
                top: 8,
              ),

              child: Row(
                children: [
                  SizedBox(
                    width: 15,

                    height: 15,

                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),

                  SizedBox(
                    width: 8,
                  ),

                  Text(
                    "Loading organization list...",

                    style: TextStyle(
                      fontSize: 12,

                      color:
                      Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

          // ==============================================================
          // ORGANIZATION ERROR
          // ==============================================================

          if (_orgError != null)
            Padding(
              padding:
              const EdgeInsets.only(
                top: 8,
              ),

              child: Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.error_outline,

                    size: 17,

                    color:
                    Colors.red,
                  ),

                  const SizedBox(
                    width: 6,
                  ),

                  Expanded(
                    child: Text(
                      _orgError!,

                      style:
                      const TextStyle(
                        fontSize: 12,

                        color:
                        Colors.red,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed:
                    _isLoadingOrg
                        ? null
                        : _fetchUserOrgList,

                    child:
                    const Text(
                      "Retry",
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(
            height: 18,
          ),

          // ==============================================================
          // BATCH LABEL
          // ==============================================================

          const Text(
            "Batch",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          // ==============================================================
          // BATCH DROPDOWN
          // ==============================================================

          CustomDropdownSearch<BatchItemModel>(
            hintText:
            _selectedOrganization == null
                ? "Select Organization First"
                : _isLoadingBatch
                ? "Loading Batch..."
                : _batchList.isEmpty
                ? "No Batch Available"
                : "Select Batch",

            value:
            _selectedBatch,

            enabled:
            _selectedOrganization != null &&
                !_isLoadingBatch &&
                _batchList.isNotEmpty,

            items:
            _batchList,

            onChanged: (
                value,
                ) {
              _onBatchChanged(
                value,
              );
            },

            validator: (
                value,
                ) {
              if (value == null) {
                return "Please Select Batch";
              }

              return null;
            },
          ),

          // ==============================================================
          // BATCH LOADING
          // ==============================================================

          if (_isLoadingBatch)
            const Padding(
              padding:
              EdgeInsets.only(
                top: 10,
              ),

              child: Row(
                children: [
                  SizedBox(
                    width: 16,

                    height: 16,

                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),

                  SizedBox(
                    width: 8,
                  ),

                  Text(
                    "Loading batch list...",

                    style: TextStyle(
                      fontSize: 12,

                      color:
                      Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

          // ==============================================================
          // BATCH ERROR
          // ==============================================================

          if (!_isLoadingBatch &&
              _selectedOrganization != null &&
              _batchError != null)
            Padding(
              padding:
              const EdgeInsets.only(
                top: 8,
              ),

              child: Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.info_outline,

                    size: 17,

                    color:
                    Colors.red,
                  ),

                  const SizedBox(
                    width: 6,
                  ),

                  Expanded(
                    child: Text(
                      _batchError!,

                      style:
                      const TextStyle(
                        fontSize: 12,

                        color:
                        Colors.red,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed:
                    _isLoadingBatch
                        ? null
                        : _searchBatchList,

                    child:
                    const Text(
                      "Retry",
                    ),
                  ),
                ],
              ),
            ),

          // ==============================================================
          // BATCH COUNT
          // ==============================================================

          if (!_isLoadingBatch &&
              _batchList.isNotEmpty)
            Padding(
              padding:
              const EdgeInsets.only(
                top: 8,
              ),

              child: Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,

                    size: 15,

                    color:
                    Colors.grey.shade600,
                  ),

                  const SizedBox(
                    width: 5,
                  ),

                  Text(
                    "${_batchList.length} batch found",

                    style: TextStyle(
                      fontSize: 12,

                      color:
                      Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================================================
  // SELECTED BATCH CARD
  // ==========================================================================

  Widget _buildSelectedBatchCard() {
    final BatchItemModel batch =
    _selectedBatch!;

    return Padding(
      padding:
      const EdgeInsets.fromLTRB(
        16,
        18,
        16,
        10,
      ),

      child: Container(
        width:
        double.infinity,

        padding:
        const EdgeInsets.all(
          16,
        ),

        decoration:
        BoxDecoration(
          borderRadius:
          BorderRadius.circular(
            14,
          ),

          border:
          Border.all(
            color:
            Colors.grey.shade300,
          ),
        ),

        child: Row(
          crossAxisAlignment:
          CrossAxisAlignment.center,

          children: [
            // ----------------------------------------------------------------
            // ICON
            // ----------------------------------------------------------------

            Container(
              width: 48,
              height: 48,

              decoration:
              BoxDecoration(
                color:
                Theme.of(context)
                    .colorScheme
                    .primaryContainer,

                borderRadius:
                BorderRadius.circular(
                  12,
                ),
              ),

              child: Icon(
                Icons.inventory_2_outlined,

                color:
                Theme.of(context)
                    .colorScheme
                    .onPrimaryContainer,
              ),
            ),

            const SizedBox(
              width: 14,
            ),

            // ----------------------------------------------------------------
            // BATCH INFO
            // ----------------------------------------------------------------

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Text(
                    "Batch No: ${batch.batchNo}",

                    maxLines:
                    1,

                    overflow:
                    TextOverflow.ellipsis,

                    style:
                    const TextStyle(
                      fontSize: 16,

                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Wrap(
                    spacing:
                    12,

                    runSpacing:
                    6,

                    children: [
                      _buildSmallInfo(
                        icon:
                        Icons.business_outlined,

                        text:
                        batch.organizationCode.isEmpty
                            ? "Org ID: ${batch.organizationId}"
                            : batch.organizationCode,
                      ),

                      _buildSmallInfo(
                        icon:
                        Icons.format_list_numbered,

                        text:
                        "Lines: ${batch.lineCount}",
                      ),
                    ],
                  ),

                  if (_selectedOrganization != null) ...[
                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      _selectedOrganization!
                          .organizationName
                          .toString(),

                      maxLines:
                      2,

                      overflow:
                      TextOverflow.ellipsis,

                      style:
                      TextStyle(
                        fontSize:
                        12,

                        color:
                        Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(
              width: 8,
            ),

            const Icon(
              Icons.check_circle_outline,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // SMALL INFO
  // ==========================================================================

  Widget _buildSmallInfo({
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize:
      MainAxisSize.min,

      children: [
        Icon(
          icon,

          size:
          15,

          color:
          Colors.grey.shade600,
        ),

        const SizedBox(
          width:
          4,
        ),

        Text(
          text,

          style:
          TextStyle(
            fontSize:
            12,

            color:
            Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // INITIAL VIEW
  // ==========================================================================

  Widget _buildInitialView() {
    String title;
    String description;
    IconData icon;

    if (_selectedOrganization == null) {
      title =
      "Select Organization";

      description =
      "Select an organization from the dropdown to load batch list.";

      icon =
          Icons.business_outlined;
    } else if (_isLoadingBatch) {
      title =
      "Loading Batch";

      description =
      "Please wait while batch list is loading.";

      icon =
          Icons.inventory_2_outlined;
    } else if (_batchList.isEmpty) {
      title =
      "No Batch Available";

      description =
      "No batch is available for the selected organization.";

      icon =
          Icons.inventory_2_outlined;
    } else {
      title =
      "Select Batch";

      description =
      "Select a batch from the Batch dropdown above.";

      icon =
          Icons.inventory_2_outlined;
    }

    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(
          30,
        ),

        child: Column(
          mainAxisSize:
          MainAxisSize.min,

          children: [
            Icon(
              icon,

              size:
              58,

              color:
              Colors.grey.shade400,
            ),

            const SizedBox(
              height:
              14,
            ),

            Text(
              title,

              textAlign:
              TextAlign.center,

              style:
              const TextStyle(
                fontSize:
                17,

                fontWeight:
                FontWeight.w600,
              ),
            ),

            const SizedBox(
              height:
              6,
            ),

            Text(
              description,

              textAlign:
              TextAlign.center,

              style:
              TextStyle(
                fontSize:
                13,

                color:
                Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// BATCH ITEM MODEL
// ============================================================================

class BatchItemModel {
  final int organizationId;

  final String organizationCode;

  final String batchNo;

  final int lineCount;

  const BatchItemModel({
    required this.organizationId,
    required this.organizationCode,
    required this.batchNo,
    required this.lineCount,
  });

  BatchItemModel copyWith({
    int? organizationId,
    String? organizationCode,
    String? batchNo,
    int? lineCount,
  }) {
    return BatchItemModel(
      organizationId:
      organizationId ??
          this.organizationId,

      organizationCode:
      organizationCode ??
          this.organizationCode,

      batchNo:
      batchNo ??
          this.batchNo,

      lineCount:
      lineCount ??
          this.lineCount,
    );
  }

  // ==========================================================================
  // CustomDropdownSearch-এ Batch No দেখানোর জন্য
  // ==========================================================================

  @override
  String toString() {
    return batchNo;
  }

  // ==========================================================================
  // Equality
  // ==========================================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is BatchItemModel &&
        other.organizationId == organizationId &&
        other.batchNo == batchNo;
  }

  @override
  int get hashCode {
    return Object.hash(
      organizationId,
      batchNo,
    );
  }
}