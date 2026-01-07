import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import 'cart_provider.dart';

class ShoppingCartPage extends StatefulWidget {
  const ShoppingCartPage({super.key});

  @override
  State<ShoppingCartPage> createState() => _ShoppingCartPageState();
}

class _ShoppingCartPageState extends State<ShoppingCartPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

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

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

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
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        if (cart.isEmpty) {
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
                AppLocalizations.of(context).translate('shoppingCart.title'),
                style: TextStyle(
                  color: AppTheme.getPrimaryTextColor(context),
                  fontWeight: FontWeight.bold,
                  fontSize: responsiveFontSizesScreen.headingMedium(context),
                ),
              ),
              centerTitle: true,
            ),
            body: Center(
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('shoppingCart.emptyCart'),
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.headingSmall(context),
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
            ),
            bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
          );
        }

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
              AppLocalizations.of(context).translate('shoppingCart.title'),
              style: TextStyle(
                color: AppTheme.getPrimaryTextColor(context),
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSizesScreen.headingMedium(context),
              ),
            ),
            centerTitle: true,
            actions: [
              TextButton(
                onPressed: () => cart.clearCart(),
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('shoppingCart.clearAll'),
                  style: TextStyle(
                    color: AppTheme.getErrorColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          body: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Lista de productos en el carrito
                    ...cart.items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.getCardColor(context),
                      gradient: AppTheme.getCardGradient(
                        context,
                      ), // Gradiente para modo oscuro
                      borderRadius: BorderRadius.circular(30),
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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            item.image,
                            width: 60,
                            height: 60,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.error,
                                color: AppTheme.getRedColor(context),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Model: ${item.model ?? ''}',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '\$${item.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => cart.decrementQuantity(index),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => cart.incrementQuantity(index),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: AppTheme.getRedColor(context),
                          ),
                          onPressed: () => cart.removeItem(index),
                        ),
                      ],
                    ),
                  );
                }),
                // Resumen de orden
                Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.getCardColor(context),
                    gradient: AppTheme.getCardGradient(
                      context,
                    ), // Gradiente para modo oscuro
                    borderRadius: BorderRadius.circular(30),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('shoppingCart.orderSummary'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: responsiveFontSizesScreen.bodyLarge(
                            context,
                          ),
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('shoppingCart.subtotal'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          Text(
                            '\$${cart.subtotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('shoppingCart.shipping'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          Text(
                            '\$${cart.shipping.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('shoppingCart.tax'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          Text(
                            '\$${cart.tax.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('shoppingCart.total'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          Text(
                            '\$${cart.total.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: AppTheme.getPrimaryColor(context),
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Botón de checkout
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Aquí puedes implementar la lógica de checkout
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            ).translate('shoppingCart.checkoutComingSoon'),
                          ),
                          backgroundColor: AppTheme.getPrimaryColor(context),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.getBackgroundPrimaryColor(
                        context,
                      ),
                      elevation: 5,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      side: BorderSide(
                        color: AppTheme.getPrimaryColor(context),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).translate('shoppingCart.continueCheckout'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveFontSizesScreen.bodyLarge(context),
                        color: AppTheme.getPrimaryTextButtonColor(context),
                      ),
                    ),
                  ),
                ),
              ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
        );
      },
    );
  }
}
