import 'package:cloud_firestore/cloud_firestore.dart';

/// Representa un registro de la tabla HISTORIAL descrita en el manual:
/// (id_historial, id_solicitud, estado_anterior, estado_nuevo, fecha,
/// usuario_cambio). Cada acción del administrador (RRHH) sobre una
/// solicitud genera automáticamente una entrada aquí, garantizando la
/// trazabilidad de los cambios.
class HistorialModel {
  final String idHistorial;
  final String idSolicitud;
  final String estadoAnterior;
  final String estadoNuevo;
  final DateTime fecha;
  final String usuarioCambio;

  HistorialModel({
    required this.idHistorial,
    required this.idSolicitud,
    required this.estadoAnterior,
    required this.estadoNuevo,
    required this.fecha,
    required this.usuarioCambio,
  });

  factory HistorialModel.fromFirestore(Map<String, dynamic> data, String id) {
    return HistorialModel(
      idHistorial: id,
      idSolicitud: data['id_solicitud'] ?? '',
      estadoAnterior: data['estado_anterior'] ?? '',
      estadoNuevo: data['estado_nuevo'] ?? '',
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      usuarioCambio: data['usuario_cambio'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id_historial': idHistorial,
      'id_solicitud': idSolicitud,
      'estado_anterior': estadoAnterior,
      'estado_nuevo': estadoNuevo,
      'fecha': Timestamp.fromDate(fecha),
      'usuario_cambio': usuarioCambio,
    };
  }
}
