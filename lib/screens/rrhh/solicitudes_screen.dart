import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/solicitud_model.dart';
import '../../models/historial_model.dart';
import '../../services/solicitud_service.dart';
import '../../services/historial_service.dart';

/// Panel de RRHH (manual, sección Administrador: Recursos Humanos):
/// - Consulta general y filtrado de todas las solicitudes.
/// - Revisión de información y adjuntos.
/// - Gestión de estados: Marcar en revisión, Aprobar (Aprobada/Finalizada),
///   Rechazar.
/// - Auditoría e historial visible por solicitud.
/// Restricción: nunca se edita aquí el asunto ni la descripción originales
/// del colaborador; solo se gestiona el estado y las observaciones.
class SolicitudesScreen extends StatefulWidget {
  const SolicitudesScreen({super.key});

  @override
  State<SolicitudesScreen> createState() => _SolicitudesScreenState();
}

class _SolicitudesScreenState extends State<SolicitudesScreen> {
  String _filtroEstado = 'todos';

  @override
  Widget build(BuildContext context) {
    final service = SolicitudService();
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitudes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chipFiltro('todos', 'Todas'),
                  const SizedBox(width: 8),
                  ...SolicitudEstados.todos.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _chipFiltro(e, SolicitudEstados.etiqueta(e)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<SolicitudModel>>(
              stream: _filtroEstado == 'todos'
                  ? service.obtenerTodasLasSolicitudes()
                  : service.obtenerPorEstado(_filtroEstado),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final lista = snapshot.data ?? [];
                if (lista.isEmpty) {
                  return const Center(child: Text('No hay solicitudes registradas.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: lista.length,
                  itemBuilder: (context, i) => _TarjetaSolicitud(solicitud: lista[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipFiltro(String valor, String etiqueta) {
    final seleccionado = _filtroEstado == valor;
    return ChoiceChip(
      label: Text(etiqueta),
      selected: seleccionado,
      onSelected: (_) => setState(() => _filtroEstado = valor),
    );
  }
}

class _TarjetaSolicitud extends StatelessWidget {
  final SolicitudModel solicitud;
  const _TarjetaSolicitud({required this.solicitud});

  Color _colorEstado(String estado) {
    switch (estado) {
      case SolicitudEstados.aprobada:
        return Colors.green;
      case SolicitudEstados.finalizada:
        return Colors.blue;
      case SolicitudEstados.rechazada:
        return Colors.red;
      case SolicitudEstados.enRevision:
        return Colors.amber.shade800;
      default:
        return Colors.orange;
    }
  }

  Future<void> _abrirDocumento(BuildContext context) async {
    final uri = Uri.tryParse(solicitud.documentoUrl);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el documento adjunto.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = SolicitudService();
    final formatoFecha = DateFormat('dd/MM/yyyy');
    final tieneFechas = solicitud.fechaInicio != null && solicitud.fechaFin != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${SolicitudTipos.etiqueta(solicitud.tipo)} · ${solicitud.asunto}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text(SolicitudEstados.etiqueta(solicitud.estado)),
                  backgroundColor: _colorEstado(solicitud.estado).withOpacity(0.15),
                  labelStyle: TextStyle(color: _colorEstado(solicitud.estado)),
                ),
              ],
            ),
            if (tieneFechas) ...[
              const SizedBox(height: 6),
              Text(
                  '${formatoFecha.format(solicitud.fechaInicio!)} - ${formatoFecha.format(solicitud.fechaFin!)}'),
            ],
            if (solicitud.descripcion.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(solicitud.descripcion, style: Theme.of(context).textTheme.bodySmall),
            ],
            if (solicitud.documentoUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _abrirDocumento(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_file, size: 18, color: Colors.blueGrey),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        solicitud.documentoNombre.isNotEmpty
                            ? solicitud.documentoNombre
                            : 'Ver documento adjunto',
                        style: const TextStyle(
                            color: Colors.blueGrey, decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (solicitud.respuestaRRHH.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Observación RRHH: ${solicitud.respuestaRRHH}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (solicitud.estado == SolicitudEstados.pendiente)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.search),
                    label: const Text('Marcar en revisión'),
                    onPressed: () => _marcarEnRevision(context, service),
                  ),
                if (solicitud.estado == SolicitudEstados.pendiente ||
                    solicitud.estado == SolicitudEstados.enRevision) ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Rechazar'),
                    onPressed: () => _responder(context, service, aprobar: false),
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Aprobar'),
                    onPressed: () => _responder(context, service, aprobar: true),
                  ),
                ],
                TextButton.icon(
                  icon: const Icon(Icons.history, size: 18),
                  label: const Text('Historial'),
                  onPressed: () => _verHistorial(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _marcarEnRevision(BuildContext context, SolicitudService service) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    await service.marcarEnRevision(solicitudId: solicitud.solicitudId, usuarioCambio: uid);
  }

  Future<void> _responder(BuildContext context, SolicitudService service,
      {required bool aprobar}) async {
    final respuestaCtrl = TextEditingController();
    bool finalizarDirecto = false;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(aprobar ? 'Aprobar solicitud' : 'Rechazar solicitud'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: respuestaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observaciones del estado (opcional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              if (aprobar) ...[
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Marcar como Finalizada'),
                  value: finalizarDirecto,
                  onChanged: (v) => setStateDialog(() => finalizarDirecto = v ?? false),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
          ],
        ),
      ),
    );

    if (confirmar != true) return;

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (aprobar) {
      await service.aprobarSolicitud(
        solicitudId: solicitud.solicitudId,
        revisadoPor: uid,
        respuesta: respuestaCtrl.text,
        finalizar: finalizarDirecto,
      );
    } else {
      await service.rechazarSolicitud(
        solicitudId: solicitud.solicitudId,
        revisadoPor: uid,
        respuesta: respuestaCtrl.text,
      );
    }
  }

  void _verHistorial(BuildContext context) {
    final formatoFechaHora = DateFormat('dd/MM/yyyy HH:mm');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Historial de la solicitud',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ),
              Expanded(
                child: StreamBuilder<List<HistorialModel>>(
                  stream: HistorialService().obtenerHistorialDeSolicitud(solicitud.solicitudId),
                  builder: (context, snapshot) {
                    final lista = snapshot.data ?? [];
                    if (lista.isEmpty) {
                      return const Center(child: Text('Sin movimientos registrados.'));
                    }
                    return ListView.builder(
                      itemCount: lista.length,
                      itemBuilder: (context, i) {
                        final h = lista[i];
                        final anterior = h.estadoAnterior.isEmpty
                            ? 'Creación'
                            : SolicitudEstados.etiqueta(h.estadoAnterior);
                        return ListTile(
                          leading: const Icon(Icons.swap_horiz),
                          title:
                              Text('$anterior → ${SolicitudEstados.etiqueta(h.estadoNuevo)}'),
                          subtitle: Text(formatoFechaHora.format(h.fecha)),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
