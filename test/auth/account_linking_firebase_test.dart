import 'dart:convert';

import 'package:atrio/atrio_api.dart';
import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/providers/ajustes_provider.dart';
import 'package:atrio/providers/iglesia_provider.dart';
import 'package:atrio/providers/tradicion_cristiana_provider.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/screens/inicio_atrio_screen.dart';
import 'package:atrio/screens/inicio_sesion_screen.dart';
import 'package:atrio/screens/perfil_screen.dart';
import 'package:atrio/screens/tradicion_cristiana_screen.dart';
import 'package:atrio/servicios/atrio_http_logger.dart';
import 'package:atrio/servicios/token_storage_service.dart';
import 'package:atrio/widgets/already_have_account_banner.dart';
import 'package:atrio/widgets/linked_accounts_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryTokenStorage extends TokenStorageService {
  String? accessToken;
  String? refreshToken;
  DateTime? expiresAt;

  _InMemoryTokenStorage({
    this.accessToken,
    this.refreshToken,
  });

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    this.expiresAt = expiresAt;
  }

  @override
  Future<void> saveAccessToken(
    String accessToken, {
    DateTime? expiresAt,
  }) async {
    this.accessToken = accessToken;
    if (expiresAt != null) this.expiresAt = expiresAt;
  }

  @override
  Future<void> saveTokenExpiry(DateTime expiresAt) async {
    this.expiresAt = expiresAt;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<DateTime?> getTokenExpiry() async => expiresAt;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
    expiresAt = null;
  }

  @override
  Future<void> clearAll() async {
    await clearTokens();
  }

  @override
  Future<bool> hasToken() async =>
      accessToken != null && accessToken!.isNotEmpty;
}

Widget _buildTestApp({
  required UserProvider userProvider,
  required Widget home,
  IglesiaProvider? iglesiaProvider,
  AjustesProvider? ajustesProvider,
  TradicionCristianaProvider? tradicionProvider,
  Key? key,
}) {
  return MultiProvider(
    key: key ?? UniqueKey(),
    providers: [
      ChangeNotifierProvider<UserProvider>.value(value: userProvider),
      ChangeNotifierProvider<IglesiaProvider>.value(
        value: iglesiaProvider ?? IglesiaProvider(),
      ),
      ChangeNotifierProvider<AjustesProvider>.value(
        value: ajustesProvider ?? AjustesProvider(),
      ),
      ChangeNotifierProvider<TradicionCristianaProvider>.value(
        value: tradicionProvider ?? TradicionCristianaProvider(),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      home: home,
      routes: {
        InicioAtrioScreen.routeName: (_) => const Scaffold(
          body: Center(child: Text('HOME_ATRIO_MOCK')),
        ),
        InicioSesionScreen.routeName: (_) => const Scaffold(
          body: Center(child: Text('LOGIN_ATRIO_MOCK')),
        ),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'intro_vista': true,
    });
  });

  group('UserModel: can_link_existing y linked_providers', () {
    test('fromOdooJson parsea en raíz y user, normaliza a minúsculas y deduplica', () {
      final user = UserModel.fromOdooJson({
        'can_link_existing': true,
        'linked_providers': ['Apple.com', ' google.com ', 'apple.com', ''],
        'user': {
          'id': 11,
          'name': 'Usuario Apple',
          'email': 'privado@privaterelay.appleid.com',
          'role': 'user',
          'linked_providers': ['GOOGLE.COM'],
        },
      });

      expect(user.canLinkExisting, isTrue);
      expect(user.linkedProviders, equals(['apple.com', 'google.com']));
      expect(user.hasAppleLinked, isTrue);
      expect(user.hasGoogleLinked, isTrue);

      final jsonMap = user.toJson();
      expect(jsonMap['can_link_existing'], isTrue);
      expect(jsonMap['linked_providers'], equals(['apple.com', 'google.com']));

      final restored = UserModel.fromJson(jsonMap);
      expect(restored.canLinkExisting, isTrue);
      expect(restored.linkedProviders, equals(['apple.com', 'google.com']));

      final copied = restored.copyWith(
        canLinkExisting: false,
        linkedProviders: const ['google.com'],
      );
      expect(copied.canLinkExisting, isFalse);
      expect(copied.hasAppleLinked, isFalse);
      expect(copied.hasGoogleLinked, isTrue);
    });
  });

  group('AlreadyHaveAccountBanner: visibilidad y posición superior', () {
    testWidgets(
      'TradicionCristianaScreen muestra "Ya tengo cuenta" arriba solo cuando can_link_existing == true',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final storage = _InMemoryTokenStorage(
          accessToken: 'empty_account_bearer',
          refreshToken: 'empty_account_refresh',
        );
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'empty_account_bearer',
          refreshToken: 'empty_account_refresh',
          storageService: storage,
        );
        final userProvider = UserProvider(api: api, storageService: storage);
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 501,
            nombre: 'Apple Relay',
            email: 'relay@privaterelay.appleid.com',
            iglesiaActual: 'Sin iglesia seleccionada',
            fechaRegistro: '2026-12-30',
            avatarIniciales: 'AR',
            esMiembroVerificado: false,
            canLinkExisting: true,
            linkedProviders: const ['apple.com'],
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(
            userProvider: userProvider,
            home: const TradicionCristianaScreen(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final buttonFinder = find.byKey(
          const Key('already_have_account_button'),
        );
        final titleFinder = find.text(
          '¿Con cuál tradición de fe te identificas?',
        );
        expect(buttonFinder, findsOneWidget);
        expect(titleFinder, findsOneWidget);
        expect(
          tester.getTopLeft(buttonFinder).dy,
          lessThan(tester.getTopLeft(titleFinder).dy),
        );

        // Si canLinkExisting == false, no debe mostrarse
        userProvider.setCurrentUserForTesting(
          userProvider.currentUser!.copyWith(canLinkExisting: false),
        );
        await tester.pump();
        expect(buttonFinder, findsNothing);

        // Si ya tiene iglesia vinculada aunque canLinkExisting fuera true, tampoco debe mostrarse
        userProvider.setCurrentUserForTesting(
          userProvider.currentUser!.copyWith(
            canLinkExisting: true,
            iglesiaId: 21,
            iglesiaActual: 'Iglesia Gracia',
            role: UserRole.member,
            membershipStatus: 'approved',
          ),
        );
        await tester.pump();
        expect(buttonFinder, findsNothing);
      },
    );
  });

  group('Flujo 1: POST /auth/link-existing y LinkExistingAccountSheet', () {
    testWidgets(
      '200 OK envía Bearer previo + X-App-Code: atrio sin Idempotency-Key, rota tokens, limpia caché previa, re-registra push con nuevo Bearer y navega a Home',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 600));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        SharedPreferences.setMockInitialValues(<String, Object>{
          'intro_vista': true,
          'iglesia_guardada': '{"id":999,"nombre":"Iglesia Vieja"}',
          'atrio_last_registered_push_token': 'fcm_device_token_123',
        });

        final capturedRequests = <http.Request>[];
        final mockClient = MockClient((request) async {
          capturedRequests.add(request);
          if (request.url.path.endsWith('/auth/link-existing')) {
            return http.Response(
              jsonEncode({
                'linked': true,
                'access_token': 'real_access_token_200',
                'refresh_token': 'real_refresh_token_200',
                'can_link_existing': false,
                'linked_providers': ['apple.com'],
                'role': 'member',
                'membership_status': 'approved',
                'church': {
                  'id': 21,
                  'name': 'Iglesia Vida Nueva',
                  'has_active_subscription': true,
                },
                'user': {
                  'id': 77,
                  'name': 'Lenin Habitual',
                  'email': 'lenin@iglesia.org',
                  'role': 'member',
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          if (request.url.path.endsWith('/devices')) {
            return http.Response('{"ok":true}', 200);
          }
          return http.Response('{}', 200);
        });

        final storage = _InMemoryTokenStorage(
          accessToken: 'empty_access_token',
          refreshToken: 'empty_refresh_token',
        );
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'empty_access_token',
          refreshToken: 'empty_refresh_token',
          client: mockClient,
          storageService: storage,
        );
        final userProvider = UserProvider(
          api: api,
          storageService: storage,
          pushTokenResolver: () async => 'fcm_device_token_123',
        );
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 501,
            nombre: 'Apple Relay',
            email: 'relay@privaterelay.appleid.com',
            iglesiaActual: 'Sin iglesia seleccionada',
            fechaRegistro: '2026-12-30',
            avatarIniciales: 'AR',
            esMiembroVerificado: false,
            canLinkExisting: true,
            linkedProviders: const ['apple.com'],
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(
            userProvider: userProvider,
            home: const Scaffold(body: AlreadyHaveAccountBanner()),
          ),
        );
        await tester.pump();

        await tester.tap(find.byKey(const Key('already_have_account_button')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('link_existing_email_field')),
          'lenin@iglesia.org',
        );
        await tester.enterText(
          find.byKey(const Key('link_existing_password_field')),
          'Secreta123!',
        );

        final submitFinder = find.byKey(
          const Key('link_existing_submit_button'),
        );
        await tester.ensureVisible(submitFinder);
        await tester.tap(submitFinder);
        await tester.pumpAndSettle();

        final linkReq = capturedRequests.firstWhere(
          (r) => r.url.path.endsWith('/auth/link-existing'),
        );
        expect(linkReq.url.path, '/atrio/portal/api/auth/link-existing');
        expect(linkReq.headers['Authorization'], 'Bearer empty_access_token');
        expect(linkReq.headers['X-App-Code'], 'atrio');
        expect(linkReq.headers.containsKey('Idempotency-Key'), isFalse);

        final devicesReq = capturedRequests.firstWhere(
          (r) => r.url.path.endsWith('/devices'),
        );
        expect(
          devicesReq.headers['Authorization'],
          'Bearer real_access_token_200',
        );

        expect(api.token, 'real_access_token_200');
        expect(await storage.getAccessToken(), 'real_access_token_200');
        expect(await storage.getRefreshToken(), 'real_refresh_token_200');
        expect(userProvider.currentUser?.iglesiaId, 21);
        expect(userProvider.canLinkExisting, isFalse);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool('intro_vista'), isTrue);
        expect(prefs.getBool('apple_provider_linked'), isTrue);
        expect(find.text('HOME_ATRIO_MOCK'), findsOneWidget);
      },
    );

    testWidgets(
      'Errores 400/403/409/502 mantienen sesión abierta y el modal activo; reset de contraseña llama POST /auth/password/reset',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 600));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        int statusToReturn = 400;
        String codeToReturn = 'invalid_credentials';
        String errorToReturn = 'Invalid credentials';
        bool resetCalled = false;

        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/auth/password/reset')) {
            resetCalled = true;
            return http.Response('{"ok":true}', 200);
          }
          return http.Response(
            jsonEncode({'code': codeToReturn, 'error': errorToReturn}),
            statusToReturn,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final storage = _InMemoryTokenStorage(
          accessToken: 'empty_access_token',
          refreshToken: 'empty_refresh_token',
        );
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'empty_access_token',
          refreshToken: 'empty_refresh_token',
          client: mockClient,
          storageService: storage,
        );
        final userProvider = UserProvider(api: api, storageService: storage);
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 501,
            nombre: 'Apple Relay',
            email: 'relay@privaterelay.appleid.com',
            iglesiaActual: 'Sin iglesia seleccionada',
            fechaRegistro: '2026-12-30',
            avatarIniciales: 'AR',
            esMiembroVerificado: false,
            canLinkExisting: true,
            linkedProviders: const ['apple.com'],
          ),
        );

        await tester.pumpWidget(
          _buildTestApp(
            userProvider: userProvider,
            home: const Scaffold(body: AlreadyHaveAccountBanner()),
          ),
        );
        await tester.pump();

        await tester.tap(find.byKey(const Key('already_have_account_button')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('link_existing_email_field')),
          'usuario@iglesia.org',
        );
        await tester.enterText(
          find.byKey(const Key('link_existing_password_field')),
          'mala_clave',
        );

        final submitFinder = find.byKey(
          const Key('link_existing_submit_button'),
        );
        for (final entry in <(int, String, String, String)>[
          (400, 'invalid_credentials', 'Wrong', 'Correo o contraseña incorrectos.'),
          (403, 'account_not_linkable', 'Cuenta interna de administración.', 'Cuenta interna de administración.'),
          (409, 'account_has_data', 'La otra cuenta ya tiene actividad registrada.', 'La otra cuenta ya tiene actividad registrada.'),
          (409, 'provider_already_linked', 'Ya tiene otro proveedor vinculado.', 'Ya tiene otro proveedor vinculado.'),
          (502, 'firebase_unavailable', 'Temporal', 'El servicio de verificación no está disponible'),
        ]) {
          statusToReturn = entry.$1;
          codeToReturn = entry.$2;
          errorToReturn = entry.$3;
          await tester.ensureVisible(submitFinder);
          await tester.tap(submitFinder);
          await tester.pumpAndSettle();

          expect(
            find.byKey(const Key('link_existing_error_banner')),
            findsOneWidget,
          );
          expect(find.textContaining(entry.$4), findsOneWidget);
          expect(userProvider.isAuthenticated, isTrue);
          expect(api.token, 'empty_access_token');
        }

        // Probar "¿Olvidaste tu contraseña?"
        final forgotFinder = find.byKey(
          const Key('link_existing_forgot_password_button'),
        );
        await tester.ensureVisible(forgotFinder);
        await tester.tap(forgotFinder);
        await tester.pumpAndSettle();

        expect(resetCalled, isTrue);
        expect(
          find.byKey(const Key('link_existing_reset_banner')),
          findsOneWidget,
        );
      },
    );

    test(
      '401 en /auth/link-existing recupera sesión vía Firebase si hay id_token fresco o devuelve alreadyLinkedAfterDisconnect',
      () async {
        // Caso A: Recuperación silenciosa exitosa vía /auth/firebase
        final mockClientRecover = MockClient((request) async {
          if (request.url.path.endsWith('/auth/link-existing')) {
            return http.Response(
              jsonEncode({'code': 'unauthorized', 'error': 'Token revocado'}),
              401,
            );
          }
          if (request.url.path.endsWith('/auth/firebase')) {
            return http.Response(
              jsonEncode({
                'access_token': 'recovered_access',
                'refresh_token': 'recovered_refresh',
                'can_link_existing': false,
                'linked_providers': ['apple.com'],
                'role': 'member',
                'membership_status': 'approved',
                'church': {'id': 21, 'name': 'Iglesia Recuperada'},
                'user': {
                  'id': 77,
                  'name': 'Lenin Habitual',
                  'email': 'lenin@iglesia.org',
                  'role': 'member',
                },
              }),
              200,
            );
          }
          return http.Response('{"ok":true}', 200);
        });

        final storageA = _InMemoryTokenStorage(
          accessToken: 'stale_bearer',
          refreshToken: 'stale_refresh',
        );
        final apiA = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'stale_bearer',
          refreshToken: 'stale_refresh',
          client: mockClientRecover,
          storageService: storageA,
        );
        final providerA = UserProvider(
          api: apiA,
          storageService: storageA,
          firebaseFreshIdTokenResolver: ({bool forceRefresh = true}) async =>
              'fresh_firebase_id_token',
          pushTokenResolver: () async => 'push_token_1',
        );
        providerA.setCurrentUserForTesting(
          UserModel(
            id: 501,
            nombre: 'Apple Relay',
            email: 'relay@privaterelay.appleid.com',
            iglesiaActual: 'Sin iglesia seleccionada',
            fechaRegistro: '2026-12-30',
            avatarIniciales: 'AR',
            esMiembroVerificado: false,
            canLinkExisting: true,
          ),
        );

        final resA = await providerA.linkExistingAccount(
          login: 'lenin@iglesia.org',
          password: 'Secreta123!',
        );
        expect(resA.isSuccess, isTrue);
        expect(apiA.token, 'recovered_access');
        expect(providerA.currentUser?.iglesiaId, 21);

        // Caso B: Sin token Firebase -> alreadyLinkedAfterDisconnect y limpia Bearer caduco
        final mockClientNoToken = MockClient((request) async {
          return http.Response(
            jsonEncode({'code': 'unauthorized', 'error': 'Token revocado'}),
            401,
          );
        });
        final storageB = _InMemoryTokenStorage(
          accessToken: 'stale_bearer',
          refreshToken: 'stale_refresh',
        );
        final apiB = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'stale_bearer',
          refreshToken: 'stale_refresh',
          client: mockClientNoToken,
          storageService: storageB,
        );
        final providerB = UserProvider(
          api: apiB,
          storageService: storageB,
          firebaseFreshIdTokenResolver: ({bool forceRefresh = true}) async =>
              null,
        );
        providerB.setCurrentUserForTesting(
          UserModel(
            id: 501,
            nombre: 'Apple Relay',
            email: 'relay@privaterelay.appleid.com',
            iglesiaActual: 'Sin iglesia seleccionada',
            fechaRegistro: '2026-12-30',
            avatarIniciales: 'AR',
            esMiembroVerificado: false,
            canLinkExisting: true,
          ),
        );

        final resB = await providerB.linkExistingAccount(
          login: 'lenin@iglesia.org',
          password: 'Secreta123!',
        );
        expect(resB.isAlreadyLinkedAfterDisconnect, isTrue);
        expect(apiB.token, isNull);
        expect(providerB.isAuthenticated, isFalse);
      },
    );
  });

  group('Flujo 2: LinkedAccountsCard y POST /auth/link/firebase', () {
    testWidgets(
      'Muestra Vinculado, vincula Apple sin rotar tokens, reintenta 1 vez ante 400 invalid_firebase_token y ofrece Reintentar en 502',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        try {
          tester.view.physicalSize = const Size(800, 1000);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          int linkCalls = 0;
          String mode = 'retry_400_then_ok';
          final capturedLinkRequests = <http.Request>[];

          final mockClient = MockClient((request) async {
            if (request.url.path.endsWith('/auth/link/firebase')) {
              linkCalls++;
              capturedLinkRequests.add(request);
              if (mode == 'retry_400_then_ok' && linkCalls == 1) {
                return http.Response(
                  jsonEncode({
                    'code': 'invalid_firebase_token',
                    'error': 'Token expirado',
                  }),
                  400,
                );
              }
              if (mode == 'fail_502') {
                return http.Response(
                  jsonEncode({
                    'code': 'firebase_unavailable',
                    'error': 'Servicio no disponible',
                  }),
                  502,
                );
              }
              return http.Response(
                jsonEncode({
                  'linked': true,
                  'can_link_existing': false,
                  'linked_providers': ['google.com', 'apple.com'],
                  'user': {
                    'id': 88,
                    'name': 'Lenin Habitual',
                    'email': 'lenin@iglesia.org',
                    'role': 'member',
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 200);
          });

          final storage = _InMemoryTokenStorage(
            accessToken: 'keep_access_token',
            refreshToken: 'keep_refresh_token',
          );
          final api = AtrioApi(
            baseUrl: 'https://test.atrioapp.org',
            token: 'keep_access_token',
            refreshToken: 'keep_refresh_token',
            client: mockClient,
            storageService: storage,
          );
          final userProvider = UserProvider(
            api: api,
            storageService: storage,
            appleFirebaseTokenFlow: () async => 'apple_fb_token_1',
            googleFirebaseTokenFlow: () async => 'google_fb_token_1',
            firebaseFreshIdTokenResolver: ({bool forceRefresh = true}) async =>
                'apple_fb_token_fresh_2',
          );
          userProvider.setCurrentUserForTesting(
            UserModel(
              id: 88,
              nombre: 'Lenin Habitual',
              email: 'lenin@iglesia.org',
              iglesiaActual: 'Iglesia Vida Nueva',
              iglesiaId: 21,
              fechaRegistro: '2026-12-30',
              avatarIniciales: 'LH',
              esMiembroVerificado: true,
              role: UserRole.member,
              membershipStatus: 'approved',
              linkedProviders: const ['google.com'],
            ),
          );

          await tester.pumpWidget(
            _buildTestApp(
              userProvider: userProvider,
              home: const Scaffold(body: LinkedAccountsCard()),
            ),
          );
          await tester.pump();

          expect(find.byKey(const Key('google_linked_badge')), findsOneWidget);
          expect(
            find.byKey(const Key('link_apple_provider_button')),
            findsOneWidget,
          );

          await tester.tap(find.byKey(const Key('link_apple_provider_button')));
          await tester.pumpAndSettle();

          expect(linkCalls, 2);
          expect(
            jsonDecode(capturedLinkRequests[0].body)['id_token'],
            'apple_fb_token_1',
          );
          expect(
            jsonDecode(capturedLinkRequests[1].body)['id_token'],
            'apple_fb_token_fresh_2',
          );
          expect(
            capturedLinkRequests[0].headers['X-App-Code'],
            'atrio',
          );
          expect(
            capturedLinkRequests[0].headers.containsKey('Idempotency-Key'),
            isFalse,
          );
          expect(api.token, 'keep_access_token');
          expect(api.refreshToken, 'keep_refresh_token');
          expect(find.byKey(const Key('apple_linked_badge')), findsOneWidget);

          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getBool('apple_provider_linked'), isTrue);

          // Probar 502 en vinculación de Google -> SnackBar con acción "Reintentar"
          mode = 'fail_502';
          userProvider.setCurrentUserForTesting(
            userProvider.currentUser!.copyWith(
              linkedProviders: const ['apple.com'],
            ),
          );
          await tester.pump();
          await tester.tap(
            find.byKey(const Key('link_google_provider_button')),
          );
          await tester.pumpAndSettle();

          expect(find.text('Reintentar'), findsOneWidget);
          expect(userProvider.isAuthenticated, isTrue);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );

    testWidgets(
      'En Android oculta fila Apple si no está vinculado, pero la muestra en PerfilScreen si apple.com ya está vinculado',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          tester.view.physicalSize = const Size(800, 1000);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          final storage = _InMemoryTokenStorage(
            accessToken: 'android_token',
            refreshToken: 'android_refresh',
          );
          final api = AtrioApi(
            baseUrl: 'https://test.atrioapp.org',
            token: 'android_token',
            refreshToken: 'android_refresh',
            storageService: storage,
          );
          final userProvider = UserProvider(api: api, storageService: storage);
          userProvider.setCurrentUserForTesting(
            UserModel(
              id: 90,
              nombre: 'Usuario Android',
              email: 'android@iglesia.org',
              iglesiaActual: 'Iglesia Vida Nueva',
              iglesiaId: 21,
              fechaRegistro: '2026-12-30',
              avatarIniciales: 'UA',
              esMiembroVerificado: true,
              role: UserRole.member,
              membershipStatus: 'approved',
              linkedProviders: const [],
            ),
          );

          await tester.pumpWidget(
            _buildTestApp(
              userProvider: userProvider,
              home: const Scaffold(body: PerfilScreen()),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byKey(const Key('linked_accounts_card')), findsOneWidget);
          expect(
            find.byKey(const Key('link_google_provider_button')),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('link_apple_provider_button')),
            findsNothing,
          );

          userProvider.setCurrentUserForTesting(
            userProvider.currentUser!.copyWith(
              linkedProviders: const ['apple.com'],
            ),
          );
          await tester.pump();

          expect(find.byKey(const Key('apple_linked_badge')), findsOneWidget);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  });

  group('Seguridad en AtrioHttpLogger', () {
    test('Ofusca Authorization header y tokens en payloads como [REDACTED]', () {
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) logs.add(message);
      };

      try {
        AtrioHttpLogger.logRequest(
          method: 'POST',
          uri: Uri.parse(
            'https://test.atrioapp.org/atrio/portal/api/auth/link-existing',
          ),
          headers: const {
            'Authorization': 'Bearer super_secret_bearer_token_123456',
            'X-App-Code': 'atrio',
          },
          body: const {
            'login': 'lenin@iglesia.org',
            'password': 'my_password_secret',
            'id_token': 'my_firebase_id_token',
          },
        );
        final joined = logs.join('\n');
        expect(joined, isNot(contains('super_secret_bearer_token_123456')));
        expect(joined, isNot(contains('my_password_secret')));
        expect(joined, isNot(contains('my_firebase_id_token')));
        expect(joined, contains('Bearer [REDACTED]'));
        expect(joined, contains('X-App-Code: atrio'));
      } finally {
        debugPrint = originalDebugPrint;
      }
    });
  });
}
