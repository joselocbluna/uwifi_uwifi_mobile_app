import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../../features/auth/presentation/bloc/auth_state.dart'
    as app_auth;
import '../../../../../features/home/presentation/bloc/service_bloc.dart';
import '../../../../../features/home/presentation/bloc/service_state.dart';
import '../../../../../features/profile/presentation/bloc/wallet_bloc.dart';
import '../../../../../features/profile/presentation/bloc/wallet_state.dart';
import '../../../domain/entities/ad.dart';

/// ✅ Specialized widget to display user points information
/// Modal bottom sheet with minimalist design and progress bar
class PointsInfoBottomSheet extends StatelessWidget {
  final Ad video;
  final int principalPoints;
  final int affiliatePoints;
  final int totalPoints;
  final double totalDollars;
  final bool isAffiliate;

  const PointsInfoBottomSheet({
    required this.video,
    required this.principalPoints,
    required this.affiliatePoints,
    required this.totalPoints,
    required this.totalDollars,
    required this.isAffiliate,
    super.key,
  });

  /// Static method to show the bottom sheet
  static Future<void> show(BuildContext context, Ad video) {
    // Log event in the logger
    AppLogger.videoInfo(
      '📊 Showing PointsInfoBottomSheet for video: ${video.id}',
    );

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        // Get user type from AuthBloc
        final authState = context.read<AuthBloc>().state;
        final isAffiliate =
            authState is app_auth.AuthAuthenticated &&
            authState.user.isAffiliate;

        return BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            // Get points and dollars from WalletBloc (solo del backend, sin puntos locales)
            int principalPoints = 0;
            int affiliatePoints = 0;
            int totalPoints = 0;
            double totalDollars = 0.0;

            if (state is WalletLoaded && state.customerPoints != null) {
              principalPoints = state.customerPoints!.principalPoints;
              affiliatePoints = state.customerPoints!.affiliatePoints;
              totalPoints = state.customerPoints!.totalPointsEarned;
              totalDollars = state.customerPoints!.totalDollars;
            }

            return PointsInfoBottomSheet(
              video: video,
              principalPoints: principalPoints,
              affiliatePoints: affiliatePoints,
              totalPoints: totalPoints,
              totalDollars: totalDollars,
              isAffiliate: isAffiliate,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with title and close button
          Row(
            children: [
              _buildPointsIcon(context),
              const SizedBox(width: 12),
              // Title and subtitle
              Expanded(child: _buildHeaderContent()),
              // Close button
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Points section (Row para usuarios residenciales, Column para afiliados)
          isAffiliate ? _buildCurrentPoints() : _buildPointsRow(),

          // Progress bar (solo para usuarios residenciales)
          if (!isAffiliate) ...[
            const SizedBox(height: 16),
            _buildProgressBar(context),
          ],

          const SizedBox(height: 16),

          // Informative text
          _buildInfoText(),

          const SizedBox(height: 24),

          // Safe area padding at the bottom
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  // Widget to display the points icon
  Widget _buildPointsIcon(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.getOrangeColor(context),
            AppTheme.getBackgroundOrangeColor(context),
          ],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.getOrangeColor(context).withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.monetization_on,
          color: AppTheme.getInfoColor(context),
          size: 24,
        ),
      ),
    );
  }

  // Widget to display the header content
  Widget _buildHeaderContent() {
    return Builder(
      builder: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).translate('videos.pointsInfo.title'),
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyLarge(context),
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(
                context,
              ).translate('videos.pointsInfo.subtitle'),
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                color: AppTheme.getSecondaryTextColor(context),
              ),
            ),
          ],
        );
      },
    );
  }

  // Widget to display current points (principal points)
  Widget _buildCurrentPoints() {
    return Builder(
      builder: (context) {
        return Column(
          children: [
            Text(
              AppLocalizations.of(
                context,
              ).translate('videos.pointsInfo.currentPoints'),
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyLarge(context),
                fontWeight: FontWeight.w500,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$principalPoints',
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.headingLarge(context),
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }

  // Widget to display both points in a row (para usuarios residenciales)
  Widget _buildPointsRow() {
    return Builder(
      builder: (context) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Your current Points
            Expanded(
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('videos.pointsInfo.currentPoints'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyMedium(context),
                      fontWeight: FontWeight.w500,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$principalPoints',
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.headingLarge(context),
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Divider vertical
            Container(
              width: 1,
              height: 60,
              color: AppTheme.getDetailsGreyColor(context),
            ),
            // Affiliate Points
            Expanded(
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('videos.pointsInfo.affiliatesPoints'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyMedium(context),
                      fontWeight: FontWeight.w500,
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$affiliatePoints',
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.headingLarge(context),
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // Widget to display the progress bar
  Widget _buildProgressBar(BuildContext context) {
    // Calcular el progreso y estados de los círculos usando totalDollars
    double progress = 0.0;
    bool isFirstActive = false;
    bool isSecondActive = false;
    bool isThirdActive = false;
    bool isFourthActive = false;
    bool isFifthActive = false;

    // Determinar qué círculos están activos basado en los dólares
    isFirstActive = totalDollars >= 10.0; // $10
    isSecondActive = totalDollars >= 20.0; // $20
    isThirdActive = totalDollars >= 30.0; // $30
    isFourthActive = totalDollars >= 40.0; // $40
    isFifthActive = totalDollars >= 55.0; // Precio máximo

    // Calcular el progreso para la línea (solo después de $20)
    // ✅ NUEVO: La línea solo se muestra después de alcanzar $20
    if (totalDollars < 20.0) {
      progress = 0.0; // Sin progreso visible hasta $20
    } else if (totalDollars >= 55.0) {
      progress = 1.0; // 100% de progreso
    } else if (totalDollars >= 40.0) {
      // Entre $40 y precio máximo ($40 a $55)
      // Mapear de 0.88 a 1.0 (desde $30 hasta el final)
      progress = 0.88 + ((totalDollars - 40.0) / 15.0) * 0.12;
    } else if (totalDollars >= 30.0) {
      // Entre $30 y $40
      // Mapear de 0.66 a 0.88 (desde $20 hasta $30)
      progress = 0.66 + ((totalDollars - 30.0) / 10.0) * 0.22;
    } else if (totalDollars >= 20.0) {
      // Entre $20 y $30
      // Mapear de 0.0 a 0.66 (comienza en $20)
      progress = ((totalDollars - 20.0) / 10.0) * 0.66;
    }

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Línea de conexión (background)
          Positioned(
            left: 30,
            right: 30,
            child: Container(height: 4, color: Colors.grey.shade300),
          ),
          // Línea de progreso (foreground)
          Positioned(
            left: 30,
            width: (MediaQuery.of(context).size.width - 76) * progress,
            child: Container(height: 4, color: AppTheme.getTealColor(context)),
          ),
          // Círculos de puntos
          BlocBuilder<ServiceBloc, ServiceState>(
            builder: (context, serviceState) {
              // Obtener el precio del servicio base (U-Wifi Internet, serviceId = 1)
              double basePrice = 55.0; // Valor por defecto

              if (serviceState is ServiceLoaded &&
                  serviceState.services.isNotEmpty) {
                // Buscar el servicio con serviceId = 1 (U-Wifi Internet)
                try {
                  final baseService = serviceState.services.firstWhere(
                    (service) => service.serviceId == 1,
                  );
                  basePrice = baseService.value;
                } catch (e) {
                  // Si no se encuentra el servicio con ID 1, usar el valor por defecto
                  AppLogger.videoInfo(
                    'Servicio base no encontrado, usando valor por defecto: \$basePrice',
                  );
                }
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPointCircle(
                    '\$10',
                    isFirstActive,
                    isFirstActive
                        ? AppTheme.getTealColor(context)
                        : AppTheme.getDetailsGreyColor(context),
                    context,
                  ),
                  _buildPointCircle(
                    '\$20',
                    isSecondActive,
                    isSecondActive
                        ? AppTheme.getTealColor(context)
                        : AppTheme.getDetailsGreyColor(context),
                    context,
                  ),
                  _buildPointCircle(
                    '\$30',
                    isThirdActive,
                    isThirdActive
                        ? AppTheme.getTealColor(context)
                        : AppTheme.getDetailsGreyColor(context),
                    context,
                  ),
                  _buildPointCircle(
                    '\$40',
                    isFourthActive,
                    isFourthActive
                        ? AppTheme.getTealColor(context)
                        : AppTheme.getDetailsGreyColor(context),
                    context,
                  ),
                  _buildPointCircle(
                    '\$${basePrice.toStringAsFixed(0)}',
                    isFifthActive,
                    isFifthActive
                        ? AppTheme.getTealColor(context)
                        : AppTheme.getDetailsGreyColor(context),
                    context,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // Widget para construir los círculos de puntos
  Widget _buildPointCircle(
    String value,
    bool isActive,
    Color color,
    BuildContext context,
  ) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? color : AppTheme.getTertiaryColor(context),
        border: Border.all(
          color: isActive
              ? AppTheme.getTealColor(context)
              : AppTheme.getTertiaryColor(context),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? AppTheme.getTealColor(context).withValues(alpha: 0.3)
                : AppTheme.getTrasnparentColor(context),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          value,
          style: TextStyle(
            color: AppTheme.getInfoColor(context),
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.bodyMedium(context),
          ),
        ),
      ),
    );
  }

  // Widget to display informative text
  Widget _buildInfoText() {
    return Builder(
      builder: (context) {
        return Text(
          AppLocalizations.of(context).translate('videos.pointsInfo.infoText'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.bodyMedium(context),
            color: AppTheme.getSecondaryTextColor(context),
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        );
      },
    );
  }
}
