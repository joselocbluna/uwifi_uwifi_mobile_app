import 'package:flutter/material.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart'
    show responsiveFontSizesScreen;
import 'package:uwifiapp/features/home/presentation/widgets/connection/speedtest/custom_widgets/connection_quality_widget.dart';
import 'package:uwifiapp/features/home/presentation/widgets/connection/speedtest/custom_widgets/speed_test_custom_widget.dart';
import 'package:uwifiapp/features/home/presentation/widgets/connection/speedtest/custom_widgets/speed_test_custom_widget_emoji.dart';

class SpeedTestPage extends StatefulWidget {
  const SpeedTestPage({super.key});

  @override
  State<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends State<SpeedTestPage>
    with SingleTickerProviderStateMixin {
  bool isAdvanced = false;

  // Variables para almacenar los resultados del test de velocidad
  // Estas variables se actualizan desde los callbacks y podrían utilizarse
  // para mostrar resultados en otras partes de la aplicación o para análisis
  double _downloadSpeed = 0.0;
  double _uploadSpeed = 0.0;
  bool _isTestCompleted = false;
  bool isAdvancedTesting = false;
  String? ipAddress;
  String? ispName;
  String? asnName;

  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;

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
    const initialDelay = 0.1; // 100ms delay inicial
    _slideAnimations = List.generate(2, (index) {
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

    _fadeAnimations = List.generate(2, (index) {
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

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Método para reiniciar la prueba de velocidad
  void resetSpeedTest() {
    setState(() {
      _downloadSpeed = 0.0;
      _uploadSpeed = 0.0;
      _isTestCompleted = false;
      isAdvancedTesting = false;
      ipAddress = null;
      ispName = null;
      asnName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).translate('wifiSettings.speedTest'),
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Toggle buttons - Animated
          FadeTransition(
            opacity: _fadeAnimations[0],
            child: SlideTransition(
              position: _slideAnimations[0],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => isAdvanced = false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: isAdvanced
                              ? AppTheme.getCardColor(context)
                              : AppTheme.getBackgroundPrimaryColor(context),
                          side: BorderSide(
                            color: isAdvanced
                                ? AppTheme.getTrasnparentColor(context)
                                : AppTheme.getPrimaryColor(context),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).translate('wifiSettings.speedTest'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                            fontWeight: FontWeight.w500,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => isAdvanced = true),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: isAdvanced
                              ? AppTheme.getBackgroundPrimaryColor(context)
                              : AppTheme.getCardColor(context),
                          side: BorderSide(
                            color: isAdvanced
                                ? AppTheme.getPrimaryColor(context)
                                : AppTheme.getTrasnparentColor(context),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(
                            context,
                          ).translate('wifiSettings.advancedTest'),
                          style: TextStyle(
                            fontSize: responsiveFontSizesScreen.bodyMedium(
                              context,
                            ),
                            fontWeight: FontWeight.w500,
                            color: AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Test view - Animated
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: 60.0,
              ), // Espacio para el banner
              child: FadeTransition(
                opacity: _fadeAnimations[1],
                child: SlideTransition(
                  position: _slideAnimations[1],
                  child: isAdvanced ? _advancedTestView() : _speedTestView(),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  Widget _speedTestView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Expanded(
            child: SpeedTestCustomWidgetEmoji(
              primaryColor: AppTheme.getPrimaryColor(context),
              secondaryColor: AppTheme.getSecondaryColor(context),
              textColor: AppTheme.getPrimaryTextColor(context),
              cardBackgroundColor: AppTheme.getCardColor(context),
              onTestCompleted:
                  (
                    downloadSpeedMbps,
                    uploadSpeedMbps,
                    ipAddress,
                    ispName,
                    asnName,
                  ) async {
                    setState(() {
                      _downloadSpeed = downloadSpeedMbps;
                      _uploadSpeed = uploadSpeedMbps;
                      this.ipAddress = ipAddress;
                      this.ispName = ispName;
                      this.asnName = asnName;
                      _isTestCompleted = true;
                    });
                    debugPrint(
                      'Test completado: $downloadSpeedMbps Mbps download, $uploadSpeedMbps Mbps upload',
                    );
                  },
              onTestError: (errorMessage) async {
                setState(() {
                  _isTestCompleted = false;
                });
                debugPrint('Error en el test: $errorMessage');
              },
              // URLs de emojis para los diferentes niveles de velocidad
              redFaceUrl:
                  'https://em-content.zobj.net/source/google/387/crying-face_1f622.png',
              yellowFaceUrl:
                  'https://em-content.zobj.net/source/google/387/slightly-frowning-face_1f641.png',
              greenSmileFaceUrl:
                  'https://em-content.zobj.net/source/google/387/slightly-smiling-face_1f642.png',
              greenSmileFace2Url:
                  'https://em-content.zobj.net/source/google/387/grinning-face-with-smiling-eyes_1f604.png',
              greenSunglassesFaceUrl:
                  'https://em-content.zobj.net/source/google/387/star-struck_1f929.png',
              downloadGaugeMax: 100,
              uploadGaugeMax: 50,
            ),
          ),
          if (_isTestCompleted)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConnectionQualityWidget(
                    downloadSpeed: _downloadSpeed,
                    uploadSpeed: _uploadSpeed,
                    iconColor: AppTheme.getPrimaryTextColor(context),
                    activeColor: AppTheme.getSuccessColor(context),
                    averageColor: AppTheme.getWarningColor(context),
                    inactiveColor: AppTheme.getBorderColor(context),
                    iconSize: 24,
                    dotSize: 8,
                    height: 120,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _advancedTestView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Expanded(
            child: SpeedTestCustomWidget(
              // Configuración de colores para el widget avanzado
              primaryColor: AppTheme.getPrimaryColor(context),
              secondaryColor: AppTheme.getSecondaryColor(context),
              textColor: AppTheme.getPrimaryTextColor(context),
              cardBackgroundColor: AppTheme.getCardColor(context),
              // Callback cuando la prueba se completa exitosamente
              onTestCompleted:
                  (
                    downloadSpeedMbps,
                    uploadSpeedMbps,
                    ipAddress,
                    ispName,
                    asnName,
                  ) async {
                    setState(() {
                      // Actualizamos las variables de estado con los resultados
                      _downloadSpeed = downloadSpeedMbps;
                      _uploadSpeed = uploadSpeedMbps;
                      this.ipAddress = ipAddress;
                      this.ispName = ispName;
                      this.asnName = asnName;
                      isAdvancedTesting = false;
                      _isTestCompleted = true;
                    });
                    // Registramos los resultados para depuración
                    debugPrint(
                      'Test completado: $_downloadSpeed Mbps download, $_uploadSpeed Mbps upload',
                    );
                    debugPrint('IP: $ipAddress, ISP: $ispName, ASN: $asnName');
                    return Future.value();
                  },

              // Callback cuando ocurre un error durante la prueba
              onTestError: (errorMessage) async {
                setState(() {
                  isAdvancedTesting = false;
                  _isTestCompleted = false;
                });
                debugPrint('Error en el test: $errorMessage');
                return Future.value();
              },

              // Callback cuando inicia la prueba
              onTestStart: () async {
                setState(() {
                  isAdvancedTesting = true;
                  _isTestCompleted = false;
                });
                debugPrint('Iniciando prueba avanzada de velocidad');
                return Future.value();
              },
            ),
          ),
          if (_isTestCompleted)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  ConnectionQualityWidget(
                    downloadSpeed: _downloadSpeed,
                    uploadSpeed: _uploadSpeed,
                    iconColor: AppTheme.getPrimaryTextColor(context),
                    activeColor: AppTheme.getSuccessColor(context),
                    averageColor: AppTheme.getWarningColor(context),
                    inactiveColor: AppTheme.getBorderColor(context),
                    iconSize: 24,
                    dotSize: 8,
                    height: 120,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
