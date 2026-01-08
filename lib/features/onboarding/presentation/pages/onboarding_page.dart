import 'package:flutter/material.dart';

import '../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../delivery/data/services/modem_delivery_service.dart';
import '../../data/datasources/onboarding_service.dart';
import '../widgets/onboarding_content.dart';

class OnboardingPage extends StatefulWidget {
  final User? user;
  final VoidCallback? onCompleted; // Callback para notificar cuando se complete

  const OnboardingPage({super.key, this.user, this.onCompleted});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late PageController _pageController;
  int _currentPage = 0;
  final OnboardingService _onboardingService = OnboardingService();
  bool _hasUserInteracted = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Añadir listener al controlador para monitorear cambios
    _pageController.addListener(() {
      AppLogger.onboardingInfo(
        'PageController position: ${_pageController.page}',
      );
    });

    AppLogger.onboardingInfo(
      'OnboardingPage initialized for user: ${widget.user?.email}',
    );
    AppLogger.onboardingInfo('Initial page set to 0');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    AppLogger.onboardingInfo('Next page called, current page: $_currentPage');
    AppLogger.onboardingInfo('User has interacted: $_hasUserInteracted');

    // Mark that user has interacted
    _hasUserInteracted = true;

    if (_currentPage < 2) {
      AppLogger.onboardingInfo('Moving to next page...');
      try {
        _pageController
            .nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            )
            .then((_) {
              AppLogger.onboardingInfo('NextPage animation completed');
            })
            .catchError((error) {
              AppLogger.onboardingError('Error in nextPage: $error');
              _tryAnimateToNextPage();
            });
      } catch (e) {
        AppLogger.onboardingError('Exception in nextPage: $e');
        _tryAnimateToNextPage();
      }
    } else {
      AppLogger.onboardingInfo('Finishing onboarding...');
      _finishOnboarding();
    }
  }

  void _tryAnimateToNextPage() {
    try {
      final nextPage = (_currentPage + 1).toDouble();
      AppLogger.onboardingInfo('Trying animateTo page $nextPage');
      _pageController
          .animateToPage(
            _currentPage + 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          )
          .then((_) {
            AppLogger.onboardingInfo('AnimateToPage completed');
          })
          .catchError((error) {
            AppLogger.onboardingError('Error in animateToPage: $error');
            _manuallyUpdatePage();
          });
    } catch (e) {
      AppLogger.onboardingError('Exception in animateToPage: $e');
      _manuallyUpdatePage();
    }
  }

  void _manuallyUpdatePage() {
    // Método de último recurso: actualización manual
    setState(() {
      _currentPage += 1;
      AppLogger.onboardingInfo('Manually set page to $_currentPage');
    });
  }

  Future<void> _finishOnboarding() async {
    AppLogger.onboardingInfo(
      'Finishing onboarding for user: ${widget.user?.email}',
    );
    try {
      // Marcar el onboarding como completado
      await _onboardingService.setOnboardingCompleted();
      AppLogger.onboardingInfo('Onboarding marked as completed');

      // Verificar si el usuario tiene bundles (módem)
      if (widget.user != null) {
        AppLogger.onboardingInfo(
          'Checking bundles for user: ${widget.user!.id}',
        );
        final modemDeliveryService = ModemDeliveryService();

        // Verificar bundles y redirigir según corresponda
        if (!mounted) return;
        await modemDeliveryService.checkBundlesAndRedirect(
          context,
          widget.user!,
        );
        return; // La redirección ya se hizo en el servicio
      }

      // Si no hay usuario o hay algún problema, usar el callback normal
      if (widget.onCompleted != null) {
        AppLogger.onboardingInfo('Calling onCompleted callback (fallback)');
        widget.onCompleted!();
      }
    } catch (e) {
      AppLogger.onboardingError('Error completing onboarding: $e');
      // En caso de error, usar el callback normal
      if (widget.onCompleted != null) {
        widget.onCompleted!();
      }
    }
  }

  Future<void> _skipOnboarding() async {
    AppLogger.onboardingInfo(
      'Skipping onboarding for user: ${widget.user?.email}',
    );
    try {
      // Marcar el onboarding como completado
      await _onboardingService.setOnboardingCompleted();
      AppLogger.onboardingInfo('Onboarding marked as skipped/completed');

      // Notificar al AuthWrapper que el onboarding se completó
      if (widget.onCompleted != null) {
        AppLogger.onboardingInfo('Calling onCompleted callback after skip');
        widget.onCompleted!();
      }
    } catch (e) {
      AppLogger.onboardingError('Error skipping onboarding: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // PageView content que cubre toda la pantalla
          PageView.builder(
            controller: _pageController,
            physics: const ClampingScrollPhysics(),
            itemCount: 3, // Número total de páginas
            onPageChanged: (index) {
              AppLogger.onboardingInfo('Page changed to index: $index');
              if (index != _currentPage) {
                setState(() {
                  _currentPage = index;
                });
                AppLogger.onboardingInfo(
                  'Current page updated to: $_currentPage',
                );
              }
            },
            itemBuilder: (context, index) {
              // Contenido dinámico basado en el índice
              switch (index) {
                case 0:
                  final userName = widget.user?.name != null
                      ? ' ${widget.user!.name}'
                      : '';
                  return OnboardingContent(
                    title: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page1.title'),
                    description: AppLocalizations.of(context)
                        .translateWithParams('onboarding.page1.description', [
                          userName,
                        ]),
                    imagePath: "assets/images/onboarding/logouwifi.png",
                    buttonText: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page1.button'),
                    backgroundColor: AppTheme.getPrimaryColor(context),
                    onButtonPressed: _nextPage,
                    currentPage: _currentPage,
                  );
                case 1:
                  return OnboardingContent(
                    title: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page2.title'),
                    description: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page2.description'),
                    imagePath: "", // Eliminar la imagen para dejar más espacio
                    backgroundColor: AppTheme.getPrimaryColor(context),
                    buttonText: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page2.button'),
                    onButtonPressed: _nextPage,
                    currentPage: _currentPage,
                    showImage: false, // No mostrar la imagen en esta pantalla
                  );
                case 2:
                  return OnboardingContent(
                    title: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page3.title'),
                    description: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page3.description'),
                    imagePath: "",
                    backgroundColor: AppTheme.getPrimaryColor(context),
                    buttonText: AppLocalizations.of(
                      context,
                    ).translate('onboarding.page3.button'),
                    onButtonPressed: _nextPage,
                    currentPage: _currentPage,
                    showImage: false,
                  );
                default:
                  return const SizedBox.shrink();
              }
            },
          ),

          // Skip button posicionado sobre el contenido
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton(
                  onPressed: _skipOnboarding,
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.getCardColor(
                      context,
                    ).withValues(alpha: 0.9),
                    foregroundColor: AppTheme.getSecondaryTextColor(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).translate('onboarding.skip'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyMedium(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Se eliminó el segundo conjunto de controles de navegación
        ],
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}
