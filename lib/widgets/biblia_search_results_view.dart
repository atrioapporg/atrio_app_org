import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/biblia_provider.dart';
import '../servicios/bible_service.dart';

/// Vista paginada de resultados de búsqueda bíblica con:
/// - Cabecera de conteo real o tope `1,000+`
/// - `ListView.builder` con claves estables (`ValueKey`) y carga perezosa (100 en 100)
/// - Indicador discreto de carga inferior, reintento incremental y aviso de límite 1,000
class BibliaSearchResultsView extends StatelessWidget {
  static const Color _azulFondo = Color(0xFF072B4F);
  static const Color _amarilloOro = Color(0xFFE5A023);
  static const Color _grisBorde = Color(0xFFE5E5E5);

  final ScrollController scrollController;
  final String idiomaCodigo;
  final VoidCallback onRetryInitialSearch;
  final VoidCallback onRetryLoadMore;
  final VoidCallback onClearSearch;
  final Future<void> Function(
    int bookId,
    String bookName,
    int chapter,
    int verse,
  )
  onVerseTap;

  const BibliaSearchResultsView({
    super.key,
    required this.scrollController,
    required this.idiomaCodigo,
    required this.onRetryInitialSearch,
    required this.onRetryLoadMore,
    required this.onClearSearch,
    required this.onVerseTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final provider = context.watch<BibliaProvider>();

    if (provider.searchErrorMessage != null) {
      return _BibliaSearchErrorState(
        message: l10n.bibliaErrorBusquedaConexion,
        retryLabel: l10n.reintentar,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        onRetry: onRetryInitialSearch,
      );
    }

    if (provider.resultadosBusqueda.isEmpty) {
      return _BibliaSearchEmptyState(
        title: l10n.noVersiculosEncontrados(provider.ultimaConsulta),
        subtitle: l10n.pruebaPalabrasClave,
        screenWidth: screenWidth,
        screenHeight: screenHeight,
      );
    }

    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final numberFormat = NumberFormat.decimalPattern(localeTag);

    final int loadedCount = provider.resultadosBusqueda.length;
    final int remoteTotal = provider.totalResultadosRemotos;
    final String loadedFmt = numberFormat.format(loadedCount);
    final String limitFmt = numberFormat.format(
      BibliaProvider.searchMaxResults,
    );

    final String statusLabel;
    if (provider.superaLimiteMaximo) {
      statusLabel = l10n.bibliaMostrandoResultadosConLimite(
        loadedFmt,
        limitFmt,
      );
    } else if (remoteTotal > loadedCount) {
      statusLabel = l10n.bibliaMostrandoResultadosDeTotal(
        loadedFmt,
        numberFormat.format(remoteTotal),
      );
    } else {
      statusLabel = l10n.bibliaResultadosEncontradosCount(
        loadedCount,
        loadedFmt,
      );
    }

    final bool showEndReached =
        !provider.hasMoreResultados &&
        !provider.limiteMaximoAlcanzado &&
        loadedCount > BibliaProvider.searchPageSize;

    final bool showFooter =
        provider.isLoadingMore ||
        provider.loadMoreErrorMessage != null ||
        provider.limiteMaximoAlcanzado ||
        showEndReached;

    final int itemCount = loadedCount + (showFooter ? 1 : 0);

    return Column(
      children: [
        _BibliaSearchResultsHeader(
          statusLabel: statusLabel,
          closeLabel: l10n.cerrarBusqueda,
          screenWidth: screenWidth,
          onClear: onClearSearch,
        ),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: screenWidth * 0.05,
              vertical: (screenHeight * 0.015).clamp(10.0, 18.0),
            ),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (index == loadedCount) {
                return _BibliaSearchListFooter(
                  key: const ValueKey<String>('bible_search_footer'),
                  isLoadingMore: provider.isLoadingMore,
                  hasLoadMoreError: provider.loadMoreErrorMessage != null,
                  limiteMaximoAlcanzado: provider.limiteMaximoAlcanzado,
                  showEndReached: showEndReached,
                  loadingLabel: l10n.bibliaCargandoMasResultados,
                  loadMoreErrorLabel: l10n.bibliaErrorCargarMasResultados,
                  retryLabel: l10n.reintentar,
                  limitReachedLabel: l10n.bibliaLimiteResultadosAlcanzado(
                    limitFmt,
                  ),
                  endReachedLabel: l10n.finDeResultados,
                  onRetryLoadMore: onRetryLoadMore,
                );
              }

              final item = provider.resultadosBusqueda[index];
              final int bookId = (item['book'] as num).toInt();
              final int capitulo = (item['chapter'] as num).toInt();
              final int versiculo = (item['verse'] as num).toInt();
              final Object? pk = item['pk'];
              final String nombreLibro = provider.obtenerNombreLibro(
                bookId,
                idiomaCodigo: idiomaCodigo,
              );
              final String referencia = '$nombreLibro $capitulo:$versiculo';
              final String texto = BibleService.limpiarTextoVerso(
                item['text'] as String?,
              );
              final String stableKey = pk != null
                  ? 'verse_${provider.versionBusqueda}_pk_$pk'
                  : 'verse_${provider.versionBusqueda}_${bookId}_${capitulo}_$versiculo';

              return Padding(
                key: ValueKey<String>(stableKey),
                padding: EdgeInsetsDirectional.only(
                  bottom: (screenHeight * 0.012).clamp(8.0, 14.0),
                ),
                child: _BibliaVerseResultCard(
                  referencia: referencia,
                  texto: texto,
                  screenWidth: screenWidth,
                  azulFondo: _azulFondo,
                  amarilloOro: _amarilloOro,
                  grisBorde: _grisBorde,
                  onTap: () => onVerseTap(
                    bookId,
                    nombreLibro,
                    capitulo,
                    versiculo,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BibliaSearchResultsHeader extends StatelessWidget {
  final String statusLabel;
  final String closeLabel;
  final double screenWidth;
  final VoidCallback onClear;

  const _BibliaSearchResultsHeader({
    required this.statusLabel,
    required this.closeLabel,
    required this.screenWidth,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: screenWidth * 0.05,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFE5E5E5).withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              statusLabel,
              style: TextStyle(
                color: const Color(0xFF072B4F),
                fontWeight: FontWeight.w600,
                fontSize: (screenWidth * 0.034).clamp(12.5, 15.0),
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onClear,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 6,
                vertical: 4,
              ),
              child: Text(
                closeLabel,
                style: const TextStyle(
                  color: Color(0xFFE5A023),
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BibliaVerseResultCard extends StatelessWidget {
  final String referencia;
  final String texto;
  final double screenWidth;
  final Color azulFondo;
  final Color amarilloOro;
  final Color grisBorde;
  final VoidCallback onTap;

  const _BibliaVerseResultCard({
    required this.referencia,
    required this.texto,
    required this.screenWidth,
    required this.azulFondo,
    required this.amarilloOro,
    required this.grisBorde,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular((screenWidth * 0.03).clamp(10.0, 14.0));
    return Material(
      color: Colors.white,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: EdgeInsetsDirectional.all(
            (screenWidth * 0.035).clamp(12.0, 16.0),
          ),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: grisBorde),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      referencia,
                      style: TextStyle(
                        color: amarilloOro,
                        fontWeight: FontWeight.bold,
                        fontSize: (screenWidth * 0.038).clamp(13.5, 16.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      texto,
                      style: TextStyle(
                        color: azulFondo,
                        fontSize: (screenWidth * 0.037).clamp(13.5, 16.0),
                        height: 1.32,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
                size: (screenWidth * 0.05).clamp(18.0, 24.0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BibliaSearchListFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasLoadMoreError;
  final bool limiteMaximoAlcanzado;
  final bool showEndReached;
  final String loadingLabel;
  final String loadMoreErrorLabel;
  final String retryLabel;
  final String limitReachedLabel;
  final String endReachedLabel;
  final VoidCallback onRetryLoadMore;

  const _BibliaSearchListFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasLoadMoreError,
    required this.limiteMaximoAlcanzado,
    required this.showEndReached,
    required this.loadingLabel,
    required this.loadMoreErrorLabel,
    required this.retryLabel,
    required this.limitReachedLabel,
    required this.endReachedLabel,
    required this.onRetryLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Color(0xFFE5A023),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                loadingLabel,
                style: TextStyle(
                  color: const Color(0xFF072B4F).withValues(alpha: 0.75),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (hasLoadMoreError) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E5E5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loadMoreErrorLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF072B4F),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: onRetryLoadMore,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: Color(0xFFE5A023),
                ),
                label: Text(
                  retryLabel,
                  style: const TextStyle(
                    color: Color(0xFFE5A023),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (limiteMaximoAlcanzado) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: 6, bottom: 18),
        child: Container(
          padding: const EdgeInsetsDirectional.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF072B4F).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE5A023).withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsetsDirectional.only(top: 2),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFFE5A023),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  limitReachedLabel,
                  style: const TextStyle(
                    color: Color(0xFF072B4F),
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (showEndReached) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
        child: Text(
          endReachedLabel,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _BibliaSearchErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final double screenWidth;
  final double screenHeight;
  final VoidCallback onRetry;

  const _BibliaSearchErrorState({
    required this.message,
    required this.retryLabel,
    required this.screenWidth,
    required this.screenHeight,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: screenWidth * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: (screenWidth * 0.14).clamp(44.0, 64.0),
              color: Colors.grey.shade400,
            ),
            SizedBox(height: (screenHeight * 0.015).clamp(10.0, 18.0)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF072B4F),
                fontSize: (screenWidth * 0.038).clamp(14.0, 17.0),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: (screenHeight * 0.02).clamp(14.0, 22.0)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE5A023),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: Text(
                retryLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _BibliaSearchEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final double screenWidth;
  final double screenHeight;

  const _BibliaSearchEmptyState({
    required this.title,
    required this.subtitle,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: screenWidth * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: (screenWidth * 0.14).clamp(44.0, 64.0),
              color: Colors.grey.shade400,
            ),
            SizedBox(height: (screenHeight * 0.015).clamp(10.0, 18.0)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF072B4F),
                fontSize: (screenWidth * 0.038).clamp(14.0, 17.0),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: (screenHeight * 0.01).clamp(8.0, 14.0)),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: (screenWidth * 0.032).clamp(12.5, 15.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
