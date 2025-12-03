import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../bloc/connection_bloc.dart';
import '../../bloc/connection_state.dart' as connection_state;
import '../../bloc/traffic_bloc.dart';
import '../../bloc/traffic_event.dart';
import '../../bloc/traffic_state.dart';

class DataUsageBarChart extends StatefulWidget {
  final String customerId;

  const DataUsageBarChart({required this.customerId, super.key});

  @override
  State<DataUsageBarChart> createState() => _DataUsageBarChartState();
}

class _DataUsageBarChartState extends State<DataUsageBarChart> {
  String? _serialNumber; // ✅ NUEVO: Para almacenar el serialNumber
  bool _initialLoadDone = false; // ✅ NUEVO: Para controlar la carga inicial

  @override
  void initState() {
    super.initState();
    // ✅ Verificar si ConnectionBloc ya tiene el serialNumber
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final connectionState = context.read<ConnectionBloc>().state;
      if (connectionState is connection_state.ConnectionLoaded &&
          connectionState.gatewayInfo.serialNumber != null &&
          !_initialLoadDone) {
        AppLogger.navInfo(
          '🔄 [BAR CHART] initState: ConnectionBloc ya tiene serialNumber: ${connectionState.gatewayInfo.serialNumber}',
        );
        _serialNumber = connectionState.gatewayInfo.serialNumber;
        _initialLoadDone = true;
        _loadTrafficData(serialNumber: _serialNumber);
      }
    });
  }

  void _loadTrafficData({String? serialNumber}) {
    // Calcular fechas para los últimos 3 meses no contando el mes actual
    final now = DateTime.now();
    final pastMonth = DateTime(now.year, now.month - 1, now.day);
    final endDate = DateFormat('yyyy-MM-dd').format(pastMonth);

    // Fecha de inicio: 3 meses atrás
    final startDate = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime(now.year, now.month - 3, now.day));

    // Usar el TrafficBloc global
    final bloc = context.read<TrafficBloc>();
    bloc.add(
      GetTrafficInformationEvent(
        customerId: widget.customerId,
        startDate: startDate,
        endDate: endDate,
        serialNumber: serialNumber ?? _serialNumber, // ✅ NUEVO: Pasar serialNumber
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectionBloc, connection_state.ConnectionState>(
      listener: (context, state) {
        // ✅ NUEVO: Cuando se cargue la información de conexión con serialNumber,
        // cargar los datos de tráfico con fallback
        if (state is connection_state.ConnectionLoaded && 
            state.gatewayInfo.serialNumber != null &&
            !_initialLoadDone) {
          AppLogger.navInfo(
            '🔄 [BAR CHART] ConnectionLoaded: Cargando datos de tráfico con serialNumber: ${state.gatewayInfo.serialNumber}',
          );
          _serialNumber = state.gatewayInfo.serialNumber;
          _initialLoadDone = true; // Marcar que ya se hizo la carga inicial
          _loadTrafficData(serialNumber: _serialNumber);
        }
      },
      child: BlocBuilder<TrafficBloc, TrafficState>(
        builder: (context, state) {
        if (state is TrafficLoading) {
          return const Center(child: LoadingView());
        } else if (state is TrafficLoaded) {
          final trafficData = state.trafficData;

          // Log para depuración
          AppLogger.navInfo(
            '[DEBUG] 🔍 DataUsageBarChart: Datos recibidos: ${trafficData.length} registros',
          );
          for (final data in trafficData) {
            AppLogger.navInfo(
              '[DEBUG] 🔍 DataUsageBarChart: Mes: ${data.month}, Download: ${data.downloadGB} GB, Upload: ${data.uploadGB} GB',
            );
          }

          // Si no hay datos, mostrar mensaje más informativo
          if (trafficData.isEmpty) {
            AppLogger.navInfo(
              '[DEBUG] ⚠️ DataUsageBarChart: No hay datos de tráfico disponibles',
            );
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
                    ).translate('dataUsageChart.noDataAvailable'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context).translate(
                      'dataUsageChart.noDataAvailableReasonLast3Months',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadTrafficData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.getPrimaryColor(context),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).translate('dataUsageChart.retry'),
                    ),
                  ),
                ],
              ),
            );
          }

          // Encontrar el valor máximo para normalizar las barras
          double maxDownload = 0;
          double maxUpload = 0;

          for (final data in trafficData) {
            if (data.downloadGB > maxDownload) maxDownload = data.downloadGB;
            if (data.uploadGB > maxUpload) maxUpload = data.uploadGB;
          }

          // Usar el máximo entre download y upload para normalizar
          final maxValue = maxDownload > maxUpload ? maxDownload : maxUpload;

          // Calcular totales para mostrar en la leyenda
          double totalDownload = 0;
          double totalUpload = 0;
          for (final data in trafficData) {
            totalDownload += data.downloadGB;
            totalUpload += data.uploadGB;
          }

          AppLogger.navInfo(
            '[DEBUG] 📈 DataUsageBarChart: Totales - Download: ${totalDownload.toStringAsFixed(2)} GB, Upload: ${totalUpload.toStringAsFixed(2)} GB',
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Download info
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppTheme.getSuccessColor(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('dataUsageChart.download'),
                          style: TextStyle(
                            color: AppTheme.getSuccessColor(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    // Upload info
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppTheme.getSecondaryColor(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('dataUsageChart.upload'),
                          style: TextStyle(
                            color: AppTheme.getSecondaryColor(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Envolver en RepaintBoundary para optimizar el rendimiento
              RepaintBoundary(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: trafficData.map((data) {
                    // Normalizar valores para la visualización
                    final downloadRatio = maxValue > 0
                        ? data.downloadGB / maxValue
                        : 0.0;
                    final uploadRatio = maxValue > 0
                        ? data.uploadGB / maxValue
                        : 0.0;

                    // Log para depuración de ratios
                    AppLogger.navInfo(
                      '[DEBUG] 📊 Bar para ${data.month}: downloadRatio=$downloadRatio, uploadRatio=$uploadRatio, maxValue=$maxValue',
                    );

                    // Formatear texto para mostrar GB con 1 decimal
                    final downloadText =
                        '${data.downloadGB.toStringAsFixed(1)} GB';
                    final uploadText = '${data.uploadGB.toStringAsFixed(1)} GB';

                    return _bar(
                      data.month,
                      downloadRatio,
                      uploadRatio,
                      downloadText,
                      uploadText,
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        } else if (state is TrafficError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: AppTheme.getErrorColor(context),
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)
                      .translate('dataUsageChart.error')
                      .replaceAll('{message}', state.message),
                  style: TextStyle(
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadTrafficData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.getSecondaryBackgroundColor(
                      context,
                    ),
                    foregroundColor: AppTheme.getPrimaryTextColor(context),
                  ),
                  child: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('dataUsageChart.retry'),
                  ),
                ),
              ],
            ),
          );
        } else {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 48,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('dataUsageChart.noData'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ],
            ),
          );
        }
      },
      ), // Cierre del BlocBuilder
    ); // Cierre del BlocListener
  }

  Widget _bar(
    String month,
    double download,
    double upload,
    String dText,
    String uText,
  ) {
    // Log para depuración de las alturas de las barras
    AppLogger.navInfo(
      '[DEBUG] 📏 Altura de barras para $month: download=${70 * download}, upload=${70 * upload}',
    );

    // Altura mínima para barras muy pequeñas pero no cero
    const double minHeight = 8.0;
    const double maxHeight = 100.0; // Altura máxima reducida para las barras
    final double downloadHeight = download > 0
        ? max(min(70 * download, maxHeight), minHeight)
        : 0;
    final double uploadHeight = upload > 0
        ? max(min(70 * upload, maxHeight), minHeight)
        : 0;

    return Column(
      children: [
        // Etiquetas encima de las barras (como en la imagen 2)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Etiqueta de descarga
            Container(
              width: 40,
              alignment: Alignment.center,
              child: Text(
                dText,
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.getSuccessColor(context),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            // Etiqueta de subida
            Container(
              width: 40,
              alignment: Alignment.center,
              child: Text(
                uText,
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.getSecondaryColor(context),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        // Barras
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Barra de descarga
            Container(
              width: 25,
              height: downloadHeight,
              decoration: BoxDecoration(
                color: AppTheme.getSuccessColor(context),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 8),
            // Barra de subida
            Container(
              width: 25,
              height: uploadHeight,
              decoration: BoxDecoration(
                color: AppTheme.getSecondaryColor(context),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Mes
        Text(
          month,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
      ],
    );
  }
}
