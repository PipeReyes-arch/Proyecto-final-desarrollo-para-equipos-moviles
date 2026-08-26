import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/trabajador_model.dart';
import '../../services/trabajador_service.dart';

class TrabajadoresScreen extends StatefulWidget {
  const TrabajadoresScreen({super.key});

  @override
  State<TrabajadoresScreen> createState() => _TrabajadoresScreenState();
}

class _TrabajadoresScreenState extends State<TrabajadoresScreen> {
  final _service = TrabajadorService();
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trabajadores')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o documento...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _busqueda = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<TrabajadorModel>>(
              stream: _service.obtenerTrabajadores(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                var lista = snapshot.data ?? [];
                if (_busqueda.isNotEmpty) {
                  lista = lista
                      .where((t) =>
                          t.nombreCompleto.toLowerCase().contains(_busqueda) ||
                          t.documento.toLowerCase().contains(_busqueda))
                      .toList();
                }
                if (lista.isEmpty) {
                  return const Center(child: Text('No hay trabajadores registrados.'));
                }
                return ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final t = lista[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.estado == 'activo'
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(Icons.person,
                            color: t.estado == 'activo' ? Colors.green : Colors.red),
                      ),
                      title: Text(t.nombreCompleto),
                      subtitle: Text('${t.cargo} · ${t.departamento}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'editar') _abrirFormulario(context, trabajador: t);
                          if (v == 'estado') {
                            _service.cambiarEstado(
                              t.trabajadorId,
                              t.estado == 'activo' ? 'inactivo' : 'activo',
                            );
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'editar', child: Text('Editar')),
                          PopupMenuItem(
                            value: 'estado',
                            child: Text(t.estado == 'activo' ? 'Desactivar' : 'Activar'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _abrirFormulario(BuildContext context, {TrabajadorModel? trabajador}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormularioTrabajador(trabajador: trabajador, service: _service),
    );
  }
}

class _FormularioTrabajador extends StatefulWidget {
  final TrabajadorModel? trabajador;
  final TrabajadorService service;
  const _FormularioTrabajador({this.trabajador, required this.service});

  @override
  State<_FormularioTrabajador> createState() => _FormularioTrabajadorState();
}

class _FormularioTrabajadorState extends State<_FormularioTrabajador> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _apellido;
  late final TextEditingController _documento;
  late final TextEditingController _email;
  late final TextEditingController _telefono;
  late final TextEditingController _cargo;
  late final TextEditingController _departamento;
  DateTime _fechaIngreso = DateTime.now();
  bool _guardando = false;

  bool get _esEdicion => widget.trabajador != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trabajador;
    _nombre = TextEditingController(text: t?.nombre ?? '');
    _apellido = TextEditingController(text: t?.apellido ?? '');
    _documento = TextEditingController(text: t?.documento ?? '');
    _email = TextEditingController(text: t?.email ?? '');
    _telefono = TextEditingController(text: t?.telefono ?? '');
    _cargo = TextEditingController(text: t?.cargo ?? '');
    _departamento = TextEditingController(text: t?.departamento ?? '');
    if (t != null) _fechaIngreso = t.fechaIngreso;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      if (_esEdicion) {
        await widget.service.actualizarTrabajador(widget.trabajador!.trabajadorId, {
          'nombre': _nombre.text,
          'apellido': _apellido.text,
          'documento': _documento.text,
          'email': _email.text,
          'telefono': _telefono.text,
          'cargo': _cargo.text,
          'departamento': _departamento.text,
        });
      } else {
        await widget.service.crearTrabajador(TrabajadorModel(
          trabajadorId: '',
          uid: '', // Se vincula luego cuando el trabajador tenga su cuenta creada.
          nombre: _nombre.text,
          apellido: _apellido.text,
          documento: _documento.text,
          email: _email.text,
          telefono: _telefono.text,
          cargo: _cargo.text,
          departamento: _departamento.text,
          fechaIngreso: _fechaIngreso,
          estado: 'activo',
        ));
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_esEdicion ? 'Editar trabajador' : 'Nuevo trabajador',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _campo(_nombre, 'Nombre'),
              _campo(_apellido, 'Apellido'),
              _campo(_documento, 'Documento'),
              _campo(_email, 'Email', tipo: TextInputType.emailAddress),
              _campo(_telefono, 'Teléfono', tipo: TextInputType.phone),
              _campo(_cargo, 'Cargo'),
              _campo(_departamento, 'Departamento'),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Fecha de ingreso: ${DateFormat('dd/MM/yyyy').format(_fechaIngreso)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final fecha = await showDatePicker(
                    context: context,
                    initialDate: _fechaIngreso,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (fecha != null) setState(() => _fechaIngreso = fecha);
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _guardando ? null : _guardar,
                child: _guardando
                    ? const SizedBox(
                        height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(TextEditingController ctrl, String label, {TextInputType? tipo}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: tipo,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
      ),
    );
  }
}
