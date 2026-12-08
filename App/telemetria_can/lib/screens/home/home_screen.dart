import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/device_time.dart';
import '../../data/models/vehicle_snapshot_model.dart';
import '../../providers/telemetry_provider.dart';
import '../../providers/vehicle_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    // O veículo é carregado pelo VehicleProvider quando alguém faz login.
    final vehicles = context.watch<VehicleProvider>();
    final vehicle = vehicles.selectedVehicle;
    final telemetry = context.watch<TelemetryProvider>();
    final data = telemetry.current;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          vehicle != null ? '${vehicle.brand} ${vehicle.model}' : 'Meu veículo',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Média dos últimos 30 s, enviada pelo dispositivo',
          style: TextStyle(color: AppColors.textLight),
        ),
        const SizedBox(height: 16),
        _ConnectionBanner(
          hasDevice: telemetry.deviceId != null,
          hasVehicle: vehicle != null,
          vehicleError: vehicles.hasLoadError,
          loading: vehicles.isLoading || telemetry.isLoading,
          data: data,
          online: telemetry.isDeviceOnline,
          hasError: telemetry.hasLoadError,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _GaugeCard(
                icon: Icons.speed,
                label: 'RPM',
                value: data?.rpm,
                maxValue: 7000,
                unit: '',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GaugeCard(
                icon: Icons.thermostat,
                label: 'Temp. motor',
                value: data?.tempArrefC,
                maxValue: 130,
                unit: '°C',
                danger: (data?.tempArrefC ?? 0) > 105,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.directions_car_filled,
          label: 'Velocidade',
          value: data == null ? '—' : '${data.velocidadeKmh} km/h',
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.settings_suggest_outlined,
          label: 'Status do motor',
          value: data?.status.label ?? '—',
          valueColor: data?.status == EngineStatus.emFuncionamento ? AppColors.success : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _InfoCard(
                icon: data?.ignicao == false ? Icons.power_off : Icons.power_settings_new,
                label: 'Ignição',
                value: data == null ? '—' : (data.ignicao ? 'Ligada' : 'Desligada'),
                valueColor: data?.ignicao == true ? AppColors.success : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InfoCard(
                icon: Icons.stop_circle_outlined,
                label: 'Freio',
                value: data == null ? '—' : (data.freio ? 'Acionado' : 'Solto'),
                valueColor: data?.freio == true ? AppColors.warning : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _FuelCard(percent: data?.combustivelPct),
      ],
    );
  }
}

/// Avisa quando não há dados ou quando os dados mostrados são antigos.
class _ConnectionBanner extends StatelessWidget {
  final bool hasDevice;
  final bool hasVehicle;
  final bool vehicleError;
  final bool loading;
  final VehicleSnapshotModel? data;
  final bool online;
  final bool hasError;

  const _ConnectionBanner({
    required this.hasDevice,
    required this.hasVehicle,
    required this.vehicleError,
    required this.loading,
    required this.data,
    required this.online,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String text;
    final Color color;

    if (vehicleError && !hasVehicle) {
      icon = Icons.error_outline;
      text = 'Não foi possível carregar o seu veículo. Abra o Perfil para tentar de novo.';
      color = AppColors.danger;
    } else if (loading && !hasDevice) {
      icon = Icons.hourglass_empty;
      text = 'Carregando o seu veículo...';
      color = AppColors.textLight;
    } else if (!hasDevice) {
      icon = Icons.link_off;
      text = hasVehicle
          ? 'O ID do dispositivo do veículo é inválido. Corrija no Perfil.'
          : 'Cadastre seu veículo no Perfil, com o ID do dispositivo (ESP32), para ver os dados.';
      color = AppColors.warning;
    } else if (hasError) {
      icon = Icons.error_outline;
      text = 'Não foi possível ler os dados do dispositivo. Tentando novamente...';
      color = AppColors.danger;
    } else if (loading) {
      icon = Icons.hourglass_empty;
      text = 'Carregando dados do dispositivo...';
      color = AppColors.textLight;
    } else if (data == null) {
      icon = Icons.hourglass_empty;
      text = 'Nenhum dado desse dispositivo ainda. Confira o ID no Perfil.';
      color = AppColors.textLight;
    } else if (online) {
      icon = Icons.wifi_tethering;
      text = 'Dispositivo online';
      color = AppColors.success;
    } else {
      final ts = data!.timestamp;
      icon = Icons.wifi_tethering_off;
      text = ts == null
          ? 'Dispositivo offline. Horário da última leitura desconhecido.'
          : 'Dispositivo offline. Última leitura em '
              '${DateFormat('dd/MM/yyyy HH:mm:ss').format(toDeviceTime(ts))}.';
      color = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: color))),
        ],
      ),
    );
  }
}

class _GaugeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? value;
  final double maxValue;
  final String unit;
  final bool danger;

  const _GaugeCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.maxValue,
    required this.unit,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: AppColors.textLight),
                const SizedBox(width: 4),
                Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 90,
                  height: 90,
                  child: CircularProgressIndicator(
                    value: ((value ?? 0) / maxValue).clamp(0, 1),
                    strokeWidth: 8,
                    backgroundColor: AppColors.background,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                Text(value == null ? '—' : '$value$unit',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AppColors.textLight)),
                  Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: valueColor ?? AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FuelCard extends StatelessWidget {
  final int? percent;

  const _FuelCard({required this.percent});

  @override
  Widget build(BuildContext context) {
    final low = percent != null && percent! <= 15;
    final color = low ? AppColors.danger : AppColors.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: const Icon(Icons.local_gas_station_outlined, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Combustível', style: TextStyle(color: AppColors.textLight)),
                ),
                Text(
                  percent == null ? '—' : '$percent%',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: low ? color : AppColors.textDark),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (percent ?? 0) / 100,
                minHeight: 8,
                backgroundColor: AppColors.background,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
