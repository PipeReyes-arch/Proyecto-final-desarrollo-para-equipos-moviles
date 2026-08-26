import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../models/user_model.dart';
import '../models/trabajador_model.dart';

/// PANTALLA TEMPORAL — solo para crear los datos iniciales de prueba,
/// usando usuarios internos y contraseñas de prueba.
///
/// CÓMO USARLA:
/// 1. En main.dart, cambiá momentáneamente `home: const AuthGate()`
///    por `home: const SeedScreen()`.
/// 2. Corré la app (flutter run), tocá el botón "Crear datos iniciales".
/// 3. Cuando termine, volvé a poner `home: const AuthGate()` en main.dart
///    y borrá esta carpeta lib/seed/ (o dejala, pero no la uses en producción).
///
/// Crea:
///  - 3 usuarios de RRHH (rol = rrhh)
///  - 2 colaboradores de prueba (con su propio usuario en Authentication
///    y su documento correspondiente en Firestore)
class SeedScreen extends StatefulWidget {
  const SeedScreen({super.key});

  @override
  State<SeedScreen> createState() => _SeedScreenState();
}

class _SeedScreenState extends State<SeedScreen> {
  String _log = '';
  bool _cargando = false;

  void _agregarLog(String texto) {
    setState(() => _log += '$texto\n');
  }

  Future<void> _crearDatosIniciales() async {
    setState(() {
      _cargando = true;
      _log = '';
    });

    // Usamos una segunda instancia de Firebase para crear los usuarios
    // sin cerrar la sesión del usuario que esté logueado actualmente
    // (por ejemplo, si estás corriendo esto ya logueado con otra cuenta).
    FirebaseApp appSecundaria;
    try {
      appSecundaria = Firebase.app('seedApp');
    } catch (_) {
      appSecundaria = await Firebase.initializeApp(
        name: 'seedApp',
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    final authSecundario = FirebaseAuth.instanceFor(app: appSecundaria);
    final firestore = FirebaseFirestore.instance;

    try {
      // ---------- 1. Usuarios de RRHH ----------
      const responsables = [
        ('Felipe Reyes', 'felipe.reyes'),
        ('Nicolas Garcia', 'nicolas.garcia'),
        ('Catalina Amaya', 'catalina.amaya'),
      ];
      for (final responsable in responsables) {
        _agregarLog('Creando usuario de RRHH: ${responsable.$1}...');
        final cred = await authSecundario.createUserWithEmailAndPassword(
          email: _emailTecnico(responsable.$2),
          password: '12345678',
        );
        final uid = cred.user!.uid;
        await firestore
            .collection('users')
            .doc(uid)
            .set(
              UserModel(
                uid: uid,
                nombre: responsable.$1,
                usuario: responsable.$2,
                rol: UserRoles.rrhh,
                estado: UserEstados.activo,
                fechaCreacion: DateTime.now(),
              ).toFirestore(),
            );
        _agregarLog('✔ RRHH creado: ${responsable.$2} / 12345678');
      }

      // ---------- 2. Colaborador de prueba 1 ----------
      _agregarLog('Creando colaborador 1...');
      final col1Cred = await authSecundario.createUserWithEmailAndPassword(
        email: _emailTecnico('prueba.colaborador'),
        password: 'Colaborador123',
      );
      final col1Uid = col1Cred.user!.uid;

      await firestore
          .collection('users')
          .doc(col1Uid)
          .set(
            UserModel(
              uid: col1Uid,
              nombre: 'Juan Pérez',
              usuario: 'prueba.colaborador',
              rol: UserRoles.colaborador,
              estado: UserEstados.activo,
              fechaCreacion: DateTime.now(),
            ).toFirestore(),
          );

      final docTrab1 = firestore.collection('trabajadores').doc();
      await docTrab1.set(
        TrabajadorModel(
          trabajadorId: docTrab1.id,
          uid: col1Uid,
          nombre: 'Juan',
          apellido: 'Pérez',
          documento: '1000111222',
          email: 'prueba.colaborador@empresa.com',
          telefono: '3001234567',
          cargo: 'Desarrollador',
          departamento: 'Tecnología',
          fechaIngreso: DateTime.now(),
          estado: 'activo',
        ).toFirestore(),
      );
      _agregarLog(
        '✔ Colaborador 1 creado: prueba.colaborador / Colaborador123',
      );

      // ---------- 3. Colaborador de prueba 2 ----------
      _agregarLog('Creando colaborador 2...');
      final col2Cred = await authSecundario.createUserWithEmailAndPassword(
        email: _emailTecnico('prueba.colaborador2'),
        password: 'Colaborador123',
      );
      final col2Uid = col2Cred.user!.uid;

      await firestore
          .collection('users')
          .doc(col2Uid)
          .set(
            UserModel(
              uid: col2Uid,
              nombre: 'María Gómez',
              usuario: 'prueba.colaborador2',
              rol: UserRoles.colaborador,
              estado: UserEstados.activo,
              fechaCreacion: DateTime.now(),
            ).toFirestore(),
          );

      final docTrab2 = firestore.collection('trabajadores').doc();
      await docTrab2.set(
        TrabajadorModel(
          trabajadorId: docTrab2.id,
          uid: col2Uid,
          nombre: 'María',
          apellido: 'Gómez',
          documento: '1000333444',
          email: 'prueba.colaborador2@empresa.com',
          telefono: '3007654321',
          cargo: 'Analista',
          departamento: 'Administración',
          fechaIngreso: DateTime.now(),
          estado: 'activo',
        ).toFirestore(),
      );
      _agregarLog(
        '✔ Colaborador 2 creado: prueba.colaborador2 / Colaborador123',
      );

      _agregarLog(
        '\n¡Listo! Ya podés cerrar esta pantalla y volver a AuthGate en main.dart.',
      );
    } catch (e) {
      _agregarLog('✖ Error: $e');
    } finally {
      await authSecundario.signOut();
      setState(() => _cargando = false);
    }
  }

  String _emailTecnico(String usuario) => '$usuario@cuentas.rrhh.invalid';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear datos iniciales (temporal)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: _cargando ? null : _crearDatosIniciales,
              child: _cargando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear datos iniciales'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  _log,
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
