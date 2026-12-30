import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/services/auth_service.dart';
import 'package:taller_1/services/catalogo_service.dart';
import 'package:taller_1/theme/appTheme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

/// Pantalla 4: Reproductor de video real compatible con Android y Web.
/// Preserva la estética de VESPERA y persiste favoritos y progreso en Firestore.
class ReproductorScreen extends StatefulWidget {
  final Pelicula? pelicula;

  const ReproductorScreen({super.key, this.pelicula});

  @override
  State<ReproductorScreen> createState() => _ReproductorScreenState();
}

class _ReproductorScreenState extends State<ReproductorScreen> {
  static const String _urlRespaldo =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';

  VideoPlayerController? _controller;
  Timer? _timerGuardado;

  bool _cargandoVideo = true;
  bool _inicializado = false;
  bool _haIniciadoReproduccion = false;
  bool _arrastrandoSlider = false;
  double _valorSlider = 0.0;
  String? _errorVideo;

  double _volumen = 0.7;
  double _volumenAnterior = 0.7;
  double _velocidad = 1.0;
  String _calidadUi = '4K';
  bool _subtitulosUi = true;

  int _ultimoSegundoGuardado = -1;
  bool _ultimoEstadoReproduciendo = false;
  int _ultimoSegundoRender = -1;

  Pelicula get _pelicula => widget.pelicula ?? peliculasSemilla.first;

  String get _urlVideo {
    final url = _pelicula.videoUrl.trim();
    final esBucketBloqueado =
        url.contains('commondatastorage.googleapis.com/gtv-videos-bucket/sample/') ||
        url.contains('storage.googleapis.com/gtv-videos-bucket/sample/');
    if (url.isEmpty ||
        esBucketBloqueado ||
        (!url.startsWith('https://') && !url.startsWith('http://'))) {
      final idx = _pelicula.id.hashCode.abs() % videosPruebaVerificados.length;
      return videosPruebaVerificados[idx];
    }
    return url;
  }

  @override
  void initState() {
    super.initState();
    _inicializarVideo();
  }

  @override
  void dispose() {
    _timerGuardado?.cancel();
    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized) {
      final pos = ctrl.value.position.inSeconds;
      final dur = ctrl.value.duration.inSeconds;
      if (pos != _ultimoSegundoGuardado && dur > 0) {
        unawaited(
          CatalogoService.instancia.guardarProgreso(
            peliculaId: _pelicula.id,
            posicionSegundos: pos,
            duracionSegundos: dur,
          ),
        );
      }
    }
    ctrl?.removeListener(_alActualizarVideo);
    ctrl?.dispose();
    super.dispose();
  }

  Future<void> _inicializarVideo({String? urlForzada}) async {
    _timerGuardado?.cancel();
    final anterior = _controller;
    _controller = null;
    if (anterior != null) {
      anterior.removeListener(_alActualizarVideo);
      await anterior.dispose();
    }

    if (!mounted) return;
    setState(() {
      _cargandoVideo = true;
      _inicializado = false;
      _haIniciadoReproduccion = false;
      _errorVideo = null;
    });

    int posicionGuardada = 0;
    try {
      final guardado =
          await CatalogoService.instancia.obtenerProgreso(_pelicula.id);
      if (guardado != null && guardado.posicionSegundos > 0) {
        posicionGuardada = guardado.posicionSegundos;
      }
    } catch (_) {
      // Si falla leer el progreso inicial, empezamos desde el inicio.
    }

    final urlActual = urlForzada ?? _urlVideo;
    final uri = Uri.tryParse(urlActual);
    if (uri == null || !uri.hasScheme) {
      if (!mounted) return;
      setState(() {
        _cargandoVideo = false;
        _errorVideo = 'La URL de video no es válida.';
      });
      return;
    }

    final ctrl = VideoPlayerController.networkUrl(uri);
    _controller = ctrl;

    try {
      await ctrl.initialize();
      if (!mounted || _controller != ctrl) {
        await ctrl.dispose();
        return;
      }

      await ctrl.setVolume(_volumen);
      await ctrl.setPlaybackSpeed(_velocidad);

      final duracionSeg = ctrl.value.duration.inSeconds;
      if (posicionGuardada > 0 &&
          duracionSeg > 3 &&
          posicionGuardada < duracionSeg - 3) {
        await ctrl.seekTo(Duration(seconds: posicionGuardada));
        _ultimoSegundoGuardado = posicionGuardada;
      } else {
        _ultimoSegundoGuardado = 0;
      }

      ctrl.addListener(_alActualizarVideo);
      _timerGuardado = Timer.periodic(
        const Duration(seconds: 10),
        (_) => _guardarProgresoPeriodico(),
      );

      // No hacemos autoplay automático para respetar la política de audio de Edge/Chrome.
      setState(() {
        _cargandoVideo = false;
        _inicializado = true;
        _errorVideo = null;
      });
    } catch (error) {
      debugPrint('Error al inicializar video ($urlActual): $error');
      await ctrl.dispose();
      if (_controller == ctrl) {
        _controller = null;
      }
      if (urlActual != _urlRespaldo && mounted) {
        await _inicializarVideo(urlForzada: _urlRespaldo);
        return;
      }
      if (!mounted) return;
      setState(() {
        _cargandoVideo = false;
        _inicializado = false;
        _errorVideo =
            'No se pudo cargar el video. Revisa tu conexión o que la plataforma soporte reproducción de video.';
      });
    }
  }

  void _alActualizarVideo() {
    if (!mounted) return;
    final ctrl = _controller;
    if (ctrl == null) return;

    final value = ctrl.value;
    if (value.hasError) {
      setState(() {
        _errorVideo =
            'Ocurrió un error al reproducir el video. Intenta nuevamente.';
        _inicializado = false;
        _cargandoVideo = false;
      });
      return;
    }

    final segundoActual = value.position.inSeconds;
    final cambioReproduciendo = value.isPlaying != _ultimoEstadoReproduciendo;
    final cambioSegundo = segundoActual != _ultimoSegundoRender;

    if (cambioReproduciendo || cambioSegundo || value.isBuffering) {
      _ultimoEstadoReproduciendo = value.isPlaying;
      _ultimoSegundoRender = segundoActual;
      setState(() {});
    }
  }

  void _guardarProgresoPeriodico() {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized || !ctrl.value.isPlaying) {
      return;
    }
    _guardarProgresoActual();
  }

  Future<void> _guardarProgresoActual() async {
    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    final pos = ctrl.value.position.inSeconds;
    final dur = ctrl.value.duration.inSeconds;
    if (dur <= 0 || pos == _ultimoSegundoGuardado) return;

    _ultimoSegundoGuardado = pos;
    try {
      await CatalogoService.instancia.guardarProgreso(
        peliculaId: _pelicula.id,
        posicionSegundos: pos,
        duracionSegundos: dur,
      );
    } catch (_) {
      // Evitamos interrumpir la reproducción por un fallo puntual de red.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_pelicula.titulo),
        actions: [_botonFavorito(), _menuAjustes()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            children: [
              _pantalla(),
              _barraProgreso(),
              _controles(),
              const SizedBox(height: 8),
              _informacion(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botonFavorito() {
    return StreamBuilder<Set<String>>(
      stream: CatalogoService.instancia.streamIdsFavoritos(),
      builder: (context, snapshot) {
        final esFavorito = snapshot.data?.contains(_pelicula.id) ?? false;
        return IconButton(
          tooltip: esFavorito ? 'Quitar de Mi lista' : 'Agregar a Mi lista',
          icon: Icon(
            esFavorito ? Icons.favorite : Icons.favorite_border,
            color: esFavorito ? AppTheme.primario : Colors.white,
          ),
          onPressed: () => _alternarFavorito(esFavorito),
        );
      },
    );
  }

  Widget _pantalla() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: Colors.black,
        child: _contenidoPantalla(),
      ),
    );
  }

  Widget _contenidoPantalla() {
    if (_errorVideo != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTheme.primario,
              size: 44,
            ),
            const SizedBox(height: 10),
            Text(
              _errorVideo!,
              textAlign: TextAlign.center,
              style: AppTheme.subtitulo,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 160,
              child: ElevatedButton.icon(
                style: AppTheme.botonPrimario.copyWith(
                  minimumSize: const WidgetStatePropertyAll(Size(160, 42)),
                ),
                onPressed: _inicializarVideo,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ),
          ],
        ),
      );
    }

    final ctrl = _controller;
    if (_cargandoVideo || !_inicializado || ctrl == null) {
      final urlPreview = _pelicula.banner ?? _pelicula.imagen;
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            urlPreview,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => Container(color: AppTheme.tarjeta),
          ),
          Container(color: Colors.black.withValues(alpha: 0.6)),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.primario),
              SizedBox(height: 12),
              Text(
                'Cargando video...',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      );
    }

    final reproduciendo = ctrl.value.isPlaying;
    final buffering = ctrl.value.isBuffering;
    final mostrarPortada = !_haIniciadoReproduccion;
    final urlPortada = _pelicula.banner ?? _pelicula.imagen;
    final textoVelocidad =
        _velocidad == 1.0 ? '' : ' · ${_formatearVelocidad(_velocidad)}';

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: ctrl.value.aspectRatio > 0
                ? ctrl.value.aspectRatio
                : 16 / 9,
            child: VideoPlayer(ctrl),
          ),
        ),
        if (mostrarPortada) ...[
          Image.network(
            urlPortada,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => Container(color: AppTheme.tarjeta),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.2),
                  Colors.black.withValues(alpha: 0.65),
                ],
              ),
            ),
          ),
        ],
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _alternarReproduccion,
          child: Container(
            color: mostrarPortada
                ? Colors.transparent
                : Colors.black.withValues(alpha: reproduciendo ? 0.0 : 0.35),
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.fondo.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$_calidadUi · UI$textoVelocidad',
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        if (_subtitulosUi && reproduciendo)
          const Positioned(
            bottom: 16,
            left: 24,
            right: 24,
            child: IgnorePointer(
              child: Text(
                '— Subtítulos de demostración (UI).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          ),
        if (buffering)
          const Center(
            child: CircularProgressIndicator(color: AppTheme.primario),
          )
        else
          Center(
            child: IgnorePointer(
              ignoring: reproduciendo,
              child: GestureDetector(
                onTap: _alternarReproduccion,
                child: AnimatedOpacity(
                  opacity: reproduciendo ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 220),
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
          ),
      ],
    );
  }

  Widget _barraProgreso() {
    final ctrl = _controller;
    final duracionMs =
        _inicializado && ctrl != null ? ctrl.value.duration.inMilliseconds : 0;
    final posicionMs =
        _inicializado && ctrl != null ? ctrl.value.position.inMilliseconds : 0;

    final maxSeg = duracionMs > 0 ? duracionMs / 1000.0 : 1.0;
    final posSeg =
        (_arrastrandoSlider ? _valorSlider : posicionMs / 1000.0).clamp(0.0, maxSeg);

    final duracionMostrar =
        duracionMs > 0 ? Duration(milliseconds: duracionMs) : Duration.zero;
    final posicionMostrar = Duration(milliseconds: (posSeg * 1000).round());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text(
            _formatearTiempo(posicionMostrar),
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Expanded(
            child: Slider(
              value: posSeg,
              min: 0.0,
              max: maxSeg,
              activeColor: AppTheme.primario,
              inactiveColor: Colors.white24,
              onChanged: _inicializado && duracionMs > 0
                  ? (valor) {
                      setState(() {
                        _arrastrandoSlider = true;
                        _valorSlider = valor;
                      });
                    }
                  : null,
              onChangeEnd: _inicializado && duracionMs > 0
                  ? (valor) async {
                      final destino =
                          Duration(milliseconds: (valor * 1000).round());
                      await ctrl?.seekTo(destino);
                      if (!mounted) return;
                      setState(() => _arrastrandoSlider = false);
                      await _guardarProgresoActual();
                    }
                  : null,
            ),
          ),
          Text(
            _formatearTiempo(duracionMostrar),
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _controles() {
    final reproduciendo = _inicializado && (_controller?.value.isPlaying ?? false);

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
            tooltip: 'Retroceder 10 s',
            icon: const Icon(Icons.replay_10),
            onPressed: _inicializado ? () => _saltarSegundos(-10) : null,
          ),
          IconButton(
            tooltip: reproduciendo ? 'Pausar' : 'Reproducir',
            iconSize: 36,
            color: AppTheme.primario,
            icon: Icon(
              reproduciendo
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled,
            ),
            onPressed: _inicializado ? _alternarReproduccion : null,
          ),
          IconButton(
            tooltip: 'Adelantar 10 s',
            icon: const Icon(Icons.forward_10),
            onPressed: _inicializado ? () => _saltarSegundos(10) : null,
          ),
          IconButton(
            tooltip: _volumen == 0 ? 'Activar audio' : 'Silenciar',
            icon: Icon(_iconoVolumen()),
            onPressed: _inicializado ? _alternarSilencio : null,
          ),
          Expanded(
            child: Slider(
              value: _volumen,
              activeColor: Colors.white,
              inactiveColor: Colors.white24,
              onChanged: _inicializado ? _cambiarVolumen : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuAjustes() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.settings),
      tooltip: 'Ajustes de reproducción',
      color: AppTheme.tarjeta,
      onSelected: (opcion) async {
        if (opcion == 'subtitulos') {
          setState(() => _subtitulosUi = !_subtitulosUi);
        } else if (opcion.startsWith('vel:')) {
          final nueva = double.tryParse(opcion.substring(4)) ?? 1.0;
          setState(() => _velocidad = nueva);
          if (_inicializado) {
            await _controller?.setPlaybackSpeed(nueva);
          }
        } else if (opcion.startsWith('cal:')) {
          setState(() => _calidadUi = opcion.substring(4));
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          enabled: false,
          child: Text('Velocidad (real)'),
        ),
        for (final vel in [0.5, 1.0, 1.5, 2.0])
          CheckedPopupMenuItem(
            value: 'vel:$vel',
            checked: _velocidad == vel,
            child: Text(_formatearVelocidad(vel)),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          enabled: false,
          child: Text('Calidad (preferencia UI)'),
        ),
        for (final cal in ['Auto', '1080p', '4K'])
          CheckedPopupMenuItem(
            value: 'cal:$cal',
            checked: _calidadUi == cal,
            child: Text(cal),
          ),
        const PopupMenuDivider(),
        CheckedPopupMenuItem(
          value: 'subtitulos',
          checked: _subtitulosUi,
          child: const Text('Subtítulos (demo UI)'),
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
              _etiqueta(
                Icons.local_movies,
                _pelicula.categoria,
                AppTheme.primario,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 260,
            child: OutlinedButton.icon(
              style: AppTheme.botonSecundario.copyWith(
                minimumSize: const WidgetStatePropertyAll(Size(260, 44)),
              ),
              onPressed: _abrirTrailerOficial,
              icon: const Icon(Icons.ondemand_video, size: 20),
              label: const Text('Ver tráiler oficial en YouTube'),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Sinopsis', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(_pelicula.sinopsis, style: AppTheme.subtitulo),
          const SizedBox(height: 16),
          Text(
            'Velocidad ${_formatearVelocidad(_velocidad)} (real) · '
            'Calidad $_calidadUi (UI) · '
            'Subtítulos ${_subtitulosUi ? 'activados' : 'desactivados'} (demo UI)',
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

  Future<void> _alternarReproduccion() async {
    final ctrl = _controller;
    if (ctrl == null || !_inicializado) return;

    if (ctrl.value.isPlaying) {
      await ctrl.pause();
      await _guardarProgresoActual();
    } else {
      _haIniciadoReproduccion = true;
      await ctrl.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _abrirTrailerOficial() async {
    final trailer = _pelicula.trailerUrl?.trim() ?? '';
    final uri = trailer.startsWith('https://')
        ? Uri.tryParse(trailer)
        : Uri.https('www.youtube.com', '/results', {
            'search_query':
                '${_pelicula.titulo} ${_pelicula.anio} trailer oficial español',
          });

    if (uri == null) return;

    try {
      final abierto = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!abierto && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el enlace del tráiler.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el tráiler en este dispositivo.')),
      );
    }
  }

  Future<void> _saltarSegundos(int delta) async {
    final ctrl = _controller;
    if (ctrl == null || !_inicializado) return;

    final maxMs = ctrl.value.duration.inMilliseconds;
    final destinoMs =
        (ctrl.value.position.inMilliseconds + delta * 1000).clamp(0, maxMs);
    await ctrl.seekTo(Duration(milliseconds: destinoMs));
    await _guardarProgresoActual();
    if (mounted) setState(() {});
  }

  Future<void> _cambiarVolumen(double valor) async {
    setState(() {
      _volumen = valor;
      if (valor > 0) _volumenAnterior = valor;
    });
    await _controller?.setVolume(valor);
  }

  Future<void> _alternarSilencio() async {
    final nuevoVolumen = _volumen > 0
        ? 0.0
        : (_volumenAnterior > 0 ? _volumenAnterior : 0.7);
    await _cambiarVolumen(nuevoVolumen);
  }

  Future<void> _alternarFavorito(bool esFavorito) async {
    try {
      await CatalogoService.instancia.alternarFavorito(
        _pelicula,
        esFavorito: esFavorito,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthService.mensajeError(error))),
      );
    }
  }

  String _formatearVelocidad(double vel) {
    return vel == vel.roundToDouble() ? '${vel.toInt()}x' : '${vel}x';
  }

  String _formatearTiempo(Duration duracion) {
    final horas = duracion.inHours;
    final minutos = duracion.inMinutes.remainder(60);
    final segundos = duracion.inSeconds.remainder(60);

    String dos(int n) => n.toString().padLeft(2, '0');
    if (horas > 0) {
      return '${dos(horas)}:${dos(minutos)}:${dos(segundos)}';
    }
    return '${dos(minutos)}:${dos(segundos)}';
  }
}
