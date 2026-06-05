import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../infrastructure/repositories/hive_habit_repository.dart';

// Provider que expone el repositorio globalmente.
// Cualquier provider que necesite acceder a datos pasa por aquí.
// Si mañana cambias HiveHabitRepository por ApiHabitRepository,
// solo cambias esta línea — el resto de la app no se toca.
final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HiveHabitRepository();
});

// Provider que genera IDs únicos.
// Lo separamos para que sea fácil de reemplazar o testear.
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

// NotifierProvider maneja la lista de hábitos y toda su lógica.
// Es el equivalente a un StatefulWidget pero fuera de la UI.
final habitsProvider = NotifierProvider<HabitsNotifier, List<Habit>>(
  HabitsNotifier.new,
);

class HabitsNotifier extends Notifier<List<Habit>> {
  // build() es el initState() de Riverpod.
  // Se ejecuta una vez al crear el provider y retorna el estado inicial.
  @override
  List<Habit> build() {
    // Cargamos los hábitos al iniciar
    _loadHabits();
    // Retornamos lista vacía mientras carga
    return [];
  }

  // Acceso al repositorio a través del provider
  HabitRepository get _repository => ref.read(habitRepositoryProvider);

  // Carga todos los hábitos desde Hive y actualiza el estado
  Future<void> _loadHabits() async {
    final habits = await _repository.getAll();
    state = habits;
  }

  // Crea un hábito nuevo y lo guarda
  Future<void> addHabit({
    required String title,
    required String description,
  }) async {
    final habit = Habit(
      // uuid genera un ID único tipo: "f47ac10b-58cc-4372-a567-0e02b2c3d479"
      id: ref.read(uuidProvider).v4(),
      title: title,
      description: description,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    await _repository.save(habit);

    // Agregamos al estado actual sin recargar todo desde Hive
    state = [...state, habit];
  }

  // Marca un hábito como completado o no completado
  Future<void> toggleHabit(String id) async {
    // Buscamos el hábito en el estado actual
    final habit = state.firstWhere((h) => h.id == id);

    // copyWith crea una copia con isCompleted invertido
    final updated = habit.copyWith(isCompleted: !habit.isCompleted);

    await _repository.update(updated);

    // Reemplazamos el hábito en el estado manteniendo el orden
    state = state.map((h) => h.id == id ? updated : h).toList();
  }

  // Elimina un hábito por su ID
  Future<void> deleteHabit(String id) async {
    await _repository.delete(id);

    // Filtramos el hábito eliminado del estado
    state = state.where((h) => h.id != id).toList();
  }
}