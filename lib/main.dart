import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'models/user_model.dart';
import 'services/user_service.dart';
import 'screens/login/login_screen.dart';
import 'screens/rrhh/rrhh_dashboard.dart';
import 'screens/trabajador/trabajador_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de RRHH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6D1B2C)),
      ),
      home: const AuthGate(),
    );
  }
}

/// Punto de entrada que decide qué pantalla mostrar según el estado
/// de autenticación y el rol del usuario en Firestore.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final user = authSnapshot.data;
        if (user == null) {
          return const LoginScreen();
        }

        // Hay sesión activa: consultamos su rol en Firestore.
        return FutureBuilder<UserModel?>(
          future: UserService().obtenerUsuario(user.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }

            if (userSnapshot.hasError) {
              return _ErrorScreen(
                mensaje:
                    'No se pudo conectar con la base de datos.\n${userSnapshot.error}',
              );
            }

            final usuario = userSnapshot.data;
            if (usuario == null) {
              return const _ErrorScreen(
                mensaje:
                    'Tu usuario no tiene un perfil registrado en el sistema. '
                    'Contactá a un administrador.',
              );
            }

            // El manual define exactamente 2 roles: Colaborador y RRHH.
            switch (usuario.rol) {
              case UserRoles.rrhh:
                return RRHHDashboard(usuario: usuario);
              case UserRoles.colaborador:
              default:
                return TrabajadorDashboard(usuario: usuario);
            }
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String mensaje;
  const _ErrorScreen({required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(mensaje, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
