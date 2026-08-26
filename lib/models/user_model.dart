import 'package:cloud_firestore/cloud_firestore.dart';

/// Roles posibles para un usuario del sistema.
/// El manual define exactamente 2 roles: Colaborador y Recursos Humanos (RRHH).
class UserRoles {
  static const String colaborador = 'colaborador';
  static const String rrhh = 'rrhh';

  static const List<String> todos = [colaborador, rrhh];

  static String etiqueta(String rol) {
    switch (rol) {
      case rrhh:
        return 'Recursos Humanos';
      case colaborador:
      default:
        return 'Colaborador';
    }
  }
}

/// Estados posibles para un usuario.
class UserEstados {
  static const String activo = 'activo';
  static const String inactivo = 'inactivo';
}

/// Representa un registro de usuario del sistema.
///
/// La contraseña NUNCA se guarda en Firestore por seguridad: queda
/// gestionada y cifrada por Firebase Authentication, que cumple el mismo
/// rol que "la tabla de contraseñas" a nivel funcional.
class UserModel {
  final String uid; // id_usuario
  final String nombre;
  final String usuario; // identificador interno asignado por RRHH
  final String rol;
  final String estado;
  final DateTime fechaCreacion;

  UserModel({
    required this.uid,
    required this.nombre,
    required this.usuario,
    required this.rol,
    required this.estado,
    required this.fechaCreacion,
  });

  String get nombreCompleto => nombre;

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      uid: id,
      nombre: data['nombre'] ?? '',
      usuario:
          data['usuario'] ??
          data['username'] ??
          data['correo'] ??
          data['email'] ??
          '',
      rol: data['rol'] ?? UserRoles.colaborador,
      estado: data['estado'] ?? UserEstados.activo,
      fechaCreacion:
          (data['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id_usuario': uid,
      'uid': uid,
      'nombre': nombre,
      'usuario': usuario,
      'rol': rol,
      'estado': estado,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }
}
