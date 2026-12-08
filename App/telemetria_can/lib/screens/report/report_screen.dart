import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/device_time.dart';
import '../../data/models/daily_summary_model.dart';
import '../../providers/telemetry_provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime _selectedDay = deviceToday();
  late Future<DailySummaryModel> _summary;

  @override
  void initState() {
    super.initState();
    _summary = _loadSummary();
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

  @override
  Widget build(BuildContext context) {
    final hasDevice = context.watch<TelemetryProvider>().deviceId != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatório'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today_outlined), onPressed: _pickDate),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              DateFormat('dd/MM/yyyy').format(_selectedDay),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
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
                  return const _Message('Cadastre seu veículo no Perfil, com o ID do dispositivo (ESP32), para ver o relatório.');
                }
                final summary = snapshot.data!;
                if (summary.isEmpty) {
                  return const _Message('Sem leituras registradas nesse dia.');
                }
                return Column(
                  children: [
                    _ReportCard(
                      icon: Icons.speed,
                      title: 'RPM do dia',
                      stats: summary.rpm,
                      unit: '',
                    ),
                    const SizedBox(height: 12),
                    _ReportCard(
                      icon: Icons.directions_car_filled,
                      title: 'Velocidade',
                      stats: summary.speed,
                      unit: ' km/h',
                    ),
                    const SizedBox(height: 12),
                    _ReportCard(
                      icon: Icons.thermostat,
                      title: 'Temperatura do motor',
                      stats: summary.coolantTemp,
                      unit: '°C',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${summary.sampleCount} leituras no dia. Cada leitura é a média de 30 s, então picos curtos não aparecem. '
                      'RPM e velocidade consideram só o motor ligado; temperatura, só a ignição ligada.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textLight),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final SignalStats stats;
  final String unit;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.stats,
    required this.unit,
  });

  String _fmt(double? v) => v == null ? '—' : '${v.toStringAsFixed(0)}$unit';

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 12),
            if (stats.isEmpty)
              const Text(
                'Sem leituras com o veículo ligado nesse dia.',
                style: TextStyle(color: AppColors.textLight),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statColumn('Máximo', _fmt(stats.max)),
                  _statColumn('Médio', _fmt(stats.avg)),
                  _statColumn('Mínimo', _fmt(stats.min)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
      ],
    );
  }
}
