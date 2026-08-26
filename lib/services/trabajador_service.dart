import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trabajador_model.dart';

/// Maneja la colección "trabajadores" de Firestore.
class TrabajadorService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('trabajadores');

  /// Crea un trabajador nuevo. Genera automáticamente el trabajadorId.
  Future<String> crearTrabajador(TrabajadorModel trabajador) async {
    final docRef = _col.doc();
    final data = trabajador.toFirestore();
    data['trabajadorId'] = docRef.id;
    await docRef.set(data);
    return docRef.id;
  }

  /// Stream con todos los trabajadores (para listados en tiempo real).
  Stream<List<TrabajadorModel>> obtenerTrabajadores() {
    return _col.orderBy('nombre').snapshots().map((snap) => snap.docs
        .map((d) => TrabajadorModel.fromFirestore(d.data(), d.id))
        .toList());
  }

  Future<TrabajadorModel?> obtenerPorUid(String uid) async {
    final query = await _col.where('uid', isEqualTo: uid).limit(1).get();
    if (query.docs.isEmpty) return null;
    final d = query.docs.first;
    return TrabajadorModel.fromFirestore(d.data(), d.id);
  }

  Future<TrabajadorModel?> obtenerPorId(String trabajadorId) async {
    final doc = await _col.doc(trabajadorId).get();
    if (!doc.exists) return null;
    return TrabajadorModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<void> actualizarTrabajador(
      String trabajadorId, Map<String, dynamic> datos) async {
    await _col.doc(trabajadorId).update(datos);
  }

  Future<void> cambiarEstado(String trabajadorId, String nuevoEstado) async {
    await _col.doc(trabajadorId).update({'estado': nuevoEstado});
  }

  /// Cantidad de trabajadores activos (para el dashboard de RRHH).
  Future<int> contarActivos() async {
    final query = await _col.where('estado', isEqualTo: 'activo').get();
    return query.docs.length;
  }
}
