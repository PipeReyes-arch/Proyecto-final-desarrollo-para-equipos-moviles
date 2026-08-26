import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/historial_model.dart';

/// Maneja la colección "historial" de Firestore: registra cada cambio
/// de estado que RRHH realiza sobre una solicitud, garantizando la
/// trazabilidad exigida por el manual.
class HistorialService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('historial');

  Future<void> registrarCambio({
    required String idSolicitud,
    required String estadoAnterior,
    required String estadoNuevo,
    required String usuarioCambio,
  }) async {
    final docRef = _col.doc();
    await docRef.set(HistorialModel(
      idHistorial: docRef.id,
      idSolicitud: idSolicitud,
      estadoAnterior: estadoAnterior,
      estadoNuevo: estadoNuevo,
      fecha: DateTime.now(),
      usuarioCambio: usuarioCambio,
    ).toFirestore());
  }

  Stream<List<HistorialModel>> obtenerHistorialDeSolicitud(String idSolicitud) {
    return _col
        .where('id_solicitud', isEqualTo: idSolicitud)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => HistorialModel.fromFirestore(d.data(), d.id))
            .toList());
  }
}
