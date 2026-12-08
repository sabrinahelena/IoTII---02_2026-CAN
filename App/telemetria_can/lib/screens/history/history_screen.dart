import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/device_time.dart';
import '../../data/models/daily_summary_model.dart';
import '../../providers/settings_provider.dart';
import '../../providers/telemetry_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _selectedDay = deviceToday();
  late Future<DailySummaryModel> _summary;

  @override
  void initState() {
    super.initState();
    _summary = _loadSummary();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().loadSettings();
    });
  }

  Future<DailySummaryModel> _loadSummary() {
    return context.read<TelemetryProvider>().dailySummary(_selectedDay);
  }

  Future<void> _refresh() async {
    final summary = _loadSummary();
    setState(() => _summary = summary);
    await summary;
  }

  Future<void> _pickDate() async {
    final today = deviceToday();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
    );
    if (picked != null) {
      setState(() {
        _selectedDay = picked;
        _summary = _loadSummary();
      });
    }
  }

  Future<void> _editSpeedLimit() async {
    final settings = context.read<SettingsProvider>();
    final controller = TextEditingController(text: '${settings.speedLimit}');

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limite de velocidade'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'km/h'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (result != null) {
      await settings.setSpeedLimit(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final hasDevice = context.watch<TelemetryProvider>().deviceId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today_outlined), onPressed: _pickDate),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Limite de velocidade
            Card(
              child: ListTile(
                leading: const Icon(Icons.speed, color: AppColors.primary),
                title: const Text('Limite de velocidade'),
                subtitle: Text('${settings.speedLimit} km/h'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: _editSpeedLimit,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              DateFormat('dd/MM/yyyy').format(_selectedDay),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            FutureBuilder<DailySummaryModel>(
              future: _summary,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return const _Message('Não foi possível carregar os dados. Puxe a tela para baixo para tentar de novo.');
                }
                if (!hasDevice) {
                  return const _Message('Cadastre seu veículo no Perfil, com o ID do dispositivo (ESP32), para ver o histórico.');
                }
                return _DayHistory(summary: snapshot.data!, speedLimit: settings.speedLimit);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DayHistory extends StatelessWidget {
  final DailySummaryModel summary;
  final int speedLimit;

  const _DayHistory({required this.summary, required this.speedLimit});

  @override
  Widget build(BuildContext context) {
    final maxSpeed = summary.speed.max;
    final overLimit = maxSpeed != null && maxSpeed > speedLimit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Velocidade máxima atingida
        Card(
          color: overLimit ? AppColors.danger.withOpacity(0.1) : null,
          child: ListTile(
            leading: Icon(
              Icons.warning_amber_outlined,
              color: overLimit ? AppColors.danger : AppColors.success,
            ),
            title: const Text('Velocidade máxima do dia'),
            subtitle: Text(
              maxSpeed == null ? 'Sem registros' : '${maxSpeed.toStringAsFixed(0)} km/h',
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Eventos de ignição', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        if (summary.ignitionEvents.isEmpty)
          const _Message('Nenhum evento registrado nesse dia.')
        else
          ...summary.ignitionEvents.reversed.map((event) => _IgnitionEventTile(event: event)),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textLight),
        ),
      ),
    );
  }
}

class _IgnitionEventTile extends StatelessWidget {
  final IgnitionEvent event;

  const _IgnitionEventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        event.turnedOn ? Icons.power_settings_new : Icons.power_off,
        color: event.turnedOn ? AppColors.success : AppColors.textLight,
      ),
      title: Text(event.turnedOn ? 'Ignição ligada' : 'Ignição desligada'),
      subtitle: Text(DateFormat('dd/MM/yyyy HH:mm:ss').format(toDeviceTime(event.time))),
    );
  }
}
