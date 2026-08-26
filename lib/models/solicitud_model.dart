import 'package:cloud_firestore/cloud_firestore.dart';

/// Tipos de trámite que puede seleccionar el Colaborador, tal como los
/// enumera el manual: Certificado laboral, Desprendible de pago,
/// Certificado de ingresos, Vacaciones, Licencia, Permisos,
/// Actualización de datos, Otra solicitud.
class SolicitudTipos {
  static const String certificadoLaboral = 'certificado_laboral';
  static const String desprendiblePago = 'desprendible_pago';
  static const String certificadoIngresos = 'certificado_ingresos';
  static const String vacaciones = 'vacaciones';
  static const String licencia = 'licencia';
  static const String permisos = 'permisos';
  static const String actualizacionDatos = 'actualizacion_datos';
  static const String otra = 'otra_solicitud';

  static const List<String> todos = [
    certificadoLaboral,
    desprendiblePago,
    certificadoIngresos,
    vacaciones,
    licencia,
    permisos,
    actualizacionDatos,
    otra,
  ];

  static String etiqueta(String tipo) {
    switch (tipo) {
      case certificadoLaboral:
        return 'Certificado laboral';
      case desprendiblePago:
        return 'Desprendible de pago';
      case certificadoIngresos:
        return 'Certificado de ingresos';
      case vacaciones:
        return 'Vacaciones';
      case licencia:
        return 'Licencia';
      case permisos:
        return 'Permisos';
      case actualizacionDatos:
        return 'Actualización de datos';
      case otra:
      default:
        return 'Otra solicitud';
    }
  }
}

/// Ciclo de vida de una solicitud, tal como lo describe el manual:
/// Pendiente -> En revisión -> Aprobada / Rechazada -> Finalizada.
class SolicitudEstados {
  static const String pendiente = 'pendiente';
  static const String enRevision = 'en_revision';
  static const String aprobada = 'aprobada';
  static const String rechazada = 'rechazada';
  static const String finalizada = 'finalizada';

  static const List<String> todos = [
    pendiente,
    enRevision,
    aprobada,
    rechazada,
    finalizada,
  ];

  static String etiqueta(String estado) {
    switch (estado) {
      case pendiente:
        return 'Pendiente';
      case enRevision:
        return 'En revisión';
      case aprobada:
        return 'Aprobada';
      case rechazada:
        return 'Rechazada';
      case finalizada:
        return 'Finalizada';
      default:
        return estado;
    }
  }
}

class SolicitudModel {
  final String solicitudId; // id_solicitud
  final String trabajadorId;
  final String trabajadorUid;
  final String tipo;
  final String asunto;
  final String descripcion;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final String documentoUrl; // adjunto
  final String documentoNombre;
  final String estado;
  final DateTime fechaCreacion;
  final String respuestaRRHH; // observaciones del estado
  final String revisadoPor;
  final DateTime? fechaRespuesta;

  // Campos auxiliares para mostrar en pantalla (no se guardan en Firestore)
  final String? nombreTrabajador;

  SolicitudModel({
    required this.solicitudId,
    required this.trabajadorId,
    required this.trabajadorUid,
    required this.tipo,
    required this.asunto,
    required this.descripcion,
    this.fechaInicio,
    this.fechaFin,
    this.documentoUrl = '',
    this.documentoNombre = '',
    this.estado = SolicitudEstados.pendiente,
    required this.fechaCreacion,
    this.respuestaRRHH = '',
    this.revisadoPor = '',
    this.fechaRespuesta,
    this.nombreTrabajador,
  });

  factory SolicitudModel.fromFirestore(Map<String, dynamic> data, String id) {
    return SolicitudModel(
      solicitudId: id,
      trabajadorId: data['trabajadorId'] ?? '',
      trabajadorUid: data['trabajadorUid'] ?? '',
      tipo: data['tipo'] ?? SolicitudTipos.otra,
      asunto: data['asunto'] ?? data['motivo'] ?? '',
      descripcion: data['descripcion'] ?? '',
      fechaInicio: (data['fechaInicio'] as Timestamp?)?.toDate(),
      fechaFin: (data['fechaFin'] as Timestamp?)?.toDate(),
      documentoUrl: data['documentoUrl'] ?? '',
      documentoNombre: data['documentoNombre'] ?? '',
      estado: data['estado'] ?? SolicitudEstados.pendiente,
      fechaCreacion:
          (data['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
      respuestaRRHH: data['respuestaRRHH'] ?? '',
      revisadoPor: data['revisadoPor'] ?? '',
      fechaRespuesta: (data['fechaRespuesta'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'solicitudId': solicitudId,
      'trabajadorId': trabajadorId,
      'trabajadorUid': trabajadorUid,
      'tipo': tipo,
      'asunto': asunto,
      'descripcion': descripcion,
      'fechaInicio': fechaInicio != null ? Timestamp.fromDate(fechaInicio!) : null,
      'fechaFin': fechaFin != null ? Timestamp.fromDate(fechaFin!) : null,
      'documentoUrl': documentoUrl,
      'documentoNombre': documentoNombre,
      'estado': estado,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
      'respuestaRRHH': respuestaRRHH,
      'revisadoPor': revisadoPor,
      'fechaRespuesta':
          fechaRespuesta != null ? Timestamp.fromDate(fechaRespuesta!) : null,
    };
  }
}
