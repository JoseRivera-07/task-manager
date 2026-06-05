import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/router/app_router.dart';
import 'features/habits/domain/entities/habit.dart';
import 'features/habits/infrastructure/repositories/habit_adapter.dart';
import 'features/habits/infrastructure/repositories/hive_habit_repository.dart';

void main() async {
  // Necesario cuando hay código async antes de runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Hive en el directorio del dispositivo
  await Hive.initFlutter();

  // Registra el adaptador para que Hive sepa leer y escribir Habit
  Hive.registerAdapter(HabitAdapter());

  // Abre la caja antes de que la app arranque
  // Si no está abierta, cualquier operación de repositorio falla
  await Hive.openBox<Habit>(HiveHabitRepository.boxName);

  runApp(
    // ProviderScope es el contenedor global de Riverpod
    // Envuelve toda la app — sin esto ningún provider funciona
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}