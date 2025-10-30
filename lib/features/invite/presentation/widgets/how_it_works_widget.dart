import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../domain/entities/invite_step.dart';

/// Widget que muestra cómo funciona el proceso de invitación
class HowItWorksWidget extends StatelessWidget {
  const HowItWorksWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título de la sección
        Text(
          AppLocalizations.of(context).translate('invite.howItWorks.title'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),

        const SizedBox(height: 12),

        // Lista de pasos en rectángulos separados
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: InviteSteps.getSteps(context).length,
            itemBuilder: (context, index) {
              return _buildStepCard(InviteSteps.getSteps(context)[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepCard(InviteStep step) {
    return Builder(
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            gradient: AppTheme.getCardGradient(
              context,
            ), // Gradiente para modo oscuro
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.getBorderColor(context),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.getCardColor(context).withAlpha(13),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Número del paso con diseño destacado
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.getPrimaryColor(context),
                      AppTheme.getSecondaryColor(context),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.getSecondaryColor(
                        context,
                      ).withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${step.stepNumber}',
                    style: TextStyle(
                      color: AppTheme.getLightColor(context),
                      fontSize: responsiveFontSizesScreen.bodyLarge(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Contenido del paso
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.bodyLarge(context),
                        fontWeight: FontWeight.w600,
                        color: AppTheme.getPrimaryTextColor(context),
                      ),
                    ),

                    if (step.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        step.description,
                        style: TextStyle(
                          fontSize: responsiveFontSizesScreen.bodySmall(
                            context,
                          ),
                          color: AppTheme.getSecondaryTextColor(context),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
