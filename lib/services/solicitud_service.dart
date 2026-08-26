
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/solicitud_model.dart';
import 'historial_service.dart';
import 'notificacion_service.dart';

/// Maneja la colección "solicitudes" de Firestore.
class SolicitudService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('solicitudes');
  final HistorialService _historial = HistorialService();
  final NotificacionService _notificaciones = NotificacionService();

  /// Crea una solicitud nueva. Siempre queda en estado "pendiente" y
  /// Firestore le asigna automáticamente su id_solicitud (id del documento).
  Future<void> crearSolicitud(SolicitudModel solicitud) async {
    final docRef = _col.doc();
    final data = solicitud.toFirestore();
    data['solicitudId'] = docRef.id;
    data['estado'] = SolicitudEstados.pendiente;
    data['fechaCreacion'] = Timestamp.now();
    await docRef.set(data);

    await _historial.registrarCambio(
      idSolicitud: docRef.id,
      estadoAnterior: '',
      estadoNuevo: SolicitudEstados.pendiente,
      usuarioCambio: solicitud.trabajadorUid,
    );
  }

  /// Solicitudes del colaborador autenticado (filtradas por su propio UID).
  /// El colaborador jamás puede ver solicitudes de otros usuarios.
  Stream<List<SolicitudModel>> obtenerSolicitudesDeTrabajador(String uid) {
    return _col
        .where('trabajadorUid', isEqualTo: uid)
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SolicitudModel.fromFirestore(d.data(), d.id))
            .toList());
  }

  /// Todas las solicitudes (solo para RRHH).
  Stream<List<SolicitudModel>> obtenerTodasLasSolicitudes() {
    return _col
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SolicitudModel.fromFirestore(d.data(), d.id))
            .toList());
  }

  Stream<List<SolicitudModel>> obtenerPorEstado(String estado) {
    return _col
        .where('estado', isEqualTo: estado)
        .orderBy('fechaCreacion', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SolicitudModel.fromFirestore(d.data(), d.id))
            .toList());
  }

  /// Cambia el estado de una solicitud, registra el movimiento en el
  /// HISTORIAL y notifica al colaborador correspondiente. Es el único
  /// punto por el que RRHH puede modificar una solicitud: nunca se
  /// tocan aquí el asunto ni la descripción originales del colaborador.
  Future<void> _cambiarEstado({
    required String solicitudId,
    required String estadoNuevo,
    required String usuarioCambio,
    String respuesta = '',
    required String mensajeNotificacion,
  }) async {
    final doc = await _col.doc(solicitudId).get();
    if (!doc.exists) return;
    final data = doc.data()!;
    final estadoAnterior = data['estado'] ?? SolicitudEstados.pendiente;
    final trabajadorUid = data['trabajadorUid'] ?? '';

    final update = <String, dynamic>{'estado': estadoNuevo};
    if (estadoNuevo != SolicitudEstados.enRevision) {
      update['respuestaRRHH'] = respuesta;
      update['revisadoPor'] = usuarioCambio;
      update['fechaRespuesta'] = Timestamp.now();
    }
    await _col.doc(solicitudId).update(update);

    await _historial.registrarCambio(
      idSolicitud: solicitudId,
      estadoAnterior: estadoAnterior,
      estadoNuevo: estadoNuevo,
      usuarioCambio: usuarioCambio,
    );

    if (trabajadorUid.isNotEmpty) {
      await _notificaciones.crearNotificacion(
        destinatarioUid: trabajadorUid,
        idSolicitud: solicitudId,
        mensaje: mensajeNotificacion,
      );
    }
  }

  /// RRHH marca la solicitud "En revisión" antes de decidir.
  Future<void> marcarEnRevision({
    required String solicitudId,
    required String usuarioCambio,
  }) {
    return _cambiarEstado(
      solicitudId: solicitudId,
      estadoNuevo: SolicitudEstados.enRevision,
      usuarioCambio: usuarioCambio,
      mensajeNotificacion: 'Tu solicitud pasó a estado "En revisión".',
    );
  }

  /// Aprueba la solicitud. Si [finalizar] es true, el estado final es
  /// "Finalizada" en lugar de "Aprobada" (ambos casos habilitados por
  /// el manual bajo la acción "Aprobar Solicitud").
  Future<void> aprobarSolicitud({
    required String solicitudId,
    required String revisadoPor,
    String respuesta = '',
    bool finalizar = false,
  }) {
    final estadoNuevo =
        finalizar ? SolicitudEstados.finalizada : SolicitudEstados.aprobada;
    return _cambiarEstado(
      solicitudId: solicitudId,
      estadoNuevo: estadoNuevo,
      usuarioCambio: revisadoPor,
      respuesta: respuesta,
      mensajeNotificacion:
          'Tu solicitud fue ${SolicitudEstados.etiqueta(estadoNuevo).toLowerCase()}.'
          '${respuesta.isNotEmpty ? ' Observación: $respuesta' : ''}',
    );
  }

  Future<void> rechazarSolicitud({
    required String solicitudId,
    required String revisadoPor,
    String respuesta = '',
  }) {
    return _cambiarEstado(
      solicitudId: solicitudId,
      estadoNuevo: SolicitudEstados.rechazada,
      usuarioCambio: revisadoPor,
      respuesta: respuesta,
      mensajeNotificacion:
          'Tu solicitud fue rechazada.${respuesta.isNotEmpty ? ' Observación: $respuesta' : ''}',
    );
  }

  Future<int> contarPorEstado(String estado) async {
    final query = await _col.where('estado', isEqualTo: estado).get();
    return query.docs.length;
  }
}
