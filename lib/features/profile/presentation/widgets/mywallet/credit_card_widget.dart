import 'package:flutter/material.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../../../../core/utils/app_localizations.dart';
import '../../../domain/entities/credit_card.dart';

class CreditCardWidget extends StatelessWidget {
  final CreditCard card;
  final Function(CreditCard)? onSetDefault;
  final Function(CreditCard)? onDelete;
  final bool isFrontCard;

  const CreditCardWidget({
    required this.card,
    this.onSetDefault,
    this.onDelete,
    this.isFrontCard = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        // Add white border only to the front card
        image: DecorationImage(
          image: const AssetImage('assets/images/profile/CreditCardUI.png'),
          fit: BoxFit.cover,
          opacity: isFrontCard ? 1.0 : 0.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black.withValues(alpha: 0.0),
              Colors.black.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                card.isDefault
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).translate('wallet.default'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: responsiveFontSize.bodyMedium(context),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.end,
                        children: [
                          // Botón Set Default
                          if (onSetDefault != null)
                            ElevatedButton(
                              onPressed: () => onSetDefault!(card),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                minimumSize: const Size(60, 30),
                              ),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('wallet.setDefault'),
                                style: TextStyle(
                                  fontSize: responsiveFontSize.bodyMedium(
                                    context,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          // Botón Delete
                          if (onDelete != null)
                            ElevatedButton(
                              onPressed: () => onDelete!(card),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                minimumSize: const Size(50, 30),
                              ),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('wallet.delete'),
                                style: TextStyle(
                                  fontSize: responsiveFontSize.bodyMedium(
                                    context,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                        ],
                      ),
              ],
            ),
            const Spacer(),
            Text(
              card.cardHolder,
              style: TextStyle(
                color: Colors.white,
                fontSize: responsiveFontSize.bodyLarge(context),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '•••• •••• •••• ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: responsiveFontSize.bodyLarge(context),
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  card.last4Digits,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: responsiveFontSize.bodyLarge(context),
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).translate('wallet.validThru'),
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: responsiveFontSize.bodySmall(context),
                      ),
                    ),
                    Text(
                      '${card.expirationMonth}/${card.expirationYear}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsiveFontSize.bodySmall(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
