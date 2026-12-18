import 'package:flutter/material.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/screens/catalogoScreen.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Menú lateral de navegación interna de VESPERA.
class Mydrawer extends StatelessWidget {
  const Mydrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.fondo,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _encabezado(),
          ListTile(
            leading: const Icon(Icons.movie_outlined),
            title: const Text('Catálogo'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/catalogo');
            },
          ),
          ExpansionTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categorías'),
            iconColor: AppTheme.primario,
            collapsedIconColor: Colors.white70,
            children: [
              for (final categoria in categorias)
                ListTile(
                  contentPadding: const EdgeInsets.only(left: 72, right: 16),
                  title: Text(categoria, style: AppTheme.subtitulo),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CatalogoScreen(categoria: categoria),
                      ),
                    );
                  },
                ),
            ],
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('Reproductor'),
            subtitle: const Text(
              'Continuar viendo',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/reproductor');
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Mi perfil'),
            onTap: () {
              Navigator.pop(context);
              _mostrarPerfil(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Ajustes'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ajustes disponibles próximamente')),
              );
            },
          ),
          Divider(color: Colors.white.withOpacity(0.1)),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.primario),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: AppTheme.primario),
            ),
            onTap: () =>
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
          ),
        ],
      ),
    );
  }

  Widget _encabezado() {
    return DrawerHeader(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?auto=format&fit=crop&w=800&q=80',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppTheme.tarjeta),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.fondo.withOpacity(0.3), AppTheme.fondo],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppTheme.primario,
                  child: Icon(Icons.person, color: Colors.white, size: 30),
                ),
                SizedBox(height: 10),
                Text(
                  'Usuario VESPERA',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text('Plan Premium · 4K HDR', style: AppTheme.subtitulo),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarPerfil(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.tarjeta,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primario,
              child: Icon(Icons.person, color: Colors.white),
            ),
            SizedBox(width: 12),
            Text('Mi perfil'),
          ],
        ),
        content: const Text(
          'Nombre: Usuario VESPERA\n'
          'Correo: usuario@correo.com\n'
          'Plan: Premium 4K HDR\n'
          'Miembro desde: 2026',
          style: AppTheme.subtitulo,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
