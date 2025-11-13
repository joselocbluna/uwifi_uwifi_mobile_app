import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:uwifiapp/core/presentation/widgets/loading_view.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';

import '../../../../../core/utils/app_localizations.dart';
import '../../../domain/entities/gateway_info.dart';
import '../../bloc/connection_bloc.dart';
import '../../bloc/connection_state.dart' as connection_state;

class ConnectedDevicesCard extends StatefulWidget {
  const ConnectedDevicesCard({super.key});

  @override
  State<ConnectedDevicesCard> createState() => _ConnectedDevicesCardState();
}

class _ConnectedDevicesCardState extends State<ConnectedDevicesCard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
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
      child: BlocBuilder<ConnectionBloc, connection_state.ConnectionState>(
        builder: (context, state) {
          if (state is connection_state.ConnectionLoading) {
            return const _LoadingView();
          } else if (state is connection_state.ConnectionLoaded) {
            return _buildContent(state.gatewayInfo);
          } else if (state is connection_state.ConnectionError) {
            return _ErrorView(message: state.message);
          }
          return const _EmptyView();
        },
      ),
    );
  }

  Widget _buildContent(GatewayInfo gatewayInfo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.devices,
              color: AppTheme.getPrimaryTextColor(context),
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context).translate('connectedDevices.title'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context)
                  .translate('connectedDevices.connectedDevices')
                  .replaceAll(
                    '{count}',
                    '${gatewayInfo.devices24G.length + gatewayInfo.devices5G.length}',
                  ),
              style: TextStyle(
                color: AppTheme.getPrimaryTextColor(context),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TabBar(
          controller: _tabController,
          labelColor: AppTheme.getPrimaryColor(context),
          unselectedLabelColor: AppTheme.getPrimaryTextColor(context),
          indicatorColor: AppTheme.getPrimaryColor(context),
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryColor(context),
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: '2.4 GHz'),
            Tab(text: '5 GHz'),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 150, // Altura reducida para el contenido de las pestañas
          child: TabBarView(
            controller: _tabController,
            children: [
              // Pestaña 2.4 GHz
              _DevicesTabContent(
                devices: gatewayInfo.devices24G,
                networkName: gatewayInfo.wifi24GName,
              ),
              // Pestaña 5 GHz
              _DevicesTabContent(
                devices: gatewayInfo.devices5G,
                networkName: gatewayInfo.wifi5GName,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DevicesTabContent extends StatelessWidget {
  final List<ConnectedDevice> devices;
  final String networkName;

  const _DevicesTabContent({required this.devices, required this.networkName});

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 60,
              width: 60,
              child: Lottie.asset(
                'assets/animations/lotties/no_connected_devices.json',
                repeat: true,
                animate: true,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)
                  .translate('connectedDevices.noDevicesConnected')
                  .replaceAll('{network}', networkName),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.getPrimaryTextColor(context)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: devices.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        final device = devices[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.devices, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      device.name ??
                          AppLocalizations.of(
                            context,
                          ).translate('connectedDevices.unknownDevice'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'MAC: ${device.macAddress ?? 'N/A'} | IP: ${device.ipAddress ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.getPrimaryTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.devices, size: 18),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context).translate('connectedDevices.title'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: LoadingView(
            size: 50,
            message: AppLocalizations.of(context).translate('loading.title'),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.devices, size: 18),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context).translate('connectedDevices.title'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            AppLocalizations.of(context)
                .translate('connectedDevices.error')
                .replaceAll('{message}', message),
            style: TextStyle(
              color: AppTheme.getErrorColor(context),
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.devices, size: 18),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context).translate('connectedDevices.title'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            AppLocalizations.of(
              context,
            ).translate('connectedDevices.noInformation'),
            style: TextStyle(
              color: AppTheme.getInfoColor(context),
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
