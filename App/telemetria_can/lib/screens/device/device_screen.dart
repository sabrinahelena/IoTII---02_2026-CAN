import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/device_time.dart';
import '../../providers/telemetry_provider.dart';

/// Status do dispositivo leitor CAN (ESP32 + MCP2515).
///
/// O Wi-Fi do ESP32 é configurado direto no firmware (secrets.h), então o
/// app não envia rede/senha pro dispositivo — só mostra se ele está
/// mandando dados pro Firebase.
class DeviceScreen extends StatelessWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final telemetry = context.watch<TelemetryProvider>();
    final data = telemetry.current;
    final online = telemetry.isDeviceOnline;

    final String statusText;
    final Color statusColor;
    final IconData statusIcon;
    if (telemetry.deviceId == null) {
      statusText = 'Nenhum dispositivo vinculado';
      statusColor = AppColors.textLight;
      statusIcon = Icons.link_off;
    } else if (telemetry.hasLoadError) {
      statusText = 'Erro ao ler os dados';
      statusColor = AppColors.danger;
      statusIcon = Icons.error_outline;
    } else if (data == null) {
      statusText = 'Aguardando primeira leitura';
      statusColor = AppColors.textLight;
      statusIcon = Icons.hourglass_empty;
    } else if (online) {
      statusText = 'Online';
      statusColor = AppColors.success;
      statusIcon = Icons.wifi_tethering;
    } else {
      statusText = 'Offline';
      statusColor = AppColors.warning;
      statusIcon = Icons.wifi_tethering_off;
    }

    final ts = data?.timestamp;
    final lastReading = data == null
        ? '—'
        : ts == null
            ? 'Horário inválido (relógio do dispositivo não sincronizado)'
            : DateFormat('dd/MM/yyyy HH:mm:ss').format(toDeviceTime(ts));

    return Scaffold(
      appBar: AppBar(title: const Text('Dispositivo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: statusColor.withOpacity(0.12),
                    child: Icon(statusIcon, size: 32, color: statusColor),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    statusText,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                  const SizedBox(height: 4),
                  const Text('Leitor CAN (ESP32)', style: TextStyle(color: AppColors.textLight)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.developer_board_outlined,
                  label: 'ID do dispositivo',
                  value: telemetry.deviceId ?? 'Cadastre no Perfil, junto com o veículo',
                ),
                const Divider(height: 1),
                _InfoRow(icon: Icons.schedule, label: 'Última leitura', value: lastReading),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.timer_outlined,
                  label: 'Considerado offline após',
                  value: '${TelemetryProvider.offlineAfter.inSeconds} s sem novas leituras',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Configuração do dispositivo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                _InfoRow(icon: Icons.memory, label: 'Hardware', value: 'ESP32 + MCP2515'),
                Divider(height: 1),
                _InfoRow(icon: Icons.cable, label: 'Rede CAN', value: '50 kbit/s'),
                Divider(height: 1),
                _InfoRow(
                  icon: Icons.cloud_upload_outlined,
                  label: 'Envio ao Firebase',
                  value: 'Média a cada 30 s e na hora em que o motor muda de estado',
                ),
                Divider(height: 1),
                _InfoRow(icon: Icons.wifi, label: 'Wi-Fi', value: 'Configurado no firmware do dispositivo'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 13)),
      subtitle: Text(
        value,
        style: const TextStyle(color: AppColors.textDark, fontSize: 15, fontWeight: FontWeight.w500),
      ),
    );
  }
}
