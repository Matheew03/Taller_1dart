import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taller_1/models/pelicula.dart';
import 'package:taller_1/models/progreso_pelicula.dart';

/// Servicio para leer el catálogo, cargar la semilla inicial y gestionar
/// favoritos y progreso de reproducción por usuario en Cloud Firestore.
class CatalogoService {
  CatalogoService._();

  static final CatalogoService instancia = CatalogoService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _peliculasRef =>
      _db.collection('peliculas');

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _favoritosRef(String uid) =>
      _db.collection('usuarios').doc(uid).collection('favoritos');

  CollectionReference<Map<String, dynamic>> _progresoRef(String uid) =>
      _db.collection('usuarios').doc(uid).collection('progreso');

  /// Escucha todas las películas de Firestore y las ordena en cliente
  /// (por orden de categorías y título) para no exigir índices compuestos.
  Stream<List<Pelicula>> streamPeliculas() {
    return _peliculasRef.snapshots().map((snapshot) {
      final lista = snapshot.docs
          .map((doc) => Pelicula.fromMap(doc.data(), id: doc.id))
          .toList();

      lista.sort((a, b) {
        final idxA = categorias.indexOf(a.categoria);
        final idxB = categorias.indexOf(b.categoria);
        final catA = idxA == -1 ? 999 : idxA;
        final catB = idxB == -1 ? 999 : idxB;
        if (catA != catB) return catA.compareTo(catB);
        return a.titulo.compareTo(b.titulo);
      });

      return lista;
    });
  }

  /// Carga el catálogo semilla con IDs fijos usando WriteBatch (idempotente).
  Future<int> cargarSemillaInicial() async {
    final batch = _db.batch();
    for (final pelicula in peliculasSemilla) {
      batch.set(_peliculasRef.doc(pelicula.id), pelicula.toMap());
    }
    await batch.commit();
    return peliculasSemilla.length;
  }

  /// Escucha los IDs de películas marcadas como favoritas por el usuario actual.
  Stream<Set<String>> streamIdsFavoritos() {
    final uid = _uid;
    if (uid == null) return Stream.value(<String>{});

    return _favoritosRef(uid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  /// Agrega o quita una película de la subcolección `favoritos`.
  Future<void> alternarFavorito(
    Pelicula pelicula, {
    required bool esFavorito,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    final ref = _favoritosRef(uid).doc(pelicula.id);
    if (esFavorito) {
      await ref.delete();
      return;
    }

    await ref.set({
      'peliculaId': pelicula.id,
      'titulo': pelicula.titulo,
      'imagen': pelicula.imagen,
      'agregadoEn': FieldValue.serverTimestamp(),
    });
  }

  /// Escucha el progreso de todas las películas vistas por el usuario actual.
  Stream<Map<String, ProgresoPelicula>> streamProgresos() {
    final uid = _uid;
    if (uid == null) return Stream.value(<String, ProgresoPelicula>{});

    return _progresoRef(uid).snapshots().map((snapshot) {
      final mapa = <String, ProgresoPelicula>{};
      for (final doc in snapshot.docs) {
        mapa[doc.id] = ProgresoPelicula.fromMap(doc.data(), peliculaId: doc.id);
      }
      return mapa;
    });
  }

  /// Obtiene el progreso guardado para una película puntual.
  Future<ProgresoPelicula?> obtenerProgreso(String peliculaId) async {
    final uid = _uid;
    if (uid == null) return null;

    final doc = await _progresoRef(uid).doc(peliculaId).get();
    final data = doc.data();
    if (data == null) return null;
    return ProgresoPelicula.fromMap(data, peliculaId: doc.id);
  }

  /// Guarda o actualiza la posición vista respetando los límites de Firestore Rules.
  Future<void> guardarProgreso({
    required String peliculaId,
    required int posicionSegundos,
    required int duracionSegundos,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    final progreso = ProgresoPelicula(
      peliculaId: peliculaId,
      posicionSegundos: posicionSegundos.clamp(0, 86400),
      duracionSegundos: duracionSegundos.clamp(0, 86400),
    );

    await _progresoRef(uid).doc(peliculaId).set(progreso.toMap());
  }

  /// Devuelve la última película con progreso guardado para el acceso "Continuar viendo".
  Future<Pelicula?> obtenerUltimaPeliculaVista() async {
    final uid = _uid;
    if (uid == null) return null;

    final snapshot = await _progresoRef(uid).get();
    if (snapshot.docs.isEmpty) return null;

    final lista = snapshot.docs
        .map((doc) => ProgresoPelicula.fromMap(doc.data(), peliculaId: doc.id))
        .toList();

    lista.sort((a, b) {
      final fa = a.actualizadoEn ?? DateTime.fromMillisecondsSinceEpoch(0);
      final fb = b.actualizadoEn ?? DateTime.fromMillisecondsSinceEpoch(0);
      return fb.compareTo(fa);
    });

    final ultimaId = lista.first.peliculaId;
    final docPelicula = await _peliculasRef.doc(ultimaId).get();
    final data = docPelicula.data();
    if (data == null) return null;
    return Pelicula.fromMap(data, id: docPelicula.id);
  }
}
