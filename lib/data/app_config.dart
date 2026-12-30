// ==============================================================================
// CONFIGURACIÓN CENTRALIZADA DE ENTORNO (ATRIO)
// Lee las variables de entorno inyectadas con --dart-define-from-file=.env
// o provee valores de contingencia para desarrollo local.
// ==============================================================================

class AppConfig {
  static const String odooBaseUrl = String.fromEnvironment(
    'ODOO_BASE_URL',
    defaultValue: 'https://atrioapp.odoo19rd.com',
  );

  static const String odooDatabase = String.fromEnvironment(
    'ODOO_DATABASE',
    defaultValue: '',
  );

  static const String odooSocialAuthEndpoint = String.fromEnvironment(
    'ODOO_SOCIAL_AUTH_ENDPOINT',
    defaultValue: '/api/v1/auth/social_login',
  );

  static const String appCode = 'atrio';

  static const String odooFirebaseAuthEndpoint = '/auth/firebase';

  static const String odooLinkExistingEndpoint = '/auth/link-existing';

  static const String odooLinkFirebaseEndpoint = '/auth/link/firebase';

  static const String odooDeleteAccountEndpoint = String.fromEnvironment(
    'ODOO_DELETE_ACCOUNT_ENDPOINT',
    defaultValue: '/auth/delete_account',
  );

  /// ID de la iglesia plataforma por defecto de Odoo 19 para altas iniciales.
  static const int defaultPlatformChurchId = int.fromEnvironment(
    'DEFAULT_CHURCH_ID',
    defaultValue: 1,
  );

  static String get googleServerClientId {
    const fromEnv = String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
      defaultValue: '',
    );
    if (fromEnv.isNotEmpty &&
        !fromEnv.contains('mock') &&
        !fromEnv.contains('TU_GOOGLE')) {
      return fromEnv;
    }
    return '754578286910-7rdkci1fa7vlk28p3voiqfbdrb7ef86k.apps.googleusercontent.com';
  }

  static const String appleServiceId = String.fromEnvironment(
    'APPLE_SERVICE_ID',
    defaultValue: 'org.atrio.app.signin',
  );

  static String get googleMapsApiKey => const String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static const String appEnvironment = String.fromEnvironment(
    'APP_ENVIRONMENT',
    defaultValue: 'development',
  );

  static bool get isProduction => appEnvironment.toLowerCase() == 'production';
}
