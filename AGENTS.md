# Directrices de Desarrollo y Memoria del Proyecto ATRIO

---

## 1. Propósito, Misión, Necesidad, Alcance y Limitaciones

### 🎯 Propósito y Misión

**ATRIO** ("_Vive tu Fe en comunidad_") es una plataforma móvil y eclesial diseñada para conectar de forma viva y bidireccional a los feligreses con sus congregaciones locales, pastores y líderes eclesiales. Centraliza la vida espiritual (Biblia con audio dramatizado, emisoras cristianas en vivo, devocionales), la comunión (peticiones pastorales, eventos, voluntariado) y el sostenimiento ministerial (ofrendas, donaciones a causas solidarias y tienda eclesial).

### 💡 Necesidad que Resuelve

1. **Desconexión Pastoral y Comunitaria:** Supera la dispersión en canales informales (WhatsApp, llamadas) al proveer un canal oficial, seguro y trazable entre el creyente y su congregación.
2. **Superación de la Barrera Web para Líderes:** Elimina la dependencia de la consola web de escritorio de Odoo 19 (`action-700`) mediante el **Dashboard Pastoral Móvil**, permitiendo a pastores y líderes atender y responder oraciones, moderar solicitudes y revisar métricas directamente desde su teléfono.
3. **Pauta y Apoyo Comunitario:** Facilita a empresas locales, ministerios y emprendedores cristianos pautar anuncios relevantes y segmentados en un entorno confiable y moderado.

### 🌐 Alcance Funcional

- **Rol `member` (Feligrés):** Exploración y selección de iglesias en mapa interactivo (DO/HN con geolocalización adaptativa), lectura bíblica con audio, transmisión de radios cristianas, radicación de peticiones pastorales personales, ofrendas, compras en la tienda comunitaria y visualización de anuncios en el feed.
- **Rol `church_admin` (Pastor / Administrador de Iglesia):**
  - **Dashboard Pastoral Móvil ([church_admin_dashboard_screen.dart](file:///c:/APPS/ATRIO/lib/screens/church_admin_dashboard_screen.dart)):** KPIs pastorales en vivo (peticiones nuevas, feligreses activos, donaciones en RD$, eventos).
  - **Bandeja de Gestión Pastoral ([admin_requests_screen.dart](file:///c:/APPS/ATRIO/lib/screens/admin_requests_screen.dart)):** Filtros dinámicos, búsqueda y modal pastoral para responder, aprobar o rechazar solicitudes en tiempo real en Odoo 19 (`PUT /admin/requests/{id}`).
  - **Buzón Institucional:** Notificaciones administrativas (`GET /admin/notifications`).
  - **Gestión de Campañas Publicitarias:** Creación, cotización y analítica de anuncios ([ad_models.dart](file:///c:/APPS/ATRIO/lib/modelos/ad_models.dart), [ads_service.dart](file:///c:/APPS/ATRIO/lib/servicios/ads_service.dart)).
- **Módulo de Publicidad y Pauta (Odoo 19):**
  - Segmentación geográfica por país, estado, ciudad e iglesias específicas (`GET /admin/ads/targets`).
  - Cotización reactiva en tiempo real (`POST /admin/ads/quote`) por alcance, semanas y formato.
  - Pasarela híbrida (`/payment` y `/pay-transfer` con PayPal y transferencia bancaria con comprobante).
  - Analítica diaria y series temporales (`GET /admin/ads/{id}/stats`).

### ⚠️ Limitaciones Técnicas y Operativas

1. **Multitenancy y RBAC Estricto:** Cada líder pastoral administra exclusivamente su sede (`church_id`). Ningún administrador puede acceder a peticiones, feligreses ni ofrendas de otra congregación.
2. **Conectividad:** Soporte de lectura y caché local offline mediante SQLite ([atrio_database_helper.dart](file:///c:/APPS/ATRIO/lib/data/atrio_database_helper.dart)), pero toda operación transaccional (respuestas pastorales, donaciones, cotizaciones de anuncios y pagos) requiere conexión activa y autenticada con Odoo 19.
3. **Foco Geográfico Principal:** Cobertura optimizada para República Dominicana (`DO`, centro Santo Domingo) y Honduras (`HN`, centro Tegucigalpa con bounding box oficial en `ExplorarProvider` y búsqueda Places para `'do'` y `'hn'`).

---

## 2. Regla Inquebrantable: Internacionalización y Localización (i18n & l10n)

> **OBLIGATORIO Y NO NEGOCIABLE:** En toda creación, modificación o refactorización de pantallas, componentes o widgets en el proyecto ATRIO, se debe cumplir estrictamente con lo siguiente:

1. **Cero Textos Hardcodeados:**
   - Prohibido dejar cadenas literales para textos visibles en la UI (títulos, botones, labels, placeholders, mensajes de error, alertas).
   - Todo texto debe declararse en [app_es.arb](file:///c:/APPS/ATRIO/lib/l10n/app_es.arb) y [app_en.arb](file:///c:/APPS/ATRIO/lib/l10n/app_en.arb).
   - Consumirse siempre a través de `AppLocalizations.of(context)!`.

2. **Plurales y Género (ICU message syntax con intl 0.20):**
   - No hacer concatenaciones ni ternarios manuales (`count == 1 ? ... : ...`).
   - Usar `{count, plural, =0{...} =1{...} other{...}}` y `{gender, select, male{...} female{...} other{...}}` en los archivos `.arb`.

3. **Formato y Análisis de Fechas, Horas y Números (`intl 0.20`):**
   - Prohibido formatear fechas con `"${date.day}/${date.month}/..."` o números con `toString()`.
   - Emplear siempre `DateFormat` y `NumberFormat` de `intl: ^0.20.3` pasando el locale activo (`Localizations.localeOf(context).toString()`).

4. **Soporte Bidireccional (Bidi / RTL y LTR):**
   - Usar clases direccionales: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, etc., en lugar de valores absolutos (`left`/`right`) para garantizar correcta adaptabilidad RTL.
   - Usar `BidiFormatter` para contenido bidireccional mixto cuando aplique.

5. **Regeneración de Código:**
   - Cada vez que se agreguen o cambien cadenas en `.arb`, regenerar con `flutter gen-l10n`.

6. **Arquitectura de Widgets (StatelessWidget sobre Métodos Helper Privados):**
   - **Evitar el anti-patrón `Widget _buildX()`:** No encapsular sub-árboles de UI en funciones privadas dentro de la misma clase cuando contengan estado o se reconstruyan con frecuencia.
   - **Extraer en `StatelessWidget` / `StatefulWidget` dedicados:** Favorecer clases widget separadas con constructores `const` para:
     1. Aislar las reconstrucciones de la UI por sub-árbol.
     2. Permitir a Flutter optimizar el ciclo de vida del elemento y reusar el árbol de renderizado.
     3. Evitar que un cambio de estado en el padre reconstruya innecesariamente widgets secundarios estáticos.

---

## 3. Estado Actual de Publicación iOS y Memoria de Sesión (18 dic 2026)

### 📱 Contexto Apple Developer / App Store Connect
- **Rama Git activa:** `app-store-connect-v1` (cambios locales aún sin `commit`/`push`).
- **Bundle ID:** `com.atrio.atrio-app` · **Team ID:** `6AKZH2M28P` · **App Store Connect App ID:** `6849291092`.
- **Capabilities verificadas en Apple Developer (`RHNZ5D6848`):** *Sign In with Apple*, *Push Notifications*, *Associated Domains* e *In-App Purchase*.
- **Versión local (`pubspec.yaml`):** `1.0.0+49`.
- **TestFlight:** build `1.0.0 (49)` en estado **Lista para enviar** dentro del grupo **Pruebas Internas** (distribución automática activa). Testers invitados: `precisiontechsrl@gmail.com` y `lenin.nebadon@gmail.com` (rol *Administración*).

### 🧭 Navegación Post-Login / Post-Registro (Corregida localmente)
- **Usuarios nuevos o autenticados sin iglesia (`AppStage.chooseChurch`):** pasan primero por `TradicionCristianaScreen` (*"Queremos conocerte"*) y luego a `SeleccionarIglesiaScreen` (o a `InicioAtrioScreen` si eligen *"Prefiero indicarlo después"*).
- **Archivos actualizados:** `lib/screens/inicio_sesion_screen.dart`, `lib/screens/crear_cuenta_screen.dart`, `lib/screens/splash_screen.dart` y `lib/main.dart` (`flutter analyze` OK y verificado en iPhone `Leningrado`).
- **Usuarios ya registrados:** `platform_admin`, `church_admin` con suscripción activa, `member` vinculado y `waitingApproval` entran directo a `InicioAtrioScreen`; `church_admin` sin suscripción activa va a `IglesiaPendienteActivacionScreen`.
- *Nota:* Esta corrección de navegación aún no está en TestFlight `1.0.0 (49)`; se incluirá en el próximo build `1.0.0 (50)`.

### ⚠️ Bloqueo Actual: Login Social en Backend Odoo 19
- Tanto **Sign in with Apple** como **Google Sign-In** funcionan en la capa nativa de iOS, pero ambos envían `POST /atrio/portal/api/auth/social_login`, que hoy devuelve `404 Not Found` en `https://atrioapp.odoo19rd.com` (el backend solo expone `/atrio/portal/api/auth/login` y `/atrio/portal/api/auth/google`).
- Al recibir `404`, `AtrioApi.loginWithSocial` genera una sesión temporal local que falla con `401 invalid_token` en `POST /atrio/portal/api/devices` y `401 invalid_refresh_token` en `POST /atrio/portal/api/auth/refresh`, limpiando credenciales y dejando la app en **Modo invitado**.
- **Guía entregada al equipo de backend Odoo 19:** `/Users/user/Downloads/ATRIO XFILES IMAC/GUIA_BACKEND_ODOO19_APPLE_SIGN_IN.md` (copia en `/Users/user/.gemini/antigravity/scratch/guia-publicacion-app-store/GUIA_BACKEND_ODOO19_APPLE_SIGN_IN.md`).
- **Estado temporal del botón Google en iOS:** actualmente visible de nuevo en `lib/screens/inicio_sesion_screen.dart` solo para pruebas locales mientras backend habilita Apple Sign-In. **Decisión final de producto:** en iPhone solo **Apple ID + correo/contraseña** (ocultar Google antes del build `1.0.0 (50)` final); en Android **Google + correo/contraseña**.
- **Cuentas de prueba verificadas contra `/atrio/portal/api/auth/login`:** `leningrado777@gmail.com` (`platform_admin`, 200 OK), `admin.atrio@demo.app` (`church_admin` iglesia `Atrio`, 200 OK), `leningrado777@demo.app` (`401` rechazado por Odoo). *(Nunca guardar contraseñas en archivos de memoria).*

### ⏭️ Próximos Pasos al Retomar
1. Confirmar que el equipo de backend Odoo 19 desplegó `POST /atrio/portal/api/auth/social_login` (`apple` / `google`) y validarlo en `Leningrado`.
2. Verificar que **Continuar con Apple** genere sesión real en Odoo (sin `401` en `/devices` ni caída a *Modo invitado*) y respete el flujo *"Queremos conocerte"* para usuarios nuevos.
3. Volver a ocultar *"Continuar con Google"* en iOS (`defaultTargetPlatform != TargetPlatform.iOS`), subir `pubspec.yaml` a `1.0.0+50`, compilar Archive y subir a App Store Connect / TestFlight.
4. Probar build `1.0.0 (50)` en Release, completar ficha de App Store Connect (capturas, ASO, Privacidad, Precio, credenciales de Apple Review), enviar a revisión y hacer `git commit` + `git push`.

---

_Para ver el detalle completo de reglas del proyecto, consulta [.agents/rules/reglas_atrio.md](file:///c:/APPS/ATRIO/.agents/rules/reglas_atrio.md)._
