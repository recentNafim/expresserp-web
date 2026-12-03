import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pran_rfl_erp/core/network/erp_gateway_client.dart';

void main() {
  test('company discovery goes to gateway and not direct ORDS', () async {
    final client = ErpGatewayClient(
      origin: Uri.parse('https://erp.example.com'),
      ordinary: MockClient((_) async => throw StateError('Direct HTTP forbidden')),
      gateway: MockClient((request) async {
        expect(request.url.toString(),
            'https://erp.example.com/erp-gateway/e102/ords/rpro/copmanylist/add_company');
        expect(request.headers['authorization'], isNull);
        return http.Response('{}', 200);
      }),
    );
    expect((await client.get(Uri.parse(
      'https://e102.ideolive.com:8020/ords/rpro/copmanylist/add_company',
    ))).statusCode, 200);
    client.close();
  });

  test('login password is moved into the gateway body', () async {
    final client = ErpGatewayClient(
      origin: Uri.parse('https://erp.example.com'),
      ordinary: MockClient((_) async => throw StateError('Direct HTTP forbidden')),
      gateway: MockClient((request) async {
        expect(request.url.hasQuery, isFalse);
        expect(jsonDecode(request.body), {'userid': '1', 'passw': 'test-only'});
        return http.Response('{}', 200);
      }),
    );
    await client.post(Uri.parse(
      'https://e102.ideolive.com:8020/ords/rpro/batch/login?userid=1&passw=test-only',
    ));
    client.close();
  });

  test('unknown ORDS target fails closed', () async {
    final client = ErpGatewayClient(
      origin: Uri.parse('https://erp.example.com'),
      gateway: MockClient((_) async => throw StateError('Unexpected request')),
      ordinary: MockClient((_) async => throw StateError('Unexpected request')),
    );
    await expectLater(
      client.get(Uri.parse('https://unknown.example.com/ords/rpro/test')),
      throwsA(isA<http.ClientException>()),
    );
    client.close();
  });
}
