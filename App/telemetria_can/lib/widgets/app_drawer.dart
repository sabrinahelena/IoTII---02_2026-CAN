import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/routes.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

/// Menu lateral aberto pelo ícone de três linhas na AppBar.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Row(
                children: [
                  const Icon(Icons.directions_car, color: Colors.white, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Telemetria\nInteligente',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        if (user != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            user.name.isNotEmpty ? user.name : user.email,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white),
                          ),
                          if (user.name.isNotEmpty)
                            Text(
                              user.email,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _item(context, Icons.person_outline, 'Perfil', AppRoutes.profile),
            _item(context, Icons.bar_chart_outlined, 'Relatório', AppRoutes.report),
            _item(context, Icons.history, 'Histórico', AppRoutes.history),
            _item(context, Icons.developer_board_outlined, 'Dispositivo', AppRoutes.device),
            const Divider(),
            _item(context, Icons.info_outline, 'Sobre', AppRoutes.about),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Sair'),
              onTap: () async {
                await context.read<AuthProvider>().logout();
                if (!context.mounted) return;
                // Volta pro login e limpa a pilha de telas.
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String label, String route) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      onTap: () {
        Navigator.pop(context); // fecha o drawer
        Navigator.pushNamed(context, route);
      },
    );
  }
}
