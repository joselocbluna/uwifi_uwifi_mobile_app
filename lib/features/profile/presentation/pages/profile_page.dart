import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../customer/presentation/bloc/customer_details_bloc.dart';
import '../widgets/settings/settings_modal.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  // Variables para almacenar la información de la aplicación
  String appName = '';
  String appVersion = '';
  String appBuild = '';

  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadAppInfo();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(5, (index) {
      final start = initialDelay + (index * 0.12);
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

    _fadeAnimations = List.generate(5, (index) {
      final start = initialDelay + (index * 0.12);
      final end = start + 0.33;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    // Iniciar la animación inmediatamente
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Función para cargar la información de la aplicación
  Future<void> _loadAppInfo() async {
    try {
      final PackageInfo info = await PackageInfo.fromPlatform();
      setState(() {
        appName = info.appName;
        appVersion = info.version;
        appBuild = '41';
      });
    } catch (e) {
      // En caso de error, usar valores predeterminados
      setState(() {
        appName = 'U-wifi';
        appVersion = '1.0.0';
        appBuild = '42';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        // Obtener el email del usuario autenticado
        final String email = authState is AuthAuthenticated
            ? authState.user.email
            : 'frank.befera@u-wifi.com';

        // Si el usuario está autenticado, disparar el evento para obtener los detalles del cliente
        if (authState is AuthAuthenticated &&
            authState.user.customerId != null) {
          // Verificar si ya tenemos los detalles del cliente
          final customerState = context.watch<CustomerDetailsBloc>().state;
          if (customerState is! CustomerDetailsLoaded &&
              customerState is! CustomerDetailsLoading) {
            AppLogger.navInfo(
              'Solicitando detalles del cliente desde ProfilePage',
            );
            context.read<CustomerDetailsBloc>().add(
              FetchCustomerDetails(authState.user.customerId!),
            );
          }
        }

        // Usar BlocBuilder anidado para obtener los detalles del cliente
        return BlocBuilder<CustomerDetailsBloc, CustomerDetailsState>(
          builder: (context, customerState) {
            // Determinar el nombre a mostrar
            String name;
            if (customerState is CustomerDetailsLoaded) {
              name = customerState.customerDetails.fullName;
              AppLogger.navInfo('Usando nombre del cliente: $name');
            } else if (authState is AuthAuthenticated) {
              name = authState.user.name ?? 'User';
              AppLogger.navInfo('Usando nombre del usuario autenticado: $name');
            } else {
              name = 'User';
              AppLogger.navInfo('Usando nombre predeterminado: $name');
            }

            // Calcular las iniciales
            final String initials = name.isNotEmpty
                ? name
                      .trim()
                      .split(' ')
                      .map((e) => e.isNotEmpty ? e[0] : '')
                      .take(2)
                      .join()
                      .toUpperCase()
                : 'U';
            return Scaffold(
              backgroundColor: AppTheme.getBackgroundColor(context),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header - Animated
                              FadeTransition(
                                opacity: _fadeAnimations[0],
                                child: SlideTransition(
                                  position: _slideAnimations[0],
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                    ),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: AppTheme.getCardColor(context),
                                        gradient: AppTheme.getCardGradient(
                                          context,
                                        ), // Gradiente para modo oscuro
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: AppTheme.getBorderColor(
                                            context,
                                          ),
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.getCardColor(
                                              context,
                                            ).withAlpha(13),
                                            blurRadius: 5,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 32,
                                            backgroundColor:
                                                AppTheme.getTertiaryBackgroundColor(
                                                  context,
                                                ),
                                            child: Text(
                                              initials,
                                              style: TextStyle(
                                                fontSize:
                                                    responsiveFontSizesScreen
                                                        .headingMedium(context),
                                                fontWeight: FontWeight.bold,
                                                color:
                                                    AppTheme.getPrimaryTextColor(
                                                      context,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  style: TextStyle(
                                                    fontSize:
                                                        responsiveFontSizesScreen
                                                            .headingSmall(
                                                              context,
                                                            ),
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        AppTheme.getPrimaryTextColor(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  email,
                                                  style: TextStyle(
                                                    fontSize:
                                                        responsiveFontSizesScreen
                                                            .bodyMedium(
                                                              context,
                                                            ),
                                                    color:
                                                        AppTheme.getSecondaryTextColor(
                                                          context,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                              // Account section - Animated
                              FadeTransition(
                                opacity: _fadeAnimations[1],
                                child: SlideTransition(
                                  position: _slideAnimations[1],
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translate('profile.account'),
                                        style: TextStyle(
                                          fontSize: responsiveFontSizesScreen
                                              .bodyLarge(context),
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.getPrimaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      _ProfileOption(
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        label: AppLocalizations.of(
                                          context,
                                        ).translate('profile.wallet'),
                                        onTap: () {
                                          Navigator.of(
                                            context,
                                          ).pushNamed(AppRouter.wallet);
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      _ProfileOption(
                                        icon: Icons.storefront_outlined,
                                        label: AppLocalizations.of(
                                          context,
                                        ).translate('profile.store'),
                                        onTap: () {
                                          Navigator.of(
                                            context,
                                          ).pushNamed(AppRouter.uwifiStore);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              // App Settings section - Animated
                              FadeTransition(
                                opacity: _fadeAnimations[2],
                                child: SlideTransition(
                                  position: _slideAnimations[2],
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        ).translate('profile.appSettings'),
                                        style: TextStyle(
                                          fontSize: responsiveFontSizesScreen
                                              .bodyLarge(context),
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.getPrimaryTextColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      _ProfileOption(
                                        icon: Icons.wifi_tethering,
                                        label: AppLocalizations.of(
                                          context,
                                        ).translate('profile.myPlan'),
                                        onTap: () {
                                          Navigator.of(
                                            context,
                                          ).pushNamed(AppRouter.myUwifiPlan);
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      _ProfileOption(
                                        icon: Icons.settings,
                                        label: AppLocalizations.of(
                                          context,
                                        ).translate('profile.settings'),
                                        onTap: () {
                                          showModalBottomSheet(
                                            context: context,
                                            isScrollControlled: true,
                                            backgroundColor: Colors.transparent,
                                            builder: (context) =>
                                                const SettingsModal(),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 36),
                              // Footer with copyright - Animated
                              FadeTransition(
                                opacity: _fadeAnimations[3],
                                child: SlideTransition(
                                  position: _slideAnimations[3],
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Text(
                                          AppLocalizations.of(context)
                                              .translate('profile.copyright')
                                              .replaceAll('{appName}', appName)
                                              .replaceAll(
                                                '{version}',
                                                appVersion,
                                              ),
                                          style: TextStyle(
                                            color: AppTheme.getDetailsGreyColor(
                                              context,
                                            ),
                                            fontSize: responsiveFontSizesScreen
                                                .bodySmall(context),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppLocalizations.of(context)
                                              .translate('profile.testVersion')
                                              .replaceAll(
                                                '{version}',
                                                appVersion,
                                              )
                                              .replaceAll('{build}', appBuild),
                                          style: TextStyle(
                                            color: AppTheme.getDetailsGreyColor(
                                              context,
                                            ),
                                            fontSize: responsiveFontSizesScreen
                                                .bodySmall(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Logout button - Animated
                              FadeTransition(
                                opacity: _fadeAnimations[4],
                                child: SlideTransition(
                                  position: _slideAnimations[4],
                                  child: Center(
                                    child: SizedBox(
                                      width: 180,
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              AppTheme.getErrorColor(context),
                                          side: BorderSide(
                                            color: AppTheme.getErrorColor(
                                              context,
                                            ),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                        ),
                                        onPressed: () {
                                          _showLogoutDialog(context);
                                        },
                                        child: Text(
                                          AppLocalizations.of(
                                            context,
                                          ).translate('profile.logoutButton'),
                                          style: TextStyle(
                                            fontSize: responsiveFontSizesScreen
                                                .bodyLarge(context),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Agregamos espacio adicional para evitar que el botón de Logout quede tapado por la barra de navegación
                              const SizedBox(height: 100),
                            ],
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
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text(
          AppLocalizations.of(context).translate('profile.logoutTitle'),
          style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
        ),
        content: Text(
          AppLocalizations.of(context).translate('profile.logoutMessage'),
          style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.getSecondaryTextColor(context),
            ),
            child: Text(
              AppLocalizations.of(context).translate('profile.cancel'),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.getErrorColor(context),
              foregroundColor: AppTheme.getLightColor(context),
            ),
            child: Text(
              AppLocalizations.of(context).translate('profile.logoutButton'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ProfileOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.getCardColor(context),
          gradient: AppTheme.getCardGradient(
            context,
          ), // Gradiente para modo oscuro
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.getBorderColor(context), width: 2),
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
            Icon(
              icon,
              color: AppTheme.getSecondaryTextColor(context),
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: responsiveFontSizesScreen.bodyLarge(context),
                  color: AppTheme.getPrimaryTextColor(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppTheme.getDetailsGreyColor(context),
            ),
          ],
        ),
      ),
    );
  }
}
