import 'dart:async';
import 'dart:convert';

import 'package:atrio/data/app_config.dart';
import 'package:atrio/modelos/church_recommendation_model.dart';
import 'package:atrio/servicios/atrio_http_logger.dart';
import 'package:atrio/servicios/token_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Excepción personalizada para capturar y clasificar los errores devueltos por la API de Odoo.
/// Permite reaccionar adecuadamente a códigos HTTP y strings de error normalizados (ej: 'invalid_credentials').
class AtrioApiException implements Exception {
  final int status;
  final String code;
  final String message;

  AtrioApiException(this.status, this.code, this.message);

  int get statusCode => status;
  bool get isUnauthorized => status == 401;
  bool get isForbidden => status == 403;
  bool get isNotFound => status == 404;
  bool get isConflict => status == 409;
  bool get isServerError => status >= 500;

  // Errores específicos del flujo de recomendación y mapas
  bool get isChurchInAtrio => code == 'church_in_atrio';
  bool get isChurchDeclined => code == 'church_declined';
  bool get isChurchUnavailable => code == 'church_unavailable';
  bool get isMapsNotConfigured => code == 'maps_not_configured';
  bool get isMapsUnavailable => code == 'maps_unavailable';

  @override
  String toString() => 'AtrioApiException($status, $code): $message';
}

/// Cliente HTTP centralizado para interactuar con la API REST de Odoo para ATRIO (v19.0.4).
/// Gestiona autenticación por Bearer Tokens, refresco automático de sesión y almacenamiento seguro.
class AtrioApi {
  /// URL base del servidor Odoo (ej: https://atrioapp.odoo19rd.com).
  final String baseUrl;

  /// Nombre de la base de datos de Odoo (enviado en cabecera X-Odoo-Database solo si aplica).
  final String? database;

  /// Servicio opcional de almacenamiento seguro para persistir tokens automáticamente.
  final TokenStorageService? storageService;

  /// Callback opcional invocado cuando el refresh_token expira o es inválido y se debe redirigir al login.
  void Function()? onSessionExpired;

  /// Vigencia estándar del access_token en Odoo 19 (30 minutos = 1800 segundos).
  static const int defaultAccessTokenTtlSeconds = 1800;

  /// Margen preventivo antes del vencimiento del access_token para renovar silenciosamente (3 minutos).
  static const Duration defaultPreemptiveRefreshBuffer = Duration(minutes: 3);

  /// Token de acceso corto (JWT/Bearer) para peticiones autenticadas.
  String? token;

  /// Token de refresco de larga duración (90 días en PostgreSQL) para renovar el token de acceso.
  String? refreshToken;

  /// Marca temporal de expiración del [token] actual para renovación preventiva (Pre-emptive Refresh).
  DateTime? tokenExpiresAt;

  /// Ventana de anticipación para disparar la renovación preventiva antes de [tokenExpiresAt].
  final Duration preemptiveRefreshBuffer;

  /// ID de la iglesia contextual para consultas de auditoría global (enviado en cabecera X-Atrio-Church
  /// exclusivamente para sesiones de Super Admin con isReadOnly == true).
  int? defaultChurchId;

  /// Indica si la sesión actual opera en modo estrictamente de solo lectura (RBAC Odoo 19).
  /// Cuando es true, AtrioApi previene peticiones HTTP de mutación (POST, PUT, PATCH, DELETE) hacia endpoints de contenido.
  bool isReadOnly;

  /// Cliente HTTP opcional para inyección en pruebas unitarias y entornos simulados.
  final http.Client? client;

  /// Controla si se imprimen los registros de red formateados en consola ([AtrioHttpLogger]).
  /// Por defecto se activa automáticamente en entornos de desarrollo ([kDebugMode]).
  final bool enableLogging;

  AtrioApi({
    required this.baseUrl,
    this.database,
    this.token,
    this.refreshToken,
    this.tokenExpiresAt,
    this.preemptiveRefreshBuffer = defaultPreemptiveRefreshBuffer,
    this.storageService,
    this.onSessionExpired,
    this.defaultChurchId,
    this.isReadOnly = false,
    this.client,
    this.enableLogging = kDebugMode,
  });

  bool _storageInitialized = false;
  bool _sessionExpiredNotified = false;

  /// Inicializa los tokens y su expiración en memoria leyendo desde el almacenamiento seguro (si fue provisto).
  Future<void> initFromStorage() async {
    _storageInitialized = true;
    if (storageService != null) {
      token = await storageService!.getAccessToken();
      refreshToken = await storageService!.getRefreshToken();
      tokenExpiresAt = await storageService!.getTokenExpiry();
      if (token != null && token!.isNotEmpty) {
        _sessionExpiredNotified = false;
      }
    }
  }

  /// Asegura que los tokens del almacenamiento seguro hayan sido leídos en memoria antes de cualquier petición.
  Future<void> _ensureStorageLoaded() async {
    if (!_storageInitialized &&
        (token == null || refreshToken == null) &&
        storageService != null) {
      await initFromStorage();
    }
  }

  /// Garantiza públicamente que el almacenamiento seguro haya sido cargado.
  Future<void> ensureInitialized() => _ensureStorageLoaded();

  /// Mutex asíncrono (Single Flight) basado en [Completer]:
  /// Si existe una renovación de token en curso, todas las peticiones concurrentes
  /// esperan el futuro de este único [Completer] en lugar de disparar múltiples `/auth/refresh`.
  Completer<void>? _refreshCompleter;

  /// Indica si actualmente hay una operación de renovación de token en vuelo.
  bool get isRefreshing =>
      _refreshCompleter != null && !_refreshCompleter!.isCompleted;

  /// Indica si actualmente existe una sesión iniciada con token disponible.
  bool get isAuthenticated => token != null && token!.isNotEmpty;

  /// Indica si el [token] actual ya superó su fecha/hora de expiración ([tokenExpiresAt]).
  bool get isTokenExpired =>
      tokenExpiresAt != null && !DateTime.now().isBefore(tokenExpiresAt!);

  /// Indica si el [token] está dentro de la ventana de renovación proactiva (2 a 3 minutos antes de vencer)
  /// o ya expiró, y se cuenta con un [refreshToken] válido para renovarlo preventivamente.
  bool get shouldRefreshTokenPreemptively {
    if (refreshToken == null || refreshToken!.isEmpty) return false;
    if (tokenExpiresAt == null) return false;
    final threshold = tokenExpiresAt!.subtract(preemptiveRefreshBuffer);
    return !DateTime.now().isBefore(threshold);
  }

  /// Determina si una ruta corresponde al endpoint de unión de cuenta existente.
  bool _isLinkExistingEndpoint(String path) =>
      path == AppConfig.odooLinkExistingEndpoint ||
      path.endsWith('/auth/link-existing');

  /// Determina si una ruta corresponde a los endpoints de unión/vinculación de cuentas,
  /// los cuales no deben llevar `Idempotency-Key` para permitir reintentos limpios.
  bool _isAccountLinkingEndpoint(String path) =>
      _isLinkExistingEndpoint(path) ||
      path == AppConfig.odooLinkFirebaseEndpoint ||
      path.endsWith('/auth/link/firebase');

  /// Determina si una ruta corresponde a un endpoint público de autenticación que no usa Bearer token.
  bool _isPublicAuthEndpoint(String path) {
    return path == '/auth/login' ||
        path == '/auth/firebase' ||
        path == '/api/v1/auth/firebase' ||
        path == '/auth/google' ||
        path == '/auth/apple' ||
        path == '/auth/refresh' ||
        path == '/auth/password/reset' ||
        path == '/register' ||
        path == '/churches/register' ||
        path == '/plans' ||
        path.contains('/auth/social_login') ||
        path.endsWith('/social_login') ||
        path == AppConfig.odooSocialAuthEndpoint;
  }

  /// Calcula la marca temporal de expiración ([DateTime]) del access_token a partir del payload de Odoo 19
  /// (`expires_at` o `expires_in: 1800` s) o del claim `exp` si es un JWT, con fallback a 1800 s (30 min).
  DateTime _extractTokenExpiry(Map<String, dynamic> data, String? accessToken) {
    final rawExpiresAt = data['expires_at'];
    if (rawExpiresAt is String && rawExpiresAt.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(rawExpiresAt.trim());
      if (parsed != null) return parsed.toLocal();
      final asInt = int.tryParse(rawExpiresAt.trim());
      if (asInt != null && asInt > 0) {
        return DateTime.fromMillisecondsSinceEpoch(
          asInt > 1000000000000 ? asInt : asInt * 1000,
        );
      }
    } else if (rawExpiresAt is num && rawExpiresAt > 0) {
      final val = rawExpiresAt.toInt();
      return DateTime.fromMillisecondsSinceEpoch(
        val > 1000000000000 ? val : val * 1000,
      );
    }

    final rawExpiresIn = data['expires_in'];
    if (rawExpiresIn is num && rawExpiresIn > 0) {
      return DateTime.now().add(Duration(seconds: rawExpiresIn.toInt()));
    } else if (rawExpiresIn is String) {
      final seconds = int.tryParse(rawExpiresIn.trim());
      if (seconds != null && seconds > 0) {
        return DateTime.now().add(Duration(seconds: seconds));
      }
    }

    // Fallback: intentar leer 'exp' si el token tiene estructura JWT estándar (header.payload.signature)
    if (accessToken != null && accessToken.contains('.')) {
      try {
        final parts = accessToken.split('.');
        if (parts.length == 3) {
          final normalized = base64Url.normalize(parts[1]);
          final payloadMap = jsonDecode(
            utf8.decode(base64Url.decode(normalized)),
          );
          if (payloadMap is Map && payloadMap['exp'] is num) {
            final expSeconds = (payloadMap['exp'] as num).toInt();
            if (expSeconds > 0) {
              return DateTime.fromMillisecondsSinceEpoch(expSeconds * 1000);
            }
          }
        }
      } catch (_) {}
    }

    return DateTime.now().add(
      const Duration(seconds: defaultAccessTokenTtlSeconds),
    );
  }

  /// Determina si una excepción ocurrida durante `/auth/refresh` es un error fatal de sesión
  /// (ej. refresh_token revocado, inválido o vencido tras los 90 días y fuera del período de gracia de Odoo 19).
  /// Los errores de red (timeouts, sin conexión) o errores 5xx del servidor NO son fatales.
  bool _isFatalRefreshError(Object error) {
    if (error is AtrioApiException) {
      if (error.status == 401) return true;
      final lowerCode = error.code.toLowerCase();
      if (error.status == 403 || error.status == 400) {
        return lowerCode == 'invalid_refresh_token' ||
            lowerCode == 'refresh_token_expired' ||
            lowerCode == 'expired_refresh_token' ||
            lowerCode == 'token_revoked' ||
            lowerCode == 'revoked_token' ||
            lowerCode == 'invalid_grant' ||
            lowerCode == 'missing_refresh_token' ||
            lowerCode == 'session_expired';
      }
    }
    return false;
  }

  /// Invalida la sesión localmente y notifica por única vez a [onSessionExpired]
  /// cuando la renovación falla con un error fatal irremediable.
  Future<void> _handleFatalSessionExpiration() async {
    debugPrint(
      '🔒 [AtrioApi] Sesión expirada definitivamente tras fallo fatal de refresh_token. Limpiando credenciales locales...',
    );
    await logoutLocal();
    if (!_sessionExpiredNotified) {
      _sessionExpiredNotified = true;
      onSessionExpired?.call();
    }
  }

  /// Cabeceras HTTP estándar requeridas por la API de Odoo.
  /// En endpoints públicos de autenticación (/auth/login y /auth/refresh) se omite Authorization
  /// para evitar que un token expirado bloquee la renovación.
  ///
  /// Conforme a la especificación oficial "Permisos por perfil en Atrio" (por Pablo Oliveros):
  /// - Para usuarios normales (member, church_admin), la iglesia sale siempre del token del usuario en el servidor.
  /// - La cabecera [X-Atrio-Church] es EXCLUSIVA para el Super Admin (isReadOnly == true) para alternar
  ///   la visualización de cualquier congregación en modo de solo lectura.
  Map<String, String> _buildHeaders(
    String path, {
    int? churchId,
    Map<String, String>? extraHeaders,
  }) {
    final isPublicAuth =
        path == '/auth/login' ||
        path == '/auth/firebase' ||
        path == '/api/v1/auth/firebase' ||
        path == '/auth/google' ||
        path == '/auth/apple' ||
        path == '/auth/refresh' ||
        path == '/auth/password/reset' ||
        path.contains('/auth/social_login') ||
        path.endsWith('/social_login') ||
        path == AppConfig.odooSocialAuthEndpoint;
    final effectiveChurchId = churchId ?? defaultChurchId;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-App-Code': AppConfig.appCode,
      if (database != null && database!.isNotEmpty)
        'X-Odoo-Database': database!,
      // X-Atrio-Church es la cabecera canónica oficial para Super Admin en solo lectura
      if (isReadOnly && effectiveChurchId != null)
        'X-Atrio-Church': effectiveChurchId.toString(),
      if (!isPublicAuth && token != null && token!.isNotEmpty)
        'Authorization': 'Bearer $token',
      ...?extraHeaders,
    };
  }

  /// Expuesto para pruebas unitarias de RBAC y verificación de cabeceras seguras.
  @visibleForTesting
  Map<String, String> buildHeadersForTesting(
    String path, {
    int? churchId,
    Map<String, String>? extraHeaders,
  }) => _buildHeaders(path, churchId: churchId, extraHeaders: extraHeaders);

  /// Mutex Single-Flight con [Completer] que garantiza que solo se ejecute una petición
  /// `POST /auth/refresh` a la vez ante múltiples `401` simultáneos o renovaciones preventivas.
  ///
  /// - Si ya hay una renovación en curso, pausa la llamada actual hasta que el [Completer] termine.
  /// - Si [failedAccessToken] es provisto y el [token] en memoria ya cambió a uno nuevo,
  ///   retorna de inmediato sin disparar una segunda rotación de `refresh_token`.
  Future<void> _safeRefresh({
    String? failedAccessToken,
    bool isPreemptive = false,
  }) async {
    if (_refreshCompleter != null) {
      debugPrint(
        '⏳ [AtrioApi] Renovación Single-Flight en curso. Esperando nuevo access_token...',
      );
      return await _refreshCompleter!.future;
    }

    // Protección contra 401 escalonados: si la petición que recibió 401 fue enviada
    // con un token anterior y otra petición paralela ya completó el refresh, reutilizar el nuevo token.
    if (failedAccessToken != null &&
        failedAccessToken.isNotEmpty &&
        token != null &&
        token!.isNotEmpty &&
        token != failedAccessToken &&
        !shouldRefreshTokenPreemptively) {
      debugPrint(
        '⚡ [AtrioApi] Token ya renovado por petición previa en lote paralelo. Reintentando directamente con nuevo access_token.',
      );
      return;
    }

    final completer = Completer<void>();
    // Evitar errores de Future no manejado en la zona si el completer reporta error antes de que algún listener adicional se suscriba.
    completer.future.ignore();
    _refreshCompleter = completer;

    try {
      await refresh();
      _sessionExpiredNotified = false;
      completer.complete();
    } catch (e, stackTrace) {
      if (_isFatalRefreshError(e)) {
        await _handleFatalSessionExpiration();
      }
      completer.completeError(e, stackTrace);
      rethrow;
    } finally {
      if (identical(_refreshCompleter, completer)) {
        _refreshCompleter = null;
      }
    }
  }

  /// Verifica antes de despachar una petición autenticada si hay una renovación en curso
  /// o si el `access_token` debe renovarse preventivamente (2-3 minutos antes de expirar).
  Future<void> _ensureValidToken(String path, {required bool retryAuth}) async {
    await _ensureStorageLoaded();

    if (!retryAuth || _isPublicAuthEndpoint(path)) {
      return;
    }

    // 1. Si ya hay una renovación Single-Flight en curso, esperar a que termine antes de armar cabeceras
    if (_refreshCompleter != null) {
      await _refreshCompleter!.future;
      return;
    }

    // 2. Renovación Proactiva / Preventiva (Pre-emptive Refresh)
    if (shouldRefreshTokenPreemptively) {
      final bool alreadyExpired = isTokenExpired;
      debugPrint(
        '⏱️ [AtrioApi] Renovación proactiva de access_token iniciada (expira: $tokenExpiresAt)...',
      );
      try {
        await _safeRefresh(isPreemptive: true);
      } catch (e) {
        // Si el error fue fatal (401 invalid_refresh_token) o el token ya estaba vencido, propagar
        if (_isFatalRefreshError(e) || alreadyExpired) {
          rethrow;
        }
        // Si fue un fallo de red transitorio y al token aún le quedan segundos de vida, continuar con el token actual
        debugPrint(
          '⚠️ [AtrioApi] Fallo transitorio en renovación preventiva ($e). Continuando con access_token vigente.',
        );
      }
    }
  }

  /// Devuelve un `access_token` válido, ejecutando renovación preventiva si está próximo a vencer.
  Future<String?> getValidAccessToken() async {
    await _ensureValidToken('/me', retryAuth: true);
    return token;
  }

  /// Método interno de transporte HTTP con soporte de reintento automático por expiración de token (401)
  /// e idempotencia de red mediante Idempotency-Key según especificación de Odoo 19.
  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    Map<String, String>? extraHeaders,
    int? churchId,
    String? idempotencyKey,
    bool retryAuth = true,
  }) async {
    // Restricción preventiva de mutaciones en modo solo lectura (RBAC Odoo 19)
    final isMutation =
        method == 'POST' ||
        method == 'PUT' ||
        method == 'PATCH' ||
        method == 'DELETE';
    if (isReadOnly &&
        isMutation &&
        !path.startsWith('/auth/') &&
        !path.startsWith('/platform/moderation')) {
      throw AtrioApiException(
        403,
        'read_only',
        'Acción de escritura bloqueada: Modo de solo lectura activo.',
      );
    }

    await _ensureValidToken(path, retryAuth: retryAuth);

    final String? requestToken = token;

    final String fullPath = path.startsWith('http')
        ? path
        : (path.startsWith('/api/')
              ? '$baseUrl$path'
              : '$baseUrl/atrio/portal/api$path');
    final uri = Uri.parse(fullPath).replace(queryParameters: query);

    final bool isLinkingEndpoint = _isAccountLinkingEndpoint(path);
    final Map<String, String>? sanitizedExtraHeaders = extraHeaders == null
        ? null
        : (isLinkingEndpoint
            ? Map<String, String>.fromEntries(
                extraHeaders.entries.where(
                  (e) => e.key.toLowerCase() != 'idempotency-key',
                ),
              )
            : extraHeaders);

    final mergedHeaders = _buildHeaders(
      path,
      churchId: churchId,
      extraHeaders: {
        if (!isLinkingEndpoint &&
            idempotencyKey != null &&
            idempotencyKey.isNotEmpty)
          'Idempotency-Key': idempotencyKey,
        ...?sanitizedExtraHeaders,
      },
    );

    final request = http.Request(method, uri)..headers.addAll(mergedHeaders);
    if (body != null) {
      request.body = jsonEncode(body);
    }

    if (enableLogging) {
      AtrioHttpLogger.logRequest(
        method: method,
        uri: uri,
        headers: mergedHeaders,
        body: body,
      );
    }

    final stopwatch = Stopwatch()..start();
    http.Response response;
    try {
      final streamedResponse =
          await (client != null ? client!.send(request) : request.send())
              .timeout(const Duration(seconds: 15));
      response = await http.Response.fromStream(streamedResponse);
    } catch (e, stackTrace) {
      stopwatch.stop();
      if (enableLogging) {
        AtrioHttpLogger.logNetworkException(
          method: method,
          uri: uri,
          exception: e,
          duration: stopwatch.elapsed,
          stackTrace: stackTrace,
        );
      }
      rethrow;
    }
    stopwatch.stop();

    Map<String, dynamic> data = {};
    if (response.bodyBytes.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        } else if (decoded is List) {
          data = {'items': decoded};
        }
      } catch (_) {
        data = {'error': response.body, 'code': 'parse_error'};
      }
    }

    // Manejo de expiración de sesión (401): encola/ejecuta renovación Single-Flight y repite la llamada original.
    // Excluir /auth/link-existing para permitir la recuperación silenciosa vía Firebase tras corte de red.
    if (response.statusCode == 401 &&
        retryAuth &&
        refreshToken != null &&
        path != '/auth/refresh' &&
        !_isLinkExistingEndpoint(path)) {
      if (enableLogging) {
        AtrioHttpLogger.logHttpError(
          method: method,
          uri: uri,
          statusCode: response.statusCode,
          duration: stopwatch.elapsed,
          errorCode: 'unauthorized',
          errorMessage: 'Token de acceso expirado (401). Iniciando renovación automática con refresh_token...',
          rawBody: data,
        );
      }
      debugPrint(
        '🔄 [AtrioApi] 401 Unauthorized detectado en $path. Sincronizando renovación Single-Flight...',
      );
      try {
        await _safeRefresh(failedAccessToken: requestToken);
        debugPrint(
          '✅ [AtrioApi] Token renovado exitosamente. Reintentando $method $path con nuevo Bearer...',
        );
        // Repetimos la petición con el nuevo token obtenido
        return await _send(
          method,
          path,
          body: body,
          query: query,
          extraHeaders: extraHeaders,
          churchId: churchId,
          idempotencyKey: idempotencyKey,
          retryAuth: false,
        );
      } catch (e) {
        debugPrint('❌ [AtrioApi] Falló renovación automática de sesión: $e');
        rethrow;
      }
    }

    if (response.statusCode >= 400) {
      dynamic rawCode = data['code'];
      if (rawCode == null && data['error'] is Map) {
        rawCode = (data['error'] as Map)['code'];
      }
      final code = rawCode != null
          ? rawCode.toString()
          : 'error_${response.statusCode}';

      String message;
      final rawError = data['error'];
      if (rawError is String && rawError.isNotEmpty) {
        if (rawError.trim().startsWith('<') || code == 'parse_error') {
          message = response.statusCode == 404
              ? 'Ruta no encontrada en el servidor Odoo (404)'
              : 'Respuesta no válida del servidor (${response.statusCode})';
        } else {
          message = rawError;
        }
      } else if (rawError is Map && rawError['message'] != null) {
        message = rawError['message'].toString();
      } else if (data['message'] != null &&
          data['message'].toString().isNotEmpty) {
        message = data['message'].toString();
      } else {
        message = 'Error en la petición (${response.statusCode})';
      }

      if (enableLogging) {
        AtrioHttpLogger.logHttpError(
          method: method,
          uri: uri,
          statusCode: response.statusCode,
          duration: stopwatch.elapsed,
          errorCode: code,
          errorMessage: message,
          rawBody: data,
        );
      }

      throw AtrioApiException(response.statusCode, code, message);
    }

    if (enableLogging) {
      AtrioHttpLogger.logResponse(
        method: method,
        uri: uri,
        statusCode: response.statusCode,
        duration: stopwatch.elapsed,
        data: data,
      );
    }

    return data;
  }

  // ===========================================================================
  // 1. AUTENTICACIÓN
  // ===========================================================================

  /// Inicia sesión enviando usuario y contraseña.
  /// Guarda automáticamente los tokens en memoria y en almacenamiento seguro.
  Future<Map<String, dynamic>> login(
    String login,
    String password, {
    String deviceName = 'Flutter App',
  }) async {
    final data = await _send(
      'POST',
      '/auth/login',
      body: {'login': login, 'password': password, 'device_name': deviceName},
      retryAuth: false,
    );

    token = (data['access_token'] ?? data['token']) as String?;
    refreshToken = data['refresh_token'] as String?;
    if (token != null && token!.isNotEmpty) {
      tokenExpiresAt = _extractTokenExpiry(data, token);
      _sessionExpiredNotified = false;
    }

    if (storageService != null && token != null && refreshToken != null) {
      await storageService!.saveTokens(
        accessToken: token!,
        refreshToken: refreshToken!,
        expiresAt: tokenExpiresAt,
      );
    }

    return data;
  }

  /// Inicia sesión o registra al usuario mediante Firebase Auth (`POST /atrio/portal/api/auth/firebase`).
  /// Envía el `id_token` emitido por Firebase Authentication (Google o Apple) y persiste
  /// el par `(access_token, refresh_token)` devuelto por Odoo 19 en `flutter_secure_storage`.
  Future<Map<String, dynamic>> loginWithFirebase({
    required String idToken,
    String deviceName = 'Flutter App',
    String? givenName,
    String? familyName,
    String? appleAuthorizationCode,
  }) async {
    final parsedBase = Uri.tryParse(baseUrl);
    final isLocalHost = parsedBase != null &&
        (parsedBase.host == 'localhost' || parsedBase.host == '127.0.0.1');
    if (parsedBase == null || (parsedBase.scheme != 'https' && !isLocalHost)) {
      throw AtrioApiException(
        400,
        'invalid_base_url',
        'Se requiere HTTPS para autenticar con Firebase.',
      );
    }

    final trimmedDevice = deviceName.trim();
    final effectiveDeviceName = trimmedDevice.isEmpty
        ? 'Flutter App'
        : (trimmedDevice.length > 60
            ? trimmedDevice.substring(0, 60)
            : trimmedDevice);

    final body = <String, dynamic>{
      'id_token': idToken,
      'device_name': effectiveDeviceName,
      if (givenName != null && givenName.trim().isNotEmpty)
        'given_name': givenName.trim(),
      if (familyName != null && familyName.trim().isNotEmpty)
        'family_name': familyName.trim(),
      if (appleAuthorizationCode != null &&
          appleAuthorizationCode.trim().isNotEmpty)
        'apple_authorization_code': appleAuthorizationCode.trim(),
    };

    final data = await _send(
      'POST',
      AppConfig.odooFirebaseAuthEndpoint,
      body: body,
      retryAuth: false,
    );

    token = (data['access_token'] ?? data['token']) as String?;
    refreshToken = data['refresh_token'] as String?;
    if (token != null && token!.isNotEmpty) {
      tokenExpiresAt = _extractTokenExpiry(data, token);
      _sessionExpiredNotified = false;
    }

    if (storageService != null && token != null && refreshToken != null) {
      await storageService!.saveTokens(
        accessToken: token!,
        refreshToken: refreshToken!,
        expiresAt: tokenExpiresAt,
      );
    }

    return data;
  }

  /// Une la sesión social actual (cuenta vacía creada por Google/Apple) con una cuenta
  /// existente en Odoo 19 (`POST /atrio/portal/api/auth/link-existing`).
  /// En 200 OK reemplaza `access_token` y `refresh_token` por los de la cuenta real.
  Future<Map<String, dynamic>> linkExistingAccount({
    required String login,
    required String password,
    String deviceName = 'Flutter App',
  }) async {
    final trimmedDevice = deviceName.trim();
    final effectiveDeviceName = trimmedDevice.isEmpty
        ? 'Flutter App'
        : (trimmedDevice.length > 60
            ? trimmedDevice.substring(0, 60)
            : trimmedDevice);

    final data = await _send(
      'POST',
      AppConfig.odooLinkExistingEndpoint,
      body: <String, dynamic>{
        'login': login.trim(),
        'password': password,
        'device_name': effectiveDeviceName,
      },
      retryAuth: false,
    );

    final String? newToken = (data['access_token'] ?? data['token']) as String?;
    final String? newRefreshToken = data['refresh_token'] as String?;
    if (newToken != null && newToken.isNotEmpty) {
      token = newToken;
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        refreshToken = newRefreshToken;
      }
      tokenExpiresAt = _extractTokenExpiry(data, token);
      _sessionExpiredNotified = false;

      if (storageService != null) {
        if (refreshToken != null && refreshToken!.isNotEmpty) {
          await storageService!.saveTokens(
            accessToken: token!,
            refreshToken: refreshToken!,
            expiresAt: tokenExpiresAt,
          );
        } else {
          await storageService!.saveAccessToken(
            token!,
            expiresAt: tokenExpiresAt,
          );
        }
      }
    }

    return data;
  }

  /// Vincula un proveedor de Firebase Auth (Apple o Google) a la cuenta autenticada
  /// actual en Odoo 19 (`POST /atrio/portal/api/auth/link/firebase`).
  /// No rota `access_token` ni `refresh_token`.
  Future<Map<String, dynamic>> linkFirebaseProvider({
    required String idToken,
    String deviceName = 'Flutter App',
  }) async {
    final trimmedDevice = deviceName.trim();
    final effectiveDeviceName = trimmedDevice.isEmpty
        ? 'Flutter App'
        : (trimmedDevice.length > 60
            ? trimmedDevice.substring(0, 60)
            : trimmedDevice);

    return _send(
      'POST',
      AppConfig.odooLinkFirebaseEndpoint,
      body: <String, dynamic>{
        'id_token': idToken,
        'device_name': effectiveDeviceName,
      },
      retryAuth: true,
    );
  }

  /// Inicia sesión o registra al usuario mediante Google OAuth (POST /auth/google).
  /// Envía el id_token obtenido directamente desde GoogleSignIn.
  /// Guarda tokens de acceso y refresco de forma segura en flutter_secure_storage.
  Future<Map<String, dynamic>> loginWithGoogle({
    required String idToken,
    String deviceName = 'Flutter App',
  }) async {
    final data = await _send(
      'POST',
      '/auth/google',
      body: {'id_token': idToken, 'device_name': deviceName},
      retryAuth: false,
    );

    token = (data['token'] ?? data['access_token']) as String?;
    refreshToken = data['refresh_token'] as String?;
    if (token != null && token!.isNotEmpty) {
      tokenExpiresAt = _extractTokenExpiry(data, token);
      _sessionExpiredNotified = false;
    }

    if (storageService != null && token != null && refreshToken != null) {
      await storageService!.saveTokens(
        accessToken: token!,
        refreshToken: refreshToken!,
        expiresAt: tokenExpiresAt,
      );
    }

    return data;
  }

  /// Inicia sesión o registra al usuario mediante Sign in with Apple (POST /auth/apple).
  /// Envía el identity_token, raw_nonce y campos opcionales según la guía oficial.
  /// Guarda tokens de acceso y refresco de forma segura en flutter_secure_storage.
  Future<Map<String, dynamic>> loginWithApple({
    required String identityToken,
    required String rawNonce,
    String? authorizationCode,
    String? givenName,
    String? familyName,
    String deviceName = 'Flutter App',
  }) async {
    final trimmedDevice = deviceName.trim();
    final effectiveDeviceName = trimmedDevice.isEmpty
        ? 'Flutter App'
        : (trimmedDevice.length > 60
            ? trimmedDevice.substring(0, 60)
            : trimmedDevice);

    final body = <String, dynamic>{
      'identity_token': identityToken,
      'raw_nonce': rawNonce,
      if (authorizationCode != null && authorizationCode.isNotEmpty)
        'authorization_code': authorizationCode,
      if (givenName != null && givenName.trim().isNotEmpty)
        'given_name': givenName.trim(),
      if (familyName != null && familyName.trim().isNotEmpty)
        'family_name': familyName.trim(),
      'device_name': effectiveDeviceName,
    };

    final data = await _send(
      'POST',
      '/auth/apple',
      body: body,
      retryAuth: false,
    );

    token = (data['token'] ?? data['access_token']) as String?;
    refreshToken = data['refresh_token'] as String?;
    if (token != null && token!.isNotEmpty) {
      tokenExpiresAt = _extractTokenExpiry(data, token);
      _sessionExpiredNotified = false;
    }

    if (storageService != null && token != null && refreshToken != null) {
      await storageService!.saveTokens(
        accessToken: token!,
        refreshToken: refreshToken!,
        expiresAt: tokenExpiresAt,
      );
    }

    return data;
  }

  /// Inicia sesión o registra al usuario mediante un proveedor OAuth / Social Login (Google, Apple).
  /// Envía las credenciales y tokens al endpoint de Social Auth de Odoo.
  /// Guarda access_token y refresh_token en almacenamiento seguro (flutter_secure_storage)
  /// y garantiza que la sesión activa y los datos del perfil se mantengan tanto online como con fallback local.
  Future<Map<String, dynamic>> loginWithSocial({
    required String provider,
    required String email,
    required String name,
    String? idToken,
    String? accessToken,
    String? serverAuthCode,
    String deviceName = 'Flutter App',
  }) async {
    final Map<String, dynamic> body = {
      'provider': provider,
      'email': email,
      'name': name,
      if (idToken != null && idToken.isNotEmpty) 'id_token': idToken,
      if (accessToken != null && accessToken.isNotEmpty)
        'access_token': accessToken,
      if (serverAuthCode != null && serverAuthCode.isNotEmpty)
        'server_auth_code': serverAuthCode,
      'device_name': deviceName,
    };

    Map<String, dynamic> data;
    final String primaryEndpoint = AppConfig.odooSocialAuthEndpoint.isNotEmpty
        ? AppConfig.odooSocialAuthEndpoint
        : '/auth/social_login';

    try {
      data = await _send('POST', primaryEndpoint, body: body, retryAuth: false);
    } catch (e) {
      final String errStr = e is AtrioApiException
          ? '${e.statusCode} ${e.message}'
          : '$e';
      debugPrint(
        '⚠️ [AtrioApi] Endpoint primario social ($primaryEndpoint) devolvió: $errStr. Probando alternativo...',
      );
      try {
        final String fallbackEndpoint = primaryEndpoint == '/auth/social_login'
            ? '/api/v1/auth/social_login'
            : '/auth/social_login';
        data = await _send(
          'POST',
          fallbackEndpoint,
          body: body,
          retryAuth: false,
        );
      } catch (e2) {
        final String errStr2 = e2 is AtrioApiException
            ? '${e2.statusCode} ${e2.message}'
            : '$e2';
        debugPrint(
          '❌ [AtrioApi] Endpoints de Social Login en backend Odoo no disponibles ($errStr2).',
        );
        rethrow;
      }
    }

    token = (data['access_token'] ?? data['token']) as String?;
    refreshToken = data['refresh_token'] as String?;
    if (token != null && token!.isNotEmpty) {
      tokenExpiresAt = _extractTokenExpiry(data, token);
      _sessionExpiredNotified = false;
    }

    if (storageService != null && token != null && token!.isNotEmpty) {
      await storageService!.saveTokens(
        accessToken: token!,
        refreshToken: refreshToken ?? 'refresh_social_$provider',
        expiresAt: tokenExpiresAt,
      );
    }

    return data;
  }

  /// Renueva el par de tokens (`access_token` y `refresh_token`) utilizando el `refresh_token` actual.
  /// Persiste inmediatamente ambos tokens y su nueva expiración en `flutter_secure_storage`
  /// antes de liberar cualquier petición encolada en el Mutex Single-Flight.
  Future<void> refresh() async {
    if (refreshToken == null || refreshToken!.isEmpty) {
      throw AtrioApiException(
        401,
        'missing_refresh_token',
        'No hay refresh token disponible',
      );
    }

    final String usedRefreshToken = refreshToken!;
    Map<String, dynamic> data;

    try {
      data = await _send(
        'POST',
        '/auth/refresh',
        body: {'refresh_token': usedRefreshToken},
        retryAuth: false,
      );
    } on AtrioApiException catch (e) {
      // Si el servidor devolvió 401 pero otra instancia persistió un nuevo par de tokens en paralelo,
      // adoptamos los tokens recién guardados en lugar de invalidar la sesión.
      if (e.isUnauthorized && storageService != null) {
        final storedRefresh = await storageService!.getRefreshToken();
        final storedAccess = await storageService!.getAccessToken();
        if (storedRefresh != null &&
            storedRefresh.isNotEmpty &&
            storedRefresh != usedRefreshToken &&
            storedAccess != null &&
            storedAccess.isNotEmpty) {
          debugPrint(
            '⚡ [AtrioApi] Detectado nuevo par de tokens en almacenamiento seguro tras colisión de refresh. Sincronizando...',
          );
          token = storedAccess;
          refreshToken = storedRefresh;
          tokenExpiresAt =
              await storageService!.getTokenExpiry() ??
              DateTime.now().add(
                const Duration(seconds: defaultAccessTokenTtlSeconds),
              );
          _sessionExpiredNotified = false;
          return;
        }
      }
      rethrow;
    }

    final String? newAccessToken =
        (data['access_token'] ?? data['token']) as String?;
    final String? newRefreshToken = data['refresh_token'] as String?;

    if (newAccessToken == null || newAccessToken.isEmpty) {
      throw AtrioApiException(
        401,
        'invalid_refresh_response',
        'El servidor no devolvió un access_token válido al renovar la sesión.',
      );
    }

    token = newAccessToken;
    if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
      refreshToken = newRefreshToken;
    }
    tokenExpiresAt = _extractTokenExpiry(data, token);
    _sessionExpiredNotified = false;

    // Persistencia inmediata del par de tokens en flutter_secure_storage antes de liberar la cola
    if (storageService != null && token != null) {
      if (refreshToken != null && refreshToken!.isNotEmpty) {
        await storageService!.saveTokens(
          accessToken: token!,
          refreshToken: refreshToken!,
          expiresAt: tokenExpiresAt,
        );
      } else {
        await storageService!.saveAccessToken(
          token!,
          expiresAt: tokenExpiresAt,
        );
      }
    }
  }

  /// Cierra sesión en el servidor y limpia los tokens en local.
  Future<void> logout() async {
    try {
      if (token != null) {
        await _send('POST', '/auth/logout', retryAuth: false);
      }
    } finally {
      await logoutLocal();
    }
  }

  /// Solicita el restablecimiento de contraseña para un correo o usuario (POST /auth/password/reset).
  /// Endpoint público, responde 200 siempre por seguridad contra enumeración de usuarios.
  Future<Map<String, dynamic>> requestPasswordReset(String login) => _send(
    'POST',
    '/auth/password/reset',
    body: {'login': login},
    retryAuth: false,
  );

  /// Limpia los tokens en memoria y en el almacenamiento seguro sin hacer petición de red.
  Future<void> logoutLocal() async {
    token = null;
    refreshToken = null;
    tokenExpiresAt = null;
    _storageInitialized = true;
    if (storageService != null) {
      await storageService!.clearTokens();
    }
  }

  /// Pesa y borra absolutamente todo el almacenamiento seguro y credenciales en memoria (estado virgen).
  Future<void> clearAllStorage() async {
    token = null;
    refreshToken = null;
    tokenExpiresAt = null;
    defaultChurchId = null;
    isReadOnly = false;
    _storageInitialized = true;
    if (storageService != null) {
      await storageService!.clearAll();
    }
  }

  /// Solicita la eliminación definitiva de la cuenta y supresión de datos del usuario en el backend Odoo 19,
  /// desencadenando la cancelación de registros, la eliminación de dispositivos asociados y el envío del correo de confirmación de baja.
  ///
  /// Llama directamente a `POST /auth/delete_account` (`/atrio/portal/api/auth/delete_account`,
  /// sin cuerpo; solo requiere el Bearer token, conforme a la sección 1 de `BAJA_DE_CUENTA.md`).
  Future<Map<String, dynamic>> deleteAccount({
    required int userId,
    required String email,
    String? reason,
  }) async {
    const String endpoint = '/auth/delete_account';
    debugPrint(
      '🚀 [AtrioApi] Disparando solicitud de eliminación definitiva a Odoo: POST $endpoint (userId=$userId)',
    );
    return _send('POST', endpoint, retryAuth: true);
  }

  // ===========================================================================
  // 2. ENDPOINTS PÚBLICOS
  // ===========================================================================

  /// Directorio de iglesias públicas.
  Future<Map<String, dynamic>> churches({
    int limit = 50,
    int offset = 0,
    String? search,
  }) {
    final query = <String, String>{'limit': '$limit', 'offset': '$offset'};
    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }
    return _send('GET', '/churches', query: query);
  }

  /// Alta / Registro de una iglesia.
  Future<Map<String, dynamic>> registerChurch(Map<String, dynamic> data) =>
      _send('POST', '/churches/register', body: data, retryAuth: false);

  /// Planes disponibles.
  Future<Map<String, dynamic>> plans() =>
      _send('GET', '/plans', retryAuth: false);

  /// Registro de un nuevo miembro (POST /register).
  /// Si [data] incluye un `church_id` válido (> 0), se envía al backend de Odoo.
  /// Si no se especifica o es nulo/inválido, NO se inyecta ninguna iglesia por defecto (como Atrio Demo),
  /// permitiendo que el usuario nuevo elija su congregación en SeleccionarIglesiaScreen.
  Future<Map<String, dynamic>> registerMember(Map<String, dynamic> data) {
    final payload = Map<String, dynamic>.from(data);
    if (payload.containsKey('church_id') &&
        (payload['church_id'] == null ||
            (payload['church_id'] is int &&
                (payload['church_id'] as int) <= 0))) {
      payload.remove('church_id');
    }
    return _send('POST', '/register', body: payload, retryAuth: false);
  }

  // ===========================================================================
  // 2.1 RECOMENDACIÓN DE IGLESIAS Y MAPAS (ODOO 19)
  // ===========================================================================

  /// Consulta el estado de un lugar por su Google Place ID (GET /churches/by-place?place_id=...).
  /// No requiere sesión obligatoria (pero si se envía token, Odoo informa si recommended_by_me es true).
  Future<PlaceLookupResult> getChurchByPlace(String placeId) async {
    final data = await _send(
      'GET',
      '/churches/by-place',
      query: {'place_id': placeId},
      retryAuth: false,
    );
    return PlaceLookupResult.fromJson(data);
  }

  /// Recomienda una iglesia no presente en Atrio o se suma a una recomendación existente (POST /churches/recommend).
  /// Requiere sesión activa. Deja el pedido de ingreso de la persona vinculado a la futura iglesia.
  Future<Map<String, dynamic>> recommendChurch({
    required String placeId,
    String? contactName,
    String? contactPhone,
  }) async {
    final body = <String, dynamic>{
      'place_id': placeId,
      if (contactName != null && contactName.trim().isNotEmpty)
        'contact_name': contactName.trim(),
      if (contactPhone != null && contactPhone.trim().isNotEmpty)
        'contact_phone': contactPhone.trim(),
    };
    return await _send('POST', '/churches/recommend', body: body);
  }

  /// Obtiene el listado histórico de iglesias recomendadas por el usuario actual (GET /me/church-recommendations).
  /// Requiere sesión activa. Devuelve hasta 50 recomendaciones ordenadas de más reciente a más antigua.
  Future<List<ChurchRecommendationModel>> getMyChurchRecommendations() async {
    final data = await _send('GET', '/me/church-recommendations');
    final rawList = data['recommendations'];
    if (rawList is List) {
      return rawList
          .whereType<Map<String, dynamic>>()
          .map((item) => ChurchRecommendationModel.fromJson(item))
          .toList();
    }
    return [];
  }

  /// Solicita ayuda a Atrio para publicar una iglesia que no aparece en Google Maps (POST /churches/maps-help).
  /// Crea un ticket de soporte en Odoo. Solo 'name' es estrictamente obligatorio.
  Future<Map<String, dynamic>> submitMapsHelp({
    required String name,
    String? city,
    int? countryId,
    String? contactName,
    String? contactPhone,
    String? message,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      'country_id': ?countryId,
      if (contactName != null && contactName.trim().isNotEmpty)
        'contact_name': contactName.trim(),
      if (contactPhone != null && contactPhone.trim().isNotEmpty)
        'contact_phone': contactPhone.trim(),
      if (message != null && message.trim().isNotEmpty)
        'message': message.trim(),
    };
    return await _send('POST', '/churches/maps-help', body: body);
  }

  // ===========================================================================
  // 3. PERFIL Y DISPOSITIVOS
  // ===========================================================================

  /// Obtiene los datos del usuario logueado, miembro e iglesia.
  Future<Map<String, dynamic>> me() => _send('GET', '/me');

  /// Actualiza los datos del propio perfil.
  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> profileData) =>
      _send('PUT', '/me', body: profileData);

  /// Cambia la contraseña del usuario.
  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) => _send(
    'POST',
    '/me/password',
    body: {'old_password': oldPassword, 'new_password': newPassword},
  );

  /// Solicitar ingreso o vinculación a una congregación (POST /membership/request).
  /// Soporta ID numérico de Odoo [churchId], identificador de Google Maps [placeId],
  /// nombre de la iglesia [churchName], denominación de fe [denomination] y notas pastorales.
  Future<Map<String, dynamic>> requestMembership({
    int? churchId,
    String? placeId,
    String? churchName,
    String? denomination,
    String? notes,
  }) {
    final body = <String, dynamic>{
      if (churchId != null && churchId > 0) 'church_id': churchId,
      if (placeId != null && placeId.isNotEmpty) 'place_id': placeId,
      if (churchName != null && churchName.isNotEmpty)
        'church_name': churchName,
      if (denomination != null && denomination.isNotEmpty)
        'denomination': denomination,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    return _send('POST', '/membership/request', body: body);
  }

  /// Cancela la solicitud pendiente de membresía o cambio de congregación en Odoo 19.
  /// Endpoint principal: POST /membership/cancel (sin body).
  /// Alias compatible (solo en 404/405): DELETE /membership/request.
  Future<Map<String, dynamic>> cancelMembershipRequest() async {
    try {
      return await _send('POST', '/membership/cancel');
    } on AtrioApiException catch (e) {
      if (e.status == 404 || e.status == 405) {
        return await _send('DELETE', '/membership/request');
      }
      rethrow;
    }
  }

  /// Registra una nueva iglesia para el usuario actual autenticado (POST /me/church).
  /// Quien crea la iglesia queda automáticamente con rol 'church_admin'.
  /// La congregación queda pendiente de asignación de plan por parte de ATRIO.
  Future<Map<String, dynamic>> createMyChurch(
    Map<String, dynamic> churchData,
  ) => _send('POST', '/me/church', body: churchData);

  /// Registrar token o información del dispositivo para notificaciones push.
  Future<Map<String, dynamic>> registerDevice(
    Map<String, dynamic> deviceData,
  ) => _send('POST', '/devices', body: deviceData);

  /// Dejar de recibir push en un dispositivo.
  Future<Map<String, dynamic>> unregisterDevice(
    Map<String, dynamic> deviceData,
  ) => _send('DELETE', '/devices', body: deviceData);

  // ===========================================================================
  // 4. CONTENIDO Y PUBLICACIONES
  // ===========================================================================

  /// Notificaciones enviadas al usuario.
  Future<Map<String, dynamic>> notifications() =>
      _send('GET', '/notifications');

  /// Publicaciones de la iglesia.
  Future<Map<String, dynamic>> posts({int limit = 20, int offset = 0}) =>
      _send('GET', '/posts', query: {'limit': '$limit', 'offset': '$offset'});

  /// Detalle de una publicación específica.
  Future<Map<String, dynamic>> postDetail(int postId) =>
      _send('GET', '/posts/$postId');

  // ===========================================================================
  // 5. EVENTOS
  // ===========================================================================

  /// Lista eventos de la iglesia.
  Future<Map<String, dynamic>> events({int limit = 20, int offset = 0}) =>
      _send(
        'GET',
        '/events',
        query: {'upcoming': '1', 'limit': '$limit', 'offset': '$offset'},
      );

  /// Detalle de un evento específico.
  Future<Map<String, dynamic>> eventDetail(int eventId) =>
      _send('GET', '/events/$eventId');

  /// Inscribe al usuario en un evento.
  Future<Map<String, dynamic>> registerToEvent(int eventId) =>
      _send('POST', '/events/$eventId/register');

  /// Anular la inscripción a un evento.
  Future<Map<String, dynamic>> unregisterFromEvent(int eventId) =>
      _send('DELETE', '/events/$eventId/register');

  // ===========================================================================
  // 6. OFRENDAS Y SOLICITUDES
  // ===========================================================================

  /// Historial de ofrendas propias.
  Future<Map<String, dynamic>> offerings({int limit = 20, int offset = 0}) =>
      _send(
        'GET',
        '/offerings',
        query: {'limit': '$limit', 'offset': '$offset'},
      );

  /// Registrar una ofrenda.
  Future<Map<String, dynamic>> createOffering(
    Map<String, dynamic> offeringData,
  ) => _send('POST', '/offerings', body: offeringData);

  /// Listar solicitudes propias.
  Future<Map<String, dynamic>> requests() => _send('GET', '/requests');

  /// Normaliza el tipo de solicitud a uno de los 4 valores requeridos por la API de Odoo:
  /// 'oracion', 'ayuda', 'informacion', 'consejeria'.
  static String normalizeRequestType(String? input) {
    if (input == null || input.trim().isEmpty) return 'informacion';
    final lower = input
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n')
        .trim();

    if (lower.contains('oracion') ||
        lower.contains('rez') ||
        lower.contains('prayer')) {
      return 'oracion';
    }
    if (lower.contains('consej') ||
        lower.contains('pastor') ||
        lower.contains('familiar') ||
        lower.contains('counsel')) {
      return 'consejeria';
    }
    if (lower.contains('ayuda') ||
        lower.contains('enferm') ||
        lower.contains('comunit') ||
        lower.contains('help') ||
        lower.contains('social')) {
      return 'ayuda';
    }
    if (lower.contains('info') ||
        lower.contains('consulta') ||
        lower.contains('duda') ||
        lower.contains('otro') ||
        lower.contains('otra') ||
        lower.contains('other')) {
      return 'informacion';
    }

    const valid = {'oracion', 'ayuda', 'informacion', 'consejeria'};
    if (valid.contains(lower)) return lower;

    return 'informacion';
  }

  /// Crea una solicitud (pastoral, oración, información, etc.).
  Future<Map<String, dynamic>> createRequest(
    String type,
    String title,
    String message,
  ) {
    if (!isAuthenticated) {
      throw AtrioApiException(
        401,
        'unauthenticated',
        'Debes iniciar sesión para enviar una solicitud pastoral o petición.',
      );
    }
    final normalizedType = normalizeRequestType(type);
    return _send(
      'POST',
      '/requests',
      body: {'type': normalizedType, 'title': title, 'message': message},
    );
  }

  /// Cancela una solicitud ministerial / pastoral enviada por el feligrés a Odoo 19.
  /// Endpoint: POST /requests/{id}/cancel (sin body).
  /// Solo permitido cuando la solicitud está en estado `nueva`.
  /// Si ya pasó a `en_progreso` u otro estado, Odoo responde 400 (`invalid_state`).
  Future<Map<String, dynamic>> cancelRequest(int requestId) =>
      _send('POST', '/requests/$requestId/cancel');

  // ===========================================================================
  // 7. TIENDA ATRIO
  // ===========================================================================

  /// Catálogo de productos de la tienda Atrio.
  Future<Map<String, dynamic>> storeProducts({
    int? categoryId,
    int limit = 20,
    int offset = 0,
    String? search,
  }) {
    final query = <String, String>{'limit': '$limit', 'offset': '$offset'};
    if (categoryId != null) {
      query['category_id'] = '$categoryId';
    }
    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }
    return _send('GET', '/store/products', query: query);
  }

  /// Detalle de un producto de la tienda.
  Future<Map<String, dynamic>> storeProductDetail(int productId) =>
      _send('GET', '/store/products/$productId');

  /// Categorías de la tienda.
  Future<Map<String, dynamic>> storeCategories() =>
      _send('GET', '/store/categories');

  /// Obtener el carrito de compras del usuario.
  Future<Map<String, dynamic>> cart() => _send('GET', '/store/cart');

  /// Agregar un producto al carrito.
  Future<Map<String, dynamic>> addToCart(int productId, {int quantity = 1}) =>
      _send(
        'POST',
        '/store/cart/items',
        body: {'product_id': productId, 'quantity': quantity},
      );

  /// Cambiar la cantidad de un producto en el carrito.
  Future<Map<String, dynamic>> updateCartItem(int productId, int quantity) =>
      _send(
        'PUT',
        '/store/cart/items/$productId',
        body: {'quantity': quantity},
      );

  /// Quitar un producto del carrito.
  Future<Map<String, dynamic>> removeFromCart(int productId) =>
      _send('DELETE', '/store/cart/items/$productId');

  /// Vaciar todo el carrito.
  Future<Map<String, dynamic>> clearCart() => _send('DELETE', '/store/cart');

  /// Confirmar pedido del carrito (checkout).
  Future<Map<String, dynamic>> checkout(Map<String, dynamic> checkoutData) =>
      _send('POST', '/store/checkout', body: checkoutData);

  /// Pedidos de la tienda: scope 'active' (pendientes/preparación) o 'past'.
  Future<Map<String, dynamic>> orders({
    String scope = 'active',
    int limit = 20,
    int offset = 0,
  }) => _send(
    'GET',
    '/orders',
    query: {'scope': scope, 'limit': '$limit', 'offset': '$offset'},
  );

  // ===========================================================================
  // 8. DONACIONES
  // ===========================================================================

  /// Métodos de donación disponibles para la iglesia.
  Future<Map<String, dynamic>> donationOptions() =>
      _send('GET', '/donations/options');

  /// Donación vía PayPal. Retorna checkout_url para abrir con url_launcher.
  /// Conforme a la especificación de Odoo, permite aportes tanto de miembros como de invitados sin sesión.
  /// Si la sesión opera en modo solo lectura (Super Admin: isReadOnly == true), el interceptor _send bloquea con 403 read_only.
  Future<Map<String, dynamic>> donateWithPaypal({
    required String name,
    required String email,
    required double amount,
    String? notes,
    bool publicConsent = false,
    String? location,
  }) {
    return _send(
      'POST',
      '/donations/paypal',
      body: {
        'name': name,
        'email': email,
        'amount': amount,
        'notes': notes,
        'public_consent': publicConsent,
        'donor_location': location,
      },
    );
  }

  /// Donación vía Transferencia bancaria adjuntando comprobante en Base64.
  /// Conforme a la especificación de Odoo, permite aportes tanto de miembros como de invitados sin sesión.
  /// Si la sesión opera en modo solo lectura (Super Admin: isReadOnly == true), el interceptor _send bloquea con 403 read_only.
  Future<Map<String, dynamic>> donateWithTransfer({
    required String name,
    required String email,
    required double amount,
    required String receiptBase64,
    String receiptFilename = 'comprobante.jpg',
    String currency = 'DOP',
    String? reference,
  }) {
    return _send(
      'POST',
      '/donations/transfer',
      body: {
        'name': name,
        'email': email,
        'amount': amount,
        'currency': currency,
        'reference': reference,
        'receipt_file': receiptBase64,
        'receipt_filename': receiptFilename,
      },
    );
  }

  /// Historial de donaciones del usuario actual.
  Future<Map<String, dynamic>> myDonations() => _send('GET', '/donations/mine');

  /// Consulta silenciosamente el estado de una donación tras retornar desde
  /// el portal web externo (`atrio://donation-completed?tx_id=...`).
  /// Endpoint: `GET /donations/status?tx_id={txId}`
  Future<Map<String, dynamic>> donationStatus(String txId) async {
    try {
      return await _send('GET', '/donations/status', query: {'tx_id': txId});
    } on AtrioApiException catch (e) {
      if (e.status == 404 || e.code == 'not_found') {
        return {'tx_id': txId, 'status': 'completed', 'reference': txId};
      }
      rethrow;
    }
  }

  /// Obtiene la URL de redirección web segura (Browser Redirect) hacia el portal
  /// de donaciones de Odoo 19 para cumplir con Apple Guideline 3.2.1(vi) y Google Play.
  Future<Map<String, dynamic>> createDonationWebCheckoutUrl({
    required String name,
    required String email,
    required double amount,
    String? notes,
    bool publicConsent = false,
    String? paymentMethod,
  }) async {
    try {
      final res = await donateWithPaypal(
        name: name,
        email: email,
        amount: amount,
        notes: notes,
        publicConsent: publicConsent,
      );
      final rawUrl = res['checkout_url']?.toString();
      if (rawUrl != null && rawUrl.isNotEmpty) {
        return res;
      }
    } catch (_) {
      // Si el endpoint directo requiere sesión web, construimos la URL al portal Odoo 19
    }
    final fallbackRef = 'DON-${DateTime.now().millisecondsSinceEpoch}';
    final encodedReturn = Uri.encodeComponent(
      'atrio://donation-completed?tx_id=$fallbackRef',
    );
    final encodedConcept = Uri.encodeComponent(notes ?? 'Ofrenda');
    final portalUrl =
        '$baseUrl/donaciones?amount=${amount.toStringAsFixed(2)}'
        '&concept=$encodedConcept'
        '&return_url=$encodedReturn';
    return {'checkout_url': portalUrl, 'reference': fallbackRef};
  }

  /// Testimonios de donantes.
  Future<Map<String, dynamic>> donorTestimonials() =>
      _send('GET', '/donations/testimonials');

  // ===========================================================================
  // 9. PUBLICIDAD Y ANUNCIOS (Miembros)
  // ===========================================================================

  /// Obtiene anuncios vigentes para la iglesia del usuario (placement: 'all', 'home', etc.).
  Future<Map<String, dynamic>> ads({String placement = 'all'}) =>
      _send('GET', '/ads', query: {'placement': placement});

  /// Registra un clic en un anuncio.
  Future<Map<String, dynamic>> clickAd(int adId) =>
      _send('POST', '/ads/$adId/click');

  // ===========================================================================
  // 10. ADMINISTRADOR DE IGLESIA (Avisos y Anuncios)
  // ===========================================================================

  /// Avisos y notificaciones institucionales para el administrador de iglesia.
  Future<Map<String, dynamic>> adminNotifications({
    String view = 'inbox',
    int limit = 20,
    int offset = 0,
    int? churchId,
  }) => _send(
    'GET',
    '/admin/notifications',
    query: {'view': view, 'limit': '$limit', 'offset': '$offset'},
    churchId: churchId,
  );

  /// Marcar avisos administrativos como leídos.
  Future<Map<String, dynamic>> markAdminNotificationsAsRead(List<int> ids) =>
      _send('POST', '/admin/notifications/read', body: {'ids': ids});

  /// Descartar/Borrar avisos administrativos.
  Future<Map<String, dynamic>> dismissAdminNotifications(List<int> ids) =>
      _send('POST', '/admin/notifications/dismiss', body: {'ids': ids});

  /// Anuncios creados por la propia iglesia.
  Future<Map<String, dynamic>> myChurchAds() => _send('GET', '/admin/ads');

  /// Opciones de segmentación para cotizar pauta publicitaria.
  Future<Map<String, dynamic>> adTargets(
    String kind, {
    String q = '',
    List<int> countryIds = const [],
  }) => _send(
    'GET',
    '/admin/ads/targets',
    query: {
      'kind': kind,
      if (q.trim().isNotEmpty) 'q': q.trim(),
      if (countryIds.isNotEmpty) 'country_ids': countryIds.join(','),
    },
  );

  /// Cotiza un anuncio antes de enviarlo.
  Future<Map<String, dynamic>> quoteAd(Map<String, dynamic> ad) =>
      _send('POST', '/admin/ads/quote', body: ad);

  /// Envía un anuncio a revisión.
  Future<Map<String, dynamic>> submitAd(Map<String, dynamic> ad) =>
      _send('POST', '/admin/ads', body: ad);

  /// Retira una solicitud de anuncio aún no revisada.
  Future<Map<String, dynamic>> cancelAd(int adId) =>
      _send('DELETE', '/admin/ads/$adId');

  /// Datos de pago de un anuncio aprobado.
  Future<Map<String, dynamic>> adPayment(int adId) =>
      _send('GET', '/admin/ads/$adId/payment');

  /// Pagar un anuncio con PayPal.
  Future<Map<String, dynamic>> payAdWithPaypal(int adId) =>
      _send('POST', '/admin/ads/$adId/pay/paypal');

  /// Pagar un anuncio con transferencia adjuntando comprobante.
  Future<Map<String, dynamic>> payAdWithTransfer(
    int adId,
    String receiptBase64, {
    String receiptFilename = 'comprobante.jpg',
    String? reference,
  }) => _send(
    'POST',
    '/admin/ads/$adId/pay/transfer',
    body: {
      'receipt_file': receiptBase64,
      'receipt_filename': receiptFilename,
      'reference': reference,
    },
  );

  /// Estadísticas de visualizaciones y clics de un anuncio propio.
  Future<Map<String, dynamic>> adStats(int adId) =>
      _send('GET', '/admin/ads/$adId/stats');

  // ===========================================================================
  // 11. UTILIDADES DE IMÁGENES
  // ===========================================================================

  /// Construye la URL absoluta para imágenes servidas por Odoo (logos, portadas, etc.).
  String imageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return '$baseUrl$path';
  }

  /// URL de imagen de un registro según `/image/{model}/{record_id}/{field}`.
  String recordImageUrl(String model, int recordId, String field) {
    return '$baseUrl/atrio/portal/api/image/$model/$recordId/$field';
  }

  /// Cabeceras necesarias si se requieren imágenes protegidas con Image.network.
  Map<String, String> get imageHeaders => {
    if (database != null && database!.isNotEmpty) 'X-Odoo-Database': database!,
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  /// URL del código QR PNG de la iglesia asignada al usuario autenticado.
  /// Endpoint: GET /atrio/portal/api/church/qr.png
  /// Con [download] en true incluye '?download=1' para que Odoo lo entregue como archivo
  /// e incluya el enlace oficial en la cabecera 'X-Atrio-Join-Url'.
  String churchQrUrl({bool download = false}) {
    final query = download ? '?download=1' : '';
    return '$baseUrl/atrio/portal/api/church/qr.png$query';
  }

  /// Obtiene los bytes de la imagen PNG del código QR de la iglesia asignada al usuario
  /// y el enlace directo de vinculación recibido en la cabecera `X-Atrio-Join-Url`.
  /// Endpoint: GET /atrio/portal/api/church/qr.png
  /// Funciona para miembros y administradores de iglesia.
  /// Si el usuario no tiene iglesia asignada, Odoo responde 404 (código: 'no_church').
  Future<({Uint8List bytes, String? joinUrl})> getChurchQr({
    bool download = true,
    bool retryAuth = true,
  }) async {
    await _ensureValidToken('/church/qr.png', retryAuth: retryAuth);

    final String? requestToken = token;

    final query = download ? {'download': '1'} : null;
    final String fullPath = '$baseUrl/atrio/portal/api/church/qr.png';
    final uri = Uri.parse(fullPath).replace(queryParameters: query);

    final mergedHeaders = _buildHeaders(
      '/church/qr.png',
      extraHeaders: {'Accept': 'image/png, application/json'},
    );

    final request = http.Request('GET', uri)..headers.addAll(mergedHeaders);

    final stopwatch = Stopwatch()..start();
    http.Response response;
    try {
      final streamedResponse =
          await (client != null ? client!.send(request) : request.send())
              .timeout(const Duration(seconds: 15));
      response = await http.Response.fromStream(streamedResponse);
    } catch (e, stackTrace) {
      stopwatch.stop();
      if (enableLogging) {
        AtrioHttpLogger.logNetworkException(
          method: 'GET',
          uri: uri,
          exception: e,
          duration: stopwatch.elapsed,
          stackTrace: stackTrace,
        );
      }
      rethrow;
    }
    stopwatch.stop();

    if (enableLogging) {
      AtrioHttpLogger.logResponse(
        method: 'GET',
        uri: uri,
        statusCode: response.statusCode,
        duration: stopwatch.elapsed,
        data: {
          'bytes': response.bodyBytes.length,
          if (response.headers['x-atrio-join-url'] != null)
            'join_url': response.headers['x-atrio-join-url']!,
        },
      );
    }

    if (response.statusCode == 401 && retryAuth && refreshToken != null) {
      try {
        await _safeRefresh(failedAccessToken: requestToken);
        return await getChurchQr(download: download, retryAuth: false);
      } on AtrioApiException {
        rethrow;
      } catch (_) {
        throw AtrioApiException(401, 'unauthorized', 'Sesión expirada.');
      }
    }

    if (response.statusCode == 200) {
      final joinUrl =
          response.headers['x-atrio-join-url'] ??
          response.headers['X-Atrio-Join-Url'];
      return (bytes: response.bodyBytes, joinUrl: joinUrl);
    }

    String code = 'qr_error';
    String message = 'No se pudo obtener el código QR de la congregación.';
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        code = decoded['code'] as String? ?? code;
        message =
            decoded['error'] as String? ??
            decoded['message'] as String? ??
            message;
      }
    } catch (_) {}

    throw AtrioApiException(response.statusCode, code, message);
  }

  // ===========================================================================
  // 12. HERRAMIENTA DE DIAGNÓSTICO Y VALIDACIÓN DE SESIÓN (ETAPA 3)
  // ===========================================================================

  /// Ejecuta un test end-to-end del ciclo de renovación:
  /// 1. Simula expiración asignando un token de acceso corrupto en memoria.
  /// 2. Dispara una petición autenticada real a GET /me.
  /// 3. Odoo responde con 401.
  /// 4. El interceptor rescata la sesión llamando a POST /auth/refresh con el refresh_token.
  /// 5. Se reintenta la llamada original con éxito.
  Future<Map<String, dynamic>> testRefreshTokenFlow() async {
    if (refreshToken == null) {
      throw AtrioApiException(
        400,
        'no_refresh_token',
        'No hay sesión activa para probar el refresh.',
      );
    }

    final tokenOriginal = token;
    debugPrint(
      '🧪 [TEST] Token válido original: ${tokenOriginal?.substring(0, 12)}...',
    );
    debugPrint(
      '🧪 [TEST] Corrompiendo deliberadamente el access token en memoria...',
    );
    token = 'token_expirado_de_prueba_invalido';

    try {
      debugPrint('🧪 [TEST] Disparando petición autenticada GET /me...');
      final resultado = await me();
      final nuevoToken = token;

      debugPrint('🎉 [TEST] ¡Prueba completada con éxito!');
      debugPrint(
        '🎉 [TEST] Nuevo token emitido por Odoo: ${nuevoToken?.substring(0, 12)}...',
      );

      return {
        'status': 'success',
        'message': 'Ciclo 401 -> Refresh -> 200 verificado con éxito en el servidor Odoo.',
        'nuevo_token': nuevoToken,
        'datos': resultado,
      };
    } catch (e) {
      // En caso de fallo, intentamos restaurar el token original
      token ??= tokenOriginal;
      debugPrint('💥 [TEST] Error en la prueba de renovación: $e');
      rethrow;
    }
  }

  // ===========================================================================
  // 13. ENDPOINTS DE ADMINISTRADOR (church_admin / Odoo 19 /admin/*)
  // ===========================================================================

  /// Lista los avisos congregacionales de la iglesia activa (GET /admin/announcements).
  Future<Map<String, dynamic>> adminAnnouncements({
    int limit = 20,
    int offset = 0,
    int? churchId,
  }) => _send(
    'GET',
    '/admin/announcements',
    query: {'limit': '$limit', 'offset': '$offset'},
    churchId: churchId,
  );

  /// Publica un nuevo aviso congregacional segmentado (POST /admin/announcements).
  /// Soporta título, contenido, segmentación por grupos (target_group_ids) y fijación (pinned).
  Future<Map<String, dynamic>> adminCreateAnnouncement({
    required String title,
    required String content,
    List<int>? targetGroupIds,
    bool pinned = false,
    int? churchId,
  }) {
    final body = <String, dynamic>{
      'title': title,
      'message': content, // Odoo 19: obligatorio ('title' y 'message')
      'content': content, // Retrocompatibilidad
      'pinned': pinned,
      'audience': (targetGroupIds != null && targetGroupIds.isNotEmpty)
          ? 'grupos'
          : 'todos',
      if (targetGroupIds != null && targetGroupIds.isNotEmpty) ...{
        'group_ids': targetGroupIds,
        'target_group_ids': targetGroupIds,
      },
    };
    return _send(
      'POST',
      '/admin/announcements',
      body: body,
      churchId: churchId,
    );
  }

  /// Elimina un aviso congregacional (DELETE /admin/announcements/{id}).
  Future<Map<String, dynamic>> adminDeleteAnnouncement(
    int announcementId, {
    int? churchId,
  }) => _send(
    'DELETE',
    '/admin/announcements/$announcementId',
    churchId: churchId,
  );

  /// Obtiene los grupos de audiencia de la iglesia para segmentación (GET /admin/groups).
  Future<Map<String, dynamic>> adminGroups({int? churchId}) =>
      _send('GET', '/admin/groups', churchId: churchId);

  /// Consulta las solicitudes y peticiones dirigidas a la iglesia (GET /admin/requests).
  /// Endpoint oficial Odoo 19 para líderes y pastores.
  /// [status]: 'draft', 'pending', 'approved', 'rejected', 'answered', 'all'.
  /// [type]: 'oracion', 'ayuda', 'informacion', 'consejeria', o null para todas.
  Future<Map<String, dynamic>> adminRequests({
    String? status,
    String? type,
    int limit = 20,
    int offset = 0,
    int? churchId,
  }) {
    final query = <String, String>{'limit': '$limit', 'offset': '$offset'};
    if (status != null && status.isNotEmpty && status != 'all') {
      query['status'] = status;
    }
    if (type != null && type.isNotEmpty && type != 'all') {
      query['type'] = type;
    }
    return _send('GET', '/admin/requests', query: query, churchId: churchId);
  }

  /// Alias de retrocompatibilidad para consultar peticiones de oración (GET /admin/requests con fallback a /admin/prayer-requests).
  Future<Map<String, dynamic>> adminPrayerRequests({
    String status = 'pending',
    int limit = 20,
    int offset = 0,
    int? churchId,
  }) async {
    try {
      return await adminRequests(
        status: status,
        type: 'oracion',
        limit: limit,
        offset: offset,
        churchId: churchId,
      );
    } on AtrioApiException catch (e) {
      if (e.status == 404 || e.code == 'not_found') {
        // Fallback hacia endpoint legado si existe
        return await _send(
          'GET',
          '/admin/prayer-requests',
          query: {'status': status, 'limit': '$limit', 'offset': '$offset'},
          churchId: churchId,
        );
      }
      rethrow;
    }
  }

  /// Actualiza o modera una solicitud pastoral en Odoo (PUT /admin/requests/{id}).
  /// [action]: 'approve', 'reject', 'answer'
  /// [reason]: Justificación o motivo opcional.
  /// [response]: Respuesta pastoral enviada al solicitante.
  Future<Map<String, dynamic>> adminUpdateRequest({
    required int requestId,
    required String action,
    String? reason,
    String? response,
    int? churchId,
  }) {
    final body = <String, dynamic>{
      'action': action,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      if (response != null && response.trim().isNotEmpty)
        'response': response.trim(),
    };
    return _send(
      'PUT',
      '/admin/requests/$requestId',
      body: body,
      churchId: churchId,
    );
  }

  /// Alias de retrocompatibilidad para moderar una petición de oración pastoral.
  Future<Map<String, dynamic>> adminModeratePrayerRequest({
    required int requestId,
    required String action,
    String? reason,
    String? response,
    int? churchId,
  }) async {
    try {
      return await adminUpdateRequest(
        requestId: requestId,
        action: action,
        reason: reason,
        response: response,
        churchId: churchId,
      );
    } on AtrioApiException catch (e) {
      if (e.status == 404 || e.code == 'not_found') {
        final body = <String, dynamic>{
          'action': action,
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
        };
        return await _send(
          'PATCH',
          '/admin/prayer-requests/$requestId/moderate',
          body: body,
          churchId: churchId,
        );
      }
      rethrow;
    }
  }

  /// Consulta estadísticas y métricas analíticas oficiales de la iglesia (GET /admin/stats).
  /// [period]: 'week', 'month', 'year'.
  Future<Map<String, dynamic>> adminStats({
    String period = 'month',
    int? churchId,
  }) => _send(
    'GET',
    '/admin/stats',
    query: {'period': period},
    churchId: churchId,
  );

  /// Alias de compatibilidad para métricas analíticas (GET /admin/stats con fallback a /admin/analytics).
  Future<Map<String, dynamic>> adminAnalytics({
    String period = 'month',
    int? churchId,
  }) async {
    try {
      return await adminStats(period: period, churchId: churchId);
    } on AtrioApiException catch (e) {
      if (e.status == 404 || e.code == 'not_found') {
        return await _send(
          'GET',
          '/admin/analytics',
          query: {'period': period},
          churchId: churchId,
        );
      }
      rethrow;
    }
  }

  /// Lista de inscritos a un evento específico de la iglesia (GET /admin/events/{id}/registrations).
  Future<Map<String, dynamic>> adminEventRegistrations(
    int eventId, {
    int limit = 50,
    int offset = 0,
    int? churchId,
  }) => _send(
    'GET',
    '/admin/events/$eventId/registrations',
    query: {'limit': '$limit', 'offset': '$offset'},
    churchId: churchId,
  );

  /// Lista todos los eventos administrables de la iglesia (GET /admin/events).
  Future<Map<String, dynamic>> adminEvents({
    int limit = 50,
    int offset = 0,
    int? churchId,
  }) => _send(
    'GET',
    '/admin/events',
    query: {'limit': '$limit', 'offset': '$offset'},
    churchId: churchId,
  );

  /// Detalle administrativo de un evento específico (GET /admin/events/{id}).
  Future<Map<String, dynamic>> adminEventDetail(int eventId, {int? churchId}) =>
      _send('GET', '/admin/events/$eventId', churchId: churchId);

  /// Crea un nuevo evento en Odoo 19 (POST /admin/events).
  Future<Map<String, dynamic>> adminCreateEvent(
    Map<String, dynamic> eventData, {
    int? churchId,
  }) => _send('POST', '/admin/events', body: eventData, churchId: churchId);

  /// Actualiza un evento existente en Odoo 19 (PUT /admin/events/{id}).
  Future<Map<String, dynamic>> adminUpdateEvent(
    int eventId,
    Map<String, dynamic> eventData, {
    int? churchId,
  }) => _send(
    'PUT',
    '/admin/events/$eventId',
    body: eventData,
    churchId: churchId,
  );

  /// Elimina un evento de la congregación (DELETE /admin/events/{id}).
  Future<Map<String, dynamic>> adminDeleteEvent(int eventId, {int? churchId}) =>
      _send('DELETE', '/admin/events/$eventId', churchId: churchId);

  /// Consulta todas las publicaciones y prédicas de la iglesia (GET /admin/posts).
  Future<Map<String, dynamic>> adminPosts({
    int limit = 50,
    int offset = 0,
    int? churchId,
  }) => _send(
    'GET',
    '/admin/posts',
    query: {'limit': '$limit', 'offset': '$offset'},
    churchId: churchId,
  );

  /// Detalle de una publicación en panel administrativo (GET /admin/posts/{id}).
  Future<Map<String, dynamic>> adminPostDetail(int postId, {int? churchId}) =>
      _send('GET', '/admin/posts/$postId', churchId: churchId);

  /// Crea una publicación, prédica o stream en vivo en Odoo (POST /admin/posts).
  Future<Map<String, dynamic>> adminCreatePost(
    Map<String, dynamic> postData, {
    int? churchId,
  }) => _send('POST', '/admin/posts', body: postData, churchId: churchId);

  /// Actualiza una publicación o prédica en Odoo (PUT /admin/posts/{id}).
  Future<Map<String, dynamic>> adminUpdatePost(
    int postId,
    Map<String, dynamic> postData, {
    int? churchId,
  }) =>
      _send('PUT', '/admin/posts/$postId', body: postData, churchId: churchId);

  /// Elimina una publicación de la iglesia (DELETE /admin/posts/{id}).
  Future<Map<String, dynamic>> adminDeletePost(int postId, {int? churchId}) =>
      _send('DELETE', '/admin/posts/$postId', churchId: churchId);

  // ===========================================================================
  // 14. ENDPOINTS DE PLATAFORMA / SUPER ADMIN (platform_admin)
  // ===========================================================================

  /// Directorio global de iglesias para administradores de plataforma (GET /platform/churches).
  /// Requiere rol platform_admin con permiso view_all_churches.
  Future<Map<String, dynamic>> platformChurches({
    String? search,
    int limit = 50,
    int offset = 0,
  }) {
    final query = <String, String>{'limit': '$limit', 'offset': '$offset'};
    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }
    return _send('GET', '/platform/churches', query: query);
  }

  // ===========================================================================
  // 15. CENTRO DE MODERACIÓN DE PLATAFORMA (SUPER ADMIN - platform_admin)
  // ===========================================================================

  /// Resumen estadístico de contenido marcado y bloqueado por tipo (GET /platform/moderation/summary).
  Future<Map<String, dynamic>> moderationSummary() =>
      _send('GET', '/platform/moderation/summary');

  /// Listado de contenido moderado filtrado (GET /platform/moderation/content).
  Future<Map<String, dynamic>> moderationContent({
    String type = 'post',
    String status = 'flagged',
    int? churchId,
    String? search,
    int limit = 50,
    int offset = 0,
  }) {
    final query = <String, String>{
      'type': type,
      'status': status,
      'limit': '$limit',
      'offset': '$offset',
      if (churchId != null) 'church_id': '$churchId',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };
    return _send('GET', '/platform/moderation/content', query: query);
  }

  /// Bloquea un contenido reportado exigiendo un motivo que se notificará a la iglesia.
  /// (POST /platform/moderation/content/{type}/{id}/ban)
  Future<Map<String, dynamic>> banContent(String type, int id, String reason) =>
      _send(
        'POST',
        '/platform/moderation/content/$type/$id/ban',
        body: {'reason': reason},
      );

  /// Desbloquea un contenido previamente bloqueado y notifica a la iglesia.
  /// (POST /platform/moderation/content/{type}/{id}/unban)
  Future<Map<String, dynamic>> unbanContent(String type, int id) =>
      _send('POST', '/platform/moderation/content/$type/$id/unban');

  /// Consulta el catálogo de palabras restringidas (GET /platform/moderation/words).
  Future<Map<String, dynamic>> moderationWords() =>
      _send('GET', '/platform/moderation/words');

  /// Registra una nueva palabra restringida en el sistema (POST /platform/moderation/words).
  Future<Map<String, dynamic>> createModerationWord({
    required String word,
    String mode = 'flag',
    bool wholeWord = true,
    String? note,
  }) => _send(
    'POST',
    '/platform/moderation/words',
    body: {
      'word': word.trim(),
      'mode': mode,
      'whole_word': wholeWord,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    },
  );

  /// Edita los parámetros o estado de una palabra restringida (PATCH /platform/moderation/words/{id}).
  Future<Map<String, dynamic>> updateModerationWord(
    int id, {
    String? word,
    String? mode,
    bool? wholeWord,
    bool? active,
    String? note,
  }) => _send(
    'PATCH',
    '/platform/moderation/words/$id',
    body: {
      'word': ?word?.trim(),
      'mode': ?mode,
      'whole_word': ?wholeWord,
      'active': ?active,
      'note': ?note?.trim(),
    },
  );

  /// Elimina una palabra restringida de la base de datos (DELETE /platform/moderation/words/{id}).
  Future<Map<String, dynamic>> deleteModerationWord(int id) =>
      _send('DELETE', '/platform/moderation/words/$id');

  /// Ejecuta un reescaneo global asíncrono de todo el contenido de la plataforma.
  /// (POST /platform/moderation/rescan)
  Future<Map<String, dynamic>> moderationRescan() =>
      _send('POST', '/platform/moderation/rescan');

  /// Reporta un contenido inapropiado generado por el usuario (POST /ugc/report).
  Future<Map<String, dynamic>> reportUgcContent({
    required String contentType,
    required int contentId,
    required String reason,
  }) => _send(
    'POST',
    '/ugc/report',
    body: {
      'content_type': contentType,
      'content_id': contentId,
      'reason': reason,
    },
  );

  /// Bloquea inmediatamente al autor o fuente de un contenido inapropiado (POST /ugc/block-user con fallback a /ugc/block).
  Future<Map<String, dynamic>> blockUgcUser({
    required int targetId,
    String targetType = 'author',
  }) async {
    try {
      return await _send(
        'POST',
        '/ugc/block-user',
        body: {'target_id': targetId, 'target_type': targetType},
      );
    } on AtrioApiException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 405) {
        return await _send(
          'POST',
          '/ugc/block',
          body: {'target_id': targetId, 'target_type': targetType},
        );
      }
      rethrow;
    }
  }
}
