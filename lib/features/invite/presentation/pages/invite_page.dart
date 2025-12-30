import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../customer/presentation/bloc/customer_details_bloc.dart';
import '../bloc/invite_bloc.dart';
import '../bloc/invite_event.dart';
import '../bloc/invite_state.dart';
import '../widgets/how_it_works_widget.dart';
import '../widgets/invite_header_widget.dart';
import '../widgets/referral_disclaimer_widget.dart';
import '../widgets/referral_link_widget.dart';

/// Main invitations page
class InvitePage extends StatefulWidget {
  const InvitePage({super.key});

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();

    // First load customer details to ensure we have the sharedLinkId
    _loadCustomerDetails();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(3, (index) {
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

    _fadeAnimations = List.generate(3, (index) {
      final start = initialDelay + (index * 0.13);
      final end = start + 0.33;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadCustomerDetails() {
    final authState = context.read<AuthBloc>().state;

    if (authState is AuthAuthenticated && authState.user.customerId != null) {
      final customerIdInt = authState.user.customerId!;

      if (customerIdInt > 0) {
        AppLogger.navInfo(
          'InvitePage: Loading customer details ID: $customerIdInt',
        );
        // Load customer details
        context.read<CustomerDetailsBloc>().add(
          FetchCustomerDetails(customerIdInt),
        );
      } else {
        AppLogger.navError('InvitePage: Could not get a valid customerId');
        // If there is no valid customerId, load referral data directly
        context.read<InviteBloc>().add(const LoadUserReferralEvent());
      }
    } else {
      AppLogger.navError(
        'InvitePage: User not authenticated or without customerId',
      );
      // If there is no authenticated user, load referral data directly
      context.read<InviteBloc>().add(const LoadUserReferralEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
      body: SafeArea(
        // Primero escuchamos los cambios en CustomerDetailsBloc
        child: BlocListener<CustomerDetailsBloc, CustomerDetailsState>(
          listener: (context, customerState) {
            if (customerState is CustomerDetailsLoaded) {
              final customerDetails = customerState.customerDetails;
              AppLogger.navInfo(
                'InvitePage: CustomerDetails loaded with sharedLinkId: ${customerDetails.sharedLinkId}',
              );
              // Once we have customer details, load referral data
              // explicitly passing CustomerDetails to the event
              context.read<InviteBloc>().add(
                LoadUserReferralEvent(customerDetails: customerDetails),
              );
            } else if (customerState is CustomerDetailsError) {
              AppLogger.navError(
                'InvitePage: Error loading CustomerDetails: ${customerState.message}',
              );
              // If there's an error, load referral data without CustomerDetails
              context.read<InviteBloc>().add(const LoadUserReferralEvent());
            }
          },
          // Luego mostramos la UI basada en InviteBloc
          child: BlocConsumer<InviteBloc, InviteState>(
            listener: (context, state) {
              if (state is InviteLoaded) {
                // Iniciar animación cuando los datos se carguen
                _animationController.forward();
              } else if (state is InviteShared) {
                _showSuccessSnackBar(
                  AppLocalizations.of(context).translate('invite.linkShared'),
                );
              } else if (state is InviteLinkCopied) {
                _showSuccessSnackBar(
                  AppLocalizations.of(context).translate('invite.linkCopied'),
                );
              } else if (state is InviteError) {
                _showErrorSnackBar(state.message);
              }
            },
            builder: (context, state) {
              if (state is InviteLoading) {
                return Center(
                  child: LoadingView(
                    message: AppLocalizations.of(
                      context,
                    ).translate('loading.title'),
                  ),
                );
              } else if (state is InviteLoaded) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with gradient - más compacto - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[0],
                        child: SlideTransition(
                          position: _slideAnimations[0],
                          child: const InviteHeaderWidget(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Referral link widget - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[1],
                        child: SlideTransition(
                          position: _slideAnimations[1],
                          child: ReferralLinkWidget(
                            referralLink: state.referral.referralLink,
                            referralCode: state.referral.referralCode,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // "How it works" section - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[2],
                        child: SlideTransition(
                          position: _slideAnimations[2],
                          child: const HowItWorksWidget(),
                        ),
                      ),

                      // Disclaimer section - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[2],
                        child: SlideTransition(
                          position: _slideAnimations[2],
                          child: const ReferralDisclaimerWidget(),
                        ),
                      ),
                      const SizedBox(height: 150),
                    ],
                  ),
                );
              } else if (state is InviteError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppTheme.getErrorColor(context),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).translate('invite.errorLoading'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          // Try to get current customer details
                          final customerState = context
                              .read<CustomerDetailsBloc>()
                              .state;
                          if (customerState is CustomerDetailsLoaded) {
                            // If we have details, pass them to the event
                            context.read<InviteBloc>().add(
                              LoadUserReferralEvent(
                                customerDetails: customerState.customerDetails,
                              ),
                            );
                          } else {
                            // If we don't have details, load without them
                            context.read<InviteBloc>().add(
                              const LoadUserReferralEvent(),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.getPrimaryColor(context),
                          foregroundColor: AppTheme.getBackgroundColor(context),
                        ),
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).translate('invite.retryButton'),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Estado inicial
              return const Center(child: LoadingView());
            },
          ),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.getLightColor(context)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: AppTheme.getLightColor(context)),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.getSuccessColor(context),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: AppTheme.getLightColor(context)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: AppTheme.getLightColor(context)),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.getErrorColor(context),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
