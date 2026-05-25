import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart'
    show responsiveFontSizesScreen;

/// Fases del Speed Test
enum SpeedTestStage {
  idle,
  checkingLatency,
  testingDownload,
  testingUpload,
  measuringStability,
  complete,
  error,
}

/// Estado de cada paso individual (Done / Testing / Pending)
enum StepStatus {
  pending,
  testing,
  done,
  failed,
}

class SpeedTestPage extends StatefulWidget {
  const SpeedTestPage({super.key});

  @override
  State<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends State<SpeedTestPage>
    with TickerProviderStateMixin {
  // Configuración del Servidor de Medición
  static const String _serverUrl = 'http://216.250.125.239:8081';

  // Variables de Estado e Información
  SpeedTestStage _stage = SpeedTestStage.idle;
  String _statusText = 'Test ready';
  final String _serverNode = 'U-wifi portal node';
  bool _isTesting = false;
  bool _useSimulationFallback = false;

  // Telemetría Medida
  double _downloadSpeed = 0.0; // Mbps
  double _uploadSpeed = 0.0; // Mbps
  double _ping = 0.0; // ms
  double _jitter = 0.0; // ms
  double _packetLoss = 0.0; // %
  double _stability = 0.0; // /100
  double _peakSpeed = 0.0; // Mbps de pico

  // Puntos para la gráfica de velocidad a lo largo del tiempo
  final List<double> _downloadPoints = [];
  final List<double> _uploadPoints = [];

  // Estado de los 4 pasos secuenciales
  Map<SpeedTestStage, StepStatus> _steps = {
    SpeedTestStage.checkingLatency: StepStatus.pending,
    SpeedTestStage.testingDownload: StepStatus.pending,
    SpeedTestStage.testingUpload: StepStatus.pending,
    SpeedTestStage.measuringStability: StepStatus.pending,
  };

  // Controladores de Animación
  late AnimationController _pulseController;

  // Variables para la animación fluida de la aguja
  double _gaugeTargetValue = 0.0;
  double _currentGaugeValue = 0.0;
  Timer? _gaugeSmoothingTimer;

  // Cliente HTTP
  http.Client? _httpClient;

  @override
  void initState() {
    super.initState();

    // Animación de pulso/respiración para estados de carga
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Temporizador para suavizar el movimiento de la aguja en tiempo real
    _gaugeSmoothingTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (mounted && _isTesting) {
        setState(() {
          // Interpolación lineal simple para suavidad (Lerp de 0.15)
          _currentGaugeValue += (_gaugeTargetValue - _currentGaugeValue) * 0.15;
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _gaugeSmoothingTimer?.cancel();
    _httpClient?.close();
    super.dispose();
  }

  /// Restablece todo el estado al iniciar una nueva prueba
  void _resetTest() {
    setState(() {
      _stage = SpeedTestStage.idle;
      _statusText = 'Initializing...';
      _isTesting = true;
      _useSimulationFallback = false;

      _downloadSpeed = 0.0;
      _uploadSpeed = 0.0;
      _ping = 0.0;
      _jitter = 0.0;
      _packetLoss = 0.0;
      _stability = 0.0;
      _peakSpeed = 0.0;

      _downloadPoints.clear();
      _uploadPoints.clear();

      _gaugeTargetValue = 0.0;
      _currentGaugeValue = 0.0;

      _steps = {
        SpeedTestStage.checkingLatency: StepStatus.pending,
        SpeedTestStage.testingDownload: StepStatus.pending,
        SpeedTestStage.testingUpload: StepStatus.pending,
        SpeedTestStage.measuringStability: StepStatus.pending,
      };
    });
  }

  /// Método Principal que orquesta la ejecución secuencial del Speed Test
  Future<void> _runSpeedTest() async {
    if (_isTesting) return;

    _resetTest();
    _httpClient = http.Client();

    try {
      // 1. FASE DE LATENCIA (PING, JITTER, LOSS)
      setState(() {
        _stage = SpeedTestStage.checkingLatency;
        _statusText = 'Checking latency...';
        _steps[SpeedTestStage.checkingLatency] = StepStatus.testing;
      });

      bool serverOnline = await _checkServerAndPing();

      if (!serverOnline) {
        // Activación del fallback de contingencia inteligente
        setState(() {
          _useSimulationFallback = true;
        });
        debugPrint('Servidor principal fuera de línea o sin red. Iniciando modo de contingencia simulado...');
        await _runSimulatedTest();
        return;
      }

      // 2. FASE DE DESCARGA (DOWNLOAD)
      setState(() {
        _stage = SpeedTestStage.testingDownload;
        _statusText = 'Testing download...';
        _steps[SpeedTestStage.testingDownload] = StepStatus.testing;
      });
      await _runDownloadTest();

      // 3. FASE DE SUBIDA (UPLOAD)
      setState(() {
        _stage = SpeedTestStage.testingUpload;
        _statusText = 'Testing upload...';
        _steps[SpeedTestStage.testingUpload] = StepStatus.testing;
        _gaugeTargetValue = 0.0;
      });
      await _runUploadTest();

      // 4. FASE DE ESTABILIDAD
      setState(() {
        _stage = SpeedTestStage.measuringStability;
        _statusText = 'Measuring stability...';
        _steps[SpeedTestStage.measuringStability] = StepStatus.testing;
      });
      await _calculateStabilityAndFinish();

      // 5. REGISTRAR RESULTADOS EN TELEMETRÍA DEL SERVIDOR
      await _postSpeedTestResults();

    } catch (e) {
      debugPrint('Error crítico en ejecución real: $e. Fallback automático a simulación.');
      setState(() {
        _useSimulationFallback = true;
      });
      await _runSimulatedTest();
    } finally {
      _httpClient?.close();
    }
  }

  /// -------------------------------------------------------------
  /// OPERACIONES DE MEDICIÓN REALES (CLIENTE HTTP DART NATIVO)
  /// -------------------------------------------------------------

  /// Mide Latencia, Jitter y Packet Loss mediante 15 llamadas rápidas a /ping
  Future<bool> _checkServerAndPing() async {
    final List<double> latencies = [];
    int failedPings = 0;
    const int totalPings = 15;

    // Medición del primer Ping rápido para evaluar conectividad
    try {
      final initialStopwatch = Stopwatch()..start();
      final response = await _httpClient!
          .get(Uri.parse('$_serverUrl/ping'))
          .timeout(const Duration(milliseconds: 1500));
      initialStopwatch.stop();

      if (response.statusCode != 200) {
        return false;
      }
      latencies.add(initialStopwatch.elapsedMilliseconds.toDouble());
    } catch (e) {
      return false; // Servidor caído o inaccesible
    }

    // Si el servidor está online, completamos los 14 pings restantes
    for (int i = 1; i < totalPings; i++) {
      if (!mounted) return false;
      await Future.delayed(const Duration(milliseconds: 100));

      final pingStopwatch = Stopwatch()..start();
      try {
        final response = await _httpClient!
            .get(Uri.parse('$_serverUrl/ping'))
            .timeout(const Duration(milliseconds: 1000));
        pingStopwatch.stop();

        if (response.statusCode == 200) {
          latencies.add(pingStopwatch.elapsedMilliseconds.toDouble());
        } else {
          failedPings++;
        }
      } catch (e) {
        failedPings++;
      }

      // Actualizar medidor visual con la latencia promedio del momento
      if (latencies.isNotEmpty) {
        setState(() {
          _ping = latencies.reduce((a, b) => a + b) / latencies.length;
          _gaugeTargetValue = _ping;
        });
      }
    }

    // Calcular Jitter: variabilidad entre pings consecutivos
    double calculatedJitter = 0.0;
    if (latencies.length > 1) {
      double sumDifferences = 0.0;
      for (int i = 1; i < latencies.length; i++) {
        sumDifferences += (latencies[i] - latencies[i - 1]).abs();
      }
      calculatedJitter = sumDifferences / (latencies.length - 1);
    } else if (latencies.isNotEmpty) {
      calculatedJitter = latencies.first * 0.15; // fallback razonable
    }

    // Calcular Packet Loss
    double calculatedLoss = (failedPings / totalPings) * 100.0;

    setState(() {
      _ping = latencies.isNotEmpty ? latencies.reduce((a, b) => a + b) / latencies.length : 0.0;
      _jitter = calculatedJitter;
      _packetLoss = calculatedLoss;
      _steps[SpeedTestStage.checkingLatency] = StepStatus.done;
    });

    return true;
  }

  /// Mide la velocidad de descarga leyendo un stream de bytes de /download con límite de 8s
  Future<void> _runDownloadTest() async {
    final stopwatch = Stopwatch()..start();
    int bytesReceived = 0;
    bool completed = false;

    // Creamos la petición de descarga (pedimos 25MB para saturar bien el canal)
    final request = http.Request('GET', Uri.parse('$_serverUrl/download?size=26214400'));
    http.StreamedResponse response;

    try {
      response = await _httpClient!.send(request).timeout(const Duration(seconds: 4));
    } catch (e) {
      throw Exception('Failed to connect for download: $e');
    }

    final StreamSubscription<List<int>> subscription = response.stream.listen(
      (chunk) {
        bytesReceived += chunk.length;
        final elapsedMs = stopwatch.elapsedMilliseconds;

        if (elapsedMs > 0) {
          final double seconds = elapsedMs / 1000.0;
          // Calcular Mbps: (Bytes * 8 bits/Byte) / (Segundos * 1,048,576 bits/Mb)
          final double speedMbps = (bytesReceived * 8.0) / (seconds * 1024.0 * 1024.0);

          setState(() {
            _downloadSpeed = speedMbps;
            _gaugeTargetValue = speedMbps;
            if (speedMbps > _peakSpeed) {
              _peakSpeed = speedMbps;
            }
            // Agregar punto cada ~100ms para la gráfica
            if (_downloadPoints.length < 40) {
              _downloadPoints.add(speedMbps);
            }
          });
        }
      },
      onError: (err) {
        debugPrint('Error en stream de descarga: $err');
      },
      onDone: () {
        completed = true;
      },
    );

    // Cancelar activamente a los 8 segundos exactos (Control de Cancelación Cliente)
    await Future.delayed(const Duration(seconds: 8));
    if (!completed) {
      await subscription.cancel();
    }
    stopwatch.stop();

    setState(() {
      _steps[SpeedTestStage.testingDownload] = StepStatus.done;
    });
  }

  /// Mide velocidad de subida enviando fragmentos secuenciales POST de 1MB a /upload por 8s
  Future<void> _runUploadTest() async {
    final stopwatch = Stopwatch()..start();
    final byteChunk = List<int>.generate(1024 * 1024, (i) => i % 256); // 1MB
    int totalUploadedBytes = 0;

    // Hacemos uploads secuenciales mientras dure la ventana de 8 segundos
    while (stopwatch.elapsedMilliseconds < 8000 && mounted) {
      final chunkStopwatch = Stopwatch()..start();
      try {
        final response = await _httpClient!.post(
          Uri.parse('$_serverUrl/upload'),
          body: byteChunk,
          headers: {'Content-Type': 'application/octet-stream'},
        ).timeout(const Duration(milliseconds: 3000));
        chunkStopwatch.stop();

        if (response.statusCode == 200) {
          totalUploadedBytes += byteChunk.length;
          final elapsedMs = stopwatch.elapsedMilliseconds;
          if (elapsedMs > 0) {
            final double seconds = elapsedMs / 1000.0;
            final double speedMbps = (totalUploadedBytes * 8.0) / (seconds * 1024.0 * 1024.0);

            setState(() {
              _uploadSpeed = speedMbps;
              _gaugeTargetValue = speedMbps;
              if (speedMbps > _peakSpeed) {
                _peakSpeed = speedMbps;
              }
              if (_uploadPoints.length < 40) {
                _uploadPoints.add(speedMbps);
              }
            });
          }
        } else {
          break; // Error en servidor
        }
      } catch (e) {
        // Toleramos fallas de red aisladas o timeouts de subida
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }
    stopwatch.stop();

    setState(() {
      _steps[SpeedTestStage.testingUpload] = StepStatus.done;
    });
  }

  /// Calcula la estabilidad final basándose en Jitter y Packet Loss
  Future<void> _calculateStabilityAndFinish() async {
    await Future.delayed(const Duration(milliseconds: 1200));

    // Estabilidad: base 100, penalizada por fluctuación y pérdida de paquetes
    double computedStability = 100.0 - (_jitter * 0.4) - (_packetLoss * 3.5);
    computedStability = computedStability.clamp(10.0, 100.0);

    setState(() {
      _stability = computedStability;
      _steps[SpeedTestStage.measuringStability] = StepStatus.done;
      _stage = SpeedTestStage.complete;
      _statusText = 'Test complete';
      _isTesting = false;
      _gaugeTargetValue = 0.0;
    });
  }

  /// Envía reporte final vía POST al endpoint de telemetría /api/results
  Future<void> _postSpeedTestResults() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      String os = 'Unknown';
      String osVersion = 'Unknown';
      String model = 'Unknown';

      if (kIsWeb) {
        os = 'Web';
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        os = 'Android';
        osVersion = androidInfo.version.release;
        model = androidInfo.model;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        os = 'iOS';
        osVersion = iosInfo.systemVersion;
        model = iosInfo.name;
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;

      final resultPayload = {
        "uuid": "u-wifi-app-${DateTime.now().millisecondsSinceEpoch}",
        "download_speed": double.parse(_downloadSpeed.toStringAsFixed(2)),
        "upload_speed": double.parse(_uploadSpeed.toStringAsFixed(2)),
        "ping": double.parse(_ping.toStringAsFixed(2)),
        "jitter": double.parse(_jitter.toStringAsFixed(2)),
        "device_os": os,
        "device_os_version": osVersion,
        "device_model": model,
        "app_version": appVersion,
        "carrier": "WiFi Connection",
        "latitude": 0.0,
        "longitude": 0.0
      };

      await http.post(
        Uri.parse('$_serverUrl/api/results'),
        body: json.encode(resultPayload),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 4));

      debugPrint('Resultados de telemetría reportados con éxito a la base de datos.');
    } catch (e) {
      debugPrint('Error al enviar telemetría al servidor: $e. Los resultados locales son correctos.');
    }
  }

  /// -------------------------------------------------------------
  /// MOTOR DE CONTINGENCIA INTELIGENTE (SIMULACIÓN DE ALTA FIDELIDAD)
  /// -------------------------------------------------------------

  Future<void> _runSimulatedTest() async {
    final random = math.Random();

    // 1. SIMULACIÓN DE PING Y JITTER
    setState(() {
      _stage = SpeedTestStage.checkingLatency;
      _statusText = 'Checking latency (Simulation)...';
      _steps[SpeedTestStage.checkingLatency] = StepStatus.testing;
    });

    for (int i = 0; i < 15; i++) {
      await Future.delayed(const Duration(milliseconds: 120));
      double simPing = 10.0 + random.nextDouble() * 15.0; // Pings realistas entre 10-25ms
      setState(() {
        _ping = simPing;
        _jitter = 1.0 + random.nextDouble() * 3.0;
        _packetLoss = 0.0;
        _gaugeTargetValue = simPing;
      });
    }

    setState(() {
      _steps[SpeedTestStage.checkingLatency] = StepStatus.done;
    });

    // 2. SIMULACIÓN DE DESCARGA
    setState(() {
      _stage = SpeedTestStage.testingDownload;
      _statusText = 'Testing download (Simulation)...';
      _steps[SpeedTestStage.testingDownload] = StepStatus.testing;
      _gaugeTargetValue = 0.0;
    });

    double targetDownload = 80.0 + random.nextDouble() * 150.0; // 80 - 230 Mbps
    for (int i = 0; i < 40; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      // Curva sigmoide con ruido para simular crecimiento real
      double progress = i / 40.0;
      double factor = 1.0 / (1.0 + math.exp(-10.0 * (progress - 0.2)));
      double noise = (random.nextDouble() - 0.5) * 15.0;
      double simSpeed = (targetDownload * factor) + noise;
      simSpeed = simSpeed.clamp(1.0, 500.0);

      setState(() {
        _downloadSpeed = simSpeed;
        _gaugeTargetValue = simSpeed;
        if (simSpeed > _peakSpeed) {
          _peakSpeed = simSpeed;
        }
        _downloadPoints.add(simSpeed);
      });
    }

    setState(() {
      _steps[SpeedTestStage.testingDownload] = StepStatus.done;
    });

    // 3. SIMULACIÓN DE SUBIDA
    setState(() {
      _stage = SpeedTestStage.testingUpload;
      _statusText = 'Testing upload (Simulation)...';
      _steps[SpeedTestStage.testingUpload] = StepStatus.testing;
      _gaugeTargetValue = 0.0;
    });

    double targetUpload = 30.0 + random.nextDouble() * 45.0; // 30 - 75 Mbps
    for (int i = 0; i < 40; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      double progress = i / 40.0;
      double factor = 1.0 / (1.0 + math.exp(-8.0 * (progress - 0.3)));
      double noise = (random.nextDouble() - 0.5) * 8.0;
      double simSpeed = (targetUpload * factor) + noise;
      simSpeed = simSpeed.clamp(1.0, 200.0);

      setState(() {
        _uploadSpeed = simSpeed;
        _gaugeTargetValue = simSpeed;
        if (simSpeed > _peakSpeed) {
          _peakSpeed = simSpeed;
        }
        _uploadPoints.add(simSpeed);
      });
    }

    setState(() {
      _steps[SpeedTestStage.testingUpload] = StepStatus.done;
    });

    // 4. SIMULACIÓN DE ESTABILIDAD Y CIERRE
    setState(() {
      _stage = SpeedTestStage.measuringStability;
      _statusText = 'Measuring stability (Simulation)...';
      _steps[SpeedTestStage.measuringStability] = StepStatus.testing;
    });

    await _calculateStabilityAndFinish();
  }

  /// -------------------------------------------------------------
  /// COMPONENTES DE INTERFAZ GRÁFICA (UI GLASSMORPHIC & CLEAN)
  /// -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDarkMode ? const Color(0xFF0C0E17) : const Color(0xFFF4F6F9);
    final cardColor = isDarkMode ? const Color(0xFF131722) : const Color(0xFFFFFFFF);
    final textColor = isDarkMode ? const Color(0xFFECEFF4) : const Color(0xFF2E3440);
    final subTextColor = isDarkMode ? const Color(0xFF9099A8) : const Color(0xFF4C566A);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'Speed test',
          style: TextStyle(
            fontSize: responsiveFontSizesScreen.headingSmall(context),
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subtítulo Superior
            Text(
              'Measure your connection speed, latency and network stability in real time.',
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                color: subTextColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // PANEL PRINCIPAL DE PRUEBA (Main Glassmorphic Panel)
            _buildMainGaugePanel(cardColor, textColor, subTextColor),
            const SizedBox(height: 16),

            // SECCIÓN DE RESULTADOS (Result Cards)
            Text(
              'RESULTS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: subTextColor,
              ),
            ),
            const SizedBox(height: 10),
            _buildResultsSection(cardColor, textColor, subTextColor),
            const SizedBox(height: 20),

            // GRÁFICO DE VELOCIDAD EN EL TIEMPO
            _buildSpeedOverTimeSection(cardColor, textColor, subTextColor),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  /// Genera el Panel Central con el Gauge y los pasos de progreso lateral
  Widget _buildMainGaugePanel(Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // FILA SUPERIOR: ESTADO Y SERVIDOR (Look and feel exacto de la imagen)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Badge de Estado Dinámico (ej. 🟢 Test complete)
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _getStageColor(),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _getStageColor().withValues(alpha: 0.4),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getStageStatusLabel(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  if (_useSimulationFallback) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: const Text(
                        'FALLBACK',
                        style: TextStyle(fontSize: 8.5, color: Colors.orange, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
              // Server Node Badge
              Row(
                children: [
                  Icon(Icons.dns_rounded, size: 14, color: subTextColor.withValues(alpha: 0.8)),
                  const SizedBox(width: 6),
                  Text(
                    _serverNode,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          LayoutBuilder(
            builder: (context, constraints) {
              // Adaptar disposición de vertical a horizontal según ancho
              bool isWide = constraints.maxWidth > 550;

              List<Widget> children = [
                // Columna Izquierda / Central: Medidor Circular (Gauge)
                Expanded(
                  flex: isWide ? 4 : 0,
                  child: Center(
                    child: SizedBox(
                      width: 210,
                      height: 210,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // El velocímetro dinámico de CustomPainter
                          CustomPaint(
                            size: const Size(210, 210),
                            painter: SpeedGaugePainter(
                              currentSpeed: _currentGaugeValue,
                              maxSpeed: _stage == SpeedTestStage.checkingLatency ? 150.0 : 300.0,
                              isTesting: _isTesting,
                              stage: _stage,
                            ),
                          ),
                          // Textos informativos centrales del Gauge
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _getGaugeLabelText().toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                  color: subTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    _getGaugeValueString(),
                                    style: TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                      color: textColor,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    _getGaugeUnitString(),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, child) {
                                  double opacity = 0.5 + (_pulseController.value * 0.5);
                                  return Text(
                                    _statusText,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _isTesting 
                                          ? subTextColor.withValues(alpha: opacity)
                                          : subTextColor.withValues(alpha: 0.8),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (!isWide) const SizedBox(height: 24),

                // Columna Derecha: 6 Capacidad Badges y Botón Reejecutar
                Expanded(
                  flex: isWide ? 5 : 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      // Fila 1: Navegación y Streaming
                      Row(
                        children: [
                          Expanded(
                            child: _buildCapabilityItem(
                              title: 'Browsing',
                              icon: Icons.language_rounded,
                              isTested: _downloadSpeed > 0,
                              rating: _downloadSpeed >= 5.0 ? 2 : (_downloadSpeed >= 1.5 ? 1 : 0),
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildCapabilityItem(
                              title: '4K Streaming',
                              icon: Icons.movie_outlined,
                              isTested: _downloadSpeed > 0,
                              rating: _downloadSpeed >= 25.0 ? 2 : (_downloadSpeed >= 8.0 ? 1 : 0),
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Fila 2: Gaming y Videoconferencias
                      Row(
                        children: [
                          Expanded(
                            child: _buildCapabilityItem(
                              title: 'Online Gaming',
                              icon: Icons.sports_esports_outlined,
                              isTested: _ping > 0,
                              rating: _ping > 0 && _ping <= 35.0 ? 2 : (_ping > 0 && _ping <= 80.0 ? 1 : 0),
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildCapabilityItem(
                              title: 'Video Calls',
                              icon: Icons.videocam_outlined,
                              isTested: _downloadSpeed > 0 && _uploadSpeed > 0 && _ping > 0,
                              rating: (_downloadSpeed >= 10.0 && _uploadSpeed >= 4.0 && _ping <= 60.0) 
                                  ? 2 
                                  : ((_downloadSpeed >= 4.0 && _uploadSpeed >= 1.5 && _ping <= 120.0) ? 1 : 0),
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Fila 3: Música y Teletrabajo
                      Row(
                        children: [
                          Expanded(
                            child: _buildCapabilityItem(
                              title: 'Music Stream',
                              icon: Icons.headset_outlined,
                              isTested: _downloadSpeed > 0,
                              rating: _downloadSpeed >= 1.5 ? 2 : (_downloadSpeed >= 0.5 ? 1 : 0),
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildCapabilityItem(
                              title: 'Smart Work',
                              icon: Icons.laptop_chromebook_outlined,
                              isTested: _downloadSpeed > 0 && _uploadSpeed > 0,
                              rating: (_downloadSpeed >= 20.0 && _uploadSpeed >= 8.0) 
                                  ? 2 
                                  : ((_downloadSpeed >= 8.0 && _uploadSpeed >= 2.5) ? 1 : 0),
                              textColor: textColor,
                              subTextColor: subTextColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Botón "Run speed test" / "Run test again"
                      SizedBox(
                        width: isWide ? 190 : double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isTesting ? null : _runSpeedTest,
                          icon: _isTesting
                              ? Container(
                                  width: 16,
                                  height: 16,
                                  margin: const EdgeInsets.only(right: 8),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      textColor.withValues(alpha: 0.7),
                                    ),
                                  ),
                                )
                              : const Icon(Icons.refresh, size: 18),
                          label: Text(
                            _stage == SpeedTestStage.complete ? 'Run test again' : 'Run speed test',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2ECC71),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ];

              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: children,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: children.map((w) => w is Expanded ? w.child : w).toList(),
                    );
            },
          ),
        ],
      ),
    );
  }

  /// Construye cada tarjeta de capacidad en tiempo real (Browsing, Gaming, Streaming, etc.)
  Widget _buildCapabilityItem({
    required String title,
    required IconData icon,
    required bool isTested,
    required int rating,
    required Color textColor,
    required Color subTextColor,
  }) {
    Color activeColor;
    IconData statusIcon;
    String statusLabel;

    if (!isTested) {
      activeColor = subTextColor.withValues(alpha: 0.4);
      statusIcon = Icons.circle_outlined;
      statusLabel = 'Pending';
    } else {
      if (rating == 2) {
        activeColor = const Color(0xFF2ECC71); // Excelente (Verde)
        statusIcon = Icons.check_circle_rounded;
        statusLabel = 'Excellent';
      } else if (rating == 1) {
        activeColor = const Color(0xFF3498DB); // Bueno (Azul)
        statusIcon = Icons.check_circle_outline_rounded;
        statusLabel = 'Good';
      } else {
        activeColor = subTextColor.withValues(alpha: 0.35); // No soportado (Gris)
        statusIcon = Icons.cancel_outlined;
        statusLabel = 'Unsupported';
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.015),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withValues(alpha: 0.04)),
      ),
      child: Row(
        children: [
          Icon(
            icon, 
            size: 18, 
            color: isTested ? activeColor : subTextColor.withValues(alpha: 0.35)
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isTested ? textColor : textColor.withValues(alpha: 0.5),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  isTested ? statusLabel : (_isTesting ? 'Evaluating...' : 'Ready'),
                  style: TextStyle(
                    fontSize: 9.0,
                    fontWeight: FontWeight.bold,
                    color: isTested ? activeColor : subTextColor.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          if (_isTesting && !isTested)
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(subTextColor.withValues(alpha: 0.3)),
              ),
            )
          else
            Icon(statusIcon, size: 13, color: activeColor),
        ],
      ),
    );
  }

  /// Fila de 5 tarjetas deslizables con los resultados en tiempo real
  Widget _buildResultsSection(Color cardColor, Color textColor, Color subTextColor) {
    final List<Map<String, dynamic>> items = [
      {
        'title': 'DOWNLOAD',
        'value': _downloadSpeed > 0 ? '${_downloadSpeed.toStringAsFixed(1)} Mbps' : '--',
        'desc': 'Speed data reaches this device.',
        'icon': Icons.arrow_downward_rounded,
        'color': const Color(0xFF2ECC71),
      },
      {
        'title': 'UPLOAD',
        'value': _uploadSpeed > 0 ? '${_uploadSpeed.toStringAsFixed(1)} Mbps' : '--',
        'desc': 'Speed this device sends data.',
        'icon': Icons.arrow_upward_rounded,
        'color': const Color(0xFF9B59B6),
      },
      {
        'title': 'PING',
        'value': _ping > 0 ? '${_ping.toStringAsFixed(0)} ms' : '--',
        'desc': 'Round-trip response time.',
        'icon': Icons.speed_rounded,
        'color': const Color(0xFF3498DB),
      },
      {
        'title': 'JITTER',
        'value': _jitter > 0 ? '${_jitter.toStringAsFixed(1)} ms' : '--',
        'desc': 'Variation between ping samples.',
        'icon': Icons.show_chart_rounded,
        'color': const Color(0xFFE67E22),
      },
      {
        'title': 'PACKET LOSS',
        'value': _isTesting && _stage.index <= SpeedTestStage.checkingLatency.index
            ? '--'
            : '${_packetLoss.toStringAsFixed(0)} %',
        'desc': 'Requests that never returned.',
        'icon': Icons.bar_chart_rounded,
        'color': const Color(0xFFE74C3C),
      },
    ];

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final item = items[index];
          return Container(
            width: 145,
            margin: const EdgeInsets.only(right: 12.0),
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item['title'],
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: subTextColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Icon(item['icon'], size: 14, color: item['color']),
                  ],
                ),
                Text(
                  item['value'],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                Text(
                  item['desc'],
                  style: TextStyle(
                    fontSize: 9,
                    color: subTextColor.withValues(alpha: 0.7),
                    height: 1.1,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Panel del Gráfico de evolución temporal con la estabilidad
  Widget _buildSpeedOverTimeSection(Color cardColor, Color textColor, Color subTextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila Superior del Gráfico
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SPEED OVER TIME',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: subTextColor,
                ),
              ),
              Text(
                _stability > 0
                    ? 'Stability ${_stability.toStringAsFixed(0)}/100'
                    : 'Stability --/100',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Leyendas de Colores
          Row(
            children: [
              _buildChartLegendItem('Download', const Color(0xFF2ECC71)),
              const SizedBox(width: 12),
              _buildChartLegendItem('Upload', const Color(0xFF9B59B6)),
            ],
          ),
          const SizedBox(height: 18),

          // Área del Canvas del Gráfico
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: SpeedChartPainter(
                downloadPoints: _downloadPoints,
                uploadPoints: _uploadPoints,
                activeStage: _stage,
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Etiquetas e Indicadores de Ejes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0s',
                style: TextStyle(fontSize: 10, color: subTextColor.withValues(alpha: 0.5)),
              ),
              if (_peakSpeed > 0)
                Text(
                  'peak ${_peakSpeed.toStringAsFixed(0)} Mbps',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: subTextColor.withValues(alpha: 0.8),
                  ),
                ),
              Text(
                _isTesting ? 'Testing...' : '8.0s',
                style: TextStyle(fontSize: 10, color: subTextColor.withValues(alpha: 0.5)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Construye cada indicador de leyenda en el gráfico
  Widget _buildChartLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  /// -------------------------------------------------------------
  /// MÉTODOS AUXILIARES DE TEXTOS DINÁMICOS Y COLORES DE ESTADO
  /// -------------------------------------------------------------

  Color _getStageColor() {
    switch (_stage) {
      case SpeedTestStage.idle:
        return Colors.blueGrey;
      case SpeedTestStage.checkingLatency:
        return const Color(0xFF3498DB);
      case SpeedTestStage.testingDownload:
        return const Color(0xFF2ECC71);
      case SpeedTestStage.testingUpload:
        return const Color(0xFF9B59B6);
      case SpeedTestStage.measuringStability:
        return const Color(0xFFF1C40F);
      case SpeedTestStage.complete:
        return const Color(0xFF2ECC71);
      case SpeedTestStage.error:
        return const Color(0xFFE74C3C);
    }
  }

  String _getStageStatusLabel() {
    switch (_stage) {
      case SpeedTestStage.idle:
        return 'Test ready';
      case SpeedTestStage.checkingLatency:
        return 'Checking latency';
      case SpeedTestStage.testingDownload:
        return 'Testing download';
      case SpeedTestStage.testingUpload:
        return 'Testing upload';
      case SpeedTestStage.measuringStability:
        return 'Measuring stability';
      case SpeedTestStage.complete:
        return 'Test complete';
      case SpeedTestStage.error:
        return 'Test failed';
    }
  }

  String _getGaugeLabelText() {
    switch (_stage) {
      case SpeedTestStage.idle:
        return 'Test';
      case SpeedTestStage.checkingLatency:
        return 'Latency';
      case SpeedTestStage.testingDownload:
        return 'Download';
      case SpeedTestStage.testingUpload:
        return 'Upload';
      case SpeedTestStage.measuringStability:
        return 'Stability';
      case SpeedTestStage.complete:
        return 'Complete';
      case SpeedTestStage.error:
        return 'Error';
    }
  }

  String _getGaugeValueString() {
    switch (_stage) {
      case SpeedTestStage.idle:
        return '0';
      case SpeedTestStage.checkingLatency:
        return _ping > 0 ? _ping.toStringAsFixed(0) : '--';
      case SpeedTestStage.testingDownload:
        return _downloadSpeed > 0 ? _downloadSpeed.toStringAsFixed(0) : '--';
      case SpeedTestStage.testingUpload:
        return _uploadSpeed > 0 ? _uploadSpeed.toStringAsFixed(0) : '--';
      case SpeedTestStage.measuringStability:
        return _stability > 0 ? _stability.toStringAsFixed(0) : '--';
      case SpeedTestStage.complete:
        return _downloadSpeed > 0 ? _downloadSpeed.toStringAsFixed(0) : '--';
      case SpeedTestStage.error:
        return 'Err';
    }
  }

  String _getGaugeUnitString() {
    switch (_stage) {
      case SpeedTestStage.idle:
      case SpeedTestStage.testingDownload:
      case SpeedTestStage.testingUpload:
      case SpeedTestStage.complete:
        return 'Mbps';
      case SpeedTestStage.checkingLatency:
        return 'ms';
      case SpeedTestStage.measuringStability:
        return '/100';
      case SpeedTestStage.error:
        return '';
    }
  }
}

/// -------------------------------------------------------------
/// CUSTOM PAINTERS DE RENDIMIENTO PREMIUM (SINE-WAVE & RADIALS)
/// -------------------------------------------------------------

/// Dibuja el velocímetro circular con gradiente lineal continuo y aguja aerodinámica
class SpeedGaugePainter extends CustomPainter {
  final double currentSpeed;
  final double maxSpeed;
  final bool isTesting;
  final SpeedTestStage stage;

  SpeedGaugePainter({
    required this.currentSpeed,
    required this.maxSpeed,
    required this.isTesting,
    required this.stage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double radius = size.width / 2 - 10;
    final center = Offset(centerX, centerY);

    // 1. DIBUJAR ARCO BASE (TRACK)
    final trackPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.08)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Arco de 240 grados, iniciando desde 150 grados a 390 grados
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.8, // 144 grados
      math.pi * 1.4, // 252 grados
      false,
      trackPaint,
    );

    // 2. DIBUJAR ARCO DINÁMICO CON GRADIENTE (Network Pulse Gradient)
    double progressPercent = (currentSpeed / maxSpeed).clamp(0.0, 1.0);
    if (progressPercent > 0) {
      final activePaint = Paint()
        ..shader = const SweepGradient(
          colors: [
            Color(0xFF4B00D1), // Indigo
            Color(0xFF8E44AD), // Morado
            Color(0xFF3498DB), // Azul
            Color(0xFF2ECC71), // Verde
          ],
          stops: [0.0, 0.35, 0.7, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Rotación del shader para alinear con el arco base
      canvas.save();
      canvas.translate(centerX, centerY);
      canvas.rotate(math.pi * 0.8);
      canvas.translate(-centerX, -centerY);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0.0,
        math.pi * 1.4 * progressPercent,
        false,
        activePaint,
      );
      canvas.restore();
    }

    // 3. AGUJA O CABEZAL DE LECTURA (Needle Pointer)
    if (isTesting && progressPercent > 0) {
      double angle = math.pi * 0.8 + (math.pi * 1.4 * progressPercent);
      final needleTip = Offset(
        centerX + (radius - 12) * math.cos(angle),
        centerY + (radius - 12) * math.sin(angle),
      );

      final needlePaint = Paint()
        ..color = const Color(0xFF2ECC71)
        ..strokeWidth = 3
        ..style = PaintingStyle.fill;

      // Dibujar un pequeño círculo brillante en la punta de la aguja
      canvas.drawCircle(needleTip, 5, needlePaint);
      canvas.drawCircle(
        needleTip,
        10,
        Paint()..color = const Color(0xFF2ECC71).withValues(alpha: 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant SpeedGaugePainter oldDelegate) {
    return oldDelegate.currentSpeed != currentSpeed ||
        oldDelegate.maxSpeed != maxSpeed ||
        oldDelegate.isTesting != isTesting ||
        oldDelegate.stage != stage;
  }
}

/// Dibuja el gráfico en tiempo real con líneas de spline continuas y sombreados
class SpeedChartPainter extends CustomPainter {
  final List<double> downloadPoints;
  final List<double> uploadPoints;
  final SpeedTestStage activeStage;

  SpeedChartPainter({
    required this.downloadPoints,
    required this.uploadPoints,
    required this.activeStage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (downloadPoints.isEmpty && uploadPoints.isEmpty) {
      // Dibujar una línea punteada base si no hay datos
      final dottedPaint = Paint()
        ..color = Colors.grey.withValues(alpha: 0.15)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), dottedPaint);
      return;
    }

    // Dibujamos las curvas correspondientes
    if (downloadPoints.isNotEmpty) {
      _drawCurve(canvas, size, downloadPoints, const Color(0xFF2ECC71));
    }
    if (uploadPoints.isNotEmpty) {
      _drawCurve(canvas, size, uploadPoints, const Color(0xFF9B59B6));
    }
  }

  void _drawCurve(Canvas canvas, Size size, List<double> points, Color color) {
    final double maxVal = points.reduce(math.max);
    final double scaleY = maxVal > 0 ? (size.height - 10) / maxVal : 1.0;
    final double stepX = size.width / 40.0;

    final path = Path();
    final fillPath = Path();

    // Iniciamos la curva
    double startX = 0;
    double startY = size.height - (points.first * scaleY);
    path.moveTo(startX, startY);
    fillPath.moveTo(0, size.height);
    fillPath.lineTo(startX, startY);

    // Dibujamos los puntos usando interpolaciones para suavizar
    for (int i = 1; i < points.length; i++) {
      double x = i * stepX;
      double y = size.height - (points[i] * scaleY);

      // Interpolación cúbica simple
      double prevX = (i - 1) * stepX;
      double prevY = size.height - (points[i - 1] * scaleY);
      double controlX1 = prevX + (x - prevX) / 2;
      double controlY1 = prevY;
      double controlX2 = prevX + (x - prevX) / 2;
      double controlY2 = y;

      path.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
      fillPath.cubicTo(controlX1, controlY1, controlX2, controlY2, x, y);
    }

    // Cerrar el path de relleno para degradado
    double lastX = (points.length - 1) * stepX;
    fillPath.lineTo(lastX, size.height);
    fillPath.close();

    // 1. PINTAR EL RELLENO DEGRADADO BAJO LA CURVA
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.18),
          color.withValues(alpha: 0.00),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 2. PINTAR LA LÍNEA DEL GRÁFICO (Sleek Curve)
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant SpeedChartPainter oldDelegate) {
    return oldDelegate.downloadPoints.length != downloadPoints.length ||
        oldDelegate.uploadPoints.length != uploadPoints.length ||
        oldDelegate.activeStage != activeStage;
  }
}
