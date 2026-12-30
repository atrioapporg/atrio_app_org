// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get bienvenida => 'Bienvenido a Atrio';

  @override
  String saludo(String nombre) {
    return 'Hola, $nombre';
  }

  @override
  String get appTitulo => 'ATRIO';

  @override
  String get lema => 'Vive tu Fe en comunidad';

  @override
  String get subtituloBienvenida => 'Un espacio para vivir y compartir tu fe';

  @override
  String get sloganAtrio => 'JUNTOS EN LA FE, MÁS CERCA DE TI';

  @override
  String get cargandoAtrio => 'Cargando...';

  @override
  String get accesoRapidoSeguro => 'Acceso Rápido y Seguro';

  @override
  String get ingresaUnToque => 'Ingresa en un solo toque';

  @override
  String get continuarConGoogle => 'Continuar con Google';

  @override
  String get usuarioGoogle => 'Usuario Google';

  @override
  String get continuarConApple => 'Continuar con Apple';

  @override
  String get accederConAppleId => 'Acceder con Apple ID';

  @override
  String get explorarInvitado => 'Explorar como invitado';

  @override
  String get avisoPrivacidadOdoo =>
      'Al continuar, vinculas tu cuenta de forma segura con el servidor eclesial de ATRIO en Odoo ERP.';

  @override
  String get terminosDeUso => 'Términos de uso';

  @override
  String get politicaPrivacidad => 'Política de privacidad';

  @override
  String get privacidad => 'Privacidad';

  @override
  String get eliminarMisDatos => 'Eliminar mis datos';

  @override
  String get eliminarCuentaYDatos => 'Eliminar cuenta y datos';

  @override
  String get solicitarEliminacion => 'Solicitar eliminación';

  @override
  String get opcionNoDisponible => 'Opción no disponible';

  @override
  String get entendido => 'Entendido';

  @override
  String get inicio => 'Inicio';

  @override
  String get perfil => 'Perfil';

  @override
  String get biblia => 'Biblia';

  @override
  String get eventos => 'Eventos';

  @override
  String get donaciones => 'Donaciones';

  @override
  String get solicitudes => 'Solicitudes';

  @override
  String get notificaciones => 'Notificaciones';

  @override
  String get configuracion => 'Configuración';

  @override
  String get ajustes => 'Ajustes';

  @override
  String get idiomaPreferido => 'Idioma preferido';

  @override
  String get seleccionarIdioma => 'Seleccionar Idioma';

  @override
  String get modoVisualizacion => 'Modo de visualización';

  @override
  String get claro => 'Claro';

  @override
  String get oscuro => 'Oscuro';

  @override
  String get sistema => 'Sistema';

  @override
  String get guardar => 'Guardar';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get cerrar => 'Cerrar';

  @override
  String get deseasSalirAtrio => '¿Deseas salir de Atrio?';

  @override
  String get presionaSalirCerrar =>
      'Presiona \"Salir\" para cerrar la aplicación.';

  @override
  String get salir => 'Salir';

  @override
  String get iglesia => 'Iglesia';

  @override
  String get explorar => 'Explorar';

  @override
  String get radio => 'Radio';

  @override
  String get miIglesia => 'Mi Iglesia';

  @override
  String get tocaParaCambiar => '· Toca para cambiar';

  @override
  String get sinIglesiaSeleccionada => 'Sin iglesia seleccionada';

  @override
  String get proyectosSolidarios => 'Proyectos\nsolidarios';

  @override
  String get tienda => 'Tienda';

  @override
  String get libros => 'Libros';

  @override
  String get videos => 'Videos';

  @override
  String get nuevoAviso => 'Nuevo aviso';

  @override
  String get cambioHorarioAviso => 'Cambio de horario · Miércoles, 7:00 p. m.';

  @override
  String get categoriaServicios => 'Servicios';

  @override
  String get inscripcionesAbiertas => 'Inscripciones abiertas';

  @override
  String get retiroAnualAviso => 'Retiro Anual 2026 · Cupos limitados';

  @override
  String get categoriaComunidad => 'Comunidad';

  @override
  String get accionSolidaria => 'Acción solidaria';

  @override
  String get campanaDonacionesAviso =>
      'Campaña \"Manos que Bendicen\" · Donaciones';

  @override
  String get anunciosYConciertos => 'ANUNCIOS & CONCIERTOS';

  @override
  String get cargandoNovedades => 'Cargando novedades...';

  @override
  String infoArtistaEnviada(String artista) {
    return 'Información sobre \"$artista\" enviada.';
  }

  @override
  String noSePudoAbrirMarcador(String telefono) {
    return 'No se pudo abrir el marcador con el número $telefono';
  }

  @override
  String get noSePudoAbrirNavegacion =>
      'No se pudo abrir la aplicación de navegación.';

  @override
  String noSePudoAbrirEnlace(String url) {
    return 'No se pudo abrir el enlace $url';
  }

  @override
  String get compartirUbicacion => 'Compartir ubicación';

  @override
  String get plusCodeCopiadoPregunta =>
      'El Plus Code ha sido copiado al portapapeles. ¿Deseas compartirlo directamente?';

  @override
  String plusCodeCopiadoSnack(String plusCode) {
    return 'Plus Code copiado: $plusCode';
  }

  @override
  String get correo => 'Correo';

  @override
  String get reintentar => 'Reintentar';

  @override
  String get cambiarDeIglesia => 'Cambiar de iglesia';

  @override
  String get exploraYSeleccionaComunidad =>
      'Explora y selecciona otra comunidad';

  @override
  String get llamar => 'Llamar';

  @override
  String get comoLlegar => 'Cómo llegar';

  @override
  String get sitioWeb => 'Sitio web';

  @override
  String get verAhora => 'Ver ahora';

  @override
  String get horariosDeServicio => 'Horarios de servicio';

  @override
  String get ubicacionYContacto => 'Ubicación y contacto';

  @override
  String get direccion => 'Dirección';

  @override
  String get telefono => 'Teléfono';

  @override
  String get avisos => 'Avisos';

  @override
  String get encuentraTuFeEn10Km => 'Encuentra tu Fe ideal en 10 km';

  @override
  String get buscarIglesiasPlaceholder => 'Ej. Iglesia cristiana, Bautista...';

  @override
  String get catolica => 'Católica';

  @override
  String get evangelica => 'Evangélica';

  @override
  String get pentecostal => 'Pentecostal';

  @override
  String get bautista => 'Bautista';

  @override
  String get adventista => 'Adventista';

  @override
  String get visualizaIglesiasEnMapa => 'Visualiza las iglesias en el Mapa';

  @override
  String get comunidadesSugeridas => 'Comunidades sugeridas';

  @override
  String get noSeEncontraronIglesias10km =>
      'No se encontraron iglesias a menos de 10 km.';

  @override
  String get gpsDesactivado =>
      'El GPS está desactivado. Por favor, enciéndelo.';

  @override
  String get permisosUbicacionDenegados => 'Permisos de ubicación denegados.';

  @override
  String get permisosUbicacionPermanentemente =>
      'Permisos de ubicación denegados permanentemente en tu dispositivo.';

  @override
  String get obteniendoUbicacionEspera =>
      'Obteniendo tu ubicación, por favor intenta en un momento...';

  @override
  String get errorCargarMapa =>
      '😕 ¡Ups! No se pudo cargar el Mapa\n\n📡 Revisa tu conexión a internet e inténtalo de nuevo';

  @override
  String get sinNombre => 'Sin nombre';

  @override
  String get comunidadCristiana => 'Comunidad cristiana';

  @override
  String aDistanciaKm(String distancia) {
    return 'A $distancia km';
  }

  @override
  String get emisorasCristianas => 'Emisoras Cristianas';

  @override
  String get buscarEmisorasPlaceholder =>
      'Buscar por nombre, denominación, ciudad...';

  @override
  String get todosLosPaises => 'Todos los países';

  @override
  String get otrosPaises => 'Otros países';

  @override
  String get todos => 'Todos';

  @override
  String get espanol => 'Español';

  @override
  String get ingles => 'Inglés';

  @override
  String mostrandoSoloFavoritas(String total) {
    return 'Mostrando solo favoritas ($total)';
  }

  @override
  String get verTodas => 'Ver todas';

  @override
  String sinFavoritasEnPais(String pais) {
    return 'No tienes emisoras favoritas guardadas en $pais.\n\nToca el botón de corazón arriba para ver todas las emisoras.';
  }

  @override
  String get sinFavoritasAun =>
      'No tienes emisoras favoritas guardadas todavía.\n\nToca el botón de corazón arriba para ver todas las emisoras.';

  @override
  String noEmisorasCoincidencia(String busqueda) {
    return 'No se encontraron emisoras que coincidan con \"$busqueda\".';
  }

  @override
  String noEmisorasDisponiblesPais(String pais) {
    return 'No se encontraron emisoras disponibles para $pais.';
  }

  @override
  String get verTodasLasEmisoras => 'Ver todas las emisoras';

  @override
  String get sintonizandoAudio => 'Sintonizando audio...';

  @override
  String enVivoConDenominacion(String denominacion, String frecuencia) {
    return 'En vivo · $denominacion ($frecuencia)';
  }

  @override
  String enVivoFrecuencia(String frecuencia) {
    return 'En vivo · $frecuencia';
  }

  @override
  String get emisora => 'Emisora';

  @override
  String get errorEmisoraNoDisponible =>
      'Error: La emisora no está disponible en este momento.';

  @override
  String get sinInternetSintonizar =>
      'No hay conexión a internet para sintonizar la emisora.';

  @override
  String get denominaciones => 'Denominaciones';

  @override
  String get todasLasDenominaciones => 'Todas';

  @override
  String get filtrarPorDenominacion => 'Filtrar por denominación';

  @override
  String get sinEmisorasDenominacion =>
      'No se encontraron emisoras para esta denominación.';

  @override
  String get denominacionOtras => 'Otras';

  @override
  String get cambiarTemaClaro => 'Cambiar a tema claro';

  @override
  String get cambiarTemaOscuro => 'Cambiar a tema oscuro';

  @override
  String get restablecerFiltros => 'Restablecer filtros';

  @override
  String get denominacionEvangelica => 'Evangélica';

  @override
  String get denominacionCatolica => 'Católica';

  @override
  String get denominacionPentecostal => 'Pentecostal';

  @override
  String get denominacionAdventista => 'Adventista';

  @override
  String get denominacionBautista => 'Bautista';

  @override
  String get denominacionReformada => 'Reformada';

  @override
  String get usuario => 'Usuario';

  @override
  String get miActividad => 'Mi actividad';

  @override
  String get cuenta => 'Cuenta';

  @override
  String get soporte => 'Soporte';

  @override
  String get misSolicitudes => 'Mis solicitudes';

  @override
  String get misDonaciones => 'Mis donaciones';

  @override
  String get misNotasDeLaBiblia => 'Mis notas de la Biblia';

  @override
  String get misDatos => 'Mis datos';

  @override
  String get ajustesDeLaApp => 'Ajustes de la app';

  @override
  String get ayudaYSoporte => 'Ayuda y soporte';

  @override
  String get terminosYPrivacidad => 'Términos y Privacidad';

  @override
  String get cerrarSesion => 'Cerrar sesión';

  @override
  String get misDatosDePerfil => 'Mis datos de perfil';

  @override
  String get nombreCompleto => 'Nombre completo';

  @override
  String get ingresaUnNombre => 'Ingresa un nombre';

  @override
  String get correoElectronico => 'Correo electrónico';

  @override
  String get ingresaUnCorreoValido => 'Ingresa un correo válido';

  @override
  String get telefonoCelular => 'Teléfono celular';

  @override
  String get iglesiaActual => 'Iglesia actual';

  @override
  String get helperCambiarIglesia =>
      'Para cambiarla usa la opción \"Cambiar de iglesia\"';

  @override
  String get guardarCambios => 'Guardar cambios';

  @override
  String get datosActualizadosCorrectamente =>
      'Datos actualizados correctamente';

  @override
  String get ingresaUnTelefonoValidoRd =>
      'Ingresa un celular válido de RD (10 dígitos: 809, 829 u 849)';

  @override
  String get helperTelefonoRd =>
      'Formato RD: 809, 829 u 849 + 7 dígitos (ej. 809-555-1234)';

  @override
  String get sugerenciasDominioCorreo => 'Completar dominio:';

  @override
  String get errorActualizarPerfil =>
      'No se pudieron actualizar tus datos en el servidor.';

  @override
  String get seguroDeseasCerrarSesion => '¿Seguro que deseas cerrar sesión?';

  @override
  String get eliminarCuenta => 'Eliminar cuenta';

  @override
  String get seguroEliminarCuenta =>
      '¿Estás seguro de que deseas eliminar tu cuenta y todos tus datos personales de ATRIO?';

  @override
  String get detalleEliminarCuenta =>
      'Esta acción es definitiva e irreversible. Se eliminarán permanentemente:\n• Tu perfil de usuario y vinculación comunitaria.\n• Todas tus notas personales de la Biblia y favoritos guardados.\n• Tu historial de solicitudes y aportes locales.\n• Se solicitará la desactivación de tu registro en el backend Odoo ERP.';

  @override
  String get eliminarDefinitivamente => 'Eliminar definitivamente';

  @override
  String get cuentaEliminadaExito =>
      'Tu cuenta y datos personales han sido eliminados satisfactoriamente.';

  @override
  String get errorEliminarCuenta =>
      'No se pudo eliminar la cuenta. Por favor, inténtalo de nuevo.';

  @override
  String get versionDeLaBiblia => 'Versión de la Biblia';

  @override
  String get noSePudoAbrirWhatsApp => 'No se pudo abrir WhatsApp.';

  @override
  String get buscarBibliaPlaceholder => 'Buscar versículo, palabra o frase...';

  @override
  String get buscar => 'Buscar';

  @override
  String get borrarTexto => 'Borrar texto';

  @override
  String buscandoEnVersion(String version) {
    return 'Buscando en $version...';
  }

  @override
  String get versiculoDelDia => 'Versículo del día';

  @override
  String get compartirVersiculo => 'Compartir versículo';

  @override
  String get errorCargarVersiculo => 'No se pudo cargar el versículo de hoy.';

  @override
  String get librosDeLaBiblia => 'Libros de la Biblia';

  @override
  String get antiguoYNuevoTestamento => 'Antiguo y Nuevo Testamento';

  @override
  String get continuarLeyendo => 'Continuar leyendo';

  @override
  String capituloNumero(String numero) {
    return 'Capítulo $numero';
  }

  @override
  String get escuchar => 'Escuchar';

  @override
  String get escuchaLaBibliaNarrada => 'Escucha la Biblia narrada';

  @override
  String get favoritos => 'Favoritos';

  @override
  String get pasajeGuardado => '1 pasaje guardado';

  @override
  String pasajesGuardados(String total) {
    return '$total pasajes guardados';
  }

  @override
  String get misNotas => 'Mis notas';

  @override
  String get notaSingular => '1 nota';

  @override
  String notasPlural(String total) {
    return '$total notas';
  }

  @override
  String noVersiculosEncontrados(String consulta) {
    return 'No se encontraron versículos para:\n\"$consulta\"';
  }

  @override
  String get pruebaPalabrasClave =>
      'Prueba usando palabras clave más generales o revisa la ortografía.';

  @override
  String versiculosEncontrados(String total) {
    return '$total versículos encontrados';
  }

  @override
  String get cerrarBusqueda => 'Cerrar búsqueda';

  @override
  String get buscarEventosPlaceholder =>
      'Buscar eventos, expositores o lugares...';

  @override
  String get categorias => 'Categorías';

  @override
  String get categoriaTodos => 'Todos';

  @override
  String get categoriaLiderazgo => 'Liderazgo';

  @override
  String get categoriaAdoracion => 'Adoración';

  @override
  String get categoriaJovenes => 'Jóvenes';

  @override
  String get categoriaFamilias => 'Familias';

  @override
  String get explorarEventos => 'Explorar eventos';

  @override
  String get verTodos => 'Ver todos';

  @override
  String get noEventosEnCategoria =>
      'No se encontraron eventos en esta categoría';

  @override
  String get proximosEnAgenda => 'Próximos en agenda';

  @override
  String get mostrandoCalendarioCompleto =>
      'Mostrando calendario completo de actividades...';

  @override
  String get verCalendario => 'Ver calendario';

  @override
  String get buscarPorFecha => 'Buscar por fecha';

  @override
  String get buscarEventosPorFechaTitulo => 'BUSCAR EVENTOS POR FECHA';

  @override
  String eventosFechaEncabezado(String fecha) {
    return 'Eventos: $fecha';
  }

  @override
  String get noEventosParaFecha => 'No hay eventos para la fecha seleccionada';

  @override
  String get mostrarTodosLosEventos => 'Mostrar todos los eventos';

  @override
  String get destacadoMayus => 'DESTACADO';

  @override
  String get inscribirmeAhora => 'Inscribirme ahora';

  @override
  String get cancelarInscripcion => 'Cancelar inscripción';

  @override
  String get rolAdministradorIglesia => 'Administrador de Iglesia';

  @override
  String get rolSuperAdmin => 'Super Administrador';

  @override
  String get rolMiembro => 'Miembro Activo';

  @override
  String get rolUsuario => 'Usuario';

  @override
  String get modoSoloLectura => 'Solo lectura';

  @override
  String get administracionPastoral => 'Administración Pastoral';

  @override
  String get gestionAvisos => 'Avisos congregacionales';

  @override
  String get gestionGrupos => 'Audiencias y grupos';

  @override
  String get accionRestringidaSoloLectura =>
      'Acción no disponible en modo solo lectura';

  @override
  String get permisoRequerido => 'Requiere permisos de administrador';

  @override
  String get moderacionPeticiones => 'Moderación de peticiones';

  @override
  String get metricasComunidad => 'Estadísticas de comunidad';

  @override
  String get publicarAviso => 'Publicar aviso';

  @override
  String get tituloAviso => 'Título del aviso';

  @override
  String get contenidoAviso => 'Contenido del aviso';

  @override
  String get fijarAviso => 'Fijar al inicio';

  @override
  String get seleccionarAudiencia => 'Audiencia / Grupo';

  @override
  String get todasLasAudiencias => 'Toda la congregación';

  @override
  String get publicar => 'Publicar';

  @override
  String get avisoPublicadoExito => 'Aviso publicado con éxito';

  @override
  String get campoRequerido => 'Este campo es requerido';

  @override
  String get errorPublicarAviso => 'No fue posible publicar el aviso';

  @override
  String get peticionesPendientes => 'Peticiones pendientes';

  @override
  String get aprobar => 'Aprobar';

  @override
  String get rechazar => 'Rechazar';

  @override
  String get peticionAprobada => 'Petición aprobada';

  @override
  String get peticionRechazada => 'Petición rechazada';

  @override
  String get totalMiembros => 'Total de miembros';

  @override
  String get nuevosMiembrosMes => 'Nuevos miembros este mes';

  @override
  String get totalOfrendas => 'Ofrendas registradas';

  @override
  String get inscripcionesEventos => 'Inscripciones a eventos';

  @override
  String get sinPeticionesPendientes =>
      'No hay peticiones pendientes de moderación';

  @override
  String get sinAvisosActivos => 'No hay avisos congregacionales publicados';

  @override
  String get motivoRechazoOpcional => 'Motivo opcional de rechazo';

  @override
  String get bannerModoSoloLectura =>
      'Modo de solo lectura activado. Las funciones de publicación y registro están deshabilitadas.';

  @override
  String get avisoModeracionOracion =>
      'Nota pastoral: Tu petición de oración será revisada por el equipo pastoral antes de ser visible en la congregación.';

  @override
  String get iglesiaRequeridaParaSolicitud =>
      'Debes tener una iglesia asignada para enviar solicitudes o peticiones pastorales.';

  @override
  String get seleccionarIglesiaAccion => 'Seleccionar iglesia';

  @override
  String get solicitudRequiereSesion =>
      'Debes iniciar sesión con tu cuenta para enviar solicitudes o peticiones pastorales a tu congregación.';

  @override
  String get solicitudRequiereMembresia =>
      'Tu cuenta está pendiente de asignación o aprobación de membresía por parte de tu congregación para enviar solicitudes.';

  @override
  String get donacionRequiereSesion =>
      'Debes iniciar sesión con una cuenta de miembro para realizar donaciones y ofrendas.';

  @override
  String get donacionRequiereMembresia =>
      'Tu cuenta está registrada pero aún está pendiente de asignación o aprobación de membresía por parte de tu congregación. Solo miembros activos pueden realizar donaciones.';

  @override
  String get donacionRequiereIglesia =>
      'Debes pertenecer a una congregación asignada para realizar donaciones.';

  @override
  String get inicioSesionRequerido => 'Inicio de sesión requerido';

  @override
  String get tiendaRequiereSesion =>
      'Debes iniciar sesión con tu cuenta para agregar productos y realizar compras en la tienda.';

  @override
  String get librosRequiereSesion =>
      'Debes iniciar sesión con tu cuenta para leer o escuchar libros de la biblioteca.';

  @override
  String get proyectoRequiereSesion =>
      'Debes iniciar sesión con tu cuenta para colaborar y aportar a proyectos solidarios.';

  @override
  String get sesionRequeridaGenerica =>
      'Debes iniciar sesión con tu cuenta para acceder a esta función.';

  @override
  String get membresiaPendiente => 'Membresía pendiente de aprobación';

  @override
  String get iniciarSesion => 'Iniciar sesión';

  @override
  String get modoInvitado => 'Modo invitado';

  @override
  String get usuarioInvitado => 'Usuario invitado';

  @override
  String get perfilInvitadoDesc =>
      'Estás navegando en modo invitado. Inicia sesión para acceder a tu historial, peticiones y donaciones.';

  @override
  String get sinSolicitudesRegistradas => 'No tienes solicitudes registradas';

  @override
  String get solicitudesInvitadoDesc =>
      'En modo invitado no se registran ni muestran solicitudes. Inicia sesión para crear peticiones y darles seguimiento.';

  @override
  String get sinDonacionesRegistradas => 'No tienes donaciones registradas';

  @override
  String get donacionesInvitadoDesc =>
      'En modo invitado no se registran aportes ni historial. Inicia sesión para colaborar y consultar tus donaciones.';

  @override
  String eventoAnadidoACalendario(String titulo) {
    return 'Evento \"$titulo\" añadido a tu calendario.';
  }

  @override
  String get anadirACalendario => 'Añadir a calendario';

  @override
  String get miActividadAgendada => 'Mi actividad agendada';

  @override
  String porcentajeOcupacion(int porcentaje) {
    return '$porcentaje% ocupación';
  }

  @override
  String get disponibilidadCupos => 'Disponibilidad de cupos';

  @override
  String get detallesDelEvento => 'Detalles del evento';

  @override
  String inscripcionConfirmada(String titulo) {
    return 'Inscripción confirmada para \"$titulo\". ¡Te esperamos!';
  }

  @override
  String get yaEstasInscrito => 'Ya estás inscrito';

  @override
  String eventoAgregadoAgendaLocal(String titulo) {
    return 'Evento \"$titulo\" agregado a tu agenda local.';
  }

  @override
  String get mensajeWhatsAppAyuda => 'Hola, necesito ayuda con la app ATRIO.';

  @override
  String get errorAbrirWhatsAppDispositivo =>
      'No se pudo abrir WhatsApp en este dispositivo.';

  @override
  String get errorAbrirWhatsApp =>
      'Ocurrió un error al intentar abrir WhatsApp.';

  @override
  String get asuntoCorreoSoporte => 'Soporte - App ATRIO';

  @override
  String get cuerpoCorreoSoporte =>
      'Describe aquí tu consulta o inconveniente:\n\n---\nVersión de la app: 1.0.0';

  @override
  String get errorNoClienteCorreo =>
      'No se encontró un cliente de correo configurado.';

  @override
  String get errorAbrirCorreo =>
      'Ocurrió un error al intentar abrir el correo.';

  @override
  String get modoClaroSuave => 'Modo Claro Suave';

  @override
  String get modoLecturaNocturna => 'Modo Lectura Nocturna';

  @override
  String get modoPapiroCalido => 'Modo Papiro Cálido';

  @override
  String get ajustesDeLectura => 'Ajustes de lectura';

  @override
  String get tamanoDeLetra => 'Tamaño de letra';

  @override
  String get tipoDeFuente => 'Tipo de fuente';

  @override
  String get modoDeLectura => 'Modo de lectura';

  @override
  String get papiro => 'Papiro';

  @override
  String get noche => 'Noche';

  @override
  String get cambiarTonoLecturaTooltip => 'Cambiar tono de lectura';

  @override
  String get comoPodemosAyudarte => '¿Cómo podemos ayudarte?';

  @override
  String get descripcionAyudaSoporte =>
      'Encuentra respuestas rápidas o comunícate directamente con nuestro equipo de asistencia técnica de ATRIO.';

  @override
  String get canalesDeAtencion => 'Canales de atención';

  @override
  String get chatDirecto => 'Chat directo';

  @override
  String get preguntasFrecuentes => 'Preguntas frecuentes';

  @override
  String get faq1Pregunta =>
      '¿Cómo realizar una ofrenda o donación a mi iglesia?';

  @override
  String get faq1Respuesta =>
      'Accede a la sección \"Mis donaciones\" desde tu perfil o pulsa el botón \"Ofrendar / Aportar\" en la pantalla de tu iglesia. Podrás seleccionar el proyecto solidario, ingresar el monto y proceder con total seguridad.';

  @override
  String get faq2Pregunta =>
      '¿Cómo enviar y consultar el estado de mis solicitudes pastorales?';

  @override
  String get faq2Respuesta =>
      'Dirígete a la sección \"Mis solicitudes\" en tu perfil o desde el menú de tu iglesia. Allí podrás enviar peticiones de oración, consejería o apoyo social y verificar el seguimiento de respuesta de tu comunidad.';

  @override
  String get faq3Pregunta =>
      '¿Dónde puedo explorar iglesias cercanas y verlas en el mapa?';

  @override
  String get faq3Respuesta =>
      'Desde la pantalla principal pulsa sobre \"Explorar Iglesias\" o el mapa interactivo. Podrás filtrar por tradición cristiana, conocer horarios de servicios, pastores encargados y obtener la ruta en el mapa.';

  @override
  String get faq4Pregunta =>
      '¿Puedo leer la Biblia y guardar notas o favoritos sin conexión?';

  @override
  String get faq4Respuesta =>
      '¡Sí! El texto bíblico, tus notas de estudio y los versículos destacados quedan almacenados de manera segura y local en tu dispositivo mediante SQLite para que los disfrutes en todo momento.';

  @override
  String get faq5Pregunta =>
      '¿Cómo actualizar mis datos de perfil o cambiar de iglesia?';

  @override
  String get faq5Respuesta =>
      'En la pestaña Perfil, presiona \"Mis datos\" o el botón de edición para actualizar tu nombre, correo o teléfono celular. Si deseas afiliarte a otra comunidad, pulsa \"Cambiar de iglesia\".';

  @override
  String atrioVersion(String version) {
    return 'ATRIO · Versión $version';
  }

  @override
  String get todosLosDerechosReservados => 'Todos los derechos reservados';

  @override
  String get reportarConCapturaPantalla => 'Reportar con captura de pantalla';

  @override
  String get reportarConCapturaPantallaDesc =>
      'Dibuja y envíanos sugerencias o errores técnicos.';

  @override
  String get tiposDeSolicitud => 'Tipos de solicitud';

  @override
  String get peticionDeOracion => 'Petición de oración';

  @override
  String get orientacionPastoral => 'Orientación pastoral';

  @override
  String get consejeriaFamiliar => 'Consejería familiar';

  @override
  String get visitaAEnfermos => 'Visita a enfermos';

  @override
  String get ayudaComunitaria => 'Ayuda comunitaria';

  @override
  String get otraSolicitud => 'Otra solicitud';

  @override
  String get volver => 'Volver';

  @override
  String get comunidadVerificada => 'Comunidad verificada';

  @override
  String get diezmo => 'Diezmo';

  @override
  String get ofrenda => 'Ofrenda';

  @override
  String get campanaEspecial => 'Campaña especial';

  @override
  String get otroAporte => 'Otro aporte';

  @override
  String get historialYRecibos => 'Historial y recibos';

  @override
  String get proyectosSolidariosTitulo => 'Proyectos solidarios';

  @override
  String get lemaProyectosSolidarios => 'Juntos podemos transformar vidas';

  @override
  String get noHayDatosDisponibles => 'No hay datos disponibles';

  @override
  String get masCampanas => 'Más campañas';

  @override
  String get metaPrefijo => 'Meta:';

  @override
  String get deMonto => 'de';

  @override
  String porcentajeAlcanzado(String porcentaje) {
    return '$porcentaje% alcanzado';
  }

  @override
  String diasRestantes(String dias) {
    return '$dias días restantes';
  }

  @override
  String carritoCantidadProductos(String cantidad) {
    return 'Tienes $cantidad productos en tu carrito de compras';
  }

  @override
  String get buscarProductosPlaceholder =>
      'Buscar biblias, libros o regalos...';

  @override
  String get categoriaBiblias => 'Biblias';

  @override
  String get categoriaLibros => 'Libros';

  @override
  String get categoriaRegalos => 'Regalos';

  @override
  String get recursosParaCrecerEnTuFe => 'Recursos para\ncrecer en tu fe';

  @override
  String get verDestacados => 'Ver destacados';

  @override
  String get catalogoDeProductos => 'Catálogo de productos';

  @override
  String get noSeEncontraronProductosCategoria =>
      'No se encontraron productos en esta categoría';

  @override
  String get entregaORetiro => 'Entrega o retiro';

  @override
  String get envioADomicilio => 'Envío a domicilio';

  @override
  String get retiroEnIglesia => 'Retiro en iglesia';

  @override
  String unidadesEnInventario(String cantidad) {
    return '$cantidad unidades en inventario';
  }

  @override
  String get detallesDelProducto => 'Detalles del producto';

  @override
  String productoAgregadoAlCarrito(String nombre) {
    return '¡\"$nombre\" agregado al carrito!';
  }

  @override
  String agregarAlCarritoConPrecio(String precio) {
    return 'Agregar al carrito · $precio';
  }

  @override
  String get buscarLibrosPlaceholder => 'Buscar libros o autores...';

  @override
  String get categoriaVidaCristiana => 'Vida cristiana';

  @override
  String get categoriaCrecimiento => 'Crecimiento';

  @override
  String get explorarLibros => 'Explorar libros';

  @override
  String get noSeEncontraronLibrosCategoria =>
      'No se encontraron libros en esta categoría';

  @override
  String get leerAhora => 'Leer ahora';

  @override
  String get escucharMuestra => 'Escuchar muestra';

  @override
  String reproduciendoMuestra(String titulo) {
    return 'Reproduciendo muestra de \"$titulo\"...';
  }

  @override
  String totalPaginas(String paginas) {
    return '$paginas páginas';
  }

  @override
  String porcentajeLeido(String porcentaje) {
    return '$porcentaje% leído';
  }

  @override
  String get sinopsis => 'Sinopsis';

  @override
  String abriendoLibro(String titulo) {
    return 'Abriendo \"$titulo\"...';
  }

  @override
  String get videosYTransmisiones => 'Videos y transmisiones';

  @override
  String get buscarVideosPlaceholder => 'Buscar prédicas, canales o temas...';

  @override
  String get enVivoBadge => 'EN VIVO';

  @override
  String get categoriaEnVivo => 'En vivo';

  @override
  String get categoriaPredicas => 'Prédicas';

  @override
  String get categoriaEstudios => 'Estudios';

  @override
  String get categoriaMusica => 'Música';

  @override
  String get noSeEncontraronVideosCategoria =>
      'No se encontraron videos en esta categoría';

  @override
  String get descripcion => 'Descripción';

  @override
  String conectandoTransmision(String titulo) {
    return 'Conectando a transmisión \"$titulo\"...';
  }

  @override
  String reproduciendoVideo(String titulo) {
    return 'Reproduciendo \"$titulo\"...';
  }

  @override
  String get verTransmisionEnVivo => 'Ver transmisión en vivo';

  @override
  String get reproducirAhora => 'Reproducir ahora';

  @override
  String enlaceCopiadoPortapapeles(String titulo) {
    return 'Enlace de \"$titulo\" copiado al portapapeles';
  }

  @override
  String get filtrarPorNombreDeLibro => 'Filtrar por nombre de libro...';

  @override
  String get antiguoTestamento => 'Antiguo Testamento';

  @override
  String get nuevoTestamento => 'Nuevo Testamento';

  @override
  String get noSeEncontraronLibros => 'No se encontraron libros';

  @override
  String get unCapitulo => '1 capítulo';

  @override
  String totalCapitulos(String total) {
    return '$total capítulos';
  }

  @override
  String get libroGenesis => 'Génesis';

  @override
  String get libroExodo => 'Éxodo';

  @override
  String get libroLevitico => 'Levítico';

  @override
  String get libroNumeros => 'Números';

  @override
  String get libroDeuteronomio => 'Deuteronomio';

  @override
  String get libroJosue => 'Josué';

  @override
  String get libroJueces => 'Jueces';

  @override
  String get libroRut => 'Rut';

  @override
  String get libro1Samuel => '1 Samuel';

  @override
  String get libro2Samuel => '2 Samuel';

  @override
  String get libro1Reyes => '1 Reyes';

  @override
  String get libro2Reyes => '2 Reyes';

  @override
  String get libro1Cronicas => '1 Crónicas';

  @override
  String get libro2Cronicas => '2 Crónicas';

  @override
  String get libroEsdras => 'Esdras';

  @override
  String get libroNehemias => 'Nehemías';

  @override
  String get libroEster => 'Ester';

  @override
  String get libroJob => 'Job';

  @override
  String get libroSalmos => 'Salmos';

  @override
  String get libroProverbios => 'Proverbios';

  @override
  String get libroEclesiastes => 'Eclesiastés';

  @override
  String get libroCantares => 'Cantares';

  @override
  String get libroIsaias => 'Isaías';

  @override
  String get libroJeremias => 'Jeremías';

  @override
  String get libroLamentaciones => 'Lamentaciones';

  @override
  String get libroEzequiel => 'Ezequiel';

  @override
  String get libroDaniel => 'Daniel';

  @override
  String get libroOseas => 'Oseas';

  @override
  String get libroJoel => 'Joel';

  @override
  String get libroAmos => 'Amós';

  @override
  String get libroAbdias => 'Abdías';

  @override
  String get libroJonas => 'Jonás';

  @override
  String get libroMiqueas => 'Miqueas';

  @override
  String get libroNahum => 'Nahúm';

  @override
  String get libroHabacuc => 'Habacuc';

  @override
  String get libroSofonias => 'Sofonías';

  @override
  String get libroHageo => 'Hageo';

  @override
  String get libroZacarias => 'Zacarías';

  @override
  String get libroMalaquias => 'Malaquías';

  @override
  String get libroMateo => 'Mateo';

  @override
  String get libroMarcos => 'Marcos';

  @override
  String get libroLucas => 'Lucas';

  @override
  String get libroJuan => 'Juan';

  @override
  String get libroHechos => 'Hechos';

  @override
  String get libroRomanos => 'Romanos';

  @override
  String get libro1Corintios => '1 Corintios';

  @override
  String get libro2Corintios => '2 Corintios';

  @override
  String get libroGalatas => 'Gálatas';

  @override
  String get libroEfesios => 'Efesios';

  @override
  String get libroFilipenses => 'Filipenses';

  @override
  String get libroColosenses => 'Colosenses';

  @override
  String get libro1Tesalonicenses => '1 Tesalonicenses';

  @override
  String get libro2Tesalonicenses => '2 Tesalonicenses';

  @override
  String get libro1Timoteo => '1 Timoteo';

  @override
  String get libro2Timoteo => '2 Timoteo';

  @override
  String get libroTito => 'Tito';

  @override
  String get libroFilemon => 'Filemón';

  @override
  String get libroHebreos => 'Hebreos';

  @override
  String get libroSantiago => 'Santiago';

  @override
  String get libro1Pedro => '1 Pedro';

  @override
  String get libro2Pedro => '2 Pedro';

  @override
  String get libro1Juan => '1 Juan';

  @override
  String get libro2Juan => '2 Juan';

  @override
  String get libro3Juan => '3 Juan';

  @override
  String get libroJudas => 'Judas';

  @override
  String get libroApocalipsis => 'Apocalipsis';

  @override
  String get capitulosTab => 'Capítulos';

  @override
  String get informacionTab => 'Información';

  @override
  String get acercaDelLibro => 'Acerca del libro';

  @override
  String get errorCargarInfoLibro =>
      'No se pudo cargar la información del libro.';

  @override
  String get escucharBiblia => 'Escuchar Biblia';

  @override
  String get sinInternetAudio =>
      'No hay conexión a internet para reproducir el audio.';

  @override
  String audioDramatizadoProximamente(String nombre) {
    return 'El audio dramatizado de $nombre estará disponible próximamente.';
  }

  @override
  String finLecturaAudio(String libro, String capitulo) {
    return 'Fin de la lectura de $libro $capitulo';
  }

  @override
  String audioCapituloTitulo(String libro, String capitulo) {
    return '$libro $capitulo (Audio)';
  }

  @override
  String get eliminadoDeFavoritos => 'Eliminado de favoritos';

  @override
  String get sinFavoritos => 'Sin favoritos';

  @override
  String get sinFavoritosDesc =>
      'Toca el ícono de marcador en cualquier capítulo para guardarlo aquí y acceder rápidamente.';

  @override
  String guardadoEl(String fecha) {
    return 'Guardado el $fecha';
  }

  @override
  String get desdeFavoritos => 'Desde Favoritos';

  @override
  String get eliminarNotaTitulo => 'Eliminar nota';

  @override
  String get seguroEliminarNota =>
      '¿Estás seguro de que deseas eliminar esta nota de forma permanente?';

  @override
  String get eliminar => 'Eliminar';

  @override
  String get notaEliminadaCorrectamente => 'Nota eliminada correctamente';

  @override
  String get aunNoTienesNotas => 'Aún no tienes notas';

  @override
  String get aunNoTienesNotasDesc =>
      'Tus reflexiones y apuntes bíblicos aparecerán aquí. Abre cualquier capítulo y toca el ícono de Nota para empezar.';

  @override
  String get nuevaSolicitud => 'Nueva solicitud';

  @override
  String get tipoSolicitudLabel => 'Tipo de solicitud';

  @override
  String get seleccionaUnaOpcion => 'Selecciona una opción';

  @override
  String get asunto => 'Asunto';

  @override
  String get asuntoPlaceholder => 'Escribe un asunto breve';

  @override
  String get asuntoObligatorio => 'El asunto es obligatorio';

  @override
  String get describeComoAyudarte => 'Describe cómo podemos ayudarte';

  @override
  String get descripcionObligatoria => 'La descripción es obligatoria';

  @override
  String get detallesSolicitudPlaceholder =>
      'Cuéntanos los detalles de tu solicitud';

  @override
  String get telefonoObligatorio => 'El teléfono es obligatorio';

  @override
  String get telefonoInvalido => 'Ingresa un número de teléfono válido';

  @override
  String get solicitudPrivada => 'Solicitud privada';

  @override
  String get solicitudPrivadaDesc => 'Solo el equipo pastoral podrá verla';

  @override
  String get general => 'General';

  @override
  String get completaCamposObligatorios =>
      'Por favor completa todos los campos obligatorios.';

  @override
  String get enviarSolicitud => 'Enviar Solicitud';

  @override
  String get realizaTuAporte => 'Realiza tu aporte';

  @override
  String get errorCargarDatos => 'Error al cargar datos';

  @override
  String get tipoDonacion => 'Tipo de donación';

  @override
  String get seleccionaElMonto => 'Selecciona el monto';

  @override
  String get otroMonto => 'Otro monto';

  @override
  String get frecuencia => 'Frecuencia';

  @override
  String get frecuenciaUnaSolaVez => 'Una sola vez';

  @override
  String get frecuenciaMensual => 'Mensual';

  @override
  String get metodoDePago => 'Método de pago';

  @override
  String get transferencia => 'Transferencia';

  @override
  String get donacionAnonima => 'Donación anónima';

  @override
  String get donacionAnonimaDesc =>
      'Tu nombre no será visible en los listados.';

  @override
  String get continuarDeFormaSegura => 'Continuar de forma segura';

  @override
  String get cuentaCopiadaPortapapeles => '¡Cuenta copiada al portapapeles!';

  @override
  String get metodosTitulo => 'MÉTODOS';

  @override
  String get dePagoTitulo => 'de pago';

  @override
  String get viaTransferencia => 'VÍA TRANSFERENCIA';

  @override
  String get aceptamosTransferenciasDesc =>
      'Aceptamos transferencias bancarias desde\ncualquier banco de la República Dominicana.';

  @override
  String get tuPagoEstaSeguro => 'TU PAGO ESTÁ SEGURO';

  @override
  String get tuPagoSeguroDesc =>
      'Confianza, rapidez y seguridad en cada transacción.';

  @override
  String get revisaTuDonacion => 'Revisa tu donación';

  @override
  String get resumenDeTuDonacion => 'Resumen de tu donación';

  @override
  String get para => 'Para';

  @override
  String get concepto => 'Concepto';

  @override
  String get monto => 'Monto';

  @override
  String get tuDonacionEsSegura => 'Tu donación es segura';

  @override
  String get conexionCifradaProteccion =>
      'Usamos conexión cifrada para proteger\ntu información y tu aporte.';

  @override
  String get confirmarDonacion => 'Confirmar donación';

  @override
  String get confirmarTransaccion => 'Confirmar Transacción';

  @override
  String get transaccionValidaraOdoo =>
      'La transacción se validará mediante la pasarela segura de Odoo.';

  @override
  String get totalAProcesar => 'Total a procesar';

  @override
  String get pagarYValidar => 'Pagar y Validar';

  @override
  String get validandoConOdoo => 'Validando con Odoo...';

  @override
  String get registrandoOrdenConfirmandoPago =>
      'Estamos registrando tu orden y confirmando el pago.';

  @override
  String get aporteExitoso => '¡Aporte Exitoso!';

  @override
  String referenciaOdoo(String orden) {
    return 'Referencia Odoo: $orden';
  }

  @override
  String get contribucionValidadaRecibo =>
      'Tu contribución ha sido validada y el recibo digital fue enviado a tu correo.';

  @override
  String get finalizar => 'Finalizar';

  @override
  String get realizarUnAporte => 'Realizar un aporte';

  @override
  String get cuantoDeseasAportar => '¿Cuánto deseas aportar?';

  @override
  String get mensajeDeApoyo => 'Mensaje de apoyo';

  @override
  String get escribeMensajeOpcional => 'Escribe un mensaje opcional...';

  @override
  String get mostrarAporteAnonimo => 'Mostrar mi aporte como anónimo';

  @override
  String get continuarConElAporte => 'Continuar con el aporte';

  @override
  String get proyectoTag => 'PROYECTO';

  @override
  String conceptoProyecto(String titulo) {
    return 'Proyecto: $titulo';
  }

  @override
  String get estadoProgramada => 'Programada';

  @override
  String get estadoRecibida => 'Recibida';

  @override
  String get estadoEnRevision => 'En revisión';

  @override
  String get estadoConfirmada => 'Confirmada';

  @override
  String get estadoEnProceso => 'En proceso';

  @override
  String get fechaMartesHora => 'Martes · 4:00 p. m.';

  @override
  String get fechaJuevesHora => 'Jueves · 5:30 p. m.';

  @override
  String get fechaViernesHora => 'Viernes · 10:00 a. m.';

  @override
  String get detalleOrientacionPastoral =>
      'Cita de acompañamiento espiritual y orientación pastoral presencial con el pastor titular.';

  @override
  String get detallePeticionOracion =>
      'Petición de intercesión por pronta recuperación de salud y bienestar familiar en el culto de oración.';

  @override
  String get detalleAyudaComunitaria =>
      'Solicitud de canasta de alimentos básicos y apoyo solidario para una familia en situación de necesidad.';

  @override
  String get detalleConsejeriaFamiliar =>
      'Sesión de consejería familiar y diálogo guiado por el equipo ministerial de la iglesia.';

  @override
  String get detalleVisitaEnfermos =>
      'Visita domiciliaria del equipo de visitación pastoral para ministración y oración por sanidad.';

  @override
  String idOdoo(String id) {
    return 'ID Odoo: $id';
  }

  @override
  String get detalleDeLaSolicitud => 'Detalle de la solicitud:';

  @override
  String get solicitudRegistradaAsignada =>
      'Solicitud registrada y asignada al equipo ministerial.';

  @override
  String get estadoCompletada => 'Completada';

  @override
  String get fechaDiezmoMock => '15 Oct 2026 · 10:30 a. m.';

  @override
  String get metodoTarjetaDebitoVisa => 'Tarjeta de débito (Visa)';

  @override
  String get destinoFondoGeneralMinisterial => 'Fondo General Ministerial';

  @override
  String get detalleDiezmoMock =>
      'Aporte de diezmo mensual para el sostenimiento del templo y ministerio pastoral.';

  @override
  String get fechaOfrendaMock => '08 Oct 2026 · 7:15 p. m.';

  @override
  String get metodoTransferenciaACH => 'Transferencia ACH';

  @override
  String get destinoCultoAdoracionDominical => 'Culto de Adoración Dominical';

  @override
  String get detalleOfrendaMock =>
      'Ofrenda voluntaria de gratitud y adoración durante el servicio de alabanza.';

  @override
  String get fechaCampanaMock => '28 Sep 2026 · 4:20 p. m.';

  @override
  String get metodoTarjetaCreditoMastercard =>
      'Tarjeta de crédito (Mastercard)';

  @override
  String get destinoCampanaMock => 'Campaña \"Construyendo Esperanza 2026\"';

  @override
  String get detalleCampanaMock =>
      'Aporte especial voluntario destinado a las obras de remodelación y mantenimiento del templo.';

  @override
  String get fechaAyudaMock => '14 Sep 2026 · 11:00 a. m.';

  @override
  String get metodoPayPalSaldoDigital => 'PayPal / Saldo digital';

  @override
  String get destinoProgramaManosQueBendicen =>
      'Programa \"Manos que Bendicen\"';

  @override
  String get detalleAyudaMock =>
      'Donación benéfica para canastas de alimentos básicos y medicinas para familias vulnerables.';

  @override
  String get nuevaDonacion => 'Nueva donación';

  @override
  String get montoAportado => 'Monto aportado:';

  @override
  String get fechaYHora => 'Fecha y hora:';

  @override
  String get metodo => 'Método:';

  @override
  String get destino => 'Destino:';

  @override
  String get detalleDelAporte => 'Detalle del aporte:';

  @override
  String get aporteVoluntarioRegistrado =>
      'Aporte voluntario registrado en ATRIO.';

  @override
  String get errorGuardarSeleccionLocal =>
      'No se pudo guardar la selección localmente.';

  @override
  String get queremosConocerte => 'Queremos conocerte';

  @override
  String get conCualTradicionTeIdentificas =>
      '¿Con cuál tradición de fe te identificas?';

  @override
  String get continuar => 'Continuar';

  @override
  String get noDenominacional => 'No denominacional';

  @override
  String get otra => 'Otra';

  @override
  String get prefieroIndicarloDespues => 'Prefiero indicarlo después';

  @override
  String get gpsDesactivadoMensaje =>
      'El GPS está desactivado. Actívalo para encontrar iglesias cercanas a ti.';

  @override
  String get permisoUbicacionNoConcedido =>
      'Permiso de ubicación no concedido. Se mostrará ubicación predeterminada.';

  @override
  String get permisosUbicacionDenegadosPermanentemente =>
      'Permisos de ubicación denegados permanentemente en los ajustes.';

  @override
  String errorServidorCodigo(int codigo) {
    return 'Error del servidor: $codigo';
  }

  @override
  String noSeEncontraronIglesiasCercanas(String query) {
    return 'No se encontraron iglesias cercanas para \"$query\".';
  }

  @override
  String get errorConexionInternet =>
      'Error de conexión. Verifica tu internet.';

  @override
  String get ubicacionExacta => 'Ubicación exacta';

  @override
  String get seleccionaTuIglesia => 'Selecciona tu iglesia';

  @override
  String get buscarIglesiaPlaceholder => 'Buscar iglesia o denominación...';

  @override
  String get abiertoAhora => 'Abierto ahora';

  @override
  String get cerrado => 'Cerrado';

  @override
  String get seleccionarIglesia => 'Seleccionar iglesia';

  @override
  String get codigoPlusNoDisponible => 'Código Plus no disponible';

  @override
  String get distanciaAproximadaDefault => 'A 1.8 km';

  @override
  String get servicioDeBienvenida => 'Servicio de Bienvenida';

  @override
  String get diaHoraDomingo10am => 'Domingo · 10:00 a. m.';

  @override
  String get estadoCerradoAbreDomingo => 'Cerrado · Abre a las 10 a.m. del dom';

  @override
  String get diaDomingo => 'Domingo';

  @override
  String get cultoDominical10am => '10:00 a. m. · Culto Dominical';

  @override
  String get diaMiercoles => 'Miércoles';

  @override
  String get estudioBiblico730pm => '7:30 p. m. · Estudio Bíblico';

  @override
  String get bienvenidoNuevaComunidad => '¡Bienvenido a tu nueva comunidad!';

  @override
  String get descripcionRegistroIglesia =>
      'Te has registrado correctamente en esta iglesia a través de Atrio.';

  @override
  String get filtroTodas => 'Todas';

  @override
  String get filtroNoLeidas => 'No leídas';

  @override
  String get categoriaEventos => 'Eventos';

  @override
  String get notiHorarioServicioTitulo => 'Cambio de horario de servicio';

  @override
  String get notiHorarioServicioResumen =>
      'Miércoles de Oración · 7:00 p. m. en el Templo Principal.';

  @override
  String get notiHorarioServicioCuerpo =>
      'Estimada congregación: Por motivos de la jornada pastoral y preparación para las actividades del mes, nuestro servicio de intercesión y estudio bíblico de este miércoles se adelantará 30 minutos, iniciando a las 7:00 p. m. Te invitamos a llegar temprano con tu familia.';

  @override
  String get notiRetiroTitulo => 'Inscripciones abiertas: Retiro 2026';

  @override
  String get notiRetiroResumen =>
      'Cupos limitados disponibles para jóvenes y familias.';

  @override
  String get notiRetiroCuerpo =>
      '¡Ya puedes apartar tu lugar! Se han abierto formalmente los registros para el Retiro Anual \"Vida & Fe 2026\" en el Campamento Los Pinos. Puedes realizar tu inscripción directamente desde la sección de Eventos en la app.';

  @override
  String get notiCampanaTitulo => 'Campaña solidaria \"Manos que Bendicen\"';

  @override
  String get notiCampanaResumen =>
      'Recepción de víveres y donaciones este fin de semana.';

  @override
  String get notiCampanaCuerpo =>
      'Estaremos recolectando alimentos no perecibles, abrigos y kits de aseo en el vestíbulo principal antes de cada reunión dominical. Tu generosa colaboración bendecirá a más de 50 familias vulnerables en nuestra comunidad.';

  @override
  String get fechaHoy => 'Hoy';

  @override
  String get fechaAyer => 'Ayer';

  @override
  String get fechaHace2Dias => 'Hace 2 días';

  @override
  String get hora1030am => '10:30 a. m.';

  @override
  String get hora415pm => '4:15 p. m.';

  @override
  String get hora900am => '9:00 a. m.';

  @override
  String get remitenteAdmin => 'Administración ATRIO';

  @override
  String get remitenteEventos => 'Comité de Eventos';

  @override
  String get remitentePastoralSocial => 'Pastoral Social';

  @override
  String get todasNotificacionesLeidas =>
      'Todas las notificaciones han sido marcadas como leídas';

  @override
  String notificacionEliminada(String titulo) {
    return 'Notificación \"$titulo\" eliminada';
  }

  @override
  String get deshacer => 'Deshacer';

  @override
  String get borrarAvisos => 'Borrar avisos';

  @override
  String get confirmarBorrarTodasMensaje =>
      '¿Deseas eliminar todas las notificaciones recibidas? Podrás deshacer la acción inmediatamente si lo deseas.';

  @override
  String get borrarTodas => 'Borrar todas';

  @override
  String get todasNotificacionesEliminadas =>
      'Todas las notificaciones han sido eliminadas';

  @override
  String get avisosEjemploRestaurados => 'Avisos de ejemplo restaurados';

  @override
  String get marcarTodasComoLeidas => 'Marcar todas como leídas';

  @override
  String get buscarEnAvisosPlaceholder => 'Buscar en avisos...';

  @override
  String get avisosDeLaComunidad => 'Avisos de la comunidad';

  @override
  String conteoNoLeidas(int conteo) {
    return '$conteo no leídas';
  }

  @override
  String get deslizaAvisoParaEliminar =>
      'Desliza un aviso hacia la izquierda para eliminarlo';

  @override
  String get noHayAvisosMomento => 'No hay avisos en este momento';

  @override
  String get avisosOdooApareceranAqui =>
      'Los avisos publicados en Odoo aparecerán aquí.';

  @override
  String get restaurarAvisosEjemplo => 'Restaurar avisos de ejemplo';

  @override
  String get eliminarAviso => 'Eliminar aviso';

  @override
  String get eliminarEsteAviso => 'Eliminar este aviso';

  @override
  String get personalizaTuExperienciaAtrio =>
      'Personaliza tu experiencia en ATRIO';

  @override
  String get idiomaYRegion => 'Idioma y Región';

  @override
  String get aparienciaYTema => 'Apariencia y Tema';

  @override
  String get modoDeVisualizacion => 'Modo de visualización';

  @override
  String get temaClaro => 'Claro';

  @override
  String get temaOscuro => 'Oscuro';

  @override
  String get temaSistema => 'Sistema';

  @override
  String get transicionDeNovedades => 'Transición de Novedades';

  @override
  String get bannerPrincipalHero => 'Banner principal (HeroBannerCard)';

  @override
  String segundosAbrev(int segundos) {
    return '$segundos seg';
  }

  @override
  String get efectoDesvanecimientoBanner =>
      'Efecto de desvanecimiento suave entre versículo, palabra y cultos.';

  @override
  String get segundosMinimo => '3 seg';

  @override
  String get segundosPredeterminado => '5 seg (Predeterminado)';

  @override
  String get segundosMaximo => '10 seg';

  @override
  String get notificacionesYRecordatorios => 'Notificaciones y Recordatorios';

  @override
  String get recibePorcionBiblica => 'Recibe una porción bíblica cada mañana';

  @override
  String get horaDelRecordatorio => 'Hora del recordatorio';

  @override
  String get palabraDelDia => 'Palabra del día';

  @override
  String get reflexionDevocionalDiario =>
      'Reflexión y devocional diario para tu fe';

  @override
  String get cultosEnVivo => 'Cultos en vivo';

  @override
  String get alertaTransmisionDirecto =>
      'Alerta cuando comience una transmisión en directo';

  @override
  String get anunciosEventosGlobales => 'Anuncios y eventos globales';

  @override
  String get conferenciasConciertosAvisos =>
      'Conferencias, conciertos y avisos de iglesias';

  @override
  String get lecturaDeLaBiblia => 'Lectura de la Biblia';

  @override
  String get versionPredeterminada => 'Versión predeterminada';

  @override
  String get tamanoTextoLectura => 'Tamaño de texto en lectura';

  @override
  String get ejemploTextoBiblia =>
      '«Lámpara es a mis pies tu palabra, y lumbrera a mi camino.» — Salmos 119:105';

  @override
  String get mantenerPantallaEncendida => 'Mantener pantalla encendida';

  @override
  String get evitaBloqueoTelefonoBiblia =>
      'Evita que el teléfono se bloquee mientras lees la Biblia';

  @override
  String get emisorasYTransmisiones => 'Emisoras y Transmisiones';

  @override
  String get reproduccionAutomatica => 'Reproducción automática';

  @override
  String get iniciarRadioAlSintonizar =>
      'Iniciar la radio al sintonizar la emisora';

  @override
  String get calidadAudioStreaming => 'Calidad de audio streaming';

  @override
  String get calidadAudioBaja => 'Baja (64 kbps)';

  @override
  String get calidadAudioMedia => 'Media (128 kbps)';

  @override
  String get calidadAudioAlta => 'Alta (256 kbps)';

  @override
  String get ahorroDeDatosSoloWifi => 'Ahorro de datos (Solo Wi-Fi)';

  @override
  String get reproducirDescargarSoloWifi =>
      'Reproducir y descargar en alta calidad solo con Wi-Fi';

  @override
  String get almacenamientoYMemoria => 'Almacenamiento y Memoria';

  @override
  String get limpiarMemoriaCache => 'Limpiar memoria caché';

  @override
  String get imagenesAudiosTemporales =>
      'Imágenes y audios temporales (~18.4 MB)';

  @override
  String get limpiar => 'Limpiar';

  @override
  String get limpiarCacheTitulo => '¿Limpiar memoria caché?';

  @override
  String get limpiarCacheMensaje =>
      'Se eliminarán imágenes y archivos temporales para liberar almacenamiento. No se borrarán tus notas ni favoritos bíblicos.';

  @override
  String get memoriaCacheLiberadaExito => 'Memoria caché liberada con éxito';

  @override
  String get limpiarAhora => 'Limpiar ahora';

  @override
  String get restablecerAjustesPredeterminados =>
      'Restablecer ajustes predeterminados';

  @override
  String get restablecerConfiguracionTitulo => '¿Restablecer configuración?';

  @override
  String get restablecerConfiguracionMensaje =>
      'Todos los ajustes de la app volverán a sus valores iniciales recomendados.';

  @override
  String get ajustesRestablecidosFabrica =>
      'Ajustes restablecidos a valores de fábrica';

  @override
  String get restablecer => 'Restablecer';

  @override
  String get idiomaEspanolLatino => 'Español (Latinoamérica)';

  @override
  String get idiomaInglesUSA => 'English (United States)';

  @override
  String get politicaDePrivacidad => 'Política de Privacidad';

  @override
  String politicaPrivacidadIntro(String fecha) {
    return 'Última actualización: $fecha\n\nBienvenido a ATRIO (\"Vive tu Fe en comunidad\"). Respetamos tu privacidad y estamos profundamente comprometidos a proteger tus datos personales y tu experiencia espiritual.\n\nEsta política detalla cómo recopilamos, administramos, protegemos y salvaguardamos tu información.';
  }

  @override
  String get seccionInfoQueRecopilamos => '1. Información que recopilamos';

  @override
  String get parrafoInfoQueRecopilamos =>
      '• Datos de la cuenta: Al iniciar sesión o registrarte (correo electrónico, Google Sign-In o Apple ID), almacenamos de manera segura tu nombre y dirección de correo electrónico.\n\n• Datos comunitarios y de perfil: Número telefónico, tradición cristiana e iglesia o comunidad a la que estás vinculado voluntariamente para adaptar tu experiencia eclesiástica.\n\n• Almacenamiento Local en el Dispositivo: Tus notas de la Biblia, pasajes favoritos, configuraciones personales e historial de navegación se guardan localmente en SQLite. No compartimos tus reflexiones privadas con terceros.\n\n• Solicitudes y Donaciones: Registramos el estado de tus peticiones de oración, solicitudes pastorales y constancias de donaciones o aportes a proyectos solidarios para darte visibilidad y trazabilidad directa.';

  @override
  String get seccionUsoServiciosTerceros => '2. Uso de servicios de terceros';

  @override
  String get parrafoUsoServiciosTerceros =>
      'Nuestra plataforma se integra con tecnologías de confianza para ofrecer una funcionalidad completa:\n\n• Google Play Services, Google Sign-In y Sign in with Apple (Autenticación y seguridad).\n\n• Google Maps Platform (Para la localización geográfica precisa de templos, parroquias y eventos comunitarios en el mapa interactivo).\n\n• Pasarelas de Pago Seguras (Para la recepción confiable y encriptada de ofrendas, diezmos y aportes a causas solidarias).\n\n• YouTube y Reproductores de Transmisiones (Para servicios religiosos, eventos en vivo y programas radiales).';

  @override
  String get seccionRetencionYEliminacion =>
      '3. Retención y eliminación de datos';

  @override
  String get parrafoRetencionYEliminacion =>
      'Conservamos los datos de tu cuenta mientras esté activa. De acuerdo con las directrices de Apple App Store (5.1.1 v) y Google Play Console, tienes el derecho incondicional de solicitar la eliminación total y definitiva de tu cuenta y datos personales.\n\nPuedes realizar esta acción en cualquier momento desde la opción \"Eliminar cuenta y datos\" en la pantalla de Perfil, o enviando un correo a soporte@atrioapp.com con el asunto \"Eliminación de Cuenta\".\n\nTodos los registros locales en SQLite y vinculaciones en el backend serán purgados.';

  @override
  String get seccionPermisosDelDispositivo => '4. Permisos del dispositivo';

  @override
  String get parrafoPermisosDelDispositivo =>
      'ATRIO solo solicita permisos estrictamente requeridos para su funcionamiento:\n\n• Ubicación (GPS): Únicamente utilizada cuando accedes al mapa para mostrarte iglesias y eventos en tu cercanía inmediata.\n\n• Acceso a Internet y Red: Para sincronizar solicitudes, consultar transmisiones en directo y validar aportes.\n\n• Notificaciones: Para recordatorios de servicios litúrgicos, eventos comunitarios y respuestas a solicitudes.';

  @override
  String get terminosDeUsoTitulo => 'Términos de Uso';

  @override
  String get parrafoTerminosDeUso =>
      '1. Conducta y respeto comunitario: ATRIO es un espacio digital de comunión, edificación mutua y apoyo a las obras de la iglesia. Queda terminantemente prohibido el uso de lenguaje difamatorio, fraudulento o que atente contra la dignidad de la comunidad.\n\n2. Contenidos bíblicos y multimedia: Los textos bíblicos, transmisiones de emisoras y videos compartidos respetan los derechos de autor de sus respectivas entidades y ministerios emisores. Se prohíbe su explotación comercial indebida fuera de la plataforma.\n\n3. Donaciones y aportes: Los aportes realizados a través de ATRIO van dirigidos directamente a las comunidades religiosas y proyectos solidarios seleccionados. La app actúa como puente facilitador transparente y seguro.';

  @override
  String get aceptacionTerminosPoliticas =>
      'Al usar ATRIO, aceptas estos términos y políticas de convivencia.';

  @override
  String get noSePudoCargarVersiculo => 'No se pudo cargar el versículo.';

  @override
  String get montoPersonalizado => 'Monto personalizado';

  @override
  String get montoADonarMoneda => 'Monto a donar (RD\$)';

  @override
  String get ingresaUnMonto => 'Ingresa un monto';

  @override
  String get montoInvalido => 'Monto inválido';

  @override
  String get elMinimoEs500 => 'El mínimo es RD\$500';

  @override
  String get elMaximoEs1000000 => 'El máximo es RD\$1,000,000';

  @override
  String get confirmar => 'Confirmar';

  @override
  String get confirmarSolicitudTitulo => 'Confirmar Solicitud';

  @override
  String get solicitudEnviadaEquipoPastoral =>
      'Tu solicitud será enviada al equipo pastoral de la iglesia.';

  @override
  String get tipo => 'Tipo';

  @override
  String get privada => 'Privada';

  @override
  String get publica => 'Pública';

  @override
  String get enviandoAOdoo => 'Enviando a Odoo...';

  @override
  String get registrandoSolicitudSistema =>
      'Estamos registrando tu solicitud en el sistema.';

  @override
  String get solicitudEnviadaExito => '¡Solicitud Enviada!';

  @override
  String get solicitudRegistradaCorrectamente =>
      'Tu solicitud ha sido registrada correctamente. El equipo se pondrá en contacto contigo pronto.';

  @override
  String get leerReflexion => 'Leer reflexión';

  @override
  String get verVersiculo => 'Ver versículo';

  @override
  String get enVivoAhora => 'En vivo ahora';

  @override
  String get enVivo => 'EN VIVO';

  @override
  String citaBase(String cita) {
    return 'Cita base: $cita';
  }

  @override
  String get entendidoAmen => 'Entendido · Amén';

  @override
  String get upgraderTitulo => '¿Actualizar la aplicación?';

  @override
  String upgraderMensaje(
    String appName,
    String currentAppStoreVersion,
    String currentInstalledVersion,
  ) {
    return '¡Una nueva versión de $appName está disponible! La versión $currentAppStoreVersion ya está disponible, tienes la versión $currentInstalledVersion.';
  }

  @override
  String get upgraderPregunta => '¿Deseas actualizar ahora?';

  @override
  String get upgraderNotasVersion => 'Novedades de la versión';

  @override
  String get upgraderBotonActualizar => 'Actualizar';

  @override
  String get upgraderBotonMasTarde => 'Más tarde';

  @override
  String get upgraderBotonIgnorar => 'Ignorar';

  @override
  String get busquedaPorRadio => 'Por radio';

  @override
  String get busquedaNacional => 'Nacional';

  @override
  String get cargandoMasIglesias => 'Cargando más comunidades...';

  @override
  String get finDeResultados => 'Has llegado al final de los resultados';

  @override
  String get escribeAlMenos3Caracteres => 'Escribe al menos 3 caracteres';

  @override
  String get cambiarPais => 'Cambiar país';

  @override
  String get todoElPais => 'En todo el país';

  @override
  String get iglesiasEnMapa => 'Iglesias en mapa';

  @override
  String radioKmEnPais(String km, String pais) {
    return 'Radio < $km km en $pais';
  }

  @override
  String todoElPaisConBandera(String pais, String bandera) {
    return 'Todo $pais $bandera';
  }

  @override
  String enTodoPais(String pais) {
    return 'En todo $pais';
  }

  @override
  String buscarEnPaisPlaceholder(String pais) {
    return 'Buscar en $pais (ej. Altagracia...)';
  }

  @override
  String get buscarEnRadioPlaceholder =>
      'Buscar templo o denominación en radio...';

  @override
  String verMasPaginacion(String mostradas, String total) {
    return 'Ver 15 más ($mostradas de $total)';
  }

  @override
  String totalIglesiasEnMapa(String total) {
    return '$total iglesias en mapa';
  }

  @override
  String get tuPais => 'Tu país';

  @override
  String busquedaExclusivaEn(String pais) {
    return 'Búsqueda exclusiva en: $pais';
  }

  @override
  String get misPedidos => 'Mis pedidos';

  @override
  String get historialComprasTienda =>
      'Historial de compras en la Tienda Atrio';

  @override
  String get pedidosActivos => 'Activos';

  @override
  String pedidosActivosConConteo(int count) {
    return 'Activos ($count)';
  }

  @override
  String get pedidosHistorial => 'Historial';

  @override
  String pedidosHistorialConConteo(int count) {
    return 'Historial ($count)';
  }

  @override
  String get explorarTienda => 'Explorar Tienda';

  @override
  String get noTienesPedidosActivos => 'No tienes pedidos activos';

  @override
  String get noTienesPedidosAnteriores => 'No tienes pedidos anteriores';

  @override
  String get pedidosActivosDesc =>
      'Tus compras recientes de la tienda ATRIO aparecerán aquí para que hagas seguimiento a su entrega.';

  @override
  String get pedidosAnterioresDesc =>
      'Cuando tus pedidos sean completados o entregados, podrás consultarlos en este historial.';

  @override
  String pedidoItemTitulo(String nombre) {
    return 'Pedido $nombre';
  }

  @override
  String get detalleDeOrden => 'Detalle de Orden';

  @override
  String get referenciaOdooColon => 'Referencia Odoo:';

  @override
  String get fechaDelPedido => 'Fecha del pedido:';

  @override
  String get totalAPagar => 'Total a pagar:';

  @override
  String get articulosIncluidos => 'Artículos incluidos:';

  @override
  String unidadesProducto(int cantidad) {
    return '$cantidad ud(s).';
  }

  @override
  String get verMisPedidos => 'Ver Mis Pedidos';

  @override
  String get estadoPagoEnVerificacion => 'Pago en verificación';

  @override
  String get estadoPedidoConfirmado => 'Confirmado';

  @override
  String get estadoPedidoCompletado => 'Completado';

  @override
  String get estadoPedidoCancelado => 'Cancelado';

  @override
  String get estadoPedidoBorrador => 'Borrador';

  @override
  String get estadoPedidoEnviado => 'Enviado';

  @override
  String get registroTitulo => 'Registro';

  @override
  String get creaTuCuenta => 'Crea tu cuenta';

  @override
  String get creaTuCuentaSubtitulo =>
      'Únete a una comunidad para vivir y compartir tu fe.';

  @override
  String get escribeTuNombre => 'Escribe tu nombre';

  @override
  String get numeroTelefonoLabel => 'Número de teléfono';

  @override
  String get contrasenaLabel => 'Contraseña';

  @override
  String get confirmarContrasenaLabel => 'Confirmar contraseña';

  @override
  String get aceptoLos => 'Acepto los ';

  @override
  String get yLa => ' y la ';

  @override
  String get crearCuentaBoton => 'Crear cuenta';

  @override
  String get yaTienesCuenta => '¿Ya tienes una cuenta? ';

  @override
  String get iniciarSesionEnlace => 'Iniciar sesión';

  @override
  String get errorNombreRequerido => 'Por favor ingresa tu nombre completo.';

  @override
  String get errorCorreoValido => 'Ingresa un correo electrónico válido.';

  @override
  String get errorTelefonoRequerido =>
      'Por favor ingresa tu número de teléfono.';

  @override
  String get errorContrasenaMinima =>
      'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get errorContrasenasNoCoinciden => 'Las contraseñas no coinciden.';

  @override
  String get errorAceptarTerminos =>
      'Debes aceptar los Términos de uso y la Política de privacidad.';

  @override
  String get registroExitosoTitulo => '¡Cuenta Registrada!';

  @override
  String get registroExitosoMensaje =>
      'Tu cuenta ha sido creada exitosamente en Odoo. El administrador de la iglesia validará tu membresía.';

  @override
  String get registroExitosoMensajeSinIglesia =>
      'Tu cuenta ha sido creada exitosamente. Elige tu iglesia para comenzar.';

  @override
  String get iniciarSesionAhora => 'Iniciar sesión ahora';

  @override
  String get comprobanteTransferencia => 'Comprobante de Transferencia';

  @override
  String get adjuntarComprobante => 'Adjuntar Comprobante';

  @override
  String get cambiarComprobante => 'Cambiar comprobante';

  @override
  String get comprobanteAdjuntado => 'Comprobante adjuntado con éxito';

  @override
  String get subirComprobanteDesc =>
      'Adjunta una foto o captura del comprobante bancario para validar tu aporte rápidamente.';

  @override
  String get tomarFoto => 'Tomar foto';

  @override
  String get galeria => 'Galería de fotos';

  @override
  String get eliminarComprobante => 'Quitar comprobante';

  @override
  String get redirigiendoPaypal =>
      'Redirigiendo a la pasarela segura de PayPal...';

  @override
  String get donacionPendienteVerificacion =>
      'Tu donación ha sido registrada en Odoo y está pendiente de verificación contable.';

  @override
  String errorProcesarDonacion(String error) {
    return 'Ocurrió un error al procesar la donación: $error';
  }

  @override
  String get publicacionesIglesia => 'Publicaciones de la iglesia';

  @override
  String get sinPublicacionesRecientes =>
      'No hay publicaciones recientes de tu comunidad.';

  @override
  String get verPublicacion => 'Ver publicación';

  @override
  String get cerrarPublicacion => 'Cerrar';

  @override
  String get novedadesComunidad =>
      'Novedades y noticias de tu comunidad eclesial';

  @override
  String get sinNotificaciones => 'No tienes notificaciones en este momento';

  @override
  String get sinNotificacionesDesc =>
      'Aquí verás los avisos y comunicados que tu iglesia envíe a la congregación.';

  @override
  String get cargandoPublicaciones => 'Cargando publicaciones...';

  @override
  String get cargandoNotificaciones => 'Cargando notificaciones...';

  @override
  String get publicidad => 'Publicidad';

  @override
  String get verMas => 'Ver más';

  @override
  String busquedaEnTodoPaisConBandera(String pais, String bandera) {
    return 'Búsqueda en todo $pais $bandera';
  }

  @override
  String get comunidadesCristianasCercanas => 'Comunidades cristianas cercanas';

  @override
  String get radioEtiqueta => 'Radio:';

  @override
  String get exploraTemplosSubtitulo =>
      'Explora templos, rutas y detalles en vivo';

  @override
  String conteoResultadosDeTotal(String mostradas, String total) {
    return '$mostradas de $total';
  }

  @override
  String radioMenorQueKm(String km) {
    return 'Radio < $km km';
  }

  @override
  String noSeEncontraronIglesiasConTermino(String termino) {
    return 'No se encontraron iglesias con \"$termino\" en su nombre.';
  }

  @override
  String noSeEncontraronIglesiasRadioEnPais(String km, String pais) {
    return 'No se encontraron iglesias a menos de $km km en $pais.';
  }

  @override
  String noSeEncontraronIglesiasEnPais(String pais) {
    return 'No se encontraron iglesias en $pais.';
  }

  @override
  String get noSePudieronCargarIglesias =>
      '😕 No se pudieron cargar las iglesias.\nRevisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get localizandoComunidades => 'Localizando comunidades cristianas...';

  @override
  String get pedidosInvitadoDesc =>
      'En modo invitado no se registran compras ni pedidos. Inicia sesión para consultar tus pedidos.';

  @override
  String get notificacionesInvitadoDesc =>
      'En modo invitado no se reciben avisos ni notificaciones personales. Inicia sesión para mantenerte al día con tu comunidad.';

  @override
  String get omitir => 'Omitir';

  @override
  String get errorConexionServidor => 'Error de conexión con el servidor';

  @override
  String get errorCargarSolicitudesDesc =>
      'Ocurrió un problema temporal al consultar tus solicitudes en el servidor. Puedes intentar nuevamente.';

  @override
  String get reintentarConexionServidor =>
      'Reintentar conexión con el servidor';

  @override
  String get modoLocalAviso =>
      'Mostrando solicitudes guardadas en este dispositivo. Error al sincronizar con el servidor.';

  @override
  String get bienvenidaAtrio => '¡Bienvenido a ATRIO!';

  @override
  String get modalBienvenidaIglesiaMensaje =>
      'Conéctate a tu iglesia local para acceder a devocionales, eventos, oraciones y la vida de tu comunidad';

  @override
  String conteoIglesiasEnMapa(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString iglesias en el mapa',
      one: '1 iglesia en el mapa',
      zero: 'No hay iglesias en el mapa',
    );
    return '$_temp0';
  }

  @override
  String bienvenidoSegunGenero(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'female': 'Bienvenida',
      'male': 'Bienvenido',
      'other': 'Bienvenido(a)',
    });
    return '$_temp0';
  }

  @override
  String get patrocinado => 'Patrocinado';

  @override
  String get anunciosYPublicidad => 'Publicidad y Anuncios';

  @override
  String get gestionCampanasPublicitarias =>
      'Gestión de Campañas Publicitarias';

  @override
  String get subtituloGestionCampanas =>
      'Crea, cotiza y mide tus campañas en la comunidad';

  @override
  String get nuevaCampana => 'Nueva Campaña';

  @override
  String get sinCampanas => 'No hay campañas registradas';

  @override
  String get sinCampanasSubtitulo =>
      'Crea tu primera campaña para llegar a más iglesias y miembros.';

  @override
  String get filtroActivas => 'Activas';

  @override
  String get filtroPorPagar => 'Por Pagar';

  @override
  String get filtroEnRevision => 'En Revisión';

  @override
  String get filtroFinalizadas => 'Finalizadas';

  @override
  String get estadoSolicitada => 'En Revisión';

  @override
  String get estadoPorPagar => 'Por Pagar';

  @override
  String get estadoComprobanteRevision => 'Comprobante en Revisión';

  @override
  String get estadoLista => 'Lista para Salir';

  @override
  String get estadoActiva => 'Activa';

  @override
  String get estadoPausada => 'Pausada';

  @override
  String get estadoFinalizada => 'Finalizada';

  @override
  String get estadoRechazada => 'Rechazada';

  @override
  String get motivoRechazo => 'Motivo del rechazo (opcional)';

  @override
  String get pagarCampana => 'Pagar Campaña';

  @override
  String get verEstadisticas => 'Ver Estadísticas';

  @override
  String get cancelarCampana => 'Cancelar Campaña';

  @override
  String get confirmarCancelarCampana =>
      '¿Estás seguro de que deseas retirar esta solicitud de anuncio?';

  @override
  String get nombreCampana => 'Nombre de la Campaña';

  @override
  String get nombreCampanaHint => 'Ej. Conferencia Anual de Jóvenes 2026';

  @override
  String get descripcionCampana => 'Descripción (opcional)';

  @override
  String get descripcionCampanaHint => 'Breve mensaje informativo';

  @override
  String get urlDestino => 'URL de Destino (opcional)';

  @override
  String get urlDestinoHint => 'https://mi-iglesia.org/evento';

  @override
  String get ubicacionAnuncio => 'Ubicación del Anuncio';

  @override
  String get ubicacionTodas => 'Todas las ubicaciones';

  @override
  String get ubicacionFeed => 'Feed de inicio';

  @override
  String get ubicacionNotificaciones => 'Notificaciones';

  @override
  String get imagenCampana => 'Imagen o Banner de la Campaña';

  @override
  String get seleccionarImagen => 'Seleccionar Imagen';

  @override
  String get cambiarImagen => 'Cambiar Imagen';

  @override
  String get duracionSemanas => 'Duración de la Campaña';

  @override
  String semanasPlural(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String get alcanceIglesias => 'Alcance de Iglesias';

  @override
  String iglesiasPlural(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString iglesias',
      one: '1 iglesia',
    );
    return '$_temp0';
  }

  @override
  String get resumenCotizacion => 'Resumen de Cotización';

  @override
  String get precioBase => 'Precio base';

  @override
  String get costoTotal => 'Costo Total';

  @override
  String get cotizando => 'Calculando cotización...';

  @override
  String get enviarARevision => 'Enviar a Revisión';

  @override
  String get campanaCreadaExito => '¡Campaña enviada a revisión con éxito!';

  @override
  String get metodoPago => 'Método de Pago';

  @override
  String get pagarConPaypal => 'Pagar con PayPal';

  @override
  String get transferenciaBancaria => 'Transferencia Bancaria';

  @override
  String get cuentasBancariasDisponibles => 'Cuentas Bancarias Disponibles';

  @override
  String get titularCuenta => 'Titular';

  @override
  String get numeroCuenta => 'Número';

  @override
  String get tipoCuenta => 'Tipo';

  @override
  String get rncCedula => 'RNC / Cédula';

  @override
  String get numeroCopiado => 'Número de cuenta copiado al portapapeles';

  @override
  String get referenciaBancaria => 'Referencia Bancaria / Número de Depósito';

  @override
  String get referenciaBancariaHint => 'Ej. DEP-12345678';

  @override
  String get enviarComprobante => 'Enviar Comprobante';

  @override
  String get comprobanteEnviadoExito =>
      'Comprobante enviado. Tu campaña pasará a revisión de pago.';

  @override
  String get rendimientoCampana => 'Rendimiento de la Campaña';

  @override
  String get impresiones => 'Impresiones';

  @override
  String get clics => 'Clics';

  @override
  String get ctr => 'CTR (Clics / Impresiones)';

  @override
  String get evolucionDiaria => 'Evolución Diaria';

  @override
  String get masInformacion => 'Más información';

  @override
  String get permisoRequeridoManageAds =>
      'Se requiere el permiso de Administrador de Anuncios (manage_ads) para acceder a este módulo.';

  @override
  String get moderacionPlataforma => 'Moderación de Plataforma';

  @override
  String get centroModeracion => 'Centro de Moderación';

  @override
  String get subtituloModeracion =>
      'Audita y modera contenido público y administra palabras restringidas';

  @override
  String get resumenModeracion => 'Resumen de Moderación';

  @override
  String get marcados => 'Marcados';

  @override
  String get bloqueados => 'Bloqueados';

  @override
  String get publicaciones => 'Publicaciones';

  @override
  String get todosLosTipos => 'Todos los tipos';

  @override
  String get bloquearContenido => 'Bloquear Contenido';

  @override
  String get desbloquearContenido => 'Desbloquear Contenido';

  @override
  String get motivoBloqueo => 'Motivo del Bloqueo';

  @override
  String get motivoBloqueoHint =>
      'Explica por qué este contenido es inapropiado (la iglesia lo verá)';

  @override
  String get motivoBloqueoObligatorio => 'El motivo del bloqueo es obligatorio';

  @override
  String get confirmarBloqueo => 'Confirmar Bloqueo';

  @override
  String get confirmarDesbloqueo =>
      '¿Deseas desbloquear este contenido para que vuelva a estar visible en la comunidad?';

  @override
  String get contenidoBloqueadoExito => 'Contenido bloqueado exitosamente';

  @override
  String get contenidoDesbloqueadoExito =>
      'Contenido desbloqueado exitosamente';

  @override
  String get palabrasRestringidas => 'Palabras Restringidas';

  @override
  String get subtituloPalabrasRestringidas =>
      'Reglas léxicas para marcar o bloquear contenidos automáticamente';

  @override
  String get nuevaPalabra => 'Nueva Palabra';

  @override
  String get palabraOFrase => 'Palabra o Frase';

  @override
  String get palabraOFraseHint => 'Ej. grosería, término indebido';

  @override
  String get modoPalabra => 'Modo de Acción';

  @override
  String get modoFlag => 'Marcar (Flag) - Guarda y alerta para revisión';

  @override
  String get modoBlock => 'Bloquear (Block) - Impide guardar';

  @override
  String get palabraCompleta => 'Coincidencia exacta de palabra completa';

  @override
  String get palabraActiva => 'Regla activa';

  @override
  String get notaInterna => 'Nota Interna (opcional)';

  @override
  String get notaInternaHint => 'Razón o contexto de la restricción';

  @override
  String get palabraGuardadaExito => 'Palabra restringida guardada con éxito';

  @override
  String get eliminarPalabra => 'Eliminar Palabra';

  @override
  String get confirmarEliminarPalabra =>
      '¿Deseas eliminar esta palabra de la lista de restricciones?';

  @override
  String get palabraEliminadaExito => 'Palabra eliminada con éxito';

  @override
  String get revisarTodoElContenido => 'Revisar Todo el Contenido';

  @override
  String get confirmarRescan =>
      'Se auditarán todas las publicaciones, eventos y notificaciones existentes en busca de palabras restringidas. Esta acción puede tomar unos momentos.';

  @override
  String get iniciarRevision => 'Iniciar Revisión';

  @override
  String get revisionCompletada => 'Revisión completada';

  @override
  String elementosMarcadosRescan(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se marcaron $countString elementos tras la revisión.',
      one: 'Se marcó 1 elemento tras la revisión.',
      zero: 'No se encontraron nuevos elementos marcados.',
    );
    return '$_temp0';
  }

  @override
  String get permisoRequeridoSuperAdmin =>
      'Acceso restringido: Se requiere el rol de Super Administrador de Plataforma (platform_admin) para acceder a este módulo.';

  @override
  String get sinContenidoModerado => 'No hay contenido en esta sección';

  @override
  String get sinPalabrasRestringidas =>
      'No hay palabras restringidas registradas';

  @override
  String get buscarPorTituloOIglesia => 'Buscar por título o iglesia...';

  @override
  String get buscarPalabra => 'Buscar palabra...';

  @override
  String palabrasDetectadas(String words) {
    return 'Palabras detectadas: $words';
  }

  @override
  String get segmentacionAudiencia => 'Segmentación de Audiencia';

  @override
  String get ambitoSegmentacion => 'Ámbito de Segmentación';

  @override
  String get porUbicacion => 'Por ubicación geográfica';

  @override
  String get porIglesiasEspecificas => 'Por iglesias específicas';

  @override
  String get seleccionarPais => 'Seleccionar País';

  @override
  String get paisDestino => 'País';

  @override
  String get ciudadDestino => 'Ciudad (opcional)';

  @override
  String get ciudadDestinoHint => 'Ej. Santo Domingo';

  @override
  String get seleccionarIglesias => 'Seleccionar Iglesias';

  @override
  String get ctaLabel => 'Texto del Botón (Llamado a la Acción)';

  @override
  String get ctaLabelHint => 'Ej. Ver más, Registrarme, Más información';

  @override
  String get fechaInicio => 'Fecha de Inicio Deseada';

  @override
  String get alcanceEstimado => 'Alcance Estimado';

  @override
  String miembrosPlural(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString miembros estimados',
      one: '1 miembro estimado',
    );
    return '$_temp0';
  }

  @override
  String get muestraIglesias => 'Iglesias de muestra';

  @override
  String get precioPorIglesia => 'Por iglesia';

  @override
  String get precioPorSemana => 'Por semana';

  @override
  String get minimoAplicado => 'Tarifa mínima aplicada';

  @override
  String get formatoEntrega => 'Formato y Entrega';

  @override
  String get formatoAmbos => 'Feed de inicio y Notificaciones';

  @override
  String get formatoFeed => 'Solo Feed de inicio';

  @override
  String get formatoNotificaciones => 'Solo Notificaciones';

  @override
  String get errorCargarTargets =>
      'No se pudieron cargar las opciones de segmentación';

  @override
  String comprobanteRechazadoAlerta(String reason) {
    return 'El comprobante anterior fue rechazado: $reason. Puedes subir uno nuevo.';
  }

  @override
  String get clicsUnicos => 'Clics Únicos';

  @override
  String get sinEstadisticasDetalladas =>
      'Las estadísticas detalladas se actualizarán conforme la campaña registre actividad en vivo.';

  @override
  String get cuentaBancaria => 'Cuenta Bancaria';

  @override
  String get banco => 'Banco';

  @override
  String get copiarNumeroCuenta => 'Copiar número de cuenta';

  @override
  String get pagoPaypalExplicacion =>
      'Al presionar el botón serás redirigido al portal seguro de PayPal para completar tu transacción internacional.';

  @override
  String get paypalNoDisponible =>
      'PayPal no está disponible para esta transacción. Por favor utiliza transferencia bancaria.';

  @override
  String get abrirPaypal => 'Continuar a PayPal';

  @override
  String get referenciaCopiada => 'Referencia copiada al portapapeles';

  @override
  String get panelPastoral => 'Panel Pastoral';

  @override
  String get dashboardAdminIglesia => 'Panel de Administración';

  @override
  String get administradorPastoral => 'Administrador Pastoral';

  @override
  String get bienvenidoAdmin => 'Bienvenido a la gestión de tu comunidad';

  @override
  String get resumenMensual => 'Resumen del Mes';

  @override
  String get solicitudesNuevas => 'Nuevas Solicitudes';

  @override
  String get feligresesActivos => 'Feligreses Activos';

  @override
  String get ofrendasRecaudadas => 'Ofrendas Recaudadas';

  @override
  String get eventosCelebrados => 'Eventos del Mes';

  @override
  String get accionesRapidas => 'Acciones Rápidas';

  @override
  String get bandejaSolicitudes => 'Bandeja de Solicitudes';

  @override
  String get crearAviso => 'Nuevo Aviso';

  @override
  String get buzonAlertas => 'Buzón de Alertas';

  @override
  String get anunciosCampanas => 'Publicidad y Anuncios';

  @override
  String get solicitudesRecientes => 'Solicitudes Pastorales Recientes';

  @override
  String get verTodasSolicitudes => 'Ver todas';

  @override
  String get sinSolicitudesRecientes =>
      'No hay solicitudes pendientes en este momento';

  @override
  String get tipoOracion => 'Oración';

  @override
  String get tipoAyuda => 'Ayuda Social';

  @override
  String get tipoConsejeria => 'Consejería';

  @override
  String get estadoNueva => 'Nueva';

  @override
  String get estadoEnProgreso => 'En Progreso';

  @override
  String get estadoRespondida => 'Respondida';

  @override
  String get responderSolicitud => 'Responder Petición';

  @override
  String get escribirRespuestaPastoral =>
      'Escribe tu mensaje pastoral para el feligrés...';

  @override
  String get enviarRespuesta => 'Enviar Respuesta';

  @override
  String get aprobarSolicitud => 'Aprobar';

  @override
  String get rechazarSolicitud => 'Rechazar';

  @override
  String get respuestaEnviadaExito => '¡Respuesta pastoral enviada con éxito!';

  @override
  String get solicitudAprobadaExito => 'Solicitud aprobada con éxito.';

  @override
  String get solicitudRechazadaExito => 'Solicitud rechazada.';

  @override
  String get detalleSolicitud => 'Detalle de la Solicitud';

  @override
  String get datosSolicitante => 'Datos del Solicitante';

  @override
  String get mensajeSolicitante => 'Mensaje del Solicitante';

  @override
  String get respuestaPastoralEmitida => 'Respuesta Pastoral Emitida';

  @override
  String get fechaEnvio => 'Fecha de envío';

  @override
  String get todasLasCategorias => 'Todas';

  @override
  String get filtrarPorEstado => 'Filtrar por estado';

  @override
  String get buscarPorNombreOTitulo => 'Buscar por solicitante o título...';

  @override
  String get notificacionesInstitucionales => 'Notificaciones Institucionales';

  @override
  String get sinNotificacionesAdmin => 'No tienes notificaciones en tu buzón';

  @override
  String get actualizadoEnTiempoReal =>
      'Actualizado en tiempo real desde Odoo 19';

  @override
  String get telefonoContacto => 'Teléfono';

  @override
  String get correoContacto => 'Correo electrónico';

  @override
  String get responderAhora => 'Responder Ahora';

  @override
  String atendidaEl(String fecha) {
    return 'Atendida el $fecha';
  }

  @override
  String get actualizarRespuesta => 'Actualizar Respuesta';

  @override
  String get placeholderRespuestaPastoral => 'Escribe tu respuesta aquí...';

  @override
  String get verMenos => 'Ver menos';

  @override
  String get refrescar => 'Refrescar';

  @override
  String solicitudRechazadaMotivo(String motivo) {
    return 'Rechazada: $motivo';
  }

  @override
  String get sinConexionTitulo => 'Sin conexión a internet';

  @override
  String get sinConexionMensajeDefecto =>
      'Verifica tu señal Wi-Fi o datos móviles para continuar.';

  @override
  String get nuevoEvento => 'Nuevo Evento';

  @override
  String get enTiempoReal => 'En tiempo real';

  @override
  String get iglesiaEnRevision => 'Iglesia en revisión';

  @override
  String get verEstadoSolicitud => 'Ver estado de solicitud';

  @override
  String get peticionesApareceranAqui =>
      'Tus peticiones pastorales aparecerán aquí.';

  @override
  String get respuestaPastoralTitulo => 'Respuesta pastoral:';

  @override
  String get iglesiaEnRevisionDesc =>
      'Tu iglesia se encuentra actualmente en proceso de revisión por parte de la administración. Una vez aprobada, podrás gestionar y ver el historial de tus solicitudes y peticiones pastorales.';

  @override
  String pertenecesAIglesiaEnRevisionDesc(String iglesia) {
    return 'Perteneces a $iglesia, pero tu aprobación se encuentra actualmente pendiente por parte de la administración. Tu iglesia se encuentra actualmente en proceso de revisión por parte de la administración. Una vez aprobada, podrás gestionar y ver el historial de tus solicitudes y peticiones pastorales.';
  }

  @override
  String get estadoDesconocido => 'Desconocido';

  @override
  String get confirmarPedidoTitulo => 'Confirmar Pedido';

  @override
  String confirmarCompraPregunta(int cantidad, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad artículos',
      one: '1 artículo',
    );
    return '¿Deseas confirmar la compra de $_temp0 por un total de $total?';
  }

  @override
  String pedidoRegistradoTitulo(String ref) {
    return '¡Pedido $ref Registrado!';
  }

  @override
  String get pedidoRegistradoExito =>
      'Tu orden se ha generado en Odoo exitosamente.';

  @override
  String referenciaOdooItem(String ref) {
    return '• Referencia Odoo: $ref';
  }

  @override
  String estadoOdooItem(String estado) {
    return '• Estado: $estado';
  }

  @override
  String totalOdooItem(String total) {
    return '• Total: $total';
  }

  @override
  String modalidadEntregaItem(String modalidad) {
    return '• Modalidad: $modalidad';
  }

  @override
  String get instruccionesPagoTienda =>
      'Puedes realizar el pago mediante transferencia bancaria o en efectivo en las oficinas de la iglesia.';

  @override
  String get carritoDeCompras => 'Carrito de compras';

  @override
  String get vaciarCarrito => 'Vaciar';

  @override
  String get carritoVacio => 'Tu carrito está vacío';

  @override
  String get carritoVacioDesc =>
      'Explora nuestro catálogo y agrega tus productos favoritos.';

  @override
  String confirmarPedidoConTotal(String total) {
    return 'Confirmar Pedido · $total';
  }

  @override
  String get catalogoNoSincronizado =>
      'El catálogo no está sincronizado con la tienda. Desliza hacia abajo para actualizar.';

  @override
  String get errorConexionTienda =>
      'No se pudo conectar con la tienda. Intenta de nuevo.';

  @override
  String get aceptar => 'Aceptar';

  @override
  String get estadoPedidoEntregado => 'Entregado';

  @override
  String get estadoPedidoPagado => 'Pagado';

  @override
  String get errorSincronizacion => 'Error de sincronización';

  @override
  String get errorSincronizacionPedidosDesc =>
      'No pudimos conectar con el servidor para consultar tus pedidos. Reintenta la conexión.';

  @override
  String get verOrdenPortalOdoo => 'Ver orden en Portal Odoo';

  @override
  String get verDetalle => 'Ver detalle';

  @override
  String get iglesiaAprobadaTitulo => '¡Tu iglesia ha sido aprobada!';

  @override
  String iglesiaAprobadaMensaje(String churchName) {
    return 'Ya eres miembro activo de $churchName. Acceso completo desbloqueado.';
  }

  @override
  String estadoCongregacionCambiado(String churchName, String newStatus) {
    return 'El estado de tu congregación ($churchName) ha cambiado a: $newStatus.';
  }

  @override
  String get eliminandoCuentaYDatos =>
      'Eliminando cuenta y datos personales...';

  @override
  String get eliminandoCuentaSubtitulo =>
      'Notificando a Odoo, revocando Google Sign-In y restableciendo estado virgen...';

  @override
  String get estadoDonacionProcesada => 'Procesada';

  @override
  String get estadoDonacionPendiente => 'Pendiente';

  @override
  String get estadoDonacionDenegada => 'Denegada';

  @override
  String get estadoDonacionEnProceso => 'En proceso';

  @override
  String get errorSincronizacionDonacionesDesc =>
      'No pudimos conectar con el servidor para actualizar tus aportes. Reintenta la conexión.';

  @override
  String get tusAportesApareceranAqui =>
      'Tus aportes ministeriales aparecerán aquí.';

  @override
  String get metodoTransferenciaBancaria => 'Transferencia bancaria';

  @override
  String get metodoTransferenciaOnline => 'Transferencia / Online';

  @override
  String get fechaReciente => 'Reciente';

  @override
  String aporteConMetodo(String metodo) {
    return 'Aporte ($metodo)';
  }

  @override
  String get errorConexionGoogleTitulo => 'Conexión con Google';

  @override
  String get errorGoogleRed =>
      'No se pudo conectar con los servicios de Google. Verifica tu conexión a internet e intenta nuevamente.';

  @override
  String get errorGoogleConfig =>
      'Error de configuración de Google Sign-In (ApiException 10). Verifica la huella digital SHA-1 y el registro en Google Cloud Console.';

  @override
  String get errorGoogleGenerico =>
      'No se pudo completar el inicio de sesión con Google. Por favor, intenta de nuevo.';

  @override
  String get errorGoogleTokenInvalido =>
      'El token de autenticación de Google no es válido o ha expirado.';

  @override
  String get errorGoogleNoToken =>
      'Google no devolvió un token de identidad válido. Intenta nuevamente.';

  @override
  String get errorGoogleCuentaExiste =>
      'Ya existe una cuenta con este correo. Ingresa con tu contraseña.';

  @override
  String get errorGoogleEmailNoVerificado =>
      'Tu cuenta de Google no tiene el correo electrónico verificado.';

  @override
  String get errorGoogleDesactivado =>
      'El inicio de sesión con Google está temporalmente desactivado.';

  @override
  String get errorConexionAppleTitulo => 'Conexión con Apple';

  @override
  String get errorAppleRed =>
      'No se pudo conectar con los servicios de Apple. Verifica tu conexión a internet e intenta nuevamente.';

  @override
  String get errorAppleGenerico =>
      'No se pudo completar el inicio de sesión con Apple. Por favor, intenta de nuevo.';

  @override
  String get errorAppleNoToken =>
      'Apple no devolvió un token de identidad válido. Intenta nuevamente.';

  @override
  String bienvenidoAtrioUsuario(String nombre) {
    return '¡Bienvenido a ATRIO, $nombre!';
  }

  @override
  String bienvenidoDeNuevoUsuario(String nombre) {
    return '¡Bienvenido de nuevo, $nombre!';
  }

  @override
  String get escanearQrIglesia => 'Escanear QR de Iglesia';

  @override
  String get apuntaCamaraQr =>
      'Enfoca el código QR oficial de tu congregación en el recuadro';

  @override
  String get confirmarVinculacionTitulo => 'Confirmar Vinculación';

  @override
  String get deseasUnirteIglesia =>
      '¿Deseas solicitar tu vinculación a esta congregación?';

  @override
  String get solicitarMembresia => 'Solicitar Membresía';

  @override
  String get unirseCongregacion => 'Unirme a esta congregación';

  @override
  String get yaEresMiembroTitulo => 'Membresía Activa';

  @override
  String get yaEresMiembroDesc => 'Ya perteneces a esta congregación.';

  @override
  String get solicitudEnviadaTitulo => '¡Solicitud Enviada con Éxito!';

  @override
  String get solicitudEnviadaDesc =>
      'Tu solicitud fue registrada en Odoo y está pendiente de aprobación por el equipo pastoral.';

  @override
  String get iniciarSesionRequerido => 'Inicio de Sesión Requerido';

  @override
  String get iniciarSesionRequeridoDesc =>
      'Para vincularte a esta iglesia, primero debes ingresar con tu cuenta de ATRIO. Guardaremos tu selección para reanudarla automáticamente.';

  @override
  String get irAInicioSesion => 'Iniciar Sesión Ahora';

  @override
  String get congregacionOficial => 'Congregación Oficial';

  @override
  String get noSePudoCargarLogo => 'Sin imagen disponible';

  @override
  String get errorQrInvalido =>
      'El código QR escaneado no es válido para ATRIO.';

  @override
  String get errorQrDesactualizado =>
      'El código QR escaneado está desactualizado. Por favor, regenera o vuelve a abrir el código en la pantalla de la iglesia.';

  @override
  String get aficheQrOficial => 'Afiche y QR Oficial';

  @override
  String get descargarAfichePdf => 'Descargar / Imprimir Afiche (PDF)';

  @override
  String get compartirEnlaceIglesia => 'Compartir Enlace';

  @override
  String get aficheParaTuIglesia => 'Afiche Oficial para tu Congregación';

  @override
  String get imprimeColocaAfiche =>
      'Imprime este cartel y colócalo en la entrada o boletín de tu iglesia para que los feligreses se unan escaneando el código QR.';

  @override
  String get cargandoAfiche => 'Generando afiche oficial...';

  @override
  String get compartirQrPor => 'Compartir QR de la iglesia';

  @override
  String get compartirPorWhatsApp => 'Enviar QR';

  @override
  String get compartirPorCorreo => 'Enviar QR';

  @override
  String mensajeCompartirQrIglesia(String churchName, String url) {
    return '¡Únete a nuestra iglesia $churchName en ATRIO! Escanea nuestro código QR oficial o ingresa aquí: $url';
  }

  @override
  String asuntoCorreoQrIglesia(String churchName) {
    return 'Código QR oficial de $churchName en ATRIO';
  }

  @override
  String get articuloFisicoBadge => 'Artículo físico impreso / tangible';

  @override
  String get articuloFisicoCorto => 'Artículo Físico';

  @override
  String get avisoTiendaSoloBienesFisicos =>
      'Todos los artículos de la tienda eclesial son bienes físicos tangibles sujetos a envío postal o retiro presencial en el templo.';

  @override
  String get carritoContieneArticulosFisicosError =>
      'Tu carrito contiene artículos físicos. Finaliza esta orden antes de añadir contenido digital.';

  @override
  String get carritoContieneArticulosDigitalesError =>
      'Tu carrito contiene contenido digital. Finaliza esta orden antes de añadir artículos físicos.';

  @override
  String get pasoLogisticoObligatorioTitulo =>
      'Datos de entrega física (Obligatorio)';

  @override
  String get direccionEntregaLabel =>
      'Dirección física de entrega (Calle, número, sector y ciudad)';

  @override
  String get direccionEntregaHint =>
      'Ej. Av. Winston Churchill #45, Ensanche Piantini, Santo Domingo';

  @override
  String get direccionEntregaRequeridaError =>
      'Ingresa una dirección física válida para el envío a domicilio antes de continuar.';

  @override
  String get confirmarRetiroPresencialLabel =>
      'Confirmo que retiraré presencialmente estos artículos físicos en el templo de mi congregación.';

  @override
  String get confirmarRetiroPresencialRequeridoError =>
      'Debes marcar la casilla de retiro presencial en el templo antes de confirmar el pedido.';

  @override
  String get verOrdenFacturacionB2B => 'Ver Orden / Facturación';

  @override
  String get resumenFacturacionB2BTitulo => 'Orden de Pauta B2B';

  @override
  String get avisoFacturacionExternaB2B =>
      'Por políticas de la plataforma, la facturación y liquidación de pautas publicitarias institucionales (B2B) se gestiona exclusivamente a través del portal web administrativo de Odoo 19 o mediante la factura enviada al correo de tu congregación.';

  @override
  String get instruccionesFacturacionExternaSubtitulo =>
      'Completa la orden desde tu navegador web institucional o con el departamento contable de tu iglesia usando la referencia oficial.';

  @override
  String get abrirPortalFacturacionWeb =>
      'Abrir Portal de Facturación en Navegador';

  @override
  String get solicitarFacturaPorCorreo =>
      'Enviar / Solicitar Factura por Correo';

  @override
  String facturaEnviadaCorreoConfirmacion(String ref) {
    return 'Solicitud de facturación preparada para la referencia $ref.';
  }

  @override
  String get datosReferenciaContableB2B =>
      'Datos Institucionales de Referencia Contable';

  @override
  String get avisoRedireccionWebDonacion =>
      'En cumplimiento con las normativas de seguridad, tu ofrenda o donación se completará íntegramente en el portal web seguro de tu congregación (vía navegador seguro del sistema) con 0% de retención.';

  @override
  String get continuarPortalWebOfrendas =>
      'Continuar al Portal Web de Ofrendas';

  @override
  String get abriendoPortalSeguroOdoo => 'Abriendo portal web seguro...';

  @override
  String get completarAporteEnNavegadorDesc =>
      'Completa tu aporte en la ventana segura del navegador. Al finalizar regresarás automáticamente a ATRIO.';

  @override
  String get abrirPortalWebSeguro => 'Abrir Portal Web Seguro';

  @override
  String get gratitudPastoralTitulo => '¡Gracias por tu Generosidad!';

  @override
  String get gratitudPastoralSubtitulo =>
      'Tu ofrenda ha sido recibida y registrada exitosamente en el sistema ministerial de tu congregación.';

  @override
  String estadoVerificadoEnOdoo(String estado) {
    return 'Estado verificado en Odoo 19: $estado';
  }

  @override
  String get portalWebExternoOdoo =>
      'Portal Web Oficial (SFSafariViewController / Chrome Tabs)';

  @override
  String get kycStatusDraftTitle =>
      'Verificación Institucional Pendiente de Inicio (Borrador)';

  @override
  String get kycStatusDraftDesc =>
      'La recaudación de ofrendas se encuentra oculta en la aplicación. Para habilitarla, carga en Odoo 19 la documentación institucional (RD: RNC ISFL Ley 122-05 | HN: Personería Jurídica y RTN) y la cuenta bancaria oficial de la iglesia.';

  @override
  String get kycStatusPendingTitle => 'Validación en curso (KYC Institucional)';

  @override
  String get kycStatusPendingDesc =>
      'El equipo legal de ATRIO está verificando la documentación legal (ISFL Ley 122-05 / Personería Jurídica) y la cuenta bancaria institucional de tu congregación. El botón de ofrendas se activará al aprobarse.';

  @override
  String get kycStatusApprovedTitle => 'Congregación Verificada (KYC Aprobado)';

  @override
  String get kycStatusApprovedDesc =>
      'Documentación legal e institucional validada. Recepción de ofrendas y pasarela web oficial activas.';

  @override
  String get kycStatusSuspendedTitle =>
      'Recaudación Suspendida por Auditoría Legal';

  @override
  String get kycStatusSuspendedDesc =>
      'Se han detectado inconsistencias o revisiones pendientes en la documentación legal de la congregación. La recepción de ofrendas ha sido desactivada temporalmente.';

  @override
  String get donacionesDeshabilitadasKycTitulo =>
      'Ofrendas en Proceso de Habilitación';

  @override
  String get donacionesDeshabilitadasKycMensaje =>
      'Tu congregación se encuentra completando el proceso de validación legal e institucional (KYC) en ATRIO. El módulo de ofrendas estará disponible tan pronto concluya la verificación.';

  @override
  String get ofrendarACongregacion => 'Ofrendar a la congregación';

  @override
  String get ofrendarSubtituloVerificado =>
      'Aporte voluntario y diezmos (Entidad verificada)';

  @override
  String get ugcReportarContenido => 'Reportar contenido inapropiado';

  @override
  String get ugcBloquearUsuario => 'Bloquear autor / contenido';

  @override
  String get ugcMotivoReporteTitulo => 'Reportar contenido';

  @override
  String get ugcMotivoReporteSubtitulo =>
      'Selecciona el motivo por el cual deseas reportar esta publicación al equipo de moderación de ATRIO:';

  @override
  String get ugcMotivoOfensivo => 'Lenguaje ofensivo o inapropiado';

  @override
  String get ugcMotivoSpam => 'Spam o información engañosa';

  @override
  String get ugcMotivoAcoso => 'Acoso o conducta abusiva';

  @override
  String get ugcReporteEnviadoExito =>
      'Reporte enviado. Nuestro equipo de moderación revisará el contenido en menos de 24 horas.';

  @override
  String get ugcUsuarioBloqueadoExito =>
      'Autor bloqueado. Sus publicaciones han sido ocultadas de tu vista inmediatamente.';

  @override
  String get ugcPoliticaToleranciaCeroTitulo =>
      'Política de Contenido Generado por el Usuario (UGC) y Tolerancia Cero';

  @override
  String get ugcPoliticaToleranciaCeroParrafo =>
      'ATRIO mantiene una política de tolerancia cero frente a contenido objetable, difamatorio, abusivo, discriminatorio o fraudulento en muros comunitarios, avisos y peticiones pastorales. Los usuarios pueden reportar publicaciones inapropiadas y bloquear de inmediato a cualquier autor abusivo desde el menú de opciones de cada contenido. El equipo de moderación actúa sobre los reportes en un plazo máximo de 24 horas eliminando el contenido infractor y suspendiendo la cuenta responsable.';

  @override
  String get ugcAvisoToleranciaCeroSolicitud =>
      'Compromiso comunitario (EULA): ATRIO aplica tolerancia cero ante lenguaje ofensivo, spam o abuso. Las solicitudes infractoras serán eliminadas y la cuenta podrá ser suspendida.';

  @override
  String direccionItem(String direccion) {
    return '• Dirección de envío: $direccion';
  }

  @override
  String get perfilIglesiaAprobada => 'Iglesia aprobada';

  @override
  String get perfilPendienteAprobacion => 'Pendiente de aprobación';

  @override
  String get perfilCambioEnRevision => 'Cambio en revisión';

  @override
  String get perfilSinCongregacion => 'Sin congregación';

  @override
  String get perfilBadgeAprobada => 'Aprobada';

  @override
  String get perfilCongregacionActiva => 'Congregación activa';

  @override
  String get perfilCongregacionActivaDesc =>
      'Perteneces activamente a esta congregación. Tu membresía está verificada y tienes acceso pleno a peticiones pastorales, solicitudes y actividades.';

  @override
  String get perfilVerDetallesIglesia => 'Ver detalles de iglesia';

  @override
  String get perfilBadgeEnRevision => 'En revisión';

  @override
  String get perfilSolicitudMembresia => 'Solicitud de membresía';

  @override
  String perfilMembresiaPendienteDesc(String iglesia) {
    return 'Perteneces a $iglesia, pero tu aprobación se encuentra actualmente pendiente por parte de la administración.';
  }

  @override
  String get perfilVerEstadoSolicitud => 'Ver estado de solicitud';

  @override
  String get perfilBadgeTrasladoEnCurso => 'Traslado en curso';

  @override
  String get perfilCambioCongregacion => 'Cambio de congregación';

  @override
  String get perfilCambioCongregacionDesc =>
      'Tu solicitud para trasladarte a una nueva congregación está en proceso de revisión por la administración.';

  @override
  String get perfilConsultarEstado => 'Consultar estado';

  @override
  String get perfilBadgeSinVincular => 'Sin vincular';

  @override
  String get perfilSinCongregacionDesc =>
      'Aún no perteneces a una comunidad eclesial en ATRIO. Elige tu congregación para participar de las actividades y servicios pastorales.';

  @override
  String get perfilBuscarUnirseIglesia => 'Buscar y unirse a una iglesia';

  @override
  String get perfilEstadoMembresiaAprobadaActiva =>
      'Estado: Membresía aprobada y activa';

  @override
  String get perfilDetalleMembresiaModal =>
      'Formas parte activa de esta congregación. Desde ATRIO puedes interactuar con tu pastor, realizar solicitudes y participar en eventos.';

  @override
  String get perfilBadgeLider => 'LÍDER';

  @override
  String get perfilGestionCuidadoCongregacion =>
      'Gestión y cuidado de la congregación';

  @override
  String get perfilSubtituloBandejaSolicitudes =>
      'Atención y respuesta pastoral a feligreses';

  @override
  String get perfilSubtituloAvisos => 'Publicar comunicados y avisos clave';

  @override
  String get perfilSubtituloGrupos => 'Segmentación de ministerios y membresía';

  @override
  String get perfilSubtituloCentroModeracion =>
      'Auditar contenidos marcados y bloqueados';

  @override
  String get perfilSubtituloPalabrasRestringidas =>
      'Reglas automáticas flag y block';

  @override
  String get perfilBotonEditarDatosTooltip => 'Editar mis datos personales';

  @override
  String get perfilBotonIniciarSesionTooltip => 'Iniciar sesión en ATRIO';

  @override
  String get comunicadoNuevo => 'Nuevo comunicado';

  @override
  String get comunicadoNuevoHeader => 'NUEVO COMUNICADO';

  @override
  String get comunicadoRemitenteDefault => 'Comunidad ATRIO';

  @override
  String get comunicadoVerTodas => 'Ver todas';

  @override
  String get avisoPredeterminado => 'Aviso';

  @override
  String compartirUbicacionMensaje(String iglesia, String plusCode) {
    return 'Ubicación de $iglesia: $plusCode';
  }

  @override
  String asuntoCorreoPlusCode(String iglesia) {
    return 'Plus Code de $iglesia';
  }

  @override
  String cuerpoCorreoPlusCode(String mensaje) {
    return '$mensaje\\n\\nPuedes buscar este código directamente en Google Maps.';
  }

  @override
  String get iglesiaVerificadaTooltip => 'Congregación verificada';

  @override
  String resenasCalificacionSemantics(String rating, int count) {
    return 'Calificación $rating de 5, basada en $count reseñas';
  }

  @override
  String get explorarEnElMapa => 'Explorar en el mapa';

  @override
  String get dailyWordChannelName => 'Palabra y Oración del Día';

  @override
  String get dailyWordChannelDescription =>
      'Notificaciones diarias matutinas con versículos y oraciones';

  @override
  String get dailyPrayerMorningTitle => 'Oración Matutina';

  @override
  String get dailyPrayerAmenAction => 'Amén ›';

  @override
  String get dailyPrayerDefaultBody =>
      'Oh Señor, en estos tiempos difíciles para el mundo, te pido que me des la fuerza para no desfallecer ante la adversidad y mantener mi fe en Ti.';

  @override
  String get dailyPrayerRef1 => 'Filipenses 4:6-7';

  @override
  String get dailyPrayerRef2 => 'Isaías 40:31';

  @override
  String get dailyPrayerBody2 =>
      'Señor, hoy espero en Ti. Renueva mis fuerzas para correr sin cansarme y caminar sin fatigarme.';

  @override
  String get dailyPrayerRef3 => 'Salmos 23:1';

  @override
  String get dailyPrayerBody3 =>
      'Padre, Tú eres mi pastor y nada me faltará. Guía mis pasos este día y dame descanso en Tu presencia.';

  @override
  String get dailyPrayerRef4 => 'Josué 1:9';

  @override
  String get dailyPrayerBody4 =>
      'Dios mío, ayúdame a ser fuerte y valiente hoy. No temeré, porque Tú estás conmigo dondequiera que vaya.';

  @override
  String get dailyPrayerRef5 => 'Lamentaciones 3:22-23';

  @override
  String get dailyPrayerBody5 =>
      'Gracias, Señor, porque Tus misericordias son nuevas cada mañana. Grande es Tu fidelidad sobre mi vida.';

  @override
  String get dailyPrayerRef6 => 'Proverbios 3:5-6';

  @override
  String get dailyPrayerBody6 =>
      'Señor, confío en Ti de todo corazón y no en mi propia prudencia. Endereza hoy mis veredas.';

  @override
  String get dailyPrayerRef7 => 'Mateo 11:28';

  @override
  String get dailyPrayerBody7 =>
      'Jesús, vengo a Ti con mis cargas. Dame Tu descanso y llena mi corazón de paz en este nuevo día.';

  @override
  String get donacionDisponibleProximamenteTitulo => 'Disponible próximamente';

  @override
  String get donacionDisponibleProximamenteMensaje =>
      'Esta opción estará disponible próximamente. Actualmente nos encontramos en etapa de prueba mientras se completa la verificación legal y técnica de las congregaciones.';

  @override
  String get avisoPasarelaExternaTienda =>
      'De conformidad con las directrices de la plataforma para bienes físicos, el pago de tu orden se procesará en la pasarela web segura oficial de Odoo (PayPal / Tarjeta con 0% de comisión).';

  @override
  String get irAPasarelaPagoSegura => 'Ir a Pagar al Portal Seguro';

  @override
  String get abriendoPasarelaTienda => 'Abriendo pasarela de pago segura...';

  @override
  String get amen => 'Amén';

  @override
  String get irAlCapitulo => 'Ir al capítulo';

  @override
  String get oracionMatutinaSubtitulo => 'Oración y devocional diario';

  @override
  String get qrIglesiaTooltip =>
      'Código QR oficial de la congregación (toca para ampliar)';

  @override
  String get qrOficialIglesiaTitulo => 'Código QR Oficial';

  @override
  String get qrOficialIglesiaSubtitulo =>
      'Muestra este código para que otros feligreses o visitantes se unan a esta iglesia en ATRIO.';

  @override
  String get copiarEnlaceInvitacion => 'Copiar enlace de invitación';

  @override
  String get enlaceInvitacionCopiado =>
      '¡Enlace de invitación copiado al portapapeles!';

  @override
  String get compartirInvitacion => 'Compartir';

  @override
  String asuntoInvitacionIglesia(String iglesia) {
    return 'Invitación a $iglesia en ATRIO';
  }

  @override
  String mensajeWhatsAppInvitacionIglesia(String iglesia, String url) {
    return '¡Hola! Te invito a unirte a $iglesia en la aplicación ATRIO:\n$url';
  }

  @override
  String cuerpoCorreoInvitacionIglesia(String iglesia, String url) {
    return '¡Hola!\n\nTe invito a formar parte de nuestra congregación en $iglesia a través de la aplicación ATRIO.\n\nPuedes unirte directamente usando este enlace de invitación:\n$url\n\n¡Te esperamos!';
  }

  @override
  String get errorCargarQrIglesia =>
      'No se pudo cargar el código QR de la congregación.';

  @override
  String get dailyPrayerEveningTitle => 'Palabra y Oración Vespertina';

  @override
  String get notificacionesVersiculoDiario =>
      'Notificaciones del Versículo del Día';

  @override
  String get notificacionesVersiculoDiarioDesc =>
      'Recibe versículos bíblicos y oraciones para fortalecer tu fe en comunidad.';

  @override
  String get primeraHoraNotificacion => 'Primera notificación (Mañana)';

  @override
  String get primeraHoraNotificacionDesc =>
      'Porción matutina para comenzar el día en la presencia de Dios.';

  @override
  String get dobleNotificacionDiaria => 'Doble notificación diaria';

  @override
  String get dobleNotificacionDiariaDesc =>
      'Activa un segundo recordatorio opcional con una palabra para la tarde.';

  @override
  String get segundaHoraNotificacion => 'Segunda notificación (Tarde/Noche)';

  @override
  String get segundaHoraNotificacionDesc =>
      'Horario vespertino para renovar tu espíritu y continuar la jornada.';

  @override
  String get seleccionarHora => 'Seleccionar hora';

  @override
  String get seleccionarSegundaHora => 'Seleccionar segunda hora';

  @override
  String horaNotificacionActualizada(String hora) {
    return 'Horario de notificación actualizado a las $hora';
  }

  @override
  String get dobleNotificacionActivada => 'Doble notificación diaria activada';

  @override
  String get dobleNotificacionDesactivada =>
      'Doble notificación diaria desactivada';

  @override
  String get cancelarSolicitudCambio => 'Cancelar solicitud de cambio';

  @override
  String get cancelarSolicitudCambioDesc =>
      '¿Deseas cancelar la solicitud de cambio? Permanecerás como miembro activo en tu congregación actual.';

  @override
  String get permanecerEnMiIglesia => 'Permanecer en mi iglesia';

  @override
  String get continuarConCambio => 'Continuar con el cambio';

  @override
  String get solicitudCambioCanceladaExito =>
      'Solicitud de cambio cancelada. Permaneces en tu congregación.';

  @override
  String get cancelarSolicitudMembresia => 'Cancelar solicitud de ingreso';

  @override
  String get cancelarSolicitudMembresiaDesc =>
      '¿Deseas cancelar tu solicitud de ingreso a esta congregación?';

  @override
  String get cancelarPeticionPastoral => 'Cancelar petición';

  @override
  String get confirmarCancelarPeticion =>
      '¿Deseas cancelar esta petición pastoral? Ya no será procesada por el equipo ministerial.';

  @override
  String get peticionCanceladaExito => 'Petición cancelada exitosamente';

  @override
  String get noSePudoCancelar =>
      'No se pudo cancelar la solicitud. Intenta nuevamente.';

  @override
  String get peticionYaEnProgresoError =>
      'Esta petición ya fue tomada por tu iglesia y no puede cancelarse.';

  @override
  String get estadoCancelada => 'Cancelada';

  @override
  String get estadoCanceladas => 'Canceladas';

  @override
  String get radioCristiana => 'Radio Cristiana';

  @override
  String get denominacionCristiana => 'Cristiana';

  @override
  String get frecuenciaOnline => 'Online';

  @override
  String get paisAR => 'Argentina';

  @override
  String get paisBO => 'Bolivia';

  @override
  String get paisBR => 'Brasil';

  @override
  String get paisCL => 'Chile';

  @override
  String get paisCO => 'Colombia';

  @override
  String get paisCR => 'Costa Rica';

  @override
  String get paisCU => 'Cuba';

  @override
  String get paisDO => 'República Dominicana';

  @override
  String get paisEC => 'Ecuador';

  @override
  String get paisES => 'España';

  @override
  String get paisGT => 'Guatemala';

  @override
  String get paisHN => 'Honduras';

  @override
  String get paisMX => 'México';

  @override
  String get paisNI => 'Nicaragua';

  @override
  String get paisPA => 'Panamá';

  @override
  String get paisPE => 'Perú';

  @override
  String get paisPR => 'Puerto Rico';

  @override
  String get paisPY => 'Paraguay';

  @override
  String get paisSV => 'El Salvador';

  @override
  String get paisUS => 'Estados Unidos';

  @override
  String get paisUY => 'Uruguay';

  @override
  String get paisVE => 'Venezuela';

  @override
  String get privacidadYDatosDeUso => 'Privacidad y datos de uso';

  @override
  String get compartirDatosDeUsoAnonimos => 'Compartir estadísticas de uso';

  @override
  String get compartirDatosDeUsoAnonimosDesc =>
      'Nos ayuda a mejorar ATRIO midiendo qué pantallas y funciones usas. Nunca se envía el contenido de tus peticiones ni datos personales.';

  @override
  String get errorPermisoCamara =>
      'Se necesita permiso de acceso a la cámara para escanear el código QR.';

  @override
  String get errorHardwareCamara =>
      'No se pudo acceder a la cámara en este dispositivo.';

  @override
  String get abrirAjustesDispositivo => 'Abrir Ajustes';

  @override
  String get pastoral => 'Pastoral';

  @override
  String get miPerfil => 'Mi perfil';

  @override
  String get pulsoDeAtencion => 'Pulso de Atención Hoy';

  @override
  String get porAtender => 'Por atender';

  @override
  String get avisosActivos => 'Avisos activos';

  @override
  String get gruposActivos => 'Grupos';

  @override
  String get cuidadoPastoral => 'Cuidado Pastoral y Analítica';

  @override
  String get comunicacionMembresia => 'Comunicación y Membresía';

  @override
  String get difusionCampanas => 'Difusión y Campañas';

  @override
  String get herramientasRapidas => 'Herramientas Rápidas';

  @override
  String get subtituloPanelPastoral =>
      'Métricas, ofrendas, KYC y resumen en tiempo real';

  @override
  String get nuevaPredica => 'Nueva Prédica';

  @override
  String get sinGruposConfigurados => 'No hay grupos configurados';

  @override
  String get comunidadAtrio => 'Comunidad Atrio';

  @override
  String miembrosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '1 miembro',
      zero: '0 miembros',
    );
    return '$_temp0';
  }

  @override
  String get reducirTamanoLetra => 'Reducir tamaño de letra';

  @override
  String get aumentarTamanoLetra => 'Aumentar tamaño de letra';

  @override
  String get restablecerTamanoLetra => 'Restablecer tamaño de letra';

  @override
  String tamanoLetraActual(int size) {
    return '$size pt';
  }

  @override
  String get introTitulo1 => 'Encuentra tu\ncomunidad de fe';

  @override
  String get introSubtitulo1 => 'Descubre iglesias cercanas.';

  @override
  String get introTitulo2 => 'Vive tu fe\nen comunidad';

  @override
  String get introSubtitulo2 => 'Recibe noticias, actividades\ny mensajes.';

  @override
  String get introTitulo3 => 'Todo más\ncerca de ti';

  @override
  String get introSubtitulo3 => 'Solicita orientación,\noración y servicios.';

  @override
  String get introTitulo4 => 'Crece y comparte\ntu fe';

  @override
  String get introSubtitulo4 => 'Accede a reflexiones,\ncursos y recursos.';

  @override
  String get introSaltar => 'Saltar';

  @override
  String get introSiguiente => 'Siguiente';

  @override
  String get introComenzar => 'Comenzar';

  @override
  String get verificacionComunicadosCooldown =>
      'Verificación de comunicados (Cooldown)';

  @override
  String get verificacionComunicadosDesc =>
      'Tiempo mínimo de espera entre revisiones automáticas al cambiar de pantalla. Protege la batería y optimiza datos móviles.';

  @override
  String cooldownMinutos(int minutes) {
    return '$minutes min';
  }

  @override
  String get cooldownRapido => '2 min (Rápido)';

  @override
  String get cooldownRecomendado => '3 min (Recomendado)';

  @override
  String get cooldownAhorro => '5 min (Ahorro)';

  @override
  String get comunidadYValoracion => 'Comunidad y valoración';

  @override
  String get calificarApp => 'Calificar la app';

  @override
  String get calificarAppDesc => 'Cuéntanos tu experiencia en la tienda';

  @override
  String get compartirApp => 'Compartir ATRIO';

  @override
  String get compartirAppDesc => 'Invita a familiares y amigos a unirse';

  @override
  String get compartirAppAsunto => 'Te invito a conocer ATRIO';

  @override
  String compartirAppMensaje(String url) {
    return 'Vive tu fe en comunidad con ATRIO. Descárgala aquí: $url';
  }

  @override
  String get compartirAppPorWhatsApp => 'Compartir por WhatsApp';

  @override
  String get compartirAppPorCorreo => 'Compartir por correo';

  @override
  String get copiarEnlaceDescarga => 'Copiar enlace de descarga';

  @override
  String get enlaceDescargaCopiado =>
      'Enlace de descarga copiado al portapapeles';

  @override
  String get noSePudoAbrirTienda =>
      'No se pudo abrir la tienda de aplicaciones.';

  @override
  String get qrMembresiaPendienteError =>
      'Tu membresía en esta congregación aún está pendiente de aprobación pastoral. El código QR oficial estará disponible una vez sea aprobada.';

  @override
  String get qrRequiereSesionError =>
      'Inicia sesión para ver y compartir el código QR oficial de tu congregación.';

  @override
  String get qrSinIglesiaAsignadaError =>
      'Aún no tienes una congregación aprobada asignada para generar el código QR oficial.';

  @override
  String get acercaDe => 'Acerca de';

  @override
  String get informacionDelDesarrollador => 'Información del desarrollador';

  @override
  String get desarrollador => 'Desarrollador';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get github => 'GitHub';

  @override
  String get copiar => 'Copiar';

  @override
  String get copiadoAlPortapapeles => 'Copiado al portapapeles';

  @override
  String get yaTengoCuenta => 'Ya tengo cuenta';

  @override
  String get yaTengoCuentaBannerTitulo => '¿Ya tenías una cuenta en Atrio?';

  @override
  String get yaTengoCuentaBannerSubtitulo =>
      'Si entraste con Apple usando \"Ocultar mi correo\", une tu acceso actual con tu cuenta habitual para recuperar tu iglesia y membresía.';

  @override
  String get unirCuentaTitulo => 'Unir con tu cuenta existente';

  @override
  String get unirCuentaSubtitulo =>
      'Ingresa el correo y contraseña de tu cuenta habitual de Atrio para transferir tu acceso social y recuperar tu congregación.';

  @override
  String get unirCuentaCorreoLabel => 'Correo de tu cuenta habitual';

  @override
  String get unirCuentaCorreoHint => 'tu.correo@ejemplo.com';

  @override
  String get unirCuentaContrasenaLabel => 'Contraseña';

  @override
  String get unirCuentaBotonUnir => 'Unir mi cuenta';

  @override
  String get unirCuentaUniendo => 'Uniendo cuenta...';

  @override
  String get unirCuentaNotaSoloGoogle =>
      'Si antes solo entrabas con Google y no tenías contraseña, toca \"¿Olvidaste tu contraseña?\" para crear una, o entra con Google y vincula Apple desde tu Perfil.';

  @override
  String get unirCuentaOlvidasteContrasena => '¿Olvidaste tu contraseña?';

  @override
  String get unirCuentaIngresaCorreoParaReset =>
      'Escribe primero el correo de tu cuenta habitual para enviarte el enlace de contraseña.';

  @override
  String get unirCuentaResetEnviado =>
      'Si ese correo está registrado, enviamos instrucciones para crear o restablecer tu contraseña.';

  @override
  String unirCuentaExitoBienvenida(String nombre) {
    return 'Bienvenido de vuelta a Atrio, $nombre';
  }

  @override
  String get unirCuentaYaUnidaTrasCorte =>
      'Tu cuenta ya fue unida. Pulsa de nuevo \"Continuar con Apple\" o \"Continuar con Google\" para entrar.';

  @override
  String get unirCuentaErrorCredenciales => 'Correo o contraseña incorrectos.';

  @override
  String get unirCuentaErrorCamposFaltantes =>
      'Completa tu correo y contraseña para continuar.';

  @override
  String get unirCuentaErrorNoVinculable =>
      'Esta cuenta interna o administrativa no puede vincularse desde la app.';

  @override
  String get unirCuentaErrorCuentaConActividad =>
      'La otra cuenta ya tiene actividad registrada. Contacta a soporte para unirlas.';

  @override
  String get unirCuentaErrorProveedorYaVinculado =>
      'Tu cuenta habitual ya tiene vinculado otro acceso de Google o Apple.';

  @override
  String get unirCuentaErrorMismaCuenta =>
      'Esta sesión ya corresponde a la cuenta indicada.';

  @override
  String get unirCuentaErrorServicioNoDisponible =>
      'El servicio de verificación no está disponible en este momento. Intenta nuevamente.';

  @override
  String get unirCuentaErrorConexion =>
      'Sin conexión con el servidor. Verifica tu internet e intenta nuevamente.';

  @override
  String get accesosVinculados => 'Accesos vinculados';

  @override
  String get accesosVinculadosSubtitulo =>
      'Conecta Apple o Google para entrar más rápido a tu congregación sin perder tu historial.';

  @override
  String get proveedorGoogle => 'Google';

  @override
  String get proveedorApple => 'Apple';

  @override
  String get proveedorVinculado => 'Vinculado';

  @override
  String get vincularGoogle => 'Vincular Google';

  @override
  String get vincularApple => 'Vincular Apple';

  @override
  String get accesoGoogleVinculadoExito =>
      'Tu acceso con Google quedó vinculado a tu cuenta.';

  @override
  String get accesoAppleVinculadoExito =>
      'Tu acceso con Apple quedó vinculado a tu cuenta.';

  @override
  String get vincularErrorTokenInvalido =>
      'No se pudo validar tu acceso social. Intenta nuevamente.';

  @override
  String get vincularErrorCuentaConActividad =>
      'Ese acceso social ya pertenece a otra cuenta con actividad. Contacta a soporte.';

  @override
  String get vincularErrorProveedorYaVinculado =>
      'Tu cuenta ya tiene vinculado otro acceso de este proveedor.';

  @override
  String bibliaMostrandoResultadosConLimite(String mostrados, String limite) {
    return 'Mostrando $mostrados de $limite+ resultados';
  }

  @override
  String bibliaMostrandoResultadosDeTotal(String mostrados, String total) {
    return 'Mostrando $mostrados de $total resultados';
  }

  @override
  String bibliaResultadosEncontradosCount(int count, String totalFormateado) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$totalFormateado resultados encontrados',
      one: '1 resultado encontrado',
    );
    return '$_temp0';
  }

  @override
  String get bibliaCargandoMasResultados => 'Cargando más resultados...';

  @override
  String bibliaLimiteResultadosAlcanzado(String limite) {
    return 'Se alcanzó el límite de $limite resultados. Prueba agregando otra palabra o una frase más específica para una búsqueda más precisa.';
  }

  @override
  String get bibliaErrorCargarMasResultados =>
      'No se pudieron cargar más resultados. Verifica tu conexión.';

  @override
  String get bibliaErrorBusquedaConexion =>
      'No se pudo completar la búsqueda. Verifica tu conexión a internet.';
}
