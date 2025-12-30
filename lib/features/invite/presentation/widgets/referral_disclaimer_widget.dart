import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';

/// Widget que muestra el disclaimer del plan de referidos
class ReferralDisclaimerWidget extends StatelessWidget {
  const ReferralDisclaimerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(context).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título
          Text(
            AppLocalizations.of(context).translate('invite.disclaimer.title'),
            style: TextStyle(
              fontSize: responsiveFontSizesScreen.bodyMedium(context),
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          const SizedBox(height: 8),

          // Descripción
          Text(
            AppLocalizations.of(
              context,
            ).translate('invite.disclaimer.description'),
            style: TextStyle(
              fontSize: responsiveFontSizesScreen.bodySmall(context),
              color: AppTheme.getSecondaryTextColor(context),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
