import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  // Necesario cuando hay código async antes de runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Hive en el directorio del dispositivo
  await Hive.initFlutter();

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
    return MaterialApp(
      title: 'Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Por ahora home básico — Go Router lo reemplaza en el siguiente paso
      home: const Scaffold(
        body: Center(
          child: Text('Task Manager — en construcción'),
        ),
      ),
    );
  }
}