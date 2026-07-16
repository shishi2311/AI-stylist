import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/app_state.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load();
  runApp(AiStylistApp(state: state));
}

class AiStylistApp extends StatelessWidget {
  const AiStylistApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: state,
      child: MaterialApp(
        title: 'AI Stylist',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: state.onboarded ? const HomeShell() : const OnboardingScreen(),
      ),
    );
  }
}
