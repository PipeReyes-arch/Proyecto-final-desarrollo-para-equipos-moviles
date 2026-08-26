import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notificacion_model.dart';

/// Maneja la colección "notificaciones" de Firestore: se usa para avisar
/// al Colaborador cuando RRHH cambia el estado de uno de sus trámites.
class NotificacionService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('notificaciones');

  Future<void> crearNotificacion({
    required String destinatarioUid,
    required String idSolicitud,
    required String mensaje,
  }) async {
    final docRef = _col.doc();
    await docRef.set(NotificacionModel(
      id: docRef.id,
      destinatarioUid: destinatarioUid,
      idSolicitud: idSolicitud,
      mensaje: mensaje,
      fecha: DateTime.now(),
    ).toFirestore());
  }

  Stream<List<NotificacionModel>> obtenerNotificacionesDeUsuario(String uid) {
    return _col
        .where('destinatarioUid', isEqualTo: uid)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => NotificacionModel.fromFirestore(d.data(), d.id))
            .toList());
  }

  Stream<int> contarNoLeidas(String uid) {
    return _col
        .where('destinatarioUid', isEqualTo: uid)
        .where('leida', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  Future<void> marcarLeida(String id) async {
    await _col.doc(id).update({'leida': true});
  }
}
