import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/vehicle_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vehicle_provider.dart';
import '../vehicle_form/vehicle_form_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _openForm(BuildContext context, VehicleModel? vehicle) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: vehicle)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = context.watch<VehicleProvider>();
    final vehicle = vehicles.selectedVehicle;

    // Sem saber se a conta já tem veículo, não oferece cadastrar: o novo
    // substituiria o que já está salvo.
    final Widget? vehicleStatus = vehicle != null
        ? null
        : vehicles.isLoading
            ? const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            : vehicles.hasLoadError
                ? _LoadError(onRetry: vehicles.loadVehicles)
                : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          if (vehicle != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _openForm(context, vehicle),
            ),
        ],
      ),
      body: vehicle == null
          ? ListView(
              children: [
                vehicleStatus ?? _EmptyState(onAdd: () => _openForm(context, null)),
                const _AccountSection(),
              ],
            )
          : ListView(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.directions_car,
                      size: 44, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                Text(
                  '${vehicle.brand} ${vehicle.model}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                Text('${vehicle.year} • ${vehicle.plate}',
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoTile(
                    icon: Icons.branding_watermark_outlined,
                    label: 'Marca',
                    value: vehicle.brand),
                _InfoTile(
                    icon: Icons.time_to_leave_outlined,
                    label: 'Modelo',
                    value: vehicle.model),
                _InfoTile(
                    icon: Icons.event_outlined,
                    label: 'Ano',
                    value: '${vehicle.year}'),
                _InfoTile(
                    icon: Icons.pin_outlined,
                    label: 'Placa',
                    value: vehicle.plate),
                _InfoTile(
                    icon: Icons.developer_board_outlined,
                    label: 'Dispositivo CAN vinculado',
                    value: vehicle.canDeviceId),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _openForm(context, vehicle),
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar informações'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
          const _AccountSection(),
        ],
      ),
    );
  }
}

/// Dados da conta Firebase de quem está logado.
class _AccountSection extends StatelessWidget {
  const _AccountSection();

  Future<void> _changePassword(BuildContext context, String email) async {
    final error = await context.read<AuthProvider>().sendPasswordReset(email);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Enviamos um link para $email para você criar uma nova senha.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 8),
          const Text('Minha conta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          if (user.name.isNotEmpty)
            _InfoTile(icon: Icons.person_outline, label: 'Nome', value: user.name),
          _InfoTile(icon: Icons.email_outlined, label: 'E-mail', value: user.email),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _changePassword(context, user.email),
            icon: const Icon(Icons.lock_reset),
            label: const Text('Alterar senha'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 64, color: AppColors.textLight),
          const SizedBox(height: 12),
          const Text(
            'Não foi possível carregar o seu veículo',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'Verifique a internet e tente de novo.',
            style: TextStyle(color: AppColors.textLight),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar de novo'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.directions_car_outlined, size: 64, color: AppColors.textLight),
            const SizedBox(height: 12),
            const Text(
              'Nenhum veículo cadastrado ainda',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'Cadastre seu veículo pra começar a receber os dados do dispositivo CAN.',
              style: TextStyle(color: AppColors.textLight),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Cadastrar veículo'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
