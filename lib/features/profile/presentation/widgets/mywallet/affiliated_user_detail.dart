import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../domain/entities/affiliated_user.dart';

class AffiliatedUserDetail extends StatelessWidget {
  final AffiliatedUser user;

  const AffiliatedUserDetail({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.getBackgroundColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar
            CircleAvatar(
              radius: 50,
              backgroundColor: user.isAffiliate
                  ? AppTheme.getDetailsGreyColor(context)
                  : AppTheme.getTealColor(context),
              child: Text(
                user.initials,
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.headingLarge(context),
                  fontWeight: FontWeight.bold,
                  color: AppTheme.getInfoColor(context),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // User Name
            Text(
              user.customerName,
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.headingMedium(context),
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Badge (Affiliate / Primary User)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: user.isAffiliate
                    ? AppTheme.getTealColor(context).withValues(alpha: 0.1)
                    : AppTheme.getDetailsGreyColor(
                        context,
                      ).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: user.isAffiliate
                      ? AppTheme.getTealColor(context)
                      : AppTheme.getSecondaryTextColor(context),
                  width: 1.5,
                ),
              ),
              child: Text(
                user.isAffiliate
                    ? AppLocalizations.of(context).translate('wallet.affiliate')
                    : AppLocalizations.of(
                        context,
                      ).translate('wallet.primaryUser'),
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  color: user.isAffiliate
                      ? AppTheme.getTealColor(context)
                      : AppTheme.getSecondaryTextColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Customer ID
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.getSecondaryBackgroundColor(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.getDetailsGreyColor(
                    context,
                  ).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    color: AppTheme.getSecondaryTextColor(context),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('wallet.customerId'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodySmall(
                              context,
                            ),
                            color: AppTheme.getSecondaryTextColor(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.customerId}',
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodyLarge(
                              context,
                            ),
                            color: AppTheme.getPrimaryTextColor(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Close Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.getTealColor(context),
                  foregroundColor: AppTheme.getInfoColor(context),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  AppLocalizations.of(context).translate('common.close'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.bodyLarge(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
