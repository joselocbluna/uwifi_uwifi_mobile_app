import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:uwifiapp/injection_container.dart' as di;

class UpdatePasswordPage extends StatefulWidget {
  const UpdatePasswordPage({super.key});

  @override
  State<UpdatePasswordPage> createState() => _UpdatePasswordPageState();
}

class _UpdatePasswordPageState extends State<UpdatePasswordPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isProcessing = false;

  // Password requirements
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasNumber = false;
  bool _hasSpecialChar = false;

  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _newPasswordController.addListener(_validatePasswordRequirements);
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear animaciones escalonadas para cada componente
    _fadeAnimations = List.generate(6, (index) {
      final start = 0.1 + (index * 0.1);
      final end = start + 0.3;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _slideAnimations = List.generate(6, (index) {
      final start = 0.1 + (index * 0.1);
      final end = start + 0.3;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    // Iniciar animaciones
    _animationController.forward();
  }

  void _validatePasswordRequirements() {
    final password = _newPasswordController.text;
    setState(() {
      _hasMinLength = password.length >= 8;
      _hasUppercase = password.contains(RegExp(r'[A-Z]'));
      _hasNumber = password.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  bool get _isPasswordValid =>
      _hasMinLength && _hasUppercase && _hasNumber && _hasSpecialChar;

  @override
  void dispose() {
    _animationController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('updatePassword.validation.currentRequired');
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('updatePassword.validation.newRequired');
    }
    if (!_isPasswordValid) {
      return AppLocalizations.of(
        context,
      ).translate('updatePassword.validation.weakPassword');
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('updatePassword.validation.confirmRequired');
    }
    if (value != _newPasswordController.text) {
      return AppLocalizations.of(
        context,
      ).translate('updatePassword.validation.passwordsNotMatch');
    }
    return null;
  }

  Future<void> _handleUpdatePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Obtener el userId del usuario autenticado
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).translate('updatePassword.errors.userNotFound'),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
      return;
    }

    final userId = authState.user.id;

    setState(() {
      _isProcessing = true;
    });

    try {
      AppLogger.authInfo(
        'Iniciando actualización de contraseña para usuario: $userId',
      );

      // Obtener el data source
      final authDataSource = di.getIt<AuthRemoteDataSource>();

      // Llamar al método para actualizar la contraseña
      await authDataSource.updatePassword(
        userId: userId,
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      AppLogger.authInfo('Contraseña actualizada exitosamente');

      if (mounted) {
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).translate('updatePassword.success'),
            ),
            backgroundColor: AppTheme.getSuccessColor(context),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        // Regresar a la pantalla anterior
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    } catch (e) {
      AppLogger.authError('Error al actualizar contraseña: $e');

      if (mounted) {
        // Mapear el código de error a la traducción correspondiente
        String errorKey;
        final errorMessage = e.toString();

        if (errorMessage.contains('CURRENT_PASSWORD_EMPTY')) {
          errorKey = 'updatePassword.errors.currentPasswordEmpty';
        } else if (errorMessage.contains('NEW_PASSWORD_EMPTY')) {
          errorKey = 'updatePassword.errors.newPasswordEmpty';
        } else if (errorMessage.contains('PASSWORD_TOO_SHORT')) {
          errorKey = 'updatePassword.errors.passwordTooShort';
        } else if (errorMessage.contains('USER_NOT_FOUND')) {
          errorKey = 'updatePassword.errors.userNotFound';
        } else if (errorMessage.contains('INCORRECT_CURRENT_PASSWORD')) {
          errorKey = 'updatePassword.errors.incorrectCurrentPassword';
        } else {
          errorKey = 'updatePassword.errors.updateFailed';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorKey == 'updatePassword.errors.updateFailed'
                  ? AppLocalizations.of(
                      context,
                    ).translateWithParams(errorKey, [errorMessage])
                  : AppLocalizations.of(context).translate(errorKey),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).translate('updatePassword.title'),
          style: TextStyle(
            fontSize: responsiveFontSize.headingSmall(context),
            fontWeight: FontWeight.w600,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 0,
      ),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subtitle
                FadeTransition(
                  opacity: _fadeAnimations[0],
                  child: SlideTransition(
                    position: _slideAnimations[0],
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).translate('updatePassword.subtitle'),
                      style: TextStyle(
                        fontSize: responsiveFontSize.bodyLarge(context),
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Current Password Field
                FadeTransition(
                  opacity: _fadeAnimations[1],
                  child: SlideTransition(
                    position: _slideAnimations[1],
                    child: _buildPasswordField(
                      controller: _currentPasswordController,
                      label: AppLocalizations.of(
                        context,
                      ).translate('updatePassword.currentPassword'),
                      obscureText: _obscureCurrentPassword,
                      onToggleVisibility: () {
                        setState(() {
                          _obscureCurrentPassword = !_obscureCurrentPassword;
                        });
                      },
                      validator: _validateCurrentPassword,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // New Password Field
                FadeTransition(
                  opacity: _fadeAnimations[2],
                  child: SlideTransition(
                    position: _slideAnimations[2],
                    child: _buildPasswordField(
                      controller: _newPasswordController,
                      label: AppLocalizations.of(
                        context,
                      ).translate('updatePassword.newPassword'),
                      obscureText: _obscureNewPassword,
                      onToggleVisibility: () {
                        setState(() {
                          _obscureNewPassword = !_obscureNewPassword;
                        });
                      },
                      validator: _validateNewPassword,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Confirm Password Field
                FadeTransition(
                  opacity: _fadeAnimations[3],
                  child: SlideTransition(
                    position: _slideAnimations[3],
                    child: _buildPasswordField(
                      controller: _confirmPasswordController,
                      label: AppLocalizations.of(
                        context,
                      ).translate('updatePassword.confirmPassword'),
                      obscureText: _obscureConfirmPassword,
                      onToggleVisibility: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                      validator: _validateConfirmPassword,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Password Requirements
                FadeTransition(
                  opacity: _fadeAnimations[4],
                  child: SlideTransition(
                    position: _slideAnimations[4],
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.getCardColor(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.getBorderColor(context),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('updatePassword.requirements'),
                            style: TextStyle(
                              fontSize: responsiveFontSize.bodyMedium(context),
                              fontWeight: FontWeight.w600,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildRequirement(
                            AppLocalizations.of(
                              context,
                            ).translate('updatePassword.minLength'),
                            _hasMinLength,
                          ),
                          _buildRequirement(
                            AppLocalizations.of(
                              context,
                            ).translate('updatePassword.uppercase'),
                            _hasUppercase,
                          ),
                          _buildRequirement(
                            AppLocalizations.of(
                              context,
                            ).translate('updatePassword.number'),
                            _hasNumber,
                          ),
                          _buildRequirement(
                            AppLocalizations.of(
                              context,
                            ).translate('updatePassword.specialChar'),
                            _hasSpecialChar,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Update Button
                FadeTransition(
                  opacity: _fadeAnimations[5],
                  child: SlideTransition(
                    position: _slideAnimations[5],
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _handleUpdatePassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.getBackgroundPrimaryColor(
                            context,
                          ),
                          elevation: 5,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          side: BorderSide(
                            color: AppTheme.getPrimaryColor(context),
                            width: 2,
                          ),
                        ),
                        child: _isProcessing
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.getInfoColor(context),
                                  ),
                                ),
                              )
                            : Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('updatePassword.button'),
                                style: TextStyle(
                                  color: AppTheme.getPrimaryTextButtonColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSize.buttonLarge(
                                    context,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required String? Function(String?) validator,
  }) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      style: TextStyle(
        fontSize: responsiveFontSize.bodyMedium(context),
        color: AppTheme.getPrimaryTextColor(context),
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: responsiveFontSize.bodyMedium(context),
          color: AppTheme.getSecondaryTextColor(context),
        ),
        filled: true,
        fillColor: AppTheme.getCardColor(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.getDetailsGreyColor(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppTheme.getPrimaryColor(context),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.getErrorColor(context)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppTheme.getErrorColor(context),
            width: 2,
          ),
        ),
        errorStyle: TextStyle(
          fontSize: responsiveFontSize.errorText(context),
          color: AppTheme.getErrorColor(context),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: AppTheme.getSecondaryTextColor(context),
          ),
          onPressed: onToggleVisibility,
        ),
      ),
    );
  }

  Widget _buildRequirement(String text, bool isMet) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            size: 18,
            color: isMet
                ? AppTheme.getSuccessColor(context)
                : AppTheme.getSecondaryTextColor(context),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: responsiveFontSize.bodySmall(context),
              color: isMet
                  ? AppTheme.getPrimaryTextColor(context)
                  : AppTheme.getSecondaryTextColor(context),
            ),
          ),
        ],
      ),
    );
  }
}
