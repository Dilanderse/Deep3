import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'shared/pages/main_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: Deep3App(),
    ),
  );
}

class Deep3App extends StatelessWidget {
  const Deep3App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deep3',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainScreen(),
    );
  }
}
