import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../models/user_model.dart';
import '../../models/trabajador_model.dart';
import '../../services/auth_service.dart';
import '../../services/trabajador_service.dart';
import '../../services/user_service.dart';

/// Pantalla de alta de cuentas disponible únicamente desde el panel de RRHH.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _usuarioCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _authService = AuthService();
  final _userService = UserService();
  final _trabajadorService = TrabajadorService();

  String _rol = UserRoles.colaborador;
  bool _cargando = false;
  String? _error;
  bool _verPassword = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _usuarioCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _error = 'Completar todos los campos');
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final user = await _authService.crearUsuarioPorRRHH(
        _usuarioCtrl.text.trim(),
        _passCtrl.text,
      );

      if (user == null) {
        setState(() => _error = 'No se pudo crear la cuenta.');
        return;
      }

      await _userService.crearUsuario(
        UserModel(
          uid: user.uid,
          nombre: _nombreCtrl.text.trim(),
          usuario: _usuarioCtrl.text.trim().toLowerCase(),
          rol: _rol,
          estado: UserEstados.activo,
          fechaCreacion: DateTime.now(),
        ),
      );

      if (_rol == UserRoles.colaborador) {
        final nombrePartes = _nombreCtrl.text.trim().split(RegExp(r'\s+'));
        final nombre = nombrePartes.first;
        final apellido = nombrePartes.length > 1
            ? nombrePartes.sublist(1).join(' ')
            : '';
        await _trabajadorService.crearTrabajador(
          TrabajadorModel(
            trabajadorId: '',
            uid: user.uid,
            nombre: nombre,
            apellido: apellido,
            documento: 'Pendiente',
            email: '',
            telefono: '',
            cargo: 'Pendiente de completar',
            departamento: 'Pendiente de completar',
            fechaIngreso: DateTime.now(),
            estado: 'activo',
          ),
        );
      }

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Registro exitoso'),
          content: Text(
            'El usuario ${_usuarioCtrl.text.trim().toLowerCase()} fue creado correctamente.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(
          () => _error = switch (e.code) {
            'permission-denied' =>
              'Firebase rechazó el perfil. Verifica que tu cuenta tenga rol RRHH.',
            'unavailable' => 'Firebase no está disponible. Revisa la conexión.',
            _ => 'No se pudo guardar el perfil en Firebase (${e.code}).',
          },
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Ocurrió un error inesperado: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.person_add_alt_1,
                    size: 56,
                    color: Color(0xFF6D1B2C),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Registro de cuenta',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Completar todos los campos'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usuarioCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Usuario interno',
                      hintText: 'nombre.apellido',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Completar todos los campos'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: !_verPassword,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _verPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _verPassword = !_verPassword),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Completar todos los campos'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Rol inicial / Asignación',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: _rol,
                    decoration: const InputDecoration(
                      labelText: 'Rol y permisos',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: UserRoles.colaborador,
                        child: Text('Colaborador'),
                      ),
                      DropdownMenuItem(
                        value: UserRoles.rrhh,
                        child: Text('Recursos Humanos'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _rol = v);
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _cargando ? null : _registrar,
                    child: _cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Registrar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
