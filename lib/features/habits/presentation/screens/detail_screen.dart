import 'package:flutter/material.dart';

class DetailScreen extends StatelessWidget {
  // Recibe el ID desde Go Router
  final String habitId;

  const DetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle')),
      body: Center(child: Text('Hábito ID: $habitId')),
    );
  }
}