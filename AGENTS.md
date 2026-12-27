# AGENTS.md — Contexto Automático de ATRIO (Portable Windows / macOS)

**ATRIO** (*"Vive tu Fe en comunidad"*) es una app móvil Flutter (`atrio` `1.0.0+52`, Dart SDK `^3.13.0`, `applicationId: com.atrio.atrio_app`) que conecta a feligreses, pastores y administradores con sus congregaciones locales. Usa `Provider` para estado, SQLite (`atrio.db` y `biblia_audio.db`) + `flutter_secure_storage` + `SharedPreferences` en local, y se integra con **Odoo 19 ERP (API v19.0.4)** mediante `lib/atrio_api.dart`. Cobertura prioritaria: República Dominicana (`DO`) y Honduras (`HN`). OS mínimos: Android 10 (API 29) e iOS 18.0.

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
- **Identificadores App Store Connect:** Bundle ID `com.atrio.atrio-app` · Team ID `6AKZH2M28P` · App ID `6849291092` · Build TestFlight actual `1.0.0+52` (subido `2026-12-27`, en procesamiento; `Pruebas Internas`: 4 testers activos/invitados + 1 invitación pendiente).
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
  1. Backend Odoo 19: aceptar audiencia iOS `641023137906-e55tpfogtu7728fnlunjlkrprgr2doo1.apps.googleusercontent.com` en `POST /auth/google` y hacer `church_id` opcional en `POST /register`.
  2. Cumplimiento Apple Guideline 4.8: en Flutter `_mostrarLoginApple = true` ya está implementado y activo (`f6ece1c`); verificar el endpoint `POST /atrio/portal/api/auth/apple` en Odoo 19 en dispositivo real antes de enviar a revisión (o, si backend no estuviera listo, ocultarlo junto a Google en iOS).
  3. Completar pruebas internas en TestFlight sobre `1.0.0 (52)` (autenticación incluyendo Sign in with Apple, modal de información del desarrollador, panel **Administración Pastoral** `church_admin` y módulos core).
  4. Enviar invitación en App Store Connect (`Usuarios y Acceso`) y TestFlight (`Pruebas Internas`) a **Luis Linares** (`llinares809@gmail.com`, rol `Administración`) y descartar en Xcode Organizer los 3 archives erróneos del `2026-12-22` (`2:37`, `2:43` y `3:33 AM`).
  5. Sanear los 15 fallos preexistentes en la batería completa de `flutter test` (`297/312`: 6 tests en vivo contra Odoo, `android/app/google-services.json`, `sqflite` FFI, timeout de push mock y 6 aserciones heredadas).
