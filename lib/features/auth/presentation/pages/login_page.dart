import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/ad_manager.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../../../core/providers/biometric_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/services/biometric_auth_service.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/forgot_password_sheet.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isPasswordVisible = false;
  late final BiometricAuthService _biometricAuthService;
  // Variables para el manejo de anuncios
  BannerAd? _bannerAd;
  bool isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('LoginPage initialized');
    _biometricAuthService = di.getIt<BiometricAuthService>();
    _loadBannerAd();

    // Configurar listeners para los campos de texto
    _emailController.addListener(_scrollToBottomOnFocus);
    _passwordController.addListener(_scrollToBottomOnFocus);

    // ❌ DESHABILITADO: Login automático con biometría (intrusivo)
    // El usuario debe hacer clic en el botón "Login with biometrics" manualmente
    // _attemptBiometricLoginOnStart();
  }

  /// Intenta realizar login biométrico automáticamente al iniciar la app
  Future<void> _attemptBiometricLoginOnStart() async {
    // Esperar a que el widget esté completamente montado
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      try {
        // ✅ Usar el BiometricProvider para verificar si está habilitado
        final biometricProvider = context.read<BiometricProvider>();
        
        // Verificar si la biometría está disponible y habilitada
        if (!biometricProvider.isAvailable || !biometricProvider.isEnabled) {
          AppLogger.authInfo('Biometric authentication not enabled, skipping auto-login');
          return;
        }

        // Verificar si hay un email guardado para biometría
        final savedEmail = await _biometricAuthService.getSavedBiometricEmail();
        
        if (savedEmail == null || savedEmail.isEmpty) {
          AppLogger.authWarning('No saved email for biometric authentication');
          return;
        }

        AppLogger.authInfo('Attempting automatic biometric login for: $savedEmail');

        // Mostrar diálogo de autenticación biométrica automáticamente
        final authenticated = await biometricProvider.authenticate(
          context: context,
        );

        if (authenticated && mounted) {
          AppLogger.authInfo('Automatic biometric authentication successful');
          // Disparar el evento de login biométrico
          context.read<AuthBloc>().add(BiometricLoginRequested());
        } else {
          AppLogger.authWarning('Automatic biometric authentication failed or cancelled');
        }
      } catch (e) {
        AppLogger.authError('Error during automatic biometric login: $e');
      }
    });
  }

  void _scrollToBottomOnFocus() {
    // Pequeño retraso para asegurar que el teclado ya esté visible
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  // Widget para mostrar un banner de prueba cuando no se puede cargar un anuncio real
  Widget _buildTestAdBanner(BuildContext context) {
    return Container(
      height: 50,
      width: double.infinity,
      color: AppTheme.getBannerBackgroundColor(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: Text(
              AppLocalizations.of(context).translate('ads.niceJob'),
              style: TextStyle(
                color: AppTheme.getBannerTextColor(context),
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: AppTheme.getBannerTestModeColor(context),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Text(
              AppLocalizations.of(context).translate('ads.testMode'),
              style: TextStyle(
                color: AppTheme.getBannerTestModeTextColor(context),
                fontSize: responsiveFontSizesScreen.bodySmall(context),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context).translate('ads.testAd'),
                  style: TextStyle(
                    color: AppTheme.getBannerTestModeTextColor(context),
                    fontSize: responsiveFontSizesScreen.bodySmall(context),
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset('assets/admob.png', width: 24, height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogin() {
    // Validar el formulario usando el formKey
    if (_formKey.currentState?.validate() ?? false) {
      AppLogger.authInfo('Login form validated, attempting login');

      context.read<AuthBloc>().add(
        LoginRequested(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
    } else {
      AppLogger.authWarning('Login form validation failed');
    }
  }

  Future<void> _handleBiometricLogin() async {
    AppLogger.authInfo('Biometric login requested');

    try {
      // Disparar el evento de login biométrico
      // No necesitamos verificar si está habilitado porque el botón solo se muestra si lo está
      context.read<AuthBloc>().add(BiometricLoginRequested());

      // No necesitamos esperar aquí ya que el BlocListener en el build
      // manejará los estados de éxito y error
    } catch (e) {
      AppLogger.authError('Error during biometric login: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context).translate('login.biometricError')}: $e',
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.snackBarText(context),
              ),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
          ),
        );
      }
    }
  }

  void _showForgotPasswordSheet(BuildContext context) {
    AppLogger.authInfo('Showing forgot password sheet');

    // Usamos showModalBottomSheet con isScrollControlled: true para permitir que
    // el sheet se expanda cuando el teclado está abierto
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.getTrasnparentColor(context),
      barrierColor: AppTheme.getBarrierColor(context),
      // Eliminamos las restricciones de altura para permitir que se ajuste automáticamente
      builder: (context) => DraggableScrollableSheet(
        // Hacemos que inicialmente ocupe menos espacio para que el teclado no cubra el botón
        initialChildSize: 0.6,
        minChildSize: 0.4, // Mínimo tamaño al deslizar hacia abajo
        maxChildSize: 0.95, // Máximo tamaño al expandir
        expand: false,
        builder: (context, scrollController) => Padding(
          // Ajustamos el padding para que el contenido se desplace hacia arriba cuando el teclado aparece
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          // Usamos SingleChildScrollView para asegurar que todo el contenido sea desplazable
          child: SingleChildScrollView(
            controller: scrollController,
            child: const ForgotPasswordSheet(),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context).translate('login.emailRequired');
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return AppLocalizations.of(context).translate('login.emailInvalid');
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context).translate('login.passwordRequired');
    }
    if (value.length < 6) {
      return AppLocalizations.of(context).translate('login.passwordMinLength');
    }
    return null;
  }

  String _extractErrorMessage(String errorMessage) {
    // Extraer el mensaje de error del formato "AuthenticationFailure(Exception: mensaje)"
    final regex = RegExp(r'Exception:\s*(.+)\)');
    final match = regex.firstMatch(errorMessage);
    if (match != null && match.groupCount >= 1) {
      return match.group(1)?.trim() ?? errorMessage;
    }
    return errorMessage;
  }

  // Método para cargar el anuncio banner adaptativo
  void _loadBannerAd() {
    // Primero cargamos un banner estándar para asegurar que haya un anuncio
    _bannerAd = AdManager.createBannerAd();
    _bannerAd!
        .load()
        .then((value) {
          if (mounted) {
            setState(() {
              isAdLoaded = true;
            });
          }
        })
        .catchError((error) {
          AppLogger.authWarning('Error al cargar el anuncio: $error');
          isAdLoaded = false;
        });

    // Luego, una vez que el widget esté completamente montado, intentamos cargar un banner adaptativo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final width = MediaQuery.of(context).size.width.truncate();
      AdManager.createAdaptiveBannerAd(width).then((adaptiveBanner) {
        if (adaptiveBanner != null && mounted) {
          // Disponer del banner anterior si existe
          _bannerAd?.dispose();

          // Asignar y cargar el nuevo banner adaptativo
          _bannerAd = adaptiveBanner;
          _bannerAd!
              .load()
              .then((_) {
                if (mounted) {
                  setState(() {
                    isAdLoaded = true;
                  });
                }
              })
              .catchError((error) {
                AppLogger.authWarning(
                  'Error al cargar el anuncio adaptativo: $error',
                );
              });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
      // Configurar para que el contenido se ajuste cuando aparece el teclado
      resizeToAvoidBottomInset: true,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          AppLogger.authInfo(
            'BlocConsumer listener triggered with state: ${state.runtimeType}',
          );
          if (state is AuthError) {
            AppLogger.authError(
              'Login error detected in listener: ${state.message}',
            );
            // Mostrar un Snackbar más informativo
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: AppTheme.getLightColor(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('login.errorTitle'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.bodyLarge(
                                context,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _extractErrorMessage(state.message),
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.snackBarText(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppTheme.getErrorColor(context),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          AppLogger.authInfo(
            'BlocConsumer builder triggered with state: ${state.runtimeType}',
          );
          return SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              // Añadir padding inferior para evitar que el teclado cubra el botón
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 80,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header image
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      child: Image.asset(
                        'assets/images/login/cover.png',
                        fit: BoxFit.cover,
                        height: 170,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('login.title'),
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.headingMedium(
                                context,
                              ),
                              fontWeight: FontWeight.bold,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('login.subtitle'),
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                              color: AppTheme.getSubtitleTextColor(context),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Email field
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            onTap: _scrollToBottomOnFocus,
                            onChanged: (value) {
                              // Convertir automáticamente a minúsculas
                              if (value != value.toLowerCase()) {
                                _emailController.value = TextEditingValue(
                                  text: value.toLowerCase(),
                                  selection: TextSelection.collapsed(
                                    offset: value.toLowerCase().length,
                                  ),
                                );
                              }
                            },
                            validator: _validateEmail,
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.inputText(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(
                                context,
                              ).translate('login.emailLabel'),
                              labelStyle: TextStyle(
                                fontSize: responsiveFontSizesScreen.labelMedium(
                                  context,
                                ),
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                              hintText: AppLocalizations.of(
                                context,
                              ).translate('login.emailHint'),
                              hintStyle: TextStyle(
                                fontSize: responsiveFontSizesScreen.bodySmall(
                                  context,
                                ),
                                color: AppTheme.getTextGreyColor(context),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getBorderColor(context),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getSuccessColor(context),
                                  width: 2,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getErrorColor(context),
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getErrorColor(context),
                                  width: 2,
                                ),
                              ),
                              errorStyle: TextStyle(
                                fontSize: responsiveFontSizesScreen.errorText(
                                  context,
                                ),
                                color: AppTheme.getErrorColor(context),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            enabled: state is! AuthLoading,
                          ),
                          const SizedBox(height: 16),

                          // Password field
                          TextFormField(
                            controller: _passwordController,
                            onTap: _scrollToBottomOnFocus,
                            obscureText: !_isPasswordVisible,
                            validator: _validatePassword,
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.inputText(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(
                                context,
                              ).translate('login.passwordLabel'),
                              labelStyle: TextStyle(
                                fontSize: responsiveFontSizesScreen.labelMedium(
                                  context,
                                ),
                                color: AppTheme.getSecondaryTextColor(context),
                              ),
                              hintText: AppLocalizations.of(
                                context,
                              ).translate('login.passwordHint'),
                              hintStyle: TextStyle(
                                fontSize: responsiveFontSizesScreen.bodySmall(
                                  context,
                                ),
                                color: AppTheme.getTextGreyColor(context),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getBorderColor(context),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getSuccessColor(context),
                                  width: 2,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getErrorColor(context),
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppTheme.getErrorColor(context),
                                  width: 2,
                                ),
                              ),
                              errorStyle: TextStyle(
                                fontSize: responsiveFontSizesScreen.errorText(
                                  context,
                                ),
                                color: AppTheme.getErrorColor(context),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppTheme.getIconGreyColor(context),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            enabled: state is! AuthLoading,
                          ),
                          const SizedBox(height: 24),

                          // Login button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: state is AuthLoading
                                  ? null
                                  : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.getPrimaryColor(
                                  context,
                                ),
                                foregroundColor: AppTheme.getBackgroundColor(
                                  context,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                elevation: 0,
                              ),
                              child: state is AuthLoading
                                  ? const SizedBox(
                                      height: 90,
                                      width: 90,
                                      child: LoadingView(size: 50),
                                    )
                                  : Text(
                                      AppLocalizations.of(
                                        context,
                                      ).translate('login.loginButton'),
                                      style: TextStyle(
                                        fontSize: responsiveFontSizesScreen
                                            .buttonLarge(context),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          // Biometric login button - usando Consumer para acceder al BiometricProvider
                          Consumer<BiometricProvider>(
                            builder: (context, biometricProvider, child) {
                              // ✅ CORREGIDO: Usar directamente el estado del provider
                              // Solo mostrar el botón si la biometría está disponible Y habilitada
                              if (!biometricProvider.isAvailable ||
                                  !biometricProvider.isEnabled) {
                                return const SizedBox.shrink();
                              }

                              return Column(
                                children: [
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: OutlinedButton(
                                      onPressed: state is AuthLoading
                                          ? null
                                          : _handleBiometricLogin,
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(
                                          color: AppTheme.getSuccessColor(
                                            context,
                                          ),
                                          width: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            ).translate(
                                              'login.biometricLogin',
                                            ),
                                            style: TextStyle(
                                              color:
                                                  AppTheme.getSuccessColor(
                                                    context,
                                                  ),
                                              fontSize:
                                                  responsiveFontSizesScreen
                                                      .buttonMedium(
                                                        context,
                                                      ),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          biometricProvider.biometricType
                                                  .contains('Face')
                                              ? Image.asset(
                                                  'assets/images/login/face-id.png',
                                                  height: 24,
                                                  width: 24,
                                                )
                                              : Icon(
                                                  Icons.fingerprint,
                                                  color:
                                                      AppTheme.getSuccessColor(
                                                        context,
                                                      ),
                                                  size: 24,
                                                ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 24),
                          // Forgot password
                          Center(
                            child: TextButton(
                              onPressed: () {
                                _showForgotPasswordSheet(context);
                              },
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('login.forgotPassword'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryColor(context),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          // Ad banner
                          const SizedBox(height: 24),
                          // Banner de anuncios en la parte inferior
                          Center(
                            child: Container(
                              padding: const EdgeInsets.only(bottom: 8, top: 8),
                              alignment: Alignment.center,
                              width:
                                  // _isAdLoaded && _bannerAd != null
                                  //     ? _bannerAd!.size.width.toDouble()
                                  //     :
                                  MediaQuery.of(context).size.width,
                              height:
                                  // _isAdLoaded && _bannerAd != null
                                  //     ? _bannerAd!.size.height.toDouble() + 8
                                  //     :
                                  50 +
                                  16, // Altura del banner de prueba + padding
                              child:
                                  // _isAdLoaded && _bannerAd != null
                                  // ? AdWidget(ad: _bannerAd!)
                                  // :
                                  _buildTestAdBanner(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
