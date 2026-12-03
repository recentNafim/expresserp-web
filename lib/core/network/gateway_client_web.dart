import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

import 'erp_gateway_client.dart';

http.Client createWebGatewayClient() {
  const configured = String.fromEnvironment('ERP_GATEWAY_ORIGIN');
  final origin = configured.isEmpty
      ? Uri.parse(Uri.base.origin)
      : Uri.parse(configured);
  return ErpGatewayClient(
    origin: origin,
    gateway: BrowserClient()..withCredentials = true,
    ordinary: BrowserClient(),
  );
}
