import 'package:flutter/material.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/models/progreso_pelicula.dart';
import 'package:taller_1/navigations/myDrawer.dart';
import 'package:taller_1/services/auth_service.dart';
import 'package:taller_1/services/catalogo_service.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Pantalla 3: Catálogo.
/// Muestra las películas de Firestore, favoritos, continuar viendo y categorías.
class CatalogoScreen extends StatefulWidget {
  final String? categoria;
  final bool soloFavoritos;

  const CatalogoScreen({
    super.key,
    this.categoria,
    this.soloFavoritos = false,
  });

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final TextEditingController _busquedaCtrl = TextEditingController();
  bool _buscando = false;
  bool _cargandoSemilla = false;

  bool get _esPrincipal => widget.categoria == null && !widget.soloFavoritos;

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.soloFavoritos
        ? 'Mi lista'
        : (widget.categoria ?? 'VESPERA');

    return Scaffold(
      appBar: AppBar(
        title: (_esPrincipal && _buscando)
            ? TextField(
                controller: _busquedaCtrl,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Buscar por título o categoría...',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : Text(titulo),
        actions: [
          if (_esPrincipal)
            IconButton(
              tooltip: _buscando ? 'Cerrar búsqueda' : 'Buscar',
              icon: Icon(_buscando ? Icons.close : Icons.search),
              onPressed: () {
                setState(() {
                  if (_buscando) {
                    _busquedaCtrl.clear();
                    _buscando = false;
                  } else {
                    _buscando = true;
                  }
                });
              },
            ),
        ],
      ),
      // Solo mostramos el Drawer en la vista raíz para conservar el botón Atrás.
      drawer: _esPrincipal ? const Mydrawer() : null,
      body: StreamBuilder<List<Pelicula>>(
        stream: CatalogoService.instancia.streamPeliculas(),
        builder: (context, snapshotPeliculas) {
          if (snapshotPeliculas.hasError) {
            return _estadoMensaje(
              icono: Icons.cloud_off,
              titulo: 'No se pudo cargar el catálogo',
              detalle: AuthService.mensajeError(snapshotPeliculas.error!),
            );
          }

          if (snapshotPeliculas.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primario),
            );
          }

          final todas = snapshotPeliculas.data ?? [];
          if (todas.isEmpty) {
            return _estadoCatalogoVacio();
          }

          return StreamBuilder<Set<String>>(
            stream: CatalogoService.instancia.streamIdsFavoritos(),
            builder: (context, snapshotFavs) {
              final favoritos = snapshotFavs.data ?? <String>{};

              return StreamBuilder<Map<String, ProgresoPelicula>>(
                stream: CatalogoService.instancia.streamProgresos(),
                builder: (context, snapshotProg) {
                  final progresos =
                      snapshotProg.data ?? <String, ProgresoPelicula>{};

                  if (widget.soloFavoritos) {
                    final listaFavs = todas
                        .where((p) => favoritos.contains(p.id))
                        .toList();
                    if (listaFavs.isEmpty) {
                      return _estadoMensaje(
                        icono: Icons.bookmark_border,
                        titulo: 'Tu lista está vacía',
                        detalle:
                            'Toca el corazón en cualquier película para guardarla aquí.',
                      );
                    }
                    return _cuadricula(listaFavs, favoritos, progresos);
                  }

                  if (widget.categoria != null) {
                    final filtradas =
                        peliculasPorCategoria(widget.categoria!, todas);
                    if (filtradas.isEmpty) {
                      return _estadoMensaje(
                        icono: Icons.movie_filter_outlined,
                        titulo: 'Sin títulos en ${widget.categoria}',
                        detalle: 'Pronto agregaremos contenido en esta sección.',
                      );
                    }
                    return _cuadricula(filtradas, favoritos, progresos);
                  }

                  if (_esPrincipal &&
                      _buscando &&
                      _busquedaCtrl.text.trim().isNotEmpty) {
                    final consulta = _busquedaCtrl.text.trim().toLowerCase();
                    final resultados = todas
                        .where(
                          (p) =>
                              p.titulo.toLowerCase().contains(consulta) ||
                              p.categoria.toLowerCase().contains(consulta),
                        )
                        .toList();
                    if (resultados.isEmpty) {
                      return _estadoMensaje(
                        icono: Icons.search_off,
                        titulo: 'Sin resultados',
                        detalle:
                            'No encontramos títulos para "${_busquedaCtrl.text.trim()}".',
                      );
                    }
                    return _cuadricula(resultados, favoritos, progresos);
                  }

                  return _listaPrincipal(todas, favoritos, progresos);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _listaPrincipal(
    List<Pelicula> todas,
    Set<String> favoritos,
    Map<String, ProgresoPelicula> progresos,
  ) {
    final mapaPeliculas = {for (final p in todas) p.id: p};

    // Ordenar "Continuar viendo" por fecha más reciente en cliente.
    final entradasProgreso = progresos.values
        .where((p) => p.porcentaje > 0 && mapaPeliculas.containsKey(p.peliculaId))
        .toList()
      ..sort((a, b) {
        final fa = a.actualizadoEn ?? DateTime.fromMillisecondsSinceEpoch(0);
        final fb = b.actualizadoEn ?? DateTime.fromMillisecondsSinceEpoch(0);
        return fb.compareTo(fa);
      });
    final continuarViendo =
        entradasProgreso.map((e) => mapaPeliculas[e.peliculaId]!).toList();

    final miLista = todas.where((p) => favoritos.contains(p.id)).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _destacada(todas.first, favoritos.contains(todas.first.id)),
        if (continuarViendo.isNotEmpty)
          _filaHorizontal(
            titulo: 'Continuar viendo',
            lista: continuarViendo,
            favoritos: favoritos,
            progresos: progresos,
          ),
        if (miLista.isNotEmpty)
          _filaHorizontal(
            titulo: 'Mi lista',
            lista: miLista,
            favoritos: favoritos,
            progresos: progresos,
            onVerTodo: () => Navigator.pushNamed(context, '/mi-lista'),
          ),
        for (final cat in categorias)
          if (peliculasPorCategoria(cat, todas).isNotEmpty)
            _filaHorizontal(
              titulo: cat,
              lista: peliculasPorCategoria(cat, todas),
              favoritos: favoritos,
              progresos: progresos,
              onVerTodo: () =>
                  Navigator.pushNamed(context, '/catalogo', arguments: cat),
            ),
      ],
    );
  }

  Widget _destacada(Pelicula pelicula, bool esFavorito) {
    final urlBanner = pelicula.banner ?? pelicula.imagen;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 240,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _imagenRed(urlBanner, alignment: Alignment.topCenter),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppTheme.fondo.withValues(alpha: 0.95),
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
                    const Text(
                      'ESTRENO EXCLUSIVO',
                      style: TextStyle(
                        color: AppTheme.primario,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(pelicula.titulo, style: AppTheme.tituloSeccion),
                    const SizedBox(height: 4),
                    Text(
                      '${pelicula.anio} · ${pelicula.duracion} · ${pelicula.categoria}',
                      style: AppTheme.subtitulo,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: 150,
                          child: ElevatedButton.icon(
                            style: AppTheme.botonPrimario.copyWith(
                              minimumSize:
                                  const WidgetStatePropertyAll(Size(150, 42)),
                            ),
                            onPressed: () => _irAReproductor(pelicula),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Reproducir'),
                          ),
                        ),
                        SizedBox(
                          width: 146,
                          child: OutlinedButton.icon(
                            style: AppTheme.botonSecundario.copyWith(
                              minimumSize:
                                  const WidgetStatePropertyAll(Size(146, 42)),
                            ),
                            onPressed: () =>
                                _alternarFavorito(pelicula, esFavorito),
                            icon: Icon(
                              esFavorito
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: esFavorito
                                  ? AppTheme.primario
                                  : Colors.white,
                              size: 18,
                            ),
                            label: Text(esFavorito ? 'En mi lista' : 'Mi lista'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filaHorizontal({
    required String titulo,
    required List<Pelicula> lista,
    required Set<String> favoritos,
    required Map<String, ProgresoPelicula> progresos,
    VoidCallback? onVerTodo,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: AppTheme.tituloSeccion.copyWith(fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onVerTodo != null)
                TextButton(
                  onPressed: onVerTodo,
                  child: const Text(
                    'Ver todo',
                    style: TextStyle(color: AppTheme.primario),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 215,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: lista.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final pelicula = lista[i];
              return SizedBox(
                width: 122,
                child: _poster(
                  pelicula,
                  esFavorito: favoritos.contains(pelicula.id),
                  progreso: progresos[pelicula.id],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cuadricula(
    List<Pelicula> lista,
    Set<String> favoritos,
    Map<String, ProgresoPelicula> progresos,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.58,
      ),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final pelicula = lista[i];
        return _poster(
          pelicula,
          esFavorito: favoritos.contains(pelicula.id),
          progreso: progresos[pelicula.id],
        );
      },
    );
  }

  Widget _poster(
    Pelicula pelicula, {
    required bool esFavorito,
    ProgresoPelicula? progreso,
  }) {
    final tieneProgreso = progreso != null && progreso.porcentaje > 0;

    return GestureDetector(
      onTap: () => _irAReproductor(pelicula),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _imagenRed(pelicula.imagen, alignment: Alignment.topCenter),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: AppTheme.fondo.withValues(alpha: 0.65),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _alternarFavorito(pelicula, esFavorito),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            esFavorito ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color:
                                esFavorito ? AppTheme.primario : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (tieneProgreso)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: LinearProgressIndicator(
                        value: progreso.porcentaje,
                        minHeight: 4,
                        backgroundColor: Colors.black54,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.primario,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pelicula.titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 12),
              const SizedBox(width: 4),
              Text(
                '${pelicula.calificacion} · ${pelicula.anio}',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imagenRed(String url, {Alignment alignment = Alignment.center}) {
    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,
      alignment: alignment,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppTheme.tarjeta,
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white30,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => Container(
        color: AppTheme.tarjeta,
        child: const Icon(Icons.movie, color: Colors.white24),
      ),
    );
  }

  Widget _estadoCatalogoVacio() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.tarjeta,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_upload_outlined,
                color: AppTheme.primario,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text(
                'El catálogo aún está vacío',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Pulsa el botón para subir las 35 películas iniciales a Firestore. '
                'Recuerda habilitar temporalmente la escritura en la colección "peliculas" y volver a cerrarla después.',
                style: AppTheme.subtitulo,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: AppTheme.botonPrimario,
                onPressed: _cargandoSemilla ? null : _cargarSemilla,
                icon: _cargandoSemilla
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download_done),
                label: Text(
                  _cargandoSemilla ? 'Cargando...' : 'Cargar catálogo inicial',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _estadoMensaje({
    required IconData icono,
    required String titulo,
    required String detalle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48, color: Colors.white30),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              detalle,
              style: AppTheme.subtitulo,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cargarSemilla() async {
    setState(() => _cargandoSemilla = true);
    try {
      final total = await CatalogoService.instancia.cargarSemillaInicial();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Catálogo cargado: $total películas guardadas en Firestore.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      final mensaje = error.toString().contains('permission-denied')
          ? 'Permiso denegado. Habilita temporalmente allow create en /peliculas en Firebase Rules, pulsa de nuevo y luego vuélvelo a false.'
          : AuthService.mensajeError(error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensaje),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _cargandoSemilla = false);
      }
    }
  }

  Future<void> _alternarFavorito(Pelicula pelicula, bool esFavorito) async {
    try {
      await CatalogoService.instancia.alternarFavorito(
        pelicula,
        esFavorito: esFavorito,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthService.mensajeError(error))),
      );
    }
  }

  void _irAReproductor(Pelicula pelicula) {
    Navigator.pushNamed(context, '/reproductor', arguments: pelicula);
  }
}
