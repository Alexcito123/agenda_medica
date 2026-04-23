import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/cita.dart';
import '../models/paciente.dart';
import '../providers/cita_provider.dart';
import '../providers/paciente_provider.dart';
import '../utils/validators.dart';
import '../utils/date_formatter.dart';

/// Pantalla para crear o editar una cita
class CitaFormScreen extends StatefulWidget {
  final Cita? cita;

  const CitaFormScreen({super.key, this.cita});

  @override
  State<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends State<CitaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motivoController = TextEditingController();
  final _notasController = TextEditingController();

  String? _pacienteSeleccionadoId;
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;
  EstadoCita _estadoSeleccionado = EstadoCita.pendiente;
  bool _isLoading = false;

  bool get isEditing => widget.cita != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadCitaData();
    }
  }

  void _loadCitaData() {
    final cita = widget.cita!;
    _pacienteSeleccionadoId = cita.pacienteId;
    _fechaSeleccionada = DateTime(
      cita.fechaHora.year,
      cita.fechaHora.month,
      cita.fechaHora.day,
    );
    _horaSeleccionada = TimeOfDay.fromDateTime(cita.fechaHora);
    _motivoController.text = cita.motivo;
    _notasController.text = cita.notas ?? '';
    _estadoSeleccionado = cita.estado;
  }

  @override
  void dispose() {
    _motivoController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('es', 'ES'),
    );

    if (picked != null) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _horaSeleccionada ?? const TimeOfDay(hour: 9, minute: 0),
    );

    if (picked != null) {
      setState(() {
        _horaSeleccionada = picked;
      });
    }
  }

  Future<void> _saveCita() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_pacienteSeleccionadoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor seleccione un paciente'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_fechaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor seleccione la fecha'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor seleccione la hora'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final fechaHora = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaSeleccionada!.hour,
      _horaSeleccionada!.minute,
    );

    final validacionFecha = Validators.validarFechaCita(_fechaSeleccionada);
    if (validacionFecha != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validacionFecha), backgroundColor: Colors.red),
      );
      return;
    }

    final validacionHora = Validators.validarHoraCita(fechaHora);
    if (validacionHora != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validacionHora), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final pacienteProvider = context.read<PacienteProvider>();
    final citaProvider = context.read<CitaProvider>();

    final paciente = pacienteProvider.obtenerPacientePorId(
      _pacienteSeleccionadoId!,
    );

    if (paciente == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Paciente no encontrado'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final cita = Cita(
      id: isEditing ? widget.cita!.id : const Uuid().v4(),
      pacienteId: _pacienteSeleccionadoId!,
      fechaHora: fechaHora,
      motivo: _motivoController.text.trim(),
      notas: _notasController.text.trim().isEmpty
          ? null
          : _notasController.text.trim(),
      estado: _estadoSeleccionado,
      nombrePaciente: paciente.nombreCompleto,
    );

    final success = isEditing
        ? await citaProvider.actualizarCita(cita)
        : await citaProvider.agregarCita(cita);

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Cita actualizada correctamente'
                  : 'Cita agendada correctamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al guardar la cita'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Cita' : 'Nueva Cita'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Consumer<PacienteProvider>(
              builder: (context, provider, child) {
                if (provider.pacientes.isEmpty) {
                  return Card(
                    color: Colors.orange[50],
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No hay pacientes registrados. Por favor, registre un paciente primero.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return DropdownButtonFormField<String>(
                  initialValue: _pacienteSeleccionadoId,
                  decoration: const InputDecoration(
                    labelText: 'Paciente',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  items: provider.pacientes.map((Paciente paciente) {
                    return DropdownMenuItem<String>(
                      value: paciente.id,
                      child: Text(paciente.nombreCompleto),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _pacienteSeleccionadoId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Por favor seleccione un paciente';
                    }
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha',
                        prefixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        _fechaSeleccionada != null
                            ? DateFormatter.formatDate(_fechaSeleccionada!)
                            : 'Seleccionar',
                        style: TextStyle(
                          color: _fechaSeleccionada != null
                              ? null
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _selectTime,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Hora',
                        prefixIcon: Icon(Icons.access_time),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        _horaSeleccionada != null
                            ? _horaSeleccionada!.format(context)
                            : 'Seleccionar',
                        style: TextStyle(
                          color: _horaSeleccionada != null ? null : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _motivoController,
              decoration: const InputDecoration(
                labelText: 'Motivo de la consulta',
                prefixIcon: Icon(Icons.medical_services),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) =>
                  Validators.validarCampoRequerido(value, 'El motivo'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notasController,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                prefixIcon: Icon(Icons.note),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EstadoCita>(
              initialValue: _estadoSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Estado',
                prefixIcon: Icon(Icons.flag),
                border: OutlineInputBorder(),
              ),
              items: EstadoCita.values.map((EstadoCita estado) {
                return DropdownMenuItem<EstadoCita>(
                  value: estado,
                  child: Text(estado.nombre),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _estadoSeleccionado = value;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isLoading ? null : _saveCita,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(isEditing ? 'Actualizar' : 'Guardar'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
            ),
          ],
        ),
      ),
    );
  }
}
