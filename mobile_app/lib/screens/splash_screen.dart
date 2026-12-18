import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'patient_home_screen.dart';
import 'provider_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final session = await _authService.getSavedSession();
    if (!mounted) return;

    Widget destination = const LoginScreen();
    if (session != null) {
      final role = session.user['role'];
      if (role == 'patient') {
        destination = PatientHomeScreen(session: session);
      } else if (role == 'doctor' || role == 'nurse') {
        destination = ProviderHomeScreen(session: session);
      }
    }

    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.primaryTeal,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_hospital_rounded, size: 82, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'EthioCare',
              style: TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Home Healthcare & Telemedicine',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
