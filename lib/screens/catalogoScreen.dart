import 'package:flutter/material.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/navigations/myDrawer.dart';
import 'package:taller_1/screens/reproductorScreen.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Pantalla 3: Catálogo.
/// Muestra las películas agrupadas por categorías o una sola categoría en cuadrícula.
class CatalogoScreen extends StatelessWidget {
  final String? categoria;

  const CatalogoScreen({super.key, this.categoria});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(categoria ?? 'VESPERA')),
      drawer: const Mydrawer(),
      body: categoria == null
          ? _listaCategorias(context)
          : _cuadriculaCategoria(context, categoria!),
    );
  }

  Widget _listaCategorias(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _destacada(context, peliculas.first),
        for (final cat in categorias) _filaCategoria(context, cat),
      ],
    );
  }

  Widget _destacada(BuildContext context, Pelicula pelicula) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                pelicula.imagen,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: AppTheme.tarjeta),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppTheme.fondo.withOpacity(0.95)],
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
                    SizedBox(
                      width: 150,
                      child: ElevatedButton.icon(
                        style: AppTheme.botonPrimario.copyWith(
                          minimumSize: const WidgetStatePropertyAll(Size(150, 42)),
                        ),
                        onPressed: () => _irAReproductor(context, pelicula),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Reproducir'),
                      ),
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

  Widget _filaCategoria(BuildContext context, String cat) {
    final lista = peliculasPorCategoria(cat);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(cat, style: AppTheme.tituloSeccion.copyWith(fontSize: 18)),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CatalogoScreen(categoria: cat),
                  ),
                ),
                child: const Text(
                  'Ver todo',
                  style: TextStyle(color: AppTheme.primario),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: lista.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => SizedBox(
              width: 120,
              child: _poster(context, lista[i]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cuadriculaCategoria(BuildContext context, String cat) {
    final lista = peliculasPorCategoria(cat);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.58,
      ),
      itemCount: lista.length,
      itemBuilder: (context, i) => _poster(context, lista[i]),
    );
  }

  Widget _poster(BuildContext context, Pelicula pelicula) {
    return GestureDetector(
      onTap: () => _irAReproductor(context, pelicula),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                pelicula.imagen,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppTheme.tarjeta,
                  child: const Icon(Icons.movie, color: Colors.white24),
                ),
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

  void _irAReproductor(BuildContext context, Pelicula pelicula) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReproductorScreen(pelicula: pelicula),
      ),
    );
  }
}
