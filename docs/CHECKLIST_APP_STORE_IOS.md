# Checklist de Pruebas Internas y Pre-Envío a App Store — ATRIO (iOS)

> **Objetivo de esta etapa:** Dejar la app ATRIO 100% funcional, estable y sin fallos en pruebas internas de TestFlight (`app-store-connect-v1`) antes de enviarla a revisión del equipo de Apple, garantizando una aprobación rápida.

---

## 1. Punto Exacto Donde Quedamos (`2026-12-20`)

- **Rama activa:** `app-store-connect-v1` (base `0292cbb`, preparando `1.0.0+50`).
- **Dispositivo de prueba:** iPhone 11 (`Leningrado`) con build `--release` instalado (`--dart-define-from-file=.env`; pendiente reinstalar mañana la última iteración del modal de credenciales mejorado).

### Cambios aplicados en la última sesión (`2026-12-20`)
1. **UI de Login y Modal de Credenciales (`lib/screens/inicio_sesion_screen.dart`):**
   - Botones principales del login aumentados (+100% separación, +50% altura, +20% fuente e iconos/imagen) con protección anti-overflow (`LayoutBuilder` + `SingleChildScrollView` + `FittedBox`).
   - Modal de inicio de sesión con credenciales mejorado (+40% tipografía en botones, mayores áreas táctiles y espaciados).
2. **Registro y versión (`lib/screens/crear_cuenta_screen.dart`, `pubspec.yaml`):**
   - Detección más robusta de respuesta exitosa en registro (`success != false` con `user`/`id`/`membership_status`).
   - Bump de versión a `1.0.0+50` en `pubspec.yaml`.
3. **Pruebas automatizadas de autenticación y ciclo de vida:**
   - Actualizados `test/registro_flujo_iglesia_blindaje_test.dart` (test #4 → `TradicionCristianaScreen`) y `test/social_auth_flow_test.dart` (matcher `Icons.edit_outlined`).
   - Batería de autenticación y ciclo de vida (8 suites): **44/44 en verde**.
4. **Instalación en dispositivo:**
   - Compilado e instalado build `--release` en iPhone 11 `Leningrado` (con los nuevos botones del login; falta reinstalar la última iteración del modal de credenciales mañana).

### Cambios aplicados previamente (`2026-12-19`)
1. **Ocultación temporal de Sign in with Apple:** `_mostrarLoginApple = false` en `lib/screens/inicio_sesion_screen.dart` mientras Odoo 19 habilita el endpoint de Apple.
2. **Unificación de OAuth iOS en proyecto Google Cloud `641023137906`:**
   - Creado Client ID OAuth iOS: `641023137906-e55tpfogtu7728fnlunjlkrprgr2doo1.apps.googleusercontent.com` (Bundle ID `com.atrio.atrio-app`).
   - Actualizados `ios/Runner/Info.plist` (`GIDClientID` y `CFBundleURLSchemes`) y `lib/servicios/auth_service.dart` (`serverClientId: _effectiveServerClientId` habilitado también en iOS).
3. **Corrección de Google Sign-In y navegación post-login (`lib/atrio_api.dart`, `lib/providers/user_provider.dart`, `lib/screens/inicio_sesion_screen.dart`):**
   - Eliminado el salto `|| isIOSPlatform` para que iOS autentique vía `POST /auth/google` cuando tenga `idToken`.
   - Eliminada la fabricación silenciosa de sesión falsa (`id: 9999`) ante `404` en `AtrioApi.loginWithSocial` (ahora relanza la excepción).
   - Hidratación automática con `GET /me` tras `POST /auth/google` en `UserProvider.loginWithGoogle` (preservando `created`) y sincronización con `IglesiaProvider.syncWithUser`.
   - Bypass directo a `InicioAtrioScreen` para usuarios existentes (`created == false`), reservando `TradicionCristianaScreen` → `SeleccionarIglesiaScreen` exclusivamente para usuarios nuevos (`created == true` sin iglesia).
4. **Parche temporal auto-retirable en `UserProvider.register`:**
   - Si Odoo 19 devuelve `400 missing_fields` exigiendo `church_id`, resuelve dinámicamente una iglesia válida desde `GET /churches` (priorizando `ATRIO-DEMO`, actualmente `id: 21`, con fallback `21`) y reintenta una sola vez.
   - Verificado en vivo en iPhone 11: registro nuevo + solicitud `membership_pending` respondieron `200 OK`.

### Estado de App Store Connect / TestFlight (`App ID 6849291092`)
- **Compilación actual en TestFlight:** `1.0.0 (49)` (`Lista para enviar`).
- **Grupo `Pruebas Internas` (4 testers activos/invitados + 1 invitación pendiente):**
  1. Titular de la cuenta (`Administración`)
  2. Tester interno principal con `1.0.0 (49)` instalada en iPhone 11
  3. Zayanira Henriquez (`Administración` — invitada en TestFlight `19 dic. 2026`)
  4. Cindy Carolina Jelmert Marte (`Administración` — invitada en TestFlight `19 dic. 2026`)
  5. **Pendiente mañana:** Enviar invitación en App Store Connect (`Usuarios y Acceso`) y TestFlight (`Pruebas Internas`) a **Luis Linares** (`llinares809@gmail.com`, rol `Administración`) — quedó detenida en la pantalla de login/2FA de Apple.

---

## 2. Bloqueos y Pendientes con Backend (Odoo 19) para Mañana

1. **Google Sign-In en iOS (`POST /atrio/portal/api/auth/google`):**
   - En iOS, el SDK de Google Sign-In siempre emite el `id_token` con `aud` igual al Client ID de iOS.
   - **Acción backend pendiente:** Agregar `641023137906-e55tpfogtu7728fnlunjlkrprgr2doo1.apps.googleusercontent.com` a las audiencias permitidas en Odoo 19 (junto al Web Client ID `641023137906-6m8nt5665cljeeb0ob56q6kbl7ks8cad.apps.googleusercontent.com`).
   - **Prueba inmediata al confirmarse:** Probar en iPhone 11 el login con Gmail de un usuario ya registrado y verificar que entra directo a `InicioAtrioScreen` con su historial e iglesia real.
2. **Registro sin iglesia obligatoria (`POST /atrio/portal/api/register`):**
   - Hacer `church_id` opcional en Odoo 19 (mientras tanto opera el reintento dinámico desde `GET /churches`).
3. **Cumplimiento Apple Guideline 4.8 (Sign in with Apple):**
   - **Crítico antes de enviar a App Store Review:** Si la app ofrece inicio de sesión con Google en iOS, Apple exige ofrecer también **Sign in with Apple** equivalente.
   - Antes de generar el build `1.0.0+50` para revisión, decidir una de dos:
     - Habilitar el endpoint de Apple en Odoo 19 y activar `_mostrarLoginApple = true`, **o**
     - Ocultar el botón de Google en iOS (`defaultTargetPlatform != TargetPlatform.iOS`) temporalmente hasta que Apple Sign-In esté listo en backend.

---

## 3. Checklist Completo de Pruebas Internas (Antes de `1.0.0+50` y App Store Review)

### A. Autenticación y Ciclo de Vida
- [ ] **Google Sign-In (usuario existente):** Entra directo a `InicioAtrioScreen` sin pasar por `TradicionCristianaScreen` ni `SeleccionarIglesiaScreen`.
- [ ] **Google Sign-In (usuario nuevo):** Pasa una única vez por `TradicionCristianaScreen` → `SeleccionarIglesiaScreen` y al reingresar después ya va directo a `InicioAtrioScreen`.
- [ ] **Registro por correo (`CrearCuentaScreen`):** Crea cuenta sin errores, inicia sesión y navega a `TradicionCristianaScreen` → `SeleccionarIglesiaScreen`.
- [ ] **Login por credenciales (`member` y `church_admin`):** Verificar `InicioAtrioScreen` y persistencia tras cerrar/reabrir la app.
- [ ] **Recuperar contraseña, Cerrar sesión y Eliminar cuenta (`Guideline 5.1.1(v)`):** Confirmar limpieza de sesión y baja en Odoo.

### B. Panel Administración Pastoral (`church_admin` / Tab 4 `Pastoral`)
- [ ] Ingresar con cuentas `church_admin` verificadas (`200 OK` en `/me`, `/admin/stats`, `/admin/requests`) y validar en iPhone 11:
  - [ ] KPIs y analíticas en vivo (`ChurchAdminDashboardScreen`).
  - [ ] Bandeja de solicitudes pastorales (`AdminRequestsScreen`: aprobar, rechazar, responder).
  - [ ] Creación/edición de eventos (`CrearEventoScreen`) y prédicas/publicaciones (`CrearPredicaScreen`).
  - [ ] Avisos, audiencias/grupos, buzón de notificaciones y póster QR PDF (`ChurchPosterPreviewScreen`).
  - [ ] Campañas de anuncios (`AdminAdsScreen`, `CreateAdCampaignScreen`).

### C. Módulos Core del Feligrés y Cumplimiento Apple
- [ ] **Inicio, Iglesia y QR/Deep Link:** Escaneo QR, banner `MembershipPendingBanner` si aplica, `ChangePendingBanner` en traslados.
- [ ] **Explorar / Mapa:** Carga de Google Maps en iOS, filtros por radio/país sin desbordamientos (`RenderFlex overflowed`).
- [ ] **Biblia (texto y audio) y Radio:** Lectura, notas/favoritos en SQLite y reproducción en segundo plano.
- [ ] **Donaciones (`Guideline 3.2.1(vi)`):** Validar flujo actual sin enlaces externos prohibidos ni bloqueos de UI.
- [ ] **Notificaciones:** Permisos FCM iOS y Oración Matutina (`DailyPrayerModalSheet`).

### D. Calidad Técnica, Pruebas Automatizadas y Cierre de Release
- [x] Actualizar los 2 tests preexistentes desactualizados:
  - `test/registro_flujo_iglesia_blindaje_test.dart` (test #4: actualizar expectativa de `SeleccionarIglesiaScreen` a `TradicionCristianaScreen`).
  - `test/social_auth_flow_test.dart` (test `PerfilScreen refleja la sesión activa de Google...`: ajustar matcher de `Icons.edit_outlined` que ahora aparece 2 veces).
- [ ] Ejecutar `flutter gen-l10n` (si hubo cambios en `.arb`), `dart analyze` (**0 errores/warnings**) y `flutter test` (**100% verde**).
- [ ] Hacer commit (Conventional Commits en español) y push en `app-store-connect-v1`.
- [ ] Subir build `1.0.0+50` a TestFlight, confirmar validación con los 4 testers internos y enviar a **App Store Review** (con notas de revisión y cuenta demo configuradas en App Store Connect).
