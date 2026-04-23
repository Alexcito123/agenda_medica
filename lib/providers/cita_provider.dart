import 'package:flutter/foundation.dart';
import '../models/cita.dart';
import '../services/database_service.dart';

/// Provider para gestionar el estado de las citas
class CitaProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  List<Cita> _citas = [];
  bool _isLoading = false;

  List<Cita> get citas => _citas;
  bool get isLoading => _isLoading;

  /// Carga todas las citas desde la base de datos
  Future<void> cargarCitas() async {
    _isLoading = true;
    notifyListeners();

    try {
      _citas = await _dbService.getCitas();
    } catch (e) {
      debugPrint('Error al cargar citas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Agrega una nueva cita
  Future<bool> agregarCita(Cita cita) async {
    try {
      await _dbService.insertCita(cita);
      await cargarCitas();
      return true;
    } catch (e) {
      debugPrint('Error al agregar cita: $e');
      return false;
    }
  }

  /// Actualiza una cita existente
  Future<bool> actualizarCita(Cita cita) async {
    try {
      await _dbService.updateCita(cita);
      await cargarCitas();
      return true;
    } catch (e) {
      debugPrint('Error al actualizar cita: $e');
      return false;
    }
  }

  /// Elimina una cita
  Future<bool> eliminarCita(String id) async {
    try {
      await _dbService.deleteCita(id);
      await cargarCitas();
      return true;
    } catch (e) {
      debugPrint('Error al eliminar cita: $e');
      return false;
    }
  }

  /// Obtiene las citas de hoy
  List<Cita> get citasDeHoy {
    final hoy = DateTime.now();
    return _citas.where((cita) {
      return cita.fechaHora.year == hoy.year &&
          cita.fechaHora.month == hoy.month &&
          cita.fechaHora.day == hoy.day;
    }).toList();
  }

  /// Obtiene las próximas citas
  List<Cita> get proximasCitas {
    final ahora = DateTime.now();
    return _citas.where((cita) => cita.fechaHora.isAfter(ahora)).toList();
  }

  /// Obtiene citas por paciente
  List<Cita> obtenerCitasPorPaciente(String pacienteId) {
    return _citas.where((cita) => cita.pacienteId == pacienteId).toList();
  }
}
