import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../customer/domain/entities/customer_referral_log.dart';
import '../../../../customer/domain/entities/customer_referral_summary.dart';

/// Widget para mostrar el dashboard de referrals
class ReferralDashboardWidget extends StatelessWidget {
  final CustomerReferralSummary summary;

  const ReferralDashboardWidget({required this.summary, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getSecondaryBackgroundColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(context).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          // Título
          Text(
            AppLocalizations.of(
              context,
            ).translate('planDetails.referralDashboard'),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          const SizedBox(height: 16),

          // Estadísticas en grid
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: AppLocalizations.of(
                    context,
                  ).translate('planDetails.referralsSent'),
                  value: summary.totalReferralsSent.toString(),
                  icon: Icons.send,
                  color: AppTheme.getBlueColor(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: AppLocalizations.of(
                    context,
                  ).translate('planDetails.referralsPending'),
                  value: summary.referralsPending.toString(),
                  icon: Icons.hourglass_empty,
                  color: AppTheme.getWarningColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: AppLocalizations.of(
                    context,
                  ).translate('planDetails.referralsCredited'),
                  value: summary.referralsCredited.toString(),
                  icon: Icons.check_circle,
                  color: AppTheme.getSuccessColor(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: AppLocalizations.of(
                    context,
                  ).translate('planDetails.referralsCredits'),
                  value: '\$${summary.totalCreditPending.toStringAsFixed(2)}',
                  icon: Icons.attach_money,
                  color: AppTheme.getSuccessColor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Card de estadística individual
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.getSecondaryTextColor(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Widget para mostrar el log de referrals
class ReferralLogWidget extends StatelessWidget {
  final List<CustomerReferralLog> logs;

  const ReferralLogWidget({required this.logs, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).translate('planDetails.referralLog'),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        const SizedBox(height: 12),
        ...logs.map((log) => ReferralLogItemWidget(log: log)),
      ],
    );
  }
}

/// Widget para un item individual del log de referrals
class ReferralLogItemWidget extends StatelessWidget {
  final CustomerReferralLog log;

  const ReferralLogItemWidget({required this.log, super.key});

  @override
  Widget build(BuildContext context) {
    // Determinar el color y el icono según el estado
    final Color statusColor;
    final IconData statusIcon;
    final String statusText;

    if (log.isCredited) {
      statusColor = AppTheme.getSuccessColor(context);
      statusIcon = Icons.check_circle;
      statusText = AppLocalizations.of(
        context,
      ).translate('planDetails.statusCredited');
    } else if (log.isPending) {
      statusColor = AppTheme.getWarningColor(context);
      statusIcon = Icons.hourglass_empty;
      statusText = AppLocalizations.of(
        context,
      ).translate('planDetails.statusPending');
    } else {
      statusColor = AppTheme.getSecondaryTextColor(context);
      statusIcon = Icons.cancel;
      statusText = AppLocalizations.of(
        context,
      ).translate('planDetails.statusInactive');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.getSecondaryBackgroundColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(context).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nombre y estado
          Row(
            children: [
              CircleAvatar(
                backgroundColor: statusColor.withValues(alpha: 0.2),
                radius: 20,
                child: Text(
                  log.referralFirstName.isNotEmpty
                      ? log.referralFirstName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.referralFullName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.getPrimaryTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      log.referralEmail,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Información de crédito
          if (log.creditAmount > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  size: 16,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                const SizedBox(width: 4),
                Text(
                  AppLocalizations.of(context)
                      .translate('planDetails.creditAmount')
                      .replaceAll('{amount}', log.creditAmount.toString()),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                ),
                if (log.creditPending > 0) ...[
                  const SizedBox(width: 12),
                  Text(
                    AppLocalizations.of(context)
                        .translate('planDetails.creditPending')
                        .replaceAll('{amount}', log.creditPending.toString()),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.getWarningColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ],

          // Fecha
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 14,
                color: AppTheme.getSecondaryTextColor(context),
              ),
              const SizedBox(width: 4),
              Text(
                DateFormat('MMM dd, yyyy').format(log.referralDate),
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
