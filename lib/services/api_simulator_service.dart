import 'dart:convert';
import 'package:agenda_medica/models/paciente.dart';
import 'package:agenda_medica/services/database_service.dart';

class ApiSimulatorService {
  Future<void> syncInitialData() async {
    await Future.delayed(const Duration(seconds: 2));

    const String dummyData = '''
    [
      {
        "id": "1",
        "nombre": "Juan",
        "apellido": "Pérez",
        "cedula": "1234567890",
        "telefono": "0991234567",
        "email": "juan.perez@example.com",
        "fechaNacimiento": "1990-05-15T00:00:00.000Z",
        "direccion": "Av. Siempre Viva 123"
      },
      {
        "id": "2",
        "nombre": "María",
        "apellido": "González",
        "cedula": "0987654321",
        "telefono": "0987654321",
        "email": "maria.gonzalez@example.com",
        "fechaNacimiento": "1985-10-20T00:00:00.000Z",
        "direccion": "Calle Falsa 456"
      }
    ]
    ''';

    final List<dynamic> jsonList = jsonDecode(dummyData);
    final List<Paciente> pacientes = jsonList
        .map((map) => Paciente.fromMap(map))
        .toList();

    final DatabaseService dbService = DatabaseService.instance;
    final validPacientes = await dbService.getPacientes();

    if (validPacientes.isEmpty) {
      for (final paciente in pacientes) {
        await dbService.insertPaciente(paciente);
      }
    }
  }
}
