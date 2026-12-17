import 'package:flutter/material.dart';
import 'package:taller_1/screens/authScreen.dart';
import 'package:taller_1/screens/bienvenidaScreen.dart';
import 'package:taller_1/screens/catalogoScreen.dart';
// import 'package:taller_1/screens/reproductorScreen.dart';
import 'package:taller_1/theme/appTheme.dart';
 
void main() {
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
      routes: {
        '/': (context) => BienvenidaScreen(),
        '/login': (context) => AuthScreen(),
        '/registro': (context) =>  AuthScreen(),
        '/catalogo': (context) => CatalogoScreen(),
        // '/reproductor': (context) => ReproductorScreen(),
      },
    );
  }
}