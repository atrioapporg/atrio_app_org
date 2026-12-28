import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:atrio/atrio_api.dart';
import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/providers/ajustes_provider.dart';
import 'package:atrio/providers/iglesia_provider.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/screens/inicio_sesion_screen.dart';
import 'package:atrio/screens/perfil_screen.dart';
import 'package:atrio/servicios/auth_service.dart';
import 'package:atrio/servicios/token_storage_service.dart';

/// Implementación en memoria de TokenStorageService para pruebas herméticas
class MockTokenStorageService extends TokenStorageService {
  String? _accessToken;
  String? _refreshToken;
  DateTime? _expiresAt;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _expiresAt = expiresAt;
  }

  @override
  Future<void> saveAccessToken(String accessToken, {DateTime? expiresAt}) async {
    _accessToken = accessToken;
    if (expiresAt != null) _expiresAt = expiresAt;
  }

  @override
  Future<void> saveTokenExpiry(DateTime expiresAt) async {
    _expiresAt = expiresAt;
  }

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<DateTime?> getTokenExpiry() async => _expiresAt;

  @override
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    _expiresAt = null;
  }

  @override
  Future<void> clearAll() async {
    _accessToken = null;
    _refreshToken = null;
    _expiresAt = null;
  }

  @override
  Future<bool> hasToken() async => _accessToken != null && _accessToken!.isNotEmpty;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Flujo OAuth & Social Login (Google Sign-In) y Persistencia', () {
    test('AtrioApi.loginWithSocial persiste tokens en TokenStorageService', () async {
      final mockStorage = MockTokenStorageService();
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'access_token': 'real_social_access_token',
            'refresh_token': 'real_social_refresh_token',
            'user': {
              'id': 42,
              'name': 'Lenin Google Test',
              'email': 'leningrado.google@gmail.com',
              'role': 'user',
            },
          }),
          200,
        );
      });
      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: mockClient,
        storageService: mockStorage,
      );

      expect(api.isAuthenticated, isFalse);

      final result = await api.loginWithSocial(
        provider: 'google',
        email: 'leningrado.google@gmail.com',
        name: 'Lenin Google Test',
        idToken: 'mock_google_id_token_12345',
        accessToken: 'mock_google_access_token_abcde',
      );

      // Verificamos que los tokens se hayan guardado en memoria y en el almacenamiento seguro
      expect(api.isAuthenticated, isTrue);
      expect(api.token, 'real_social_access_token');
      expect(await mockStorage.getAccessToken(), 'real_social_access_token');
      expect(await mockStorage.getRefreshToken(), 'real_social_refresh_token');
      expect(result['user'], isNotNull);
      expect(result['user']['email'], 'leningrado.google@gmail.com');
    });

    test('AtrioApi.loginWithSocial lanza AtrioApiException ante 404 sin crear sesión falsa', () async {
      final mockStorage = MockTokenStorageService();
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Not found', 'code': 'not_found'}),
          404,
        );
      });
      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: mockClient,
        storageService: mockStorage,
      );

      await expectLater(
        () => api.loginWithSocial(
          provider: 'google',
          email: 'usuario.existente@example.com',
          name: 'Usuario Existente',
        ),
        throwsA(isA<AtrioApiException>()),
      );

      expect(api.isAuthenticated, isFalse);
      expect(api.token, isNull);
      expect(await mockStorage.getAccessToken(), isNull);
    });

    test('UserProvider.loginWithSocial actualiza el estado global reactivo', () async {
      final mockStorage = MockTokenStorageService();
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'access_token': 'social_access_999',
            'refresh_token': 'social_refresh_999',
            'user': {
              'id': 88,
              'name': 'Juan Social Google',
              'email': 'juan.social@gmail.com',
              'role': 'user',
            },
          }),
          200,
        );
      });
      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: mockClient,
        storageService: mockStorage,
      );
      final userProvider = UserProvider(api: api, storageService: mockStorage);

      expect(userProvider.isAuthenticated, isFalse);
      expect(userProvider.currentUser, isNull);

      final ok = await userProvider.loginWithSocial(
        provider: 'google',
        email: 'juan.social@gmail.com',
        nombre: 'Juan Social Google',
        idToken: 'token_google_999',
        iglesiaActual: 'Comunidad de Gracia',
      );

      expect(ok, isTrue);
      expect(userProvider.isAuthenticated, isTrue);
      expect(userProvider.currentUser, isNotNull);
      expect(userProvider.currentUser!.nombre, 'Juan Social Google');
      expect(userProvider.currentUser!.email, 'juan.social@gmail.com');
      expect(userProvider.currentUser!.iglesiaActual, 'Comunidad de Gracia');
      expect(userProvider.role, UserRole.user);

      // Verificar que SharedPreferences guardó la sesión
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isLoggedIn'), isTrue);
      expect(prefs.getString('userEmail'), 'juan.social@gmail.com');
    });

    test('UserProvider.loginWithGoogle hidrata /me cuando POST /auth/google devuelve payload parcial', () async {
      final mockStorage = MockTokenStorageService();
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/google')) {
          return http.Response(
            jsonEncode({
              'token': 'google_jwt_access',
              'refresh_token': 'google_jwt_refresh',
              'created': false,
              'user': {
                'id': 105,
                'name': 'Usuario Existente',
                'email': 'usuario.existente@example.com',
                'role': 'user',
              },
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/me')) {
          return http.Response(
            jsonEncode({
              'id': 105,
              'name': 'Usuario Existente',
              'email': 'usuario.existente@example.com',
              'role': 'member',
              'membership_status': 'approved',
              'church': {
                'id': 12,
                'name': 'Iglesia Vida Nueva',
                'has_active_subscription': true,
              },
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      });

      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: mockClient,
        storageService: mockStorage,
      );
      final userProvider = UserProvider(api: api, storageService: mockStorage);

      final res = await userProvider.loginWithGoogle(idToken: 'valid_google_id_token');

      expect(res, isNotNull);
      expect(res!['created'], isFalse);
      expect(userProvider.isAuthenticated, isTrue);
      expect(userProvider.hasSelectedOrLinkedChurch, isTrue);
      expect(userProvider.currentStage, AppStage.memberHome);
      expect(userProvider.currentUser?.iglesiaActual, 'Iglesia Vida Nueva');
      expect(userProvider.currentUser?.iglesiaId, 12);
    });

    test('UserProvider.updateUserProfile inicializa UserModel si era null (resiliencia)', () {
      final userProvider = UserProvider();
      userProvider.setCurrentUserForTesting(null);
      expect(userProvider.currentUser, isNull);

      userProvider.updateUserProfile(
        nombre: 'Carlos Resiliente',
        email: 'carlos@demo.com',
        telefono: '8095551234',
        iglesiaActual: 'Iglesia Central',
      );

      expect(userProvider.currentUser, isNotNull);
      expect(userProvider.currentUser!.nombre, 'Carlos Resiliente');
      expect(userProvider.currentUser!.email, 'carlos@demo.com');
      expect(userProvider.currentUser!.avatarIniciales, 'C');
    });

    testWidgets('PerfilScreen refleja la sesión activa de Google y no cae en modo invitado',
        (tester) async {
      final mockStorage = MockTokenStorageService();
      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        token: 'valid_bearer_token',
        storageService: mockStorage,
      );
      final userProvider = UserProvider(api: api, storageService: mockStorage);

      // Simulamos el usuario autenticado vía Google
      userProvider.setCurrentUserForTesting(
        UserModel(
          id: 55,
          nombre: 'Lenin Google',
          email: 'leningrado.google@gmail.com',
          iglesiaActual: 'Iglesia Atrio Central',
          iglesiaId: 1,
          fechaRegistro: '2026-10-23',
          avatarIniciales: 'LG',
          esMiembroVerificado: true,
          role: UserRole.user,
          permissions: const {'view_content', 'manage_profile'},
          isReadOnly: false,
        ),
      );

      expect(userProvider.isAuthenticated, isTrue);

      final iglesiaProvider = IglesiaProvider();
      final ajustesProvider = AjustesProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: userProvider),
            ChangeNotifierProvider<IglesiaProvider>.value(value: iglesiaProvider),
            ChangeNotifierProvider<AjustesProvider>.value(value: ajustesProvider),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('es'),
            home: Scaffold(
              body: PerfilScreen(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 1. Debe mostrar el nombre del usuario autenticado por Google
      expect(find.text('Lenin Google'), findsOneWidget);

      // 2. NO debe mostrar "Usuario invitado"
      expect(find.text('Usuario invitado'), findsNothing);

      // 3. NO debe mostrar el banner amarillo de advertencia de modo invitado
      expect(
        find.textContaining('Estás navegando en modo invitado'),
        findsNothing,
      );

      // 4. Debe mostrar el botón de Cerrar sesión (no el de Iniciar sesión)
      expect(find.text('Cerrar sesión'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsAtLeastNWidgets(1));
    });

    testWidgets('PerfilScreen muestra modo invitado cuando no hay sesión activa',
        (tester) async {
      final mockStorage = MockTokenStorageService();
      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        token: null, // Sin token
        storageService: mockStorage,
      );
      final userProvider = UserProvider(api: api, storageService: mockStorage);
      userProvider.setCurrentUserForTesting(null); // Sin usuario

      expect(userProvider.isAuthenticated, isFalse);

      final iglesiaProvider = IglesiaProvider();
      final ajustesProvider = AjustesProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: userProvider),
            ChangeNotifierProvider<IglesiaProvider>.value(value: iglesiaProvider),
            ChangeNotifierProvider<AjustesProvider>.value(value: ajustesProvider),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('es'),
            home: Scaffold(
              body: PerfilScreen(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Debe mostrar "Usuario invitado" y el banner de modo invitado
      expect(find.text('Usuario invitado'), findsOneWidget);
      expect(
        find.textContaining('Estás navegando en modo invitado'),
        findsOneWidget,
      );
      expect(find.text('Iniciar sesión'), findsWidgets);
    });

    test('UserProvider.loginWithGoogle captura excepciones de red sin filtrar texto técnico crudo', () async {
      final mockStorage = MockTokenStorageService();
      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        storageService: mockStorage,
      );
      final userProvider = UserProvider(api: api, storageService: mockStorage);

      // Simulamos llamada con token inválido que provoca fallo
      final result = await userProvider.loginWithGoogle(idToken: 'invalid_token_test');

      expect(result, isNull);
      expect(userProvider.isAuthenticated, isFalse);
      expect(userProvider.errorMessage, isNotNull);
      // Blindaje: El mensaje NUNCA debe contener trazas de Java/ApiException ni objetos crudos
      expect(userProvider.errorMessage!.contains('com.google.android.gms'), isFalse);
      expect(userProvider.errorMessage!.contains('ApiException'), isFalse);
    });

    testWidgets('AppLocalizations contiene claves para blindaje y feedback de Google Sign-In',
        (tester) async {
      late AppLocalizations l10nEs;
      late AppLocalizations l10nEn;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('es'),
          home: Builder(
            builder: (ctx) {
              l10nEs = AppLocalizations.of(ctx)!;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();

      expect(l10nEs.errorConexionGoogleTitulo, 'Conexión con Google');
      expect(l10nEs.errorGoogleRed.contains('servicios de Google'), isTrue);
      expect(l10nEs.errorGoogleConfig.contains('ApiException 10'), isTrue);
      expect(l10nEs.errorGoogleGenerico.isNotEmpty, isTrue);
      expect(l10nEs.bienvenidoAtrioUsuario('Carlos'), '¡Bienvenido a ATRIO, Carlos!');
      expect(l10nEs.bienvenidoDeNuevoUsuario('Carlos'), '¡Bienvenido de nuevo, Carlos!');

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Builder(
            builder: (ctx) {
              l10nEn = AppLocalizations.of(ctx)!;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();

      expect(l10nEn.errorConexionGoogleTitulo, 'Google Connection');
      expect(l10nEn.errorGoogleRed.contains('Google services'), isTrue);
      expect(l10nEn.bienvenidoAtrioUsuario('John'), 'Welcome to ATRIO, John!');
      expect(l10nEn.bienvenidoDeNuevoUsuario('John'), 'Welcome back, John!');
    });

    test('AuthService.isDeveloperConfigError detecta con precisión ApiException 10 (Play App Signing)', () {
      final apiEx10 = PlatformException(
        code: 'sign_in_failed',
        message: 'com.google.android.gms.common.api.ApiException: 10: ',
      );
      final networkEx = PlatformException(
        code: 'network_error',
        message: 'com.google.android.gms.common.api.ApiException: 7: ',
      );
      final canceledEx = PlatformException(
        code: 'sign_in_canceled',
        message: 'com.google.android.gms.common.api.ApiException: 12501: ',
      );

      expect(AuthService.isDeveloperConfigError(apiEx10), isTrue);
      expect(AuthService.isDeveloperConfigError(networkEx), isFalse);
      expect(AuthService.isDeveloperConfigError(canceledEx), isFalse);
    });

    testWidgets(
      'InicioSesionScreen muestra "Acceder con Apple ID" debajo de Google con las mismas dimensiones',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        final mockStorage = MockTokenStorageService();
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: null,
          storageService: mockStorage,
        );
        final userProvider = UserProvider(api: api, storageService: mockStorage);
        userProvider.setCurrentUserForTesting(null);
        final iglesiaProvider = IglesiaProvider();
        final ajustesProvider = AjustesProvider();

        Future<void> pumpLoginScreen(Size surfaceSize) async {
          await tester.binding.setSurfaceSize(surfaceSize);
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<UserProvider>.value(value: userProvider),
                ChangeNotifierProvider<IglesiaProvider>.value(
                  value: iglesiaProvider,
                ),
                ChangeNotifierProvider<AjustesProvider>.value(
                  value: ajustesProvider,
                ),
              ],
              child: const MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: Locale('es'),
                home: InicioSesionScreen(),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }

        addTearDown(() => tester.binding.setSurfaceSize(null));

        // 1. Verificar en tamaño estándar (430x932)
        await pumpLoginScreen(const Size(430, 932));

        final googleFinder = find.text('Continuar con Google');
        final appleFinder = find.text('Acceder con Apple ID');
        final loginFinder = find.text('Iniciar sesión');

        expect(googleFinder, findsOneWidget);
        expect(appleFinder, findsOneWidget);
        expect(loginFinder, findsOneWidget);

        final googleButtonFinder = find.ancestor(
          of: googleFinder,
          matching: find.byType(ElevatedButton),
        );
        final appleButtonFinder = find.ancestor(
          of: appleFinder,
          matching: find.byType(ElevatedButton),
        );
        final loginButtonFinder = find.ancestor(
          of: loginFinder,
          matching: find.byType(ElevatedButton),
        );

        expect(googleButtonFinder, findsOneWidget);
        expect(appleButtonFinder, findsOneWidget);
        expect(loginButtonFinder, findsOneWidget);

        final googleTopLeft = tester.getTopLeft(googleButtonFinder);
        final appleTopLeft = tester.getTopLeft(appleButtonFinder);
        final loginTopLeft = tester.getTopLeft(loginButtonFinder);

        expect(appleTopLeft.dy, greaterThan(googleTopLeft.dy));
        expect(loginTopLeft.dy, greaterThan(appleTopLeft.dy));

        final googleSize = tester.getSize(googleButtonFinder);
        final appleSize = tester.getSize(appleButtonFinder);
        final loginSize = tester.getSize(loginButtonFinder);

        expect(appleSize, equals(googleSize));
        expect(appleSize, equals(loginSize));

        // 2. Verificar en tamaño compacto (375x667) sin overflow y mismas dimensiones
        await pumpLoginScreen(const Size(375, 667));

        expect(find.text('Continuar con Google'), findsOneWidget);
        expect(find.text('Acceder con Apple ID'), findsOneWidget);
        expect(find.text('Iniciar sesión'), findsOneWidget);

        final compactGoogleSize = tester.getSize(
          find.ancestor(
            of: find.text('Continuar con Google'),
            matching: find.byType(ElevatedButton),
          ),
        );
        final compactAppleSize = tester.getSize(
          find.ancestor(
            of: find.text('Acceder con Apple ID'),
            matching: find.byType(ElevatedButton),
          ),
        );
        final compactLoginSize = tester.getSize(
          find.ancestor(
            of: find.text('Iniciar sesión'),
            matching: find.byType(ElevatedButton),
          ),
        );

        expect(compactAppleSize, equals(compactGoogleSize));
        expect(compactAppleSize, equals(compactLoginSize));
      },
    );

    testWidgets(
      'InicioSesionScreen oculta "Acceder con Apple ID" en dispositivos Android',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final mockStorage = MockTokenStorageService();
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: null,
          storageService: mockStorage,
        );
        final userProvider = UserProvider(api: api, storageService: mockStorage);
        userProvider.setCurrentUserForTesting(null);
        final iglesiaProvider = IglesiaProvider();
        final ajustesProvider = AjustesProvider();

        await tester.binding.setSurfaceSize(const Size(430, 932));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<UserProvider>.value(value: userProvider),
              ChangeNotifierProvider<IglesiaProvider>.value(
                value: iglesiaProvider,
              ),
              ChangeNotifierProvider<AjustesProvider>.value(
                value: ajustesProvider,
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('es'),
              home: InicioSesionScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Continuar con Google'), findsOneWidget);
        expect(find.text('Acceder con Apple ID'), findsNothing);
        expect(find.text('Iniciar sesión'), findsOneWidget);
      },
    );
  });

  group('Flujo Sign in with Apple (POST /auth/apple, Nonce y Errores)', () {
    test('AuthService.generateRawNonce y sha256ofString generan nonce y hash SHA-256 válidos', () {
      final nonce1 = AuthService.generateRawNonce();
      final nonce2 = AuthService.generateRawNonce();

      expect(nonce1.length, 32);
      expect(nonce2.length, 32);
      expect(nonce1, isNot(equals(nonce2)));
      expect(RegExp(r'^[A-Za-z0-9\-._]+$').hasMatch(nonce1), isTrue);

      // Vector SHA-256 conocido para "abc"
      expect(
        AuthService.sha256ofString('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect(AuthService.sha256ofString(nonce1).length, 64);
    });

    test('AtrioApi.loginWithApple envía POST /auth/apple sin Authorization, omite nombres vacíos y trunca device_name', () async {
      final mockStorage = MockTokenStorageService();
      late http.Request capturedRequest;
      late Map<String, dynamic> capturedBody;

      final mockClient = MockClient((request) async {
        capturedRequest = request;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'token': 'apple_jwt_access',
            'access_token': 'apple_jwt_access',
            'refresh_token': 'apple_jwt_refresh',
            'created': true,
            'user': {
              'id': 201,
              'name': 'Apple User',
              'email': 'xyz@privaterelay.appleid.com',
              'role': 'user',
            },
          }),
          201,
        );
      });

      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        token: 'stale_bearer_token',
        client: mockClient,
        storageService: mockStorage,
      );

      final longDevice = 'iPhone_De_Prueba_Con_Un_Nombre_Sumamente_Largo_Que_Supera_Sesenta_Caracteres';
      final result = await api.loginWithApple(
        identityToken: 'apple_id_token_123',
        rawNonce: 'raw_nonce_xyz',
        authorizationCode: 'apple_auth_code_456',
        givenName: '',
        familyName: null,
        deviceName: longDevice,
      );

      expect(capturedRequest.method, 'POST');
      expect(capturedRequest.url.path, '/atrio/portal/api/auth/apple');
      expect(capturedRequest.headers.containsKey('Authorization'), isFalse);

      expect(capturedBody['identity_token'], 'apple_id_token_123');
      expect(capturedBody['raw_nonce'], 'raw_nonce_xyz');
      expect(capturedBody['authorization_code'], 'apple_auth_code_456');
      expect(capturedBody.containsKey('given_name'), isFalse);
      expect(capturedBody.containsKey('family_name'), isFalse);
      expect(capturedBody['device_name'], longDevice.substring(0, 60));

      expect(result['created'], isTrue);
      expect(api.token, 'apple_jwt_access');
      expect(await mockStorage.getAccessToken(), 'apple_jwt_access');
      expect(await mockStorage.getRefreshToken(), 'apple_jwt_refresh');
    });

    test('UserProvider.loginWithApple maneja 201/200, hidrata /me y persiste auth_provider=apple', () async {
      final mockStorage = MockTokenStorageService();
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/apple')) {
          return http.Response(
            jsonEncode({
              'token': 'apple_access_201',
              'refresh_token': 'apple_refresh_201',
              'created': true,
              'user': {
                'id': 301,
                'name': 'María Apple',
                'email': 'maria@privaterelay.appleid.com',
                'role': 'user',
              },
            }),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path.endsWith('/me')) {
          return http.Response(
            jsonEncode({
              'id': 301,
              'name': 'María Apple',
              'email': 'maria@privaterelay.appleid.com',
              'role': 'member',
              'membership_status': 'approved',
              'church': {
                'id': 21,
                'name': 'Iglesia Gracia',
                'has_active_subscription': true,
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{}', 200);
      });

      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: mockClient,
        storageService: mockStorage,
      );
      final userProvider = UserProvider(api: api, storageService: mockStorage);

      final res = await userProvider.loginWithApple(
        identityToken: 'apple_token',
        rawNonce: 'raw_nonce',
        authorizationCode: 'auth_code',
        givenName: 'María',
        familyName: 'Apple',
        deviceName: 'iPhone 15',
      );

      expect(res, isNotNull);
      expect(res!['created'], isTrue);
      expect(userProvider.isAuthenticated, isTrue);
      expect(userProvider.currentUser?.nombre, 'María Apple');
      expect(userProvider.currentUser?.iglesiaId, 21);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isLoggedIn'), isTrue);
      expect(prefs.getString('auth_provider'), 'apple');
    });

    test('UserProvider.loginWithApple traduce correctamente códigos de error de Apple (401/400/409/502/503)', () async {
      Future<String?> runWithError(int status, String code) async {
        final mockStorage = MockTokenStorageService();
        final mockClient = MockClient((request) async {
          return http.Response(
            jsonEncode({'error': 'Backend error', 'code': code}),
            status,
          );
        });
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          client: mockClient,
          storageService: mockStorage,
        );
        final provider = UserProvider(api: api, storageService: mockStorage);
        final res = await provider.loginWithApple(
          identityToken: 'token',
          rawNonce: 'nonce',
        );
        expect(res, isNull);
        return provider.errorMessage;
      }

      expect(
        await runWithError(401, 'invalid_apple_token'),
        contains('token de Apple'),
      );
      expect(
        await runWithError(401, 'invalid_apple_nonce'),
        contains('seguridad del inicio de sesión con Apple'),
      );
      expect(
        await runWithError(400, 'email_missing'),
        contains('correo electrónico'),
      );
      expect(
        await runWithError(409, 'account_exists'),
        contains('cuenta registrada con este correo'),
      );
      expect(
        await runWithError(502, 'apple_unavailable'),
        contains('servicios de Apple'),
      );
      expect(
        await runWithError(503, 'apple_disabled'),
        contains('desactivado'),
      );
    });
  });

  group('Flujo Unificado Firebase Auth -> POST /atrio/portal/api/auth/firebase', () {
    test('AtrioApi.loginWithFirebase envía POST /atrio/portal/api/auth/firebase sin Authorization y persiste tokens (200/201)', () async {
      final mockStorage = MockTokenStorageService();
      Uri? capturedUri;
      Map<String, String>? capturedHeaders;
      Map<String, dynamic>? capturedBody;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        capturedHeaders = request.headers;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'created': true,
            'needs_profile_name': false,
            'token': 'odoo_fb_access_201',
            'access_token': 'odoo_fb_access_201',
            'refresh_token': 'odoo_fb_refresh_201',
            'expires_in': 1800,
            'user': {
              'id': 88,
              'name': 'Ana Firebase',
              'email': 'ana@example.com',
              'role': 'user',
            },
          }),
          201,
        );
      });

      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        token: 'stale_token_should_not_be_sent',
        client: mockClient,
        storageService: mockStorage,
      );

      final result = await api.loginWithFirebase(
        idToken: 'firebase_id_token_xyz',
        deviceName: 'iPhone',
        givenName: 'Ana',
        familyName: 'Firebase',
        appleAuthorizationCode: 'apple_auth_code_123',
      );

      expect(capturedUri.toString(), 'https://test.atrioapp.org/atrio/portal/api/auth/firebase');
      expect(capturedHeaders?.containsKey('Authorization'), isFalse);
      expect(capturedBody?['id_token'], 'firebase_id_token_xyz');
      expect(capturedBody?['device_name'], 'iPhone');
      expect(capturedBody?['given_name'], 'Ana');
      expect(capturedBody?['family_name'], 'Firebase');
      expect(capturedBody?['apple_authorization_code'], 'apple_auth_code_123');
      expect(result['created'], isTrue);
      expect(api.token, 'odoo_fb_access_201');
      expect(await mockStorage.getAccessToken(), 'odoo_fb_access_201');
      expect(await mockStorage.getRefreshToken(), 'odoo_fb_refresh_201');
    });

    test('UserProvider.loginWithFirebase hidrata /me conservando created y traduce códigos de error', () async {
      final mockStorage = MockTokenStorageService();
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/auth/firebase')) {
          return http.Response(
            jsonEncode({
              'created': true,
              'needs_profile_name': false,
              'access_token': 'fb_access_hydrated',
              'refresh_token': 'fb_refresh_hydrated',
              'user': {'id': 91, 'name': 'Mateo', 'email': 'mateo@example.com'},
            }),
            201,
          );
        }
        if (request.url.path.endsWith('/me')) {
          return http.Response(
            jsonEncode({
              'id': 91,
              'name': 'Mateo',
              'email': 'mateo@example.com',
              'role': 'member',
              'membership_status': 'approved',
              'church': {'id': 21, 'name': 'Iglesia Central'},
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final api = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: mockClient,
        storageService: mockStorage,
      );
      final provider = UserProvider(api: api, storageService: mockStorage);

      final res = await provider.loginWithFirebase(
        idToken: 'firebase_id_token_ok',
        provider: 'apple',
        deviceName: 'iPhone',
      );

      expect(res, isNotNull);
      expect(res!['created'], isTrue);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser?.iglesiaId, 21);

      Future<String?> runError(int status, String code) async {
        final errStorage = MockTokenStorageService();
        final errClient = MockClient((request) async {
          return http.Response(
            jsonEncode({'error': 'Error', 'code': code}),
            status,
          );
        });
        final errApi = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          client: errClient,
          storageService: errStorage,
        );
        final errProvider = UserProvider(api: errApi, storageService: errStorage);
        final r = await errProvider.loginWithFirebase(idToken: 'tok');
        expect(r, isNull);
        return errProvider.errorMessage;
      }

      expect(await runError(401, 'invalid_firebase_token'), contains('verificación expiró'));
      expect(await runError(403, 'email_unverified'), contains('correo electrónico verificado'));
      expect(await runError(409, 'account_exists'), contains('cuenta registrada'));
      expect(await runError(503, 'firebase_disabled'), contains('desactivado'));

      // rethrowNotFound=true relanza 404 para permitir fallback limpio
      final notFoundStorage = MockTokenStorageService();
      final notFoundClient = MockClient((request) async {
        return http.Response(jsonEncode({'error': 'Not found'}), 404);
      });
      final notFoundApi = AtrioApi(
        baseUrl: 'https://test.atrioapp.org',
        client: notFoundClient,
        storageService: notFoundStorage,
      );
      final notFoundProvider = UserProvider(
        api: notFoundApi,
        storageService: notFoundStorage,
      );
      await expectLater(
        () => notFoundProvider.loginWithFirebase(
          idToken: 'tok',
          rethrowNotFound: true,
        ),
        throwsA(isA<AtrioApiException>()),
      );
    });
  });
}
