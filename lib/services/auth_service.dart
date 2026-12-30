import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taller_1/models/usuario_perfil.dart';

/// Servicio de autenticación y lectura/creación del perfil de usuario en Firestore.
class AuthService {
  AuthService._();

  static final AuthService instancia = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get cambiosSesion => _auth.authStateChanges();

  User? get usuarioActual => _auth.currentUser;

  /// Registra una cuenta con correo/contraseña y crea su perfil privado en Firestore.
  Future<void> registrar({
    required String nombre,
    required String correo,
    required String password,
    required String plan,
  }) async {
    final nombreLimpio = nombre.trim();
    final correoLimpio = correo.trim();
    final planValido = UsuarioPerfil.planesDisponibles.contains(plan)
        ? plan
        : UsuarioPerfil.planesDisponibles.last;

    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correoLimpio,
      password: password,
    );

    final user = credencial.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'No se pudo obtener el usuario creado.',
      );
    }

    await user.updateDisplayName(nombreLimpio);

    final perfil = UsuarioPerfil(
      uid: user.uid,
      nombre: nombreLimpio,
      // Usar el correo que devuelve FirebaseAuth garantiza coincidencia con el token.
      correo: user.email ?? correoLimpio,
      plan: planValido,
    );

    await _db.collection('usuarios').doc(user.uid).set(perfil.toMapCreacion());
  }

  /// Inicia sesión con correo y contraseña.
  Future<void> iniciarSesion({
    required String correo,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: password,
    );
  }

  /// Cierra la sesión actual.
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  /// Escucha el perfil del usuario autenticado en tiempo real.
  /// Si el documento aún no existe (por ejemplo, usuario creado desde consola),
  /// devuelve un perfil de respaldo usando los datos de FirebaseAuth.
  Stream<UsuarioPerfil?> streamPerfilActual() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _db.collection('usuarios').doc(user.uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) {
        return UsuarioPerfil(
          uid: user.uid,
          nombre: (user.displayName?.trim().isNotEmpty ?? false)
              ? user.displayName!.trim()
              : 'Usuario VESPERA',
          correo: user.email ?? '',
          plan: UsuarioPerfil.planesDisponibles.last,
          creadoEn: user.metadata.creationTime,
        );
      }
      return UsuarioPerfil.fromMap(data, uid: user.uid);
    });
  }

  /// Convierte excepciones de Firebase en mensajes claros en español.
  static String mensajeError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Correo o contraseña incorrectos.';
        case 'invalid-email':
          return 'El correo electrónico no tiene un formato válido.';
        case 'email-already-in-use':
          return 'Ya existe una cuenta registrada con ese correo.';
        case 'weak-password':
          return 'La contraseña es demasiado débil. Usa al menos 6 caracteres.';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada.';
        case 'too-many-requests':
          return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
        case 'network-request-failed':
          return 'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.';
        case 'operation-not-allowed':
          return 'El acceso con correo y contraseña no está habilitado en Firebase.';
        default:
          return 'Error de autenticación (${error.code}). Inténtalo nuevamente.';
      }
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'No tienes permisos para realizar esta acción en Firestore.';
        case 'unavailable':
          return 'Servicio temporalmente no disponible. Revisa tu conexión.';
        default:
          return 'Error de Firebase (${error.code}).';
      }
    }
    return 'Ocurrió un error inesperado. Inténtalo de nuevo.';
  }
}
