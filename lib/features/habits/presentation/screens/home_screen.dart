import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/biometric_provider.dart';
import '../providers/habit_provider.dart';

// ConsumerWidget en vez de StatelessWidget
// porque necesitamos leer el habitsProvider
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch → cada vez que la lista de hábitos cambie,
    // Flutter reconstruye esta pantalla automáticamente
    final habits = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Hábitos'), centerTitle: true),
      // FAB navega a la pantalla de creación
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed('create-habit'),
        child: const Icon(Icons.add),
      ),
      body: habits.isEmpty
          // Estado vacío — cuando no hay hábitos todavía
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.checklist, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No tienes hábitos aún',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Toca + para crear uno',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          // Lista de hábitos cuando hay datos
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: habits.length,
              itemBuilder: (context, index) {
                final habit = habits[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    // Checkbox para marcar como completado
                    leading: Checkbox(
                      value: habit.isCompleted,
                      onChanged: (_) {
                        // read porque estamos en un evento, no en build()
                        ref.read(habitsProvider.notifier).toggleHabit(habit.id);
                      },
                    ),
                    title: Text(
                      habit.title,
                      style: TextStyle(
                        // Tachamos el texto si está completado
                        decoration: habit.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: habit.isCompleted ? Colors.grey : null,
                      ),
                    ),
                    subtitle: habit.description.isNotEmpty
                        ? Text(
                            habit.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    // Navega al detalle pasando el ID en la URL
                    onTap: () => context.pushNamed(
                      'habit-detail',
                      pathParameters: {'id': habit.id},
                    ),
                    // Reemplaza el trailing del ListTile
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        final biometric = ref.read(biometricServiceProvider);

                        final authenticated = await biometric.authenticate(
                          reason:
                              'Confirma tu identidad para eliminar este hábito',
                        );

                        if (!authenticated) return;

                        ref.read(habitsProvider.notifier).deleteHabit(habit.id);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
