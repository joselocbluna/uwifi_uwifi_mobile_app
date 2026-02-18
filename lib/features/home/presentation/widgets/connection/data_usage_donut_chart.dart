import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';
import 'package:uwifiapp/core/utils/app_localizations.dart';
import 'package:uwifiapp/core/utils/responsive_font_sizes_screen.dart';

import '../../bloc/data_usage_bloc.dart';
import '../../bloc/data_usage_event.dart';
import '../../bloc/data_usage_state.dart';

/// Painter personalizado para dibujar el gráfico de donut con dos secciones
class DonutChartPainter extends CustomPainter {
  final double downloadPercentage;
  final double uploadPercentage;
  final Color downloadColor;
  final Color uploadColor;

  DonutChartPainter({
    required this.downloadPercentage,
    required this.uploadPercentage,
    required this.downloadColor,
    required this.uploadColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;
    const startAngle = -pi / 2; // Comenzar desde arriba (90 grados)

    // Grosor del anillo
    const strokeWidth = 20.0;

    // Crear un rectángulo para contener el círculo
    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );

    // Dibujar el arco de descarga (verde)
    final downloadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = downloadColor;

    // Dibujar el arco de subida (morado)
    final uploadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = uploadColor;

    // Calcular ángulos
    final downloadSweepAngle = 2 * pi * downloadPercentage;
    final uploadSweepAngle = 2 * pi * uploadPercentage;

    // Dibujar arcos
    canvas.drawArc(rect, startAngle, downloadSweepAngle, false, downloadPaint);
    canvas.drawArc(
      rect,
      startAngle + downloadSweepAngle,
      uploadSweepAngle,
      false,
      uploadPaint,
    );
  }

  @override
  bool shouldRepaint(DonutChartPainter oldDelegate) {
    return oldDelegate.downloadPercentage != downloadPercentage ||
        oldDelegate.uploadPercentage != uploadPercentage ||
        oldDelegate.downloadColor != downloadColor ||
        oldDelegate.uploadColor != uploadColor;
  }
}

class DataUsageDonutChart extends StatelessWidget {
  const DataUsageDonutChart({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataUsageBloc, DataUsageState>(
      builder: (context, state) {
        if (state is DataUsageLoading) {
          return const Center(child: LoadingView());
        } else if (state is DataUsageLoaded) {
          // Convertir bytes a GB para mostrar
          final downloadGB = state.dataUsage.monthlyRx / (1024 * 1024 * 1024);
          final uploadGB = state.dataUsage.monthlyTx / (1024 * 1024 * 1024);
          final totalGB = state.dataUsage.monthlyTotal / (1024 * 1024 * 1024);

          // Calcular porcentajes
          final downloadPercentage =
              state.dataUsage.monthlyRx / state.dataUsage.monthlyTotal;
          final uploadPercentage =
              state.dataUsage.monthlyTx / state.dataUsage.monthlyTotal;

          // Colores para el gráfico
          final downloadColor = AppTheme.getSuccessColor(context);
          final uploadColor = AppTheme.getSecondaryColor(context);

          return Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    'Total Used: ${totalGB.toStringAsFixed(1)} GB',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Usar RepaintBoundary para optimizar el rendimiento
                  RepaintBoundary(
                    child: SizedBox(
                      height: 190,
                      width: 189,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Donut chart
                          CustomPaint(
                            size: const Size(190, 190),
                            painter: DonutChartPainter(
                              downloadPercentage: downloadPercentage,
                              uploadPercentage: uploadPercentage,
                              downloadColor: downloadColor,
                              uploadColor: uploadColor,
                            ),
                          ),
                          // Textos centrales
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Porcentaje de descarga
                                Text(
                                  '${downloadGB.toStringAsFixed(1)} GB',
                                  style: TextStyle(
                                    color: downloadColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: responsiveFontSizesScreen
                                        .bodyMedium(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                Text(
                                  'Download',
                                  style: TextStyle(
                                    fontSize: responsiveFontSizesScreen
                                        .bodySmall(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                const SizedBox(height: 4),
                                // Porcentaje de subida
                                Text(
                                  '${uploadGB.toStringAsFixed(1)} GB',
                                  style: TextStyle(
                                    color: uploadColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: responsiveFontSizesScreen
                                        .bodyMedium(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                Text(
                                  'Upload',
                                  style: TextStyle(
                                    fontSize: responsiveFontSizesScreen
                                        .bodySmall(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ],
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
        } else if (state is DataUsageError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.getSecondaryTextColor(context),
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('connectionDetails.noDataAvailable'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).translate(
                    'connectionDetails.noDataAvailableReasonThisMonth',
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.getSecondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Intentar cargar los datos nuevamente
                    context.read<DataUsageBloc>().add(
                      const GetDataUsageEvent(customerId: 'customer_id'),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getPrimaryColor(context),
                    foregroundColor: AppTheme.getInfoColor(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('connectionDetails.retry'),
                  ),
                ),
              ],
            ),
          );
        } else {
          // Estado inicial o desconocido
          return Center(
            child: Text(
              AppLocalizations.of(
                context,
              ).translate('connectionDetails.noDataAvailable'),
              style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
            ),
          );
        }
      },
    );
  }
}
