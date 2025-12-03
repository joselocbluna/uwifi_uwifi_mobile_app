import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:uwifiapp/features/profile/presentation/bloc/affiliate_bloc.dart';
import 'package:uwifiapp/features/profile/presentation/bloc/affiliate_event.dart';
import 'package:uwifiapp/features/profile/presentation/bloc/affiliate_state.dart';
import 'package:uwifiapp/injection_container.dart' as di;

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage>
    with SingleTickerProviderStateMixin {
  final formKey = GlobalKey<FormState>();
  bool isProcessing = false;
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  // Controllers for text fields
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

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

  @override
  void dispose() {
    _animationController.dispose();
    // Release controllers when the widget is destroyed
    nameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // Validators for each field
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.nameRequired');
    }
    if (value.length < 2) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.nameMinLength');
    }
    return null;
  }

  String? validateLastName(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.lastNameRequired');
    }
    if (value.length < 2) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.lastNameMinLength');
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.emailRequired');
    }
    // Regular expression to validate email
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.emailInvalid');
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.phoneRequired');
    }
    // Validate that it only contains numbers, spaces, hyphens and parentheses
    // and has at least 10 numeric digits
    final cleanValue = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleanValue.length < 10 || !RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return AppLocalizations.of(
        context,
      ).translate('addUser.validation.phoneInvalid');
    }
    return null;
  }

  // Method to handle form submission
  void _handleSubmit(BuildContext context) {
    if (formKey.currentState!.validate()) {
      final authState = context.read<AuthBloc>().state;
      if (authState is! AuthAuthenticated ||
          authState.user.customerId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                ).translate('addUser.errors.userNotIdentified'),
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

      final customerId = authState.user.customerId!;
      if (customerId <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                ).translate('addUser.errors.invalidCustomerId'),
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

      setState(() {
        isProcessing = true;
      });

      AppLogger.info(
        'Enviando invitación de afiliado para: ${emailController.text}',
      );

      // Enviar la invitación a través del bloc
      context.read<AffiliateBloc>().add(
        SendAffiliateInvitationEvent(
          firstName: nameController.text,
          lastName: lastNameController.text,
          email: emailController.text,
          phone: phoneController.text,
          customerId: customerId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return BlocProvider(
      create: (_) => di.getIt<AffiliateBloc>(),
      child: Builder(
        builder: (context) => Scaffold(
          extendBodyBehindAppBar: true,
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
              AppLocalizations.of(context).translate('addUser.title'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSize.headingSmall(context),
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            centerTitle: true,
          ),
          backgroundColor: AppTheme.getBackgroundColor(context),
          body: BlocConsumer<AffiliateBloc, AffiliateState>(
            listener: (context, state) {
              if (state is AffiliateLoading) {
                setState(() {
                  isProcessing = true;
                });
              } else if (state is AffiliateSuccess) {
                setState(() {
                  isProcessing = false;
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.message.isNotEmpty
                            ? state.message
                            : AppLocalizations.of(
                                context,
                              ).translate('addUser.success.invitationSent'),
                      ),
                      backgroundColor: AppTheme.getSuccessColor(context),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
                Future.delayed(const Duration(seconds: 2), () {
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                });
              } else if (state is AffiliateError) {
                setState(() {
                  isProcessing = false;
                });
                if (mounted) {
                  // Construir el mensaje de error
                  String errorMessage = AppLocalizations.of(context)
                      .translateWithParams('addUser.errors.invitationError', [
                        state.message,
                      ]);

                  // Agregar mensaje de ayuda si el error es "Signup failed"
                  if (state.message.toLowerCase().contains('signup failed')) {
                    final hintMessage = AppLocalizations.of(
                      context,
                    ).translate('addUser.errors.signupFailedHint');
                    errorMessage = '$errorMessage\n\n$hintMessage';
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(errorMessage),
                      backgroundColor: AppTheme.getErrorColor(context),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      duration: const Duration(
                        seconds: 5,
                      ), // Más tiempo para leer
                    ),
                  );
                }
              }
            },
            builder: (context, state) {
              return Center(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 60),
                            FadeTransition(
                              opacity: _fadeAnimations[0],
                              child: SlideTransition(
                                position: _slideAnimations[0],
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('addUser.heading'),
                                  style: TextStyle(
                                    fontSize: responsiveFontSize.headingMedium(
                                      context,
                                    ),
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.getPrimaryTextColor(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            FadeTransition(
                              opacity: _fadeAnimations[0],
                              child: SlideTransition(
                                position: _slideAnimations[0],
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).translate('addUser.subtitle'),
                                  style: TextStyle(
                                    fontSize: responsiveFontSize.bodyLarge(
                                      context,
                                    ),
                                    color: AppTheme.getSecondaryTextColor(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Form(
                              key: formKey,
                              child: Column(
                                children: [
                                  FadeTransition(
                                    opacity: _fadeAnimations[1],
                                    child: SlideTransition(
                                      position: _slideAnimations[1],
                                      child: _ModernInputField(
                                        icon: Icons.person,
                                        hintText: AppLocalizations.of(
                                          context,
                                        ).translate('addUser.fields.name'),
                                        controller: nameController,
                                        validator: validateName,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeTransition(
                                    opacity: _fadeAnimations[2],
                                    child: SlideTransition(
                                      position: _slideAnimations[2],
                                      child: _ModernInputField(
                                        icon: Icons.person,
                                        hintText: AppLocalizations.of(
                                          context,
                                        ).translate('addUser.fields.lastName'),
                                        controller: lastNameController,
                                        validator: validateLastName,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeTransition(
                                    opacity: _fadeAnimations[3],
                                    child: SlideTransition(
                                      position: _slideAnimations[3],
                                      child: _ModernInputField(
                                        icon: Icons.email_outlined,
                                        hintText: AppLocalizations.of(
                                          context,
                                        ).translate('addUser.fields.email'),
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        controller: emailController,
                                        validator: validateEmail,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FadeTransition(
                                    opacity: _fadeAnimations[4],
                                    child: SlideTransition(
                                      position: _slideAnimations[4],
                                      child: _ModernInputField(
                                        icon: Icons.phone,
                                        hintText: AppLocalizations.of(
                                          context,
                                        ).translate('addUser.fields.phone'),
                                        keyboardType: TextInputType.phone,
                                        controller: phoneController,
                                        validator: validatePhone,
                                        inputFormatters: [
                                          PhoneInputFormatter(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  FadeTransition(
                                    opacity: _fadeAnimations[5],
                                    child: SlideTransition(
                                      position: _slideAnimations[5],
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: isProcessing
                                              ? null
                                              : () => _handleSubmit(context),
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                            ),
                                            elevation: 3,
                                            backgroundColor:
                                                AppTheme.getPrimaryColor(
                                                  context,
                                                ),
                                            foregroundColor:
                                                AppTheme.getInfoColor(context),
                                          ),
                                          child: isProcessing
                                              ? SizedBox(
                                                  height: 20,
                                                  width: 20,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(
                                                          AppTheme.getInfoColor(
                                                            context,
                                                          ),
                                                        ),
                                                  ),
                                                )
                                              : Text(
                                                  AppLocalizations.of(
                                                    context,
                                                  ).translate('addUser.button'),
                                                  style: TextStyle(
                                                    fontSize: responsiveFontSize
                                                        .buttonLarge(context),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
    );
  }
}

// Formateador personalizado para números de teléfono en formato (XXX) XXX-XXXX
class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Obtener solo los dígitos
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Limitar a 10 dígitos
    final limitedDigits = digitsOnly.substring(
      0,
      digitsOnly.length > 10 ? 10 : digitsOnly.length,
    );

    // Construir el texto formateado
    String formatted = '';

    if (limitedDigits.isNotEmpty) {
      // Agregar paréntesis para los primeros 3 dígitos
      formatted =
          '(${limitedDigits.substring(0, limitedDigits.length > 3 ? 3 : limitedDigits.length)}';

      if (limitedDigits.length >= 3) {
        formatted += ') ';
        // Agregar los siguientes 3 dígitos
        formatted += limitedDigits.substring(
          3,
          limitedDigits.length > 6 ? 6 : limitedDigits.length,
        );

        if (limitedDigits.length >= 6) {
          formatted += '-';
          // Agregar los últimos 4 dígitos
          formatted += limitedDigits.substring(6);
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ModernInputField extends StatelessWidget {
  final IconData icon;
  final String hintText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;

  const _ModernInputField({
    required this.icon,
    required this.hintText,
    this.keyboardType,
    this.validator,
    this.controller,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: TextStyle(
        fontSize: responsiveFontSize.bodyMedium(context),
        color: AppTheme.getPrimaryTextColor(context),
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppTheme.getPrimaryColor(context)),
        hintText: hintText,
        labelText: hintText,
        hintStyle: TextStyle(
          fontSize: responsiveFontSize.bodyMedium(context),
          color: AppTheme.getSecondaryTextColor(context),
        ),
        labelStyle: TextStyle(
          fontSize: responsiveFontSize.bodyMedium(context),
          color: AppTheme.getPrimaryColor(context),
        ),
        filled: true,
        fillColor: AppTheme.getCardColor(context),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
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
      ),
    );
  }
}
