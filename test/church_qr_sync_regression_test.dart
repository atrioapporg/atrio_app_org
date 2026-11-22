import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:atrio/atrio_api.dart';
import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/main.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/providers/admin_provider.dart';
import 'package:atrio/providers/ajustes_provider.dart';
import 'package:atrio/providers/iglesia_provider.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/screens/perfil_screen.dart';
import 'package:atrio/servicios/token_storage_service.dart';
import 'package:atrio/widgets/church_qr_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockTokenStorageService extends Fake implements TokenStorageService {
  String? _accessToken = 'valid_test_token';
  String? _refreshToken = 'valid_refresh_token';

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<DateTime?> getTokenExpiry() async =>
      DateTime.now().add(const Duration(hours: 1));

  @override
  Future<bool> hasToken() async =>
      _accessToken != null && _accessToken!.isNotEmpty;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    DateTime? expiresAt,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<void> saveAccessToken(
    String accessToken, {
    DateTime? expiresAt,
  }) async {
    _accessToken = accessToken;
  }

  @override
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
  }

  @override
  Future<void> clearAll() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Uint8List dummyPngBytes = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x60, 0x60, 0x60, 0x60,
    0x00, 0x00, 0x00, 0x05, 0x00, 0x01, 0xa7, 0x3d, 0x4c, 0x3d, 0x00, 0x00,
    0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ChurchQrManager.clearCache();
  });

  group('Regresión Sincronización Iglesia / Membresía / QR Oficial', () {
    test(
      '1. IglesiaProvider no inyecta "Parroquia San Juan Eudes" con prefs vacías ni con texto plano corrupto',
      () async {
        // Caso A: SharedPreferences vacío
        SharedPreferences.setMockInitialValues({});
        final provider = IglesiaProvider();
        await provider.cargarIglesiaSeleccionada();

        expect(provider.tieneIglesiaGuardada, isFalse);
        expect(provider.iglesiaActual, isNull);
        expect(provider.errorMessage, isNull);

        // Caso B: SharedPreferences contaminado con texto plano no-JSON
        SharedPreferences.setMockInitialValues({
          'iglesia_guardada': 'Parroquia Nuestra Señora del Amparo',
        });
        await provider.cargarIglesiaSeleccionada();

        expect(provider.tieneIglesiaGuardada, isFalse);
        expect(provider.iglesiaActual, isNull);
        expect(provider.errorMessage, isNull);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('iglesia_guardada'), isNull);
      },
    );

    test(
      '2. IglesiaProvider.syncWithUser sincroniza con la iglesia activa del usuario y limpia al cerrar sesión',
      () async {
        final provider = IglesiaProvider();
        final amparoUser = UserModel(
          id: 77,
          nombre: 'Feligrés Amparo',
          email: 'feligres@amparo.org',
          iglesiaActual: 'Parroquia Nuestra Señora del Amparo',
          iglesiaId: 42,
          membershipStatus: 'approved',
          fechaRegistro: '2026-06-01',
          avatarIniciales: 'FA',
          esMiembroVerificado: true,
          role: UserRole.member,
        );

        await provider.syncWithUser(amparoUser, isAuthenticated: true);

        expect(provider.tieneIglesiaGuardada, isTrue);
        expect(provider.iglesiaActual, isNotNull);
        expect(provider.iglesiaActual!.id, equals(42));
        expect(
          provider.iglesiaActual!.nombre,
          equals('Parroquia Nuestra Señora del Amparo'),
        );

        // Verificar que se guardó JSON válido legible en recarga
        final prefs = await SharedPreferences.getInstance();
        final savedRaw = prefs.getString('iglesia_guardada');
        expect(savedRaw, isNotNull);
        expect(() => jsonDecode(savedRaw!), returnsNormally);

        // Al cambiar de iglesia, reemplaza inmediatamente
        final otraIglesiaUser = amparoUser.copyWith(
          iglesiaId: 99,
          iglesiaActual: 'Catedral Primada',
        );
        await provider.syncWithUser(otraIglesiaUser, isAuthenticated: true);
        expect(provider.iglesiaActual!.id, equals(99));
        expect(provider.iglesiaActual!.nombre, equals('Catedral Primada'));

        // Al cerrar sesión, purga memoria y SharedPreferences
        await provider.syncWithUser(null, isAuthenticated: false);
        expect(provider.tieneIglesiaGuardada, isFalse);
        expect(provider.iglesiaActual, isNull);
        expect(prefs.getString('iglesia_guardada'), isNull);
      },
    );

    test(
      '3. UserModel.fromOdooJson y resolveStage mantienen estado pendiente aunque /me incluya member y church',
      () {
        final mePayloadPendiente = {
          'id': 501,
          'name': 'Usuario Pendiente',
          'email': 'pendiente@atrio.org',
          'role': 'user',
          'membership_status': 'membership_pending',
          'member': {'id': 88, 'phone': '8095550101', 'status': 'pending'},
          'church': {
            'id': 42,
            'name': 'Parroquia Nuestra Señora del Amparo',
            'has_active_subscription': true,
          },
          'requested_church_id': 42,
        };

        final user = UserModel.fromOdooJson(mePayloadPendiente);
        final stage = resolveStage(mePayloadPendiente);

        expect(user.isMembershipPending, isTrue);
        expect(user.esMiembroVerificado, isFalse);
        expect(user.isChurchApproved, isFalse);
        expect(stage, equals(AppStage.waitingApproval));
      },
    );

    test(
      '4. UserProvider no auto-promueve a approved y reconcilia estado ante 403 membership_pending',
      () async {
        String serverMembershipStatus = 'membership_pending';
        String serverRole = 'user';
        final mockStorage = _MockTokenStorageService();

        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/me')) {
            return http.Response(
              jsonEncode({
                'id': 120,
                'name': 'María Prueba',
                'email': 'maria@amparo.org',
                'role': serverRole,
                'membership_status': serverMembershipStatus,
                'church': {
                  'id': 42,
                  'name': 'Parroquia Nuestra Señora del Amparo',
                  'has_active_subscription': true,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        });

        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'valid_test_token',
          storageService: mockStorage,
          client: mockClient,
        );
        final userProvider = UserProvider(api: api, storageService: mockStorage);

        // Simular estado obsoleto en memoria que dice 'approved'
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 120,
            nombre: 'María Prueba',
            email: 'maria@amparo.org',
            iglesiaActual: 'Parroquia Nuestra Señora del Amparo',
            iglesiaId: 42,
            membershipStatus: 'approved',
            fechaRegistro: '2026-01-01',
            avatarIniciales: 'MP',
            esMiembroVerificado: true,
            role: UserRole.member,
          ),
        );

        await userProvider.handleMembershipPendingFromApi();

        expect(userProvider.membershipStatus, equals('membership_pending'));
        expect(userProvider.isMembershipPending, isTrue);
        expect(userProvider.isChurchApproved, isFalse);

        // Si el servidor ahora devuelve none sin iglesia asignada, tampoco debe fabricar 'approved'
        serverMembershipStatus = 'none';
        final apiNoChurch = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'valid_test_token',
          storageService: mockStorage,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'id': 120,
                'name': 'María Prueba',
                'email': 'maria@amparo.org',
                'role': 'user',
                'membership_status': 'none',
                'church': null,
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        final userProvider2 = UserProvider(
          api: apiNoChurch,
          storageService: mockStorage,
        );
        userProvider2.setCurrentUserForTesting(
          UserModel(
            id: 120,
            nombre: 'María Prueba',
            email: 'maria@amparo.org',
            iglesiaActual: 'Parroquia Nuestra Señora del Amparo',
            iglesiaId: null,
            membershipStatus: 'none',
            fechaRegistro: '2026-01-01',
            avatarIniciales: 'MP',
            esMiembroVerificado: false,
            role: UserRole.user,
          ),
        );

        await userProvider2.refreshUserProfile();
        expect(userProvider2.membershipStatus, isNot(equals('approved')));
        expect(userProvider2.isChurchApproved, isFalse);
      },
    );

    testWidgets(
      '5. ChurchQrManager deduplica peticiones concurrentes, aísla caché por usuario/iglesia y maneja 403 membership_pending',
      (tester) async {
        int qrCalls = 0;
        bool returnPending403 = false;
        Completer<void>? inFlightGate;

        final mockStorage = _MockTokenStorageService();
        final mockClient = MockClient((request) async {
          if (request.url.path.endsWith('/church/qr.png')) {
            qrCalls++;
            final gate = inFlightGate;
            if (gate != null) {
              await gate.future;
            }
            if (returnPending403) {
              return http.Response(
                jsonEncode({
                  'code': 'membership_pending',
                  'error': 'El acceso está pendiente de aprobación o activación.',
                }),
                403,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response.bytes(
              dummyPngBytes,
              200,
              headers: {
                'content-type': 'image/png',
                'x-atrio-join-url': 'https://atrioapp.odoo19rd.com/c/amparo-42',
              },
            );
          }
          if (request.url.path.endsWith('/me')) {
            return http.Response(
              jsonEncode({
                'id': 200,
                'name': 'Ana Amparo',
                'email': 'ana@amparo.org',
                'role': returnPending403 ? 'user' : 'member',
                'membership_status':
                    returnPending403 ? 'membership_pending' : 'approved',
                'church': {
                  'id': 42,
                  'name': 'Parroquia Nuestra Señora del Amparo',
                  'has_active_subscription': true,
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        });

        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'valid_test_token',
          storageService: mockStorage,
          client: mockClient,
        );
        final userProvider = UserProvider(api: api, storageService: mockStorage);
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 200,
            nombre: 'Ana Amparo',
            email: 'ana@amparo.org',
            iglesiaActual: 'Parroquia Nuestra Señora del Amparo',
            iglesiaId: 42,
            membershipStatus: 'approved',
            fechaRegistro: '2026-01-01',
            avatarIniciales: 'AA',
            esMiembroVerificado: true,
            role: UserRole.member,
          ),
        );

        late BuildContext capturedCtx;
        await tester.pumpWidget(
          ChangeNotifierProvider<UserProvider>.value(
            value: userProvider,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('es'),
              home: Scaffold(
                body: Builder(
                  builder: (ctx) {
                    capturedCtx = ctx;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );

        // 5a. Deduplicación single-flight en dos llamadas concurrentes
        inFlightGate = Completer<void>();
        final f1 = ChurchQrManager.obtenerQrDetallado(
          context: capturedCtx,
          churchId: 42,
        );
        final f2 = ChurchQrManager.obtenerQrDetallado(
          context: capturedCtx,
          churchId: 42,
        );
        await tester.pump();
        inFlightGate.complete();
        inFlightGate = null;

        final results = await Future.wait([f1, f2]);
        expect(results[0].isSuccess, isTrue);
        expect(results[1].isSuccess, isTrue);
        expect(qrCalls, equals(1));

        // 5b. Al cambiar de usuario o iglesia, no reutiliza caché de la sesión anterior
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 201,
            nombre: 'Otro Usuario',
            email: 'otro@amparo.org',
            iglesiaActual: 'Parroquia Nuestra Señora del Amparo',
            iglesiaId: 42,
            membershipStatus: 'approved',
            fechaRegistro: '2026-01-01',
            avatarIniciales: 'OU',
            esMiembroVerificado: true,
            role: UserRole.member,
          ),
        );
        final resOtherUser = await ChurchQrManager.obtenerQrDetallado(
          context: capturedCtx,
          churchId: 42,
        );
        expect(resOtherUser.isSuccess, isTrue);
        expect(qrCalls, equals(2));

        // 5c. Ante 403 membership_pending con mostrarModal, limpia caché, actualiza estado y muestra SnackBar localizado
        ChurchQrManager.clearCache();
        returnPending403 = true;
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 200,
            nombre: 'Ana Amparo',
            email: 'ana@amparo.org',
            iglesiaActual: 'Parroquia Nuestra Señora del Amparo',
            iglesiaId: 42,
            membershipStatus: 'approved',
            fechaRegistro: '2026-01-01',
            avatarIniciales: 'AA',
            esMiembroVerificado: true,
            role: UserRole.member,
          ),
        );

        await ChurchQrManager.mostrarModal(
          context: capturedCtx,
          churchName: 'Parroquia Nuestra Señora del Amparo',
          denomination: 'Católica',
          churchId: 42,
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChurchQrDialog), findsNothing);
        expect(userProvider.isMembershipPending, isTrue);
        expect(userProvider.isChurchApproved, isFalse);
        expect(
          find.text(
            'Tu membresía en esta congregación aún está pendiente de aprobación pastoral. El código QR oficial estará disponible una vez sea aprobada.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '6. PerfilScreen no muestra "Aprobada" ni "Iglesia aprobada" si membership_status es membership_pending aunque exista metadata member',
      (tester) async {
        final mockStorage = _MockTokenStorageService();
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'valid_test_token',
          storageService: mockStorage,
        );
        final userProvider = UserProvider(api: api, storageService: mockStorage);
        final iglesiaProvider = IglesiaProvider();
        final ajustesProvider = AjustesProvider();
        final adminProvider = AdminProvider(api: api);

        final pendingUserFromOdoo = UserModel.fromOdooJson({
          'id': 310,
          'name': 'Pedro Amparo',
          'email': 'pedro@amparo.org',
          'role': 'user',
          'membership_status': 'membership_pending',
          'member': {'id': 55, 'status': 'pending'},
          'church': {
            'id': 42,
            'name': 'Parroquia Nuestra Señora del Amparo',
            'has_active_subscription': true,
          },
          'requested_church_id': 42,
        });

        userProvider.setCurrentUserForTesting(pendingUserFromOdoo);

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
              ChangeNotifierProvider<AdminProvider>.value(value: adminProvider),
            ],
            child: MaterialApp(
              navigatorKey: MyApp.navigatorKey,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('es'),
              home: const Scaffold(body: PerfilScreen()),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Parroquia Nuestra Señora del Amparo'),
          findsWidgets,
        );
        expect(find.text('Pendiente de aprobación'), findsOneWidget);
        expect(find.text('En revisión'), findsOneWidget);
        expect(find.text('Iglesia aprobada'), findsNothing);
        expect(find.text('Aprobada'), findsNothing);
        expect(find.text('Congregación activa'), findsNothing);
      },
    );
  });
}
