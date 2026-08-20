import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/materia_model.dart';
import '../models/actividad_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  factory DBHelper() => _instance;

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'studia.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE materias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        colorHex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE actividades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        materiaId INTEGER NOT NULL,
        titulo TEXT NOT NULL,
        fechaEntrega TEXT NOT NULL,
        estaCompletada INTEGER NOT NULL,
        FOREIGN KEY (materiaId) REFERENCES materias (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- CRUD MATERIAS ---

  Future<int> insertMateria(Materia materia) async {
    final db = await database;
    return await db.insert('materias', materia.toMap());
  }

  Future<List<Materia>> getMaterias() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('materias');
    return List.generate(maps.length, (i) => Materia.fromMap(maps[i]));
  }

  Future<int> updateMateria(Materia materia) async {
    final db = await database;
    return await db.update('materias', materia.toMap(),
        where: 'id = ?', whereArgs: [materia.id]);
  }

  Future<int> deleteMateria(int id) async {
    final db = await database;
    return await db.delete('materias', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD ACTIVIDADES ---

  Future<int> insertActividad(Actividad actividad) async {
    final db = await database;
    return await db.insert('actividades', actividad.toMap());
  }

  Future<List<Actividad>> getActividades() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('actividades');
    return List.generate(maps.length, (i) => Actividad.fromMap(maps[i]));
  }

  Future<List<Actividad>> getActividadesPorMateria(int materiaId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('actividades',
        where: 'materiaId = ?', whereArgs: [materiaId]);
    return List.generate(maps.length, (i) => Actividad.fromMap(maps[i]));
  }

  Future<int> updateActividad(Actividad actividad) async {
    final db = await database;
    return await db.update('actividades', actividad.toMap(),
        where: 'id = ?', whereArgs: [actividad.id]);
  }

  Future<int> deleteActividad(int id) async {
    final db = await database;
    return await db.delete('actividades', where: 'id = ?', whereArgs: [id]);
  }
}
