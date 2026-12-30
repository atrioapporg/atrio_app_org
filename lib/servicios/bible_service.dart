import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Resultado paginado de una búsqueda bíblica en la capa de datos.
class BibleSearchPage {
  final List<Map<String, dynamic>> results;
  final int total;
  final int page;
  final int limit;
  final String effectiveQuery;
  final bool matchWhole;

  const BibleSearchPage({
    required this.results,
    required this.total,
    required this.page,
    required this.limit,
    required this.effectiveQuery,
    required this.matchWhole,
  });

  const BibleSearchPage.empty({
    this.page = 1,
    this.limit = BibleService.defaultPageSize,
    this.effectiveQuery = '',
    this.matchWhole = true,
  }) : results = const [],
       total = 0;
}

class BibleService {
  static const String _baseUrl = 'https://bolls.life';

  /// Tamaño estricto de lote para paginación incremental (lazy loading).
  static const int defaultPageSize = 100;

  /// Tope máximo inteligente de resultados por búsqueda.
  static const int maxTotalResults = 1000;

  final http.Client _httpClient;

  BibleService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  Future<Map<String, dynamic>> versiculoDelDia(String version) async {
    final response = await _httpClient.get(
      Uri.parse('$_baseUrl/get-random-verse/$version/'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Error al obtener versículo del día');
    }
  }

  Future<List<Map<String, dynamic>>> obtenerCapitulo(
    String version,
    String libro,
    int capitulo,
  ) async {
    final response = await _httpClient.get(
      Uri.parse('$_baseUrl/get-text/$version/$libro/$capitulo/'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data);
    } else {
      throw Exception('Error al obtener capítulo');
    }
  }

  /// Elimina diacríticos (tildes y diéresis) para comparaciones insensibles.
  static String quitarTildes(String texto) {
    return texto
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('Á', 'A')
        .replaceAll('É', 'E')
        .replaceAll('Í', 'I')
        .replaceAll('Ó', 'O')
        .replaceAll('Ú', 'U')
        .replaceAll('Ü', 'U')
        .replaceAll('Ñ', 'N');
  }

  /// Mapa de términos bíblicos frecuentes sin tilde -> forma canónica acentuada
  /// en español para compensar la sensibilidad a diacríticos del motor Bolls.life.
  static const Map<String, String> _mapaTildesBiblicoEs = {
    'jesus': 'jesús',
    'jehova': 'jehová',
    'senor': 'señor',
    'senores': 'señores',
    'senora': 'señora',
    'espiritu': 'espíritu',
    'espiritus': 'espíritus',
    'corazon': 'corazón',
    'oracion': 'oración',
    'perdon': 'perdón',
    'salvacion': 'salvación',
    'bendicion': 'bendición',
    'sabiduria': 'sabiduría',
    'resurreccion': 'resurrección',
    'adoracion': 'adoración',
    'creacion': 'creación',
    'angel': 'ángel',
    'angeles': 'ángeles',
    'apostol': 'apóstol',
    'apostoles': 'apóstoles',
    'discipulo': 'discípulo',
    'discipulos': 'discípulos',
    'alegria': 'alegría',
    'satanas': 'satanás',
    'moises': 'moisés',
    'salomon': 'salomón',
    'jerusalen': 'jerusalén',
    'maria': 'maría',
    'jose': 'josé',
    'mesias': 'mesías',
    'belen': 'belén',
    'isaias': 'isaías',
    'jeremias': 'jeremías',
    'elias': 'elías',
    'simon': 'simón',
    'sion': 'sión',
    'faraon': 'faraón',
    'profecia': 'profecía',
    'profecias': 'profecías',
    'jubilo': 'júbilo',
    'animo': 'ánimo',
    'lampara': 'lámpara',
    'arbol': 'árbol',
    'arboles': 'árboles',
    'carcel': 'cárcel',
    'lagrima': 'lágrima',
    'lagrimas': 'lágrimas',
    'cantico': 'cántico',
    'canticos': 'cánticos',
    'proposito': 'propósito',
    'dia': 'día',
    'dias': 'días',
    'compasion': 'compasión',
    'tribulacion': 'tribulación',
    'tentacion': 'tentación',
    'redencion': 'redención',
    'comunion': 'comunión',
    'consagracion': 'consagración',
    'revelacion': 'revelación',
    'vision': 'visión',
    'pasion': 'pasión',
    'nacion': 'nación',
    'generacion': 'generación',
    'maldicion': 'maldición',
    'santificacion': 'santificación',
    'justificacion': 'justificación',
    'expiacion': 'expiación',
    'intercesion': 'intercesión',
    'meditacion': 'meditación',
    'consolacion': 'consolación',
    'proteccion': 'protección',
    'provision': 'provisión',
    'afliccion': 'aflicción',
    'destruccion': 'destrucción',
    'persecucion': 'persecución',
    'conversion': 'conversión',
    'confesion': 'confesión',
    'transgresion': 'transgresión',
    'rebelion': 'rebelión',
    'opresion': 'opresión',
    'prision': 'prisión',
    'peticion': 'petición',
    'union': 'unión',
    'reunion': 'reunión',
    'sabado': 'sábado',
    'ejercito': 'ejército',
    'ejercitos': 'ejércitos',
    'idolo': 'ídolo',
    'idolos': 'ídolos',
    'principe': 'príncipe',
    'principes': 'príncipes',
    'projimo': 'prójimo',
    'huerfano': 'huérfano',
    'huerfanos': 'huérfanos',
    'parabola': 'parábola',
    'parabolas': 'parábolas',
    'senal': 'señal',
    'senales': 'señales',
    'nino': 'niño',
    'ninos': 'niños',
    'ano': 'año',
    'anos': 'años',
    'sueno': 'sueño',
    'suenos': 'sueños',
    'montana': 'montaña',
    'montanas': 'montañas',
    'engano': 'engaño',
    'rebano': 'rebaño',
    'rebanos': 'rebaños',
    'ensenanza': 'enseñanza',
    'ensenar': 'enseñar',
    'leon': 'león',
    'aguila': 'águila',
    'aguilas': 'águilas',
    'dragon': 'dragón',
    'rio': 'río',
    'rios': 'ríos',
    'rocio': 'rocío',
    'caliz': 'cáliz',
    'suplica': 'súplica',
    'suplicas': 'súplicas',
    'uncion': 'unción',
    'congregacion': 'congregación',
    'paraiso': 'paraíso',
    'golgota': 'gólgota',
    'getsemani': 'getsemaní',
    'sinai': 'sinaí',
    'jordan': 'jordán',
    'canaan': 'canaán',
    'pentecostes': 'pentecostés',
    'tabernaculo': 'tabernáculo',
    'genesis': 'génesis',
    'exodo': 'éxodo',
    'levitico': 'levítico',
    'numeros': 'números',
    'eclesiastes': 'eclesiastés',
    'sofonias': 'sofonías',
    'zacarias': 'zacarías',
    'malaquias': 'malaquías',
    'galatas': 'gálatas',
    'filemon': 'filemón',
    'amos': 'amós',
    'abdias': 'abdías',
    'jonas': 'jonás',
    'nahum': 'nahúm',
    'nehemias': 'nehemías',
    'cronicas': 'crónicas',
    'tambien': 'también',
    'despues': 'después',
    'aqui': 'aquí',
    'alli': 'allí',
    'asi': 'así',
  };

  /// Normaliza espacios y restaura tildes canónicas en términos bíblicos en español
  /// para que búsquedas como "jesus", "Jesús" o "ESPIRITU SANTO" sean equivalentes.
  static String normalizarConsulta(String query, {required bool esEspanol}) {
    final compact = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (compact.isEmpty || !esEspanol) return compact;

    return compact.replaceAllMapped(RegExp(r'[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+'), (m) {
      final token = m.group(0)!;
      final lower = token.toLowerCase();
      final sinTildes = quitarTildes(lower);
      // Solo sustituye si el usuario escribió la palabra sin tilde explícita
      if (lower == sinTildes) {
        return _mapaTildesBiblicoEs[sinTildes] ?? lower;
      }
      return lower;
    });
  }

  /// Limpia etiquetas HTML, números de concordancia de Strong (<S>...</S>)
  /// y notas al pie (<sup>...</sup>) para visualización clara y profesional.
  static String limpiarTextoVerso(String? texto) {
    if (texto == null || texto.isEmpty) return '';
    return texto
        .replaceAll(RegExp(r'<S>[^<]*</S>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<sup[^>]*>.*?</sup>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ')
        .split('\n')
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // Diccionario bíblico de alta frecuencia Español -> Inglés
  static const Map<String, String> _diccionarioBiblicoEsEn = {
    'necio': 'fool',
    'necios': 'fools',
    'necedad': 'folly',
    'sabio': 'wise',
    'sabios': 'wise',
    'sabiduría': 'wisdom',
    'sabiduria': 'wisdom',
    'amor': 'love',
    'amar': 'love',
    'fe': 'faith',
    'esperanza': 'hope',
    'gracia': 'grace',
    'paz': 'peace',
    'verdad': 'truth',
    'camino': 'way',
    'vida': 'life',
    'muerte': 'death',
    'luz': 'light',
    'tinieblas': 'darkness',
    'oscuridad': 'darkness',
    'salvación': 'salvation',
    'salvacion': 'salvation',
    'salvo': 'saved',
    'pecado': 'sin',
    'pecados': 'sins',
    'pecador': 'sinner',
    'pecadores': 'sinners',
    'perdón': 'forgiveness',
    'perdon': 'forgiveness',
    'perdonar': 'forgive',
    'oración': 'prayer',
    'oracion': 'prayer',
    'orar': 'pray',
    'alabanza': 'praise',
    'alabar': 'praise',
    'adoración': 'worship',
    'adoracion': 'worship',
    'espíritu': 'spirit',
    'espiritu': 'spirit',
    'espíritu santo': 'holy spirit',
    'cielo': 'heaven',
    'cielos': 'heavens',
    'tierra': 'earth',
    'bendición': 'blessing',
    'bendicion': 'blessing',
    'bendecir': 'bless',
    'misericordia': 'mercy',
    'misericordias': 'mercies',
    'justicia': 'righteousness',
    'justo': 'righteous',
    'justos': 'righteous',
    'temor': 'fear',
    'miedo': 'fear',
    'palabra': 'word',
    'evangelio': 'gospel',
    'cruz': 'cross',
    'resurrección': 'resurrection',
    'resurreccion': 'resurrection',
    'rey': 'king',
    'reino': 'kingdom',
    'señor': 'lord',
    'senor': 'lord',
    'dios': 'god',
    'padre': 'father',
    'hijo': 'son',
    'creación': 'creation',
    'creacion': 'creation',
    'ángel': 'angel',
    'angel': 'angel',
    'ángeles': 'angels',
    'angeles': 'angels',
    'discípulo': 'disciple',
    'discipulo': 'disciple',
    'discípulos': 'disciples',
    'discipulos': 'disciples',
    'apóstol': 'apostle',
    'apostol': 'apostle',
    'profeta': 'prophet',
    'profetas': 'prophets',
    'mandamiento': 'commandment',
    'mandamientos': 'commandments',
    'ley': 'law',
    'pacto': 'covenant',
    'sangre': 'blood',
    'corazón': 'heart',
    'corazon': 'heart',
    'alma': 'soul',
    'fuerza': 'strength',
    'poder': 'power',
    'gloria': 'glory',
    'santo': 'holy',
    'santidad': 'holiness',
    'santos': 'saints',
    'gozo': 'joy',
    'alegría': 'joy',
    'alegria': 'joy',
    'paciencia': 'patience',
    'bondad': 'goodness',
    'benignidad': 'kindness',
    'mansedumbre': 'meekness',
    'templanza': 'temperance',
    'obediencia': 'obedience',
    'humildad': 'humility',
    'orgullo': 'pride',
    'pastor': 'shepherd',
    'oveja': 'sheep',
    'ovejas': 'sheep',
    'iglesia': 'church',
    'templo': 'temple',
    'sacerdote': 'priest',
    'sacrificio': 'sacrifice',
    'pan': 'bread',
    'vino': 'wine',
    'agua': 'water',
    'fuego': 'fire',
    'monte': 'mountain',
    'desierto': 'wilderness',
    'mar': 'sea',
    'enemigo': 'enemy',
    'enemigos': 'enemies',
    'diablo': 'devil',
    'satanás': 'satan',
    'satanas': 'satan',
    'victoria': 'victory',
    'jesus': 'jesus',
    'jesús': 'jesus',
    'jesucristo': 'jesus christ',
    'cristo': 'christ',
  };

  // Diccionario bíblico inverso Inglés -> Español
  static final Map<String, String> _diccionarioBiblicoEnEs = {
    for (final entry in _diccionarioBiblicoEsEn.entries)
      entry.value.toLowerCase(): entry.key,
    // Prioridad para términos bíblicos canónicos
    'jesus': 'jesús',
    'jesus christ': 'jesucristo',
    'christ': 'cristo',
    'god': 'dios',
    'lord': 'señor',
    'fool': 'necio',
    'fools': 'necios',
    'folly': 'necedad',
    'wise': 'sabio',
    'wisdom': 'sabiduría',
    'love': 'amor',
    'faith': 'fe',
    'hope': 'esperanza',
    'grace': 'gracia',
    'peace': 'paz',
    'salvation': 'salvación',
    'sin': 'pecado',
    'sins': 'pecados',
    'forgiveness': 'perdón',
    'prayer': 'oración',
    'spirit': 'espíritu',
    'holy spirit': 'espíritu santo',
    'righteousness': 'justicia',
    'righteous': 'justo',
  };

  /// Traduce la consulta de búsqueda entre español e inglés si el idioma objetivo lo amerita.
  static Future<String> traducirConsulta({
    required String query,
    required String idiomaDestino, // 'es' o 'en'
    http.Client? httpClient,
  }) async {
    final clean = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) return clean;

    final lower = clean.toLowerCase();
    final sinTildes = quitarTildes(lower);

    // 1. Coincidencia inmediata en diccionario local integrado (0ms de latencia, 100% offline)
    if (idiomaDestino == 'en') {
      if (_diccionarioBiblicoEnEs.containsKey(lower)) {
        return lower;
      }
      if (_diccionarioBiblicoEsEn.containsKey(lower)) {
        return _diccionarioBiblicoEsEn[lower]!;
      }
      if (_diccionarioBiblicoEsEn.containsKey(sinTildes)) {
        return _diccionarioBiblicoEsEn[sinTildes]!;
      }
    } else {
      if (_diccionarioBiblicoEsEn.containsKey(lower) ||
          _diccionarioBiblicoEsEn.containsKey(sinTildes) ||
          _mapaTildesBiblicoEs.containsKey(sinTildes)) {
        return normalizarConsulta(clean, esEspanol: true);
      }
      if (_diccionarioBiblicoEnEs.containsKey(lower)) {
        return _diccionarioBiblicoEnEs[lower]!;
      }
    }

    // 2. Fallback de traducción online (MyMemory API gratuita sin API key)
    try {
      final pair = (idiomaDestino == 'en') ? 'es|en' : 'en|es';
      final uri = Uri.parse(
        'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(clean)}&langpair=$pair',
      );
      final client = httpClient;
      final response = await (client != null
              ? client.get(uri, headers: {'Accept': 'application/json'})
              : http.get(uri, headers: {'Accept': 'application/json'}))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final translated = data['responseData']?['translatedText'] as String?;
        if (translated != null &&
            translated.trim().isNotEmpty &&
            !translated.toLowerCase().contains('my memory') &&
            !translated.toLowerCase().contains('quota exceeded')) {
          final cleanTranslated = translated
              .trim()
              .replaceAll(RegExp(r'[\.!]+$'), '')
              .trim();
          if (cleanTranslated.isNotEmpty) {
            return idiomaDestino == 'es'
                ? normalizarConsulta(cleanTranslated, esEspanol: true)
                : cleanTranslated;
          }
        }
      }
    } catch (_) {
      // Ignorar fallo de red y conservar el término original
    }

    return idiomaDestino == 'es'
        ? normalizarConsulta(clean, esEspanol: true)
        : clean;
  }

  /// Ejecuta una búsqueda paginada en la API v2 de Bolls.life respetando:
  /// - Tamaño estricto de lote (`limit`, por defecto 100)
  /// - Desplazamiento controlado (`offset`, convertido a `page` 1-indexado)
  /// - Tope máximo inteligente de 1,000 resultados (`maxTotalResults`)
  Future<BibleSearchPage> buscarPaginado(
    String version,
    String query, {
    int limit = defaultPageSize,
    int offset = 0,
    bool matchWhole = true,
    int? bookId,
  }) async {
    final cleanQuery = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanQuery.isEmpty) {
      return const BibleSearchPage.empty();
    }

    final int safeOffset = offset < 0 ? 0 : offset;
    final int remaining = maxTotalResults - safeOffset;
    if (remaining <= 0) {
      return BibleSearchPage.empty(
        page: (maxTotalResults ~/ defaultPageSize) + 1,
        limit: limit.clamp(1, defaultPageSize),
        effectiveQuery: cleanQuery,
        matchWhole: matchWhole,
      );
    }

    final int safeLimit = limit.clamp(1, defaultPageSize);
    final int page = (safeOffset ~/ safeLimit) + 1;

    final queryParams = <String, String>{
      'search': cleanQuery,
      'match_case': 'false',
      'match_whole': matchWhole ? 'true' : 'false',
      'limit': safeLimit.toString(),
      'page': page.toString(),
      if (bookId != null) 'book': bookId.toString(),
    };

    final uri = Uri.https('bolls.life', '/v2/find/$version', queryParams);

    try {
      final response = await _httpClient
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List rawList = const [];
        int totalRemoto = 0;

        if (data is Map<String, dynamic>) {
          rawList = data['results'] as List? ?? const [];
          totalRemoto = (data['total'] as num?)?.toInt() ?? rawList.length;
        } else if (data is List) {
          rawList = data;
          totalRemoto = rawList.length;
        }

        // Corte estricto para nunca exceder el presupuesto restante hasta 1,000
        final Iterable<dynamic> boundedList = rawList.length > remaining
            ? rawList.take(remaining)
            : rawList;

        final List<Map<String, dynamic>> cleaned = boundedList.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          if (map.containsKey('text')) {
            map['text'] = limpiarTextoVerso(map['text'] as String?);
          }
          return map;
        }).toList(growable: false);

        return BibleSearchPage(
          results: cleaned,
          total: totalRemoto,
          page: page,
          limit: safeLimit,
          effectiveQuery: cleanQuery,
          matchWhole: matchWhole,
        );
      } else {
        throw Exception(
          'Error en respuesta del servidor: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint(
        '[BIBLE_SERVICE] Error al buscar "$cleanQuery" (page=$page, limit=$safeLimit): $e',
      );
      rethrow;
    }
  }

  /// Compatibilidad retroactiva: retorna una página de resultados (lote de 100).
  Future<List<Map<String, dynamic>>> buscar(
    String version,
    String query, {
    int pagina = 1,
    int limit = defaultPageSize,
  }) async {
    final safePage = pagina < 1 ? 1 : pagina;
    final safeLimit = limit.clamp(1, defaultPageSize);
    final pageResult = await buscarPaginado(
      version,
      query,
      limit: safeLimit,
      offset: (safePage - 1) * safeLimit,
    );
    return pageResult.results;
  }

  /// Versión de instancia que reutiliza el [_httpClient] inyectado (útil para tests).
  Future<String> resolverConsulta({
    required String query,
    required String idiomaDestino,
  }) {
    return traducirConsulta(
      query: query,
      idiomaDestino: idiomaDestino,
      httpClient: _httpClient,
    );
  }

  /// Obtiene la información y resumen descriptivo del libro bíblico dinámicamente
  Future<Map<String, String>> obtenerInfoLibro(String nombreLibro) async {
    final String query = Uri.encodeComponent('$nombreLibro (Biblia)');
    final Uri uri = Uri.parse(
      'https://es.wikipedia.org/api/rest_v1/page/summary/$query',
    );

    try {
      final response = await _httpClient.get(
        uri,
        headers: {'Accept': 'application/json'},
      ); //[cite: 9]

      if (response.statusCode == 200) {
        final data =
            jsonDecode(response.body) as Map<String, dynamic>; //[cite: 4, 9]
        return {
          'titulo': data['title'] ?? nombreLibro,
          'descripcion':
              data['extract'] ??
              'No hay descripción disponible para este libro.',
        };
      } else {
        // Respaldo sin desambiguación si falla la primera
        final fallbackUri = Uri.parse(
          'https://es.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(nombreLibro)}',
        );
        final fallbackResp = await _httpClient.get(
          fallbackUri,
          headers: {'Accept': 'application/json'},
        ); //[cite: 9]
        if (fallbackResp.statusCode == 200) {
          final data = jsonDecode(
            fallbackResp.body,
          ) as Map<String, dynamic>; //[cite: 4, 9]
          return {
            'titulo': data['title'] ?? nombreLibro,
            'descripcion':
                data['extract'] ??
                'No hay descripción disponible para este libro.',
          };
        }
      }
    } catch (e) {
      debugPrint('Error obteniendo info de libro: $e');
    }

    return {
      'titulo': nombreLibro,
      'descripcion':
          'No se pudo cargar la información del libro en este momento.',
    };
  }
}
