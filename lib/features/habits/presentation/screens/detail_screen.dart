import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/habit_provider.dart';

class DetailScreen extends ConsumerWidget {
  final String habitId;

  const DetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch → si el hábito cambia (toggle, etc) la pantalla se actualiza
    final habits = ref.watch(habitsProvider);

    // Buscamos el hábito por ID en el estado actual
    // orElse evita una excepción si el hábito fue eliminado
    final habit = habits.firstWhere(
      (h) => h.id == habitId,
      orElse: () => throw Exception('Hábito no encontrado'),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Hábito'),
        centerTitle: true,
        actions: [
          // Botón eliminar en el AppBar
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () {
              _confirmDelete(context, ref);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado del hábito
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: habit.isCompleted
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: habit.isCompleted
                      ? Colors.green.shade200
                      : Colors.orange.shade200,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    habit.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: habit.isCompleted ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    habit.isCompleted ? 'Completado' : 'Pendiente',
                    style: TextStyle(
                      color: habit.isCompleted ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Título
            Text(
              habit.title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    decoration: habit.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    color: habit.isCompleted ? Colors.grey : null,
                  ),
            ),
            const SizedBox(height: 16),
            // Descripción
            if (habit.description.isNotEmpty) ...[
              Text(
                habit.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey.shade700,
                    ),
              ),
              const SizedBox(height: 24),
            ],
            // Fecha de creación
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 16, color: Colors.grey.shade500),
                const SizedBox(width: 8),
                Text(
                  'Creado el ${_formatDate(habit.createdAt)}',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ],
            ),
            const Spacer(),
            // Botón toggle completado
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // read porque estamos en un evento
                  ref.read(habitsProvider.notifier).toggleHabit(habitId);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor:
                      habit.isCompleted ? Colors.orange : Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: Icon(
                  habit.isCompleted ? Icons.refresh : Icons.check,
                ),
                label: Text(
                  habit.isCompleted
                      ? 'Marcar como pendiente'
                      : 'Marcar como completado',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Diálogo de confirmación antes de eliminar
  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar hábito'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(habitsProvider.notifier).deleteHabit(habitId);
              // Cerramos el diálogo y volvemos al home
              ctx.pop();
              context.go('/');
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // Formatea la fecha a un string legible
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}