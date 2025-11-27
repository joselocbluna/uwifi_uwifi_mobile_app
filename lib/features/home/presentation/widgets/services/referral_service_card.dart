import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../../../../core/constants/api_endpoints.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../customer/presentation/bloc/customer_details_bloc.dart';
import 'qr_referral_modal.dart';

class ReferralServiceCard extends StatefulWidget {
  const ReferralServiceCard({super.key});

  @override
  State<ReferralServiceCard> createState() => _ReferralServiceCardState();
}

class _ReferralServiceCardState extends State<ReferralServiceCard>
    with SingleTickerProviderStateMixin {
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
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    _slideAnimations = List.generate(2, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
      return Tween<Offset>(
        begin: const Offset(0.5, 0), // Desde la derecha
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(2, (index) {
      final start = index * 0.15;
      final end = start + 0.5;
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.getDarkCardColor(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          // Imagen animada de fondo - Animated
          Positioned(
            top: 0, // Alineada con el borde superior de la tarjeta
            bottom: 0, // Alineada con el borde inferior de la tarjeta
            right: 0, // Alineada con el borde derecho de la tarjeta
            child: FadeTransition(
              opacity: _fadeAnimations[0],
              child: SlideTransition(
                position: _slideAnimations[0],
                child: SizedBox(
                  width: 200, // Tamaño de la imagen
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: Opacity(
                      opacity:
                          0.8, // Transparencia para que no tape completamente
                      child: Image.asset(
                        'assets/images/homeimage/metalgif.gif',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Contenido principal de la tarjeta (encima de la imagen) - Animated
          FadeTransition(
            opacity: _fadeAnimations[1],
            child: SlideTransition(
              position: _slideAnimations[1],
              child: Container(
                padding: const EdgeInsets.only(top: 8, left: 16, bottom: 8),
                child: Row(
                  children: [
                    // Contenido del lado izquierdo
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Título con imagen UserMetalic
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/homeimage/UserMetalic.png',
                                height: 35,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('home.carousel.referralService'),
                                style: TextStyle(
                                  color: AppTheme.getLightColor(context),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          // Texto descriptivo
                          Text(
                            AppLocalizations.of(context).translate(
                              'home.carousel.referralServiceDescription',
                            ),
                            style: TextStyle(
                              color: AppTheme.getLightColor(context),
                              fontSize: responsiveFontSizesScreen.bodySmall(
                                context,
                              ),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 8),

                          // Botón QR Code (justificado a la izquierda)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // Obtener los detalles del cliente actuales
                                final customerState = context
                                    .read<CustomerDetailsBloc>()
                                    .state;
                                String referralLink;

                                if (customerState is CustomerDetailsLoaded &&
                                    customerState
                                        .customerDetails
                                        .sharedLinkId
                                        .isNotEmpty) {
                                  // Usar el sharedLinkId del cliente para generar el enlace
                                  final sharedLinkId = customerState
                                      .customerDetails
                                      .sharedLinkId;
                                  referralLink =
                                      '${ApiEndpoints.inviteBaseUrl}?linkShared=$sharedLinkId';

                                  AppLogger.navInfo(
                                    'ReferralServiceCard: Usando sharedLinkId para QR - $sharedLinkId',
                                  );
                                } else {
                                  // Enlace de fallback si no hay sharedLinkId disponible
                                  referralLink =
                                      '${ApiEndpoints.inviteBaseUrl}?linkShared=DEMO001';

                                  AppLogger.navInfo(
                                    'ReferralServiceCard: Usando enlace de fallback para QR',
                                  );
                                }

                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: AppTheme.getBackgroundColor(
                                    context,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24),
                                    ),
                                  ),
                                  builder: (context) => QrReferralModal(
                                    referralLink: referralLink,
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.qr_code_rounded,
                                color: AppTheme.getPrimaryColor(context),
                                size: 16,
                              ),
                              label: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('home.carousel.qrCode'),
                                style: TextStyle(
                                  fontSize: responsiveFontSizesScreen.bodySmall(
                                    context,
                                  ),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.getPrimaryColor(
                                  context,
                                ),
                                side: BorderSide(
                                  color: AppTheme.getPrimaryColor(context),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Espacio para la imagen de fondo
                    const SizedBox(width: 80),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
