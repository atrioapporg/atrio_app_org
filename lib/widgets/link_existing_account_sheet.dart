import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/providers/iglesia_provider.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/screens/iglesia_pendiente_activacion_screen.dart';
import 'package:atrio/screens/inicio_atrio_screen.dart';
import 'package:atrio/screens/inicio_sesion_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Hoja modal responsiva para unir una sesión social vacía (`can_link_existing == true`)
/// con una cuenta habitual de correo y contraseña (`POST /atrio/portal/api/auth/link-existing`).
class LinkExistingAccountSheet extends StatefulWidget {
  const LinkExistingAccountSheet({super.key});

  /// Muestra la hoja modal sobre el contexto actual.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LinkExistingAccountSheet(),
    );
  }

  @override
  State<LinkExistingAccountSheet> createState() =>
      _LinkExistingAccountSheetState();
}

class _LinkExistingAccountSheetState extends State<LinkExistingAccountSheet> {
  static const Color _azulFondo = Color(0xFF072B4F);
  static const Color _amarilloOro = Color(0xFFE5A023);
  static const Color _superficieBlanca = Color(0xFFFFFFFF);
  static const Color _superficieCampo = Color(0xFFF8FAFC);
  static const Color _grisBorde = Color(0xFFE2E8F0);
  static const Color _textoOscuro = Color(0xFF0F172A);
  static const Color _textoGris = Color(0xFF64748B);
  static const Color _rojoError = Color(0xFFB91C1C);
  static const Color _verdeExito = Color(0xFF15803D);

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _isSendingReset = false;
  String? _inlineError;
  String? _inlineInfo;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  String _mapLinkExistingError(
    AccountLinkResult result,
    AppLocalizations l10n,
  ) {
    final code = result.code ?? '';
    final serverMessage = result.message?.trim() ?? '';

    switch (code) {
      case 'invalid_credentials':
      case 'wrong_password':
        return l10n.unirCuentaErrorCredenciales;
      case 'missing_fields':
        return l10n.unirCuentaErrorCamposFaltantes;
      case 'account_not_linkable':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.unirCuentaErrorNoVinculable;
      case 'account_has_data':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.unirCuentaErrorCuentaConActividad;
      case 'provider_already_linked':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.unirCuentaErrorProveedorYaVinculado;
      case 'same_account':
      case 'nothing_to_link':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.unirCuentaErrorMismaCuenta;
      case 'firebase_unavailable':
      case 'firebase_disabled':
        return l10n.unirCuentaErrorServicioNoDisponible;
      case 'network_error':
        return l10n.unirCuentaErrorConexion;
      default:
        if (result.statusCode == 502 || result.statusCode == 503) {
          return l10n.unirCuentaErrorServicioNoDisponible;
        }
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.unirCuentaErrorConexion;
    }
  }

  String _targetRouteAfterLink(UserProvider userProvider) {
    if (userProvider.hasSelectedOrLinkedChurch) {
      return InicioAtrioScreen.routeName;
    }
    if (userProvider.currentStage == AppStage.churchPendingActivation) {
      return IglesiaPendienteActivacionScreen.routeName;
    }
    return InicioAtrioScreen.routeName;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final l10n = AppLocalizations.of(context)!;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _inlineError = l10n.unirCuentaErrorCamposFaltantes;
        _inlineInfo = null;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _inlineError = null;
      _inlineInfo = null;
    });

    final userProvider = context.read<UserProvider>();
    final iglesiaProvider = context.read<IglesiaProvider>();
    final result = await userProvider.linkExistingAccount(
      login: email,
      password: password,
    );

    if (!mounted) return;

    if (result.isSuccess) {
      final user = result.user ?? userProvider.currentUser;
      if (user != null) {
        await iglesiaProvider.syncWithUser(
          user,
          isAuthenticated: userProvider.isAuthenticated,
        );
      }
      if (!mounted) return;

      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final targetRoute = _targetRouteAfterLink(userProvider);
      final displayName =
          user?.nombre.isNotEmpty == true ? user!.nombre : email;

      navigator.pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: _verdeExito,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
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
                  l10n.unirCuentaExitoBienvenida(displayName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      navigator.pushNamedAndRemoveUntil(targetRoute, (route) => false);
      return;
    }

    if (result.isAlreadyLinkedAfterDisconnect) {
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      navigator.pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: _azulFondo,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          content: Text(
            l10n.unirCuentaYaUnidaTrasCorte,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
      navigator.pushNamedAndRemoveUntil(
        InicioSesionScreen.routeName,
        (route) => false,
      );
      return;
    }

    setState(() {
      _isSubmitting = false;
      _inlineError = _mapLinkExistingError(result, l10n);
    });
  }

  Future<void> _sendPasswordReset() async {
    if (_isSubmitting || _isSendingReset) return;
    final l10n = AppLocalizations.of(context)!;
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _inlineError = l10n.unirCuentaIngresaCorreoParaReset;
        _inlineInfo = null;
      });
      return;
    }

    setState(() {
      _isSendingReset = true;
      _inlineError = null;
      _inlineInfo = null;
    });

    try {
      await context.read<UserProvider>().requestPasswordReset(email);
      if (!mounted) return;
      setState(() {
        _isSendingReset = false;
        _inlineInfo = l10n.unirCuentaResetEnviado;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSendingReset = false;
        _inlineError = l10n.unirCuentaErrorConexion;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            decoration: const BoxDecoration(
              color: _superficieBlanca,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x28000000),
                  blurRadius: 24,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            padding: EdgeInsetsDirectional.fromSTEB(
              24,
              14,
              24,
              24 + viewInsets,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.unirCuentaTitulo,
                          style: const TextStyle(
                            color: _textoOscuro,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: _textoGris,
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.unirCuentaSubtitulo,
                    style: const TextStyle(
                      color: _textoGris,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('link_existing_email_field'),
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !_isSubmitting,
                    onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
                    style: const TextStyle(
                      color: _textoOscuro,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: l10n.unirCuentaCorreoLabel,
                      hintText: l10n.unirCuentaCorreoHint,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        color: _textoGris,
                        size: 19,
                      ),
                      filled: true,
                      fillColor: _superficieCampo,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _grisBorde),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _grisBorde),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _azulFondo,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('link_existing_password_field'),
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    enabled: !_isSubmitting,
                    onFieldSubmitted: (_) => _submit(),
                    style: const TextStyle(
                      color: _textoOscuro,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: l10n.unirCuentaContrasenaLabel,
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        color: _textoGris,
                        size: 19,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: _textoGris,
                          size: 19,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: _superficieCampo,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _grisBorde),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _grisBorde),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _azulFondo,
                          width: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      key: const Key('link_existing_forgot_password_button'),
                      onPressed: (_isSubmitting || _isSendingReset)
                          ? null
                          : _sendPasswordReset,
                      child: _isSendingReset
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l10n.unirCuentaOlvidasteContrasena,
                              style: const TextStyle(
                                color: _azulFondo,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  if (_inlineError != null) ...[
                    Container(
                      key: const Key('link_existing_error_banner'),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: _rojoError,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _inlineError!,
                              style: const TextStyle(
                                color: _rojoError,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_inlineInfo != null) ...[
                    Container(
                      key: const Key('link_existing_reset_banner'),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            color: _verdeExito,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _inlineInfo!,
                              style: const TextStyle(
                                color: _verdeExito,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF7F0),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _grisBorde),
                    ),
                    child: Text(
                      l10n.unirCuentaNotaSoloGoogle,
                      style: const TextStyle(
                        color: _textoGris,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      key: const Key('link_existing_submit_button'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _amarilloOro,
                        foregroundColor: _azulFondo,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: _azulFondo,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.unirCuentaUniendo,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              l10n.unirCuentaBotonUnir,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.5,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
