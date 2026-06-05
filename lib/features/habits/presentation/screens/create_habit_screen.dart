import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/habit_provider.dart';

// ConsumerStatefulWidget cuando necesitas AMBAS cosas:
// acceso a providers (ref) Y estado local (TextEditingController, FormKey)
// Un StatelessWidget no puede tener controladores de texto
// Un ConsumerWidget no tiene dispose() para limpiarlos
class CreateHabitScreen extends ConsumerStatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  ConsumerState<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends ConsumerState<CreateHabitScreen> {
  // GlobalKey identifica el Form y permite llamar a validate()
  final _formKey = GlobalKey<FormState>();

  // Controladores capturan el texto que el usuario escribe
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Flag para mostrar loading mientras se guarda
  bool _isLoading = false;

  // dispose() limpia los controladores cuando el widget muere
  // Sin esto hay memory leaks — los controladores siguen en memoria
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Lógica de guardado separada del build — más limpio y legible
  Future<void> _saveHabit() async {
    // validate() recorre todos los validators del Form
    // retorna false si alguno falla y muestra los mensajes de error
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // read porque estamos en un evento, no en build()
      await ref.read(habitsProvider.notifier).addHabit(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
          );

      // Verificamos que el widget sigue montado antes de navegar
      // Si el usuario cerró la pantalla mientras guardaba, context no existe
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Hábito'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          // Form agrupa los campos y coordina la validación
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Campo título
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  hintText: 'Ej: Leer 30 minutos',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                textCapitalization: TextCapitalization.sentences,
                // validator se ejecuta cuando llamamos _formKey.validate()
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El título es obligatorio';
                  }
                  if (value.trim().length < 3) {
                    return 'El título debe tener al menos 3 caracteres';
                  }
                  return null; // null significa que es válido
                },
              ),
              const SizedBox(height: 20),
              // Campo descripción
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  hintText: 'Ej: Antes de dormir, mínimo 20 páginas',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                // Sin validator — la descripción es opcional
              ),
              const SizedBox(height: 32),
              // Botón de guardar
              ElevatedButton(
                onPressed: _isLoading ? null : _saveHabit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Guardar Hábito',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}