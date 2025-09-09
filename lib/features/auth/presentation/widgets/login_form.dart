import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginForm extends StatefulWidget {
  final VoidCallback? onSuccess;

  const LoginForm({super.key, this.onSuccess});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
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

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return context.tr('auth.pleaseEnterUsername');
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return context.tr('auth.pleaseEnterValidEmail');
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return context.tr('auth.pleaseEnterPassword');
    }
    if (value.length < 6) {
      return context.tr('auth.passwordMinLength');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Inicializar la instancia de ResponsiveFontSizes
    final responsiveFontSizes = ResponsiveFontSizesScreen();

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          AppLogger.authError('Login error: ${state.message}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: TextStyle(
                  fontSize: responsiveFontSizes.bodyMedium(context),
                ),
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        } else if (state is AuthAuthenticated) {
          AppLogger.authInfo(
            'User successfully authenticated: ${state.user.email}',
          );
          widget.onSuccess?.call();
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Email field
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: state is! AuthLoading,
                  decoration: AppTheme.inputDecoration(
                    context,
                    labelText: context.tr('auth.username'),
                    suffixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),

                // Password field
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  textInputAction: TextInputAction.done,
                  enabled: state is! AuthLoading,
                  onFieldSubmitted: (_) => _handleLogin(),
                  decoration: AppTheme.inputDecoration(
                    context,
                    labelText: context.tr('auth.password'),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppTheme.getIconColor(context),
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: _validatePassword,
                ),
                const SizedBox(height: 24),

                // Login button
                ElevatedButton(
                  onPressed: state is AuthLoading ? null : _handleLogin,
                  style: AppTheme.primaryButtonStyle(context),
                  child: state is AuthLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          context.tr('auth.loginButton'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.buttonLarge(
                              context,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                const SizedBox(height: 16),

                // Forgot password link
                TextButton(
                  onPressed: state is AuthLoading
                      ? null
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Feature coming soon'),
                            ),
                          );
                        },
                  child: Text(
                    context.tr('auth.forgotPassword'),
                    style: TextStyle(
                      fontSize: responsiveFontSizes.bodySmall(context),
                      color: AppTheme.getPrimaryColor(context),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
