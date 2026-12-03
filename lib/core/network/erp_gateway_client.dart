import 'dart:convert';

import 'package:http/http.dart' as http;

/// Rewrites known ERP traffic only. Never falls back to direct ORDS access.
class ErpGatewayClient extends http.BaseClient {
  ErpGatewayClient({
    required this.origin,
    required http.Client gateway,
    required http.Client ordinary,
  }) : _gateway = gateway, _ordinary = ordinary;

  final Uri origin;
  final http.Client _gateway;
  final http.Client _ordinary;

  static const _targets = <String, String>{
    'e102.ideolive.com:8020': 'e102',
    'e501.sihirbox.com:8071': 'e501',
    'e502.sihirbox.com:8072': 'e502',
    'ego.rflgroupbd.com:8077': 'ego',
    'bpro.prangroup.com:8022': 'bpro',
  };

  static const _hosts = {
    'e102.ideolive.com',
    'e501.sihirbox.com',
    'e502.sihirbox.com',
    'ego.rflgroupbd.com',
    'bpro.prangroup.com',
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final url = request.url;
    final alias = _targets['${url.host}:${url.port}'];
    final isOrds = url.path.toLowerCase().startsWith('/ords/');
    if (alias == null && !isOrds && !_hosts.contains(url.host)) {
      return _ordinary.send(request);
    }
    if (alias == null || !isOrds || url.scheme != 'https' ||
        url.userInfo.isNotEmpty || url.hasFragment) {
      throw http.ClientException('ERP API is not on the gateway allowlist.');
    }
    if (origin.scheme != 'https' || !origin.hasAuthority ||
        origin.userInfo.isNotEmpty || origin.hasQuery || origin.hasFragment ||
        (origin.path.isNotEmpty && origin.path != '/') ||
        origin.host.endsWith('.github.io')) {
      throw http.ClientException(
        'Configure an approved HTTPS ERP gateway with ERP_GATEWAY_ORIGIN.',
      );
    }

    final isLogin = request.method.toUpperCase() == 'POST' &&
        url.path == '/ords/rpro/batch/login';
    final rewritten = origin.replace(
      pathSegments: ['erp-gateway', alias, ...url.pathSegments],
      query: isLogin || !url.hasQuery ? null : url.query,
    );
    final outgoing = http.Request(request.method, rewritten)
      ..followRedirects = false;

    const allowedHeaders = {'accept', 'content-type'};
    for (final entry in request.headers.entries) {
      if (allowedHeaders.contains(entry.key.toLowerCase())) {
        outgoing.headers[entry.key] = entry.value;
      }
    }

    final bytes = await request.finalize().toBytes();
    if (isLogin) {
      // Do not put employee passwords in browser-facing gateway URLs.
      outgoing.headers.removeWhere((key, _) => key.toLowerCase() == 'content-type');
      outgoing.headers['Content-Type'] = 'application/json';
      outgoing.body = jsonEncode({
        'userid': url.queryParameters['userid'],
        'passw': url.queryParameters['passw'],
      });
    } else {
      outgoing.bodyBytes = bytes;
    }
    return _gateway.send(outgoing);
  }

  @override
  void close() {
    _gateway.close();
    _ordinary.close();
  }
}
