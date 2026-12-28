import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:atrio/atrio_api.dart';
import 'package:atrio/modelos/ad_models.dart';
import 'package:atrio/modelos/moderation_models.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/servicios/ads_service.dart';
import 'package:atrio/servicios/moderation_service.dart';

const bool _runLiveOdoo = bool.fromEnvironment(
  'RUN_LIVE_ODOO_TESTS',
  defaultValue: false,
);

/// Permite llamadas HTTP reales hacia el servidor en vivo de Odoo cuando se activa
/// `RUN_LIVE_ODOO_TESTS=true`.
class _RealHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (cert, host, port) => true;
  }
}

MockClient _createStatefulOdooMockClient({
  required String superAdminUser,
  required String churchAdminUser,
  required String memberUser,
}) {
  final words = <Map<String, dynamic>>[];
  int nextWordId = 1;

  http.Response jsonResponse(Object body, {int statusCode = 200}) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: {'content-type': 'application/json'},
    );
  }

  String? extractToken(http.Request request) {
    final auth = request.headers['Authorization'] ??
        request.headers['authorization'] ??
        '';
    if (!auth.startsWith('Bearer ')) return null;
    return auth.substring(7).trim();
  }

  return MockClient((request) async {
    final path = request.url.path;
    final method = request.method.toUpperCase();
    final token = extractToken(request);

    if (method == 'POST' && path.endsWith('/auth/login')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final email = (body['email'] ?? body['login'] ?? '').toString().toLowerCase();
      if (email == superAdminUser.toLowerCase()) {
        return jsonResponse({
          'access_token': 'tok_superadmin',
          'token': 'tok_superadmin',
        });
      }
      if (email == churchAdminUser.toLowerCase()) {
        return jsonResponse({
          'access_token': 'tok_church_admin',
          'token': 'tok_church_admin',
        });
      }
      if (email == memberUser.toLowerCase()) {
        return jsonResponse({
          'access_token': 'tok_member',
          'token': 'tok_member',
        });
      }
      return jsonResponse(
        {'error': 'invalid_credentials', 'message': 'Usuario o contraseña incorrectos.'},
        statusCode: 401,
      );
    }

    if (method == 'GET' && path.endsWith('/me')) {
      if (token == 'tok_superadmin') {
        return jsonResponse({
          'id': 1,
          'name': 'Super Admin',
          'email': superAdminUser,
          'role': 'platform_admin',
          'read_only': true,
          'membership_status': 'approved',
        });
      }
      if (token == 'tok_church_admin') {
        return jsonResponse({
          'id': 2,
          'name': 'Church Admin',
          'email': churchAdminUser,
          'role': 'church_admin',
          'read_only': false,
          'membership_status': 'approved',
          'church': {
            'id': 10,
            'name': 'Iglesia Demo',
            'has_active_subscription': true,
          },
        });
      }
      if (token == 'tok_member') {
        return jsonResponse({
          'id': 3,
          'name': 'Miembro Demo',
          'email': memberUser,
          'role': 'member',
          'read_only': false,
          'membership_status': 'approved',
          'church': {
            'id': 10,
            'name': 'Iglesia Demo',
            'has_active_subscription': true,
          },
        });
      }
      return jsonResponse({'error': 'unauthorized'}, statusCode: 401);
    }

    if (path.contains('/platform/moderation/')) {
      if (token != 'tok_superadmin') {
        return jsonResponse(
          {'error': 'not_platform_admin', 'message': 'Acceso restringido a platform_admin.'},
          statusCode: 403,
        );
      }

      if (method == 'GET' && path.endsWith('/platform/moderation/summary')) {
        return jsonResponse({
          'post': {'flagged': 1, 'banned': 0},
          'event': {'flagged': 0, 'banned': 0},
          'notification': {'flagged': 0, 'banned': 0},
        });
      }

      if (method == 'GET' && path.endsWith('/platform/moderation/content')) {
        return jsonResponse({
          'total': 1,
          'items': [
            {
              'id': 101,
              'type': 'post',
              'title': 'Publicación de prueba',
              'church': {'id': 10, 'name': 'Iglesia Demo'},
              'flagged': true,
              'banned': false,
            },
          ],
        });
      }

      if (method == 'GET' && path.endsWith('/platform/moderation/words')) {
        return jsonResponse({'words': words});
      }

      if (method == 'POST' && path.endsWith('/platform/moderation/words')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {
          'id': nextWordId++,
          'word': body['word']?.toString() ?? '',
          'mode': body['mode']?.toString() ?? 'flag',
          'whole_word': body['whole_word'] ?? true,
          'active': true,
          'note': body['note'],
        };
        words.add(created);
        return jsonResponse({'word': created});
      }

      final wordMatch = RegExp(r'/platform/moderation/words/(\d+)$').firstMatch(path);
      if (wordMatch != null) {
        final wordId = int.parse(wordMatch.group(1)!);
        final idx = words.indexWhere((w) => w['id'] == wordId);
        if (idx == -1) {
          return jsonResponse({'error': 'not_found'}, statusCode: 404);
        }
        if (method == 'PATCH') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final updated = Map<String, dynamic>.from(words[idx]);
          if (body.containsKey('active')) updated['active'] = body['active'];
          if (body.containsKey('note')) updated['note'] = body['note'];
          if (body.containsKey('mode')) updated['mode'] = body['mode'];
          words[idx] = updated;
          return jsonResponse({'word': updated});
        }
        if (method == 'DELETE') {
          words.removeAt(idx);
          return jsonResponse({'success': true});
        }
      }

      if (method == 'POST' && path.endsWith('/platform/moderation/rescan')) {
        return jsonResponse({'flagged': 0});
      }
    }

    if (method == 'GET' && path == '/atrio/portal/api/ads') {
      if (token == null || token.isEmpty) {
        return jsonResponse({'error': 'unauthorized'}, statusCode: 401);
      }
      return jsonResponse({'ads': []});
    }

    if (method == 'POST' && path.endsWith('/admin/ads/quote')) {
      if (token != 'tok_church_admin') {
        return jsonResponse({'error': 'forbidden'}, statusCode: 403);
      }
      return jsonResponse({
        'quote': {
          'amount': 76.0,
          'currency': 'USD',
          'weeks': 2,
          'churches': 1,
          'base': 30.0,
          'per_church': 2.0,
          'per_week': 38.0,
          'min_applied': false,
        },
        'reach': {
          'churches': 1,
          'members': 120,
          'sample': ['Iglesia Demo'],
        },
      });
    }

    if (method == 'GET' && path.endsWith('/admin/ads')) {
      if (token != 'tok_church_admin') {
        return jsonResponse(
          {'error': 'forbidden', 'message': 'Requiere permiso manage_ads'},
          statusCode: 403,
        );
      }
      return jsonResponse({'ads': []});
    }

    return jsonResponse({'error': 'not_found'}, statusCode: 404);
  });
}

void main() {
  if (_runLiveOdoo) {
    HttpOverrides.global = _RealHttpOverrides();
  }

  const String baseUrl = 'https://atrioapp.odoo19rd.com';

  // Credenciales vía --dart-define para ejecución en vivo (RUN_LIVE_ODOO_TESTS=true)
  const String superAdminUser = String.fromEnvironment(
    'ODOO_CERT_SUPERADMIN_EMAIL',
    defaultValue: 'superadmin@test.atrio',
  );
  const String superAdminPass = String.fromEnvironment(
    'ODOO_CERT_SUPERADMIN_PASSWORD',
    defaultValue: 'mock_pass',
  );

  const String churchAdminUser = String.fromEnvironment(
    'ODOO_CERT_CHURCH_ADMIN_EMAIL',
    defaultValue: 'churchadmin@test.atrio',
  );
  const String churchAdminPass = String.fromEnvironment(
    'ODOO_CERT_CHURCH_ADMIN_PASSWORD',
    defaultValue: 'mock_pass',
  );

  const String memberUser = String.fromEnvironment(
    'ODOO_CERT_MEMBER_EMAIL',
    defaultValue: 'member@test.atrio',
  );
  const String memberPass = String.fromEnvironment(
    'ODOO_CERT_MEMBER_PASSWORD',
    defaultValue: 'mock_pass',
  );

  late AtrioApi superAdminApi;
  late AtrioApi churchAdminApi;
  late AtrioApi memberApi;
  http.Client? sharedMockClient;

  late ModerationService superAdminModService;
  late AdsService memberAdsService;
  late AdsService churchAdsService;

  setUpAll(() {
    sharedMockClient = _runLiveOdoo
        ? null
        : _createStatefulOdooMockClient(
            superAdminUser: superAdminUser,
            churchAdminUser: churchAdminUser,
            memberUser: memberUser,
          );

    superAdminApi = AtrioApi(
      baseUrl: baseUrl,
      client: sharedMockClient,
      enableLogging: false,
    );
    churchAdminApi = AtrioApi(
      baseUrl: baseUrl,
      client: sharedMockClient,
      enableLogging: false,
    );
    memberApi = AtrioApi(
      baseUrl: baseUrl,
      client: sharedMockClient,
      enableLogging: false,
    );

    superAdminModService = ModerationService(api: superAdminApi);
    memberAdsService = AdsService(api: memberApi);
    churchAdsService = AdsService(api: churchAdminApi);
  });

  // ===========================================================================
  // BATERÍA 1: AUTENTICACIÓN Y ROLES EN ODOO 19
  // ===========================================================================
  group('Batería 1: Autenticación, Sesión y Roles (Odoo 19 Backend)', () {
    test(
      '1.1 Login de Superadmin y verificación de rol platform_admin',
      () async {
        final res = await superAdminApi.login(superAdminUser, superAdminPass);
        expect(res, isNotNull);
        expect(superAdminApi.token, isNotNull);
        expect(superAdminApi.token!.isNotEmpty, isTrue);

        final meData = await superAdminApi.me();
        final user = UserModel.fromOdooJson(meData);

        expect(user.email.toLowerCase(), equals(superAdminUser.toLowerCase()));
        expect(
          user.isPlatformAdmin,
          isTrue,
          reason: 'El usuario debe poseer el rol platform_admin en Odoo',
        );
        superAdminApi.isReadOnly = user.isReadOnly;
      },
    );

    test(
      '1.2 Login de Admin de Iglesia y verificación de rol church_admin',
      () async {
        final res = await churchAdminApi.login(
          churchAdminUser,
          churchAdminPass,
        );
        expect(res, isNotNull);
        expect(churchAdminApi.token, isNotNull);

        final meData = await churchAdminApi.me();
        final user = UserModel.fromOdooJson(meData);

        expect(
          user.isChurchAdmin,
          isTrue,
          reason: 'El usuario admin.atrio@demo.app debe tener rol church_admin',
        );
        churchAdminApi.defaultChurchId = user.iglesiaId;
        churchAdminApi.isReadOnly = user.isReadOnly;
      },
    );

    test(
      '1.3 Login de Miembro de Iglesia y verificación de rol member/user',
      () async {
        final res = await memberApi.login(memberUser, memberPass);
        expect(res, isNotNull);
        expect(memberApi.token, isNotNull);

        final meData = await memberApi.me();
        final user = UserModel.fromOdooJson(meData);

        expect(user.isPlatformAdmin, isFalse);
        expect(user.isChurchAdmin, isFalse);
        memberApi.defaultChurchId = user.iglesiaId;
        memberApi.isReadOnly = user.isReadOnly;
      },
    );
  });

  // ===========================================================================
  // BATERÍA 2: MODERACIÓN DE PLATAFORMA (SUPER ADMIN)
  // ===========================================================================
  group(
    'Batería 2: Módulo de Moderación de Plataforma (/platform/moderation)',
    () {
      test('2.1 GET /platform/moderation/summary devuelve contadores y mapea a ModerationSummaryModel', () async {
        final summary = await superAdminModService.getSummary();
        expect(summary, isA<ModerationSummaryModel>());
        expect(summary.post, isNotNull);
        expect(summary.event, isNotNull);
        expect(summary.notification, isNotNull);
        expect(summary.totalFlagged, greaterThanOrEqualTo(0));
        expect(summary.totalBanned, greaterThanOrEqualTo(0));
      });

      test('2.2 GET /platform/moderation/content lista elementos marcados/bloqueados', () async {
        final content = await superAdminModService.getContent(
          type: 'post',
          status: 'flagged',
          limit: 10,
          offset: 0,
        );

        expect(content.total, greaterThanOrEqualTo(0));
        expect(content.items, isA<List<ModeratedItemModel>>());

        if (content.items.isNotEmpty) {
          final first = content.items.first;
          expect(first.id, greaterThan(0));
          expect(first.type, equals('post'));
        }
      });

      test('2.3 GET /platform/moderation/words lista el catálogo de palabras restringidas', () async {
        final words = await superAdminModService.getWords();
        expect(words, isA<List<ModerationWordModel>>());
      });

      test(
        '2.4 Ciclo CRUD completo de palabra restringida (POST, PATCH, DELETE)',
        () async {
          final uniqueWord =
              'cert_test_${DateTime.now().millisecondsSinceEpoch}';

          // 1. Crear palabra
          final createdWord = await superAdminModService.createWord(
            word: uniqueWord,
            mode: 'flag',
            wholeWord: true,
            note: 'Palabra de prueba generada por suite de certificación',
          );

          expect(createdWord, isNotNull);
          expect(createdWord.word, equals(uniqueWord));
          expect(createdWord.mode, equals('flag'));
          expect(createdWord.isFlag, isTrue);

          final wordId = createdWord.id;

          // 2. Editar palabra (pausar con active: false)
          final updatedWord = await superAdminModService.updateWord(
            wordId,
            active: false,
            note: 'Palabra pausada en suite de certificación',
          );

          expect(updatedWord, isNotNull);
          expect(updatedWord.active, isFalse);

          // 3. Eliminar palabra
          final deleted = await superAdminModService.deleteWord(wordId);
          expect(
            deleted,
            isTrue,
            reason: 'DELETE /words/{id} debe responder { success: true }',
          );
        },
      );

      test('2.5 POST /platform/moderation/rescan ejecuta la auditoría global de contenido', () async {
        final flaggedCount = await superAdminModService.rescanAll();
        expect(flaggedCount, greaterThanOrEqualTo(0));
      });

      test('2.6 Blindaje de Seguridad: Church Admin no puede acceder a /platform/moderation', () async {
        expect(
          () => churchAdminApi.moderationSummary(),
          throwsA(
            predicate(
              (e) =>
                  e is AtrioApiException &&
                  (e.statusCode == 403 || e.code == 'not_platform_admin'),
            ),
          ),
          reason:
              'Un administrador de iglesia debe recibir 403 not_platform_admin',
        );
      });

      test('2.7 Blindaje de Seguridad: Miembro no puede acceder a /platform/moderation/words', () async {
        expect(
          () => memberApi.moderationWords(),
          throwsA(
            predicate(
              (e) =>
                  e is AtrioApiException &&
                  (e.statusCode == 403 || e.code == 'not_platform_admin'),
            ),
          ),
          reason: 'Un miembro normal debe recibir 403 not_platform_admin',
        );
      });
    },
  );

  // ===========================================================================
  // BATERÍA 3: MÓDULO DE PUBLICIDAD Y ANUNCIOS (ADS)
  // ===========================================================================
  group('Batería 3: Módulo de Publicidad y Anuncios (Ads)', () {
    test(
      '3.1 GET /ads feed permite a los miembros obtener anuncios sin errores',
      () async {
        final ads = await memberAdsService.getFeedAds(placement: 'all');
        expect(ads, isA<List<AdModel>>());
      },
    );

    test('3.2 POST /admin/ads/quote permite cotizar campañas a administradores de iglesia', () async {
      final quote = await churchAdsService.quoteAd(
        targetChurchesCount: 1,
        weeks: 2,
      );
      expect(quote, isA<AdQuoteModel>());
      expect(quote.totalPrice, greaterThan(0));
      expect(quote.weeksCount, greaterThanOrEqualTo(1));
      expect(quote.churchesCount, greaterThanOrEqualTo(1));
    });

    test(
      '3.3 GET /admin/ads lista campañas de la congregación del administrador',
      () async {
        final myCampaigns = await churchAdsService.getMyChurchAds();
        expect(myCampaigns, isA<List<AdModel>>());
      },
    );

    test(
      '3.4 Blindaje de Seguridad: Miembro no puede acceder a /admin/ads',
      () async {
        expect(
          () => memberAdsService.getMyChurchAds(),
          throwsA(isA<AtrioApiException>()),
          reason: 'Un miembro sin manage_ads debe ser rechazado al consultar /admin/ads',
        );
      },
    );
  });

  // ===========================================================================
  // BATERÍA 4: REGLA DE SOLO LECTURA Y EXCEPCIONES EN ATRIO_API
  // ===========================================================================
  group('Batería 4: Comportamiento de AtrioApi ante isReadOnly', () {
    test('4.1 AtrioApi con isReadOnly=true bloquea mutaciones normales pero permite /platform/moderation', () async {
      final testApi = AtrioApi(
        baseUrl: baseUrl,
        client: sharedMockClient,
        enableLogging: false,
      );
      testApi.token = superAdminApi.token;
      testApi.isReadOnly = true;

      // 1. Debe bloquear mutación normal en congregación
      expect(
        () => testApi.adminCreateEvent({'name': 'Evento Test'}),
        throwsA(
          predicate(
            (e) =>
                e is AtrioApiException &&
                e.statusCode == 403 &&
                e.message.contains('Modo de solo lectura activo'),
          ),
        ),
      );

      // 2. Debe permitir mutación a /platform/moderation/rescan
      final rescanResult = await testApi.moderationRescan();
      expect(rescanResult.containsKey('flagged'), isTrue);
    });
  });
}
