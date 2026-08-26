import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _authService = AuthService();

  bool _cargando = false;
  String? _error;
  bool _verPassword = false;
  int _intentosFallidos = 0;
  int _segundosBloqueo = 0;
  Timer? _temporizadorBloqueo;

  @override
  void dispose() {
    _usuarioCtrl.dispose();
    _passCtrl.dispose();
    _temporizadorBloqueo?.cancel();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (_segundosBloqueo > 0) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await _authService.login(_usuarioCtrl.text, _passCtrl.text);
      _intentosFallidos = 0;
      // La navegación la resuelve automáticamente el AuthGate en main.dart.
    } on AuthException catch (e) {
      if (!mounted) return;
      _intentosFallidos++;
      if (_intentosFallidos >= 3) {
        _iniciarBloqueo();
      } else {
        setState(() {
          _error = '${e.message}\nIntento $_intentosFallidos de 3.';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Ocurrió un error inesperado.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _iniciarBloqueo() {
    _temporizadorBloqueo?.cancel();
    setState(() {
      _segundosBloqueo = 30;
      _error = 'Demasiados intentos fallidos. Acceso bloqueado.';
    });
    _temporizadorBloqueo = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_segundosBloqueo <= 1) {
        timer.cancel();
        setState(() {
          _segundosBloqueo = 0;
          _intentosFallidos = 0;
          _error = null;
        });
      } else {
        setState(() => _segundosBloqueo--);
      }
    });
  }

  Future<void> _recuperarPassword() async {
    setState(() => _error = 'La contraseña debe ser restablecida por RRHH.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.business_center,
                    size: 56,
                    color: Color(0xFF6D1B2C),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Gestión de RRHH',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _usuarioCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Usuario',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresá tu usuario'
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
                        ? 'Mínimo 6 caracteres'
                        : null,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _cargando || _segundosBloqueo > 0
                          ? null
                          : _iniciarSesion,
                      child: _cargando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : _segundosBloqueo > 0
                          ? Text('Reintentar en $_segundosBloqueo s')
                          : const Text('Iniciar sesión'),
                    ),
                  ),
                  TextButton(
                    onPressed: _recuperarPassword,
                    child: const Text('¿Olvidaste tu contraseña?'),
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
