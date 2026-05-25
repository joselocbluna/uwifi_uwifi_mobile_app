import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../../../../core/utils/app_logger.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../domain/entities/credit_card.dart';
import '../../../presentation/bloc/payment_bloc.dart';
import '../../../presentation/bloc/payment_event.dart';

class ChangeCardSheet extends StatefulWidget {
  final List<CreditCard> creditCards;
  final CreditCard? defaultCard;

  const ChangeCardSheet({
    required this.creditCards,
    super.key,
    this.defaultCard,
  });

  @override
  State<ChangeCardSheet> createState() => _ChangeCardSheetState();
}

class _ChangeCardSheetState extends State<ChangeCardSheet> {
  CreditCard? selectedCard;

  @override
  void initState() {
    super.initState();
    // Inicializar la tarjeta seleccionada con la predeterminada o la primera
    if (widget.defaultCard != null) {
      selectedCard = widget.defaultCard;
    } else if (widget.creditCards.isNotEmpty) {
      // Buscar la tarjeta predeterminada
      try {
        selectedCard = widget.creditCards.firstWhere((card) => card.isDefault);
      } catch (e) {
        // Si no hay tarjeta predeterminada, usar la primera
        selectedCard = widget.creditCards.first;
      }
    }
    AppLogger.info('Tarjetas disponibles: ${widget.creditCards.length}');
    if (selectedCard != null) {
      AppLogger.info('Tarjeta seleccionada: ${selectedCard!.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.getBorderColor(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            AppLocalizations.of(
              context,
            ).translate('planCheckout.paymentOptions'),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: responsiveFontSizesScreen.headingSmall(context),
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          const SizedBox(height: 18),
          if (widget.creditCards.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.getSecondaryBackgroundColor(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('planCheckout.noPaymentMethods'),
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                    fontSize: responsiveFontSizesScreen.bodyMedium(context),
                  ),
                ),
              ),
            )
          else
            ...widget.creditCards.map((card) {
              final isSelected = selectedCard?.id == card.id;
              final last4Digits = card.token.substring(card.token.length - 4);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.getCardColor(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.getSuccessColor(context)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ListTile(
                  leading: SizedBox(child: _getCardIcon(card.token)),
                  title: Text(
                    AppLocalizations.of(context)
                        .translate('checkoutSummary.cardEnding')
                        .replaceAll('{last4}', last4Digits),
                    style: TextStyle(
                      color: AppTheme.getPrimaryTextColor(context),
                      fontSize: responsiveFontSizesScreen.bodyMedium(context),
                    ),
                  ),
                  subtitle: Text(
                    AppLocalizations.of(context)
                        .translate('planCheckout.cardExpires')
                        .replaceAll('{month}', card.expirationMonth)
                        .replaceAll('{year}', card.expirationYear),
                    style: TextStyle(
                      color: AppTheme.getSecondaryTextColor(context),
                      fontSize: responsiveFontSizesScreen.bodySmall(context),
                    ),
                  ),
                  trailing: Radio<CreditCard>(
                    value: card,
                    // ignore: deprecated_member_use
                    groupValue: selectedCard,
                    // ignore: deprecated_member_use
                    onChanged: (value) => setState(() => selectedCard = value),
                  ),
                  onTap: () => setState(() => selectedCard = card),
                ),
              );
            }),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed('/addcard');
            },
            icon: Icon(
              Icons.add,
              color: AppTheme.getPrimaryTextButtonColor(context),
            ),
            label: Text(
              AppLocalizations.of(context).translate('planCheckout.addCard'),
              style: TextStyle(
                color: AppTheme.getPrimaryTextButtonColor(context),
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.getBackgroundPrimaryColor(context),
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              side: BorderSide(
                color: AppTheme.getPrimaryColor(context),
                width: 2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                if (selectedCard != null && !selectedCard!.isDefault) {
                  // Obtener el customerId del usuario autenticado
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated &&
                      authState.user.customerId != null) {
                    final customerId = authState.user.customerId.toString();

                    // Establecer la tarjeta seleccionada como predeterminada
                    context.read<PaymentBloc>().add(
                      SetDefaultCardEvent(
                        customerId: customerId,
                        cardId: selectedCard!.id.toString(),
                      ),
                    );

                    AppLogger.info(
                      'Setting card ${selectedCard!.id} as default',
                    );

                    // Esperar un momento para que se procese el cambio
                    await Future.delayed(const Duration(milliseconds: 300));

                    // Recargar las tarjetas para actualizar la UI
                    if (!context.mounted) return;
                    context.read<PaymentBloc>().add(
                      GetCreditCardsEvent(customerId),
                    );
                  }
                }

                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.getBackgroundPrimaryColor(context),
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                side: BorderSide(
                  color: AppTheme.getPrimaryColor(context),
                  width: 2,
                ),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('planCheckout.continueToCheckout'),
                style: TextStyle(
                  color: AppTheme.getPrimaryTextButtonColor(context),
                  fontSize: responsiveFontSizesScreen.buttonMedium(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          const SizedBox(height: 48),
        ],
      ),
    );
  }

  // Método para obtener el icono de la tarjeta según el token
  Widget _getCardIcon(String token) {
    // Determinar el tipo de tarjeta basado en el token

    return Icon(
      Icons.credit_card,
      color: AppTheme.getPrimaryColor(context),
      size: 32,
    );
  }
}
