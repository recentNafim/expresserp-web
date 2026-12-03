import 'package:http/http.dart' as http;

http.Client createWebGatewayClient() =>
    throw UnsupportedError('The ERP web gateway is browser-only.');
