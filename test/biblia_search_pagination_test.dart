import 'dart:async';
import 'dart:convert';

import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/providers/biblia_provider.dart';
import 'package:atrio/servicios/bible_service.dart';
import 'package:atrio/widgets/biblia_search_results_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

List<Map<String, dynamic>> _generarVersos({
  required int startIndex,
  required int count,
  String texto = 'En el principio creó <mark>Dios</mark> los cielos y la tierra.',
}) {
  return List.generate(count, (i) {
    final globalIdx = startIndex + i;
    return {
      'pk': 100000 + globalIdx,
      'translation': 'RV1960',
      'book': (globalIdx % 66) + 1,
      'chapter': (globalIdx % 30) + 1,
      'verse': (globalIdx % 25) + 1,
      'text': '$texto (#${globalIdx + 1})',
    };
  });
}

void main() {
  group('BibleService — normalización y paginación estricta', () {
    test('normalizarConsulta corrige tildes y mayúsculas en español', () {
      expect(
        BibleService.normalizarConsulta('jesus', esEspanol: true),
        'jesús',
      );
      expect(
        BibleService.normalizarConsulta('  JESUS  ', esEspanol: true),
        'jesús',
      );
      expect(
        BibleService.normalizarConsulta('Jesús', esEspanol: true),
        'jesús',
      );
      expect(
        BibleService.normalizarConsulta('Espiritu   Santo', esEspanol: true),
        'espíritu santo',
      );
      expect(
        BibleService.normalizarConsulta('DIOS', esEspanol: true),
        'dios',
      );
    });

    test(
      'buscarPaginado envía limit=100, page calculado desde offset y corta en 1,000',
      () async {
        final List<Uri> capturedUris = [];
        final client = MockClient((request) async {
          capturedUris.add(request.url);
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          final limit = int.parse(request.url.queryParameters['limit'] ?? '100');
          return http.Response(
            jsonEncode({
              'total': 3820,
              'results': _generarVersos(
                startIndex: (page - 1) * limit,
                count: limit,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final service = BibleService(httpClient: client);

        final p1 = await service.buscarPaginado('RV1960', 'dios', offset: 0);
        expect(p1.results.length, 100);
        expect(p1.total, 3820);
        expect(p1.page, 1);
        expect(capturedUris.last.queryParameters['limit'], '100');
        expect(capturedUris.last.queryParameters['page'], '1');
        expect(capturedUris.last.queryParameters['match_case'], 'false');
        expect(capturedUris.last.queryParameters['match_whole'], 'true');
        expect(p1.results.first['text'], isNot(contains('<mark>')));

        final p10 = await service.buscarPaginado('RV1960', 'dios', offset: 900);
        expect(p10.results.length, 100);
        expect(p10.page, 10);
        expect(capturedUris.last.queryParameters['page'], '10');

        // Corte estricto: offset >= 1000 no dispara petición HTTP
        final callsBefore = capturedUris.length;
        final p11 = await service.buscarPaginado(
          'RV1960',
          'dios',
          offset: 1000,
        );
        expect(p11.results, isEmpty);
        expect(capturedUris.length, callsBefore);

        // Si offset = 950 y el servidor devuelve 100, recorta a 50
        final pPartial = await service.buscarPaginado(
          'RV1960',
          'dios',
          offset: 950,
        );
        expect(pPartial.results.length, 50);
      },
    );
  });

  group('BibliaProvider — lazy loading 100 en 100 y tope 1,000', () {
    test(
      'carga lotes de 100 hasta el tope inteligente de 1,000 y detiene peticiones',
      () async {
        int httpCalls = 0;
        final client = MockClient((request) async {
          httpCalls++;
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          return http.Response(
            jsonEncode({
              'total': 3820,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: 100,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );

        await provider.ejecutarBusqueda('Dios', idiomaCodigo: 'es');
        expect(provider.resultadosBusqueda.length, 100);
        expect(provider.totalResultadosRemotos, 3820);
        expect(provider.superaLimiteMaximo, isTrue);
        expect(provider.hasMoreResultados, isTrue);
        expect(provider.limiteMaximoAlcanzado, isFalse);
        expect(httpCalls, 1);

        // Cargar lotes 2..10
        for (int expectedCount = 200; expectedCount <= 1000; expectedCount += 100) {
          await provider.cargarMasResultados();
          expect(provider.resultadosBusqueda.length, expectedCount);
        }

        expect(httpCalls, 10);
        expect(provider.resultadosBusqueda.length, 1000);
        expect(provider.limiteMaximoAlcanzado, isTrue);
        expect(provider.hasMoreResultados, isFalse);

        // Intentos posteriores deben ser completamente ignorados
        await provider.cargarMasResultados();
        await provider.cargarMasResultados();
        expect(httpCalls, 10);
      },
    );

    test(
      'evita peticiones duplicadas cuando cargarMasResultados se invoca en paralelo',
      () async {
        int page2Calls = 0;
        final completer = Completer<void>();

        final client = MockClient((request) async {
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          if (page == 2) {
            page2Calls++;
            await completer.future;
          }
          return http.Response(
            jsonEncode({
              'total': 500,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: 100,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );

        await provider.ejecutarBusqueda('amor', idiomaCodigo: 'es');
        expect(provider.resultadosBusqueda.length, 100);

        final f1 = provider.cargarMasResultados();
        final f2 = provider.cargarMasResultados();
        final f3 = provider.cargarMasResultados();

        expect(provider.isLoadingMore, isTrue);
        completer.complete();
        await Future.wait([f1, f2, f3]);

        expect(page2Calls, 1);
        expect(provider.resultadosBusqueda.length, 200);
        expect(provider.isLoadingMore, isFalse);
      },
    );

    test(
      'agota correctamente coincidencias reales menores a 1,000 sin mostrar tope',
      () async {
        final client = MockClient((request) async {
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          final count = page < 3 ? 100 : (page == 3 ? 50 : 0);
          return http.Response(
            jsonEncode({
              'total': 250,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: count,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );

        await provider.ejecutarBusqueda('esperanza', idiomaCodigo: 'es');
        expect(provider.resultadosBusqueda.length, 100);
        expect(provider.superaLimiteMaximo, isFalse);
        expect(provider.hasMoreResultados, isTrue);

        await provider.cargarMasResultados();
        expect(provider.resultadosBusqueda.length, 200);
        expect(provider.hasMoreResultados, isTrue);

        await provider.cargarMasResultados();
        expect(provider.resultadosBusqueda.length, 250);
        expect(provider.hasMoreResultados, isFalse);
        expect(provider.limiteMaximoAlcanzado, isFalse);
      },
    );

    test(
      'normaliza "jesus" a "jesús" en español y reinicia estado al cambiar término',
      () async {
        final List<String> searchedQueries = [];
        final client = MockClient((request) async {
          final q = request.url.queryParameters['search'] ?? '';
          searchedQueries.add(q);
          return http.Response(
            jsonEncode({
              'total': 15,
              'results': _generarVersos(startIndex: 0, count: 15),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );

        await provider.ejecutarBusqueda('jesus', idiomaCodigo: 'es');
        expect(searchedQueries.first, 'jesús');
        expect(provider.resultadosBusqueda.length, 15);
        expect(provider.offsetActual, 15);

        // Al cambiar de término, reinicia offset y reemplaza lista
        await provider.ejecutarBusqueda('amor', idiomaCodigo: 'es');
        expect(searchedQueries.last, 'amor');
        expect(provider.resultadosBusqueda.length, 15);
        expect(provider.ultimaConsulta, 'amor');
      },
    );

    test(
      'conserva resultados ya cargados si falla un lote incremental y permite reintentar',
      () async {
        bool failPage2 = true;
        final client = MockClient((request) async {
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          if (page == 2 && failPage2) {
            return http.Response('Server error', 500);
          }
          return http.Response(
            jsonEncode({
              'total': 300,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: 100,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );

        await provider.ejecutarBusqueda('amor', idiomaCodigo: 'es');
        expect(provider.resultadosBusqueda.length, 100);

        await provider.cargarMasResultados();
        expect(provider.resultadosBusqueda.length, 100);
        expect(provider.loadMoreErrorMessage, isNotNull);
        expect(provider.hasMoreResultados, isTrue);

        // Reintento exitoso
        failPage2 = false;
        await provider.cargarMasResultados();
        expect(provider.resultadosBusqueda.length, 200);
        expect(provider.loadMoreErrorMessage, isNull);
      },
    );
  });

  group('BibliaSearchResultsView — UI, scroll infinito y aviso de límite 1,000', () {
    Widget buildTestHost({
      required BibliaProvider provider,
      required ScrollController scrollController,
      Locale locale = const Locale('es'),
    }) {
      return ChangeNotifierProvider<BibliaProvider>.value(
        value: provider,
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BibliaSearchResultsView(
              scrollController: scrollController,
              idiomaCodigo: locale.languageCode,
              onRetryInitialSearch: () {},
              onRetryLoadMore: () => provider.cargarMasResultados(),
              onClearSearch: () => provider.limpiarBusqueda(),
              onVerseTap: (_, _, _, _) async {},
            ),
          ),
        ),
      );
    }

    testWidgets(
      'muestra encabezado "100 de 1,000+" y dispara carga del lote 2 al hacer scroll hacia abajo',
      (tester) async {
        final client = MockClient((request) async {
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          return http.Response(
            jsonEncode({
              'total': 3820,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: 100,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );
        await provider.ejecutarBusqueda('Dios', idiomaCodigo: 'es');

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        scrollController.addListener(() {
          if (!scrollController.hasClients) return;
          final pos = scrollController.position;
          if (pos.maxScrollExtent > 0 &&
              pos.pixels >= pos.maxScrollExtent - 250) {
            provider.cargarMasResultados();
          }
        });

        await tester.pumpWidget(
          buildTestHost(
            provider: provider,
            scrollController: scrollController,
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Showing 100 of 1,000+ results'), findsOneWidget);

        // Deslizar al final de la lista para disparar el lote 2 (200)
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
        await tester.pumpAndSettle();

        expect(provider.resultadosBusqueda.length, 200);
        expect(find.text('Showing 200 of 1,000+ results'), findsOneWidget);
      },
    );

    testWidgets(
      'muestra el pie informativo amigable al alcanzar el límite de 1,000 resultados',
      (tester) async {
        final client = MockClient((request) async {
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          return http.Response(
            jsonEncode({
              'total': 3820,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: 100,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );

        await provider.ejecutarBusqueda('Dios', idiomaCodigo: 'es');
        for (int i = 0; i < 9; i++) {
          await provider.cargarMasResultados();
        }
        expect(provider.resultadosBusqueda.length, 1000);
        expect(provider.limiteMaximoAlcanzado, isTrue);

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          buildTestHost(
            provider: provider,
            scrollController: scrollController,
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Showing 1,000 of 1,000+ results'), findsOneWidget);

        // Avanzar hasta el final real del ListView.builder perezoso (1,000 ítems)
        for (int step = 0; step < 30; step++) {
          if (find
              .byKey(const ValueKey<String>('bible_search_footer'))
              .evaluate()
              .isNotEmpty) {
            break;
          }
          scrollController.jumpTo(scrollController.position.maxScrollExtent);
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('bible_search_footer')),
          findsOneWidget,
        );
        expect(
          find.textContaining('The limit of 1,000 results has been reached'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'muestra indicador discreto de carga inferior mientras llega el siguiente lote',
      (tester) async {
        final page2Completer = Completer<void>();
        final client = MockClient((request) async {
          final page = int.parse(request.url.queryParameters['page'] ?? '1');
          if (page == 2) {
            await page2Completer.future;
          }
          return http.Response(
            jsonEncode({
              'total': 500,
              'results': _generarVersos(
                startIndex: (page - 1) * 100,
                count: 100,
              ),
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final provider = BibliaProvider(
          bibleService: BibleService(httpClient: client),
          autoInit: false,
        );
        await provider.ejecutarBusqueda('amor', idiomaCodigo: 'es');

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          buildTestHost(
            provider: provider,
            scrollController: scrollController,
            locale: const Locale('es'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mostrando 100 de 500 resultados'), findsOneWidget);

        // Iniciar carga del lote 2 sin completarla todavía
        final loadMoreFuture = provider.cargarMasResultados();
        await tester.pump();

        // Avanzar al final para observar el footer de carga
        for (int step = 0; step < 15; step++) {
          if (find
              .byKey(const ValueKey<String>('bible_search_footer'))
              .evaluate()
              .isNotEmpty) {
            break;
          }
          scrollController.jumpTo(scrollController.position.maxScrollExtent);
          await tester.pump();
        }

        expect(find.text('Cargando más resultados...'), findsOneWidget);

        page2Completer.complete();
        await loadMoreFuture;
        await tester.pumpAndSettle();

        expect(provider.resultadosBusqueda.length, 200);
        expect(find.text('Mostrando 200 de 500 resultados'), findsOneWidget);
      },
    );
  });
}
