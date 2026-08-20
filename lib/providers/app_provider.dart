import 'package:flutter/material.dart';
import '../models/materia_model.dart';
import '../models/actividad_model.dart';
import '../db/db_helper.dart';
import '../services/notificaciones_service.dart';

class AppProvider with ChangeNotifier {
  List<Materia> _materias = [];
  List<Actividad> _actividades = [];

  List<Materia> get materias => _materias;
  List<Actividad> get actividades => _actividades;

  final DBHelper _dbHelper = DBHelper();

  AppProvider() {
    _cargarDatosIniciales();
  }

  Future<void> _cargarDatosIniciales() async {
    await cargarMaterias();
    await cargarActividades();
  }

  // --- MÉTODOS PARA MATERIAS ---

  Future<void> cargarMaterias() async {
    _materias = await _dbHelper.getMaterias();
    notifyListeners();
  }

  Future<void> agregarMateria(Materia materia) async {
    await _dbHelper.insertMateria(materia);
    await cargarMaterias();
  }

  Future<void> actualizarMateria(Materia materia) async {
    await _dbHelper.updateMateria(materia);
    await cargarMaterias();
  }

  Future<void> eliminarMateria(int id) async {
    await _dbHelper.deleteMateria(id);
    await cargarMaterias();
    // Al eliminar una materia, sus actividades se borran en cascada (gracias a ON DELETE CASCADE en SQLite)
    // Así que actualizamos también la lista de actividades.
    await cargarActividades();
  }

  // --- MÉTODOS PARA ACTIVIDADES ---

  Future<void> cargarActividades() async {
    _actividades = await _dbHelper.getActividades();
    notifyListeners();
  }

  Future<void> agregarActividad(Actividad actividad) async {
    final id = await _dbHelper.insertActividad(actividad);
    actividad.id = id;
    
    // Programar notificación
    final materia = _materias.firstWhere((m) => m.id == actividad.materiaId, orElse: () => Materia(nombre: 'Desconocida', colorHex: '0xFF9E9E9E'));
    await NotificacionesService().programarRecordatorio(actividad, materia.nombre);
    
    await cargarActividades();
  }

  Future<void> actualizarActividad(Actividad actividad) async {
    await _dbHelper.updateActividad(actividad);
    
    if (actividad.estaCompletada) {
      await NotificacionesService().cancelarRecordatorio(actividad.id!);
    } else {
      final materia = _materias.firstWhere((m) => m.id == actividad.materiaId, orElse: () => Materia(nombre: 'Desconocida', colorHex: '0xFF9E9E9E'));
      await NotificacionesService().programarRecordatorio(actividad, materia.nombre);
    }
    
    await cargarActividades();
  }

  Future<void> eliminarActividad(int id) async {
    await _dbHelper.deleteActividad(id);
    await NotificacionesService().cancelarRecordatorio(id);
    await cargarActividades();
  }

  Future<void> marcarTareaComoLista(Actividad actividad, bool estaLista) async {
    actividad.estaCompletada = estaLista;
    await actualizarActividad(actividad);
  }
}
