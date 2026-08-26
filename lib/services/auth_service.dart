import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

/// Encapsula toda la lógica de Firebase Authentication.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Usuario actualmente autenticado (o null si no hay sesión).
  User? get currentUser => _auth.currentUser;

  /// Stream que emite cada vez que cambia el estado de autenticación.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Inicia sesión con el usuario interno y contraseña.
  /// Lanza [AuthException] con un mensaje entendible en caso de error.
  Future<User?> login(String usuario, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: _emailTecnico(usuario),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensajeError(e.code));
    }
  }

  /// Crea una cuenta sin cambiar la sesión activa de RRHH.
  Future<User?> crearUsuarioPorRRHH(String usuario, String password) async {
    FirebaseApp appSecundaria;
    FirebaseAuth? authSecundario;
    try {
      try {
        appSecundaria = Firebase.app('altaUsuarioApp');
      } catch (_) {
        appSecundaria = await Firebase.initializeApp(
          name: 'altaUsuarioApp',
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      authSecundario = FirebaseAuth.instanceFor(app: appSecundaria);
      final credential = await authSecundario.createUserWithEmailAndPassword(
        email: _emailTecnico(usuario),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensajeError(e.code));
    } finally {
      await authSecundario?.signOut();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String _emailTecnico(String usuario) {
    final normalizado = usuario.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9._-]+'),
      '.',
    );
    return '$normalizado@cuentas.rrhh.invalid';
  }

  // Mensajes de error tal como los define el manual de usuario.
  String _mensajeError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Usuario o Contraseña Incorrectos';
      case 'invalid-email':
        return 'El usuario ingresado no es válido.';
      case 'user-disabled':
        return 'Este usuario está deshabilitado.';
      case 'email-already-in-use':
        return 'Ese usuario ya está registrado.';
      case 'weak-password':
        return 'La contraseña es demasiado débil (mínimo 6 caracteres).';
      case 'too-many-requests':
        return 'Demasiados intentos. Intentá de nuevo más tarde.';
      default:
        return 'Ocurrió un error de autenticación ($code).';
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}
