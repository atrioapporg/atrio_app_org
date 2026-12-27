import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

/// Perfil inmutable del desarrollador para mostrar en el diálogo minimalista.
class PerfilDesarrollador {
  const PerfilDesarrollador({
    required this.nombre,
    required this.iniciales,
    required this.correo,
    required this.whatsappVisible,
    required this.whatsappNumero,
    required this.sitioWebUrl,
    required this.sitioWebVisible,
    required this.githubUrl,
    required this.githubVisible,
  });

  final String nombre;
  final String iniciales;
  final String correo;
  final String whatsappVisible;
  final String whatsappNumero;
  final String sitioWebUrl;
  final String sitioWebVisible;
  final String githubUrl;
  final String githubVisible;

  /// Datos por defecto del desarrollador.
  static const PerfilDesarrollador lenin = PerfilDesarrollador(
    nombre: 'Lenin Linares Guerrero',
    iniciales: 'LL',
    correo: 'leningrado777@gmail.com',
    whatsappVisible: '+1 (809) 958-7028',
    whatsappNumero: '18099587028',
    sitioWebUrl: 'https://www.lenin77.xyz',
    sitioWebVisible: 'www.lenin77.xyz',
    githubUrl: 'https://github.com/lenin77xyz',
    githubVisible: 'github.com/lenin77xyz',
  );
}

/// Ventana minimalista con la información de contacto del desarrollador,
/// adaptada a la paleta y localizaciones de ATRIO.
class DialogoInfoDesarrollador extends StatelessWidget {
  const DialogoInfoDesarrollador({
    super.key,
    this.perfil = PerfilDesarrollador.lenin,
    this.urlLauncher,
  });

  final PerfilDesarrollador perfil;
  final Future<bool> Function(Uri uri)? urlLauncher;

  static const Color _azulAtrio = Color(0xFF072B4F);
  static const Color _cremaFondo = Color(0xFFFAF7F0);
  static const Color _doradoAvatar = Color(0xFFFDE68A);
  static const Color _doradoAccionClaro = Color(0xFFC28518);
  static const Color _doradoAccionOscuro = Color(0xFFE5A023);
  static const Color _textoSecundarioClaro = Color(0xFF5D6B7A);
  static const Color _divisorClaro = Color(0xFFE5DFD2);

  /// Muestra el diálogo minimalista con la información del desarrollador.
  static Future<void> mostrar(
    BuildContext context, {
    PerfilDesarrollador perfil = PerfilDesarrollador.lenin,
    Future<bool> Function(Uri uri)? urlLauncher,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => DialogoInfoDesarrollador(
        perfil: perfil,
        urlLauncher: urlLauncher,
      ),
    );
  }

  Future<void> _abrirUri(BuildContext context, Uri uri) async {
    final l10n = AppLocalizations.of(context)!;
    final Future<bool> Function(Uri target) launcher =
        urlLauncher ??
        (Uri target) => launchUrl(target, mode: LaunchMode.externalApplication);
    bool lanzado = false;
    try {
      lanzado = await launcher(uri);
    } catch (_) {
      lanzado = false;
    }
    if (!context.mounted || lanzado) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.noSePudoAbrirEnlace(uri.toString())),
      ),
    );
  }

  Future<void> _copiarValor(BuildContext context, String valor) async {
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: valor));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.copiadoAlPortapapeles),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textos = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final bool esOscuro = theme.brightness == Brightness.dark;

    final Color fondoDialogo =
        esOscuro ? colorScheme.surfaceContainerHigh : _cremaFondo;
    final Color fondoAvatar = esOscuro
        ? _doradoAccionOscuro.withValues(alpha: 0.22)
        : _doradoAvatar;
    final Color textoAvatar = esOscuro ? _doradoAccionOscuro : _azulAtrio;
    final Color textoPrincipal = esOscuro ? colorScheme.onSurface : _azulAtrio;
    final Color textoSecundario =
        esOscuro ? colorScheme.onSurfaceVariant : _textoSecundarioClaro;
    final Color colorDivisor =
        esOscuro ? colorScheme.outlineVariant : _divisorClaro;
    final Color colorAccion =
        esOscuro ? _doradoAccionOscuro : _doradoAccionClaro;

    return Dialog(
      backgroundColor: fondoDialogo,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: fondoAvatar,
                    child: Text(
                      perfil.iniciales,
                      style: textos.titleMedium?.copyWith(
                        color: textoAvatar,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  perfil.nombre,
                  textAlign: TextAlign.center,
                  style: textos.titleLarge?.copyWith(
                    color: textoPrincipal,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.desarrollador,
                  textAlign: TextAlign.center,
                  style: textos.bodyMedium?.copyWith(
                    color: textoSecundario,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Divider(height: 24, color: colorDivisor),
                _FilaContactoDesarrollador(
                  icono: Icons.mail_outline_rounded,
                  etiqueta: l10n.correo,
                  valor: perfil.correo,
                  tooltipCopiar: l10n.copiar,
                  colorPrincipal: textoPrincipal,
                  colorSecundario: textoSecundario,
                  onTap: () => _abrirUri(
                    context,
                    Uri(scheme: 'mailto', path: perfil.correo),
                  ),
                  onCopiar: () => _copiarValor(context, perfil.correo),
                ),
                _FilaContactoDesarrollador(
                  icono: Icons.chat_bubble_outline_rounded,
                  etiqueta: l10n.whatsapp,
                  valor: perfil.whatsappVisible,
                  tooltipCopiar: l10n.copiar,
                  colorPrincipal: textoPrincipal,
                  colorSecundario: textoSecundario,
                  onTap: () => _abrirUri(
                    context,
                    Uri.parse('https://wa.me/${perfil.whatsappNumero}'),
                  ),
                  onCopiar: () => _copiarValor(context, perfil.whatsappVisible),
                ),
                _FilaContactoDesarrollador(
                  icono: Icons.language_rounded,
                  etiqueta: l10n.sitioWeb,
                  valor: perfil.sitioWebVisible,
                  tooltipCopiar: l10n.copiar,
                  colorPrincipal: textoPrincipal,
                  colorSecundario: textoSecundario,
                  onTap: () => _abrirUri(context, Uri.parse(perfil.sitioWebUrl)),
                  onCopiar: () => _copiarValor(context, perfil.sitioWebUrl),
                ),
                _FilaContactoDesarrollador(
                  icono: Icons.code_rounded,
                  etiqueta: l10n.github,
                  valor: perfil.githubVisible,
                  tooltipCopiar: l10n.copiar,
                  colorPrincipal: textoPrincipal,
                  colorSecundario: textoSecundario,
                  onTap: () => _abrirUri(context, Uri.parse(perfil.githubUrl)),
                  onCopiar: () => _copiarValor(context, perfil.githubUrl),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: colorAccion,
                    ),
                    child: Text(
                      l10n.cerrar,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaContactoDesarrollador extends StatelessWidget {
  const _FilaContactoDesarrollador({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    required this.tooltipCopiar,
    required this.colorPrincipal,
    required this.colorSecundario,
    required this.onTap,
    required this.onCopiar,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final String tooltipCopiar;
  final Color colorPrincipal;
  final Color colorSecundario;
  final VoidCallback onTap;
  final VoidCallback onCopiar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 8,
        ),
        child: Row(
          children: <Widget>[
            Icon(icono, size: 20, color: colorPrincipal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    etiqueta,
                    style: textos.labelSmall?.copyWith(
                      color: colorSecundario,
                    ),
                  ),
                  Text(
                    valor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textos.bodyMedium?.copyWith(
                      color: colorPrincipal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.copy_rounded,
                size: 18,
                color: colorPrincipal,
              ),
              tooltip: tooltipCopiar,
              visualDensity: VisualDensity.compact,
              onPressed: onCopiar,
            ),
          ],
        ),
      ),
    );
  }
}
