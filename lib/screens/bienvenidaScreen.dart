import 'package:flutter/material.dart';
import 'package:taller_1/screens/authScreen.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Pantalla 1: Bienvenida.
/// Muestra el fondo cinematográfico, saludo principal y accesos a Auth.
class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Póster de fondo
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1536440136628-849c177e76a1?auto=format&fit=crop&w=1000&q=80',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppTheme.tarjeta),
            ),
          ),
          // Degradado oscuro inferior
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppTheme.fondo.withOpacity(0.4), AppTheme.fondo],
                  stops: const [0.3, 0.9],
                ),
              ),
            ),
          ),
          // Contenido y botones
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _marcaSuperior(),
                  const Spacer(),
                  const Text('Cine, sin\nfiltros.', style: AppTheme.tituloHero),
                  const SizedBox(height: 12),
                  const Text(
                    'Estrenos exclusivos, cortes del director y joyas del cine en 4K HDR.',
                    style: AppTheme.subtitulo,
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton(
                    style: AppTheme.botonPrimario,
                    onPressed: () => _irAAuth(context, true),
                    child: const Text('Comenzar'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: AppTheme.botonSecundario,
                    onPressed: () => _irAAuth(context, false),
                    child: const Text('Iniciar sesión'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marcaSuperior() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(Icons.circle, color: AppTheme.primario, size: 12),
            SizedBox(width: 8),
            Text(
              'VESPERA',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ],
        ),
        Chip(
          label: const Text('4K Dolby Vision', style: TextStyle(fontSize: 11)),
          backgroundColor: AppTheme.tarjeta.withOpacity(0.8),
          side: BorderSide.none,
        ),
      ],
    );
  }

  void _irAAuth(BuildContext context, bool registro) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(iniciarEnRegistro: registro),
      ),
    );
  }
}
