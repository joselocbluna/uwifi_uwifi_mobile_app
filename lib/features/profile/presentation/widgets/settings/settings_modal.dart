import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';

import '../../../../../core/providers/biometric_provider.dart';
import '../../../../../core/providers/locale_provider.dart';
import '../../../../../core/providers/theme_provider.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import 'help_center_page.dart';

class SettingsModal extends StatefulWidget {
  const SettingsModal({super.key});

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  String language = 'English'; // Valor por defecto válido

  @override
  void initState() {
    super.initState();
    // Obtener el idioma actual del LocaleProvider después de que el widget se construya
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final localeProvider = Provider.of<LocaleProvider>(
        context,
        listen: false,
      );
      setState(() {
        language = localeProvider.getCurrentLanguage();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.45,
      minChildSize: 0.3,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: AppTheme.getSecondaryTextColor(
                          context,
                        ).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      AppLocalizations.of(context).translate('settings.title'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveFontSizesScreen.headingMedium(
                          context,
                        ),
                        color: AppTheme.getPrimaryTextColor(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.getBackgroundColor(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.wb_sunny_outlined,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.theme'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: responsiveFontSizesScreen.bodyLarge(
                                    context,
                                  ),
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.enableDarkMode'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Switch(
                              value: themeProvider.isDarkMode,
                              onChanged: (val) {
                                themeProvider.setThemeMode(val);
                                AppLogger.navInfo(
                                  AppLocalizations.of(context)
                                      .translate('settings.themeChanged')
                                      .replaceAll(
                                        '{theme}',
                                        val
                                            ? AppLocalizations.of(
                                                context,
                                              ).translate('settings.dark')
                                            : AppLocalizations.of(
                                                context,
                                              ).translate('settings.light'),
                                      ),
                                );
                              },
                              activeThumbColor: AppTheme.getPrimaryColor(context),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.getBackgroundColor(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.language,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.language'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: responsiveFontSizesScreen.bodyLarge(
                                    context,
                                  ),
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.setLanguage'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        DropdownButton<String>(
                          value: language,
                          underline: const SizedBox(),
                          items: [
                            DropdownMenuItem(
                              value: 'English',
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.english'),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Español',
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.spanish'),
                              ),
                            ),
                          ],
                          onChanged: (val) async {
                            if (val != null) {
                              setState(() => language = val);
                              final localeProvider =
                                  Provider.of<LocaleProvider>(
                                    context,
                                    listen: false,
                                  );
                              await localeProvider.setLanguageFromDropdown(val);
                              AppLogger.navInfo('Language changed to: $val');

                              // Cerrar el modal después de cambiar el idioma
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Biometric Authentication Option
                  Consumer<BiometricProvider>(
                    builder: (context, biometricProvider, child) {
                      // Si está cargando, mostrar un indicador de progreso
                      if (biometricProvider.isLoading) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.getBackgroundColor(context),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: LoadingView(),
                            ),
                          ),
                        );
                      }

                      // Si la biometría no está disponible, no mostrar nada
                      if (!biometricProvider.isAvailable) {
                        return const SizedBox.shrink();
                      }

                      // Mostrar la opción de biometría
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.getBackgroundColor(context),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              biometricProvider.biometricType.contains('Face')
                                  ? Icons.face_outlined
                                  : Icons.fingerprint,
                              color: AppTheme.getSecondaryTextColor(context),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    biometricProvider.biometricType,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: responsiveFontSizesScreen
                                          .bodyLarge(context),
                                      color: AppTheme.getPrimaryTextColor(
                                        context,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    ).translate('settings.enableBiometric'),
                                    style: TextStyle(
                                      color: AppTheme.getSecondaryTextColor(
                                        context,
                                      ),
                                      fontSize: responsiveFontSizesScreen
                                          .bodyMedium(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: biometricProvider.isEnabled,
                              onChanged: (value) {
                                // Obtener el estado actual del AuthBloc
                                final authState = context
                                    .read<AuthBloc>()
                                    .state;

                                // Si está habilitando biometría y el usuario está autenticado
                                if (value && authState is AuthAuthenticated) {
                                  final userEmail = authState.user.email;
                                  AppLogger.authInfo(
                                    'Habilitando biometría para el usuario: $userEmail',
                                  );

                                  // Pasar el email del usuario al habilitar la biometría
                                  biometricProvider.toggleBiometric(
                                    value,
                                    userEmail: userEmail,
                                  );
                                } else {
                                  // Si está deshabilitando o no hay usuario autenticado
                                  AppLogger.authWarning(
                                    'No se puede habilitar biometría: ${value ? 'usuario no autenticado' : 'deshabilitando'}',
                                  );
                                  biometricProvider.toggleBiometric(value);
                                }
                              },
                              activeThumbColor: AppTheme.getPrimaryColor(context),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Update Password Option
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.getBackgroundColor(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.updatePassword'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: responsiveFontSizesScreen.bodyLarge(
                                    context,
                                  ),
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.changeYourPassword'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                          onPressed: () async {
                            // ✅ Verificar si la biometría está habilitada
                            final biometricProvider =
                                Provider.of<BiometricProvider>(
                                  context,
                                  listen: false,
                                );

                            // Si la biometría está disponible y habilitada, requerir autenticación
                            if (biometricProvider.isAvailable &&
                                biometricProvider.isEnabled) {
                              AppLogger.authInfo(
                                'Biometric authentication required for password update',
                              );

                              // Solicitar autenticación biométrica
                              final authenticated = await biometricProvider
                                  .authenticate(context: context);

                              if (!authenticated) {
                                // Si la autenticación falla, mostrar mensaje y no continuar
                                AppLogger.authWarning(
                                  'Biometric authentication failed for password update',
                                );

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        AppLocalizations.of(context).translate(
                                          'settings.biometricAuthRequired',
                                        ),
                                      ),
                                      backgroundColor: AppTheme.getErrorColor(
                                        context,
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                                return; // No continuar si la autenticación falla
                              }

                              AppLogger.authInfo(
                                'Biometric authentication successful for password update',
                              );
                            }

                            // Si la autenticación fue exitosa o no se requiere, continuar
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              Navigator.of(
                                context,
                              ).pushNamed('/update-password');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.getBackgroundColor(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.help_outline,
                          color: AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.helpCenter'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: responsiveFontSizesScreen.bodyLarge(
                                    context,
                                  ),
                                  color: AppTheme.getPrimaryTextColor(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('settings.getSupport'),
                                style: TextStyle(
                                  color: AppTheme.getSecondaryTextColor(
                                    context,
                                  ),
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();

                            // Obtenemos el AuthBloc del contexto actual
                            final authBloc = BlocProvider.of<AuthBloc>(context);

                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => BlocProvider.value(
                                  value: authBloc,
                                  child: const HelpCenterPage(),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
