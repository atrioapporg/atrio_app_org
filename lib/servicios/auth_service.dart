import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:atrio/data/app_config.dart';

/// Resultado unificado del inicio de sesión con Sign in with Apple.
class AppleSignInResult {
  final String identityToken;
  final String rawNonce;
  final String? authorizationCode;
  final String? givenName;
  final String? familyName;
  final String? email;
  final String? userIdentifier;

  const AppleSignInResult({
    required this.identityToken,
    required this.rawNonce,
    this.authorizationCode,
    this.givenName,
    this.familyName,
    this.email,
    this.userIdentifier,
  });
}

/// Resultado unificado del inicio de sesión con Google Sign-In.
/// Soporta tanto el flujo estándar con `idToken` (OAuth Web Client ID) como
/// el modo de contingencia (`usedFallbackMode`) cuando el certificado del APK
/// (ej. Play App Signing en Google Play Console) aún no tiene su SHA-1 propagado.
class GoogleSignInResult {
  final GoogleSignInAccount account;
  final String? idToken;
  final String? accessToken;
  final String? serverAuthCode;
  final bool usedFallbackMode;

  const GoogleSignInResult({
    required this.account,
    this.idToken,
    this.accessToken,
    this.serverAuthCode,
    this.usedFallbackMode = false,
  });
}

/// Servicio centralizado de autenticación y gestión de sesiones OAuth (Google Sign-In).
/// Garantiza la desconexión estricta de credenciales nativas, la prevención de auto-relogueo
/// por caché y la resiliencia ante errores de firma/certificado (ApiException 10).
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const FlutterSecureStorage _appleNameStorage = FlutterSecureStorage();

  static String get _effectiveServerClientId =>
      AppConfig.googleServerClientId.isNotEmpty
          ? AppConfig.googleServerClientId
          : '754578286910-7rdkci1fa7vlk28p3voiqfbdrb7ef86k.apps.googleusercontent.com';

  /// Indica si Firebase Core está inicializado en el dispositivo actual.
  static bool get isFirebaseAvailable => Firebase.apps.isNotEmpty;

  /// Devuelve un nombre legible del dispositivo (máx. 60 caracteres).
  static String getPlatformDeviceName() {
    if (kIsWeb) return 'Flutter Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'iPhone';
      case TargetPlatform.android:
        return 'Android';
      default:
        return 'Flutter App';
    }
  }

  static GoogleSignIn _activeGoogleSignIn = _createPrimaryClient();

  static GoogleSignIn _createPrimaryClient() {
    // Tanto Android como iOS comparten el proyecto Google Cloud 641023137906,
    // permitiendo emitir id_token con la audiencia Web que valida Odoo 19.
    return GoogleSignIn(
      scopes: const <String>['email', 'profile'],
      serverClientId: _effectiveServerClientId,
    );
  }

  static GoogleSignIn _createFallbackClient() {
    // Instancia básica DEFAULT_SIGN_IN sin serverClientId ni scopes adicionales
    // para evitar rechazos por huella SHA-1 en Android o desajustes de AppAuth en iOS.
    return GoogleSignIn(
      scopes: const <String>['email', 'profile'],
    );
  }

  /// Instancia oficial y unificada de GoogleSignIn para toda la aplicación.
  static GoogleSignIn get googleSignIn => _activeGoogleSignIn;

  /// Detecta si una excepción corresponde a error de configuración del desarrollador:
  /// - En Android: `ApiException: 10` (`DEVELOPER_ERROR`) por desajuste de SHA-1 o `serverClientId`.
  /// - En iOS: Errores de AppAuth (`org.openid.appauth.oauth_token`, `oauth_token`, etc.).
  static bool isDeveloperConfigError(Object error) {
    if (error is PlatformException) {
      final String msg = error.message ?? '';
      final String full = error.toString();
      final bool isAndroidDevError = msg.contains('ApiException: 10') ||
          msg.contains(' 10:') ||
          msg.contains(': 10') ||
          msg.contains('DEVELOPER_ERROR') ||
          (error.code == 'sign_in_failed' &&
              (msg.contains('10') || full.contains('ApiException: 10')));
      final bool isIOSAuthError = msg.contains('org.openid.appauth') ||
          msg.contains('oauth_token') ||
          msg.contains('authorization_error') ||
          full.contains('org.openid.appauth');
      return isAndroidDevError || isIOSAuthError;
    }
    final String str = error.toString();
    return str.contains('ApiException: 10') ||
        str.contains('DEVELOPER_ERROR') ||
        str.contains('org.openid.appauth') ||
        str.contains('oauth_token');
  }

  /// Inicia el flujo interactivo de Google Sign-In con recuperación automática
  /// ante `ApiException: 10` (`DEVELOPER_ERROR`).
  ///
  /// 1. Intenta primero con el `serverClientId` oficial para obtener el `idToken` de Odoo.
  /// 2. Si Google Play Services devuelve `ApiException: 10` (por ejemplo, en el App Bundle
  ///    re-firmado por Google Play Console / Play App Signing cuya huella SHA-1 aún no
  ///    se ha registrado o propagado en Google Cloud Console), reintenta automáticamente
  ///    con `DEFAULT_SIGN_IN` básico sin `serverClientId`.
  static Future<GoogleSignInResult?> signInWithGoogle() async {
    _activeGoogleSignIn = _createPrimaryClient();

    try {
      final GoogleSignInAccount? account = await _activeGoogleSignIn.signIn();
      if (account == null) {
        return null;
      }

      String? idToken;
      String? accessToken;
      try {
        final GoogleSignInAuthentication auth = await account.authentication;
        idToken = auth.idToken;
        accessToken = auth.accessToken;
      } catch (authError) {
        debugPrint(
          '⚠️ [AuthService] Advertencia obteniendo tokens en flujo primario de Google Sign-In: $authError',
        );
      }

      return GoogleSignInResult(
        account: account,
        idToken: idToken,
        accessToken: accessToken,
        serverAuthCode: account.serverAuthCode,
        usedFallbackMode: false,
      );
    } on PlatformException catch (pe) {
      if (!isDeveloperConfigError(pe)) {
        rethrow;
      }

      debugPrint(
        '⚠️ [AuthService] ApiException 10 (DEVELOPER_ERROR) detectado con serverClientId. '
        'Activando modo de contingencia (DEFAULT_SIGN_IN sin serverClientId)...',
      );

      try {
        await _activeGoogleSignIn.signOut();
      } catch (_) {}

      // Reintentar con cliente básico sin serverClientId (fuerza nueva inicialización nativa)
      _activeGoogleSignIn = _createFallbackClient();
      final GoogleSignInAccount? fallbackAccount =
          await _activeGoogleSignIn.signIn();
      if (fallbackAccount == null) {
        return null;
      }

      return GoogleSignInResult(
        account: fallbackAccount,
        idToken: null,
        accessToken: null,
        serverAuthCode: fallbackAccount.serverAuthCode,
        usedFallbackMode: true,
      );
    }
  }

  /// Revoca de manera estricta y profunda la sesión de Google Sign-In.
  ///
  /// 1. `disconnect()`: Revoca el grant OAuth y desvincula la cuenta de los servicios
  ///    de Google y del SDK nativo (Google Play Services / Keychain). Esto fuerza al selector
  ///    de cuentas a aparecer en el próximo intento de login, previniendo la reutilización
  ///    silenciosa de la cuenta anterior.
  /// 2. `signOut()`: Limpia el usuario activo en memoria y la caché local del plugin.
  static Future<void> revokeGoogleSession() async {
    debugPrint('🔒 [AuthService] Iniciando revocación estricta de Google Sign-In...');
    try {
      // 1. Intentar desconexión / revocación del grant OAuth en Google
      try {
        await _activeGoogleSignIn.disconnect();
        debugPrint('✅ [AuthService] GoogleSignIn.disconnect() completado exitosamente.');
      } catch (e) {
        // disconnect() puede fallar o lanzar PlatformException si el usuario no estaba
        // autenticado previamente con Google (ej: login por credenciales estándar o Apple).
        debugPrint('⚠️ [AuthService] Advertencia en GoogleSignIn.disconnect() (no activo o ya desconectado): $e');
      }

      // 2. Limpiar sesión en el plugin de Google Sign-In
      try {
        await _activeGoogleSignIn.signOut();
        debugPrint('✅ [AuthService] GoogleSignIn.signOut() completado exitosamente.');
      } catch (e) {
        debugPrint('⚠️ [AuthService] Advertencia en GoogleSignIn.signOut(): $e');
      }

      // 3. Cerrar sesión en Firebase Auth si está disponible
      await signOutFirebase();
    } catch (e) {
      debugPrint('💥 [AuthService] Error general en revokeGoogleSession(): $e');
    }
  }

  /// Cierra la sesión actual de Firebase Auth de forma segura y tolerante a fallos.
  static Future<void> signOutFirebase() async {
    if (!isFirebaseAvailable) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('⚠️ [AuthService] Advertencia en FirebaseAuth.signOut(): $e');
    }
  }

  /// Persiste en FlutterSecureStorage el nombre completo recibido en el primer login de Apple.
  static Future<void> cacheAppleDisplayName({
    String? userIdentifier,
    String? givenName,
    String? familyName,
  }) async {
    final uid = userIdentifier?.trim() ?? '';
    final cleanGiven = givenName?.trim() ?? '';
    final cleanFamily = familyName?.trim() ?? '';
    if (uid.isEmpty || (cleanGiven.isEmpty && cleanFamily.isEmpty)) return;
    try {
      await _appleNameStorage.write(
        key: 'apple_name_$uid',
        value: jsonEncode({
          if (cleanGiven.isNotEmpty) 'givenName': cleanGiven,
          if (cleanFamily.isNotEmpty) 'familyName': cleanFamily,
        }),
      );
    } catch (e) {
      debugPrint('⚠️ [AuthService] No se pudo cachear nombre Apple: $e');
    }
  }

  /// Resuelve el nombre de Apple priorizando el recibido y recurriendo a la bóveda segura en reintentos.
  static Future<({String? givenName, String? familyName})>
      resolveAppleDisplayName(AppleSignInResult result) async {
    final g = result.givenName?.trim();
    final f = result.familyName?.trim();
    if ((g != null && g.isNotEmpty) || (f != null && f.isNotEmpty)) {
      await cacheAppleDisplayName(
        userIdentifier: result.userIdentifier,
        givenName: g,
        familyName: f,
      );
      return (givenName: g, familyName: f);
    }
    final uid = result.userIdentifier?.trim() ?? '';
    if (uid.isNotEmpty) {
      try {
        final raw = await _appleNameStorage.read(key: 'apple_name_$uid');
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          return (
            givenName: decoded['givenName'] as String?,
            familyName: decoded['familyName'] as String?,
          );
        }
      } catch (e) {
        debugPrint('⚠️ [AuthService] No se pudo leer nombre Apple cacheado: $e');
      }
    }
    return (givenName: null, familyName: null);
  }

  /// Obtiene un `id_token` fresco del usuario actual en Firebase Auth.
  static Future<String?> getFreshFirebaseIdToken({
    bool forceRefresh = true,
  }) async {
    if (!isFirebaseAvailable) return null;
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken(forceRefresh);
    } catch (e) {
      debugPrint('⚠️ [AuthService] Error obteniendo id_token fresco: $e');
      return null;
    }
  }

  /// Autentica la credencial en Firebase Auth, vinculando al usuario actual si ya existía
  /// con otro proveedor (`account-exists-with-different-credential`), y retorna `id_token` fresco.
  static Future<String?> _signInOrLinkFirebaseCredential(
    AuthCredential credential,
  ) async {
    final auth = FirebaseAuth.instance;
    try {
      final userCred = await auth.signInWithCredential(credential);
      return await userCred.user?.getIdToken(true);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential' &&
          auth.currentUser != null) {
        final linked = await auth.currentUser!.linkWithCredential(credential);
        return await linked.user?.getIdToken(true);
      }
      rethrow;
    }
  }

  /// Inicia el flujo nativo de Google Sign-In, autentica en Firebase y retorna `id_token` fresco.
  /// Devuelve `null` si el usuario cancela el selector de Google.
  static Future<String?> authenticateGoogleAndGetFirebaseIdToken() async {
    if (!isFirebaseAvailable) return null;
    GoogleSignInResult? googleResult;
    try {
      googleResult = await signInWithGoogle();
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      final msg = (e.message ?? '').toLowerCase();
      if (code.contains('cancel') || msg.contains('12501')) {
        return null;
      }
      rethrow;
    }

    if (googleResult == null) return null;
    if ((googleResult.idToken == null || googleResult.idToken!.isEmpty) &&
        (googleResult.accessToken == null ||
            googleResult.accessToken!.isEmpty)) {
      return null;
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: googleResult.accessToken,
      idToken: googleResult.idToken,
    );
    return _signInOrLinkFirebaseCredential(credential);
  }

  /// Inicia el flujo nativo de Sign in with Apple, autentica en Firebase y retorna `id_token` fresco.
  /// Devuelve `null` si el usuario cancela el modal de Apple.
  static Future<String?> authenticateAppleAndGetFirebaseIdToken() async {
    if (!isFirebaseAvailable) return null;
    final appleResult = await signInWithApple();
    if (appleResult == null) return null;

    await resolveAppleDisplayName(appleResult);
    final credential = OAuthProvider('apple.com').credential(
      idToken: appleResult.identityToken,
      rawNonce: appleResult.rawNonce,
    );
    return _signInOrLinkFirebaseCredential(credential);
  }

  /// Autentica la credencial de Google Sign-In en Firebase Auth y retorna el Firebase ID Token.
  static Future<String?> signInFirebaseWithGoogle(
    GoogleSignInResult googleResult,
  ) async {
    if (!isFirebaseAvailable) return null;
    if ((googleResult.idToken == null || googleResult.idToken!.isEmpty) &&
        (googleResult.accessToken == null || googleResult.accessToken!.isEmpty)) {
      return null;
    }
    try {
      final credential = GoogleAuthProvider.credential(
        accessToken: googleResult.accessToken,
        idToken: googleResult.idToken,
      );
      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      return await userCred.user?.getIdToken();
    } catch (e) {
      debugPrint('⚠️ [AuthService] Error autenticando Google en FirebaseAuth: $e');
      return null;
    }
  }

  /// Autentica la credencial de Sign in with Apple en Firebase Auth y retorna el Firebase ID Token.
  static Future<String?> signInFirebaseWithApple(
    AppleSignInResult appleResult,
  ) async {
    if (!isFirebaseAvailable) return null;
    try {
      final credential = OAuthProvider('apple.com').credential(
        idToken: appleResult.identityToken,
        rawNonce: appleResult.rawNonce,
      );
      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      final fbUser = userCred.user;
      if (fbUser != null &&
          (fbUser.displayName == null || fbUser.displayName!.trim().isEmpty)) {
        final fullName = [
          appleResult.givenName ?? '',
          appleResult.familyName ?? '',
        ].join(' ').trim();
        if (fullName.isNotEmpty) {
          try {
            await fbUser.updateDisplayName(fullName);
          } catch (_) {}
        }
      }
      return await fbUser?.getIdToken();
    } catch (e) {
      debugPrint('⚠️ [AuthService] Error autenticando Apple en FirebaseAuth: $e');
      return null;
    }
  }

  /// Genera un nonce aleatorio criptográficamente seguro para Sign in with Apple.
  static String generateRawNonce([int length = 32]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }

  /// Calcula el hash SHA-256 en hexadecimal de [input] para enviarlo a Apple.
  static String sha256ofString(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  /// Devuelve el nombre del dispositivo (máx. 60 caracteres) para `POST /auth/apple`.
  static String getAppleDeviceName() {
    if (kIsWeb) return 'App Atrio Apple';
    try {
      final host = Platform.localHostname.trim();
      if (host.isEmpty) return 'App Atrio Apple';
      return host.length > 60 ? host.substring(0, 60) : host;
    } catch (_) {
      return 'App Atrio Apple';
    }
  }

  /// Inicia el flujo oficial de Sign in with Apple con nonce SHA-256.
  /// Devuelve `null` si el usuario cancela explícitamente el modal de Apple.
  static Future<AppleSignInResult?> signInWithApple() async {
    final rawNonce = generateRawNonce();
    final hashedNonce = sha256ofString(rawNonce);

    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
        webAuthenticationOptions: AppConfig.appleServiceId.isNotEmpty
            ? WebAuthenticationOptions(
                clientId: AppConfig.appleServiceId,
                redirectUri: Uri.parse(
                  '${AppConfig.odooBaseUrl}/api/v1/auth/apple/callback',
                ),
              )
            : null,
      );

      final identityToken = credential.identityToken;
      final givenName = credential.givenName?.trim();
      final familyName = credential.familyName?.trim();

      debugPrint(
        '🍎 [AuthService] Credencial Apple recibida -> '
        'hasIdentityToken: ${identityToken != null && identityToken.isNotEmpty}, '
        'hasAuthCode: ${credential.authorizationCode.isNotEmpty}, '
        'hasEmail: ${credential.email != null && credential.email!.isNotEmpty}, '
        'hasName: ${(givenName != null && givenName.isNotEmpty) || (familyName != null && familyName.isNotEmpty)}',
      );

      if (identityToken == null || identityToken.isEmpty) {
        throw StateError('apple_missing_identity_token');
      }

      return AppleSignInResult(
        identityToken: identityToken,
        rawNonce: rawNonce,
        authorizationCode: credential.authorizationCode,
        givenName: (givenName != null && givenName.isNotEmpty) ? givenName : null,
        familyName: (familyName != null && familyName.isNotEmpty) ? familyName : null,
        email: credential.email,
        userIdentifier: credential.userIdentifier,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        debugPrint(
          '🍎 [AuthService] Sign in with Apple cancelado por el usuario (code: ${e.code}, message: ${e.message}).',
        );
        return null;
      }
      debugPrint(
        '❌ [AuthService] SignInWithAppleAuthorizationException -> code: ${e.code}, message: ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('❌ [AuthService] Error inesperado en signInWithApple: $e');
      rethrow;
    }
  }
}
