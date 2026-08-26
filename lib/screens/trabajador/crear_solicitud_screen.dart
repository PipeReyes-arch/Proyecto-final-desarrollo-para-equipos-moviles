import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../models/solicitud_model.dart';
import '../../services/solicitud_service.dart';
import '../../services/trabajador_service.dart';

/// Diligenciamiento de Formularios (manual, sección Colaborador):
/// el colaborador completa asunto, descripción y adjuntos.
/// Si envía información incompleta, se muestra "Completar todos los campos".
class CrearSolicitudScreen extends StatefulWidget {
  const CrearSolicitudScreen({super.key});

  @override
  State<CrearSolicitudScreen> createState() => _CrearSolicitudScreenState();
}

class _CrearSolicitudScreenState extends State<CrearSolicitudScreen> {
  final _formKey = GlobalKey<FormState>();
  final _asuntoCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  String _tipo = SolicitudTipos.certificadoLaboral;
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  PlatformFile? _archivo;
  bool _guardando = false;
  String? _error;

  static const _mensajeCamposIncompletos = 'Completar todos los campos';

  bool get _requiereFechas =>
      _tipo == SolicitudTipos.vacaciones ||
      _tipo == SolicitudTipos.licencia ||
      _tipo == SolicitudTipos.permisos;

  @override
  void dispose() {
    _asuntoCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirArchivo() async {
    final archivos = await FilePicker.pickFiles();
    if (archivos.isNotEmpty) {
      setState(() => _archivo = archivos.first);
    }
  }

  Future<String> _subirArchivo(String uid) async {
    if (_archivo == null || _archivo!.path == null) return '';
    final ref = FirebaseStorage.instance.ref(
      'solicitudes/$uid/${DateTime.now().millisecondsSinceEpoch}_${_archivo!.name}',
    );
    await ref.putData(await _archivo!.readAsBytes());
    return await ref.getDownloadURL();
  }

  Future<void> _guardar() async {
    final camposDeTextoCompletos = _formKey.currentState!.validate();
    final fechasCompletas =
        !_requiereFechas || (_fechaInicio != null && _fechaFin != null);

    if (!camposDeTextoCompletos || !fechasCompletas) {
      setState(() => _error = _mensajeCamposIncompletos);
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final trabajador = await TrabajadorService().obtenerPorUid(uid);

      String documentoUrl = '';
      if (_archivo != null) {
        documentoUrl = await _subirArchivo(uid);
      }

      await SolicitudService().crearSolicitud(
        SolicitudModel(
          solicitudId: '',
          trabajadorId: trabajador?.trabajadorId ?? '',
          trabajadorUid: uid,
          tipo: _tipo,
          asunto: _asuntoCtrl.text.trim(),
          descripcion: _descripcionCtrl.text.trim(),
          fechaInicio: _fechaInicio,
          fechaFin: _fechaFin,
          documentoUrl: documentoUrl,
          documentoNombre: _archivo?.name ?? '',
          fechaCreacion: DateTime.now(),
        ),
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'No se pudo guardar la solicitud: $e');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _elegirFecha({required bool esInicio}) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (fecha == null) return;
    setState(() {
      if (esInicio) {
        _fechaInicio = fecha;
      } else {
        _fechaFin = fecha;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatoFecha = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva solicitud')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _tipo,
              decoration: const InputDecoration(
                labelText: 'Tipo de trámite',
                border: OutlineInputBorder(),
              ),
              items: SolicitudTipos.todos
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(SolicitudTipos.etiqueta(t)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _tipo = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _asuntoCtrl,
              decoration: const InputDecoration(
                labelText: 'Asunto',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? _mensajeCamposIncompletos
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? _mensajeCamposIncompletos
                  : null,
            ),
            if (_requiereFechas) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _fechaInicio == null
                            ? 'Fecha inicio'
                            : formatoFecha.format(_fechaInicio!),
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () => _elegirFecha(esInicio: true),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _fechaFin == null
                            ? 'Fecha fin'
                            : formatoFecha.format(_fechaFin!),
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () => _elegirFecha(esInicio: false),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.attach_file),
              label: Text(_archivo?.name ?? 'Adjuntar documento (opcional)'),
              onPressed: _elegirArchivo,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: _guardando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enviar solicitud'),
            ),
          ],
        ),
      ),
    );
  }
}
