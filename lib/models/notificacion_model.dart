import 'package:cloud_firestore/cloud_firestore.dart';

/// Notificación enviada al Colaborador cuando RRHH cambia el estado de
/// uno de sus trámites, tal como lo exige el manual: "Al cambiar el
/// estado de un trámite, el sistema envía una notificación con el
/// resultado al colaborador correspondiente."
class NotificacionModel {
  final String id;
  final String destinatarioUid;
  final String idSolicitud;
  final String mensaje;
  final bool leida;
  final DateTime fecha;

  NotificacionModel({
    required this.id,
    required this.destinatarioUid,
    required this.idSolicitud,
    required this.mensaje,
    this.leida = false,
    required this.fecha,
  });

  factory NotificacionModel.fromFirestore(Map<String, dynamic> data, String id) {
    return NotificacionModel(
      id: id,
      destinatarioUid: data['destinatarioUid'] ?? '',
      idSolicitud: data['idSolicitud'] ?? '',
      mensaje: data['mensaje'] ?? '',
      leida: data['leida'] ?? false,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'destinatarioUid': destinatarioUid,
      'idSolicitud': idSolicitud,
      'mensaje': mensaje,
      'leida': leida,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
