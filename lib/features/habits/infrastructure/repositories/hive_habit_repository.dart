import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';

// Esta clase implementa el contrato HabitRepository usando Hive.
// Si mañana cambias a SQLite o una API REST, solo reemplazas esta clase.
// El resto de la app no se entera del cambio.
class HiveHabitRepository implements HabitRepository {
  // Nombre de la caja donde Hive guarda los hábitos
  static const String _boxName = 'habits';

  // Acceso a la caja abierta de Hive
  Box<Habit> get _box => Hive.box<Habit>(_boxName);

  // Retorna todos los hábitos guardados como lista
  @override
  Future<List<Habit>> getAll() async {
    return _box.values.toList();
  }

  // Guarda un hábito usando su ID como clave
  // Si ya existe una clave igual, Hive la sobreescribe
  @override
  Future<void> save(Habit habit) async {
    await _box.put(habit.id, habit);
  }

  // Update y save son iguales en Hive — put sobreescribe por clave
  @override
  Future<void> update(Habit habit) async {
    await _box.put(habit.id, habit);
  }

  // Elimina el hábito por su ID
  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  // Nombre de la caja — lo necesita main.dart para abrirla al iniciar
  static String get boxName => _boxName;
}