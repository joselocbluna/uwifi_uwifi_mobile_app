import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';
import 'package:uwifiapp/features/auth/presentation/bloc/auth_state.dart';

import '../../../../../core/utils/app_logger.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../presentation/bloc/payment_bloc.dart';
import '../../../presentation/bloc/payment_event.dart';
import '../../../presentation/bloc/payment_state.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage>
    with SingleTickerProviderStateMixin {
  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  bool isCvvFocused = false;
  String _expiryMonth = '';
  String _expiryYear = '';
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  int? _customerId;
  bool isLoading = false;
  String? errorMessage;
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    // Obtener el customerId del AuthBloc después de que el widget esté completamente construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        setState(() {
          _customerId = authState.user.customerId;
          AppLogger.navInfo('CustomerId obtenido: $_customerId');
        });
      }
    });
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: AppTheme.getTrasnparentColor(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: AppTheme.getPrimaryTextColor(context)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context).translate('addCard.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSize.headingSmall(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              const SizedBox(height: 10),
              FadeTransition(
                opacity: _fadeAnimations[0],
                child: SlideTransition(
                  position: _slideAnimations[0],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).translate('addCard.subtitle'),
                      style: TextStyle(
                        color: AppTheme.getSecondaryTextColor(context),
                        fontSize: responsiveFontSize.bodyLarge(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Tarjeta de crédito con vista previa
              CreditCardWidget(
                cardNumber: cardNumber,
                expiryDate: expiryDate,
                cardHolderName: cardHolderName,
                cvvCode: cvvCode,
                showBackView: isCvvFocused,
                isHolderNameVisible: true,
                cardBgColor: AppTheme.getBackgroundColor(context),
                backgroundImage: 'assets/images/profile/CreditCardUI.png',
                onCreditCardWidgetChange: (CreditCardBrand creditCardBrand) {},
                customCardTypeIcons: [
                  CustomCardTypeIcon(
                    cardType: CardType.mastercard,
                    cardImage: Icon(
                      Icons.credit_card,
                      size: 24,
                      color: AppTheme.getPrimaryColor(context),
                    ),
                  ),
                  CustomCardTypeIcon(
                    cardType: CardType.visa,
                    cardImage: Icon(
                      Icons.credit_card,
                      size: 24,
                      color: AppTheme.getPrimaryColor(context),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          // Campo para nombre en la tarjeta
                          FadeTransition(
                            opacity: _fadeAnimations[1],
                            child: SlideTransition(
                              position: _slideAnimations[1],
                              child: _buildCustomTextField(
                                hintText: AppLocalizations.of(
                                  context,
                                ).translate('addCard.fields.cardHolder'),
                                onChanged: (value) {
                                  setState(() {
                                    cardHolderName = value;
                                    isCvvFocused = false;
                                  });
                                },
                                onTap: () {
                                  setState(() {
                                    isCvvFocused = false;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return AppLocalizations.of(
                                      context,
                                    ).translate(
                                      'addCard.validation.cardHolderRequired',
                                    );
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Campo para número de tarjeta
                          FadeTransition(
                            opacity: _fadeAnimations[2],
                            child: SlideTransition(
                              position: _slideAnimations[2],
                              child: _buildCustomTextField(
                                hintText: AppLocalizations.of(
                                  context,
                                ).translate('addCard.fields.cardNumber'),
                                keyboardType: TextInputType.number,
                                maxLength: 19,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  _CardNumberFormatter(),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    cardNumber = value.replaceAll(' ', '');
                                    isCvvFocused = false;
                                  });
                                },
                                onTap: () {
                                  setState(() {
                                    isCvvFocused = false;
                                  });
                                },
                                validator: (value) {
                                  final cleanValue =
                                      value?.replaceAll(' ', '') ?? '';
                                  if (cleanValue.isEmpty ||
                                      cleanValue.length < 16) {
                                    return AppLocalizations.of(
                                      context,
                                    ).translate(
                                      'addCard.validation.cardNumberInvalid',
                                    );
                                  }
                                  return null;
                                },
                                counterText: cardNumber.isNotEmpty
                                    ? '${cardNumber.length}/16'
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Fila para fecha de expiración y CVV
                          FadeTransition(
                            opacity: _fadeAnimations[3],
                            child: SlideTransition(
                              position: _slideAnimations[3],
                              child: Row(
                                children: [
                                  // Campo para mes de expiración
                                  Expanded(
                                    child: _buildCustomTextField(
                                      hintText: AppLocalizations.of(
                                        context,
                                      ).translate('addCard.fields.expMonth'),
                                      keyboardType: TextInputType.number,
                                      maxLength: 2,
                                      onChanged: (value) {
                                        setState(() {
                                          isCvvFocused = false;
                                        });
                                        _updateExpiryDate(month: value);
                                      },
                                      onTap: () {
                                        setState(() {
                                          isCvvFocused = false;
                                        });
                                      },
                                      counterText: '',
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'addCard.validation.monthRequired',
                                          );
                                        }
                                        final month = int.tryParse(value);
                                        if (month == null ||
                                            month < 1 ||
                                            month > 12) {
                                          return AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'addCard.validation.monthInvalid',
                                          );
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Field for expiration year
                                  Expanded(
                                    child: _buildCustomTextField(
                                      hintText: AppLocalizations.of(
                                        context,
                                      ).translate('addCard.fields.expYear'),
                                      keyboardType: TextInputType.number,
                                      maxLength: 2,
                                      onChanged: (value) {
                                        setState(() {
                                          isCvvFocused = false;
                                        });
                                        _updateExpiryDate(year: value);
                                      },
                                      onTap: () {
                                        setState(() {
                                          isCvvFocused = false;
                                        });
                                      },
                                      counterText: '',
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'addCard.validation.yearRequired',
                                          );
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Campo para CVV
                                  Expanded(
                                    child: _buildCustomTextField(
                                      hintText: AppLocalizations.of(
                                        context,
                                      ).translate('addCard.fields.cvv'),
                                      keyboardType: TextInputType.number,
                                      maxLength: 3,
                                      onChanged: (value) {
                                        setState(() {
                                          cvvCode = value;
                                          isCvvFocused = true;
                                        });
                                      },
                                      onTap: () {
                                        setState(() {
                                          isCvvFocused = true;
                                        });
                                      },
                                      counterText: '',
                                      validator: (value) {
                                        if (value == null ||
                                            value.isEmpty ||
                                            value.length < 3) {
                                          return AppLocalizations.of(
                                            context,
                                          ).translate(
                                            'addCard.validation.cvvInvalid',
                                          );
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Botón para guardar la tarjeta
                          FadeTransition(
                            opacity: _fadeAnimations[4],
                            child: SlideTransition(
                              position: _slideAnimations[4],
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.getPrimaryColor(
                                      context,
                                    ),
                                    foregroundColor: AppTheme.getInfoColor(
                                      context,
                                    ),
                                    elevation: 3,
                                    minimumSize: const Size(
                                      double.infinity,
                                      50,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (formKey.currentState!.validate()) {
                                      _registerCreditCard(context);
                                    }
                                  },
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('addCard.button'),
                                    style: TextStyle(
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
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  // Método para construir campos de texto personalizados
  Widget _buildCustomTextField({
    required String hintText,
    required Function(String) onChanged,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    int? maxLength,
    String? counterText,
    Function()? onTap,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    return TextFormField(
      style: TextStyle(
        fontSize: responsiveFontSize.bodyMedium(context),
        color: AppTheme.getPrimaryTextColor(context),
      ),
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: hintText,
        hintText: hintText,
        labelStyle: TextStyle(
          fontSize: responsiveFontSize.bodyMedium(context),
          color: AppTheme.getPrimaryColor(context),
        ),
        hintStyle: TextStyle(
          fontSize: responsiveFontSize.bodyMedium(context),
          color: AppTheme.getSecondaryTextColor(context),
        ),
        filled: true,
        fillColor: AppTheme.getCardColor(context),
        counterText: counterText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.getDetailsGreyColor(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppTheme.getPrimaryColor(context),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.getErrorColor(context)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppTheme.getErrorColor(context),
            width: 2,
          ),
        ),
        errorStyle: TextStyle(
          fontSize: responsiveFontSize.errorText(context),
          color: AppTheme.getErrorColor(context),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      keyboardType: keyboardType,
      maxLength: maxLength,
      onChanged: onChanged,
      validator: validator,
      onTap: onTap,
    );
  }

  // Método para actualizar la fecha de expiración
  void _updateExpiryDate({String? month, String? year}) {
    if (month != null) {
      _expiryMonth = month;
    }
    if (year != null) {
      _expiryYear = year;
    }

    if (_expiryMonth.isNotEmpty && _expiryYear.isNotEmpty) {
      setState(() {
        expiryDate = '$_expiryMonth/$_expiryYear';
      });
    }
  }

  // Método para manejar el cambio de foco en el CVV
  void onCvvFocus() {
    setState(() {
      isCvvFocused = true;
    });
  }

  // Method to handle when CVV loses focus
  void onCvvBlur() {
    setState(() {
      isCvvFocused = false;
    });
  }

  void _registerCreditCard(BuildContext context) {
    if (_customerId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).translate('addCard.errors.noCustomerId'),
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
      isLoading = true;
      errorMessage = null;
    });

    // Eliminar espacios y guiones del número de tarjeta
    final cleanCardNumber = cardNumber.replaceAll(RegExp(r'\s|-'), '');

    AppLogger.navInfo(
      'Registrando tarjeta: $_customerId, $cleanCardNumber, $_expiryMonth, $_expiryYear, $cvvCode, $cardHolderName',
    );

    // Enviar evento al PaymentBloc
    context.read<PaymentBloc>().add(
      RegisterNewCreditCardEvent(
        customerId: _customerId.toString(),
        cardNumber: cleanCardNumber,
        expMonth: _expiryMonth,
        expYear: _expiryYear,
        cvv: cvvCode,
        cardHolder: cardHolderName,
      ),
    );

    // Mostrar diálogo de carga y escuchar cambios en el estado
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BlocListener<PaymentBloc, PaymentState>(
          listener: (listenerContext, state) {
            if (state is PaymentLoaded) {
              Navigator.of(listenerContext).pop(); // Cerrar diálogo de carga
              // Usar el contexto del widget principal, no del listener
              if (mounted) {
                _showSuccessDialog(this.context);
              }
            } else if (state is PaymentError) {
              Navigator.of(listenerContext).pop(); // Cerrar diálogo de carga
              if (mounted) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.message,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: AppTheme.getErrorColor(context),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            }
          },
          child: AlertDialog(
            backgroundColor: AppTheme.getCardColor(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Row(
              children: [
                const SizedBox(height: 40, child: LoadingView(size: 30)),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).translate('addCard.loading'),
                    style: TextStyle(
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    final responsiveFontSize = ResponsiveFontSizesScreen();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.getCardColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            AppLocalizations.of(context).translate('addCard.success.title'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogTitle(context),
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          content: Text(
            AppLocalizations.of(context).translate('addCard.success.message'),
            style: TextStyle(
              fontSize: responsiveFontSize.dialogContent(context),
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                AppLogger.navInfo('Botón OK presionado - Cerrando diálogo');
                // Cerrar el diálogo primero
                Navigator.of(dialogContext).pop();

                AppLogger.navInfo(
                  'Diálogo cerrado - Esperando para cerrar página',
                );
                // Pequeño delay para asegurar que el diálogo se cerró
                Future.delayed(const Duration(milliseconds: 100), () {
                  AppLogger.navInfo(
                    'Verificando si context está montado: ${context.mounted}',
                  );
                  if (context.mounted) {
                    AppLogger.navInfo(
                      'Cerrando página AddCard y regresando a Wallet',
                    );
                    Navigator.of(context).pop(); // Regresar a pantalla anterior
                  } else {
                    AppLogger.navError(
                      'Context no está montado, no se puede cerrar la página',
                    );
                  }
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.getPrimaryColor(context),
              ),
              child: Text(
                AppLocalizations.of(
                  context,
                ).translate('addCard.success.button'),
                style: TextStyle(
                  fontSize: responsiveFontSize.buttonMedium(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Formateador personalizado para el número de tarjeta
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Si el texto está vacío, retornar tal cual
    if (text.isEmpty) {
      return newValue;
    }

    // Eliminar todos los espacios existentes
    final digitsOnly = text.replaceAll(' ', '');

    // Limitar a 16 dígitos
    final limitedDigits = digitsOnly.substring(
      0,
      digitsOnly.length > 16 ? 16 : digitsOnly.length,
    );

    // Agregar espacios cada 4 dígitos
    final buffer = StringBuffer();
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(limitedDigits[i]);
    }

    final formattedText = buffer.toString();

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
