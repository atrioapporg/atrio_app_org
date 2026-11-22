import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/providers/iglesia_provider.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/widgets/atrio_connectivity_alert.dart';
import 'package:atrio/widgets/church_qr_dialog.dart';

/// Pantalla de Previsualización y Descarga del Afiche Oficial de Vinculación QR.
/// Permite al Administrador de Iglesia / Pastor visualizar el cartel oficial con
/// el código QR real de su parroquia e imprimirlo o descargarlo en formato PDF A4.
class ChurchPosterPreviewScreen extends StatefulWidget {
  static const String routeName = '/church-poster-preview';

  const ChurchPosterPreviewScreen({super.key});

  @override
  State<ChurchPosterPreviewScreen> createState() => _ChurchPosterPreviewScreenState();
}

class _ChurchPosterPreviewScreenState extends State<ChurchPosterPreviewScreen> {
  Uint8List? _qrBytes;
  String? _joinUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveChurchUrl();
    });
  }

  Future<void> _resolveChurchUrl() async {
    final userProv = context.read<UserProvider>();
    final churchId = userProv.currentUser?.iglesiaId ?? 0;
    final result = await ChurchQrManager.obtenerQrDetallado(
      context: context,
      churchId: churchId,
    );

    if (!mounted) return;
    setState(() {
      _qrBytes = result.bytes;
      _joinUrl = result.joinUrl;
      _isLoading = false;
    });
  }

  Future<void> _compartirPorWhatsApp(String churchName, String joinUrl) async {
    final hasInternet = await AtrioConnectivityAlert.checkAndNotify(context);
    if (!hasInternet || !mounted) return;

    final l10n = AppLocalizations.of(context);
    final String mensaje =
        l10n?.mensajeCompartirQrIglesia(churchName, joinUrl) ??
        '¡Únete a nuestra iglesia $churchName en ATRIO! Escanea nuestro código QR oficial o ingresa aquí: $joinUrl';
    final Uri url = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(mensaje)}',
    );
    final Uri urlWeb = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(mensaje)}',
    );

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(urlWeb)) {
        await launchUrl(urlWeb, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        _mostrarAlertaCompartir(
          l10n?.errorAbrirWhatsAppDispositivo ??
              'No se pudo abrir WhatsApp en este dispositivo.',
        );
      }
    } catch (_) {
      if (!mounted) return;
      _mostrarAlertaCompartir(
        l10n?.errorAbrirWhatsApp ??
            'Ocurrió un error al intentar abrir WhatsApp.',
      );
    }
  }

  Future<void> _compartirPorCorreo(String churchName, String joinUrl) async {
    final hasInternet = await AtrioConnectivityAlert.checkAndNotify(context);
    if (!hasInternet || !mounted) return;

    final l10n = AppLocalizations.of(context);
    final String subject =
        l10n?.asuntoCorreoQrIglesia(churchName) ??
        'Código QR oficial de $churchName en ATRIO';
    final String body =
        l10n?.mensajeCompartirQrIglesia(churchName, joinUrl) ??
        '¡Únete a nuestra iglesia $churchName en ATRIO! Escanea nuestro código QR oficial o ingresa aquí: $joinUrl';

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      queryParameters: {'subject': subject, 'body': body},
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        if (!mounted) return;
        _mostrarAlertaCompartir(
          l10n?.errorNoClienteCorreo ??
              'No se encontró un cliente de correo configurado.',
        );
      }
    } catch (_) {
      if (!mounted) return;
      _mostrarAlertaCompartir(
        l10n?.errorAbrirCorreo ??
            'Ocurrió un error al intentar abrir el correo.',
      );
    }
  }

  void _mostrarAlertaCompartir(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: const Color(0xFF072B4F),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _generateAndPrintPdf(
    String churchName,
    String joinUrl,
    Uint8List? qrBytes,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context pdfContext) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColor.fromHex('072B4F'), width: 3),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(16)),
            ),
            padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                // 1. Encabezado ATRIO
                pw.Column(
                  children: [
                    pw.Text(
                      'ATRIO',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('072B4F'),
                        fontSize: 36,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'APP CRISTIANA - VIVE TU FE EN COMUNIDAD',
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('E5A023'),
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    pw.SizedBox(height: 16),
                    pw.Text(
                      '¡Agrégate a la familia ATRIO!',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        color: PdfColor.fromHex('072B4F'),
                        fontSize: 26,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('F0F4F8'),
                        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                      ),
                      child: pw.Text(
                        churchName,
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          color: PdfColor.fromHex('072B4F'),
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. Código QR Vectorial Nítido
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(16)),
                    border: pw.Border.all(
                      color: PdfColor.fromHex('E5A023'),
                      width: 4,
                    ),
                  ),
                  child: qrBytes != null
                      ? pw.Image(
                          pw.MemoryImage(qrBytes),
                          width: 200,
                          height: 200,
                          fit: pw.BoxFit.contain,
                        )
                      : pw.BarcodeWidget(
                          barcode: pw.Barcode.qrCode(
                            errorCorrectLevel: pw.BarcodeQRCorrectionLevel.high,
                          ),
                          data: joinUrl,
                          width: 200,
                          height: 200,
                        ),
                ),

                // 3. Botón / Call To Action
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('E5A023'),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(24)),
                  ),
                  child: pw.Text(
                    'Escanea aquí y conéctate con nuestra congregación',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      color: PdfColor.fromHex('072B4F'),
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),

                // 4. Beneficios del Feligrés
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                  children: [
                    _pdfPillarItem('Eventos', 'Mis actividades y cultos'),
                    _pdfPillarItem('Comunidad', 'Peticiones y comunión'),
                    _pdfPillarItem('Avisos', 'Notificaciones pastorales'),
                  ],
                ),

                // 5. Enlace canónico en texto para respaldo
                pw.Text(
                  'Enlace oficial: $joinUrl',
                  style: pw.TextStyle(
                    color: PdfColor.fromHex('64748B'),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Afiche_QR_${churchName.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _pdfPillarItem(String title, String subtitle) {
    return pw.Column(
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            color: PdfColor.fromHex('072B4F'),
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          subtitle,
          style: pw.TextStyle(
            color: PdfColor.fromHex('64748B'),
            fontSize: 8,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userProv = context.watch<UserProvider>();
    final iglesiaProv = context.watch<IglesiaProvider>();

    final churchName = iglesiaProv.iglesiaActual?.nombre.isNotEmpty == true
        ? iglesiaProv.iglesiaActual!.nombre
        : (userProv.currentUser?.iglesiaActual.isNotEmpty == true &&
                userProv.currentUser!.iglesiaActual != 'Sin iglesia seleccionada')
            ? userProv.currentUser!.iglesiaActual
            : 'Parroquia San Pedro Nolasco';

    final String effectiveJoinUrl =
        _joinUrl ?? 'https://atrioapp.odoo19rd.com';
    final bool isChurchAdmin = userProv.currentUser?.isChurchAdmin ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFF04182C),
      appBar: AppBar(
        title: Text(
          l10n?.aficheQrOficial ?? 'Afiche y QR Oficial',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF072B4F),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!_isLoading && _joinUrl != null)
            IconButton(
              icon: const Icon(Icons.share_rounded),
              tooltip: l10n?.compartirEnlaceIglesia ?? 'Compartir Enlace',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _joinUrl!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enlace copiado al portapapeles.'),
                    backgroundColor: Color(0xFF072B4F),
                  ),
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE5A023)),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
                child: Column(
                  children: [
                    // Tarjeta gráfica del afiche escalada para caber sin scroll
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox(
                            width: 340,
                            child: PosterGraphicCard(
                              churchName: churchName,
                              joinUrl: effectiveJoinUrl,
                              qrBytes: _qrBytes,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Texto instructivo pastoral compacto
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF072B4F).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFFE5A023),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n?.imprimeColocaAfiche ??
                                  'Imprime este cartel y colócalo en la entrada o boletín de tu iglesia para que los feligreses se unan escaneando el código QR.',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isChurchAdmin) ...[
                      const SizedBox(height: 10),
                      _PosterShareChannelsRow(
                        whatsappTitle: 'WhatsApp',
                        whatsappSubtitle:
                            l10n?.compartirPorWhatsApp ?? 'Enviar QR',
                        emailTitle: l10n?.correo ?? 'Correo',
                        emailSubtitle: l10n?.compartirPorCorreo ?? 'Enviar QR',
                        onWhatsAppTap: () => _compartirPorWhatsApp(
                          churchName,
                          effectiveJoinUrl,
                        ),
                        onEmailTap: () =>
                            _compartirPorCorreo(churchName, effectiveJoinUrl),
                      ),
                    ],
                    const SizedBox(height: 10),

                    // Botón principal de impresión / guardado PDF
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5A023),
                          foregroundColor: const Color(0xFF072B4F),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.picture_as_pdf_rounded,
                          size: 20,
                        ),
                        label: Text(
                          l10n?.descargarAfichePdf ??
                              'Descargar / Imprimir Afiche (PDF)',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () => _generateAndPrintPdf(
                          churchName,
                          effectiveJoinUrl,
                          _qrBytes,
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

/// Tarjeta que reproduce visualmente el afiche oficial de ATRIO
class PosterGraphicCard extends StatelessWidget {
  final String churchName;
  final String joinUrl;
  final Uint8List? qrBytes;

  const PosterGraphicCard({
    super.key,
    required this.churchName,
    required this.joinUrl,
    this.qrBytes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // 1. Cabecera con degradado y branding
            Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF072B4F), Color(0xFF0F3E6C)],
                ),
              ),
              child: Column(
                children: [
                  // Logo ATRIO
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/logo_encabezado_sinfondo.png',
                        height: 38,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.church,
                          color: Color(0xFFE5A023),
                          size: 34,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'APP CRISTIANA',
                    style: TextStyle(
                      color: Color(0xFFE5A023),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '¡Agrégate a la\nfamilia ATRIO!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Nombre de la Parroquia
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      churchName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Código QR Central con Marco Dorado
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsetsDirectional.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE5A023), // Oro ATRIO
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE5A023).withValues(alpha: 0.25),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: qrBytes != null
                        ? Image.memory(
                            qrBytes!,
                            width: 210,
                            height: 210,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          )
                        : QrImageView(
                            data: joinUrl,
                            version: QrVersions.auto,
                            size: 210,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Color(0xFF072B4F),
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Color(0xFF072B4F),
                            ),
                            errorCorrectionLevel: QrErrorCorrectLevel.Q,
                          ),
                  ),
                  const SizedBox(height: 20),

                  // Call To Action Dorado
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5A023),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE5A023).withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.qr_code_scanner_rounded,
                          color: Color(0xFF072B4F),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Escanea aquí y conéctate con nuestra iglesia',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF072B4F),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 3. Pie con Iconos de la Comunidad (Eventos, Comunidad, Avisos)
            Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.symmetric(vertical: 16, horizontal: 24),
              decoration: const BoxDecoration(
                color: Color(0xFF072B4F),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  PosterPillarItem(
                    icon: Icons.calendar_month_rounded,
                    label: 'Eventos',
                  ),
                  PosterPillarItem(
                    icon: Icons.groups_rounded,
                    label: 'Comunidad',
                  ),
                  PosterPillarItem(
                    icon: Icons.notifications_active_rounded,
                    label: 'Avisos',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Elemento del pie del afiche
class PosterPillarItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const PosterPillarItem({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFFE5A023), size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Fila con los dos botones de canales (WhatsApp y Correo) para compartir el QR oficial
class _PosterShareChannelsRow extends StatelessWidget {
  final String whatsappTitle;
  final String whatsappSubtitle;
  final String emailTitle;
  final String emailSubtitle;
  final VoidCallback onWhatsAppTap;
  final VoidCallback onEmailTap;

  const _PosterShareChannelsRow({
    required this.whatsappTitle,
    required this.whatsappSubtitle,
    required this.emailTitle,
    required this.emailSubtitle,
    required this.onWhatsAppTap,
    required this.onEmailTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PosterShareChannelCard(
            title: whatsappTitle,
            subtitle: whatsappSubtitle,
            faIcon: FontAwesomeIcons.whatsapp,
            colorIcon: const Color(0xFF25D366),
            onTap: onWhatsAppTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PosterShareChannelCard(
            title: emailTitle,
            subtitle: emailSubtitle,
            icon: Icons.mail_outline_rounded,
            colorIcon: const Color(0xFFE5A023),
            onTap: onEmailTap,
          ),
        ),
      ],
    );
  }
}

/// Tarjeta individual inspirada en `_ContactCard` de Ayuda y Soporte
class _PosterShareChannelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final FaIconData? faIcon;
  final Color colorIcon;
  final VoidCallback onTap;

  const _PosterShareChannelCard({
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
      color: const Color(0xFF072B4F),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colorIcon.withValues(alpha: 0.15),
                child: faIcon != null
                    ? FaIcon(faIcon, color: colorIcon, size: 18)
                    : (icon != null
                          ? Icon(icon, color: colorIcon, size: 18)
                          : const SizedBox.shrink()),
              ),
              const SizedBox(width: 10),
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
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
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
