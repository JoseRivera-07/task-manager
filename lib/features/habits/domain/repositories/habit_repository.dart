// El contrato define QUÉ operaciones existen,
// pero no CÓMO se implementan.
// El domain solo conoce este contrato — nunca la implementación concreta.
// Esto es lo que permite cambiar Hive por una API sin tocar nada más.

import '../entities/habit.dart';

abstract class HabitRepository {
  // Retorna todos los hábitos guardados
  Future<List<Habit>> getAll();

  // Guarda un hábito nuevo
  Future<void> save(Habit habit);

  // Actualiza un hábito existente por su ID
  Future<void> update(Habit habit);

  // Elimina un hábito por su ID
  Future<void> delete(String id);
}