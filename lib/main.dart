import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:taller_1/firebase_options.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/screens/authScreen.dart';
import 'package:taller_1/screens/bienvenidaScreen.dart';
import 'package:taller_1/screens/catalogoScreen.dart';
import 'package:taller_1/screens/reproductorScreen.dart';
import 'package:taller_1/services/auth_service.dart';
import 'package:taller_1/theme/appTheme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const VesperaApp());
}

class VesperaApp extends StatelessWidget {
  const VesperaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VESPERA Streaming',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.temaOscuro,
      initialRoute: '/',
      onGenerateRoute: _generarRuta,
    );
  }

  /// Centraliza la navegación por rutas nombradas para soportar argumentos
  /// sin mezclar `pushNamed` y `MaterialPageRoute`.
  Route<dynamic> _generarRuta(RouteSettings settings) {
    final autenticado = AuthService.instancia.usuarioActual != null;
    Widget destino;

    switch (settings.name) {
      case '/':
        destino = const AuthGate();
        break;
      case '/login':
        destino = const AuthScreen(iniciarEnRegistro: false);
        break;
      case '/registro':
        destino = const AuthScreen(iniciarEnRegistro: true);
        break;
      case '/catalogo':
        final categoria = settings.arguments is String
            ? settings.arguments as String
            : null;
        destino = autenticado
            ? CatalogoScreen(categoria: categoria)
            : const AuthGate();
        break;
      case '/mi-lista':
        destino = autenticado
            ? const CatalogoScreen(soloFavoritos: true)
            : const AuthGate();
        break;
      case '/reproductor':
        final pelicula = settings.arguments is Pelicula
            ? settings.arguments as Pelicula
            : null;
        destino = autenticado
            ? ReproductorScreen(pelicula: pelicula)
            : const AuthGate();
        break;
      default:
        destino = const AuthGate();
    }

    return MaterialPageRoute(builder: (_) => destino, settings: settings);
  }
}

/// Decide la pantalla inicial según exista una sesión activa en Firebase Auth.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instancia.cambiosSesion,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primario),
            ),
          );
        }

        if (snapshot.hasData) {
          return const CatalogoScreen();
        }

        return const BienvenidaScreen();
      },
    );
  }
}
