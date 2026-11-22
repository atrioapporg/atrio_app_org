import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../atrio_api.dart';
import '../l10n/app_localizations.dart';
import '../modelos/user_model.dart';
import '../providers/user_provider.dart';
import 'atrio_connectivity_alert.dart';

/// Validador de URLs canónicas de vinculación para filtrar centinelas de Odoo.
bool _isInvalidJoinUrl(String? url) {
  if (url == null || url.trim().isEmpty) return true;
  final lower = url.trim().toLowerCase();
  return lower.endsWith('/false') ||
      lower.contains('/false?') ||
      lower.endsWith('/null') ||
      lower.contains('/null?') ||
      lower.endsWith('/none') ||
      lower.endsWith('/c/');
}

/// Categorías tipadas de error al solicitar el código QR oficial de una iglesia.
enum ChurchQrErrorType {
  unauthenticated,
  membershipPending,
  noChurch,
  networkOrServer,
}

/// Resultado tipado de la obtención del código QR oficial de la congregación.
class ChurchQrResult {
  final Uint8List? bytes;
  final String? joinUrl;
  final ChurchQrErrorType? errorType;
  final String? serverMessage;

  /// Resultado exitoso con bytes PNG y URL canónica opcional.
  const ChurchQrResult.success({required Uint8List this.bytes, this.joinUrl})
    : errorType = null,
      serverMessage = null;

  /// Resultado fallido con tipo de error específico.
  const ChurchQrResult.failure({
    required ChurchQrErrorType this.errorType,
    this.serverMessage,
  }) : bytes = null,
       joinUrl = null;

  bool get isSuccess => bytes != null && errorType == null;
}

typedef _QrCacheKey = ({int userId, int churchId});

/// Gestor y caché centralizado del código QR oficial de la iglesia.
/// Permite precargar y abrir el diálogo modal de QR desde cualquier pantalla
/// de la aplicación (ej. `IglesiaScreen`, `InicioAtrioScreen`) reutilizando
/// las respuestas descargadas de Odoo 19 y aislándolas por sesión y congregación.
class ChurchQrManager {
  ChurchQrManager._();

  static int? _activeUserId;
  static final Map<
    _QrCacheKey,
    ({Uint8List bytes, String? joinUrl, DateTime cachedAt})
  >
  _cache = {};
  static final Map<_QrCacheKey, Future<ChurchQrResult>> _inFlight = {};
  static const Duration _cacheTtl = Duration(minutes: 10);

  /// Limpia la caché en memoria y las peticiones en vuelo de códigos QR
  /// (ej. al cerrar sesión, cambiar de iglesia o recibir `403 membership_pending`).
  static void clearCache() {
    _cache.clear();
    _inFlight.clear();
    _activeUserId = null;
  }

  /// Obtiene o descarga los bytes PNG del código QR de la congregación con resultado tipado.
  /// Endpoint: `GET /atrio/portal/api/church/qr.png?download=1` con `Authorization: Bearer <token>`.
  static Future<ChurchQrResult> obtenerQrDetallado({
    required BuildContext context,
    required int churchId,
    bool forceRefresh = false,
  }) async {
    final userProvider = context.read<UserProvider>();
    final api = userProvider.api;

    await api.ensureInitialized();

    final currentUserBefore = userProvider.currentUser;
    if ((!api.isAuthenticated && api.refreshToken == null) ||
        currentUserBefore == null) {
      return const ChurchQrResult.failure(
        errorType: ChurchQrErrorType.unauthenticated,
      );
    }

    final int userId = currentUserBefore.id;
    if (_activeUserId != null && _activeUserId != userId) {
      _cache.clear();
      _inFlight.clear();
    }
    _activeUserId = userId;

    if (churchId <= 0 || !userProvider.hasChurchAssigned) {
      if (userProvider.isMembershipPending) {
        return const ChurchQrResult.failure(
          errorType: ChurchQrErrorType.membershipPending,
        );
      }
      return const ChurchQrResult.failure(
        errorType: ChurchQrErrorType.noChurch,
      );
    }

    if (userProvider.isMembershipPending || !userProvider.isChurchApproved) {
      await userProvider.refreshUserProfile();
      final refreshedUser = userProvider.currentUser;
      if (refreshedUser == null) {
        return const ChurchQrResult.failure(
          errorType: ChurchQrErrorType.unauthenticated,
        );
      }
      if (!userProvider.hasChurchAssigned) {
        if (userProvider.isMembershipPending) {
          _cache.remove((userId: userId, churchId: churchId));
          return const ChurchQrResult.failure(
            errorType: ChurchQrErrorType.membershipPending,
          );
        }
        return const ChurchQrResult.failure(
          errorType: ChurchQrErrorType.noChurch,
        );
      }
      if (!userProvider.isChurchApproved || userProvider.isMembershipPending) {
        _cache.remove((userId: userId, churchId: churchId));
        _cache.remove((
          userId: userId,
          churchId: refreshedUser.iglesiaId ?? churchId,
        ));
        return const ChurchQrResult.failure(
          errorType: ChurchQrErrorType.membershipPending,
        );
      }
    }

    final int effectiveChurchId =
        userProvider.currentUser!.iglesiaId ?? churchId;
    final _QrCacheKey key = (
      userId: userProvider.currentUser!.id,
      churchId: effectiveChurchId,
    );

    if (!forceRefresh) {
      final cached = _cache[key];
      if (cached != null &&
          DateTime.now().difference(cached.cachedAt) < _cacheTtl &&
          !_isInvalidJoinUrl(cached.joinUrl)) {
        return ChurchQrResult.success(
          bytes: cached.bytes,
          joinUrl: cached.joinUrl,
        );
      }
    }

    final existingInFlight = _inFlight[key];
    if (existingInFlight != null) {
      return await existingInFlight;
    }

    final future = _fetchAndCacheQr(
      key: key,
      userProvider: userProvider,
      api: api,
    );
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  static Future<ChurchQrResult> _fetchAndCacheQr({
    required _QrCacheKey key,
    required UserProvider userProvider,
    required AtrioApi api,
  }) async {
    try {
      final res = await api.getChurchQr(download: true);
      final String? joinUrl = _isInvalidJoinUrl(res.joinUrl)
          ? null
          : res.joinUrl?.trim();

      _cache[key] = (
        bytes: res.bytes,
        joinUrl: joinUrl,
        cachedAt: DateTime.now(),
      );
      return ChurchQrResult.success(bytes: res.bytes, joinUrl: joinUrl);
    } on AtrioApiException catch (e) {
      debugPrint(
        'ℹ️ [ChurchQrManager] Error API obteniendo QR (${e.status}, ${e.code}): $e',
      );
      if (e.status == 403 && e.code == 'membership_pending') {
        _cache.remove(key);
        await userProvider.handleMembershipPendingFromApi();
        return ChurchQrResult.failure(
          errorType: ChurchQrErrorType.membershipPending,
          serverMessage: e.message,
        );
      }
      if (e.status == 404 && e.code == 'no_church') {
        _cache.remove(key);
        return ChurchQrResult.failure(
          errorType: ChurchQrErrorType.noChurch,
          serverMessage: e.message,
        );
      }
      return ChurchQrResult.failure(
        errorType: ChurchQrErrorType.networkOrServer,
        serverMessage: e.message,
      );
    } catch (e) {
      debugPrint('ℹ️ [ChurchQrManager] No se pudo obtener QR de iglesia: $e');
      return const ChurchQrResult.failure(
        errorType: ChurchQrErrorType.networkOrServer,
      );
    }
  }

  /// Obtiene o descarga los bytes PNG del código QR de la congregación especificada.
  /// Endpoint: `GET /atrio/portal/api/church/qr.png?download=1` con `Authorization: Bearer <token>`.
  static Future<({Uint8List bytes, String? joinUrl})?> obtenerQr({
    required BuildContext context,
    required int churchId,
  }) async {
    final result = await obtenerQrDetallado(
      context: context,
      churchId: churchId,
    );
    if (!result.isSuccess || result.bytes == null) return null;
    return (bytes: result.bytes!, joinUrl: result.joinUrl);
  }

  /// Despliega el diálogo modal con el código QR ampliado y marco dorado.
  /// Valida siempre la sesión, el estado de aprobación y la caché por usuario/iglesia
  /// antes de presentarlo; ante un error tipado notifica claramente al usuario.
  static Future<void> mostrarModal({
    required BuildContext context,
    required String churchName,
    required String denomination,
    required int churchId,
    Color azulFondo = const Color(0xFF072B4F),
    Color amarilloOro = const Color(0xFFE5A023),
  }) async {
    HapticFeedback.lightImpact();

    final userProvider = context.read<UserProvider>();
    final result = await obtenerQrDetallado(
      context: context,
      churchId: churchId,
    );
    if (!context.mounted) return;

    if (result.isSuccess && result.bytes != null) {
      final currentUser = userProvider.currentUser;
      final String resolvedChurchName =
          (currentUser != null &&
              currentUser.hasChurchAssigned &&
              !UserModel.isDefaultOrDemoChurchName(currentUser.iglesiaActual))
          ? currentUser.iglesiaActual.trim()
          : churchName;

      _mostrarDialogo(
        context: context,
        churchName: resolvedChurchName,
        denomination: denomination,
        qrBytes: result.bytes!,
        joinUrl: result.joinUrl,
        azulFondo: azulFondo,
        amarilloOro: amarilloOro,
      );
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final String errorMessage;
    switch (result.errorType) {
      case ChurchQrErrorType.membershipPending:
        errorMessage = l10n.qrMembresiaPendienteError;
        break;
      case ChurchQrErrorType.noChurch:
        errorMessage = l10n.qrSinIglesiaAsignadaError;
        break;
      case ChurchQrErrorType.unauthenticated:
        errorMessage = l10n.qrRequiereSesionError;
        break;
      case ChurchQrErrorType.networkOrServer:
      case null:
        errorMessage = l10n.errorCargarQrIglesia;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static void _mostrarDialogo({
    required BuildContext context,
    required String churchName,
    required String denomination,
    required Uint8List qrBytes,
    required String? joinUrl,
    required Color azulFondo,
    required Color amarilloOro,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => ChurchQrDialog(
        churchName: churchName,
        denomination: denomination,
        qrBytes: qrBytes,
        joinUrl: joinUrl,
        azulFondo: azulFondo,
        amarilloOro: amarilloOro,
      ),
    );
  }
}

/// Diálogo modal interactivo para visualizar el código QR oficial de la iglesia
/// en alta resolución y permitir copiar/compartir el enlace canónico de vinculación.
class ChurchQrDialog extends StatelessWidget {
  final String churchName;
  final String denomination;
  final Uint8List qrBytes;
  final String? joinUrl;
  final Color azulFondo;
  final Color amarilloOro;

  const ChurchQrDialog({
    super.key,
    required this.churchName,
    required this.denomination,
    required this.qrBytes,
    required this.joinUrl,
    required this.azulFondo,
    required this.amarilloOro,
  });

  Future<void> _compartirWhatsApp(BuildContext context) async {
    if (joinUrl == null || joinUrl!.isEmpty || _isInvalidJoinUrl(joinUrl)) {
      return;
    }
    HapticFeedback.lightImpact();

    final hasInternet = await AtrioConnectivityAlert.checkAndNotify(context);
    if (!hasInternet || !context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final String mensaje =
        l10n?.mensajeWhatsAppInvitacionIglesia(churchName, joinUrl!) ??
        '¡Hola! Te invito a unirte a $churchName en la aplicación ATRIO:\n$joinUrl';

    final String encoded = Uri.encodeComponent(mensaje);
    final Uri appUri = Uri.parse('whatsapp://send?text=$encoded');
    final Uri webUri = Uri.parse('https://wa.me/?text=$encoded');

    try {
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.errorAbrirWhatsAppDispositivo ??
                  'No se pudo abrir WhatsApp en este dispositivo.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.errorAbrirWhatsApp ??
                'Ocurrió un error al intentar abrir WhatsApp.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _compartirCorreo(BuildContext context) async {
    if (joinUrl == null || joinUrl!.isEmpty || _isInvalidJoinUrl(joinUrl)) {
      return;
    }
    HapticFeedback.lightImpact();

    final hasInternet = await AtrioConnectivityAlert.checkAndNotify(context);
    if (!hasInternet || !context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final String subject =
        l10n?.asuntoInvitacionIglesia(churchName) ??
        'Invitación a $churchName en ATRIO';
    final String body =
        l10n?.cuerpoCorreoInvitacionIglesia(churchName, joinUrl!) ??
        '¡Hola!\n\nTe invito a formar parte de nuestra congregación en $churchName a través de la aplicación ATRIO.\n\nPuedes unirte directamente usando este enlace de invitación:\n$joinUrl\n\n¡Te esperamos!';

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      queryParameters: {'subject': subject, 'body': body},
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.errorNoClienteCorreo ??
                  'No se encontró un cliente de correo configurado.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.errorAbrirCorreo ??
                'Ocurrió un error al intentar abrir el correo.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _copiarEnlace(BuildContext context) async {
    if (joinUrl == null || joinUrl!.isEmpty || _isInvalidJoinUrl(joinUrl)) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: joinUrl!));
    if (!context.mounted) return;
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n?.enlaceInvitacionCopiado ??
                    '¡Enlace de invitación copiado al portapapeles!',
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final qrBoxSize = (size.width * 0.62).clamp(180.0, 260.0);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Badge de encabezado
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: azulFondo.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.qr_code_2_rounded, size: 18, color: azulFondo),
                    const SizedBox(width: 6),
                    Text(
                      l10n?.qrOficialIglesiaTitulo ?? 'Código QR Oficial',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: azulFondo,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Nombre de la iglesia
              Text(
                churchName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF072B4F),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (denomination.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  denomination,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                ),
              ],
              const SizedBox(height: 16),
              // Contenedor del QR en alta resolución con marco dorado
              Container(
                width: qrBoxSize,
                height: qrBoxSize,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: amarilloOro.withValues(alpha: 0.7),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    qrBytes,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Subtítulo explicativo
              Text(
                l10n?.qrOficialIglesiaSubtitulo ?? 'Muestra este código para que otros feligreses o visitantes se unan a esta iglesia en ATRIO.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.grey.shade700,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              // Botones de compartir vía WhatsApp y Correo (justo encima de Copiar enlace de invitación)
              if (joinUrl != null &&
                  joinUrl!.isNotEmpty &&
                  !_isInvalidJoinUrl(joinUrl)) ...[
                Row(
                  children: [
                    Expanded(
                      child: _ChurchQrShareCard(
                        title: 'WhatsApp',
                        subtitle: l10n?.compartirInvitacion ?? 'Compartir',
                        faIcon: FontAwesomeIcons.whatsapp,
                        colorIcon: const Color(0xFF25D366),
                        onTap: () => _compartirWhatsApp(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChurchQrShareCard(
                        title: l10n?.correo ?? 'Correo',
                        subtitle: l10n?.compartirInvitacion ?? 'Compartir',
                        icon: Icons.mail_outline_rounded,
                        colorIcon: azulFondo,
                        onTap: () => _compartirCorreo(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azulFondo,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(
                      l10n?.copiarEnlaceInvitacion ??
                          'Copiar enlace de invitación',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () => _copiarEnlace(context),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              // Botón de cerrar
              SizedBox(
                width: double.infinity,
                height: 42,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n?.cerrar ?? 'Cerrar',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta compacta para compartir la invitación de la congregación vía WhatsApp o Correo,
/// con diseño interactivo coherente con los canales de atención de `AyudaSoporteScreen`.
class _ChurchQrShareCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final FaIconData? faIcon;
  final Color colorIcon;
  final VoidCallback onTap;

  const _ChurchQrShareCard({
    required this.title,
    required this.subtitle,
    this.icon,
    this.faIcon,
    required this.colorIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: colorIcon.withValues(alpha: 0.12),
                child: faIcon != null
                    ? FaIcon(faIcon, color: colorIcon, size: 18)
                    : (icon != null
                          ? Icon(icon, color: colorIcon, size: 18)
                          : const SizedBox.shrink()),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
