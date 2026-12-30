import 'package:flutter/material.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/models/usuario_perfil.dart';
import 'package:taller_1/services/auth_service.dart';
import 'package:taller_1/services/catalogo_service.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Menú lateral de navegación interna de VESPERA con datos reales del usuario.
class Mydrawer extends StatelessWidget {
  const Mydrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UsuarioPerfil?>(
      stream: AuthService.instancia.streamPerfilActual(),
      builder: (context, snapshot) {
        final perfil = snapshot.data;

        return Drawer(
          backgroundColor: AppTheme.fondo,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _encabezado(perfil),
              ListTile(
                leading: const Icon(Icons.movie_outlined),
                title: const Text('Catálogo'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/',
                    (route) => false,
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_outline),
                title: const Text('Mi lista'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/mi-lista');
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
                        Navigator.pushNamed(
                          context,
                          '/catalogo',
                          arguments: categoria,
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
                onTap: () => _abrirReproductor(context),
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Mi perfil'),
                onTap: () {
                  Navigator.pop(context);
                  _mostrarPerfil(context, perfil);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Ajustes'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ajustes disponibles próximamente'),
                    ),
                  );
                },
              ),
              Divider(color: Colors.white.withValues(alpha: 0.1)),
              ListTile(
                leading: const Icon(Icons.logout, color: AppTheme.primario),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: AppTheme.primario),
                ),
                onTap: () => _cerrarSesion(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _encabezado(UsuarioPerfil? perfil) {
    final nombre = perfil?.nombre ?? 'Usuario VESPERA';
    final plan = perfil?.plan ?? 'Cargando perfil...';
    final inicial = nombre.trim().isNotEmpty
        ? nombre.trim()[0].toUpperCase()
        : 'V';

    return DrawerHeader(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?auto=format&fit=crop&w=800&q=80',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: AppTheme.tarjeta),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.fondo.withValues(alpha: 0.3),
                  AppTheme.fondo,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppTheme.primario,
                  child: Text(
                    inicial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(plan, style: AppTheme.subtitulo),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _abrirReproductor(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    navigator.pop();

    try {
      final ultima = await CatalogoService.instancia.obtenerUltimaPeliculaVista();
      navigator.pushNamed('/reproductor', arguments: ultima);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(AuthService.mensajeError(error))),
      );
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AuthService.instancia.cerrarSesion();
      navigator.pushNamedAndRemoveUntil('/', (route) => false);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(AuthService.mensajeError(error))),
      );
    }
  }

  void _mostrarPerfil(BuildContext context, UsuarioPerfil? perfil) {
    final nombre = perfil?.nombre ?? 'Usuario VESPERA';
    final correo =
        perfil?.correo ?? AuthService.instancia.usuarioActual?.email ?? '—';
    final plan = perfil?.plan ?? UsuarioPerfil.planesDisponibles.last;
    final anio = perfil?.creadoEn?.year.toString() ?? '2026';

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
        content: Text(
          'Nombre: $nombre\n'
          'Correo: $correo\n'
          'Plan: $plan\n'
          'Miembro desde: $anio',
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
