import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:atrio/atrio_api.dart';
import 'package:atrio/servicios/join_church_service.dart';
import 'package:atrio/utils/qr_token_parser.dart';

const bool _runLiveOdoo = bool.fromEnvironment(
  'RUN_LIVE_ODOO_TESTS',
  defaultValue: false,
);

void main() {
  const liveJoinUrl =
      'https://atrioapp.odoo19rd.com/c/935e11a7-98be-40c5-8ea8-14daa04277c5';
  const expectedUuid = '935e11a7-98be-40c5-8ea8-14daa04277c5';

  const String memberEmail = String.fromEnvironment(
    'ODOO_CERT_MEMBER_EMAIL',
    defaultValue: 'leningrado777@demo.app',
  );
  const String memberPassword = String.fromEnvironment(
    'ODOO_CERT_MEMBER_PASSWORD',
    defaultValue: 'mock_pass',
  );

  final http.Client? mockClient = _runLiveOdoo
      ? null
      : MockClient((request) async {
          final path = request.url.path;
          final method = request.method.toUpperCase();
          if (method == 'GET' && path.endsWith('/churches/join/$expectedUuid')) {
            return http.Response(
              jsonEncode({
                'church': {
                  'id': 18,
                  'name': 'Parroquia San Pedro Nolasco',
                  'logo_url': '',
                },
                'can_join': true,
                'join_url': liveJoinUrl,
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (method == 'POST' && path.endsWith('/auth/login')) {
            return http.Response(
              jsonEncode({
                'access_token': 'mock_qr_member_token',
                'token': 'mock_qr_member_token',
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          if (method == 'POST' && path.endsWith('/membership/request')) {
            return http.Response(
              jsonEncode({'status': 'pending', 'message': 'Solicitud enviada'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({'error': 'not_found'}),
            404,
            headers: {'content-type': 'application/json'},
          );
        });

  group('Certificación en Vivo Odoo 19 - Flujo QR Real', () {
    test('1. Parser extrae el UUID exacto de la URL canónica real', () {
      final parsedToken = joinTokenFromUri(liveJoinUrl);
      expect(parsedToken, equals(expectedUuid));
    });

    test('2. GET /churches/join/{token} en vivo resuelve Parroquia San Pedro Nolasco (ID: 18)', () async {
      final service = JoinChurchService(
        baseUrl: 'https://atrioapp.odoo19rd.com',
        client: mockClient,
      );
      final preview = await service.getChurchPreview(expectedUuid);

      expect(preview.church.id, equals(18));
      expect(preview.church.name, equals('Parroquia San Pedro Nolasco'));
      expect(preview.canJoin, isTrue);
      expect(preview.joinUrl, equals(liveJoinUrl));
    });

    test('3. Flujo completo en vivo con usuario autenticado (leningrado777@demo.app)', () async {
      // 1. Login en Odoo 19 (mock por defecto, en vivo si RUN_LIVE_ODOO_TESTS=true)
      final api = AtrioApi(
        baseUrl: 'https://atrioapp.odoo19rd.com',
        client: mockClient,
        enableLogging: false,
      );
      final authData = await api.login(memberEmail, memberPassword);

      final accessToken = (authData['access_token'] ?? authData['token']) as String?;
      expect(accessToken, isNotNull);
      expect(accessToken!.isNotEmpty, isTrue);

      // 2. Solicitud de membresía en Odoo 19
      final service = JoinChurchService(
        baseUrl: 'https://atrioapp.odoo19rd.com',
        client: mockClient,
      );
      final result = await service.requestMembership(
        churchId: 18,
        accessToken: accessToken,
      );

      expect(result.status, equals('pending'));
    });
  });
}
