import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../../injection_container.dart' as di;
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart' as app_auth;
import '../../../../support/presentation/bloc/tickets_list_bloc.dart';
import '../../../../support/presentation/pages/tickets_list_page.dart';
import 'account_security_faq_page.dart';
import 'affiliates_referrals_faq_page.dart';
import 'app_usage_faq_page.dart';
import 'chatbot_page.dart';
import 'connection_devices_faq_page.dart';
import 'payments_plans_faq_page.dart';
import 'points_discounts_faq_page.dart';
import 'videos_rewards_faq_page.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;
  late Animation<Offset> _slideAnim;
  late List<Animation<double>> _contactFadeAnimations;
  late List<Animation<Offset>> _contactSlideAnimations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _opacityAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Animaciones escalonadas para Contact Us (título + 4 opciones = 5 items)
    _contactFadeAnimations = List.generate(5, (index) {
      final start = 0.3 + (index * 0.1);
      final end = start + 0.3;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _contactSlideAnimations = List.generate(5, (index) {
      final start = 0.3 + (index * 0.1);
      final end = start + 0.3;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('helpCenter.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingMedium(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getBackgroundColor(context),
        elevation: 0,
      ),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Text(
                  AppLocalizations.of(context).translate('helpCenter.faqInfo'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.bodyLarge(context),
                    fontWeight: FontWeight.w500,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return AnimatedOpacity(
                    opacity: _opacityAnim.value,
                    duration: const Duration(milliseconds: 300),
                    child: AnimatedSlide(
                      offset: _slideAnim.value,
                      duration: const Duration(milliseconds: 300),
                      child: child,
                    ),
                  );
                },
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,
                    mainAxisExtent:
                        responsiveFontSizesScreen.bodyMedium(context) * 6,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    final categories = [
                      {
                        'icon': Icons.lock_outline,
                        'label': AppLocalizations.of(
                          context,
                        ).translate('helpCenter.categories.accountSecurity'),
                        'page': const AccountSecurityFaqPage(),
                      },
                      {
                        'icon': Icons.signal_cellular_alt,
                        'label': AppLocalizations.of(
                          context,
                        ).translate('helpCenter.categories.connectionDevices'),
                        'page': const ConnectionDevicesFaqPage(),
                      },
                      {
                        'icon': Icons.ondemand_video,
                        'label': AppLocalizations.of(
                          context,
                        ).translate('helpCenter.categories.videosRewards'),
                        'page': const VideosRewardsFaqPage(),
                      },
                      {
                        'icon': Icons.emoji_events,
                        'label': AppLocalizations.of(
                          context,
                        ).translate('helpCenter.categories.pointsDiscounts'),
                        'page': const PointsDiscountsFaqPage(),
                      },
                      {
                        'icon': Icons.handshake,
                        'label': AppLocalizations.of(context).translate(
                          'helpCenter.categories.affiliatesReferrals',
                        ),
                        'page': const AffiliatesReferralsFaqPage(),
                      },
                      {
                        'icon': Icons.settings,
                        'label': AppLocalizations.of(
                          context,
                        ).translate('helpCenter.categories.appUsage'),
                        'page': const AppUsageFaqPage(),
                      },
                      {
                        'icon': Icons.credit_card,
                        'label': AppLocalizations.of(
                          context,
                        ).translate('helpCenter.categories.paymentsPlans'),
                        'page': const PaymentsPlansFaqPage(),
                      },
                    ];

                    final category = categories[index];
                    return _HelpCategoryButton(
                      icon: category['icon'] as IconData,
                      label: category['label'] as String,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => category['page'] as Widget,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),
              // Título "Contact Us" con animación
              FadeTransition(
                opacity: _contactFadeAnimations[0],
                child: SlideTransition(
                  position: _contactSlideAnimations[0],
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('helpCenter.contactUs'),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: responsiveFontSizesScreen.headingSmall(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              BlocBuilder<AuthBloc, app_auth.AuthState>(
                builder: (context, authState) {
                  // Verificar si el usuario es afiliado
                  final bool isAffiliate =
                      authState is app_auth.AuthAuthenticated &&
                      authState.user.isAffiliate;

                  return Column(
                    children: [
                      // Call Us - Animación 1 (SIEMPRE VISIBLE)
                      FadeTransition(
                        opacity: _contactFadeAnimations[1],
                        child: SlideTransition(
                          position: _contactSlideAnimations[1],
                          child: _ContactOption(
                            icon: Icons.phone,
                            label: AppLocalizations.of(
                              context,
                            ).translate('helpCenter.contact.callUs'),
                            onTap: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: AppTheme.getCardColor(
                                    context,
                                  ),
                                  title: Text(
                                    AppLocalizations.of(context).translate(
                                      'helpCenter.contact.callDialog.title',
                                    ),
                                    style: TextStyle(
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodyLarge(context),
                                    ),
                                  ),
                                  content: Text(
                                    AppLocalizations.of(context).translate(
                                      'helpCenter.contact.callDialog.message',
                                    ),
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodyMedium(context),
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: Text(
                                        AppLocalizations.of(context).translate(
                                          'helpCenter.contact.callDialog.cancel',
                                        ),
                                        style: TextStyle(
                                          color: AppTheme.getSecondaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: Text(
                                        AppLocalizations.of(context).translate(
                                          'helpCenter.contact.callDialog.call',
                                        ),
                                        style: TextStyle(
                                          color: AppTheme.getPrimaryColor(
                                            context,
                                          ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                final uri = Uri(
                                  scheme: 'tel',
                                  path: '+1234567890',
                                );
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                              }
                            },
                          ),
                        ),
                      ),
                      // Tickets - Animación 2 (OCULTO PARA AFILIADOS)
                      if (!isAffiliate) ...[
                        const SizedBox(height: 10),
                        FadeTransition(
                          opacity: _contactFadeAnimations[2],
                          child: SlideTransition(
                            position: _contactSlideAnimations[2],
                            child: _ContactOption(
                              icon: Icons.confirmation_number_outlined,
                              label: AppLocalizations.of(
                                context,
                              ).translate('helpCenter.contact.tickets.title'),
                              onTap: () {
                                // Verificamos si podemos obtener el AuthBloc del contexto actual
                                try {
                                  final authBloc = BlocProvider.of<AuthBloc>(
                                    context,
                                  );
                                  AppLogger.navInfo(
                                    'HelpCenterPage: Navegando a TicketsListPage con AuthBloc: ${authBloc.state.runtimeType}',
                                  );

                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => MultiBlocProvider(
                                        providers: [
                                          BlocProvider.value(value: authBloc),
                                          BlocProvider(
                                            create: (_) =>
                                                di.getIt<TicketsListBloc>(),
                                          ),
                                        ],
                                        child: const TicketsListPage(),
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  AppLogger.navError(
                                    'Error al navegar a TicketsListPage: $e',
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Error al acceder a los tickets',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Email Us - Animación 3 (OCULTO PARA AFILIADOS)
                        FadeTransition(
                          opacity: _contactFadeAnimations[3],
                          child: SlideTransition(
                            position: _contactSlideAnimations[3],
                            child: _ContactOption(
                              icon: Icons.email_outlined,
                              label: AppLocalizations.of(
                                context,
                              ).translate('helpCenter.contact.emailUs'),
                              onTap: () async {
                                final uri = Uri(
                                  scheme: 'mailto',
                                  path: 'support@uwifi.com',
                                  query: 'subject=Support Request',
                                );
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Chatbot - Animación 4 (OCULTO PARA AFILIADOS)
                        FadeTransition(
                          opacity: _contactFadeAnimations[4],
                          child: SlideTransition(
                            position: _contactSlideAnimations[4],
                            child: _ContactOption(
                              icon: Icons.chat_bubble_outline,
                              label: AppLocalizations.of(
                                context,
                              ).translate('helpCenter.contact.chatbot.title'),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ChatbotPageWrapper(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }
}

class _HelpCategoryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _HelpCategoryButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.getCardColor(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                size: 28,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: responsiveFontSizesScreen.bodySmall(context),
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _ContactOption({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.getCardColor(context),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.getBoxShadowColor(
                    context,
                  ).withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(
              icon,
              color: AppTheme.getPrimaryTextColor(context),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            label,
            style: TextStyle(
              fontSize: responsiveFontSizesScreen.bodyLarge(context),
              color: AppTheme.getPrimaryTextColor(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
