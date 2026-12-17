import 'package:flutter/material.dart';
import 'package:taller_1/screens/bienvenidaScreen.dart';
import 'package:taller_1/theme/appTheme.dart';

void main() {
  runApp(const VesperaApp());
}

/// Widget raíz de la aplicación VESPERA.
class VesperaApp extends StatelessWidget {
  const VesperaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VESPERA Streaming',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.temaOscuro,
      home: const BienvenidaScreen(),
    );
  }
}
