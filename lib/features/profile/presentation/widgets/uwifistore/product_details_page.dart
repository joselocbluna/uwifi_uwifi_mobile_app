import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import 'cart_provider.dart';

class ProductDetailsPage extends StatefulWidget {
  final Map<String, dynamic>? product;
  const ProductDetailsPage({super.key, this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();
    final prod =
        widget.product ??
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};

    String imagePath = prod['image']?.toString() ?? '';
    String name =
        prod['name']?.toString() ??
        AppLocalizations.of(context).translate('uwifiStore.productName');
    String model = prod['model']?.toString() ?? 'TP-Link AC750';
    double price = prod['price'] is num ? prod['price'].toDouble() : 0.0;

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
          name,
          style: TextStyle(
            color: AppTheme.getPrimaryTextColor(context),
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSize.titleLarge(context),
          ),
        ),
        centerTitle: true,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.shopping_cart_outlined,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/shoppingcart'),
                  ),
                  if (cart.totalQuantity > 0)
                    Positioned(
                      right: 12,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppTheme.getErrorColor(context),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          cart.totalQuantity.toString(),
                          style: TextStyle(
                            color: AppTheme.getLightColor(context),
                            fontSize: responsiveFontSize.labelSmall(context),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen principal
            Container(
              width: double.infinity,
              height: 280,
              color: AppTheme.getCardColor(context),
              child: imagePath.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 60,
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('uwifiStore.imageNotFound'),
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                    fontSize: responsiveFontSize.bodyMedium(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 80,
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSize.headingMedium(context),
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.favorite_border,
                          color: AppTheme.getErrorColor(context),
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    model,
                    style: TextStyle(
                      color: AppTheme.getSecondaryTextColor(context),
                      fontSize: responsiveFontSize.bodyMedium(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '\$${price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: responsiveFontSize.headingMedium(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('uwifiStore.highlights'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: responsiveFontSize.titleMedium(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('uwifiStore.highlightsText'),
                    style: TextStyle(
                      color: AppTheme.getPrimaryTextColor(context),
                      fontSize: responsiveFontSize.bodyMedium(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('uwifiStore.description'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: responsiveFontSize.titleMedium(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('uwifiStore.descriptionText'),
                    style: TextStyle(
                      color: AppTheme.getPrimaryTextColor(context),
                      fontSize: responsiveFontSize.bodyMedium(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Selector de cantidad y botón agregar al carrito
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: AppTheme.getCardColor(context),
              child: Consumer<CartProvider>(
                builder: (context, cart, child) {
                  final isInCart = cart.isInCart(name);
                  final cartQuantity = cart.getItemQuantity(name);

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: responsiveFontSize.headingSmall(context),
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.getBackgroundColor(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppTheme.getDetailsGreyColor(context),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                if (quantity > 1) {
                                  setState(() => quantity--);
                                }
                              },
                            ),
                            Text(
                              '$quantity',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: responsiveFontSize.bodyLarge(context),
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                setState(() => quantity++);
                              },
                            ),
                          ],
                        ),
                      ),
                      if (isInCart)
                        Flexible(
                          child: GestureDetector(
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed('/shoppingcart'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.getSuccessColor(
                                  context,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppTheme.getSuccessColor(context),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.shopping_cart,
                                    color: AppTheme.getSuccessColor(context),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${AppLocalizations.of(context).translate('uwifiStore.inCart')} ($cartQuantity)',
                                      style: TextStyle(
                                        color: AppTheme.getSuccessColor(
                                          context,
                                        ),
                                        fontWeight: FontWeight.bold,
                                        fontSize: responsiveFontSize.bodyLarge(
                                          context,
                                        ),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ElevatedButton(
                          onPressed: () {
                            // Agregar la cantidad seleccionada al carrito
                            for (int i = 0; i < quantity; i++) {
                              cart.addItem(prod);
                            }

                            // Mostrar feedback al usuario
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: AppTheme.getLightColor(context),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translateWithParams(
                                          'uwifiStore.addedToCart',
                                          [
                                            quantity.toString(),
                                            quantity == 1
                                                ? AppLocalizations.of(
                                                    context,
                                                  ).translate('uwifiStore.item')
                                                : AppLocalizations.of(
                                                    context,
                                                  ).translate(
                                                    'uwifiStore.items',
                                                  ),
                                          ],
                                        ),
                                        style: TextStyle(
                                          fontSize: responsiveFontSize
                                              .bodyLarge(context),
                                          color: AppTheme.getLightColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: AppTheme.getSuccessColor(
                                  context,
                                ),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.getBackgroundColor(
                              context,
                            ),
                            foregroundColor: AppTheme.getSuccessColor(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: AppTheme.getSuccessColor(context),
                                width: 1.5,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.shopping_cart_checkout),
                              const SizedBox(width: 4),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('uwifiStore.addToCart'),
                                style: TextStyle(
                                  fontSize: responsiveFontSize.bodyLarge(
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}
