import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const EthioCareApp());
}

class EthioCareApp extends StatelessWidget {
  const EthioCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EthioCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
