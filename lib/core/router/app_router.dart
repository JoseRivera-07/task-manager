import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/habits/presentation/screens/home_screen.dart';
import '../../features/habits/presentation/screens/create_habit_screen.dart';
import '../../features/habits/presentation/screens/detail_screen.dart';

// GoRouter centraliza toda la navegación de la app.
// Ventaja sobre Navigator.push: las rutas son strings nombradas,
// navegas desde cualquier parte sin necesitar el context del widget padre,
// y puedes pasar parámetros tipados en la URL como '/habits/123'
final appRouter = GoRouter(
  // Ruta inicial al abrir la app
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/habits/new',
      name: 'create-habit',
      builder: (context, state) => const CreateHabitScreen(),
    ),
    GoRoute(
      // :id es un parámetro dinámico — Go Router lo extrae de la URL
      path: '/habits/:id',
      name: 'habit-detail',
      builder: (context, state) {
        // Extraemos el parámetro id de la URL
        final id = state.pathParameters['id']!;
        return DetailScreen(habitId: id);
      },
    ),
  ],
  // Página de error si alguien navega a una ruta que no existe
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Ruta no encontrada: ${state.error}'),
    ),
  ),
);