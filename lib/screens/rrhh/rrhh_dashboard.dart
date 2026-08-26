import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/solicitud_model.dart';
import '../../services/trabajador_service.dart';
import '../../services/solicitud_service.dart';
import '../../widgets/app_bar_logout.dart';
import 'trabajadores_screen.dart';
import 'solicitudes_screen.dart';
import '../login/register_screen.dart';

class RRHHDashboard extends StatelessWidget {
  final UserModel usuario;
  const RRHHDashboard({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    final trabajadorService = TrabajadorService();
    final solicitudService = SolicitudService();

    return Scaffold(
      appBar: buildAppBarConLogout(context, 'Panel de RRHH'),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Hola, ${usuario.nombre}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _TarjetaContador(
                  titulo: 'Trabajadores activos',
                  icono: Icons.groups,
                  color: Colors.blue,
                  futuro: trabajadorService.contarActivos(),
                ),
                _TarjetaContador(
                  titulo: 'Pendientes',
                  icono: Icons.hourglass_empty,
                  color: Colors.orange,
                  futuro: solicitudService.contarPorEstado(
                    SolicitudEstados.pendiente,
                  ),
                ),
                _TarjetaContador(
                  titulo: 'En revisión',
                  icono: Icons.search,
                  color: Colors.amber,
                  futuro: solicitudService.contarPorEstado(
                    SolicitudEstados.enRevision,
                  ),
                ),
                _TarjetaContador(
                  titulo: 'Aprobadas',
                  icono: Icons.check_circle,
                  color: Colors.green,
                  futuro: solicitudService.contarPorEstado(
                    SolicitudEstados.aprobada,
                  ),
                ),
                _TarjetaContador(
                  titulo: 'Rechazadas',
                  icono: Icons.cancel,
                  color: Colors.red,
                  futuro: solicitudService.contarPorEstado(
                    SolicitudEstados.rechazada,
                  ),
                ),
                _TarjetaContador(
                  titulo: 'Finalizadas',
                  icono: Icons.task_alt,
                  color: Colors.indigo,
                  futuro: solicitudService.contarPorEstado(
                    SolicitudEstados.finalizada,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ListTile(
              tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.people_alt),
              title: const Text('Gestión de trabajadores'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TrabajadoresScreen()),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.person_add_alt_1),
              title: const Text('Registrar usuario'),
              subtitle: const Text('Asignar usuario, contraseña y permisos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: const Icon(Icons.assignment),
              title: const Text('Solicitudes'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SolicitudesScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaContador extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final Future<int> futuro;

  const _TarjetaContador({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.futuro,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: color, size: 28),
            const SizedBox(height: 8),
            FutureBuilder<int>(
              future: futuro,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }
                return Text(
                  '${snapshot.data}',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
            const SizedBox(height: 4),
            Text(titulo, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
