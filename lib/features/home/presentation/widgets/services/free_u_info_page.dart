import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../bloc/service_bloc.dart';
import '../../bloc/service_state.dart';

class FreeUInfoPage extends StatefulWidget {
  const FreeUInfoPage({super.key});

  @override
  State<FreeUInfoPage> createState() => _FreeUInfoPageState();
}

class _FreeUInfoPageState extends State<FreeUInfoPage>
    with SingleTickerProviderStateMixin {
  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(4, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
      return Tween<Offset>(
        begin: const Offset(0, 0.3), // Desde abajo
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(4, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    // Iniciar la animación
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: Stack(
        children: [
          // Fondo superior con gradiente
          Container(
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.getPrimaryColor(context),
                  AppTheme.getSecondaryColor(context),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Contenido principal
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                bottom: 76.0,
              ), // Espacio para el banner
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Encabezado con flecha a la izquierda y logo centrado
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Logo centrado en toda la pantalla
                      Positioned(
                        child: Center(
                          child: Image.asset(
                            'assets/images/homeimage/FreeU.png',
                            height: 35,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      // Botón de retroceso alineado a la izquierda
                      Positioned(
                        left: 0,
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 55),
                  // Texto principal más grande y en negrita - Animated
                  FadeTransition(
                    opacity: _fadeAnimations[0],
                    child: SlideTransition(
                      position: _slideAnimations[0],
                      child: Text(
                        AppLocalizations.of(
                          context,
                        ).translate('freeUInfo.mainTitle'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: responsiveFontSizesScreen.bodyLarge(
                            context,
                          ),
                          color: AppTheme.getPrimaryTextColor(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Tarjeta glassmorphism 1 - Animated
                  FadeTransition(
                    opacity: _fadeAnimations[1],
                    child: SlideTransition(
                      position: _slideAnimations[1],
                      child: _GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: AppTheme.getPrimaryColor(context),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('freeUInfo.freeTitle'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: responsiveFontSizesScreen
                                          .bodyMedium(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(
                                context,
                              ).translate('freeUInfo.howItWorks'),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: responsiveFontSizesScreen.bodyMedium(
                                  context,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Divider(),
                            const SizedBox(height: 5),
                            _NumberedList([
                              AppLocalizations.of(
                                context,
                              ).translate('freeUInfo.steps.step1'),
                              AppLocalizations.of(
                                context,
                              ).translate('freeUInfo.steps.step2'),
                              AppLocalizations.of(
                                context,
                              ).translate('freeUInfo.steps.step3'),
                              AppLocalizations.of(
                                context,
                              ).translate('freeUInfo.steps.step4'),
                            ]),
                            const SizedBox(height: 5),
                            Text(
                              AppLocalizations.of(
                                context,
                              ).translate('freeUInfo.pointsInfo'),
                              style: TextStyle(
                                fontSize: responsiveFontSizesScreen.bodySmall(
                                  context,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Tarjeta glassmorphism 2 - Animated
                  FadeTransition(
                    opacity: _fadeAnimations[2],
                    child: SlideTransition(
                      position: _slideAnimations[2],
                      child: _GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.refresh,
                                  color: AppTheme.getSuccessColor(context),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('freeUInfo.pointsTitle'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: responsiveFontSizesScreen
                                          .bodyMedium(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            BlocBuilder<ServiceBloc, ServiceState>(
                              builder: (context, serviceState) {
                                // Obtener el precio del servicio base (U-Wifi Internet, serviceId = 1)
                                double basePrice = 55.0; // Valor por defecto

                                if (serviceState is ServiceLoaded &&
                                    serviceState.services.isNotEmpty) {
                                  // Buscar el servicio con serviceId = 1 (U-Wifi Internet)
                                  try {
                                    final baseService = serviceState.services
                                        .firstWhere(
                                          (service) => service.serviceId == 1,
                                        );
                                    basePrice = baseService.value;
                                  } catch (e) {
                                    // Si no se encuentra el servicio con ID 1, usar el valor por defecto
                                    AppLogger.navInfo(
                                      'Servicio base no encontrado en FreeUInfo, usando valor por defecto: \$basePrice',
                                    );
                                  }
                                }

                                // Parámetro para reemplazar {basePrice} en las traducciones
                                final priceParam = {
                                  'basePrice':
                                      '\$${basePrice.toStringAsFixed(0)}',
                                };

                                return _NumberedList([
                                  AppLocalizations.of(
                                    context,
                                  ).translate('freeUInfo.resetInfo1'),
                                  AppLocalizations.of(
                                    context,
                                  ).translateWithNamedParams(
                                    'freeUInfo.resetInfo2',
                                    priceParam,
                                  ),
                                ]);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Botón de acción - Animated
                  FadeTransition(
                    opacity: _fadeAnimations[3],
                    child: SlideTransition(
                      position: _slideAnimations[3],
                      child: ElevatedButton(
                        onPressed: () {
                          AppLogger.navInfo(
                            'Cerrando FreeUInfoPage y navegando a videos (índice 0)',
                          );
                          // Cerrar la página actual y retornar el índice de videos
                          Navigator.of(
                            context,
                          ).pop(0); // Retornar índice 0 (TikTokVideoFeedPage)
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.getBackgroundPrimaryColor(
                            context,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          elevation: 5,
                          shape: const StadiumBorder(),
                          side: BorderSide(
                            color: AppTheme.getPrimaryColor(context),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('freeUInfo.goToFreeU'),
                                style: TextStyle(
                                  color: AppTheme.getPrimaryTextButtonColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .titleLarge(context),
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Image.asset(
                              'assets/images/homeimage/FreeU.png',
                              height: 35,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.getCardColor(context).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _NumberedList extends StatelessWidget {
  final List<String> items;
  const _NumberedList(this.items);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.getPrimaryColor(context),
                        AppTheme.getSecondaryColor(context),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.getBoxShadowColor(
                          context,
                        ).withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveFontSizesScreen.bodyMedium(context),
                        color: AppTheme.getBackgroundColor(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    items[i],
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodySmall(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
