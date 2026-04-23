import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/paciente.dart';
import '../models/cita.dart';

/// Servicio para manejar la base de datos local SQLite
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  /// Obtiene la instancia de la base de datos
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('agenda_medica.db');
    return _database!;
  }

  /// Inicializa la base de datos
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  /// Crea las tablas de la base de datos
  Future<void> _createDB(Database db, int version) async {
    // Tabla de pacientes
    await db.execute('''
      CREATE TABLE pacientes (
        id TEXT PRIMARY KEY,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        cedula TEXT NOT NULL UNIQUE,
        telefono TEXT NOT NULL,
        email TEXT NOT NULL,
        fechaNacimiento TEXT NOT NULL,
        direccion TEXT NOT NULL
      )
    ''');

    // Tabla de citas
    await db.execute('''
      CREATE TABLE citas (
        id TEXT PRIMARY KEY,
        pacienteId TEXT NOT NULL,
        fechaHora TEXT NOT NULL,
        motivo TEXT NOT NULL,
        notas TEXT,
        estado TEXT NOT NULL,
        nombrePaciente TEXT NOT NULL,
        FOREIGN KEY (pacienteId) REFERENCES pacientes (id) ON DELETE CASCADE
      )
    ''');
  }

  // ==================== OPERACIONES PACIENTES ====================

  /// Inserta un nuevo paciente
  Future<void> insertPaciente(Paciente paciente) async {
    final db = await database;
    await db.insert(
      'pacientes',
      paciente.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Obtiene todos los pacientes
  Future<List<Paciente>> getPacientes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pacientes');
    return List.generate(maps.length, (i) => Paciente.fromMap(maps[i]));
  }

  /// Obtiene un paciente por ID
  Future<Paciente?> getPacienteById(String id) async {
    final db = await database;
    final maps = await db.query('pacientes', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Paciente.fromMap(maps.first);
    }
    return null;
  }

  /// Actualiza un paciente
  Future<void> updatePaciente(Paciente paciente) async {
    final db = await database;
    await db.update(
      'pacientes',
      paciente.toMap(),
      where: 'id = ?',
      whereArgs: [paciente.id],
    );
  }

  /// Elimina un paciente
  Future<void> deletePaciente(String id) async {
    final db = await database;
    await db.delete('pacientes', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== OPERACIONES CITAS ====================

  /// Inserta una nueva cita
  Future<void> insertCita(Cita cita) async {
    final db = await database;
    await db.insert(
      'citas',
      cita.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Obtiene todas las citas
  Future<List<Cita>> getCitas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'citas',
      orderBy: 'fechaHora DESC',
    );
    return List.generate(maps.length, (i) => Cita.fromMap(maps[i]));
  }

  /// Obtiene las citas de un paciente específico
  Future<List<Cita>> getCitasByPaciente(String pacienteId) async {
    final db = await database;
    final maps = await db.query(
      'citas',
      where: 'pacienteId = ?',
      whereArgs: [pacienteId],
      orderBy: 'fechaHora DESC',
    );
    return List.generate(maps.length, (i) => Cita.fromMap(maps[i]));
  }

  /// Obtiene una cita por ID
  Future<Cita?> getCitaById(String id) async {
    final db = await database;
    final maps = await db.query('citas', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Cita.fromMap(maps.first);
    }
    return null;
  }

  /// Actualiza una cita
  Future<void> updateCita(Cita cita) async {
    final db = await database;
    await db.update(
      'citas',
      cita.toMap(),
      where: 'id = ?',
      whereArgs: [cita.id],
    );
  }

  /// Elimina una cita
  Future<void> deleteCita(String id) async {
    final db = await database;
    await db.delete('citas', where: 'id = ?', whereArgs: [id]);
  }

  /// Cierra la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
