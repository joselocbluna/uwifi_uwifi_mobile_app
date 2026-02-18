import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:uwifiapp/features/home/presentation/bloc/connection_bloc.dart';
import 'package:uwifiapp/features/home/presentation/bloc/connection_event.dart';
import 'package:uwifiapp/features/home/presentation/bloc/connection_state.dart'
    as connection_state;

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import 'speedtest/speed_test_page.dart';

class WifiSettingsPage extends StatefulWidget {
  const WifiSettingsPage({super.key});

  @override
  State<WifiSettingsPage> createState() => _WifiSettingsPageState();
}

class _WifiSettingsPageState extends State<WifiSettingsPage>
    with SingleTickerProviderStateMixin {
  // Controllers for text fields in dialogs
  final TextEditingController _newSsidController = TextEditingController();
  final TextEditingController _confirmSsidController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Variables to control password visibility
  final bool _showNewPassword = false;
  final bool _showConfirmPassword = false;
  bool _showWifi24GPassword = false;
  bool _showWifi5GPassword = false;

  // Variable para trackear si estamos en proceso de reboot
  bool _isRebooting = false;

  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void dispose() {
    _newSsidController.dispose();
    _confirmSsidController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadConnectionInfo();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente principal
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

  void _loadConnectionInfo() {
    // Get customer ID from authentication state
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated && authState.user.customerId != null) {
      // GetConnectionInfoEvent expects a non-null int
      final customerId = authState.user.customerId!;
      context.read<ConnectionBloc>().add(GetConnectionInfoEvent(customerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).translate('wifiSettings.title'),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 0,
      ),
      body: BlocListener<ConnectionBloc, connection_state.ConnectionState>(
        listener: (context, state) {
          // Solo cerrar el overlay si estamos en proceso de reboot y el proceso terminó
          if (_isRebooting &&
              (state is connection_state.ConnectionLoaded ||
                  state is connection_state.ConnectionError)) {
            // Cerrar el overlay de loading
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }

            // Resetear el flag
            setState(() {
              _isRebooting = false;
            });

            // Navegar de vuelta al HomeContent después de un pequeño delay
            Future.delayed(const Duration(milliseconds: 500), () {
              if (context.mounted) {
                // Navegar de vuelta al HomeContent (pop hasta la página principal)
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            });
          }
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Router image - Animated
              FadeTransition(
                opacity: _fadeAnimations[0],
                child: SlideTransition(
                  position: _slideAnimations[0],
                  child: Center(
                    child: Image.asset(
                      'assets/router.png',
                      height: 200,
                      width: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Show WiFi cards with dynamic data
              BlocBuilder<ConnectionBloc, connection_state.ConnectionState>(
                builder: (context, state) {
                  String wifi24GName = AppLocalizations.of(
                    context,
                  ).translate('wifiSettings.loading');
                  String wifi5GName = AppLocalizations.of(
                    context,
                  ).translate('wifiSettings.loading');
                  String wifi24GPassword = AppLocalizations.of(
                    context,
                  ).translate('wifiSettings.loading');
                  String wifi5GPassword = AppLocalizations.of(
                    context,
                  ).translate('wifiSettings.loading');

                  if (state is connection_state.ConnectionLoaded) {
                    wifi24GName = state.gatewayInfo.wifi24GName;
                    wifi5GName = state.gatewayInfo.wifi5GName;
                    wifi24GPassword =
                        state.gatewayInfo.wifi24GPassword ?? '••••••••';
                    wifi5GPassword =
                        state.gatewayInfo.wifi5GPassword ?? '••••••••';
                  } else if (state is connection_state.ConnectionLoading &&
                      state.previousInfo != null) {
                    wifi24GName = state.previousInfo!.wifi24GName;
                    wifi5GName = state.previousInfo!.wifi5GName;
                    wifi24GPassword =
                        state.previousInfo!.wifi24GPassword ?? '••••••••';
                    wifi5GPassword =
                        state.previousInfo!.wifi5GPassword ?? '••••••••';
                  } else if (state is connection_state.ConnectionError) {
                    wifi24GName = AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.errorLoadingNetwork');
                    wifi5GName = AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.errorLoadingNetwork');
                    wifi24GPassword = AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.errorLoadingPassword');
                    wifi5GPassword = AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.errorLoadingPassword');
                  }

                  return Column(
                    children: [
                      // 2.4 GHz - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[1],
                        child: SlideTransition(
                          position: _slideAnimations[1],
                          child: _wifiCard(
                            context,
                            title: '2.4 GHz',
                            networkName: wifi24GName,
                            password: wifi24GPassword,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // 5 GHz - Animated
                      FadeTransition(
                        opacity: _fadeAnimations[2],
                        child: SlideTransition(
                          position: _slideAnimations[2],
                          child: _wifiCard(
                            context,
                            title: '5 GHz',
                            networkName: wifi5GName,
                            password: wifi5GPassword,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              // Buttons - Animated
              FadeTransition(
                opacity: _fadeAnimations[3],
                child: SlideTransition(
                  position: _slideAnimations[3],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const SpeedTestPage(),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.speed,
                              color: AppTheme.getPrimaryTextButtonColor(
                                context,
                              ),
                            ),
                            label: Text(
                              AppLocalizations.of(
                                context,
                              ).translate('wifiSettings.speedTest'),
                              style: TextStyle(
                                color: AppTheme.getPrimaryTextButtonColor(
                                  context,
                                ),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppTheme.getBackgroundPrimaryColor(context),
                              elevation: 5,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              side: BorderSide(
                                color: AppTheme.getPrimaryColor(context),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              BlocBuilder<
                                ConnectionBloc,
                                connection_state.ConnectionState
                              >(
                                builder: (context, state) {
                                  final isRebooting =
                                      state
                                          is connection_state.ConnectionLoading &&
                                      state.previousInfo != null;

                                  return OutlinedButton.icon(
                                    onPressed: isRebooting
                                        ? null
                                        : () => _showRebootConfirmationDialog(
                                            context,
                                          ),
                                    icon: isRebooting
                                        ? SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color:
                                                  AppTheme.getSecondaryTextButtonColor(
                                                    context,
                                                  ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.restart_alt,
                                            color:
                                                AppTheme.getSecondaryTextButtonColor(
                                                  context,
                                                ),
                                          ),
                                    label: Text(
                                      isRebooting
                                          ? AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'wifiSettings.rebootingGateway',
                                            )
                                          : AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'wifiSettings.rebootGateway',
                                            ),
                                      style: TextStyle(
                                        color:
                                            AppTheme.getSecondaryTextButtonColor(
                                              context,
                                            ),
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppTheme.getBackgroundSecondaryColor(
                                            context,
                                            white: true,
                                          ),
                                      elevation: 5,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      side: BorderSide(
                                        color: AppTheme.getSecondaryColor(
                                          context,
                                        ),
                                        width: 2,
                                      ),
                                    ),
                                  );
                                },
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Botón Restart Gateway
              FadeTransition(
                opacity: _fadeAnimations[3],
                child: SlideTransition(
                  position: _slideAnimations[3],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child:
                        BlocBuilder<
                          ConnectionBloc,
                          connection_state.ConnectionState
                        >(
                          builder: (context, state) {
                            final isRestarting =
                                state is connection_state.ConnectionLoading &&
                                state.previousInfo != null;

                            return SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: isRestarting
                                    ? null
                                    : () => _showRestartConfirmationDialog(
                                        context,
                                      ),
                                icon: isRestarting
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color:
                                              AppTheme.getSecondaryTextButtonColor(
                                                context,
                                              ),
                                        ),
                                      )
                                    : Icon(
                                        Icons.refresh,
                                        color:
                                            AppTheme.getSecondaryTextButtonColor(
                                              context,
                                            ),
                                      ),
                                label: Text(
                                  isRestarting
                                      ? AppLocalizations.of(context).translate(
                                          'wifiSettings.restartingGateway',
                                        )
                                      : AppLocalizations.of(context).translate(
                                          'wifiSettings.restartGateway',
                                        ),
                                  style: TextStyle(
                                    color: AppTheme.getSecondaryTextButtonColor(
                                      context,
                                    ),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppTheme.getBackgroundSecondaryColor(
                                        context,
                                        white: true,
                                      ),
                                  elevation: 5,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  side: BorderSide(
                                    color: AppTheme.getSecondaryColor(context),
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  // Método para copiar al portapapeles
  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(
            context,
          ).translate('wifiSettings.copiedToClipboard'),
        ),
      ),
    );
  }

  // Diálogo para editar el nombre de la red
  void _showEditNetworkNameDialog(
    BuildContext context,
    String title,
    String currentName,
  ) {
    _newSsidController.text = currentName;
    _confirmSsidController.text = '';

    // Obtener el número de serie del gateway antes de abrir el diálogo
    String serialNumber = '';
    final state = context.read<ConnectionBloc>().state;
    if (state is connection_state.ConnectionLoaded) {
      // Aquí asumimos que el número de serie está disponible en el estado
      // Si no está disponible, habría que obtenerlo de otra manera
      serialNumber = state.gatewayInfo.serialNumber ?? '';
    } else if (state is connection_state.ConnectionLoading &&
        state.previousInfo != null) {
      serialNumber = state.previousInfo!.serialNumber ?? '';
    }

    if (serialNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('wifiSettings.serialNumberError'),
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text(
          AppLocalizations.of(context)
              .translate('wifiSettings.editNetworkName')
              .replaceAll('{network}', title),
          style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newSsidController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(
                  context,
                ).translate('wifiSettings.newSsid'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmSsidController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(
                  context,
                ).translate('wifiSettings.confirmSsid'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              AppLocalizations.of(context).translate('wifiSettings.cancel'),
              style: TextStyle(color: AppTheme.getPrimaryColor(context)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (_newSsidController.text == _confirmSsidController.text) {
                final newName = _newSsidController.text;
                final isNetwork24G = title == '2.4 GHz';

                // Enviar el evento para actualizar el nombre de la red
                context.read<ConnectionBloc>().add(
                  UpdateWifiNetworkNameEvent(
                    serialNumber: serialNumber,
                    newName: newName,
                    isNetwork24G: isNetwork24G,
                  ),
                );

                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)
                          .translate('wifiSettings.updatingNetworkName')
                          .replaceAll('{network}', title),
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(
                        context,
                      ).translate('wifiSettings.ssidNotMatch'),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.getSuccessColor(context),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              AppLocalizations.of(
                context,
              ).translate('wifiSettings.saveChanges'),
            ),
          ),
        ],
      ),
    );
  }

  // Diálogo para editar la contraseña
  void _showRebootConfirmationDialog(BuildContext context) {
    // Obtener el ConnectionBloc
    final connectionBloc = context.read<ConnectionBloc>();

    // Obtener el número de serie del gateway
    String serialNumber = '';
    final state = connectionBloc.state;

    if (state is connection_state.ConnectionLoaded) {
      serialNumber = state.gatewayInfo.serialNumber ?? '';
    } else if (state is connection_state.ConnectionLoading &&
        state.previousInfo != null) {
      serialNumber = state.previousInfo!.serialNumber ?? '';
    }

    if (serialNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('wifiSettings.serialNumberError'),
          ),
        ),
      );
      return;
    }

    // Mostrar el diálogo de confirmación
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text(
          AppLocalizations.of(context).translate('wifiSettings.rebootTitle'),
          style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(
                context,
              ).translate('wifiSettings.rebootConfirm'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(
                context,
              ).translate('wifiSettings.rebootMessage'),
              style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                  .translate('wifiSettings.serialNumber')
                  .replaceAll('{serial}', serialNumber),
              style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              AppLocalizations.of(context).translate('wifiSettings.cancel'),
              style: TextStyle(color: AppTheme.getPrimaryColor(context)),
            ),
          ),

          OutlinedButton(
            onPressed: () {
              // Cerrar el diálogo de confirmación
              Navigator.of(dialogContext).pop();

              // Marcar que estamos en proceso de reboot
              setState(() {
                _isRebooting = true;
              });

              // Mostrar overlay de loading inmediatamente
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (loadingContext) => PopScope(
                  canPop: false,
                  child: Dialog(
                    backgroundColor: AppTheme.getCardColor(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: AppTheme.getPrimaryColor(context),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('wifiSettings.rebootInProgress'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('wifiSettings.rebootProcessing'),
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

              // Send event to reboot the gateway
              connectionBloc.add(
                RebootGatewayEvent(serialNumber: serialNumber),
              );

              // Mostrar SnackBar también
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.rebootingGateway'),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppTheme.getSecondaryColor(context)),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
            ),
            child: Text(
              AppLocalizations.of(context).translate('wifiSettings.reboot'),
              style: TextStyle(
                color: AppTheme.getSecondaryColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRestartConfirmationDialog(BuildContext context) {
    // Obtener el ConnectionBloc
    final connectionBloc = context.read<ConnectionBloc>();

    // Obtener el número de serie del gateway
    String serialNumber = '';
    final state = connectionBloc.state;

    if (state is connection_state.ConnectionLoaded) {
      serialNumber = state.gatewayInfo.serialNumber ?? '';
    } else if (state is connection_state.ConnectionLoading &&
        state.previousInfo != null) {
      serialNumber = state.previousInfo!.serialNumber ?? '';
    }

    if (serialNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('wifiSettings.serialNumberError'),
          ),
        ),
      );
      return;
    }

    // Mostrar el diálogo de confirmación
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.getCardColor(context),
        title: Text(
          AppLocalizations.of(context).translate('wifiSettings.restartTitle'),
          style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(
                context,
              ).translate('wifiSettings.restartConfirm'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(
                context,
              ).translate('wifiSettings.restartMessage'),
              style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                  .translate('wifiSettings.serialNumber')
                  .replaceAll('{serial}', serialNumber),
              style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              AppLocalizations.of(context).translate('wifiSettings.cancel'),
              style: TextStyle(color: AppTheme.getPrimaryColor(context)),
            ),
          ),

          OutlinedButton(
            onPressed: () {
              // Cerrar el diálogo de confirmación
              Navigator.of(dialogContext).pop();

              // Marcar que estamos en proceso de restart
              setState(() {
                _isRebooting = true;
              });

              // Mostrar overlay de loading inmediatamente
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (loadingContext) => PopScope(
                  canPop: false,
                  child: Dialog(
                    backgroundColor: AppTheme.getCardColor(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: AppTheme.getPrimaryColor(context),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('wifiSettings.restartInProgress'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('wifiSettings.restartProcessing'),
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

              // Send event to restart the gateway
              connectionBloc.add(
                RestartGatewayEvent(serialNumber: serialNumber),
              );

              // Mostrar SnackBar también
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.restartingGateway'),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppTheme.getSecondaryColor(context)),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
            ),
            child: Text(
              AppLocalizations.of(context).translate('wifiSettings.restart'),
              style: TextStyle(
                color: AppTheme.getSecondaryColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditPasswordDialog(
    BuildContext context,
    String title,
    String currentPassword,
  ) {
    // Si la contraseña actual es '••••••••', la dejamos en blanco
    _newPasswordController.text = currentPassword != '••••••••'
        ? currentPassword
        : '';
    _confirmPasswordController.text = '';

    // Obtener el nombre de la red actual y el número de serie antes de abrir el diálogo
    String networkName = title == '2.4 GHz' ? 'Loading...' : 'Loading...';
    String serialNumber = '';

    // Capturar el ConnectionBloc antes de abrir el diálogo
    final connectionBloc = context.read<ConnectionBloc>();

    // Obtener el estado actual del bloc fuera del builder del diálogo
    final state = connectionBloc.state;
    if (state is connection_state.ConnectionLoaded) {
      networkName = title == '2.4 GHz'
          ? state.gatewayInfo.wifi24GName
          : state.gatewayInfo.wifi5GName;
      serialNumber = state.gatewayInfo.serialNumber ?? '';
    } else if (state is connection_state.ConnectionLoading &&
        state.previousInfo != null) {
      networkName = title == '2.4 GHz'
          ? state.previousInfo!.wifi24GName
          : state.previousInfo!.wifi5GName;
      serialNumber = state.previousInfo!.serialNumber ?? '';
    }

    if (serialNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('wifiSettings.serialNumberError'),
          ),
        ),
      );
      return;
    }

    // Variables locales para el estado del diálogo
    bool dialogShowNewPassword = _showNewPassword;
    bool dialogShowConfirmPassword = _showConfirmPassword;

    // Mostrar el diálogo de edición con StatefulBuilder para manejar su propio estado
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppTheme.getCardColor(context),
            title: Text(
              AppLocalizations.of(context)
                  .translate('wifiSettings.resetPassword')
                  .replaceAll('{network}', title),
              style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('wifiSettings.networkName'),
                  style: TextStyle(
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                ),
                Text(
                  networkName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _newPasswordController,
                  obscureText: !dialogShowNewPassword,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.newPassword'),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        dialogShowNewPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          dialogShowNewPassword = !dialogShowNewPassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: !dialogShowConfirmPassword,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(
                      context,
                    ).translate('wifiSettings.confirmPassword'),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        dialogShowConfirmPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setDialogState(() {
                          dialogShowConfirmPassword =
                              !dialogShowConfirmPassword;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  AppLocalizations.of(context).translate('wifiSettings.cancel'),
                  style: TextStyle(color: AppTheme.getPrimaryColor(context)),
                ),
              ),

              OutlinedButton(
                onPressed: () {
                  if (_newPasswordController.text ==
                      _confirmPasswordController.text) {
                    final newPassword = _newPasswordController.text;
                    final isNetwork24G = title == '2.4 GHz';

                    // Usar el connectionBloc capturado anteriormente en lugar de intentar accederlo desde el contexto del diálogo
                    connectionBloc.add(
                      UpdateWifiPasswordEvent(
                        serialNumber: serialNumber,
                        newPassword: newPassword,
                        isNetwork24G: isNetwork24G,
                      ),
                    );

                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)
                              .translate('wifiSettings.updatingPassword')
                              .replaceAll('{network}', title),
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(
                            context,
                          ).translate('wifiSettings.passwordNotMatch'),
                        ),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.getPrimaryColor(context)),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('wifiSettings.saveChanges'),
                  style: TextStyle(
                    color: AppTheme.getPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _wifiCard(
    BuildContext context, {
    required String title,
    required String networkName,
    required String password,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        gradient: AppTheme.getCardGradient(
          context,
        ), // Gradiente para modo oscuro
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppTheme.getBorderColor(context), width: 2),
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
          Row(
            children: [
              Icon(Icons.wifi, color: AppTheme.getPrimaryTextColor(context)),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.getPrimaryTextColor(context),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.info_outline,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppTheme.getCardColor(context),
                      title: Text(
                        AppLocalizations.of(context).translate(
                          title == '2.4 GHz'
                              ? 'wifiSettings.network24G'
                              : 'wifiSettings.network5G',
                        ),
                        style: TextStyle(
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      content: Text(
                        AppLocalizations.of(context).translate(
                          title == '2.4 GHz'
                              ? 'wifiSettings.network24GInfo'
                              : 'wifiSettings.network5GInfo',
                        ),
                        style: TextStyle(
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).translate('wifiSettings.ok'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).translate('wifiSettings.networkName'),
            style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  networkName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  _copyToClipboard(context, networkName);
                },
                icon: const Icon(Icons.copy, size: 18),
              ),
              IconButton(
                onPressed: () {
                  _showEditNetworkNameDialog(context, title, networkName);
                },
                icon: const Icon(Icons.edit, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).translate('wifiSettings.password'),
            style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  (title == '2.4 GHz' && !_showWifi24GPassword) ||
                          (title == '5 GHz' && !_showWifi5GPassword)
                      ? '••••••••'
                      : (password.isEmpty || password == '••••••••')
                      ? AppLocalizations.of(
                          context,
                        ).translate('wifiSettings.noPasswordSet')
                      : password,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    if (title == '2.4 GHz') {
                      _showWifi24GPassword = !_showWifi24GPassword;
                    } else {
                      _showWifi5GPassword = !_showWifi5GPassword;
                    }
                  });
                },
                icon: Icon(
                  title == '2.4 GHz'
                      ? (_showWifi24GPassword
                            ? Icons.visibility
                            : Icons.visibility_off)
                      : (_showWifi5GPassword
                            ? Icons.visibility
                            : Icons.visibility_off),
                  size: 18,
                ),
              ),
              IconButton(
                onPressed: () {
                  _copyToClipboard(context, password);
                },
                icon: const Icon(Icons.copy, size: 18),
              ),
              IconButton(
                onPressed: () {
                  _showEditPasswordDialog(context, title, password);
                },
                icon: const Icon(Icons.edit, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
