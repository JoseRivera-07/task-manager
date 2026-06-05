import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/habit.dart';

// TypeAdapter le dice a Hive cómo leer y escribir un objeto Habit.
// typeId debe ser único en toda la app — si tienes varios modelos
// cada uno tiene su propio número: 0, 1, 2...
class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 0;

  // Hive llama a read() cuando carga un Habit desde disco
  @override
  Habit read(BinaryReader reader) {
    return Habit(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      isCompleted: reader.readBool(),
      // Guardamos la fecha como milliseconds para simplicidad
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  // Hive llama a write() cuando guarda un Habit a disco
  // El orden de escritura debe coincidir exactamente con el de lectura
  @override
  void write(BinaryWriter writer, Habit obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeBool(obj.isCompleted);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}