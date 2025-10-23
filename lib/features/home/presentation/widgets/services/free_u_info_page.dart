import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

class FreeUInfoPage extends StatelessWidget {
  const FreeUInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: Stack(
        children: [
          // Fondo superior con gradiente
          Container(
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.getPrimaryColor(context),
                  AppTheme.getSecondaryColor(context),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Contenido principal
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Encabezado con flecha a la izquierda y logo centrado
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Logo centrado en toda la pantalla
                      Positioned(
                        child: Center(
                          child: Image.asset(
                            'assets/images/homeimage/FreeU.png',
                            height: 35,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      // Botón de retroceso alineado a la izquierda
                      Positioned(
                        left: 0,
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 55),
                  // Texto principal más grande y en negrita
                  Text(
                    AppLocalizations.of(
                      context,
                    ).translate('freeUInfo.mainTitle'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyLarge(context),
                      color: AppTheme.getPrimaryTextColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Tarjeta glassmorphism
                  _GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: AppTheme.getPrimaryColor(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('freeUInfo.freeTitle'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.howItWorks'),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Divider(),
                        const SizedBox(height: 5),
                        _NumberedList([
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.steps.step1'),
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.steps.step2'),
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.steps.step3'),
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.steps.step4'),
                        ]),
                        const SizedBox(height: 5),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.pointsInfo'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodySmall(
                              context,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Tarjeta glassmorphism 2
                  _GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.refresh,
                              color: AppTheme.getSuccessColor(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).translate('freeUInfo.pointsTitle'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsiveFontSizesScreen
                                      .bodyMedium(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        _NumberedList([
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.resetInfo1'),
                          AppLocalizations.of(
                            context,
                          ).translate('freeUInfo.resetInfo2'),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Botón de acción
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.getBackgroundPrimaryColor(
                        context,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                      elevation: 5,
                      shape: const StadiumBorder(),
                      side: BorderSide(
                        color: AppTheme.getPrimaryColor(context),
                        width: 2,
                      ),
                    ),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.4,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            ).translate('freeUInfo.goToFreeU'),
                            style: TextStyle(
                              color: AppTheme.getPrimaryTextButtonColor(
                                context,
                              ),
                              fontSize: responsiveFontSizesScreen.titleLarge(
                                context,
                              ),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Image.asset(
                            'assets/images/homeimage/FreeU.png',
                            height: 35,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context).withOpacity(0.18),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.getCardColor(context).withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _NumberedList extends StatelessWidget {
  final List<String> items;
  const _NumberedList(this.items);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.getPrimaryColor(context),
                        AppTheme.getSecondaryColor(context),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.getBoxShadowColor(
                          context,
                        ).withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveFontSizesScreen.bodyMedium(context),
                        color: AppTheme.getBackgroundColor(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    items[i],
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodySmall(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
