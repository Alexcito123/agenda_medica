import 'package:flutter/foundation.dart';
import '../models/paciente.dart';
import '../services/database_service.dart';

/// Provider para gestionar el estado de los pacientes
class PacienteProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  List<Paciente> _pacientes = [];
  bool _isLoading = false;

  List<Paciente> get pacientes => _pacientes;
  bool get isLoading => _isLoading;

  /// Carga todos los pacientes desde la base de datos
  Future<void> cargarPacientes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _pacientes = await _dbService.getPacientes();
    } catch (e) {
      debugPrint('Error al cargar pacientes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Agrega un nuevo paciente
  Future<bool> agregarPaciente(Paciente paciente) async {
    try {
      await _dbService.insertPaciente(paciente);
      await cargarPacientes();
      return true;
    } catch (e) {
      debugPrint('Error al agregar paciente: $e');
      return false;
    }
  }

  /// Actualiza un paciente existente
  Future<bool> actualizarPaciente(Paciente paciente) async {
    try {
      await _dbService.updatePaciente(paciente);
      await cargarPacientes();
      return true;
    } catch (e) {
      debugPrint('Error al actualizar paciente: $e');
      return false;
    }
  }

  /// Elimina un paciente
  Future<bool> eliminarPaciente(String id) async {
    try {
      await _dbService.deletePaciente(id);
      await cargarPacientes();
      return true;
    } catch (e) {
      debugPrint('Error al eliminar paciente: $e');
      return false;
    }
  }

  /// Busca un paciente por ID
  Paciente? obtenerPacientePorId(String id) {
    try {
      return _pacientes.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}
