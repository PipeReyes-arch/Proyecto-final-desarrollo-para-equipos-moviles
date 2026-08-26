import 'package:cloud_firestore/cloud_firestore.dart';

class TrabajadorModel {
  final String trabajadorId;
  final String uid;
  final String nombre;
  final String apellido;
  final String documento;
  final String email;
  final String telefono;
  final String cargo;
  final String departamento;
  final DateTime fechaIngreso;
  final String estado;

  TrabajadorModel({
    required this.trabajadorId,
    required this.uid,
    required this.nombre,
    required this.apellido,
    required this.documento,
    required this.email,
    required this.telefono,
    required this.cargo,
    required this.departamento,
    required this.fechaIngreso,
    required this.estado,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory TrabajadorModel.fromFirestore(Map<String, dynamic> data, String id) {
    return TrabajadorModel(
      trabajadorId: id,
      uid: data['uid'] ?? '',
      nombre: data['nombre'] ?? '',
      apellido: data['apellido'] ?? '',
      documento: data['documento'] ?? '',
      email: data['email'] ?? '',
      telefono: data['telefono'] ?? '',
      cargo: data['cargo'] ?? '',
      departamento: data['departamento'] ?? '',
      fechaIngreso:
          (data['fechaIngreso'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estado: data['estado'] ?? 'activo',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'trabajadorId': trabajadorId,
      'uid': uid,
      'nombre': nombre,
      'apellido': apellido,
      'documento': documento,
      'email': email,
      'telefono': telefono,
      'cargo': cargo,
      'departamento': departamento,
      'fechaIngreso': Timestamp.fromDate(fechaIngreso),
      'estado': estado,
    };
  }

  TrabajadorModel copyWith({
    String? nombre,
    String? apellido,
    String? documento,
    String? email,
    String? telefono,
    String? cargo,
    String? departamento,
    String? estado,
  }) {
    return TrabajadorModel(
      trabajadorId: trabajadorId,
      uid: uid,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      documento: documento ?? this.documento,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      cargo: cargo ?? this.cargo,
      departamento: departamento ?? this.departamento,
      fechaIngreso: fechaIngreso,
      estado: estado ?? this.estado,
    );
  }
}
