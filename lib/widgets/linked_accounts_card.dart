import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/modelos/user_model.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

/// Tarjeta `"Accesos vinculados"` en PerfilScreen que permite vincular
/// Google o Apple a una cuenta autenticada actual (`POST /auth/link/firebase`)
/// o mostrar el estado `"Vinculado"` cuando ya figura en `linked_providers`.
class LinkedAccountsCard extends StatefulWidget {
  const LinkedAccountsCard({super.key});

  @override
  State<LinkedAccountsCard> createState() => _LinkedAccountsCardState();
}

class _LinkedAccountsCardState extends State<LinkedAccountsCard> {
  static const Color _azulFondo = Color(0xFF072B4F);
  static const Color _grisBorde = Color(0xFFEFEFEF);
  static const Color _verdeExito = Color(0xFF15803D);
  static const Color _rojoError = Color(0xFFB91C1C);

  String? _linkingProvider;

  bool _shouldShowAppleRow(UserProvider userProvider) {
    return userProvider.hasAppleLinked ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android;
  }

  String _mapLinkProviderError(
    AccountLinkResult result,
    AppLocalizations l10n,
  ) {
    final code = result.code ?? '';
    final serverMessage = result.message?.trim() ?? '';

    switch (code) {
      case 'invalid_firebase_token':
        return l10n.vincularErrorTokenInvalido;
      case 'account_not_linkable':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.unirCuentaErrorNoVinculable;
      case 'account_has_data':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.vincularErrorCuentaConActividad;
      case 'provider_already_linked':
        return serverMessage.isNotEmpty
            ? serverMessage
            : l10n.vincularErrorProveedorYaVinculado;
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
            : l10n.vincularErrorTokenInvalido;
    }
  }

  Future<void> _linkProvider(String providerId) async {
    if (_linkingProvider != null) return;
    setState(() => _linkingProvider = providerId);

    final userProvider = context.read<UserProvider>();
    final result = providerId == 'apple.com'
        ? await userProvider.linkAppleProvider()
        : await userProvider.linkGoogleProvider();

    if (!mounted) return;
    setState(() => _linkingProvider = null);

    if (result.isCanceled) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    if (result.isSuccess) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: _verdeExito,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          content: Text(
            providerId == 'apple.com'
                ? l10n.accesoAppleVinculadoExito
                : l10n.accesoGoogleVinculadoExito,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      return;
    }

    final errorMessage = _mapLinkProviderError(result, l10n);
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: _rojoError,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        content: Text(
          errorMessage,
          style: const TextStyle(color: Colors.white),
        ),
        action: result.isRetryableServerUnavailable
            ? SnackBarAction(
                label: l10n.reintentar,
                textColor: Colors.white,
                onPressed: () => _linkProvider(providerId),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    if (!userProvider.isAuthenticated && userProvider.currentUser == null) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final showApple = _shouldShowAppleRow(userProvider);

    return Container(
      key: const Key('linked_accounts_card'),
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _grisBorde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.accesosVinculados,
            style: const TextStyle(
              color: _azulFondo,
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.accesosVinculadosSubtitulo,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          _ProviderRow(
            icon: Image.asset(
              'assets/images/google_logo.png',
              width: 22,
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.g_mobiledata,
                size: 24,
                color: _azulFondo,
              ),
            ),
            label: l10n.proveedorGoogle,
            isLinked: userProvider.hasGoogleLinked,
            isLinking: _linkingProvider == 'google.com',
            isAnyLinking: _linkingProvider != null,
            linkedBadgeKey: const Key('google_linked_badge'),
            linkButtonKey: const Key('link_google_provider_button'),
            linkedText: l10n.proveedorVinculado,
            linkActionText: l10n.vincularGoogle,
            onLink: () => _linkProvider('google.com'),
          ),
          if (showApple) ...[
            const Divider(height: 20, color: _grisBorde),
            _ProviderRow(
              icon: const FaIcon(
                FontAwesomeIcons.apple,
                size: 22,
                color: Colors.black,
              ),
              label: l10n.proveedorApple,
              isLinked: userProvider.hasAppleLinked,
              isLinking: _linkingProvider == 'apple.com',
              isAnyLinking: _linkingProvider != null,
              linkedBadgeKey: const Key('apple_linked_badge'),
              linkButtonKey: const Key('link_apple_provider_button'),
              linkedText: l10n.proveedorVinculado,
              linkActionText: l10n.vincularApple,
              onLink: () => _linkProvider('apple.com'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool isLinked;
  final bool isLinking;
  final bool isAnyLinking;
  final Key linkedBadgeKey;
  final Key linkButtonKey;
  final String linkedText;
  final String linkActionText;
  final VoidCallback onLink;

  const _ProviderRow({
    required this.icon,
    required this.label,
    required this.isLinked,
    required this.isLinking,
    required this.isAnyLinking,
    required this.linkedBadgeKey,
    required this.linkButtonKey,
    required this.linkedText,
    required this.linkActionText,
    required this.onLink,
  });

  static const Color _azulFondo = Color(0xFF072B4F);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 28, height: 28, child: Center(child: icon)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: _azulFondo,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (isLinked)
          Container(
            key: linkedBadgeKey,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF22C55E)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: Color(0xFF15803D),
                ),
                const SizedBox(width: 5),
                Text(
                  linkedText,
                  style: const TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
        else
          OutlinedButton(
            key: linkButtonKey,
            style: OutlinedButton.styleFrom(
              foregroundColor: _azulFondo,
              side: const BorderSide(color: _azulFondo),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: isAnyLinking ? null : onLink,
            child: isLinking
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _azulFondo,
                    ),
                  )
                : Text(
                    linkActionText,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
      ],
    );
  }
}
