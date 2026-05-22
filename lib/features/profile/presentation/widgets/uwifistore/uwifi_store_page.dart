import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import 'cart_provider.dart';

class UwifiStorePage extends StatefulWidget {
  const UwifiStorePage({super.key});

  @override
  State<UwifiStorePage> createState() => _UwifiStorePageState();
}

class _UwifiStorePageState extends State<UwifiStorePage>
    with SingleTickerProviderStateMixin {
  int selectedCategory = 0;
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(4, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
      return Tween<Offset>(
        begin: const Offset(0, 0.3), // Desde abajo
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(4, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    // Iniciar la animación
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getCategories(BuildContext context) {
    return [
      {
        'icon': Icons.shopping_bag,
        'label': AppLocalizations.of(
          context,
        ).translate('uwifiStore.categories.merchandise'),
      },
      {
        'icon': Icons.live_tv,
        'label': AppLocalizations.of(
          context,
        ).translate('uwifiStore.categories.iptv'),
      },
      {
        'icon': Icons.router,
        'label': AppLocalizations.of(
          context,
        ).translate('uwifiStore.categories.devices'),
      },
      {
        'icon': Icons.phone_android,
        'label': AppLocalizations.of(
          context,
        ).translate('uwifiStore.categories.phone'),
      },
      {
        'icon': Icons.card_giftcard,
        'label': AppLocalizations.of(
          context,
        ).translate('uwifiStore.categories.giftCards'),
      },
      {
        'icon': Icons.add_box_outlined,
        'label': AppLocalizations.of(
          context,
        ).translate('uwifiStore.categories.addons'),
      },
    ];
  }

  // Productos para la categoría Devices
  final List<Map<String, dynamic>> deviceProducts = [
    {
      'name': 'Signal Extender',
      'price': 99,
      'image': 'assets/images/profile/signal_extender.jpeg',
      'category': 1,
    },
    {
      'name': 'Wi-Fi Range Extender',
      'price': 39,
      'image': 'assets/images/profile/wifi_range_extender.jpg',
      'category': 1,
    },
  ];

  // Tarjetas de regalo para la categoría Gift Cards
  final List<Map<String, dynamic>> giftCards = [
    {
      'name': 'Visa Gift Card',
      'price': '25 - 200',
      'image': 'assets/images/profile/visa-gift-cardsm.png',
      'description': 'Use anywhere Visa is accepted',
    },
    {
      'name': 'Walmart Gift Card',
      'price': '10 - 500',
      'image': 'assets/images/profile/walmart.png',
      'description': 'Shop at Walmart stores or online',
    },
  ];

  // Merchandise products para la categoría Merchandise
  final List<Map<String, dynamic>> merchandiseProducts = [
    {
      'name': 'Black Hoodie',
      'price': 45,
      'image': 'assets/images/store/BlackHoodie.png',
      'category': 0,
      'description': 'Comfortable U-Wifi branded hoodie',
    },
    {
      'name': 'White Hoodie',
      'price': 45,
      'image': 'assets/images/store/WhiteHoodie.png',
      'category': 0,
      'description': 'Comfortable U-Wifi branded hoodie',
    },
    {
      'name': 'Black T-Shirt',
      'price': 25,
      'image': 'assets/images/store/BlackShirt.png',
      'category': 0,
      'description': 'Classic U-Wifi t-shirt',
    },
    {
      'name': 'White T-Shirt',
      'price': 25,
      'image': 'assets/images/store/WhiteShirt.png',
      'category': 0,
      'description': 'Classic U-Wifi t-shirt',
    },
    {
      'name': 'Black Tumbler',
      'price': 20,
      'image': 'assets/images/store/BlackTumbler.png',
      'category': 0,
      'description': 'Insulated tumbler for hot or cold drinks',
    },
    {
      'name': 'Green Tumbler',
      'price': 20,
      'image': 'assets/images/store/GreenTumbler.png',
      'category': 0,
      'description': 'Insulated tumbler for hot or cold drinks',
    },
    {
      'name': 'Purple Tumbler',
      'price': 20,
      'image': 'assets/images/store/PurpleTumbler.png',
      'category': 0,
      'description': 'Insulated tumbler for hot or cold drinks',
    },
    {
      'name': 'Green Mug',
      'price': 15,
      'image': 'assets/images/store/GreenMug.png',
      'category': 0,
      'description': 'Ceramic mug with U-Wifi logo',
    },
    {
      'name': 'Purple Mug',
      'price': 15,
      'image': 'assets/images/store/PurpleMug.png',
      'category': 0,
      'description': 'Ceramic mug with U-Wifi logo',
    },
    {
      'name': 'White Mug',
      'price': 15,
      'image': 'assets/images/store/WhiteMug.png',
      'category': 0,
      'description': 'Ceramic mug with U-Wifi logo',
    },
    {
      'name': 'Green Tote Bag',
      'price': 18,
      'image': 'assets/images/store/GreenToteBag.png',
      'category': 0,
      'description': 'Reusable tote bag',
    },
    {
      'name': 'White Tote Bag',
      'price': 18,
      'image': 'assets/images/store/WhiteToteBag.png',
      'category': 0,
      'description': 'Reusable tote bag',
    },
  ];

  // IPTV options para la categoría IPTV
  final List<Map<String, dynamic>> iptvOptions = [
    {
      'name': 'HDTV Antenna',
      'description': 'Local Channels - GE Extendable HDTV Antenna',
      'icon': Icons.settings_input_antenna,
      'image': null, // No tiene imagen, usa icono
      'url':
          'https://www.amazon.com/GE-Extendable-Adjustable-Compatible-33681/dp/B01IAN1C28',
      'type': 'amazon',
    },
    {
      'name': 'DirectTV',
      'description': 'Premium satellite TV service',
      'icon': Icons.satellite_alt,
      'image': 'assets/images/store/directv.png',
      'url': 'https://www.directv.com',
      'type': 'referral',
    },
    {
      'name': 'Hulu',
      'description': 'Stream TV shows and movies',
      'icon': Icons.live_tv,
      'image': 'assets/images/store/hulu.png',
      'url': 'https://www.hulu.com',
      'type': 'referral',
    },
  ];

  // Phone options para la categoría Phone
  final List<Map<String, dynamic>> phoneOptions = [
    {
      'name': 'T-Mobile',
      'description': 'Get the latest smartphones and plans',
      'icon': Icons.phone_android,
      'image': 'assets/images/store/T-Mobile.png',
      'url': 'https://www.t-mobile.com',
      'type': 'referral',
    },
  ];

  // Add-ons para la categoría Add-ons
  final List<Map<String, dynamic>> addOns = [
    {
      'name': 'Premium Support',
      'price': 5,
      'image': 'assets/images/profile/premium_support.png',
      'description': '24/7 priority technical support',
      'period': 'monthly',
    },
    {
      'name': 'Data Boost',
      'price': 10,
      'image': 'assets/images/profile/data_boost.png',
      'description': 'Extra 5GB of high-speed data',
      'period': 'one-time',
    },
    {
      'name': 'Family Plan',
      'price': 15,
      'image': 'assets/images/profile/family_plan.png',
      'description': 'Add up to 4 family members',
      'period': 'monthly',
    },
  ];

  // Free gift card para la sección de bonus
  final Map<String, dynamic> freeGiftCard = {
    'name': 'Free Gift Card',
    'price': '25',
    'description': 'Earned by Bonus Points',
  };

  void addToCart(Map<String, dynamic> product) {
    context.read<CartProvider>().addItem(product);
  }

  // Construye el contenido según la categoría seleccionada
  Widget _buildCategoryContent() {
    switch (selectedCategory) {
      case 0: // Merchandise
        return _buildMerchandiseContent();
      case 1: // IPTV
        return _buildIPTVContent();
      case 2: // Devices
        return _buildDevicesContent();
      case 3: // Phone
        return _buildPhoneContent();
      case 4: // Gift Cards
        return _buildGiftCardsContent();
      case 5: // Add-ons
        return _buildAddOnsContent();
      default:
        return const SizedBox.shrink();
    }
  }

  // Helper method to launch URLs
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).translate('uwifiStore.errorOpeningLink'),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
          ),
        );
      }
    }
  }

  // Contenido para Merchandise
  Widget _buildMerchandiseContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(
                context,
              ).translate('uwifiStore.availableProducts'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSizesScreen.headingSmall(context),
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                AppLocalizations.of(context).translate('uwifiStore.seeAll'),
                style: TextStyle(
                  color: AppTheme.getPrimaryColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: merchandiseProducts.length,
          itemBuilder: (context, index) {
            final product = merchandiseProducts[index];
            return Consumer<CartProvider>(
              builder: (context, cart, child) {
                final isInCart = cart.isInCart(product['name']);
                final quantity = cart.getItemQuantity(product['name']);

                return GestureDetector(
                  onTap: () {
                    Navigator.of(
                      context,
                    ).pushNamed('/productdetails', arguments: product);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.getCardColor(context),
                      gradient: AppTheme.getCardGradient(context),
                      borderRadius: BorderRadius.circular(20),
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
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              product['image'],
                              fit: BoxFit.contain,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppTheme.getCardColor(context),
                                  child: Icon(
                                    Icons.shopping_bag,
                                    size: 48,
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "\$${product['price']}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSizesScreen.bodyLarge(
                              context,
                            ),
                            color: AppTheme.getPrimaryColor(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => addToCart(product),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isInCart
                                  ? AppTheme.getSuccessColor(context)
                                  : AppTheme.getBackgroundPrimaryColor(context),
                              foregroundColor: isInCart
                                  ? AppTheme.getPrimaryTextColor(context)
                                  : AppTheme.getPrimaryTextButtonColor(context),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isInCart
                                      ? AppTheme.getSuccessColor(context)
                                      : AppTheme.getPrimaryColor(context),
                                  width: 2,
                                ),
                              ),
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                            ),
                            child: Text(
                              isInCart
                                  ? AppLocalizations.of(context)
                                      .translate('uwifiStore.inCart')
                                      .replaceAll(
                                        '{quantity}',
                                        quantity.toString(),
                                      )
                                  : AppLocalizations.of(
                                      context,
                                    ).translate('uwifiStore.add'),
                              style: TextStyle(
                                fontSize: responsiveFontSizesScreen.buttonSmall(
                                  context,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  // Contenido para IPTV
  Widget _buildIPTVContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).translate('uwifiStore.iptvOptions'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).translate('uwifiStore.iptvDescription'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.bodyMedium(context),
            color: AppTheme.getSecondaryTextColor(context),
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: iptvOptions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final option = iptvOptions[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.getCardColor(context),
                gradient: AppTheme.getCardGradient(context),
                borderRadius: BorderRadius.circular(20),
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
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: option['image'] != null
                          ? Colors.transparent
                          : AppTheme.getPrimaryColor(
                              context,
                            ).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: option['image'] != null
                          ? null
                          : Border.all(
                              color: AppTheme.getPrimaryColor(
                                context,
                              ).withValues(alpha: 0.2),
                            ),
                    ),
                    child: option['image'] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                option['image'],
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    option['icon'],
                                    color: AppTheme.getPrimaryColor(context),
                                    size: 30,
                                  );
                                },
                              ),
                            ),
                          )
                        : Icon(
                            option['icon'],
                            color: AppTheme.getPrimaryColor(context),
                            size: 30,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSizesScreen.bodyLarge(
                              context,
                            ),
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          option['description'],
                          style: TextStyle(
                            color: AppTheme.getSecondaryTextColor(context),
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _launchURL(option['url']),
                    icon: Icon(
                      Icons.open_in_new,
                      color: AppTheme.getPrimaryColor(context),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.getPrimaryColor(
                        context,
                      ).withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // Contenido para Phone
  Widget _buildPhoneContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).translate('uwifiStore.phoneOptions'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).translate('uwifiStore.phoneDescription'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.bodyMedium(context),
            color: AppTheme.getSecondaryTextColor(context),
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: phoneOptions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final option = phoneOptions[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.getCardColor(context),
                gradient: AppTheme.getCardGradient(context),
                borderRadius: BorderRadius.circular(20),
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
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: option['image'] != null
                          ? Colors.transparent
                          : AppTheme.getPrimaryColor(
                              context,
                            ).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: option['image'] != null
                          ? null
                          : Border.all(
                              color: AppTheme.getPrimaryColor(
                                context,
                              ).withValues(alpha: 0.2),
                            ),
                    ),
                    child: option['image'] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                option['image'],
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    option['icon'],
                                    color: AppTheme.getPrimaryColor(context),
                                    size: 30,
                                  );
                                },
                              ),
                            ),
                          )
                        : Icon(
                            option['icon'],
                            color: AppTheme.getPrimaryColor(context),
                            size: 30,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSizesScreen.bodyLarge(
                              context,
                            ),
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          option['description'],
                          style: TextStyle(
                            color: AppTheme.getSecondaryTextColor(context),
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _launchURL(option['url']),
                    icon: Icon(
                      Icons.open_in_new,
                      color: AppTheme.getPrimaryColor(context),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.getPrimaryColor(
                        context,
                      ).withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // Contenido para Gift Cards
  Widget _buildGiftCardsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título y botón Ver Todo
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Flexible(
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('uwifiStore.recommendedForYou'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: responsiveFontSizesScreen.headingSmall(context),
                  color: AppTheme.getPrimaryTextColor(context),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                AppLocalizations.of(context).translate('uwifiStore.seeAll'),
                style: TextStyle(
                  color: AppTheme.getPrimaryColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Gift Cards recomendadas
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: giftCards.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final giftCard = giftCards[index];
              // Aseguramos que tenga la propiedad category para consistencia
              if (!giftCard.containsKey('category')) {
                giftCard['category'] = 0; // Categoría 0 para Gift Cards
              }

              return Consumer<CartProvider>(
                builder: (context, cart, child) {
                  final isInCart = cart.isInCart(giftCard['name']);
                  final quantity = cart.getItemQuantity(giftCard['name']);

                  return Container(
                    width: 170,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              giftCard['image'],
                              fit: BoxFit.contain,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppTheme.getCardColor(context),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('uwifiStore.add'),
                                      style: TextStyle(
                                        color: AppTheme.getLightColor(context),
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          giftCard['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "\$${giftCard['price']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => addToCart(giftCard),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isInCart
                                  ? AppTheme.getSuccessColor(context)
                                  : AppTheme.getBackgroundPrimaryColor(context),
                              foregroundColor: isInCart
                                  ? AppTheme.getPrimaryTextColor(context)
                                  : AppTheme.getPrimaryTextButtonColor(context),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(
                                  color: isInCart
                                      ? AppTheme.getSuccessColor(context)
                                      : AppTheme.getPrimaryColor(context),
                                  width: 2,
                                ),
                              ),
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: Text(
                              isInCart
                                  ? AppLocalizations.of(context)
                                      .translate('uwifiStore.inCart')
                                      .replaceAll(
                                        '{quantity}',
                                        quantity.toString(),
                                      )
                                  : AppLocalizations.of(
                                      context,
                                    ).translate('uwifiStore.addToCart'),
                              style: TextStyle(
                                fontSize: responsiveFontSizesScreen.buttonSmall(
                                  context,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Free Gift Card section
        Text(
          AppLocalizations.of(context).translate('uwifiStore.earnBonus'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).translate('uwifiStore.redeemPoints'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.bodyMedium(context),
            color: AppTheme.getSecondaryTextColor(context),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          height: 120,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.getTealColor(context),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).translate('uwifiStore.freeGiftCard'),
                      style: TextStyle(
                        color: AppTheme.getInfoColor(context),
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "\$${freeGiftCard['price']}",
                      style: TextStyle(
                        color: AppTheme.getInfoColor(context),
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.card_giftcard,
                color: AppTheme.getInfoColor(context),
                size: 48,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Contenido para Devices
  Widget _buildDevicesContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(
                context,
              ).translate('uwifiStore.availableProducts'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSizesScreen.headingSmall(context),
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                AppLocalizations.of(context).translate('uwifiStore.seeAll'),
                style: TextStyle(
                  color: AppTheme.getPrimaryColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: deviceProducts.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final product = deviceProducts[index];
              return Consumer<CartProvider>(
                builder: (context, cart, child) {
                  final isInCart = cart.isInCart(product['name']);
                  final quantity = cart.getItemQuantity(product['name']);

                  return GestureDetector(
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pushNamed('/productdetails', arguments: product);
                    },
                    child: Container(
                      width: 190,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                product['image'],
                                fit: BoxFit.contain,
                                width: double.infinity,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            product['name'],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "\$${product['price']}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                              color: AppTheme.getPrimaryColor(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => addToCart(product),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isInCart
                                    ? AppTheme.getSuccessColor(context)
                                    : AppTheme.getBackgroundPrimaryColor(
                                        context,
                                      ),
                                foregroundColor: isInCart
                                    ? AppTheme.getPrimaryTextColor(context)
                                    : AppTheme.getPrimaryTextButtonColor(
                                        context,
                                      ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: BorderSide(
                                    color: isInCart
                                        ? AppTheme.getSuccessColor(context)
                                        : AppTheme.getPrimaryColor(context),
                                    width: 2,
                                  ),
                                ),
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                              ),
                              child: Text(
                                isInCart
                                    ? AppLocalizations.of(context)
                                        .translate('uwifiStore.inCart')
                                        .replaceAll(
                                          '{quantity}',
                                          quantity.toString(),
                                        )
                                    : AppLocalizations.of(
                                        context,
                                      ).translate('uwifiStore.addToCart'),
                                style: TextStyle(
                                  fontSize: responsiveFontSizesScreen
                                      .buttonSmall(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Contenido para Add-ons
  Widget _buildAddOnsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(
            context,
          ).translate('uwifiStore.availableProducts'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: addOns.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final addon = addOns[index];
            return Consumer<CartProvider>(
              builder: (context, cart, child) {
                final isInCart = cart.isInCart(addon['name']);
                final quantity = cart.getItemQuantity(addon['name']);

                return Container(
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
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppTheme.getPrimaryColor(
                            context,
                          ).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.getPrimaryColor(
                              context,
                            ).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            index == 0
                                ? Icons.support_agent
                                : index == 1
                                    ? Icons.data_usage
                                    : Icons.family_restroom,
                            color: AppTheme.getPrimaryColor(context),
                            size: 30,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              addon['name'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: responsiveFontSizesScreen.bodyLarge(
                                  context,
                                ),
                                color: AppTheme.getPrimaryTextColor(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              addon['description'],
                              style: TextStyle(
                                color: AppTheme.getSecondaryTextColor(context),
                                fontSize: responsiveFontSizesScreen.bodyMedium(
                                  context,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  "\$${addon['price']}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: responsiveFontSizesScreen
                                        .bodyLarge(context),
                                    color: AppTheme.getPrimaryColor(context),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "/${addon['period']}",
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                    fontSize: responsiveFontSizesScreen
                                        .bodySmall(context),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 100,
                        child: ElevatedButton(
                          onPressed: () => addToCart(addon),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isInCart
                                ? AppTheme.getSuccessColor(context)
                                : AppTheme.getBackgroundPrimaryColor(context),
                            foregroundColor: isInCart
                                ? AppTheme.getPrimaryTextColor(context)
                                : AppTheme.getPrimaryTextButtonColor(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: isInCart
                                    ? AppTheme.getSuccessColor(context)
                                    : AppTheme.getPrimaryColor(context),
                                width: 2,
                              ),
                            ),
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                          ),
                          child: Text(
                            isInCart
                                ? AppLocalizations.of(context)
                                    .translate('uwifiStore.added')
                                    .replaceAll(
                                      '{quantity}',
                                      quantity.toString(),
                                    )
                                : AppLocalizations.of(
                                    context,
                                  ).translate('uwifiStore.add'),
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.buttonSmall(
                                context,
                              ),
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void goToCart() {
    final cartProvider = context.read<CartProvider>();
    if (cartProvider.isEmpty) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          title: Text(
            AppLocalizations.of(context).translate('uwifiStore.cartEmpty'),
            style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
          ),
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('uwifiStore.cartEmptyMessage'),
            style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                AppLocalizations.of(context).translate('uwifiStore.ok'),
                style: TextStyle(color: AppTheme.getPrimaryColor(context)),
              ),
            ),
          ],
        ),
      );
    } else {
      Navigator.of(context).pushNamed('/shoppingcart');
    }
  }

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
          AppLocalizations.of(context).translate('uwifiStore.title'),
          style: TextStyle(
            color: AppTheme.getPrimaryTextColor(context),
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingMedium(context),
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
                      size: responsiveFontSizesScreen.iconBadge(context),
                    ),
                    onPressed: goToCart,
                  ),
                  if (cart.totalQuantity > 0)
                    Positioned(
                      right: 8,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.getErrorColor(context),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            cart.totalQuantity > 99
                                ? '99+'
                                : cart.totalQuantity.toString(),
                            style: TextStyle(
                              color: AppTheme.getLightColor(context),
                              fontSize: responsiveFontSizesScreen.badgeNumber(
                                context,
                              ),
                              fontWeight: FontWeight.bold,
                            ),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar - Animated
              FadeTransition(
                opacity: _fadeAnimations[0],
                child: SlideTransition(
                  position: _slideAnimations[0],
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.getCardColor(context),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.getBorderColor(context),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(
                                context,
                              ).translate('uwifiStore.searchHint'),
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                color: AppTheme.getSecondaryTextColor(context),
                                fontSize: responsiveFontSizesScreen.bodyMedium(
                                  context,
                                ),
                              ),
                            ),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextColor(context),
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Promo banner - Animated
              FadeTransition(
                opacity: _fadeAnimations[1],
                child: SlideTransition(
                  position: _slideAnimations[1],
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.getPrimaryColor(context),
                          AppTheme.getSecondaryColor(context),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.getBoxShadowColor(context),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('uwifiStore.boostSignal'),
                          style: TextStyle(
                            color: AppTheme.getLightColor(context),
                            fontWeight: FontWeight.bold,
                            fontSize: responsiveFontSizesScreen.headingSmall(
                              context,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('uwifiStore.boostSignalDescription'),
                          style: TextStyle(
                            color: AppTheme.getLightColor(context),
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.getBackgroundPrimaryColor(
                              context,
                            ),
                            elevation: 5,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(
                              color: AppTheme.getPrimaryColor(context),
                              width: 2,
                            ),
                          ),
                          icon: Icon(
                            Icons.arrow_right_alt,
                            color: AppTheme.getPrimaryTextButtonColor(context),
                          ),
                          label: Text(
                            AppLocalizations.of(
                              context,
                            ).translate('uwifiStore.exploreProducts'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextButtonColor(
                                context,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Categories - Animated
              FadeTransition(
                opacity: _fadeAnimations[2],
                child: SlideTransition(
                  position: _slideAnimations[2],
                  child: SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _getCategories(context).length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final cat = _getCategories(context)[index];
                        final bool selected = index == selectedCategory;
                        return GestureDetector(
                          onTap: () {
                            setState(() => selectedCategory = index);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.getPrimaryColor(context)
                                  : AppTheme.getCardColor(context),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: selected
                                    ? AppTheme.getPrimaryColor(context)
                                    : AppTheme.getBorderColor(context),
                                width: 1.5,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.getPrimaryColor(
                                          context,
                                        ).withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cat['icon'],
                                  color: selected
                                      ? AppTheme.getInfoColor(context)
                                      : AppTheme.getSecondaryTextColor(context),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cat['label'],
                                  style: TextStyle(
                                    color: selected
                                        ? AppTheme.getInfoColor(context)
                                        : AppTheme.getSecondaryTextColor(
                                            context,
                                          ),
                                    fontSize: responsiveFontSizesScreen
                                        .bodyMedium(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Contenido según la categoría seleccionada - Animated
              FadeTransition(
                opacity: _fadeAnimations[3],
                child: SlideTransition(
                  position: _slideAnimations[3],
                  child: _buildCategoryContent(),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}
