# AGENTS.md — Contexto Automático de ATRIO (Portable Windows / macOS)

**ATRIO** (*"Vive tu Fe en comunidad"*) es una app móvil Flutter (`atrio` `1.0.0+53`, Dart SDK `^3.13.0`, `applicationId: com.atrio.atrio_app`) que conecta a feligreses, pastores y administradores con sus congregaciones locales. Usa `Provider` para estado, SQLite (`atrio.db` y `biblia_audio.db`) + `flutter_secure_storage` + `SharedPreferences` en local, y se integra con **Odoo 19 ERP (API v19.0.4)** mediante `lib/atrio_api.dart`. Cobertura prioritaria: República Dominicana (`DO`) y Honduras (`HN`). OS mínimos: Android 10 (API 29) e iOS 18.0.

> **LECTURA OBLIGATORIA:** Antes de proponer o implementar cambios arquitectónicos, de navegación, RBAC, membresía, pagos/KYC, notificaciones o integración con Odoo 19, **lee primero `docs/ATRIO_MANUAL_IA.md`**.

## Reglas Críticas (SIEMPRE cumplir / NUNCA romper)

| Área | SIEMPRE cumplir | NUNCA romper |
| :--- | :--- | :--- |
| **i18n / l10n** | Declarar todo texto visible en `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb`, ejecutar `flutter gen-l10n` y consumir con `AppLocalizations.of(context)!`; usar ICU (`plural`/`select`), `DateFormat`/`NumberFormat` (`intl: ^0.20.3`) y `*Directional` | Cero strings hardcodeados en UI, cero concatenación manual de plurales o fechas, cero `left`/`right` rígidos en layouts Bidi |
| **Seguridad** | Leer claves y endpoints de `.env` (`--dart-define-from-file=.env`), `local.properties` o entorno; usar fallbacks `""` o `null` | Nunca escribir API keys, tokens, contraseñas ni secretos reales en código versionado ni en documentación; respetar `.githooks/pre-commit` |
| **Arquitectura Flutter** | Usar `Provider` (`read` en callbacks, `watch`/`select` en `build`), extraer sub-árboles en `StatelessWidget`/`StatefulWidget` `const`, declarar `static const routeName`, usar `MediaQuery.sizeOf(context)`/`LayoutBuilder` + `SafeArea`, proteger async con `if (!mounted) return;` / `if (!context.mounted) return;` | Prohibido el anti-patrón `Widget _buildX()` para sub-árboles complejos/con estado; prohibido crear `lib/lib/`; prohibido medidas fijas que causen `RenderFlex overflowed` |
| **Negocio / RBAC** | Respetar bypass directo a `InicioAtrioScreen` si `hasSelectedOrLinkedChurch` o iglesia local válida; aislar `church_id` desde token; respetar `isReadOnly == true` en `platform_admin`; mantener iglesia actual durante `change_pending`; validar `ChurchKycStatus.approved` en ofrendas | Nunca redirigir a `SeleccionarIglesiaScreen` a usuarios con iglesia vinculada; nunca enviar `X-Atrio-Church` fuera de `platform_admin` (`isReadOnly`); nunca asumir `approved` sin confirmación persistida en modo offline |
| **SO y Calidad** | Mantener Android `minSdk = 29` (`compileSdk >= 36`, Java 17) e iOS `18.0+`; usar Conventional Commits en español; verificar con `flutter gen-l10n`, `dart analyze` (0 errores/warnings) y `flutter test` | Nunca bajar versiones mínimas de SO ni debilitar/eliminar tests para lograr un pase |

## Portabilidad Multi-Equipo (Windows ↔ macOS)
- En equipos donde no exista el servidor MCP `mem0` local (p. ej. MacBook), la fuente de verdad del proyecto es exclusivamente **`AGENTS.md` + `docs/ATRIO_MANUAL_IA.md` + `.agents/rules/`**.
- Usa siempre rutas relativas del repositorio (`lib/...`, `docs/...`), nunca rutas absolutas de Windows ni `.antigravity/` (excluido en `.gitignore`).

## Automatización Web
- Para automatización web, inspección o gestión en consola (Odoo 19, Google Cloud Console, App Store Connect, Flutter Web), priorizar el servidor MCP `playwright` sobre herramientas ad-hoc.

## Estado Actual de Publicación iOS (`app-store-connect-v1`)
- **Identificadores App Store Connect:** Bundle ID `com.atrio.atrio-app` · Team ID `6AKZH2M28P` · App ID `6849291092` · Build TestFlight actual `1.0.0+53` (subido `2026-12-28`, **procesado y disponible en TestFlight `Pruebas Internas`**; integración `firebase_auth` validada en vivo en iPhone 11; commit `1e3f7b4` sincronizado en `origin/app-store-connect-v1`; `Pruebas Internas`: 4 testers activos/invitados + 1 invitación pendiente).
- **Avances aplicados (`2026-12-28`):**
  - Alineado proyecto Firebase `atrio-app-6c87c` (`754578286910`): iOS `com.atrio.atrio-app` (`1:754578286910:ios:2d35dda5a9974cc615646f`, App Store ID `6849291092`), Android `com.atrio.atrio_app` (SHA-1 debug/release y SHA-256 registrados) y Web `Atrio Web Portal` (`1:754578286910:web:ff65d020ae818ae315646f`, dominio autorizado `atrioapp.odoo19rd.com`).
  - Llave Sign in with Apple `.p8` (`Key ID: A69V43CRC8`, Team `6AKZH2M28P`) y Service Account de `atrio-app-6c87c` configurados en Odoo 19 (`odoo_firebase_auth` `19.0.2.0.0`).
  - Verificación en vivo contra `https://atrioapp.odoo19rd.com`: `GET /api/v1/auth/providers` (`200`), `POST /atrio/portal/api/auth/firebase` (`400`/`401` stateless) y `/web/login` (`200` con botones `Continuar con Google` y `Continuar con Apple`, 0 errores en consola).
  - Etapa 6 Flutter completada: `firebase_auth: ^6.7.1`, `AtrioApi.loginWithFirebase`, `UserProvider.loginWithFirebase`, `AuthService` (Google/Apple → Firebase + bóveda de nombre Apple + `signOutFirebase`), `InicioSesionScreen` (`_mostrarLoginApple = true`, fallback automático si `404`), `AtrioHttpLogger` con `[REDACTED]`, OAuth iOS/Android alineado a `754578286910` y removida clave Maps hardcodeada en `lib/data/app_config.dart`.
  - Validación en vivo en iPhone 11 (`Leningrado`) exitosa para **Google Sign-In** y **Sign in with Apple** vía `POST /atrio/portal/api/auth/firebase`.
  - Saneados los 15 fallos preexistentes de `flutter test`: batería completa **315/315 en verde** (`dart analyze` en **0 errores/warnings**); corregidos fallback 404 en `AdminProvider.loadChurchStats`, estado pendiente de iglesia en `PerfilScreen`, suites heredadas (`etapa_4`, `cancelar_solicitudes`, `etapa_5`, `radio_player_service`, `fcm_notificaciones_validacion`) y certificación Odoo con `MockClient` por defecto y credenciales vía `--dart-define`.
  - Bump a `1.0.0+53`, compilado `build/ios/ipa/atrio.ipa` (`54.6MB`) con `--dart-define-from-file=.env` y subido a TestFlight vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).
- **Avances aplicados (`2026-12-27`):**
  - Sincronizada rama `app-store-connect-v1` con GitHub (`d03f587` modal de información del desarrollador en `PerfilScreen` + `f6ece1c` integración oficial de Sign in with Apple).
  - Limpiados 2 warnings de `dart analyze` en `lib/servicios/auth_service.dart` (`authorizationCode` no-nulable); `dart analyze` en **0 errores/warnings** y suites clave de auth/perfil **24/24 en verde**.
  - Compilado `1.0.0+52` (`flutter build ipa --release --dart-define-from-file=.env`) y subido a TestFlight vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).
  - Commit `8b2766c` y actualización de memoria sincronizados en `origin/app-store-connect-v1`, listo para retomar mejoras en la próxima sesión (Windows o macOS).
- **Avances aplicados (`2026-12-22`):**
  - Restaurado `PRODUCT_BUNDLE_IDENTIFIER = "com.atrio.atrio-app"` en `ios/Runner.xcodeproj/project.pbxproj` (`Debug`/`Profile`/`Release`) tras archives erróneos (`com.precisiontech.dominord` / `atrio-app-org`), preservando `DEVELOPMENT_TEAM = 6AKZH2M28P`, `ios/Runner/PrivacyInfo.xcprivacy` y configuración solo-iPhone.
  - Compilado `1.0.0+51` y subido a TestFlight vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).
- **Avances aplicados (`2026-12-20`):**
  - Mejorados botones principales del login (+100% separación, +50% altura, +20% fuente e iconos/imagen) y modal de inicio de sesión con credenciales (+40% tipografía en botones, mayores áreas táctiles y espaciados) en `lib/screens/inicio_sesion_screen.dart`.
  - Robustecida detección de éxito en `lib/screens/crear_cuenta_screen.dart` y bump de versión a `1.0.0+50` en `pubspec.yaml`.
  - Actualizados `test/registro_flujo_iglesia_blindaje_test.dart` y `test/social_auth_flow_test.dart`; batería de autenticación y ciclo de vida **44/44 en verde**.
- **Avances aplicados (`2026-12-19`):**
  - Client ID OAuth iOS unificado en proyecto `641023137906` (`641023137906-e55tpfogtu7728fnlunjlkrprgr2doo1.apps.googleusercontent.com`) en `ios/Runner/Info.plist` y `lib/servicios/auth_service.dart`.
  - Corregido flujo Google Sign-In (`POST /auth/google` + hidratación `GET /me` + `IglesiaProvider.syncWithUser` + bypass a `InicioAtrioScreen` si `created == false`; eliminada sesión falsa `id: 9999` en `loginWithSocial`).
  - Parche temporal auto-retirable en `UserProvider.register`: resuelve `church_id` dinámicamente desde `GET /churches` (`id: 21`) si Odoo devuelve `400 missing_fields`.
  - Botón Sign in with Apple oculto temporalmente (`_mostrarLoginApple = false`).
- **Pendientes críticos antes de App Store Review (ver detalle en `docs/CHECKLIST_APP_STORE_IOS.md`):**
  1. **Resuelto en backend (`2026-12-28`):** Google Sign-In y Sign in with Apple habilitados en Odoo 19 vía `odoo_firebase_auth` (`POST /atrio/portal/api/auth/firebase`), con `_mostrarLoginApple = true` en Flutter y validados en vivo en iPhone 11. Pendiente confirmar en vivo `POST /register` sin `church_id` obligatorio si aplica.
  2. Completar pruebas internas mañana sobre TestFlight `1.0.0 (53)` (persistencia `/me`, cierre de sesión sin auto-relogueo, baja de cuenta `5.1.1(v)`, registro por correo, `church_admin`, modal de información del desarrollador y módulos core).
  3. Completar login/2FA en App Store Connect y enviar invitación en `Usuarios y Acceso` / `Pruebas Internas` a **Luis Linares** (`llinares809@gmail.com`, rol `Administración`) y descartar en Xcode Organizer los 3 archives erróneos del `2026-12-22` (`2:37`, `2:43` y `3:33 AM`).
  4. Configurar cuenta demo + notas de revisión en App Store Connect y enviar `1.0.0 (53)` a **App Store Review**.
