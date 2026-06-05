// La entidad es el objeto central del negocio.
// No sabe nada de Flutter, Hive, ni ninguna librería externa.
// Si mañana cambias todo el stack, esta clase no se toca.

class Habit {
  final String id;         // ID único generado con uuid
  final String title;      // Nombre del hábito
  final String description; // Descripción opcional
  final bool isCompleted;  // Estado actual del hábito
  final DateTime createdAt; // Fecha de creación

  const Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
  });

  // copyWith nos permite crear una copia con campos modificados
  // sin mutar el objeto original — importante en Riverpod
  Habit copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}