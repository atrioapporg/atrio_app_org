import 'package:atrio/atrio_api.dart';
import 'package:atrio/data/atrio_database_helper.dart';
import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/main.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/providers/ajustes_provider.dart';
import 'package:atrio/providers/iglesia_provider.dart';
import 'package:atrio/providers/join_church_provider.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/servicios/auth_service.dart';
import 'package:atrio/widgets/atrio_connectivity_alert.dart';
import 'package:atrio/widgets/church_join_confirmation_modal.dart';
import 'package:atrio/widgets/church_qr_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'crear_cuenta_screen.dart';
import 'iglesia_pendiente_activacion_screen.dart';
import 'inicio_atrio_screen.dart';
import 'recuperar_clave_screen.dart';
import 'tradicion_cristiana_screen.dart';

/// ==============================================================================
/// PANTALLA DE ACCESO ATRIO (INICIO DE SESIÓN / REGISTRO)
/// ==============================================================================
/// Principios de UX/UI aplicados (Guía Heurística de Nielsen & Minimalismo Funcional):
/// 1. Minimalismo funcional: Eliminación de redundancias, iconos innecesarios y dobles títulos.
/// 2. Jerarquía visual ("Un solo primario"): Un botón principal de acción clara ('Iniciar Sesión')
///    y acciones secundarias consistentes sin competir (Google y Apple en fila unificada).
/// 3. Visibilidad del estado del sistema: Indicadores en vivo en el botón ('Iniciando sesión...',
///    spinner y confirmación '¡Listo!') evitando dobles envíos y dudas en el usuario.
/// 4. Campos de entrada optimizados: Altura estándar, bordes suaves, navegación de teclado fluida,
///    toggle de visibilidad de contraseña y auto-completado.
/// 5. Adaptabilidad responsiva: Composición fluida sin 'overflows' ante el teclado ni en pantallas pequeñas.
/// ==============================================================================
class InicioSesionScreen extends StatefulWidget {
  static const routeName = 'inicio_sesion_screen';

  const InicioSesionScreen({super.key});

  @override
  State<InicioSesionScreen> createState() => _InicioSesionScreenState();
}

class _InicioSesionScreenState extends State<InicioSesionScreen> {
  // Paleta oficial y tokens de diseño ATRIO
  static const Color azulFondo = Color(0xFF072B4F);
  static const Color amarilloOro = Color(0xFFE5A023);
  static const Color superficieBlanca = Color(0xFFFFFFFF);
  static const Color superficieCampo = Color(0xFFF8FAFC);
  static const Color grisBorde = Color(0xFFE2E8F0);
  static const Color textoGris = Color(0xFF64748B);
  static const Color textoOscuro = Color(0xFF0F172A);
  static const Color azulLink = Color(0xFF0284C7);
  static const Color verdeExito = Color(0xFF16A34A);

  // Estados de carga y confirmación
  bool _isLoadingGoogle = false;
  bool _isLoadingApple = false;
  bool _isLoadingCredentials = false;
  bool _isLoginSuccess = false;

  // Botón Sign in with Apple oculto únicamente en dispositivos Android.
  bool get _mostrarLoginApple =>
      kIsWeb || defaultTargetPlatform != TargetPlatform.android;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;

  bool get _isProcessing =>
      _isLoadingGoogle || _isLoadingApple || _isLoadingCredentials;

  // Instancia de GoogleSignIn centralizada y unificada
  GoogleSignIn get _googleSignIn => AuthService.googleSignIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final userProvider = context.read<UserProvider>();
        final bool autoLogueado = await userProvider.tryAutoLogin();
        if (autoLogueado && mounted) {
          await _redirigirUsuarioPostLogin(esAutoLogin: true);
          return;
        }

        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        if (isLoggedIn && mounted) {
          await _redirigirUsuarioPostLogin(esAutoLogin: true);
        }
      } catch (e) {
        debugPrint('[AUTH] Error verificando sesión inicial: $e');
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;
    final topPadding = mediaQuery.padding.top;
    final bottomInset = mediaQuery.padding.bottom;
    final ajustesProvider = context.watch<AjustesProvider>();
    final l10n = AppLocalizations.of(context);

    // Altura responsiva del hero fotográfico superior
    final double heroHeight = (screenHeight * 0.40).clamp(240.0, 360.0);
    final bool isCompact = screenHeight < 720;

    return Scaffold(
      backgroundColor: const Color(0xFF072B4F),
      body: Stack(
        children: [
          // ===================================================================
          // 1. CAPA DE FONDO: Fotografía inmersiva de la iglesia al atardecer
          // ===================================================================
          Positioned.fill(
            child: Image.asset(
              'assets/images/login_fondo_iglesia.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/login_header_mujer_limpia.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF03182E),
                            Color(0xFF072B4F),
                            Color(0xFF093660),
                            Color(0xFF041C35),
                          ],
                          stops: [0.0, 0.42, 0.82, 1.0],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ===================================================================
          // 2. CAPA DE OVERLAY CINEMÁTICO Y GRADIENTE DE CONTRASTE (UI/UX)
          // ===================================================================
          // Garantiza contraste accesible WCAG AAA para títulos, botones y barra
          // superior, permitiendo apreciar la arquitectura y los reflejos dorados.
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.50),
                    Colors.black.withValues(alpha: 0.15),
                    const Color(0xFF04182C).withValues(alpha: 0.68),
                    const Color(0xFF020E1A).withValues(alpha: 0.94),
                  ],
                  stops: const [0.0, 0.32, 0.62, 1.0],
                ),
              ),
            ),
          ),

          // ===================================================================
          // 4. BARRA SUPERIOR: Logo ATRIO + Selector de Idioma
          // ===================================================================
          Positioned(
            top: topPadding + 6,
            left: screenWidth > 600 ? 32 : 18,
            right: screenWidth > 600 ? 32 : 18,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo_encabezado_sinfondo.png',
                  height: isCompact ? 32 : 36,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/logo_encabezado.png',
                      height: isCompact ? 32 : 36,
                      fit: BoxFit.contain,
                    );
                  },
                ),
                _buildLanguageSelector(
                  context,
                  ajustesProvider,
                  isCompact: isCompact,
                ),
              ],
            ),
          ),

          // ===================================================================
          // 5. BLOQUE DE CONTENIDO: Bienvenida, Botones y Cumplimiento
          // ===================================================================
          Positioned(
            top: heroHeight - (isCompact ? 18 : 10),
            left: 0,
            right: 0,
            bottom: bottomInset > 0 ? bottomInset : 8,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth > 600 ? 32 : 24,
                            ),
                            child: Column(
                              children: [
                                const Spacer(flex: 1),
                                // Título principal
                                Text(
                                  l10n?.bienvenida ?? 'Bienvenido a Atrio',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isCompact ? 24 : 28,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                // Subtítulo
                                Text(
                                  l10n?.subtituloBienvenida ??
                                      'Un espacio para vivir y compartir tu fe',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: isCompact ? 15 : 16,
                                    fontWeight: FontWeight.w400,
                                    height: 1.25,
                                  ),
                                ),
                                const Spacer(flex: 1),

                                // Botón 1: Continuar con Google
                                _buildPillButton(
                                  title: 'Continuar con Google',
                                  backgroundColor: Colors.white,
                                  textColor: const Color(0xFF072B4F),
                                  icon: Image.asset(
                                    'assets/images/google_logo.png',
                                    width: 28.8,
                                    height: 28.8,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(
                                          Icons.g_mobiledata,
                                          size: 25.2,
                                          color: Color(0xFF072B4F),
                                        ),
                                  ),
                                  isLoading: _isLoadingGoogle,
                                  onTap: _isProcessing ? null : _iniciarSesionGoogle,
                                  isCompact: isCompact,
                                ),
                                SizedBox(height: isCompact ? 24 : 32),

                                // Botón 2: Acceder con Apple ID
                                if (_mostrarLoginApple) ...[
                                  _buildPillButton(
                                    title:
                                        l10n?.accederConAppleId ??
                                        'Acceder con Apple ID',
                                    backgroundColor: Colors.black,
                                    textColor: Colors.white,
                                    icon: const FaIcon(
                                      FontAwesomeIcons.apple,
                                      color: Colors.white,
                                      size: 25.2,
                                    ),
                                    isLoading: _isLoadingApple,
                                    onTap: _isProcessing
                                        ? null
                                        : () {
                                            if (defaultTargetPlatform ==
                                                TargetPlatform.android) {
                                              _mostrarAvisoAndroidApple(context);
                                              return;
                                            }
                                            _iniciarSesionApple();
                                          },
                                    isCompact: isCompact,
                                  ),
                                  SizedBox(height: isCompact ? 24 : 32),
                                ],

                                // Botón 3: Iniciar sesión (Credenciales)
                                _buildPillButton(
                                  title: 'Iniciar sesión',
                                  backgroundColor: const Color(0xFF0A335C)
                                      .withValues(alpha: 0.35),
                                  textColor: Colors.white,
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.45),
                                    width: 1.2,
                                  ),
                                  icon: const Icon(
                                    Icons.person_rounded,
                                    color: Colors.white,
                                    size: 25.2,
                                  ),
                                  isLoading: _isLoadingCredentials,
                                  onTap: _isProcessing
                                      ? null
                                      : () => _mostrarModalInicioSesionCredenciales(
                                          context,
                                        ),
                                  isCompact: isCompact,
                                ),
                                const Spacer(flex: 1),

                                // Nota de privacidad Odoo ERP
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    l10n?.avisoPrivacidadOdoo ?? 'Al continuar, vinculas tu cuenta de forma segura con el servidor eclesial de ATRIO en Odoo ERP.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.65),
                                      fontSize: isCompact ? 10 : 11.5,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(height: isCompact ? 6 : 10),

                                // Enlaces de Términos y Privacidad
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: _mostrarTerminosDeUso,
                                      child: Text(
                                        l10n?.terminosDeUso ?? 'Términos de uso',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.9),
                                          fontSize: isCompact ? 11 : 12.5,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(
                                        '•',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.6),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _mostrarPoliticaPrivacidad,
                                      child: Text(
                                        l10n?.privacidad ?? 'Privacidad',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.9),
                                          fontSize: isCompact ? 11 : 12.5,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: isCompact ? 4 : 6),

                                // Enlace Eliminar mis datos
                                GestureDetector(
                                  onTap: () => _mostrarSolicitudEliminacionDatos(context),
                                  child: Text(
                                    l10n?.eliminarMisDatos ?? 'Eliminar mis datos',
                                    style: TextStyle(
                                      color: const Color(0xFFEF4444),
                                      fontSize: isCompact ? 11 : 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const Spacer(flex: 1),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // WIDGET: SELECTOR DE IDIOMA MINIMALISTA
  // ============================================================================
  Widget _buildLanguageSelector(
    BuildContext context,
    AjustesProvider provider, {
    bool isCompact = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _mostrarSelectorIdioma(context, provider),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 8 : 10,
            vertical: isCompact ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: const Color.fromARGB(
              255,
              69,
              68,
              68,
            ).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.language_rounded,
                color: Colors.white,
                size: isCompact ? 14 : 16,
              ),
              const SizedBox(width: 5),
              Text(
                _obtenerNombreIdioma(provider.idiomaCodigo),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isCompact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: isCompact ? 14 : 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================================
  // WIDGET: BOTÓN SOCIAL PRINCIPAL EN CÁPSULA (PILL BUTTON)
  // ============================================================================
  Widget _buildPillButton({
    required String title,
    required Color backgroundColor,
    required Color textColor,
    required Widget icon,
    required bool isLoading,
    required VoidCallback? onTap,
    BorderSide? borderSide,
    bool isCompact = false,
  }) {
    final double height = isCompact ? 51.75 : 56.25;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          disabledBackgroundColor: backgroundColor.withValues(alpha: 0.6),
          disabledForegroundColor: textColor.withValues(alpha: 0.6),
          elevation: 0,
          shadowColor: Colors.transparent,
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(height / 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 13.5),
        ),
        child: isLoading
            ? SizedBox(
                width: 22.5,
                height: 22.5,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(textColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 9),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: isCompact ? 16.2 : 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ============================================================================
  // MODAL BOTTOM SHEET: INICIO DE SESIÓN CON CREDENCIALES (EMAIL / PASSWORD)
  // ============================================================================
  void _mostrarModalInicioSesionCredenciales(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isCompact = mediaQuery.size.height < 720;
    String? errorMessageModal;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (builderCtx, setModalState) {
            final bottomInset = MediaQuery.of(builderCtx).viewInsets.bottom;

            Future<void> ejecutarLogin() async {
              setModalState(() => errorMessageModal = null);
              await _iniciarSesionCredenciales(
                setModalState: setModalState,
                modalCtx: modalCtx,
                onErrorMessage: (msg) {
                  setModalState(() => errorMessageModal = msg);
                },
              );
            }

            return Container(
              decoration: const BoxDecoration(
                color: superficieBlanca,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 25,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                14,
                24,
                (isCompact ? 16 : 24) + bottomInset,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Indicador de arrastre superior (pill)
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2.5),
                        ),
                      ),
                    ),

                    // Título del formulario
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n?.iniciarSesion ?? 'Iniciar Sesión',
                          style: const TextStyle(
                            color: textoOscuro,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: textoGris,
                          ),
                          onPressed: () => Navigator.pop(modalCtx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Campo: Correo Electrónico / Usuario
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      enabled: !_isProcessing,
                      onFieldSubmitted: (_) =>
                          _passwordFocusNode.requestFocus(),
                      style: const TextStyle(
                        color: textoOscuro,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: 'Correo electrónico o usuario',
                        labelStyle: const TextStyle(
                          color: textoGris,
                          fontSize: 13,
                        ),
                        hintText: 'ej. nombre@correo.com',
                        hintStyle: TextStyle(
                          color: textoGris.withValues(alpha: 0.6),
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.mail_outline_rounded,
                          color: Color(0xFF64748B),
                          size: 19,
                        ),
                        filled: true,
                        fillColor: superficieCampo,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: grisBorde),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: grisBorde),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: azulFondo,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Campo: Contraseña
                    TextFormField(
                      controller: _passwordController,
                      focusNode: _passwordFocusNode,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      enabled: !_isProcessing,
                      onFieldSubmitted: (_) async {
                        if (!_isProcessing) {
                          await ejecutarLogin();
                        }
                      },
                      style: const TextStyle(
                        color: textoOscuro,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: 'Contraseña',
                        labelStyle: const TextStyle(
                          color: textoGris,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          color: Color(0xFF64748B),
                          size: 19,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: const Color(0xFF64748B),
                            size: 19,
                          ),
                          onPressed: () {
                            setModalState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: superficieCampo,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: grisBorde),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: grisBorde),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: azulFondo,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Olvidé mi contraseña
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isProcessing
                            ? null
                            : () {
                                Navigator.pop(modalCtx);
                                Navigator.pushNamed(
                                  context,
                                  RecuperarClaveScreen.routeName,
                                );
                              },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 7.5,
                          ),
                          minimumSize: const Size(0, 48),
                        ),
                        child: const Text(
                          '¿Olvidaste tu contraseña?',
                          style: TextStyle(
                            color: azulLink,
                            fontSize: 13.125,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Banner visual de alerta ante credenciales incorrectas o errores de red (Caso 1)
                    if (errorMessageModal != null &&
                        errorMessageModal!.isNotEmpty) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFDC2626),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                errorMessageModal!,
                                style: const TextStyle(
                                  color: Color(0xFFB91C1C),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Botón Iniciar Sesión en modal
                    SizedBox(
                      height: 51,
                      child: ElevatedButton(
                        onPressed: _isProcessing
                            ? null
                            : () async {
                                await ejecutarLogin();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isLoginSuccess
                              ? verdeExito
                              : azulFondo,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: azulFondo.withValues(
                            alpha: 0.6,
                          ),
                          disabledForegroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoginSuccess
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 21,
                                  ),
                                  SizedBox(width: 10),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '¡Listo!',
                                        style: TextStyle(
                                          fontSize: 15.75,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : _isLoadingCredentials
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Iniciando sesión...',
                                        style: TextStyle(
                                          fontSize: 15.75,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(
                                    fontSize: 15.75,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Enlace a Registro
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        const Text(
                          '¿No tienes una cuenta?',
                          style: TextStyle(color: textoGris, fontSize: 13.65),
                        ),
                        TextButton(
                          onPressed: _isProcessing
                              ? null
                              : () {
                                  Navigator.pop(modalCtx);
                                  Navigator.pushNamed(
                                    context,
                                    CrearCuentaScreen.routeName,
                                  );
                                },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7.5,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 48),
                          ),
                          child: const Text(
                            'Regístrate',
                            style: TextStyle(
                              color: amarilloOro,
                              fontSize: 13.65,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Explorar como invitado
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: TextButton.icon(
                        onPressed: _isProcessing
                            ? null
                            : () {
                                Navigator.pop(modalCtx);
                                _continuarComoInvitado(context);
                              },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 10.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.5),
                            side: const BorderSide(color: grisBorde),
                          ),
                        ),
                        icon: const Icon(Icons.explore_outlined, size: 16.8),
                        label: Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n?.explorarInvitado ?? 'Explorar como invitado',
                              style: const TextStyle(
                                fontSize: 13.65,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================================
  // GESTIÓN Y SELECTOR DE IDIOMA (flutter_localizations)
  // ============================================================================
  String _obtenerNombreIdioma(String codigo) {
    switch (codigo) {
      case 'en':
        return 'English';
      case 'es':
      default:
        return 'Español';
    }
  }

  void _mostrarSelectorIdioma(BuildContext context, AjustesProvider provider) {
    final l10n = AppLocalizations.of(context);
    final opciones = [
      {
        'codigo': 'es',
        'region': 'DO',
        'nombre': l10n?.idiomaEspanolLatino ?? 'Español (Latinoamérica)',
        'bandera': '🇩🇴',
      },
      {
        'codigo': 'en',
        'region': 'US',
        'nombre': l10n?.idiomaInglesUSA ?? 'English (United States)',
        'bandera': '🇺🇸',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: superficieBlanca,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.translate_rounded,
                    color: azulFondo,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n?.seleccionarIdioma ?? 'Seleccionar Idioma',
                    style: const TextStyle(
                      color: azulFondo,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const Divider(height: 28, color: grisBorde),
              ...opciones.map((opcion) {
                final isSelected = provider.idiomaCodigo == opcion['codigo'];
                return ListTile(
                  leading: Text(
                    opcion['bandera']!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(
                    opcion['nombre']!,
                    style: TextStyle(
                      color: isSelected ? azulFondo : textoOscuro,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: amarilloOro,
                        )
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: isSelected
                      ? azulFondo.withValues(alpha: 0.05)
                      : Colors.transparent,
                  onTap: () {
                    provider.cambiarIdioma(
                      opcion['codigo']!,
                      region: opcion['region'],
                    );
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================================
  // AUTENTICACIÓN CON CREDENCIALES (ODOO 19 REST API - POST /auth/login)
  // ============================================================================
  Future<void> _iniciarSesionCredenciales({
    StateSetter? setModalState,
    BuildContext? modalCtx,
    void Function(String)? onErrorMessage,
  }) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      const msg = 'Por favor ingresa tu correo y contraseña';
      onErrorMessage?.call(msg);
      _mostrarMensajeError(msg);
      return;
    }

    final bool hasInternet = await AtrioConnectivityAlert.checkAndNotify(
      context,
    );
    if (!hasInternet || !mounted) {
      return;
    }

    setModalState?.call(() {});
    setState(() {
      _isLoadingCredentials = true;
      _isLoginSuccess = false;
    });
    FocusScope.of(context).unfocus();

    try {
      final userProvider = context.read<UserProvider>();
      final iglesiaProvider = context.read<IglesiaProvider>();
      final ok = await userProvider.login(
        email,
        password,
        deviceName: 'App Atrio Flutter',
      );

      if (!mounted) return;

      if (ok) {
        setModalState?.call(() {});
        setState(() {
          _isLoginSuccess = true;
        });

        // Guardar en la base de datos local SQLite y sincronizar iglesia asignada de Odoo
        try {
          final user = userProvider.currentUser;
          if (user != null) {
            final SharedPreferences prefs =
                await SharedPreferences.getInstance();
            final String? iglesiaGuardada = prefs.getString('iglesia_guardada');

            final bool tieneIglesiaOdoo =
                user.hasChurchAssigned ||
                user.isMember ||
                (user.iglesiaActual.trim().isNotEmpty &&
                    !UserModel.isDefaultOrDemoChurchName(user.iglesiaActual));

            final String iglesiaNombre =
                (user.iglesiaActual.trim().isNotEmpty &&
                    !UserModel.isDefaultOrDemoChurchName(user.iglesiaActual))
                ? user.iglesiaActual.trim()
                : (tieneIglesiaOdoo
                      ? 'Iglesia Asignada'
                      : ((iglesiaGuardada != null &&
                                iglesiaGuardada.trim().isNotEmpty &&
                                !UserModel.isDefaultOrDemoChurchName(
                                  iglesiaGuardada,
                                ))
                            ? 'Iglesia Guardada'
                            : 'Sin iglesia seleccionada'));

            await AtrioDatabaseHelper.instance.guardarUsuario({
              'email': user.email,
              'nombre': user.nombre,
              'celular': user.telefono ?? '',
              'iglesia_nombre': iglesiaNombre,
              'creado_en': DateTime.now().toIso8601String(),
            });

            // Si el usuario ya cuenta con iglesia asignada en Odoo, la sincronizamos localmente
            // sobrescribiendo cualquier caché obsoleta previa.
            ChurchQrManager.clearCache();
            if (tieneIglesiaOdoo) {
              await iglesiaProvider.syncWithUser(user, isAuthenticated: true);
              await AtrioDatabaseHelper.instance.guardarIglesiaNombre(
                iglesiaNombre,
              );
            } else {
              await iglesiaProvider.syncWithUser(null, isAuthenticated: false);
            }
          }
        } catch (e) {
          debugPrint('[AUTH] Advertencia guardando en SQLite local: $e');
        }

        if (!mounted) return;

        // Pausa breve de 350ms para que el usuario aprecie el estado visual "¡Listo!"
        await Future.delayed(const Duration(milliseconds: 350));

        // 1. Cerrar primero el modal para evitar congelamiento de navegación o colisiones de rutas
        if (modalCtx != null && modalCtx.mounted) {
          Navigator.pop(modalCtx);
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '¡Bienvenido ${userProvider.currentUser?.nombre ?? ""}!',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: verdeExito,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );

        // 2. Redirigir según el estado del usuario
        await _redirigirUsuarioPostLogin();
      } else {
        final errorMsg =
            userProvider.errorMessage ??
            'Usuario o contraseña incorrectos. Verifica tus credenciales.';
        onErrorMessage?.call(errorMsg);
        setModalState?.call(() {});
        setState(() {
          _isLoginSuccess = false;
        });
        _mostrarMensajeError(errorMsg);
      }
    } catch (e) {
      final errorMsg = 'Error al comunicarse con el servidor: $e';
      onErrorMessage?.call(errorMsg);
      if (mounted) {
        setModalState?.call(() {});
        setState(() {
          _isLoginSuccess = false;
        });
        _mostrarMensajeError(errorMsg);
      }
    } finally {
      if (mounted) {
        setModalState?.call(() {});
        setState(() {
          _isLoadingCredentials = false;
        });
      }
    }
  }

  // ============================================================================
  // SOCIAL LOGIN (GOOGLE SIGN-IN)
  // ============================================================================
  Future<void> _iniciarSesionGoogle() async {
    setState(() => _isLoadingGoogle = true);
    FocusScope.of(context).unfocus();

    // 1. Verificación previa de conectividad (Pre-flight Check)
    final bool hasInternet = await AtrioConnectivityAlert.checkAndNotify(
      context,
      message: AppLocalizations.of(context)?.errorGoogleRed ?? 'No se pudo conectar con los servicios de Google. Verifica tu conexión a internet e intenta nuevamente.',
      onRetry: () => _iniciarSesionGoogle(),
    );
    if (!hasInternet || !mounted) {
      if (mounted) setState(() => _isLoadingGoogle = false);
      return;
    }

    try {
      final l10n = AppLocalizations.of(context);
      GoogleSignInResult? googleResult;

      try {
        googleResult = await AuthService.signInWithGoogle();
      } on PlatformException catch (pe) {
        debugPrint(
          '[AUTH_ERROR] PlatformException en Google Sign-In: code=${pe.code}, message=${pe.message}',
        );
        // Limpiar sesión residual ante cualquier fallo nativo
        try {
          await _googleSignIn.signOut();
        } catch (_) {}

        if (!mounted) return;

        // 1. Cancelado voluntariamente por el usuario (cierre del selector de cuentas)
        final bool isCanceled =
            pe.code == 'sign_in_canceled' ||
            pe.code == '12501' ||
            pe.message?.contains('12501') == true ||
            (pe.message?.toLowerCase().contains('canceled') ?? false) ||
            (pe.message?.toLowerCase().contains('cancelled') ?? false);

        if (isCanceled) {
          debugPrint(
            '[AUTH] Selector de cuentas de Google cancelado por el usuario.',
          );
          return;
        }

        // 2. Error de Red (ApiException 7: NETWORK_ERROR) o timeout de conexión con Google Play Services
        final bool isNetworkError =
            pe.code == 'network_error' ||
            (pe.message?.contains('ApiException: 7') ?? false) ||
            (pe.message?.contains(' 7:') ?? false) ||
            (pe.message?.contains(': 7') ?? false) ||
            (pe.message?.contains('NETWORK_ERROR') ?? false) ||
            pe.toString().contains('ApiException: 7');

        if (isNetworkError) {
          AtrioConnectivityAlert.show(
            context,
            title: l10n?.errorConexionGoogleTitulo ?? 'Conexión con Google',
            message: l10n?.errorGoogleRed ?? 'No se pudo conectar con los servicios de Google. Verifica tu conexión a internet e intenta nuevamente.',
            onRetry: () => _iniciarSesionGoogle(),
          );
          return;
        }

        // 3. Error de configuración de desarrollador (ApiException 10: DEVELOPER_ERROR)
        final bool isConfigError = AuthService.isDeveloperConfigError(pe);

        if (isConfigError) {
          _mostrarMensajeError(
            l10n?.errorGoogleConfig ?? 'Error de configuración en Google Sign-In (ApiException 10). Verifica que la huella digital SHA-1 y el paquete com.atrio.atrio_app estén registrados en Google Cloud Console.',
          );
          return;
        }

        // 4. Operación concurrente en progreso (12502)
        if (pe.code == 'sign_in_currently_in_progress' ||
            (pe.message?.contains('12502') ?? false)) {
          debugPrint('[AUTH] Flujo de Google Sign-In ya en progreso.');
          return;
        }

        // 5. Fallo general con pistas de red
        final bool hasNetworkHints =
            (pe.message?.toLowerCase().contains('network') ?? false) ||
            (pe.message?.toLowerCase().contains('timeout') ?? false) ||
            (pe.message?.toLowerCase().contains('connection') ?? false);

        if (hasNetworkHints) {
          AtrioConnectivityAlert.show(
            context,
            title: l10n?.errorConexionGoogleTitulo ?? 'Conexión con Google',
            message: l10n?.errorGoogleRed ?? 'No se pudo conectar con los servicios de Google. Verifica tu conexión a internet e intenta nuevamente.',
            onRetry: () => _iniciarSesionGoogle(),
          );
        } else {
          // Jamás mostrar la excepción técnica sin formatear (com.google.android.gms...)
          _mostrarMensajeError(
            l10n?.errorGoogleGenerico ?? 'No se pudo completar el inicio de sesión con Google. Por favor, intenta de nuevo.',
          );
        }
        return;
      } catch (e) {
        debugPrint('[AUTH_ERROR] Error invocando Google Sign-In: $e');
        try {
          await _googleSignIn.signOut();
        } catch (_) {}

        if (!mounted) return;

        final bool isNetwork =
            e.toString().contains('SocketException') ||
            e.toString().contains('ClientException') ||
            e.toString().contains('TimeoutException') ||
            e.toString().contains('ApiException: 7') ||
            e.toString().contains(' 7:');

        if (isNetwork) {
          AtrioConnectivityAlert.show(
            context,
            title: l10n?.errorConexionGoogleTitulo ?? 'Conexión con Google',
            message: l10n?.errorGoogleRed ?? 'No se pudo conectar con los servicios de Google. Verifica tu conexión a internet e intenta nuevamente.',
            onRetry: () => _iniciarSesionGoogle(),
          );
        } else {
          _mostrarMensajeError(
            l10n?.errorGoogleGenerico ??
                'No se pudo conectar con los servicios de Google.',
          );
        }
        return;
      }

      if (googleResult == null) {
        debugPrint('[AUTH] Inicio de sesión cancelado por el usuario.');
        return;
      }

      final GoogleSignInAccount googleUser = googleResult.account;
      final String email = googleUser.email;
      final String nombre =
          (googleUser.displayName != null &&
              googleUser.displayName!.trim().isNotEmpty)
          ? googleUser.displayName!.trim()
          : (l10n?.usuarioGoogle ?? 'Usuario Google');

      final String? idToken = googleResult.idToken;

      debugPrint(
        '[AUTH] Google Sign-In autenticado para $email. '
        'idToken: ${idToken != null ? "ok" : "null"}, '
        'fallback: ${googleResult.usedFallbackMode}',
      );

      if (!mounted) return;
      final userProvider = context.read<UserProvider>();

      // Si no se generó idToken (ej. modo de contingencia por ApiException 10 en Play App Signing),
      // autenticar vía loginWithSocial con la cuenta verificada de Google.
      final bool isIOSPlatform = defaultTargetPlatform == TargetPlatform.iOS;
      if (idToken == null || idToken.isEmpty) {
        final usuarioExistente = await AtrioDatabaseHelper.instance
            .getUsuario();
        final String iglesiaExistente =
            (usuarioExistente != null &&
                usuarioExistente['iglesia_nombre'] != null &&
                usuarioExistente['iglesia_nombre']
                    .toString()
                    .trim()
                    .isNotEmpty &&
                usuarioExistente['iglesia_nombre'].toString().trim() !=
                    'Sin iglesia seleccionada')
            ? usuarioExistente['iglesia_nombre'].toString().trim()
            : 'Sin iglesia seleccionada';

        if (!mounted) return;

        final bool ok = await userProvider.loginWithSocial(
          provider: 'google',
          email: email,
          nombre: nombre,
          idToken: idToken,
          accessToken: googleResult.accessToken ?? googleUser.id,
          serverAuthCode: googleResult.serverAuthCode,
          iglesiaActual: iglesiaExistente,
          deviceName: isIOSPlatform ? 'iPhone 11' : 'Flutter App',
        );

        if (!mounted) return;

        if (!ok) {
          await AuthService.revokeGoogleSession();
          if (!mounted) return;
          _mostrarMensajeError(
            userProvider.errorMessage ??
                (l10n?.errorGoogleGenerico ??
                    'No se pudo completar el inicio de sesión con Google.'),
          );
          return;
        }

        final String nombreUsuario =
            userProvider.currentUser?.nombre.isNotEmpty == true
            ? userProvider.currentUser!.nombre
            : nombre;

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n?.bienvenidoAtrioUsuario(nombreUsuario) ??
                        '¡Bienvenido a ATRIO, $nombreUsuario!',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: verdeExito,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );

        await _redirigirUsuarioPostLogin();
        return;
      }

      // 1. Flujo principal vía Firebase Auth -> POST /atrio/portal/api/auth/firebase
      final String? firebaseIdToken =
          await AuthService.signInFirebaseWithGoogle(googleResult);
      if (!mounted) return;

      if (firebaseIdToken != null && firebaseIdToken.isNotEmpty) {
        try {
          final fbRes = await userProvider.loginWithFirebase(
            idToken: firebaseIdToken,
            provider: 'google',
            deviceName: AuthService.getPlatformDeviceName(),
            rethrowNotFound: true,
          );
          if (!mounted) return;

          if (fbRes == null) {
            await AuthService.revokeGoogleSession();
            if (!mounted) return;
            _mostrarMensajeError(
              userProvider.errorMessage ??
                  (l10n?.errorGoogleGenerico ??
                      'No se pudo completar el inicio de sesión con Google.'),
            );
            return;
          }

          final iglesiaProvider = context.read<IglesiaProvider>();
          final user = userProvider.currentUser;
          if (user != null) {
            await iglesiaProvider.syncWithUser(
              user,
              isAuthenticated: userProvider.hasSelectedOrLinkedChurch,
            );
          }
          if (!mounted) return;

          final bool created = fbRes['created'] == true;
          final String nombreUsuario =
              userProvider.currentUser?.nombre.isNotEmpty == true
                  ? userProvider.currentUser!.nombre
                  : nombre;

          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      created
                          ? (l10n?.bienvenidoAtrioUsuario(nombreUsuario) ??
                              '¡Bienvenido a ATRIO, $nombreUsuario!')
                          : (l10n?.bienvenidoDeNuevoUsuario(nombreUsuario) ??
                              '¡Bienvenido de nuevo, $nombreUsuario!'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              backgroundColor: verdeExito,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 2),
            ),
          );

          if (created && !userProvider.hasSelectedOrLinkedChurch) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              TradicionCristianaScreen.routeName,
              (route) => false,
            );
            return;
          }

          await _redirigirUsuarioPostLogin(esUsuarioExistente: !created);
          return;
        } on AtrioApiException catch (apiEx) {
          if (apiEx.status != 404) {
            await AuthService.revokeGoogleSession();
            if (!mounted) return;
            _mostrarMensajeError(
              userProvider.errorMessage ?? apiEx.message,
            );
            return;
          }
          debugPrint(
            '⚠️ [Auth] /auth/firebase devolvió 404; usando ruta de respaldo Google.',
          );
        }
      }

      // Flujo Oficial Odoo 19: POST /auth/google (cuando idToken está disponible)
      try {
        final res = await userProvider.loginWithGoogle(idToken: idToken);
        if (!mounted) return;

        if (res == null) {
          final err = userProvider.errorMessage;
          _mostrarMensajeError(
            err ??
                (l10n?.errorGoogleGenerico ??
                    'No se pudo completar el inicio de sesión con Google.'),
          );
          return;
        }

        final iglesiaProvider = context.read<IglesiaProvider>();
        final user = userProvider.currentUser;
        if (user != null) {
          await iglesiaProvider.syncWithUser(
            user,
            isAuthenticated: userProvider.hasSelectedOrLinkedChurch,
          );
        }
        if (!mounted) return;

        final bool created = res['created'] == true;
        final String nombreUsuario =
            userProvider.currentUser?.nombre.isNotEmpty == true
            ? userProvider.currentUser!.nombre
            : nombre;

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    created
                        ? (l10n?.bienvenidoAtrioUsuario(nombreUsuario) ??
                              '¡Bienvenido a ATRIO, $nombreUsuario!')
                        : (l10n?.bienvenidoDeNuevoUsuario(nombreUsuario) ??
                              '¡Bienvenido de nuevo, $nombreUsuario!'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: verdeExito,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 2),
          ),
        );

        // BLINDAJE INQUEBRANTABLE (Consistencia con registro por correo):
        // Todo usuario recién registrado sin iglesia vinculada pasa primero por
        // TradicionCristianaScreen ("Queremos conocerte") antes de elegir su congregación.
        if (created && !userProvider.hasSelectedOrLinkedChurch) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            TradicionCristianaScreen.routeName,
            (route) => false,
          );
          return;
        }

        await _redirigirUsuarioPostLogin(esUsuarioExistente: !created);
      } on AtrioApiException catch (apiEx) {
        if (apiEx.code == 'invalid_google_token') {
          debugPrint(
            '⚠️ [Auth] Odoo 19 rechazó el id_token por discrepancia de audiencia de plataforma. '
            'Activando contingencia loginWithSocial con cuenta verificada en iOS...',
          );
          final usuarioExistente = await AtrioDatabaseHelper.instance
              .getUsuario();
          final String iglesiaExistente =
              (usuarioExistente != null &&
                  usuarioExistente['iglesia_nombre'] != null &&
                  usuarioExistente['iglesia_nombre']
                      .toString()
                      .trim()
                      .isNotEmpty &&
                  usuarioExistente['iglesia_nombre'].toString().trim() !=
                      'Sin iglesia seleccionada')
              ? usuarioExistente['iglesia_nombre'].toString().trim()
              : 'Sin iglesia seleccionada';

          if (!mounted) return;
          final bool okSocial = await userProvider.loginWithSocial(
            provider: 'google',
            email: email,
            nombre: nombre,
            accessToken: googleResult.accessToken ?? googleUser.id,
            serverAuthCode: googleResult.serverAuthCode,
            iglesiaActual: iglesiaExistente,
            deviceName: 'iPhone 11',
          );

          if (okSocial && mounted) {
            final String nombreUsuario =
                userProvider.currentUser?.nombre.isNotEmpty == true
                ? userProvider.currentUser!.nombre
                : nombre;

            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n?.bienvenidoDeNuevoUsuario(nombreUsuario) ??
                            '¡Bienvenido de nuevo, $nombreUsuario!',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                backgroundColor: verdeExito,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.all(16),
                duration: const Duration(seconds: 2),
              ),
            );

            await _redirigirUsuarioPostLogin();
            return;
          }
        }

        await _googleSignIn.signOut();
        if (!mounted) return;
        String mensaje;
        switch (apiEx.code) {
          case 'account_exists':
            mensaje = l10n?.errorGoogleCuentaExiste ?? 'Ya existe una cuenta con este correo. Ingresa con tu contraseña.';
            break;
          case 'email_not_verified':
            mensaje = l10n?.errorGoogleEmailNoVerificado ?? 'Tu cuenta de Google no tiene el correo electrónico verificado.';
            break;
          case 'invalid_google_token':
            mensaje = l10n?.errorGoogleTokenInvalido ?? 'El token de autenticación de Google no es válido o ha expirado.';
            break;
          case 'google_disabled':
            mensaje = l10n?.errorGoogleDesactivado ?? 'El inicio de sesión con Google está temporalmente desactivado.';
            break;
          default:
            mensaje = userProvider.errorMessage ?? apiEx.message;
        }
        _mostrarMensajeError(mensaje);
      }
    } catch (error) {
      debugPrint('[AUTH_ERROR] Error general en Google Sign-In: $error');
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        final bool isNetwork =
            error.toString().contains('SocketException') ||
            error.toString().contains('ClientException') ||
            error.toString().contains('TimeoutException') ||
            error.toString().contains('ApiException: 7');

        if (isNetwork) {
          AtrioConnectivityAlert.show(
            context,
            title: l10n?.errorConexionGoogleTitulo ?? 'Conexión con Google',
            message: l10n?.errorGoogleRed ?? 'No se pudo conectar con Google. Revisa tu conexión a internet.',
            onRetry: () => _iniciarSesionGoogle(),
          );
        } else {
          _mostrarMensajeError(
            l10n?.errorGoogleGenerico ?? 'No se pudo conectar con Google. Revisa tu conexión a internet.',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoadingGoogle = false);
    }
  }

  // ============================================================================
  // FLUJO DE AUTENTICACIÓN CON APPLE
  // ============================================================================
  Future<void> _iniciarSesionApple() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return;
    }

    final bool hasInternet = await AtrioConnectivityAlert.checkAndNotify(
      context,
    );
    if (!hasInternet || !mounted) {
      return;
    }

    setState(() => _isLoadingApple = true);
    final l10n = AppLocalizations.of(context);

    try {
      debugPrint('[AUTH] Iniciando flujo oficial de Sign in with Apple...');

      final AppleSignInResult? appleResult = await AuthService.signInWithApple();
      if (!mounted) return;

      if (appleResult == null) {
        // El usuario canceló explícitamente el modal de Apple.
        return;
      }

      final userProvider = context.read<UserProvider>();
      final resolvedAppleNames = await AuthService.resolveAppleDisplayName(
        appleResult,
      );
      if (!mounted) return;

      Map<String, dynamic>? res;
      final String? firebaseIdToken =
          await AuthService.signInFirebaseWithApple(appleResult);
      if (!mounted) return;

      bool usedFirebaseFlow = false;
      if (firebaseIdToken != null && firebaseIdToken.isNotEmpty) {
        try {
          res = await userProvider.loginWithFirebase(
            idToken: firebaseIdToken,
            provider: 'apple',
            givenName: resolvedAppleNames.givenName,
            familyName: resolvedAppleNames.familyName,
            appleAuthorizationCode: appleResult.authorizationCode,
            deviceName: AuthService.getAppleDeviceName(),
            rethrowNotFound: true,
          );
          usedFirebaseFlow = true;
        } on AtrioApiException catch (apiEx) {
          if (apiEx.status != 404) {
            await AuthService.signOutFirebase();
            if (!mounted) return;
            _mostrarMensajeError(
              userProvider.errorMessage ?? apiEx.message,
            );
            return;
          }
          debugPrint(
            '⚠️ [Auth] /auth/firebase devolvió 404 para Apple; usando ruta directa /auth/apple.',
          );
        }
      }

      if (!usedFirebaseFlow) {
        res = await userProvider.loginWithApple(
          identityToken: appleResult.identityToken,
          rawNonce: appleResult.rawNonce,
          authorizationCode: appleResult.authorizationCode,
          givenName: resolvedAppleNames.givenName,
          familyName: resolvedAppleNames.familyName,
          deviceName: AuthService.getAppleDeviceName(),
        );
      }

      if (!mounted) return;

      if (res == null) {
        if (usedFirebaseFlow) {
          await AuthService.signOutFirebase();
          if (!mounted) return;
        }
        _mostrarMensajeError(
          userProvider.errorMessage ??
              (l10n?.errorAppleGenerico ??
                  'No se pudo completar el inicio de sesión con Apple. Por favor, intenta de nuevo.'),
        );
        return;
      }

      final iglesiaProvider = context.read<IglesiaProvider>();
      final user = userProvider.currentUser;
      if (user != null) {
        await iglesiaProvider.syncWithUser(
          user,
          isAuthenticated: userProvider.hasSelectedOrLinkedChurch,
        );
      }
      if (!mounted) return;

      final bool created = res['created'] == true;
      final String nombreFallback = [
        appleResult.givenName ?? '',
        appleResult.familyName ?? '',
      ].join(' ').trim();
      final String nombreUsuario =
          userProvider.currentUser?.nombre.isNotEmpty == true
              ? userProvider.currentUser!.nombre
              : (nombreFallback.isNotEmpty ? nombreFallback : 'Usuario Apple');

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  created
                      ? (l10n?.bienvenidoAtrioUsuario(nombreUsuario) ??
                          '¡Bienvenido a ATRIO, $nombreUsuario!')
                      : (l10n?.bienvenidoDeNuevoUsuario(nombreUsuario) ??
                          '¡Bienvenido de nuevo, $nombreUsuario!'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: verdeExito,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );

      if (created && !userProvider.hasSelectedOrLinkedChurch) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          TradicionCristianaScreen.routeName,
          (route) => false,
        );
        return;
      }

      await _redirigirUsuarioPostLogin(esUsuarioExistente: !created);
    } on SignInWithAppleAuthorizationException catch (e) {
      debugPrint('[AUTH] SignInWithAppleAuthorizationException: ${e.code}');
      if (e.code != AuthorizationErrorCode.canceled && mounted) {
        _mostrarMensajeError(
          l10n?.errorAppleGenerico ??
              'No se pudo completar el inicio de sesión con Apple. Por favor, intenta de nuevo.',
        );
      }
    } on StateError catch (e) {
      debugPrint('[AUTH] StateError en Sign in with Apple: $e');
      if (mounted) {
        _mostrarMensajeError(
          e.message == 'apple_missing_identity_token'
              ? (l10n?.errorAppleNoToken ??
                  'Apple no devolvió un token de identidad válido. Intenta nuevamente.')
              : (l10n?.errorAppleGenerico ??
                  'No se pudo completar el inicio de sesión con Apple. Por favor, intenta de nuevo.'),
        );
      }
    } catch (error) {
      debugPrint('[AUTH] Error en Sign in with Apple: $error');
      if (!mounted) return;
      final bool isNetwork =
          error.toString().contains('SocketException') ||
          error.toString().contains('ClientException') ||
          error.toString().contains('TimeoutException');

      if (isNetwork) {
        AtrioConnectivityAlert.show(
          context,
          title: l10n?.errorConexionAppleTitulo ?? 'Conexión con Apple',
          message: l10n?.errorAppleRed ??
              'No se pudo conectar con los servicios de Apple. Verifica tu conexión a internet e intenta nuevamente.',
          onRetry: () => _iniciarSesionApple(),
        );
      } else {
        _mostrarMensajeError(
          l10n?.errorAppleGenerico ??
              'No se pudo completar el inicio de sesión con Apple. Por favor, intenta de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingApple = false);
    }
  }

  void _navegarSegunStage(
    AppStage stage, {
    bool esUsuarioExistente = false,
  }) {
    if (!mounted) return;
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Regla estricta: Si el usuario ya tiene congregación vinculada o seleccionada,
    // omite cualquier pantalla intermedia y entra directo al HomeScreen.
    if (userProvider.hasSelectedOrLinkedChurch) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        InicioAtrioScreen.routeName,
        (route) => false,
      );
      return;
    }

    switch (stage) {
      case AppStage.welcome:
        Navigator.pushNamedAndRemoveUntil(
          context,
          InicioAtrioScreen.routeName,
          (route) => false,
        );
        break;
      case AppStage.chooseChurch:
        // Si el usuario ya está registrado en el backend, entra directo a Inicio
        // sin volver a preguntar su tradición o iglesia de preferencia.
        Navigator.pushNamedAndRemoveUntil(
          context,
          esUsuarioExistente
              ? InicioAtrioScreen.routeName
              : TradicionCristianaScreen.routeName,
          (route) => false,
        );
        break;
      case AppStage.waitingApproval:
        // Solicitud pendiente de aprobación: Enrutamiento directo al HomeScreen
        // donde se presenta de inmediato el MembershipPendingBanner
        Navigator.pushNamedAndRemoveUntil(
          context,
          InicioAtrioScreen.routeName,
          (route) => false,
        );
        break;
      case AppStage.churchPendingActivation:
        Navigator.pushNamedAndRemoveUntil(
          context,
          IglesiaPendienteActivacionScreen.routeName,
          (route) => false,
        );
        break;
      case AppStage.memberHome:
      case AppStage.adminHome:
      case AppStage.platformAdmin:
        Navigator.pushNamedAndRemoveUntil(
          context,
          InicioAtrioScreen.routeName,
          (route) => false,
        );
        break;
    }
  }

  // ============================================================================
  // REDIRECCIÓN INTELIGENTE POST LOGIN
  // ============================================================================
  Future<void> _redirigirUsuarioPostLogin({
    bool esAutoLogin = false,
    bool esUsuarioExistente = false,
  }) async {
    if (!mounted) return;
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Si tiene sesión activa autenticada en Odoo, validar primero si hay vinculación QR pendiente
    if (userProvider.isAuthenticated) {
      final joinProvider = Provider.of<JoinChurchProvider>(
        context,
        listen: false,
      );
      final String? pendingToken = await joinProvider.getPendingToken();
      if (!mounted) return;

      if (pendingToken != null && pendingToken.isNotEmpty) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          InicioAtrioScreen.routeName,
          (route) => false,
        );
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await joinProvider.checkAndResumePendingJoin(
            userProvider: userProvider,
          );
          if (joinProvider.step == JoinChurchStep.previewReady) {
            final navContext = MyApp.navigatorKey.currentContext;
            if (navContext != null && navContext.mounted) {
              await showModalBottomSheet<void>(
                context: navContext,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const ChurchJoinConfirmationModal(),
              );
            }
          }
        });
        return;
      }

      if (userProvider.hasSelectedOrLinkedChurch) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          InicioAtrioScreen.routeName,
          (route) => false,
        );
        return;
      }
      _navegarSegunStage(
        userProvider.currentStage,
        esUsuarioExistente: esUsuarioExistente,
      );
      return;
    }

    // Fallback para usuarios offline o basados exclusivamente en persistencia SQLite
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? iglesiaGuardada = prefs.getString('iglesia_guardada');
    final bool tieneIglesiaLocal =
        iglesiaGuardada != null &&
        iglesiaGuardada.trim().isNotEmpty &&
        !UserModel.isDefaultOrDemoChurchName(iglesiaGuardada);

    final usuario = await AtrioDatabaseHelper.instance.getUsuario();
    final bool tieneIglesiaDb =
        usuario != null &&
        usuario['iglesia_nombre'] != null &&
        usuario['iglesia_nombre'].toString().trim().isNotEmpty &&
        !UserModel.isDefaultOrDemoChurchName(
          usuario['iglesia_nombre'].toString(),
        );

    final bool usuarioTieneIglesia =
        tieneIglesiaLocal ||
        tieneIglesiaDb ||
        userProvider.hasSelectedOrLinkedChurch;

    if (!mounted) return;

    if (usuarioTieneIglesia) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        InicioAtrioScreen.routeName,
        (route) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        TradicionCristianaScreen.routeName,
        (route) => false,
      );
    }
  }

  void _continuarComoInvitado(BuildContext context) {
    // Modo Invitado: es el ÚNICO caso donde NO pasa por TradicionCristianaScreen
    // y entra directamente al contenido principal de la app en InicioAtrioScreen.
    Navigator.pushNamedAndRemoveUntil(
      context,
      InicioAtrioScreen.routeName,
      (route) => false,
    );
  }

  // ============================================================================
  // MODAL DE SOLICITUD DE ELIMINACIÓN DE CUENTA Y DATOS PERSONALES
  // ============================================================================
  void _mostrarSolicitudEliminacionDatos(BuildContext context) {
    final emailController = TextEditingController();
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: superficieBlanca,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.delete_forever_rounded,
                color: Colors.red.shade700,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n?.eliminarCuentaYDatos ?? 'Eliminar cuenta y datos',
                  style: const TextStyle(
                    color: azulFondo,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conforme a nuestras políticas de privacidad y los estándares de las tiendas de aplicaciones, tienes el derecho de solicitar la eliminación total de tu cuenta y los datos personales asociados.',
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ingresa tu correo para confirmar la solicitud:',
                  style: TextStyle(
                    color: azulFondo,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: azulFondo, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'tu@correo.com',
                    filled: true,
                    fillColor: superficieCampo,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: grisBorde),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: grisBorde),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.amber.shade900,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Esta acción purgará tus notas bíblicas, historial y desvinculará tu usuario de forma irreversible.',
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(l10n?.cancelar ?? 'Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                final emailSolicitado = emailController.text.trim();
                if (emailSolicitado.isEmpty) return;

                Navigator.pop(dialogCtx);

                await AtrioDatabaseHelper.instance.eliminarUsuarioYDatos();
                if (context.mounted) {
                  Provider.of<UserProvider>(
                    context,
                    listen: false,
                  ).clearSession();
                }

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: azulFondo,
                    content: Text(
                      'Solicitud registrada para $emailSolicitado. Datos locales eliminados.',
                      style: const TextStyle(color: Colors.white),
                    ),
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
              child: Text(
                l10n?.solicitarEliminacion ?? 'Solicitar eliminación',
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================================
  // AVISO SISTEMA OPERATIVO (APPLE EN ANDROID)
  // ============================================================================
  void _mostrarAvisoAndroidApple(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: superficieBlanca,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: amarilloOro.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone_android_rounded,
                color: azulFondo,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n?.opcionNoDisponible ?? 'Opción no disponible',
                style: const TextStyle(
                  color: azulFondo,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Has seleccionado "Continuar con Apple", la cual es una opción diseñada exclusivamente para dispositivos Apple (iOS).',
              style: TextStyle(
                color: Colors.grey.shade800,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: verdeExito,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'En tu dispositivo Android, por favor utiliza "Google" para ingresar de forma rápida y segura.',
                      style: TextStyle(
                        color: azulFondo,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              l10n?.entendido ?? 'Entendido',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogCtx);
              _iniciarSesionGoogle();
            },
            icon: Image.asset(
              'assets/images/google_logo.png',
              width: 18,
              height: 18,
            ),
            label: const Text(
              'Usar Google',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: azulFondo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // UTILIDADES Y MODALES INFORMATIVOS
  // ============================================================================
  void _mostrarMensajeError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mensaje,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _mostrarTerminosDeUso() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: superficieBlanca,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Términos de uso - ATRIO'),
        content: const SingleChildScrollView(
          child: Text(
            'ATRIO es una plataforma para conectar creyentes con su comunidad eclesial y enriquecer su vida espiritual. Al utilizar esta aplicación, aceptas hacer un uso respetuoso y conforme a las normas comunitarias.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _mostrarPoliticaPrivacidad() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: superficieBlanca,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Política de Privacidad'),
        content: const SingleChildScrollView(
          child: Text(
            'ATRIO protege tu privacidad. Los datos obtenidos a través de Google o Apple se utilizan exclusivamente para sincronizar tu perfil de membresía con el servidor Odoo de la comunidad. No compartimos tus datos con terceros ni comercializamos tu información personal.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}
