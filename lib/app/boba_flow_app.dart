import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../presentation/providers/auth_providers.dart';
import '../presentation/screens/kitchen_home_screen.dart';
import '../presentation/screens/login_screen.dart';

class BobaFlowApp extends StatelessWidget {
  const BobaFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BobaFlow',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    if (staff == null) return const LoginScreen();
    return const KitchenHomeScreen();
  }
}
