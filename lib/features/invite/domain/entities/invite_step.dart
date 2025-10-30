import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_localizations.dart';

/// Entidad que representa un paso del proceso de invitación
class InviteStep extends Equatable {
  final int stepNumber;
  final String title;
  final String description;
  final String iconPath;

  const InviteStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.iconPath,
  });

  @override
  List<Object?> get props => [stepNumber, title, description, iconPath];
}

/// Pasos predefinidos del proceso de invitación
class InviteSteps {
  static List<InviteStep> getSteps(BuildContext context) => [
        InviteStep(
          stepNumber: 1,
          title: AppLocalizations.of(context).translate('invite.steps.step1.title'),
          description: AppLocalizations.of(context).translate('invite.steps.step1.description'),
          iconPath: 'assets/icons/share.png',
        ),
        InviteStep(
          stepNumber: 2,
          title: AppLocalizations.of(context).translate('invite.steps.step2.title'),
          description: AppLocalizations.of(context).translate('invite.steps.step2.description'),
          iconPath: 'assets/icons/join.png',
        ),
        InviteStep(
          stepNumber: 3,
          title: AppLocalizations.of(context).translate('invite.steps.step3.title'),
          description: AppLocalizations.of(context).translate('invite.steps.step3.description'),
          iconPath: 'assets/icons/discount.png',
        ),
      ];
}
