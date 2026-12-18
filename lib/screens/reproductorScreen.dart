import 'package:flutter/material.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Pantalla 4: Reproductor.
/// Interfaz simulada con imagen de la película, controles visuales y ajustes.
class ReproductorScreen extends StatefulWidget {
  final Pelicula? pelicula;

  const ReproductorScreen({super.key, this.pelicula});

  @override
  State<ReproductorScreen> createState() => _ReproductorScreenState();
}

class _ReproductorScreenState extends State<ReproductorScreen> {
  bool _reproduciendo = false;
  double _volumen = 0.7;
  double _volumenAnterior = 0.7;
  double _progreso = 0.35;
  String _calidad = '4K';
  String _velocidad = '1x';
  bool _subtitulos = true;

  Pelicula get _pelicula => widget.pelicula ?? peliculas.first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pelicula.titulo),
        actions: [_menuAjustes()],
      ),
      body: ListView(
        children: [
          _pantalla(),
          _barraProgreso(),
          _controles(),
          const SizedBox(height: 8),
          _informacion(),
        ],
      ),
    );
  }

  Widget _pantalla() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            _pelicula.imagen,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppTheme.tarjeta),
          ),
          Container(
            color: Colors.black.withOpacity(_reproduciendo ? 0.1 : 0.45),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.fondo.withOpacity(0.7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$_calidad · HDR',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_subtitulos && _reproduciendo)
            const Positioned(
              bottom: 16,
              left: 24,
              right: 24,
              child: Text(
                '— No sabemos qué hay del otro lado.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          Center(
            child: GestureDetector(
              onTap: _alternarReproduccion,
              child: AnimatedOpacity(
                opacity: _reproduciendo ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: AppTheme.primario,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow, size: 42),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
// solo son widget
  Widget _barraProgreso() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          const Text('00:44:12', style: TextStyle(color: Colors.white54, fontSize: 12)),
          Expanded(
            child: Slider(
              value: _progreso,
              activeColor: AppTheme.primario,
              inactiveColor: Colors.white24,
              onChanged: (valor) => setState(() => _progreso = valor),
            ),
          ),
          Text(
            _pelicula.duracion,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _controles() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.tarjeta,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.replay_10),
            onPressed: () => setState(
              () => _progreso = (_progreso - 0.02).clamp(0.0, 1.0),
            ),
          ),
          IconButton(
            iconSize: 36,
            color: AppTheme.primario,
            icon: Icon(
              _reproduciendo
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled,
            ),
            onPressed: _alternarReproduccion,
          ),
          IconButton(
            icon: const Icon(Icons.forward_10),
            onPressed: () => setState(
              () => _progreso = (_progreso + 0.02).clamp(0.0, 1.0),
            ),
          ),
          IconButton(
            icon: Icon(_iconoVolumen()),
            onPressed: _alternarSilencio,
          ),
          Expanded(
            child: Slider(
              value: _volumen,
              activeColor: Colors.white,
              inactiveColor: Colors.white24,
              onChanged: (valor) => setState(() => _volumen = valor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuAjustes() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.settings),
      tooltip: 'Ajustes',
      color: AppTheme.tarjeta,
      onSelected: (opcion) {
        setState(() {
          if (opcion == 'subtitulos') {
            _subtitulos = !_subtitulos;
          } else if (opcion.endsWith('x')) {
            _velocidad = opcion;
          } else {
            _calidad = opcion;
          }
        });
      },
      itemBuilder: (context) => [
        const PopupMenuItem(enabled: false, child: Text('Calidad')),
        for (final calidad in ['Auto', '1080p', '4K'])
          CheckedPopupMenuItem(
            value: calidad,
            checked: _calidad == calidad,
            child: Text(calidad),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(enabled: false, child: Text('Velocidad')),
        for (final velocidad in ['0.5x', '1x', '1.5x', '2x'])
          CheckedPopupMenuItem(
            value: velocidad,
            checked: _velocidad == velocidad,
            child: Text(velocidad),
          ),
        const PopupMenuDivider(),
        CheckedPopupMenuItem(
          value: 'subtitulos',
          checked: _subtitulos,
          child: const Text('Subtítulos'),
        ),
      ],
    );
  }

  Widget _informacion() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_pelicula.titulo, style: AppTheme.tituloSeccion),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _etiqueta(Icons.star, '${_pelicula.calificacion}', Colors.amber),
              _etiqueta(Icons.calendar_today, _pelicula.anio, Colors.white70),
              _etiqueta(Icons.schedule, _pelicula.duracion, Colors.white70),
              _etiqueta(Icons.local_movies, _pelicula.categoria, AppTheme.primario),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Sinopsis', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(_pelicula.sinopsis, style: AppTheme.subtitulo),
          const SizedBox(height: 16),
          Text(
            'Calidad $_calidad · Velocidad $_velocidad · Subtítulos ${_subtitulos ? 'activados' : 'desactivados'}',
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _etiqueta(IconData icono, String texto, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.tarjeta,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: color),
          const SizedBox(width: 6),
          Text(texto, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  IconData _iconoVolumen() {
    if (_volumen == 0) return Icons.volume_off;
    if (_volumen < 0.5) return Icons.volume_down;
    return Icons.volume_up;
  }

  void _alternarReproduccion() {
    setState(() => _reproduciendo = !_reproduciendo);
  }

  void _alternarSilencio() {
    setState(() {
      if (_volumen > 0) {
        _volumenAnterior = _volumen;
        _volumen = 0;
      } else {
        _volumen = _volumenAnterior;
      }
    });
  }
}
