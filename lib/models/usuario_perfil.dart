import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo del perfil privado del usuario almacenado en `usuarios/{uid}`.
class UsuarioPerfil {
  static const List<String> planesDisponibles = [
    'Estándar',
    'Premium · 4K HDR',
  ];

  final String uid;
  final String nombre;
  final String correo;
  final String plan;
  final DateTime? creadoEn;

  const UsuarioPerfil({
    required this.uid,
    required this.nombre,
    required this.correo,
    required this.plan,
    this.creadoEn,
  });

  factory UsuarioPerfil.fromMap(
    Map<String, dynamic> map, {
    required String uid,
  }) {
    final marcaTiempo = map['creadoEn'];
    return UsuarioPerfil(
      uid: uid,
      nombre: map['nombre'] as String? ?? 'Usuario VESPERA',
      correo: map['correo'] as String? ?? '',
      plan: map['plan'] as String? ?? planesDisponibles.first,
      creadoEn: marcaTiempo is Timestamp ? marcaTiempo.toDate() : null,
    );
  }

  /// Mapa exacto para crear el documento cumpliendo las reglas de Firestore.
  Map<String, dynamic> toMapCreacion() {
    return {
      'nombre': nombre,
      'correo': correo,
      'plan': plan,
      'creadoEn': FieldValue.serverTimestamp(),
    };
  }
}
