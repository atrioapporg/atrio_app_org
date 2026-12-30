# Checklist de Pruebas Internas y Pre-Envío a App Store — ATRIO (iOS)

> **Objetivo de esta etapa:** Dejar la app ATRIO 100% funcional, estable y sin fallos en pruebas internas de TestFlight (`app-store-connect-v1`) antes de enviarla a revisión del equipo de Apple, garantizando una aprobación rápida.

---

## 1. Punto Exacto Donde Quedamos (`2026-12-30`)

- **Rama activa:** `app-store-connect-v1` (versión `1.0.0+55` en `pubspec.yaml`, `dart analyze` **0 issues**, batería completa `flutter test` **334/334 en verde**).
- **Compilación actual publicada en TestFlight:** `1.0.0+55` (subida el `2026-12-30` desde macOS vía `xcodebuild -exportArchive` — `** EXPORT SUCCEEDED **`; en procesamiento por Apple para `Pruebas Internas`, reemplaza a `1.0.0+53`).
- **Dispositivo de prueba:** iPhone 11 (`Leningrado`, `00008030-00126D810E42802E`) conectado al MacBook (`--dart-define-from-file=.env`).

### Cambios aplicados en la sesión (`2026-12-30`)
1. **Unión de cuentas existentes y vinculación de proveedores sociales (`1.0.0+55`):**
   - Implementado `POST /atrio/portal/api/auth/link-existing` (`AlreadyHaveAccountBanner`, `LinkExistingAccountSheet`) y `POST /atrio/portal/api/auth/link/firebase` (`LinkedAccountsCard` en `PerfilScreen`).
   - Actualizados `UserModel` (`can_link_existing`, `linked_providers`), `AccountLinkResult`, `AtrioApi` (`X-App-Code: atrio`, exclusión de `Idempotency-Key` y de auto-refresh en `401` para `/auth/link-existing`), `AtrioHttpLogger` (`Bearer [REDACTED]`), `UserProvider` (rotación de tokens, limpieza de caché, re-registro FCM `force: true` y reintento único en `400 invalid_firebase_token`) y suite `test/auth/account_linking_firebase_test.dart`.
2. **Buscador bíblico con paginación incremental (100 en 100) y tope inteligente de 1,000 resultados:**
   - Adaptado `BibleService.buscarPaginado` contra Bolls.life v2 (`match_case=false&match_whole=true&limit=100&page=1..10`) con corte estricto en 1,000 y `normalizarConsulta` para búsqueda insensible a mayúsculas y tildes (`"jesus"`/`"Jesús"`, `"dios"`/`"Dios"`, `"espiritu santo"`/`"espíritu santo"`).
   - Añadido estado paginado con guardias anti-concurrencia, deduplicación y `_searchGeneration` anti-race en `BibliaProvider`.
   - Creado `BibliaSearchResultsView` (`ListView.builder` con `ValueKey` estables, encabezado `Mostrando 100 de 1,000+ resultados` o total real, footer discreto de carga/reintento y tarjeta informativa al alcanzar 1,000) e integrado en `BibliaScreen` con *debounce* `350 ms`, `ScrollController` (`250 px` antes del final), `jumpTo(0)` al cambiar consulta y limpieza en `dispose()`.
   - Verificado con `flutter gen-l10n`, `dart analyze` (**0 issues**) y `flutter test` (**334/334 en verde**, incluyendo 10 pruebas en `test/biblia_search_pagination_test.dart`).
3. **Compilación y subida a TestFlight (`1.0.0+55`) desde macOS:**
   - Sincronizada la rama `app-store-connect-v1` con GitHub (`b8d8b00`), validado `flutter pub get && flutter gen-l10n && dart analyze` (**0 issues**).
   - Compilado `build/ios/archive/Runner.xcarchive` (`275.2MB`) y `build/ios/ipa/atrio.ipa` (`54.6MB`) con `flutter build ipa --release --dart-define-from-file=.env` (`com.atrio.atrio-app`, `1.0.0 (55)`).
   - Subido a App Store Connect / TestFlight vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).

### Cambios aplicados en la sesión previa (`2026-12-28`)
1. **Alineación Firebase `atrio-app-6c87c` (`754578286910`) y Apple Developer (`6AKZH2M28P`):**
   - Configurada app iOS `com.atrio.atrio-app` (`1:754578286910:ios:2d35dda5a9974cc615646f`, App Store ID `6849291092`), Android `com.atrio.atrio_app` (SHA-1 debug/release y SHA-256 registrados) y Web `Atrio Web Portal` (`1:754578286910:web:ff65d020ae818ae315646f`, dominio autorizado `atrioapp.odoo19rd.com`).
   - Generada llave `.p8` de Sign in with Apple (`Key ID: A69V43CRC8`) y Service Account JSON de `atrio-app-6c87c`; ambos configurados en Odoo 19 (`odoo_firebase_auth` `19.0.2.0.0`).
   - Verificado en vivo `https://atrioapp.odoo19rd.com`: `GET /api/v1/auth/providers` (`200`), `POST /atrio/portal/api/auth/firebase` (`400`/`401` stateless) y `/web/login` (`200` con botones `Continuar con Google` y `Continuar con Apple`, 0 errores JS).
2. **Integración Flutter (`Etapa 6`):**
   - Añadido `firebase_auth: ^6.7.1`, `AtrioApi.loginWithFirebase`, `UserProvider.loginWithFirebase`, `AuthService` (Google/Apple → Firebase + bóveda de nombre Apple + `signOutFirebase`), `InicioSesionScreen` (`_mostrarLoginApple = true`, fallback automático si `404`), `AtrioHttpLogger` con `[REDACTED]`, OAuth iOS alineado a `754578286910` y removida clave Maps hardcodeada en `lib/data/app_config.dart`.
   - **Archivos gitignored que deben copiarse manualmente al MacBook antes de compilar:** `.env` y `ios/Runner/GoogleService-Info.plist`.
3. **Validación en vivo, saneamiento de tests y publicación en TestFlight (`1.0.0+53`):**
   - Validados en vivo en iPhone 11 (`Leningrado`) los flujos de **Google Sign-In** y **Sign in with Apple** vía `POST /atrio/portal/api/auth/firebase`.
   - Saneados los 15 fallos preexistentes de `flutter test`: batería completa **315/315 en verde** y `dart analyze` en **0 errores / 0 warnings** (`AdminProvider.loadChurchStats` fallback 404, estado pendiente de iglesia en `PerfilScreen`, suites heredadas y certificación Odoo con `MockClient` por defecto).
   - Incrementada versión a `1.0.0+53` en `pubspec.yaml`, compilado `build/ios/archive/Runner.xcarchive` (`275.1MB`) y `build/ios/ipa/atrio.ipa` (`54.6MB`) con `--dart-define-from-file=.env` (`com.atrio.atrio-app`, `1.0.0 (53)`, `ITSAppUsesNonExemptEncryption = false`), y subido a TestFlight vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).

### Cambios aplicados en la sesión previa (`2026-12-27`)
1. **Sincronización con GitHub (`app-store-connect-v1`):**
   - Integrado `d03f587` (`feat(perfil): agregar botón y modal de información del desarrollador`) realizado desde la otra computadora, junto a `f6ece1c` (`feat(auth): agregar botón e integración oficial de Sign in with Apple`).
2. **Limpieza de análisis estático (`lib/servicios/auth_service.dart`):**
   - Eliminados 2 warnings de null-safety redundante en `credential.authorizationCode`; `dart analyze` en **0 errores / 0 warnings** y suites clave de auth/perfil **24/24 en verde**.
3. **Compilación y publicación en TestFlight (`1.0.0+52`):**
   - Compilado `build/ios/archive/Runner.xcarchive` (`265.0MB`) y `build/ios/ipa/atrio.ipa` (`53.3MB`) con `flutter build ipa --release --dart-define-from-file=.env`.
   - Verificados metadatos (`com.atrio.atrio-app`, `1.0.0 (52)`, Team `6AKZH2M28P`, `ITSAppUsesNonExemptEncryption = false`) y subido a App Store Connect vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).

### Cambios aplicados previamente (`2026-12-22`)
1. **Restauración de Bundle ID y manifiesto de privacidad (`ios/Runner.xcodeproj/project.pbxproj`, `ios/Runner/PrivacyInfo.xcprivacy`):**
   - Restaurado `PRODUCT_BUNDLE_IDENTIFIER = "com.atrio.atrio-app"` en `Debug`, `Profile` y `Release` tras detectarse archives previos con `com.precisiontech.dominord` (`2:37` y `2:43 AM`) y `atrio-app-org` (`3:33 AM`).
   - Preservados `DEVELOPMENT_TEAM = 6AKZH2M28P`, `PrivacyInfo.xcprivacy` y soporte exclusivo iPhone (`SUPPORTS_MACCATALYST = NO`, `TARGETED_DEVICE_FAMILY = 1`).
2. **Compilación y publicación en TestFlight (`1.0.0+51`):**
   - Compilado `build/ios/archive/Runner.xcarchive` (`264.9MB`) y `build/ios/ipa/atrio.ipa` (`53.3MB`) con `flutter build ipa --release --dart-define-from-file=.env`.
   - Verificados metadatos (`com.atrio.atrio-app`, `1.0.0 (51)`, Team `6AKZH2M28P`, `ITSAppUsesNonExemptEncryption = false`) y subido a App Store Connect vía `xcodebuild -exportArchive` (`** EXPORT SUCCEEDED **`).
3. **Limpieza recomendada en Xcode Organizer:**
   - Eliminar los 3 archives erróneos del `2026-12-22` (`2:37 AM`, `2:43 AM` y `3:33 AM`) para evitar subirlos por accidente.

### Cambios aplicados previamente (`2026-12-20`)
1. **UI de Login y Modal de Credenciales (`lib/screens/inicio_sesion_screen.dart`):**
   - Botones principales del login aumentados (+100% separación, +50% altura, +20% fuente e iconos/imagen) con protección anti-overflow (`LayoutBuilder` + `SingleChildScrollView` + `FittedBox`).
   - Modal de inicio de sesión con credenciales mejorado (+40% tipografía en botones, mayores áreas táctiles y espaciados).
2. **Registro y versión (`lib/screens/crear_cuenta_screen.dart`, `pubspec.yaml`):**
   - Detección más robusta de respuesta exitosa en registro (`success != false` con `user`/`id`/`membership_status`).
   - Bump de versión a `1.0.0+50` en `pubspec.yaml`.
3. **Pruebas automatizadas de autenticación y ciclo de vida:**
   - Actualizados `test/registro_flujo_iglesia_blindaje_test.dart` (test #4 → `TradicionCristianaScreen`) y `test/social_auth_flow_test.dart` (matcher `Icons.edit_outlined`).
   - Batería de autenticación y ciclo de vida (8 suites): **44/44 en verde**.
4. **Publicación en TestFlight (`1.0.0+50`):**
   - Compilado `Runner.xcarchive` / `atrio.ipa` (`1.0.0 (50)`) con `--dart-define-from-file=.env` y subido exitosamente a App Store Connect (`** EXPORT SUCCEEDED **`).
   - Como `ITSAppUsesNonExemptEncryption` es `false` en `ios/Runner/Info.plist`, queda disponible para `Pruebas Internas` tras el procesamiento de Apple (~5–15 min).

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
- **Compilación actual en TestFlight:** `1.0.0 (55)` (subida el `30 dic. 2026` desde macOS, en procesamiento por Apple para `Pruebas Internas`; reemplaza a `1.0.0 (53)`).
- **Grupo `Pruebas Internas` (4 testers activos/invitados + 1 invitación pendiente):**
  1. Titular de la cuenta (`Administración`)
  2. Tester interno principal (actualizable a `1.0.0 (53)` vía TestFlight)
  3. Zayanira Henriquez (`Administración` — invitada en TestFlight `19 dic. 2026`)
  4. Cindy Carolina Jelmert Marte (`Administración` — invitada en TestFlight `19 dic. 2026`)
  5. **Pendiente:** Enviar invitación en App Store Connect (`Usuarios y Acceso`) y TestFlight (`Pruebas Internas`) a **Luis Linares** (`llinares809@gmail.com`, rol `Administración`) — quedó detenida en la pantalla de login/2FA de Apple.

---

## 2. Bloqueos y Pendientes con Backend (Odoo 19)

1. **Google Sign-In en iOS (`POST /atrio/portal/api/auth/google`):**
   - En iOS, el SDK de Google Sign-In siempre emite el `id_token` con `aud` igual al Client ID de iOS.
   - **Acción backend pendiente:** Agregar `641023137906-e55tpfogtu7728fnlunjlkrprgr2doo1.apps.googleusercontent.com` a las audiencias permitidas en Odoo 19 (junto al Web Client ID `641023137906-6m8nt5665cljeeb0ob56q6kbl7ks8cad.apps.googleusercontent.com`).
   - **Prueba inmediata al confirmarse:** Probar en iPhone 11 el login con Gmail de un usuario ya registrado y verificar que entra directo a `InicioAtrioScreen` con su historial e iglesia real.
2. **Registro sin iglesia obligatoria (`POST /atrio/portal/api/register`):**
   - Hacer `church_id` opcional en Odoo 19 (mientras tanto opera el reintento dinámico desde `GET /churches`).
3. **Cumplimiento Apple Guideline 4.8 (Sign in with Apple):**
   - **Crítico antes de enviar a App Store Review:** Si la app ofrece inicio de sesión con Google en iOS, Apple exige ofrecer también **Sign in with Apple** equivalente.
   - La integración y el botón de **Sign in with Apple** ya están activos en Flutter (`f6ece1c`, `_mostrarLoginApple = true`). Falta validar en vivo el endpoint `POST /atrio/portal/api/auth/apple` en Odoo 19 (o, si backend no estuviera listo al enviar a Apple Review, ocultar Apple y Google en iOS temporalmente).

---

## 3. Checklist Completo de Pruebas Internas (Sobre `1.0.0 (55)` y Antes de App Store Review)

### A. Autenticación y Ciclo de Vida
- [x] **Sign in with Apple (`Acceder con Apple ID`):** Validado en vivo en iPhone 11 vía `firebase_auth` + `POST /atrio/portal/api/auth/firebase`.
- [x] **Google Sign-In:** Validado en vivo en iPhone 11 vía `firebase_auth` + `POST /atrio/portal/api/auth/firebase`.
- [ ] **Unión de cuentas existentes (`AlreadyHaveAccountBanner` → `LinkExistingAccountSheet`):** Probar `POST /atrio/portal/api/auth/link-existing` al iniciar con cuenta social nueva y unirla a una cuenta existente por correo/contraseña.
- [ ] **Vinculación Apple/Google en Perfil (`LinkedAccountsCard`):** Probar `POST /atrio/portal/api/auth/link/firebase` en `PerfilScreen` y verificar persistencia tras reiniciar la app.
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
- [ ] **Biblia (texto y audio) y Radio:** Lectura, notas/favoritos en SQLite, reproducción en segundo plano y **buscador bíblico paginado** (100 en 100 hasta tope 1,000 con `"Dios"`, `"Jesús"`, `"jesus"`, `"Amor"`).
- [ ] **Donaciones (`Guideline 3.2.1(vi)`):** Validar flujo actual sin enlaces externos prohibidos ni bloqueos de UI.
- [ ] **Notificaciones:** Permisos FCM iOS y Oración Matutina (`DailyPrayerModalSheet`).
- [ ] **Modal Información del desarrollador (`PerfilScreen` → `Acerca de`):** Verificar visualización y enlaces en iPhone real.

### D. Calidad Técnica, Pruebas Automatizadas y Cierre de Release
- [x] Actualizar los 2 tests preexistentes desactualizados:
  - `test/registro_flujo_iglesia_blindaje_test.dart` (test #4: actualizar expectativa de `SeleccionarIglesiaScreen` a `TradicionCristianaScreen`).
  - `test/social_auth_flow_test.dart` (test `PerfilScreen refleja la sesión activa de Google...`: ajustar matcher de `Icons.edit_outlined` que ahora aparece 2 veces).
- [x] `dart analyze` (**0 errores/warnings**), batería completa `flutter test` (**334/334 en verde**) y subida de `1.0.0+55` a TestFlight (`** EXPORT SUCCEEDED **`).
- [ ] Verificar en App Store Connect que `1.0.0 (55)` terminó de procesarse y está disponible para `Pruebas Internas`.
- [ ] Eliminar en Xcode Organizer los 3 archives erróneos del `2026-12-22` (`2:37`, `2:43` y `3:33 AM`).
- [x] Sanear los 15 fallos preexistentes en la batería completa de `flutter test` (`315/315` en verde; `odoo_live_*` con `MockClient` por defecto y modo vivo opcional vía `--dart-define=RUN_LIVE_ODOO_TESTS=true`).
- [ ] Confirmar validación de `1.0.0 (55)` con los testers internos en TestFlight y enviar a **App Store Review** (con notas de revisión y cuenta demo configuradas en App Store Connect).

---

## 4. Punto de Retoma y Qué Falta por Probar en la Próxima Sesión

- **Sincronización inicial (Windows o macOS):** Ejecutar `git pull --ff-only origin app-store-connect-v1` para iniciar sobre `1.0.0+55` (`334/334` tests en verde, `dart analyze` 0 issues).
- **Estado de compilación para testers (`2026-12-30`):**
  - **iOS (macOS):** El `.ipa` **`1.0.0+55`** ya fue compilado y subido a TestFlight (`** EXPORT SUCCEEDED **`), quedando pendiente únicamente confirmar su disponibilidad en `Pruebas Internas` tras el procesamiento de Apple.
  - **Android (Windows/macOS):** Si se desea distribuir `1.0.0+55` en Android, generar `flutter build apk --release --dart-define-from-file=.env` (o `appbundle`).

### Bloque A — Nuevos flujos del `2026-12-30` por probar en dispositivo real (Android e iOS)
1. **Unión de cuentas existentes y accesos vinculados:**
   - Probar `AlreadyHaveAccountBanner` → `LinkExistingAccountSheet` (`POST /auth/link-existing`) al entrar con cuenta social nueva y unirla a una cuenta existente por correo/contraseña.
   - Probar `LinkedAccountsCard` en `PerfilScreen` (`POST /auth/link/firebase`) vinculando Google y/o Apple y confirmar persistencia al reiniciar la app.
2. **Buscador bíblico paginado (`BibliaScreen`):**
   - Buscar términos de alta frecuencia (`"Dios"`, `"Jesús"`, `"jesus"`, `"Amor"`) y verificar *debounce* (`350 ms`), encabezado (`Mostrando 100 de 1,000+ resultados` o total real si `< 1,000`), carga incremental fluida 100→200→...→1,000 sin duplicados y tarjeta informativa al llegar a 1,000.
   - Cambiar de término tras hacer scroll y confirmar que reinicia al tope (`jumpTo(0)`) sin mostrar resultados obsoletos.

### Bloque B — Pruebas internas pendientes en iPhone 11 / TestFlight
1. **Ciclo de vida y autenticación restante:**
   - Cerrar por completo y reabrir la app para validar persistencia de sesión (`/me`).
   - Probar **Cerrar sesión** y confirmar que limpia credenciales sin auto-reloguear.
   - Probar registro por correo (`CrearCuentaScreen`), login por credenciales (`member` y `church_admin`) y recuperar contraseña.
   - *(Con cuenta de prueba)* Probar **Eliminar cuenta** para confirmar revocación completa (`Guideline 5.1.1(v)`).
2. **Panel Administración Pastoral (`church_admin` / Tab 4 `Pastoral`):**
   - Validar KPIs/analíticas (`ChurchAdminDashboardScreen`), bandeja de solicitudes (aprobar, rechazar, responder), crear/editar eventos y prédicas, avisos/audiencias/buzón, póster QR PDF y campañas de anuncios.
3. **Módulos core del feligrés y cumplimiento Apple:**
   - **Inicio / QR / Deep Link:** escaneo QR, `MembershipPendingBanner` y `ChangePendingBanner`.
   - **Explorar / Mapa:** carga de Google Maps en iOS y filtros sin `RenderFlex overflowed`.
   - **Biblia (texto/audio) y Radio:** lectura, notas/favoritos en SQLite y audio en segundo plano.
   - **Donaciones (`Guideline 3.2.1(vi)`):** flujo limpio sin enlaces externos prohibidos.
   - **Notificaciones y perfil:** permisos FCM iOS, Oración Matutina (`DailyPrayerModalSheet`) y modal **Información del desarrollador** (`PerfilScreen` → `Acerca de`).

### Bloque C — Operación App Store Connect y Xcode
1. Completar login/2FA en App Store Connect y enviar la invitación pendiente a **Luis Linares** (`llinares809@gmail.com`, rol `Administración`) en *Usuarios y Acceso* y *TestFlight → Pruebas Internas*.
2. Descartar en **Xcode Organizer** los 3 archives erróneos del `2026-12-22` (`2:37`, `2:43` y `3:33 AM`).
3. Adjuntar la compilación final validada (`1.0.0 (55)`) en la versión `1.0` de App Store Connect, verificar *App Information*, *App Privacy*, *Pricing* y capturas, cargar cuenta demo + notas de revisión y enviar a **App Store Review**.

### Bloque D — Backend Odoo 19 (no bloqueante)
1. Confirmar si `POST /register` ya acepta registro sin `church_id` obligatorio para poder retirar el parche temporal en `UserProvider.register`.
