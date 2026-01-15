import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../core/presentation/widgets/loading_view.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';

class AppInfoPage extends StatefulWidget {
  const AppInfoPage({super.key});

  @override
  State<AppInfoPage> createState() => _AppInfoPageState();
}

class _AppInfoPageState extends State<AppInfoPage>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String _deviceModel = '';
  String _osVersion = '';
  String _appVersion = '';
  String _buildNumber = '';
  String _appName = '';

  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadDeviceInfo();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Crear 3 animaciones escalonadas (una para cada card)
    _slideAnimations = List.generate(
      3,
      (index) =>
          Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Interval(
                index * 0.2,
                0.4 + (index * 0.2),
                curve: Curves.easeOut,
              ),
            ),
          ),
    );

    _fadeAnimations = List.generate(
      3,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.2,
            0.4 + (index * 0.2),
            curve: Curves.easeIn,
          ),
        ),
      ),
    );

    _animationController.forward();
  }

  Future<void> _loadDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();

    try {
      // Obtener información de la versión de la app
      _appName = packageInfo.appName;
      _appVersion = packageInfo.version;
      _buildNumber = packageInfo.buildNumber;

      // Obtener información del dispositivo
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        _deviceModel = '${androidInfo.manufacturer} ${androidInfo.model}';
        _osVersion = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        _deviceModel = iosInfo.model;
        _osVersion = '${iosInfo.systemName} ${iosInfo.systemVersion}';
      }
    } catch (e) {
      _deviceModel = 'Unknown';
      _osVersion = 'Unknown';
      _appVersion = 'Unknown';
      _buildNumber = 'Unknown';
      _appName = 'U-Wifi';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.getBackgroundColor(context),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context).translate('profile.appInfo'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 0,
      ),
      body: _isLoading
          ? Center(
              child: LoadingView(
                message: AppLocalizations.of(
                  context,
                ).translate('common.loading'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // App Info Card - Animated
                FadeTransition(
                  opacity: _fadeAnimations[0],
                  child: SlideTransition(
                    position: _slideAnimations[0],
                    child: _buildAppInfoCard(context),
                  ),
                ),
                const SizedBox(height: 16),
                // Device Info Card - Animated
                FadeTransition(
                  opacity: _fadeAnimations[1],
                  child: SlideTransition(
                    position: _slideAnimations[1],
                    child: _buildDeviceInfoCard(context),
                  ),
                ),
                const SizedBox(height: 16),
                // Legal Info Card - Animated
                FadeTransition(
                  opacity: _fadeAnimations[2],
                  child: SlideTransition(
                    position: _slideAnimations[2],
                    child: _buildLegalInfoCard(context),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  Widget _buildAppInfoCard(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.getSuccessColor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/homeimage/launcher.png',
                        fit: BoxFit.cover,
                        width: 48,
                        height: 48,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _appName,
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.headingSmall(context),
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.version'),
              _appVersion,
            ),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.build'),
              _buildNumber,
            ),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.buildDate'),
              _getBuildDate(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceInfoCard(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.getTealColor(
                      context,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.phone_android,
                    color: AppTheme.getTealColor(context),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 280,
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('profile.appInfoPage.deviceInfo'),
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.headingSmall(context),
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.device'),
              _deviceModel,
            ),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.operatingSystem'),
              _osVersion,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalInfoCard(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.getWarningColor(
                      context,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.gavel,
                    color: AppTheme.getWarningColor(context),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('profile.appInfoPage.legalInfo'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.headingSmall(context),
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.license'),
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.valueLicense'),
            ),
            _buildInfoRow(
              context,
              AppLocalizations.of(
                context,
              ).translate('profile.appInfoPage.copyright'),
              '© ${DateTime.now().year} U-Wifi',
            ),
            const SizedBox(height: 16),
            // Terms and Conditions Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Navigate to Terms and Conditions
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).translate('common.comingSoon'),
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.description_outlined,
                  color: AppTheme.getPrimaryTextButtonColor(context),
                ),
                label: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('profile.appInfoPage.termsAndConditions'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.buttonMedium(context),
                    fontWeight: FontWeight.w600,
                    color: AppTheme.getPrimaryTextButtonColor(context),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.getBackgroundPrimaryColor(context),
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
            const SizedBox(height: 8),
            // Privacy Policy Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Navigate to Privacy Policy
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(
                          context,
                        ).translate('common.comingSoon'),
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.privacy_tip_outlined,
                  color: AppTheme.getPrimaryTextButtonColor(context),
                ),
                label: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('profile.appInfoPage.privacyPolicy'),
                  style: TextStyle(
                    fontSize: responsiveFontSizesScreen.buttonMedium(context),
                    fontWeight: FontWeight.w600,
                    color: AppTheme.getPrimaryTextButtonColor(context),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.getBackgroundPrimaryColor(context),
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
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label (izquierda)
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                fontWeight: FontWeight.w500,
                color: AppTheme.getSecondaryTextColor(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Value (derecha)
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                fontWeight: FontWeight.w600,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  String _getBuildDate() {
    // Colocamos manualmente la fecha/date de build
    return '01/15/2026';
  }
}
