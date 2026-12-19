# Regla Portable de Contexto y Seguridad — ATRIO

Esta regla consolidada viaja en Git para que **Google Antigravity IDE** tenga las mismas garantías en **Windows y macOS** sin depender de archivos locales ignorados (`.antigravity/`) ni servidores MCP locales.

## 1. Referencia Arquitectónica Obligatoria
- Antes de proponer o aplicar cambios de arquitectura, navegación, RBAC, membresía, pagos/KYC, notificaciones o backend Odoo 19, **consulta `docs/ATRIO_MANUAL_IA.md`** y sigue `AGENTS.md` en la raíz del repositorio.
- Usa siempre rutas relativas del repositorio (`lib/...`, `docs/...`); evita rutas absolutas locales.

## 2. Cero Tolerancia a Credenciales en Código Versionado
- Prohibido incluir API keys, tokens JWT, contraseñas, credenciales de Odoo o valores de `.env` en archivos fuente (`.dart`, `.kts`, `.swift`, `.xml`, `.plist`, `.gradle`) o documentación, **ni siquiera como fallbacks**.
- Toda configuración sensible debe leerse desde `.env` (`--dart-define-from-file=.env`), `android/local.properties` (ambos ignorados por Git) o variables de entorno del sistema.
- Si una variable no está definida, el fallback en código versionado debe ser `""` o `null`.
- Antes de hacer `git commit`, verifica `git diff --staged` y respeta `.githooks/pre-commit`.

## 3. Requisitos Mínimos de SO y Estándares Críticos
- **Android:** `minSdk = 29` (Android 10+), `compileSdk` y `targetSdk >= 36`, Java 17 (`android/app/build.gradle.kts`).
- **iOS:** `IPHONEOS_DEPLOYMENT_TARGET = 18.0` en `Debug`, `Release` y `Profile` (iPhone 11+).
- **i18n / UI / Async:** Cero textos hardcodeados (`lib/l10n/app_es.arb` y `app_en.arb` + `flutter gen-l10n`), diseño responsivo con `MediaQuery.sizeOf(context)` / `LayoutBuilder` + `SafeArea`, widgets `const` en lugar de `Widget _buildX()`, y `if (!mounted) return;` / `if (!context.mounted) return;` tras `await`.

## 4. Política de Memoria Multi-Equipo
- Si el servidor MCP `mem0` está disponible en la máquina actual, consúltalo con `project="atrio"` al inicio y registra decisiones duraderas (sin valores sensibles) al cierre.
- Si `mem0` no está disponible (p. ej. en MacBook), **no bloquees la tarea**: toma `AGENTS.md`, `docs/ATRIO_MANUAL_IA.md` y `.agents/rules/` como fuente única de verdad.
