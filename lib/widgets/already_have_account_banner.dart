import 'package:atrio/l10n/app_localizations.dart';
import 'package:atrio/providers/user_provider.dart';
import 'package:atrio/widgets/link_existing_account_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Banner destacado con el botón `"Ya tengo cuenta"`, visible únicamente cuando
/// la sesión actual entró con proveedor social y la cuenta está vacía (`can_link_existing == true`).
class AlreadyHaveAccountBanner extends StatelessWidget {
  final bool compact;

  const AlreadyHaveAccountBanner({super.key, this.compact = false});

  static const Color _azulFondo = Color(0xFF072B4F);
  static const Color _amarilloOro = Color(0xFFE5A023);

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    if (!userProvider.isAuthenticated ||
        !userProvider.canLinkExisting ||
        userProvider.hasSelectedOrLinkedChurch) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;

    return Container(
      key: const Key('already_have_account_banner'),
      width: double.infinity,
      margin: EdgeInsetsDirectional.only(bottom: compact ? 10 : 14),
      padding: EdgeInsetsDirectional.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _amarilloOro.withValues(alpha: 0.85),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: _amarilloOro.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.link_rounded,
                  color: _azulFondo,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.yaTengoCuentaBannerTitulo,
                      style: const TextStyle(
                        color: _azulFondo,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 3),
                      Text(
                        l10n.yaTengoCuentaBannerSubtitulo,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              key: const Key('already_have_account_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _amarilloOro,
                foregroundColor: _azulFondo,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.person_search_rounded, size: 18),
              label: Text(
                l10n.yaTengoCuenta,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              onPressed: () => LinkExistingAccountSheet.show(context),
            ),
          ),
        ],
      ),
    );
  }
}
