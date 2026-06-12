import "package:flutter/material.dart";

import "screens/dashboard_screen.dart";
import "screens/landing_screen.dart";
import "services/api_client.dart";
import "services/notification_service.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const HorizonGymApp());
}

class HorizonGymApp extends StatelessWidget {
  const HorizonGymApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorSchemeSeed: const Color(0xFF2CC295),
      brightness: Brightness.dark,
      useMaterial3: true,
    );

    return MaterialApp(
      title: "Horizon Gym",
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F141A),
      ),
      home: const _StartupGate(),
    );
  }
}

/// Resumes the dashboard when a session token is stored locally;
/// the dashboard itself verifies the token and falls back to login
/// when it is no longer valid.
class _StartupGate extends StatefulWidget {
  const _StartupGate();

  @override
  State<_StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<_StartupGate> {
  bool? _hasSession;

  @override
  void initState() {
    super.initState();
    ApiClient().hasStoredSession().then((value) {
      if (mounted) setState(() => _hasSession = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_hasSession) {
      null => const Scaffold(body: Center(child: CircularProgressIndicator())),
      true => const DashboardScreen(),
      false => const LandingScreen(),
    };
  }
}
