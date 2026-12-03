import 'package:flutter/material.dart';

import 'dashboard_page.dart';

void main() {
  runApp(const ProfitLensApp());
}

class ProfitLensApp extends StatelessWidget {
  const ProfitLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ProfitLens',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const DashboardPage(),
    );
  }
}