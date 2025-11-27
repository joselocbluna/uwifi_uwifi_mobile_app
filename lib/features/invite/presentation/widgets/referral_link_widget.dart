import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../customer/domain/entities/customer_details.dart';
import '../../../customer/presentation/bloc/customer_details_bloc.dart';
import '../bloc/invite_bloc.dart';
import '../bloc/invite_event.dart';

/// Widget para mostrar y compartir el enlace de referido
class ReferralLinkWidget extends StatefulWidget {
  final String referralLink;
  final String referralCode;

  const ReferralLinkWidget({
    required this.referralLink,
    required this.referralCode,
    super.key,
  });

  @override
  State<ReferralLinkWidget> createState() => _ReferralLinkWidgetState();
}

class _ReferralLinkWidgetState extends State<ReferralLinkWidget>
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
    _slideAnimations = List.generate(3, (index) {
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

    _fadeAnimations = List.generate(3, (index) {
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        gradient: AppTheme.getCardGradient(
          context,
        ), // Gradiente para modo oscuro
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.getBorderColor(context), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.getCardColor(context).withAlpha(13),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título y contenedor del enlace en una sola fila - Animated
          FadeTransition(
            opacity: _fadeAnimations[0],
            child: SlideTransition(
              position: _slideAnimations[0],
              child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('invite.referralLink.title'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.bodyLarge(context),
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Botón de copiar
              GestureDetector(
                onTap: () {
                  final customerState = context
                      .read<CustomerDetailsBloc>()
                      .state;
                  CustomerDetails? customerDetails;

                  if (customerState is CustomerDetailsLoaded) {
                    customerDetails = customerState.customerDetails;
                    AppLogger.navInfo(
                      'ReferralLinkWidget: Copiando enlace - sharedLinkId: ${customerDetails.sharedLinkId}',
                    );
                  }

                  context.read<InviteBloc>().add(
                    CopyReferralLinkEvent(
                      widget.referralLink,
                      customerDetails: customerDetails,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.getPrimaryColor(context),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.copy,
                    color: AppTheme.getLightColor(context),
                    size: 16,
                  ),
                ),
              ),
            ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Contenedor del enlace - Animated
          FadeTransition(
            opacity: _fadeAnimations[1],
            child: SlideTransition(
              position: _slideAnimations[1],
              child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.getSecondaryBackgroundColor(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.getBorderColor(context)),
            ),
            child: Text(
              widget.referralLink,
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodySmall(context),
                color: AppTheme.getSecondaryTextColor(context),
              ),
              overflow: TextOverflow.ellipsis,
            ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Botones de acción - Animated
          FadeTransition(
            opacity: _fadeAnimations[2],
            child: SlideTransition(
              position: _slideAnimations[2],
              child: Row(
            children: [
              // Botón Share Link
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    final customerState = context
                        .read<CustomerDetailsBloc>()
                        .state;
                    CustomerDetails? customerDetails;

                    if (customerState is CustomerDetailsLoaded) {
                      customerDetails = customerState.customerDetails;
                    }

                    context.read<InviteBloc>().add(
                      ShareReferralLinkEvent(
                        widget.referralLink,
                        customerDetails: customerDetails,
                      ),
                    );
                  },
                  icon: const Icon(Icons.share, size: 16),
                  label: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('invite.referralLink.shareButton'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.buttonSmall(context),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getPrimaryColor(context),
                    foregroundColor: AppTheme.getLightColor(context),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Botón QR Code
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _showQRCodeDialog(context);
                  },
                  icon: const Icon(Icons.qr_code, size: 16),
                  label: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('invite.referralLink.qrButton'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.buttonSmall(context),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.getSecondaryTextColor(context),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide(color: AppTheme.getBorderColor(context)),
                  ),
                ),
              ),
            ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showQRCodeDialog(BuildContext context) {
    context.read<InviteBloc>().add(GenerateQRCodeEvent(widget.referralLink));

    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<InviteBloc>(),
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.getCardColor(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('invite.referralLink.qrButton'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.headingSmall(context),
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),

                const SizedBox(height: 20),

                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.getLightColor(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.getBorderColor(context)),
                  ),
                  child: QrImageView(
                    data: widget.referralLink,
                    size: 200.0,
                    backgroundColor: AppTheme.getLightColor(context),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('invite.referralLink.qrDescription'),
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                    fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.getPrimaryColor(context),
                  ),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('invite.referralLink.closeButton'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.buttonMedium(context),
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
