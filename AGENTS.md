# AGENTS.md — Contexto Automático de ATRIO (Portable Windows / macOS)

**ATRIO** (*"Vive tu Fe en comunidad"*) es una app móvil Flutter (`atrio` `1.0.0+49`, Dart SDK `^3.13.0`, `applicationId: com.atrio.atrio_app`) que conecta a feligreses, pastores y administradores con sus congregaciones locales. Usa `Provider` para estado, SQLite (`atrio.db` y `biblia_audio.db`) + `flutter_secure_storage` + `SharedPreferences` en local, y se integra con **Odoo 19 ERP (API v19.0.4)** mediante `lib/atrio_api.dart`. Cobertura prioritaria: República Dominicana (`DO`) y Honduras (`HN`). OS mínimos: Android 10 (API 29) e iOS 18.0.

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

## Estado Actual de Publicación iOS (`app-store-connect-v1`)
- **Identificadores App Store Connect:** Bundle ID `com.atrio.atrio-app` · Team ID `6AKZH2M28P` · App ID `6849291092` · Versión `1.0.0+49` (TestFlight interno listo).
- **Flujo corregido (`cc74eab`):** usuarios `AppStage.chooseChurch` pasan por `TradicionCristianaScreen` → `SeleccionarIglesiaScreen` (o `InicioAtrioScreen` si eligen indicarlo después).
- **Bloqueo backend pendiente:** `POST /atrio/portal/api/auth/social_login` devuelve `404` en Odoo 19; ocultar botón Google en iOS (`defaultTargetPlatform != TargetPlatform.iOS`) antes del build `1.0.0+50`.
