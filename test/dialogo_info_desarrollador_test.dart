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
import 'package:atrio/widgets/dialogo_info_desarrollador.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _MockTokenStorageService extends TokenStorageService {
  @override
  Future<String?> getAccessToken() async => 'fake_valid_token';

  @override
  Future<void> saveAccessToken(
    String accessToken, {
    DateTime? expiresAt,
  }) async {}

  @override
  Future<void> clearTokens() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Información del desarrollador', () {
    testWidgets(
      'PerfilScreen muestra Acerca de, abre DialogoInfoDesarrollador y cierra limpio',
      (WidgetTester tester) async {
        final mockStorage = _MockTokenStorageService();
        final api = AtrioApi(
          baseUrl: 'https://test.atrioapp.org',
          token: 'valid_bearer_token',
          storageService: mockStorage,
        );
        final userProvider = UserProvider(
          api: api,
          storageService: mockStorage,
        );
        userProvider.setCurrentUserForTesting(
          UserModel(
            id: 201,
            nombre: 'Ana Pérez',
            email: 'ana@correo.com',
            iglesiaActual: 'Iglesia Central',
            fechaRegistro: '2026-01-01',
            avatarIniciales: 'AP',
            esMiembroVerificado: true,
            role: UserRole.user,
            iglesiaId: 10,
            membershipStatus: 'approved',
          ),
          rawMeData: {
            'role': 'user',
            'church_id': 10,
            'membership_status': 'approved',
          },
        );

        final iglesiaProvider = IglesiaProvider();
        final ajustesProvider = AjustesProvider();
        final adminProvider = AdminProvider(api: api);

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

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final Finder botonInfo = find.text('Información del desarrollador');
        await tester.scrollUntilVisible(
          botonInfo,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Acerca de'), findsOneWidget);
        expect(botonInfo, findsOneWidget);

        await tester.tap(botonInfo);
        await tester.pumpAndSettle();

        expect(find.byType(DialogoInfoDesarrollador), findsOneWidget);
        expect(find.text('LL'), findsOneWidget);
        expect(find.text('Lenin Linares Guerrero'), findsOneWidget);
        expect(find.text('Desarrollador'), findsOneWidget);
        expect(find.text('leningrado777@gmail.com'), findsOneWidget);
        expect(find.text('+1 (809) 958-7028'), findsOneWidget);
        expect(find.text('www.lenin77.xyz'), findsOneWidget);
        expect(find.text('github.com/lenin77xyz'), findsOneWidget);

        await tester.tap(find.text('Cerrar'));
        await tester.pumpAndSettle();
        expect(find.byType(DialogoInfoDesarrollador), findsNothing);
      },
    );

    testWidgets(
      'DialogoInfoDesarrollador invoca urlLauncher para los 4 enlaces y muestra error si falla',
      (WidgetTester tester) async {
        final List<Uri> urisLanzadas = <Uri>[];
        bool resultadoLauncher = true;

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('es'),
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => ElevatedButton(
                  onPressed: () => DialogoInfoDesarrollador.mostrar(
                    context,
                    urlLauncher: (Uri uri) async {
                      urisLanzadas.add(uri);
                      return resultadoLauncher;
                    },
                  ),
                  child: const Text('Abrir info'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Abrir info'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('leningrado777@gmail.com'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('+1 (809) 958-7028'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('www.lenin77.xyz'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('github.com/lenin77xyz'));
        await tester.pumpAndSettle();

        expect(urisLanzadas, <Uri>[
          Uri(scheme: 'mailto', path: 'leningrado777@gmail.com'),
          Uri.parse('https://wa.me/18099587028'),
          Uri.parse('https://www.lenin77.xyz'),
          Uri.parse('https://github.com/lenin77xyz'),
        ]);

        resultadoLauncher = false;
        await tester.tap(find.text('www.lenin77.xyz'));
        await tester.pumpAndSettle();

        expect(
          find.text('No se pudo abrir el enlace https://www.lenin77.xyz'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DialogoInfoDesarrollador renderiza en inglés y copia al portapapeles',
      (WidgetTester tester) async {
        String? textoCopiado;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall methodCall) async {
            if (methodCall.method == 'Clipboard.setData') {
              final args = methodCall.arguments as Map<dynamic, dynamic>;
              textoCopiado = args['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => ElevatedButton(
                  onPressed: () => DialogoInfoDesarrollador.mostrar(context),
                  child: const Text('Open info'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open info'));
        await tester.pumpAndSettle();

        expect(find.text('Developer'), findsOneWidget);
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Website'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.copy_rounded).first);
        await tester.pumpAndSettle();

        expect(textoCopiado, 'leningrado777@gmail.com');
        expect(find.text('Copied to clipboard'), findsOneWidget);
      },
    );
  });
}
