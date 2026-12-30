import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo del progreso de reproducción guardado en `usuarios/{uid}/progreso/{peliculaId}`.
class ProgresoPelicula {
  final String peliculaId;
  final int posicionSegundos;
  final int duracionSegundos;
  final DateTime? actualizadoEn;

  const ProgresoPelicula({
    required this.peliculaId,
    required this.posicionSegundos,
    required this.duracionSegundos,
    this.actualizadoEn,
  });

  /// Porcentaje visto entre 0.0 y 1.0, protegido contra división por cero.
  double get porcentaje {
    if (duracionSegundos <= 0) return 0.0;
    return (posicionSegundos / duracionSegundos).clamp(0.0, 1.0);
  }

  factory ProgresoPelicula.fromMap(
    Map<String, dynamic> map, {
    required String peliculaId,
  }) {
    final marcaTiempo = map['actualizadoEn'];
    return ProgresoPelicula(
      peliculaId: peliculaId,
      posicionSegundos: (map['posicionSegundos'] as num?)?.toInt() ?? 0,
      duracionSegundos: (map['duracionSegundos'] as num?)?.toInt() ?? 0,
      actualizadoEn: marcaTiempo is Timestamp ? marcaTiempo.toDate() : null,
    );
  }

  /// Mapa exacto que coincide con los campos permitidos por Firestore Rules.
  Map<String, dynamic> toMap() {
    return {
      'peliculaId': peliculaId,
      'posicionSegundos': posicionSegundos,
      'duracionSegundos': duracionSegundos,
      'actualizadoEn': FieldValue.serverTimestamp(),
    };
  }
}
