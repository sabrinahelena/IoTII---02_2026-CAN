import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/telemetry_provider.dart';
import 'providers/vehicle_provider.dart';
import 'screens/about/about_screen.dart';
import 'screens/device/device_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/register/register_screen.dart';
import 'screens/report/report_screen.dart';
import 'widgets/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lê a configuração de android/app/google-services.json.
  await Firebase.initializeApp();
  runApp(const TelemetriaCanApp());
}

class TelemetriaCanApp extends StatelessWidget {
  const TelemetriaCanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => VehicleProvider()),
        ChangeNotifierProvider(create: (context) => TelemetryProvider(context.read<VehicleProvider>())),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'Telemetria Inteligente',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Sessão salva pelo Firebase: quem já logou antes entra direto.
        initialRoute:
            FirebaseAuth.instance.currentUser != null ? AppRoutes.home : AppRoutes.login,
        routes: {
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.home: (_) => const MainShell(),
          AppRoutes.profile: (_) => const ProfileScreen(),
          AppRoutes.report: (_) => const ReportScreen(),
          AppRoutes.history: (_) => const HistoryScreen(),
          AppRoutes.device: (_) => const DeviceScreen(),
          AppRoutes.about: (_) => const AboutScreen(),
        },
      ),
    );
  }
}
