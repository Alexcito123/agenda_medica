/// Modelo de datos para una Cita Médica
class Cita {
  final String id;
  final String pacienteId;
  final DateTime fechaHora;
  final String motivo;
  final String? notas;
  final EstadoCita estado;
  final String nombrePaciente; // Para facilitar la visualización

  Cita({
    required this.id,
    required this.pacienteId,
    required this.fechaHora,
    required this.motivo,
    this.notas,
    required this.estado,
    required this.nombrePaciente,
  });

  /// Convierte el objeto Cita a un Map para guardarlo en la BD
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pacienteId': pacienteId,
      'fechaHora': fechaHora.toIso8601String(),
      'motivo': motivo,
      'notas': notas,
      'estado': estado.toString(),
      'nombrePaciente': nombrePaciente,
    };
  }

  /// Crea un objeto Cita desde un Map obtenido de la BD
  factory Cita.fromMap(Map<String, dynamic> map) {
    return Cita(
      id: map['id'] as String,
      pacienteId: map['pacienteId'] as String,
      fechaHora: DateTime.parse(map['fechaHora'] as String),
      motivo: map['motivo'] as String,
      notas: map['notas'] as String?,
      estado: EstadoCita.values.firstWhere(
        (e) => e.toString() == map['estado'],
      ),
      nombrePaciente: map['nombrePaciente'] as String,
    );
  }

  /// Crea una copia del objeto con los valores modificados
  Cita copyWith({
    String? id,
    String? pacienteId,
    DateTime? fechaHora,
    String? motivo,
    String? notas,
    EstadoCita? estado,
    String? nombrePaciente,
  }) {
    return Cita(
      id: id ?? this.id,
      pacienteId: pacienteId ?? this.pacienteId,
      fechaHora: fechaHora ?? this.fechaHora,
      motivo: motivo ?? this.motivo,
      notas: notas ?? this.notas,
      estado: estado ?? this.estado,
      nombrePaciente: nombrePaciente ?? this.nombrePaciente,
    );
  }
}

/// Estados posibles de una cita médica
enum EstadoCita { pendiente, confirmada, completada, cancelada }

/// Extension para obtener texto legible del estado
extension EstadoCitaExtension on EstadoCita {
  String get nombre {
    switch (this) {
      case EstadoCita.pendiente:
        return 'Pendiente';
      case EstadoCita.confirmada:
        return 'Confirmada';
      case EstadoCita.completada:
        return 'Completada';
      case EstadoCita.cancelada:
        return 'Cancelada';
    }
  }
}
