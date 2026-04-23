/// Modelo de datos para un Paciente
class Paciente {
  final String id;
  final String nombre;
  final String apellido;
  final String cedula;
  final String telefono;
  final String email;
  final DateTime fechaNacimiento;
  final String direccion;

  Paciente({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.cedula,
    required this.telefono,
    required this.email,
    required this.fechaNacimiento,
    required this.direccion,
  });

  /// Convierte el objeto Paciente a un Map para guardarlo en la BD
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'cedula': cedula,
      'telefono': telefono,
      'email': email,
      'fechaNacimiento': fechaNacimiento.toIso8601String(),
      'direccion': direccion,
    };
  }

  /// Crea un objeto Paciente desde un Map obtenido de la BD
  factory Paciente.fromMap(Map<String, dynamic> map) {
    return Paciente(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      apellido: map['apellido'] as String,
      cedula: map['cedula'] as String,
      telefono: map['telefono'] as String,
      email: map['email'] as String,
      fechaNacimiento: DateTime.parse(map['fechaNacimiento'] as String),
      direccion: map['direccion'] as String,
    );
  }

  /// Crea una copia del objeto con los valores modificados
  Paciente copyWith({
    String? id,
    String? nombre,
    String? apellido,
    String? cedula,
    String? telefono,
    String? email,
    DateTime? fechaNacimiento,
    String? direccion,
  }) {
    return Paciente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      cedula: cedula ?? this.cedula,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      direccion: direccion ?? this.direccion,
    );
  }

  /// Retorna el nombre completo del paciente
  String get nombreCompleto => '$nombre $apellido';
}
