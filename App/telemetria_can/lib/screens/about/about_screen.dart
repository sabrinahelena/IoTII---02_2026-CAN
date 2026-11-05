import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _features = [
    _Feature(
      icon: Icons.sensors,
      text: 'Leitura dos sinais da rede CAN do veículo por um ESP32 com MCP2515.',
    ),
    _Feature(
      icon: Icons.cloud_outlined,
      text: 'Envio dos dados ao Firebase e acesso com login pelo app.',
    ),
    _Feature(
      icon: Icons.dashboard_outlined,
      text: 'RPM, velocidade, temperatura do motor, ignição, freio, combustível e status do motor.',
    ),
    _Feature(
      icon: Icons.bar_chart,
      text: 'Relatório diário e histórico de uso do veículo.',
    ),
  ];

  static const _team = ['Gabriela Almeida', 'Victoria Barbosa', 'Sabrina Ferreira'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.directions_car,
                      color: AppColors.primary, size: 32),
                ),
                const SizedBox(height: 12),
                const Text('Telemetria Inteligente',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const Text('Versão 1.0.0', style: TextStyle(color: AppColors.textLight)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Monitoramento veicular utilizando a rede CAN: o app acompanha o funcionamento diário do veículo a partir das informações coletadas, armazenadas e exibidas em tempo real.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ..._features.map((f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(f.icon, color: AppColors.primary, size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(f.text)),
                  ],
                ),
              )),
          const SizedBox(height: 32),
          const Center(
            child: Text('Desenvolvido por:',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final name in _team) Expanded(child: _TeamMember(label: name)),
            ],
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'Projeto acadêmico · IoT II\n2º semestre de 2026',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textLight, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature {
  final IconData icon;
  final String text;

  const _Feature({required this.icon, required this.text});
}

class _TeamMember extends StatelessWidget {
  final String label;

  const _TeamMember({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Icons.person, color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
