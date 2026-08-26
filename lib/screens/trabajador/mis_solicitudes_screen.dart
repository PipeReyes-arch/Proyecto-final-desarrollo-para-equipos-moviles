import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/solicitud_model.dart';
import '../../services/solicitud_service.dart';

/// Consulta de Estado (manual, sección Colaborador): el colaborador puede
/// rastrear en cualquier momento el ciclo de vida de sus solicitudes:
/// Pendiente, En revisión, Aprobada, Rechazada, Finalizada.
class MisSolicitudesScreen extends StatelessWidget {
  const MisSolicitudesScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final formatoFecha = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Mis solicitudes')),
      body: StreamBuilder<List<SolicitudModel>>(
        stream: SolicitudService().obtenerSolicitudesDeTrabajador(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final lista = snapshot.data ?? [];
          if (lista.isEmpty) {
            return const Center(child: Text('Todavía no creaste solicitudes.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: lista.length,
            itemBuilder: (context, i) {
              final s = lista[i];
              final rangoFechas = (s.fechaInicio != null && s.fechaFin != null)
                  ? '${formatoFecha.format(s.fechaInicio!)} - ${formatoFecha.format(s.fechaFin!)}\n'
                  : '';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('${SolicitudTipos.etiqueta(s.tipo)} · ${s.asunto}'),
                  subtitle: Text('$rangoFechas${s.descripcion}'),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(SolicitudEstados.etiqueta(s.estado)),
                    backgroundColor: _colorEstado(s.estado).withOpacity(0.15),
                    labelStyle: TextStyle(color: _colorEstado(s.estado)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
