import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/solicitud_model.dart';
import '../../models/notificacion_model.dart';
import '../../services/solicitud_service.dart';
import '../../services/notificacion_service.dart';
import '../../widgets/app_bar_logout.dart';
import 'crear_solicitud_screen.dart';
import 'mis_solicitudes_screen.dart';

class TrabajadorDashboard extends StatelessWidget {
  final UserModel usuario;
  const TrabajadorDashboard({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    final service = SolicitudService();
    final notifService = NotificacionService();

    return Scaffold(
      appBar: buildAppBarConLogout(
        context,
        'Mi panel',
        acciones: [
          StreamBuilder<int>(
            stream: notifService.contarNoLeidas(usuario.uid),
            builder: (context, snap) {
              final noLeidas = snap.data ?? 0;
              return IconButton(
                tooltip: 'Notificaciones',
                icon: Badge(
                  label: Text('$noLeidas'),
                  isLabelVisible: noLeidas > 0,
                  child: const Icon(Icons.notifications_outlined),
                ),
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => _NotificacionesSheet(uid: usuario.uid),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nueva solicitud'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CrearSolicitudScreen()),
        ),
      ),
      body: StreamBuilder<List<SolicitudModel>>(
        stream: service.obtenerSolicitudesDeTrabajador(usuario.uid),
        builder: (context, snapshot) {
          final lista = snapshot.data ?? [];
          final pendientes = lista.where((s) => s.estado == SolicitudEstados.pendiente).length;
          final enRevision = lista.where((s) => s.estado == SolicitudEstados.enRevision).length;
          final aprobadas = lista.where((s) => s.estado == SolicitudEstados.aprobada).length;
          final rechazadas = lista.where((s) => s.estado == SolicitudEstados.rechazada).length;
          final finalizadas = lista.where((s) => s.estado == SolicitudEstados.finalizada).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Hola, ${usuario.nombre}',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.3,
                children: [
                  _Contador(titulo: 'Pendientes', valor: pendientes, color: Colors.orange),
                  _Contador(titulo: 'En revisión', valor: enRevision, color: Colors.amber.shade800),
                  _Contador(titulo: 'Aprobadas', valor: aprobadas, color: Colors.green),
                  _Contador(titulo: 'Rechazadas', valor: rechazadas, color: Colors.red),
                  _Contador(titulo: 'Finalizadas', valor: finalizadas, color: Colors.blue),
                ],
              ),
              const SizedBox(height: 24),
              ListTile(
                tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.history),
                title: const Text('Ver historial completo'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MisSolicitudesScreen()),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  final String titulo;
  final int valor;
  final Color color;
  const _Contador({required this.titulo, required this.valor, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$valor', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color)),
            const SizedBox(height: 4),
            Text(titulo, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _NotificacionesSheet extends StatelessWidget {
  final String uid;
  const _NotificacionesSheet({required this.uid});

  @override
  Widget build(BuildContext context) {
    final service = NotificacionService();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Notificaciones', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            Expanded(
              child: StreamBuilder<List<NotificacionModel>>(
                stream: service.obtenerNotificacionesDeUsuario(uid),
                builder: (context, snapshot) {
                  final lista = snapshot.data ?? [];
                  if (lista.isEmpty) {
                    return const Center(child: Text('No tenés notificaciones.'));
                  }
                  return ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (context, i) {
                      final n = lista[i];
                      return ListTile(
                        leading: Icon(
                          n.leida ? Icons.notifications_none : Icons.notifications_active,
                          color: n.leida ? Colors.grey : Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(n.mensaje),
                        subtitle: Text('${n.fecha.day}/${n.fecha.month}/${n.fecha.year}'),
                        onTap: () => service.marcarLeida(n.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
