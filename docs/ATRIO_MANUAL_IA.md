# Manual Maestro de Arquitectura y Negocio — ATRIO

> **Fuente de verdad portable (Windows / macOS).** Versión de referencia del repo: `atrio` `1.0.0+52` (`pubspec.yaml`), Dart SDK `^3.13.0`, Odoo 19 API `v19.0.4`.

---

## 1. Propósito, Visión e Identidad de ATRIO

**ATRIO** (*"Vive tu Fe en comunidad"*) es una aplicación móvil Flutter (`applicationId: com.atrio.atrio_app`) que conecta de forma bidireccional a feligreses, pastores y administradores eclesiales con sus congregaciones locales.

### Problemas que resuelve
1. **Desconexión pastoral y comunitaria:** Sustituye canales informales no trazables (WhatsApp, llamadas) por un canal oficial y auditable entre el creyente y su iglesia.
2. **Barrera de consola web para líderes:** El **Dashboard Pastoral Móvil** (`lib/screens/administrador_iglesia_screen.dart`, `lib/screens/church_admin_dashboard_screen.dart`) evita depender de la consola de escritorio de Odoo 19 (`action-700` / `/atrio/manage`).
3. **Pauta y sostenimiento comunitario:** Centraliza ofrendas (con validación KYC), donaciones, proyectos solidarios, tienda comunitaria y campañas de anuncios segmentados.

### Pilares Funcionales
| Pilar | Capacidades principales | Archivos clave |
| :--- | :--- | :--- |
| **Vida espiritual** | Biblia texto (`bolls.life`), audio dramatizado (`biblia_audio.db`), notas/favoritos, Oración Matutina / Palabra del Día, ~280 emisoras cristianas en vivo | `lib/servicios/bible_service.dart`, `lib/data/database_helper.dart`, `lib/servicios/versiculo_service.dart`, `lib/servicios/daily_verse_scheduler.dart`, `lib/servicios/radio_player_service.dart` |
| **Comunión y membresía** | Exploración de iglesias en mapa, vinculación por QR / Deep Link (`/c/<uuid>`), avisos, publicaciones, eventos, peticiones pastorales | `lib/providers/explorar_provider.dart`, `lib/providers/join_church_provider.dart`, `lib/servicios/deep_link_service.dart`, `lib/screens/tipos_solicitud_screen.dart` |
| **Sostenimiento** | Ofrendas congregacionales (sujetas a KYC), donaciones generales ATRIO, proyectos solidarios, tienda y pedidos | `lib/modelos/iglesia_model.dart`, `lib/providers/aporte_provider.dart`, `lib/providers/proyecto_solidario_provider.dart`, `lib/screens/tienda_screen.dart` |
| **Gestión pastoral y pauta** | KPIs en vivo, bandeja de solicitudes, creación de eventos/prédicas, avisos, audiencias, póster QR PDF, anuncios segmentados | `lib/providers/admin_provider.dart`, `lib/providers/ads_provider.dart`, `lib/screens/church_admin_dashboard_screen.dart`, `lib/screens/admin_ads_screen.dart` |
| **Moderación y UGC** | Reporte/bloqueo de contenido y usuarios, diccionario de palabras prohibidas y panel de plataforma | `lib/providers/moderation_provider.dart`, `lib/screens/moderation_screen.dart`, `lib/screens/moderation_words_screen.dart` |

### Identidad Visual, UX y Cobertura Geográfica
- **Sistema de diseño:** Material 3, orientación bloqueada a vertical (`DeviceOrientation.portraitUp`), `textScaler` acotado a `0.80–0.95` en `lib/main.dart`.
- **Paleta oficial:**
  - Azul Primario: `#072B4F`
  - Amarillo Oro (acento): `#E5A023`
  - Superficie / Lienzo: `#FAF7F0`
  - Gris Borde: `#E2E8F0`
  - Verde Éxito: `#15803D`
  - Rojo Error: `#B91C1C`
- **Foco geográfico prioritario:** República Dominicana (`DO`) y Honduras (`HN`), con soporte multipaís configurado en `lib/providers/explorar_provider.dart` (`DO`, `HN`, `CO`, `MX`, `VE`, `US`, `PR`, `GT`, `CR`, `PA`, `AR`, `CL`, `PE`, `EC`, `ES`).

---

## 2. Mapa de Roles y Permisos (RBAC)

Definido en `lib/modelos/auth_permissions.dart` (`UserRole`, `AppPermissions`), evaluado en `lib/modelos/user_model.dart` y aplicado en UI mediante `lib/widgets/permission_guard.dart` (`PermissionGuard`, `PermissionBuilder`, `PermissionContextX`).

| Rol / Estado | Valor Odoo | Permisos canónicos (`AppPermissions`) | Qué habilita | Qué bloquea / Restricciones |
| :--- | :--- | :--- | :--- | :--- |
| **Invitado (sin sesión)** | `—` | Ninguno | Directorio de iglesias, planes, catálogo de tienda, donaciones generales a ATRIO (PayPal/transferencia), Biblia y Radio | Solicitudes pastorales, ofrendas locales, perfil autenticado (`ModalRestriccionDonacion.verificarAutenticacion`) |
| **Usuario registrado** | `user` | `manage_profile`, `donate` | Explorar iglesias, Biblia, Radio, solicitar ingreso a iglesia (`POST /membership/request`), crear/recomendar iglesia | Solicitudes pastorales (`ModalRestriccionSolicitud`) y ofrendas congregacionales (`ModalRestriccionDonacion`) mientras no tenga iglesia aprobada |
| **Miembro activo** | `member` | `view_content`, `register_events`, `create_offerings`, `create_requests`, `manage_profile`, `shop`, `donate` | Todas las funciones de feligrés en su iglesia asignada (`hasChurchAssigned == true`), eventos, solicitudes, tienda y ofrendas (si KYC aprobado) | Acciones administrativas (`/admin/*`) y moderación global (`/platform/moderation/*`) |
| **Administrador de Iglesia** | `church_admin` | Hereda `member` + `manage_posts`, `manage_events`, `manage_announcements`, `manage_requests`, `view_stats`, `manage_ads`, `view_admin_notifications` (+ compatibilidad `manage_groups`) | Tab 4 cambia a `AdministradorIglesiaScreen` (`Pastoral`): Dashboard Pastoral, bandeja de solicitudes, eventos, prédicas, avisos, audiencias, campañas de anuncios, póster QR | Acceso a datos de otras iglesias (multitenancy estricto por `church_id` del token) y moderación global de plataforma |
| **Super Admin de Plataforma** | `platform_admin` | `view_all_churches`, `view_content`, `view_admin_content`, `read_only` | Lectura multi-iglesia (`GET /platform/churches` + cabecera `X-Atrio-Church: <id>`), acceso a `ModerationScreen` y `ModerationWordsScreen` desde `PerfilScreen`, `ReadOnlyBanner` visible | **Modo estricto solo lectura (`isReadOnly == true`)**: `AtrioApi._send` rechaza toda mutación (`POST/PUT/PATCH/DELETE`) con `403 read_only`, excepto `/auth/*` y `/platform/moderation/*` |

### Regla de Multitenancy y Aislamiento
- Para `member` y `church_admin`, el `church_id` siempre lo resuelve Odoo 19 desde el `Bearer` token.
- La cabecera `X-Atrio-Church` se envía **exclusivamente** cuando `isReadOnly == true` (`platform_admin`).
- Widgets de control y estado: `lib/widgets/read_only_banner.dart`, `lib/widgets/membership_pending_banner.dart`, `lib/widgets/change_pending_banner.dart`, `lib/widgets/modal_restriccion_donacion.dart`, `lib/widgets/modal_restriccion_solicitud.dart`.

---

## 3. Arquitectura de Navegación y Rutas

### Secuencia de Arranque en `lib/main.dart`
1. `WidgetsFlutterBinding.ensureInitialized()` y `RadioPlayerService.initBackgroundAudio()`.
2. Bloqueo vertical (`DeviceOrientation.portraitUp`) y renderizador `AndroidMapRenderer.latest`.
3. Inicialización de SQLite: `DatabaseHelper.instance.database` (`biblia_audio.db`) y `AtrioDatabaseHelper.instance.database` (`atrio.db`).
4. `Firebase.initializeApp()` (tolerante a fallos si faltan credenciales nativas) + `AnalyticsService.instance.initialize()`.
5. Lectura de `SharedPreferences('intro_vista')`, `TokenStorageService` e `api.initFromStorage()` para calcular `rutaInicial`.
6. `ConnectivityService.instance.startMonitoring()`.
7. `runApp(AppState(...))` con `MultiProvider` (15 providers) y `MyApp` (`WidgetsBindingObserver`, `AtrioBetterFeedback`, `AnalyticsRouteObserver`, `DeviceNotificationService`, `DeepLinkService`, `DailyVerseNotificationService` + `DailyVerseScheduler`).

### Árbol Jerárquico de Pantallas

```text
[Arranque nativo] -> main() resuelve rutaInicial:
  ├─ !intro_vista ─────────────────────────► IntroEncuentraScreen ('intro_encuentra_screen')
  ├─ !tieneSesionActiva ───────────────────► InicioSesionScreen ('inicio_sesion_screen')
  ├─ AppStage.chooseChurch (sin bypass) ───► SeleccionarIglesiaScreen ('seleccionar_iglesia_screen')
  ├─ AppStage.churchPendingActivation ─────► IglesiaPendienteActivacionScreen ('iglesia_pendiente_activacion_screen')
  └─ Sesión válida / bypass / pending ─────► InicioAtrioScreen ('inicio_atrio_screen') [RAÍZ]
       │
       ├── Tab 0: Inicio (_buildHomeView)
       │     ├── Banners: ReadOnlyBanner / MembershipPendingBanner / ChangePendingBanner
       │     ├── Avisos, Posts, SponsoredAdCard, NotificacionesScreen
       │     └── Grilla 8 accesos: BibliaScreen, EventosScreen, TiposSolicitudScreen,
       │         DonacionesScreen, ProyectoSolidarioScreen, TiendaScreen, LibrosScreen,
       │         VideosTransmisionesScreen
       ├── Tab 1: Iglesia (IglesiaScreen - embebida)
       │     └── QrJoinScannerScreen, SeleccionarIglesiaScreen, DonacionesScreen
       ├── Tab 2: Explorar (ExplorarScreen - embebida)
       │     └── IglesiasEnMapaScreen
       ├── Tab 3: Radio (EmisorasScreen)
       └── Tab 4 (Condicional por rol):
             ├─ church_admin ──► AdministradorIglesiaScreen ('AdministradorIglesiaScreen')
             │     ├── PerfilScreen, ChurchAdminDashboardScreen, AdminRequestsScreen
             │     ├── CrearEventoScreen, CrearPredicaScreen, AdminAdsScreen
             │     ├── ChurchPosterPreviewScreen
             │     └── Modales: Avisos, Grupos/Audiencias, Buzón de Notificaciones
             └─ otros roles ───► PerfilScreen ('perfil_screen')
                   ├── SeguimientoSolicitudScreen, MisDonacionesScreen, MisPedidosScreen
                   ├── MisNotasScreen, TradicionCristianaScreen, NotificacionesScreen
                   ├── ConfiguracionScreen, AyudaSoporteScreen, TerminosPrivacidadScreen
                   ├── EsperandoAprobacionScreen
                   └── platform_admin: ModerationScreen, ModerationWordsScreen
```

### Catálogo Completo de Rutas (`lib/screens/` — 59 archivos)

| Categoría | Pantalla (Archivo) | `routeName` | Notas |
| :--- | :--- | :--- | :--- |
| **Splash / Onboarding** | `lib/screens/splash_screen.dart` | `'/splash'` | Splash legacy; el arranque usa splash nativo |
| **Splash / Onboarding** | `lib/screens/intro_encuentra_screen.dart` | `'intro_encuentra_screen'` | 4 slides; persiste `intro_vista = true` |
| **Autenticación** | `lib/screens/inicio_sesion_screen.dart` | `'inicio_sesion_screen'` | Login Odoo, Google, Apple, modo invitado |
| **Autenticación** | `lib/screens/acceso_social_screen.dart` | `'acceso_social_screen'` | Acceso social dedicado |
| **Autenticación** | `lib/screens/crear_cuenta_screen.dart` | `'crear_cuenta_screen'` | Registro de usuario (`POST /register`) |
| **Autenticación** | `lib/screens/recuperar_clave_screen.dart` | `'recuperar_clave_screen'` | Recuperación (`POST /auth/password/reset`) |
| **Iglesia / Onboarding** | `lib/screens/seleccionar_iglesia_screen.dart` | `'seleccionar_iglesia_screen'` | Directorio, filtros denominación y QR |
| **Iglesia / Onboarding** | `lib/screens/tradicion_cristiana_screen.dart` | `'tradicion_cristiana_screen'` | Selección de tradición cristiana |
| **Iglesia / Onboarding** | `lib/screens/elegir_camino_iglesia_screen.dart` | `'elegir_camino_iglesia_screen'` | **`@Deprecated`**: omitida en flujo principal |
| **Iglesia / Onboarding** | `lib/screens/esperando_aprobacion_screen.dart` | `'esperando_aprobacion_screen'` | Espera de aprobación (`membership_pending`) |
| **Iglesia / Onboarding** | `lib/screens/iglesia_pendiente_activacion_screen.dart` | `'iglesia_pendiente_activacion_screen'` | Espera activación de iglesia nueva |
| **Iglesia / Onboarding** | `lib/screens/crear_mi_iglesia_screen.dart` | `'crear_mi_iglesia_screen'` | Registro de iglesia (`POST /churches/register`) |
| **Iglesia / Onboarding** | `lib/screens/recomendar_iglesia_mapa_screen.dart` | `'recomendar_iglesia_mapa_screen'` | Recomendar iglesia en mapa |
| **Iglesia / Onboarding** | `lib/screens/exito_recomendacion_screen.dart` | `'exito_recomendacion_screen'` | Confirmación de recomendación |
| **Iglesia / Onboarding** | `lib/screens/qr_join_scanner_screen.dart` | `'qr_join_scanner_screen'` | Escáner QR (`mobile_scanner`) |
| **Principal / Tabs** | `lib/screens/inicio_atrio_screen.dart` | `'inicio_atrio_screen'` | Raíz con `NavigationBar` (5 tabs) |
| **Principal / Tabs** | `lib/screens/iglesia_screen.dart` | `—` (tab embebida) | Tab 1 del `IndexedStack` |
| **Principal / Tabs** | `lib/screens/explorar_screen.dart` | `—` (tab embebida) | Tab 2 del `IndexedStack` |
| **Principal / Tabs** | `lib/screens/emisoras_screen.dart` | `'emisoras_screen'` | Tab 3 del `IndexedStack` y ruta directa |
| **Principal / Tabs** | `lib/screens/perfil_screen.dart` | `'perfil_screen'` | Tab 4 (no-admin) y ruta directa |
| **Principal / Secundarias** | `lib/screens/iglesias_en_mapa_screen.dart` | `'iglesias_en_mapa_screen'` | Mapa Google Maps de iglesias |
| **Principal / Secundarias** | `lib/screens/notificaciones_screen.dart` | `'notificaciones_screen'` | Bandeja de notificaciones del usuario |
| **Principal / Secundarias** | `lib/screens/configuracion_screen.dart` | `'configuracion_screen'` | Idioma, región, Oración Matutina, radio |
| **Principal / Secundarias** | `lib/screens/ayuda_soporte_screen.dart` | `'ayuda_soporte_screen'` | Ayuda y soporte |
| **Principal / Secundarias** | `lib/screens/terminos_privacidad_screen.dart` | `'terminos_privacidad_screen'` | Términos y privacidad |
| **Pastoral / Admin** | `lib/screens/administrador_iglesia_screen.dart` | `'AdministradorIglesiaScreen'` | Tab 4 (`church_admin`), Padre Pastoral |
| **Pastoral / Admin** | `lib/screens/church_admin_dashboard_screen.dart` | `'/church-admin-dashboard'` | KPIs pastorales y accesos directos |
| **Pastoral / Admin** | `lib/screens/admin_requests_screen.dart` | `'/admin-requests'` | Bandeja de solicitudes pastorales |
| **Pastoral / Admin** | `lib/screens/crear_evento_screen.dart` | `'crear_evento_screen'` | Crear/editar evento congregacional |
| **Pastoral / Admin** | `lib/screens/crear_predica_screen.dart` | `'crear_predica_screen'` | Crear publicación/prédica |
| **Pastoral / Admin** | `lib/screens/church_poster_preview_screen.dart` | `'/church-poster-preview'` | Póster QR imprimible/PDF |
| **Publicidad / Ads** | `lib/screens/admin_ads_screen.dart` | `'admin_ads_screen'` | Listado de campañas de anuncios |
| **Publicidad / Ads** | `lib/screens/create_ad_campaign_screen.dart` | `'create_ad_campaign_screen'` | Crear/cotizar campaña |
| **Publicidad / Ads** | `lib/screens/ad_payment_screen.dart` | `'ad_payment_screen'` | Pago campaña (push directo con args) |
| **Publicidad / Ads** | `lib/screens/ad_stats_screen.dart` | `'ad_stats_screen'` | Estadísticas campaña (push directo con args) |
| **Moderación** | `lib/screens/moderation_screen.dart` | `'moderation_screen'` | Moderación de contenido (`platform_admin`) |
| **Moderación** | `lib/screens/moderation_words_screen.dart` | `'moderation_words_screen'` | Palabras prohibidas (`platform_admin`) |
| **Donaciones / Proyectos** | `lib/screens/donaciones_screen.dart` | `'donaciones_screen'` | Ofrendas y donaciones |
| **Donaciones / Proyectos** | `lib/screens/mis_donaciones_screen.dart` | `'mis_donaciones_screen'` | Historial de donaciones |
| **Donaciones / Proyectos** | `lib/screens/confirmar_donacion_screen.dart` | `'confirmar_donacion_screen'` | Confirmación de donación |
| **Donaciones / Proyectos** | `lib/screens/realizar_aporte_screen.dart` | `'realizar_aporte_screen'` | Realizar aporte |
| **Donaciones / Proyectos** | `lib/screens/proyecto_solidario_screen.dart` | `'proyecto_solidario_screen'` | Listado de proyectos solidarios |
| **Donaciones / Proyectos** | `lib/screens/aportar_a_proyecto_screen.dart` | `'aportar_a_proyecto_screen'` | Aportar a proyecto específico |
| **Solicitudes** | `lib/screens/tipos_solicitud_screen.dart` | `'tipos_solicitud_screen'` | Catálogo de tipos de solicitud |
| **Solicitudes** | `lib/screens/nueva_solicitud_screen.dart` | `'nueva_solicitud_screen'` | Formulario de nueva solicitud |
| **Solicitudes** | `lib/screens/seguimiento_solicitud_screen.dart` | `'seguimiento_solicitud_screen'` | Seguimiento y cancelación |
| **Biblia / Contenido / Tienda** | `lib/screens/biblia_screen.dart` | `'biblia_screen'` | Inicio módulo Biblia |
| **Biblia / Contenido / Tienda** | `lib/screens/libros_de_biblia.dart` | `'libros_de_biblia'` | Índice de libros bíblicos |
| **Biblia / Contenido / Tienda** | `lib/screens/detalle_libro_biblia_screen.dart` | `'detalle_libro_biblia_screen'` | Capítulos de un libro |
| **Biblia / Contenido / Tienda** | `lib/screens/lectura_capitulo_screen.dart` | `'lectura_capitulo_screen'` | Lectura de capítulo y versículos |
| **Biblia / Contenido / Tienda** | `lib/screens/escuchar_libro_biblia_screen.dart` | `'escuchar_libro_biblia_screen'` | Reproductor de audio bíblico |
| **Biblia / Contenido / Tienda** | `lib/screens/mis_favoritos_screen.dart` | `'mis_favoritos_screen'` | Versículos favoritos (SQLite) |
| **Biblia / Contenido / Tienda** | `lib/screens/mis_notas_screen.dart` | `'mis_notas_screen'` | Notas bíblicas (SQLite) |
| **Biblia / Contenido / Tienda** | `lib/screens/eventos_screen.dart` | `'eventos_screen'` | Eventos e inscripciones |
| **Biblia / Contenido / Tienda** | `lib/screens/tienda_screen.dart` | `'tienda_screen'` | Tienda eclesial y carrito |
| **Biblia / Contenido / Tienda** | `lib/screens/mis_pedidos_screen.dart` | `'mis_pedidos_screen'` | Historial de pedidos |
| **Biblia / Contenido / Tienda** | `lib/screens/libros_screen.dart` | `'libros_screen'` | Catálogo de libros |
| **Biblia / Contenido / Tienda** | `lib/screens/videos_transmisiones_screen.dart` | `'videos_transmisiones_screen'` | Videos y transmisiones YouTube |
| **Pruebas** | `lib/screens/test_pago_screen.dart` | `'test_pago_screen'` | Pantalla de pruebas de pago |

> **Nota:** `ad_payment_screen.dart` y `ad_stats_screen.dart` definen `routeName`, pero no están registradas en `_routes` de `lib/main.dart` porque se invocan mediante `Navigator.push` con argumentos directos.

### Modales y Bottom Sheets Principales (`lib/widgets/`)
| Widget | Propósito |
| :--- | :--- |
| `DailyPrayerModalSheet` | Modal de Oración Matutina / Palabra del Día al pulsar notificación; enlaza a `LecturaCapituloScreen` |
| `ChurchJoinConfirmationModal` | Confirmación visual para unirse a iglesia tras escaneo QR o Deep Link |
| `ChurchWelcomeModal` | Modal de bienvenida al flujo de selección de iglesia |
| `ChurchQrDialog` / `ChurchQrManager` | Despliegue y caché del QR oficial de la iglesia (`GET /church/qr.png`) |
| `OdooPagoDialog` / `DonationGratitudeModal` | Aviso KYC temporal en donaciones y modal de gratitud tras retorno web `atrio://donation-completed` |
| `ReproductorStreamingModal` | Reproductor de streaming multimedia |
| `ModalRestriccionDonacion` / `ModalRestriccionSolicitud` | Guardas modales de invitado, solo lectura, membresía pendiente y KYC |
| `EditarPerfilDialog`, `ModalAyudaMaps`, `ModalConfirmacionSolicitud`, `ModalOtroMonto`, `ModalVersiculoImagen` | Diálogos utilitarios de perfil, mapas, montos y versículos |

---

## 4. Ciclo de Vida del Usuario (Nuevo vs. Registrado)

Regido por `AppStage` y `resolveStage(Map<String, dynamic>? me)` en `lib/modelos/app_stage.dart`:
`welcome`, `chooseChurch`, `waitingApproval`, `churchPendingActivation`, `memberHome`, `adminHome`, `platformAdmin`.

### Flujo de Usuario Nuevo

```text
[Splash Nativo]
   │ (intro_vista == false)
   ▼
[IntroEncuentraScreen] ──(intro_vista = true)──► [InicioSesionScreen]
                                                    │
      ┌─────────────────────────────────────────────┼──────────────────────────────────┐
      ▼ (Registro / Social Login)                   ▼ (Escaneo QR / Deep Link /c/uuid) ▼ (Invitado)
[SeleccionarIglesiaScreen]                   [JoinChurchProvider]                [InicioAtrioScreen]
  │  ├─ Elegir iglesia -> POST /membership/request  ├─ Sin sesión -> guarda       (Solo lectura pública)
  │  ├─ Crear iglesia -> CrearMiIglesiaScreen       │  'pending_join_token' y
  │  │    └─► IglesiaPendienteActivacionScreen      │  va a InicioSesionScreen
  │  └─ Recomendar -> RecomendarIglesiaMapaScreen   └─ Con sesión -> ChurchJoinConfirmationModal
  │
  ▼ (membership_status == 'membership_pending')
[InicioAtrioScreen + MembershipPendingBanner] (tocar abre EsperandoAprobacionScreen)
  │  • Permitido: Biblia, Radio, Explorar, Donaciones generales ATRIO
  │  • Bloqueado: Solicitudes pastorales y Ofrendas congregacionales
  ▼ (Pastor aprueba en Odoo -> App resumed / checkCurrentStage)
[InicioAtrioScreen (memberHome)] — Acceso completo
```

### Flujo de Usuario Ya Registrado

```text
[Splash Nativo] -> main()
   │ api.initFromStorage() + prefs.getBool('isLoggedIn')
   ▼
¿api.isAuthenticated?
  ├─ SÍ ──► api.me().timeout(2s)
  │           ├─ 200 OK -> resolveStage(me)
  │           │     ├─ chooseChurch: evalúa bypass local (iglesia_guardada / SQLite usuario)
  │           │     │    ├─ tieneIglesiaLocal ──► InicioAtrioScreen
  │           │     │    └─ sin iglesia ────────► SeleccionarIglesiaScreen
  │           │     ├─ churchPendingActivation ─► IglesiaPendienteActivacionScreen
  │           │     └─ waitingApproval / memberHome / adminHome / platformAdmin ─► InicioAtrioScreen
  │           ├─ 401 definitivo (refresh fallido) ─► isLoggedIn = false -> InicioSesionScreen
  │           └─ Timeout / Offline ─► UserProvider._restaurarUsuarioLocal()
  │                (cached_user_profile JSON -> fallback SQLite atrio.db + membership_status)
  └─ NO (pero prefsLoggedIn == true) ─► bypass local -> InicioAtrioScreen o SeleccionarIglesiaScreen
```

- **Regla estricta de Bypass:** Un usuario con iglesia vinculada (`UserModel.hasSelectedOrLinkedChurch`) o guardada localmente (excluyendo nombres demo vía `UserModel.isDefaultOrDemoChurchName`) **nunca** es enviado a `SeleccionarIglesiaScreen` tras iniciar sesión.
- **Sincronización de iglesia activa:** `ChangeNotifierProxyProvider<UserProvider, IglesiaProvider>` en `lib/main.dart` ejecuta `IglesiaProvider.syncWithUser(...)` actualizando `iglesia_guardada`, SQLite y limpiando caché QR si cambia la congregación.
- **Traslado de iglesia (`change_pending`):** El miembro mantiene su membresía activa sin bloqueo de solicitudes ni ofrendas; visualiza `ChangePendingBanner` con opción de cancelar traslado (`POST /membership/cancel` / `DELETE /membership/request`).

---

## 5. Lógica de Negocio Core por Módulo

### 1. Membresía, QR y Deep Links
- `lib/servicios/deep_link_service.dart` escucha App Links / Universal Links en Cold Start y Foreground.
- Soporta vinculación `/c/<uuid>` (`joinTokenFromUri` en `lib/utils/qr_token_parser.dart`) delegando en `JoinChurchProvider.handleJoinToken(...)` y `JoinChurchService.getChurchPreview(token)` (`GET /churches/join/{token}` con fallback a `GET /churches?search={token}`).
- **Deferred Join:** Si el usuario escanea sin sesión, `pending_join_token` se guarda en `flutter_secure_storage` y se reanuda automáticamente tras el login (`checkAndResumePendingJoin`).

### 2. Panel Pastoral y Administración (`church_admin`)
- **Padre:** `AdministradorIglesiaScreen` (Tab 4). **Hijas:** `ChurchAdminDashboardScreen` (KPIs `/admin/stats`, `/admin/analytics`), `AdminRequestsScreen` (`GET /admin/requests`, `PUT /admin/requests/{id}` con acciones `approve`, `reject`, `answer`, y `POST /admin/prayer-requests/{id}/moderate`), `CrearEventoScreen` (`/admin/events`), `CrearPredicaScreen` (`/admin/posts`), `ChurchPosterPreviewScreen` (PDF/impresión QR con `pdf` y `printing`).
- **Modales operativos:** Avisos (`/admin/announcements`), Grupos/Audiencias (`/admin/groups`), Buzón institucional (`/admin/notifications` con read/dismiss).
- **Publicidad y Pauta:** `AdminAdsScreen`, `CreateAdCampaignScreen`, `AdPaymentScreen`, `AdStatsScreen` conectados a `/admin/ads/targets`, `/admin/ads/quote`, `/admin/ads`, `/admin/ads/{id}/payment`, `/admin/ads/{id}/pay/paypal`, `/admin/ads/{id}/pay/transfer` y `/admin/ads/{id}/stats`.

### 3. Ofrendas, Donaciones y Cumplimiento KYC
- `ChurchKycStatus` (`draft`, `pendingKyc`, `approved`, `suspended`) en `lib/modelos/iglesia_model.dart` (RD: RNC ISFL Ley 122-05; HN: Personería Jurídica y RTN). `IglesiaModel.puedeRecibirOfrendas` requiere `kycStatus == ChurchKycStatus.approved`.
- `lib/widgets/odoo_pago_dialog.dart` actualmente presenta `_DonacionDisponibleProximamenteSheet` durante la etapa de prueba y validación KYC.
- Retorno de donación web (`atrio://donation-completed?tx_id=...`): `DeepLinkService._handleDonationCompletedUri` cierra el navegador in-app, consulta `GET /donations/status` y muestra `DonationGratitudeModal` (cumplimiento Apple Guideline 3.2.1.vi).

### 4. Notificaciones Push (FCM) y Programadas (Oración Matutina)
- **FCM (`lib/servicios/device_notification_service.dart`):** Registra/elimina token en `/devices`, maneja `onBackgroundMessage` (`@pragma('vm:entry-point')`), `onMessage`, `onMessageOpenedApp` y `getInitialMessage`. En `InicioAtrioScreen`, `GET /notifications` tiene cooldown configurable de `2–5 min` y deduplicación por `atrio_last_seen_popup_notification_id`.
- **Programadas (`lib/servicios/daily_verse_scheduler.dart` y `daily_verse_notification_service.dart`):** Programa un lote determinista de `maxBatchDays = 14` notificaciones únicas (respetando límite iOS de 64) con catálogo rotativo de 7 citas localizadas vía `lookupAppLocalizations`. Soporta doble horario diario (`07:00` y `14:00` por defecto, IDs base `7000` y `7100`, canal `atrio_daily_word_channel`). Al tocar, abre `DailyPrayerModalSheet` → `LecturaCapituloScreen`.

### 5. Biblia, Audio, Versículo del Día, Radio y Explorar
- **Biblia:** `BibleService` (`https://bolls.life`, limpieza de tags `<S>`/`<sup>`), `DatabaseHelper` (`biblia_audio.db` en `assets/database/`).
- **Versículo del Día:** `VersiculoService` (`try-haven.app`, caché diaria por idioma `es`/`en` en `SharedPreferences`, fallback Filipenses 4:13).
- **Radio:** `RadioPlayerService` (`just_audio` + `just_audio_background`), caché en tabla `catalogo_emisoras` de `atrio.db`.
- **Explorar:** `ExplorarProvider` con modos `radio` (10/25/50 km) y `nacional`, caché en memoria TTL 10 min, paginación de 15 ítems, `geolocator`, `google_maps_flutter` y `flutter_google_places_sdk`.

### 6. Providers Registrados en `MultiProvider` (`lib/main.dart`)
1. `AnalyticsService` (`.value` singleton)
2. `AppProvider`
3. `UserProvider`
4. `IglesiaProvider` (`Proxy` de `UserProvider`)
5. `AporteProvider`
6. `ProyectoSolidarioProvider`
7. `BibliaProvider`
8. `TradicionCristianaProvider`
9. `ExplorarProvider`
10. `AjustesProvider`
11. `JoinChurchProvider`
12. `AdminProvider` (`Proxy` de `UserProvider`)
13. `RecomendacionIglesiaProvider` (`Proxy` de `UserProvider`)
14. `AdsProvider` (`Proxy` de `UserProvider`)
15. `ModerationProvider` (`Proxy` de `UserProvider`)

---

## 6. Integración con el Backend (Odoo 19 ERP — API v19.0.4)

### Configuración y Transporte (`lib/data/app_config.dart`, `lib/atrio_api.dart`)
- Variables inyectadas con `--dart-define-from-file=.env` (plantilla en `.env.example`, **nunca commitear `.env`**):
  `ODOO_BASE_URL`, `ODOO_DATABASE`, `ODOO_SOCIAL_AUTH_ENDPOINT`, `ODOO_DELETE_ACCOUNT_ENDPOINT`, `DEFAULT_CHURCH_ID`, `GOOGLE_SERVER_CLIENT_ID`, `APPLE_SERVICE_ID`, `GOOGLE_MAPS_API_KEY`, `APP_ENVIRONMENT`.
- **URL efectiva:** `<ODOO_BASE_URL>/atrio/portal/api<path>` (o `<ODOO_BASE_URL><path>` si inicia con `/api/`). Timeout HTTP: `15 s`.
- **Headers estándar:**
  - `Content-Type: application/json`, `Accept: application/json`
  - `Authorization: Bearer <ACCESS_TOKEN>` (omitido en endpoints públicos de auth)
  - `X-Odoo-Database: <ODOO_DATABASE>` (solo si está configurada)
  - `X-Atrio-Church: <CHURCH_ID>` (solo si `isReadOnly == true`)
  - `Idempotency-Key: <KEY>` (en escrituras críticas, vigencia 24 h)

### Ciclo de Tokens y Manejo de Errores
- **Access Token:** `30 min` (`1800 s`). **Refresh Token:** `90 días` con rotación dual en `POST /auth/refresh`.
- **Pre-emptive Refresh:** Renueva `3 min` antes de expirar.
- **Single-Flight Mutex:** `Completer` en `_safeRefresh` serializa múltiples `401` concurrentes sin disparar rotaciones duplicadas.
- **Expiración fatal:** Solo `401` o códigos `400`/`403` fatales (`invalid_refresh_token`, `refresh_token_expired`, `token_revoked`, `invalid_grant`, `session_expired`) limpian sesión y disparan `onSessionExpired`. Errores de red o `5xx` preservan la sesión local.
- **`AtrioApiException`:** Clasifica `status` (`401`, `403`, `404`, `409`, `>=500`) y `code` (`read_only`, `membership_pending`, `no_member`, `access_denied`, `validation_error`, `content_unavailable`, `already_member`, `church_in_atrio`, `church_declined`, `church_unavailable`, `maps_not_configured`, `maps_unavailable`).
- **Formato JSON:** `Map<String, dynamic>` (si el servidor retorna `List`, `AtrioApi` la envuelve en `{'items': [...]}`). `UserModel.fromOdooJson` tolera enteros, tuplas Odoo `[id, name]` y strings.

### Endpoints Principales Verificados en `lib/atrio_api.dart`
| Dominio | Endpoints |
| :--- | :--- |
| **Auth / Cuenta** | `POST /auth/login`, `POST /auth/google`, `POST /auth/social_login` (o `ODOO_SOCIAL_AUTH_ENDPOINT`), `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/password/reset`, `POST /register`, `POST /auth/delete_account` |
| **Perfil / Membresía** | `GET/PUT /me`, `PUT /me/password`, `POST /me/church`, `POST /membership/request`, `POST /membership/cancel`, `DELETE /membership/request`, `GET /churches/join/{token}`, `GET /church/qr.png` |
| **Iglesias / Mapas** | `GET /churches`, `POST /churches/register`, `GET /plans`, `GET/POST /churches/by-place`, `POST /churches/recommend`, `GET /me/church-recommendations`, `POST /churches/maps-help` |
| **Contenido / Feligrés** | `POST/DELETE /devices`, `GET /notifications`, `GET /posts`, `GET /events`, `POST/DELETE /events/{id}/register`, `GET/POST /offerings`, `GET/POST /requests`, `POST /requests/{id}/cancel`, `GET /ads`, `POST /ads/{id}/click` |
| **Tienda / Donaciones** | `GET /store/products`, `GET /store/categories`, `GET /store/cart`, `POST/PUT/DELETE /store/cart/items`, `DELETE /store/cart`, `POST /store/checkout`, `GET /orders`, `GET /donations/options`, `POST /donations/paypal`, `POST /donations/transfer`, `GET /donations/mine`, `GET /donations/status`, `GET /donations/testimonials` |
| **Admin (`church_admin`)** | `GET /admin/stats`, `GET /admin/analytics`, `GET /admin/requests`, `PUT /admin/requests/{id}`, `GET /admin/prayer-requests`, `POST /admin/prayer-requests/{id}/moderate`, `GET/POST/PUT/DELETE /admin/events`, `GET /admin/events/{id}/registrations`, `GET/POST/PUT/DELETE /admin/posts`, `GET/POST/DELETE /admin/announcements`, `GET /admin/groups`, `GET /admin/notifications`, `POST /admin/notifications/read`, `POST /admin/notifications/dismiss`, `GET/POST/DELETE /admin/ads`, `GET /admin/ads/targets`, `POST /admin/ads/quote`, `GET /admin/ads/{id}/payment`, `POST /admin/ads/{id}/pay/paypal`, `POST /admin/ads/{id}/pay/transfer`, `GET /admin/ads/{id}/stats` |
| **Plataforma / UGC** | `GET /platform/churches`, `GET /platform/moderation/summary`, `GET /platform/moderation/content`, `POST /platform/moderation/content/{type}/{id}/ban`, `POST /platform/moderation/content/{type}/{id}/unban`, `GET/POST/PUT/DELETE /platform/moderation/words`, `POST /platform/moderation/rescan`, `POST /ugc/report`, `POST /ugc/block-user`, `POST /ugc/block` |

### Persistencia Local en el Dispositivo
| Almacén | Archivo / Tecnología | Claves o Tablas |
| :--- | :--- | :--- |
| **Cifrado** | `TokenStorageService` (`flutter_secure_storage`, Keychain/AES) | `atrio_access_token`, `atrio_refresh_token`, `atrio_token_expires_at`, `pending_join_token` |
| **Preferencias** | `SharedPreferences` | `intro_vista`, `isLoggedIn`, `cached_user_profile`, `iglesia_guardada`, `membership_status`, `user_church_id`, `user_church_name`, `user_email`, `user_name`, `atrio_device_push_token`, `atrio_last_registered_push_token`, `atrio_last_seen_popup_notification_id`, `cache_versiculo_haven_<lang>_v1`, `admin_iglesia_base_font_size` |
| **SQLite App** | `AtrioDatabaseHelper` (`atrio.db` v6) | `usuario`, `config_atrio`, `notas_biblia`, `favoritos_biblia`, `favoritos_emisoras`, `ajustes_atrio`, `solicitudes_locales`, `catalogo_emisoras` |
| **SQLite Biblia** | `DatabaseHelper` (`biblia_audio.db` v1) | `tiempos_capitulos` (copiada desde `assets/database/biblia_audio.db`) |

---

## 7. Estándares Técnicos y Reglas de Desarrollo

1. **Estructura de `lib/`:** `data/`, `gen/`, `l10n/`, `modelos/`, `providers/`, `screens/`, `servicios/`, `theme/`, `utils/`, `widgets/`, `atrio_api.dart`, `main.dart`. Jamás crear `lib/lib/`.
2. **i18n y l10n (No negociable):** Cero strings hardcodeados en UI. Declarar en `lib/l10n/app_es.arb` y `lib/l10n/app_en.arb`, regenerar con `flutter gen-l10n` y consumir vía `AppLocalizations.of(context)!`. Usar sintaxis ICU (`plural`/`select`), `DateFormat`/`NumberFormat` (`intl: ^0.20.3`) con locale activo, y propiedades direccionales (`*Directional`, `BidiFormatter`).
3. **Arquitectura Flutter:**
   - Estado con `Provider` (`context.read<T>()` en callbacks; `context.watch<T>()`, `select` o `Consumer<T>` en `build`).
   - Evitar el anti-patrón `Widget _buildX()` para sub-árboles con estado o reconstrucción frecuente; extraer en `StatelessWidget`/`StatefulWidget` con `const`.
   - Toda pantalla debe declarar `static const routeName` (o `static const String routeName`).
   - Proteger siempre contextos tras `await` con `if (!mounted) return;` o `if (!context.mounted) return;`.
   - Diseño responsivo con `MediaQuery.sizeOf(context)` / `LayoutBuilder` y `SafeArea` (evitar medidas fijas que causen `RenderFlex overflowed`).
   - Compatibilidad Dart `3.13` / Flutter `3.33+`: usar `initialValue` en `DropdownButtonFormField` y elementos null-aware en colecciones.
4. **Seguridad y SO mínimos:**
   - Cero secretos o API keys reales en código versionado; fallbacks siempre `""` o `null`. Respetar `.githooks/pre-commit`.
   - Android: `minSdk = 29` (Android 10+), `compileSdk` y `targetSdk >= 36`, Java 17 (`android/app/build.gradle.kts`).
   - iOS: `IPHONEOS_DEPLOYMENT_TARGET = 18.0` (iPhone 11+).
5. **Commits y Cierre de Tareas:**
   - Conventional Commits en español (ej. `feat(pastoral): ...`, `fix(auth): ...`).
   - Verificación obligatoria tras cambios: `flutter gen-l10n` (si cambian `.arb`) → `dart analyze` (0 errores/advertencias) → `flutter test` → actualizar `RELEASE_NOTES.md` si aplica.
