import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Maneja la colección "users" de Firestore.
class UserService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('users');

  /// Obtiene el documento del usuario por su UID.
  Future<UserModel?> obtenerUsuario(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc.data()!, doc.id);
  }

  /// Devuelve solo el rol del usuario (útil para redirección rápida).
  Future<String?> obtenerRol(String uid) async {
    final user = await obtenerUsuario(uid);
    return user?.rol;
  }

  /// Crea el documento de usuario en Firestore. El ID del documento
  /// debe ser el UID entregado por Firebase Authentication.
  Future<void> crearUsuario(UserModel usuario) async {
    await _col.doc(usuario.uid).set(usuario.toFirestore());
  }

  /// Actualiza campos puntuales del usuario.
  Future<void> actualizarUsuario(String uid, Map<String, dynamic> datos) async {
    await _col.doc(uid).update(datos);
  }

  Stream<UserModel?> streamUsuario(String uid) {
    return _col.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc.data()!, doc.id);
    });
  }
}
