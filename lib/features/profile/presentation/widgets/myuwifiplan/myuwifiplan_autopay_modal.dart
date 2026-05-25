import 'package:flutter/material.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';

enum AutoPayAction { activated, deactivated, cancel }

class MyUwifiPlanAutoPayModal extends StatelessWidget {
  final bool activating;
  const MyUwifiPlanAutoPayModal({required this.activating, super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.getCardColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        activating
            ? AppLocalizations.of(context).translate('autoPay.activateTitle')
            : AppLocalizations.of(context).translate('autoPay.deactivateTitle'),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppTheme.getPrimaryTextColor(context),
        ),
      ),
      content: Text(
        activating
            ? AppLocalizations.of(context).translate('autoPay.activateMessage')
            : AppLocalizations.of(
                context,
              ).translate('autoPay.deactivateMessage'),
        style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(AutoPayAction.cancel),
          child: Text(
            AppLocalizations.of(context).translate('autoPay.cancel'),
            style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(
            activating ? AutoPayAction.activated : AutoPayAction.deactivated,
          ),
          child: Text(
            activating
                ? AppLocalizations.of(context).translate('autoPay.activate')
                : AppLocalizations.of(context).translate('autoPay.deactivate'),
            style: TextStyle(color: AppTheme.getPrimaryColor(context)),
          ),
        ),
      ],
    );
  }
}

class MyUwifiPlanAutoPayConfirmationModal extends StatelessWidget {
  final bool activated;
  const MyUwifiPlanAutoPayConfirmationModal({
    required this.activated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.getCardColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        activated
            ? AppLocalizations.of(
                context,
              ).translate('autoPay.activatedConfirmTitle')
            : AppLocalizations.of(
                context,
              ).translate('autoPay.deactivatedConfirmTitle'),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: AppTheme.getPrimaryTextColor(context),
        ),
      ),
      content: Text(
        activated
            ? AppLocalizations.of(
                context,
              ).translate('autoPay.activatedConfirmMessage')
            : AppLocalizations.of(
                context,
              ).translate('autoPay.deactivatedConfirmMessage'),
        style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            AppLocalizations.of(context).translate('autoPay.ok'),
            style: TextStyle(color: AppTheme.getPrimaryColor(context)),
          ),
        ),
      ],
    );
  }
}
