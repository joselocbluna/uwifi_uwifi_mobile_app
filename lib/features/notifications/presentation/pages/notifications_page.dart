import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';

/// Página de notificaciones
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.getBackgroundColor(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('notifications.title'),
          style: TextStyle(
            color: AppTheme.getPrimaryTextColor(context),
            fontSize: responsiveFontSizesScreen.headingMedium(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono de campana
                Icon(
                  Icons.notifications_outlined,
                  size: 80,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                const SizedBox(height: 24),
                
                // Mensaje de no hay notificaciones
                Text(
                  AppLocalizations.of(context).translate('notifications.noNotifications'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.headingSmall(context),
                    fontWeight: FontWeight.w600,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                
                Text(
                  AppLocalizations.of(context).translate('notifications.noNotificationsMessage'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.bodyMedium(context),
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
