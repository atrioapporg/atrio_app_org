import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

class IntroEncuentraScreen extends StatefulWidget {
  static const routeName = 'intro_encuentra_screen';
  const IntroEncuentraScreen({super.key});

  @override
  State<IntroEncuentraScreen> createState() => _IntroEncuentraScreenState();
}

class _IntroEncuentraScreenState extends State<IntroEncuentraScreen> {
  static const Color _azulFondo = Color(0xFF072B4F);
  static const Color _amarilloOro = Color(0xFFE5A023);
  static const Color _blancoFondo = Color(0xFFFAF7F0);

  final PageController _pageController = PageController();
  int _currentPage = 0;

  Future<void> _finalizarIntro() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('intro_vista', true);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      'inicio_sesion_screen',
      (route) => false,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final padding = MediaQuery.paddingOf(context);
    final usableHeight = math.max(
      1.0,
      screenHeight - padding.top - padding.bottom,
    );

    final slides = <_OnboardingSlideData>[
      _OnboardingSlideData(
        title: l10n.introTitulo1,
        subtitle: l10n.introSubtitulo1,
        imagePath: 'assets/images/intro_encuentra.png',
      ),
      _OnboardingSlideData(
        title: l10n.introTitulo2,
        subtitle: l10n.introSubtitulo2,
        imagePath: 'assets/images/intro_conecta.png',
      ),
      _OnboardingSlideData(
        title: l10n.introTitulo3,
        subtitle: l10n.introSubtitulo3,
        imagePath: 'assets/images/intro_solicitudes.png',
      ),
      _OnboardingSlideData(
        title: l10n.introTitulo4,
        subtitle: l10n.introSubtitulo4,
        imagePath: 'assets/images/intro_crece.png',
      ),
    ];

    final bool isLastPage = _currentPage == slides.length - 1;

    return Scaffold(
      backgroundColor: _azulFondo,
      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            _OnboardingHeader(usableHeight: usableHeight),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: slides.length,
                itemBuilder: (context, index) {
                  return _OnboardingSlide(
                    data: slides[index],
                    screenWidth: screenWidth,
                    usableHeight: usableHeight,
                    cardColor: _blancoFondo,
                  );
                },
              ),
            ),
            _OnboardingBottomBar(
              azulFondo: _azulFondo,
              amarilloOro: _amarilloOro,
              blancoFondo: _blancoFondo,
              skipLabel: l10n.introSaltar,
              nextLabel: isLastPage ? l10n.introComenzar : l10n.introSiguiente,
              currentPage: _currentPage,
              totalPages: slides.length,
              onSkip: _finalizarIntro,
              onNext: () {
                if (isLastPage) {
                  _finalizarIntro();
                } else {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideData {
  final String title;
  final String subtitle;
  final String imagePath;

  const _OnboardingSlideData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });
}

class _OnboardingHeader extends StatelessWidget {
  final double usableHeight;

  const _OnboardingHeader({required this.usableHeight});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: math.max(48.0, usableHeight * 0.08),
      child: Center(
        child: ExcludeSemantics(
          child: Image.asset(
            'assets/images/logo_encabezado_sinfondo.png',
            height: math.max(32.0, usableHeight * 0.055),
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final _OnboardingSlideData data;
  final double screenWidth;
  final double usableHeight;
  final Color cardColor;

  const _OnboardingSlide({
    required this.data,
    required this.screenWidth,
    required this.usableHeight,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final double titleFontSize = (screenWidth * 0.064).clamp(22.0, 30.0);
    final double subtitleFontSize = (screenWidth * 0.038).clamp(14.0, 17.0);

    return Column(
      children: [
        SizedBox(height: math.max(8.0, usableHeight * 0.015)),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),
              SizedBox(height: math.max(8.0, usableHeight * 0.012)),
              Text(
                data.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: subtitleFontSize,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsetsDirectional.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  data.imagePath,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return ColoredBox(
                      color: Colors.grey.shade200,
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: math.min(64.0, screenWidth * 0.15),
                          color: Colors.grey.shade400,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingBottomBar extends StatelessWidget {
  final Color azulFondo;
  final Color amarilloOro;
  final Color blancoFondo;
  final String skipLabel;
  final String nextLabel;
  final int currentPage;
  final int totalPages;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _OnboardingBottomBar({
    required this.azulFondo,
    required this.amarilloOro,
    required this.blancoFondo,
    required this.skipLabel,
    required this.nextLabel,
    required this.currentPage,
    required this.totalPages,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 76),
      decoration: BoxDecoration(
        color: blancoFondo,
        border: const Border(
          top: BorderSide(color: Color(0xFFE5E0D5)),
        ),
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 20,
        vertical: 14,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            child: Text(
              skipLabel,
              style: TextStyle(
                color: azulFondo,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _OnboardingPageIndicator(
            count: totalPages,
            currentIndex: currentPage,
            activeColor: amarilloOro,
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: amarilloOro,
              foregroundColor: azulFondo,
              elevation: 0,
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
            ),
            onPressed: onNext,
            child: Text(
              nextLabel,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;
  final Color activeColor;

  const _OnboardingPageIndicator({
    required this.count,
    required this.currentIndex,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (index) {
          final bool isActive = index == currentIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsetsDirectional.symmetric(horizontal: 4),
            height: 8,
            width: isActive ? 16 : 8,
            decoration: BoxDecoration(
              color: isActive ? activeColor : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }
}
