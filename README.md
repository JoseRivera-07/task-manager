# 📱 Task Manager — Gestor de Hábitos

App móvil Android construida en Flutter para gestionar hábitos personales, con persistencia local, autenticación biométrica y arquitectura limpia.

---

## ✨ Funcionalidades

- ✅ Crear hábitos con título y descripción
- ✅ Marcar hábitos como completados
- ✅ Eliminar hábitos con autenticación por huella dactilar
- ✅ Persistencia local con Hive — los datos sobreviven al cerrar la app
- ✅ Navegación entre pantallas con Go Router
- ✅ Estado global manejado con Riverpod

---

## 🏗️ Arquitectura

El proyecto implementa **Clean Architecture** organizada por features. Cada capa tiene una responsabilidad única y no conoce los detalles de implementación de las otras.

```
lib/
├── core/
│   ├── auth/
│   │   └── biometric_provider.dart   # Lógica de autenticación biométrica
│   └── router/
│       └── app_router.dart           # Configuración de rutas con Go Router
│
└── features/
    └── habits/
        ├── domain/                   # Reglas de negocio puras — sin Flutter
        │   ├── entities/
        │   │   └── habit.dart        # Entidad central del negocio
        │   └── repositories/
        │       └── habit_repository.dart  # Contrato abstracto
        │
        ├── infrastructure/           # Implementación concreta de persistencia
        │   └── repositories/
        │       ├── habit_adapter.dart          # Adaptador Hive
        │       └── hive_habit_repository.dart  # Implementación con Hive
        │
        └── presentation/            # UI + Estado
            ├── providers/
            │   └── habit_provider.dart   # Notifier y providers de Riverpod
            └── screens/
                ├── home_screen.dart      # Lista de hábitos
                ├── create_habit_screen.dart  # Formulario de creación
                └── detail_screen.dart    # Detalle del hábito
```

### ¿Por qué esta arquitectura?

| Capa | Responsabilidad | Conoce a |
|---|---|---|
| `domain` | Reglas de negocio | Nadie |
| `infrastructure` | Cómo se persisten los datos | `domain` |
| `presentation` | Cómo se muestran los datos | `domain` + providers |

> Si mañana reemplazas Hive por una API REST, solo tocas `infrastructure/`. El dominio y la UI no se enteran del cambio.

---

## 🧰 Stack tecnológico

| Tecnología | Uso | Justificación |
|---|---|---|
| **Flutter 3.41** | Framework UI | Multiplataforma, un solo código |
| **Riverpod 2.6** | Manejo de estado | Tipado seguro, sin dependencia de BuildContext, testeable |
| **Go Router 14** | Navegación | Rutas declarativas, parámetros en URL, separado de la UI |
| **Hive Flutter** | Persistencia local | NoSQL simple, rápido, sin SQL, encaja con Clean Architecture |
| **local_auth** | Biometría | Estándar Flutter para huella dactilar y Face ID |
| **uuid** | Generación de IDs | IDs únicos sin depender de una BD |

---

## 🔄 Flujo de datos

```
UI (ConsumerWidget)
    │
    │  ref.watch(habitsProvider)
    ▼
HabitsNotifier (NotifierProvider)
    │
    │  ref.read(habitRepositoryProvider)
    ▼
HabitRepository (contrato abstracto)
    │
    │  implements
    ▼
HiveHabitRepository
    │
    │  Hive.box('habits')
    ▼
Disco del dispositivo
```

---

## 🗺️ Navegación

```
/                   HomeScreen
│
├── /habits/new     CreateHabitScreen
│
└── /habits/:id     DetailScreen
```

Toda la navegación pasa por Go Router. Desde cualquier widget:

```dart
// Navegar a crear hábito
context.pushNamed('create-habit');

// Navegar al detalle pasando el ID
context.pushNamed('habit-detail', pathParameters: {'id': habit.id});

// Volver al home
context.go('/');
```

---

## 🔐 Autenticación biométrica

Antes de eliminar un hábito, la app solicita verificación por huella dactilar usando `local_auth`. Si el dispositivo no tiene huella configurada, ofrece PIN como fallback.

```dart
final authenticated = await biometric.authenticate(
  reason: 'Confirma tu identidad para eliminar este hábito',
);

if (!authenticated) return; // No hace nada si cancela
```

---

## 📦 Providers de Riverpod

| Provider | Tipo | Responsabilidad |
|---|---|---|
| `habitRepositoryProvider` | `Provider` | Expone el repositorio globalmente |
| `uuidProvider` | `Provider` | Genera IDs únicos |
| `habitsProvider` | `NotifierProvider` | Lista de hábitos + operaciones CRUD |
| `localAuthProvider` | `Provider` | Instancia de LocalAuthentication |
| `biometricAvailableProvider` | `FutureProvider` | Verifica soporte biométrico |
| `biometricServiceProvider` | `Provider` | Servicio de autenticación |

### ¿Por qué NotifierProvider para los hábitos?

`NotifierProvider` permite tener estado complejo (`List<Habit>`) junto con múltiples métodos (`addHabit`, `toggleHabit`, `deleteHabit`) en una sola clase. Es el equivalente a un `StatefulWidget` pero fuera de la UI y compartido entre todas las pantallas.

---

## 🌿 Estrategia de ramas

```
main        ← código estable, listo para producción
develop     ← integración de features
feature/    ← una rama por cada funcionalidad
```

### Historial de features

| Rama | Descripción |
|---|---|
| `feature/project-structure` | Estructura de carpetas y dependencias |
| `feature/domain-layer` | Entidad Habit y contrato HabitRepository |
| `feature/infrastructure-layer` | HiveHabitRepository y adaptador |
| `feature/providers` | HabitsNotifier con NotifierProvider |
| `feature/go-router` | Configuración de rutas |
| `feature/home-screen` | Lista de hábitos con estado vacío |
| `feature/create-habit-screen` | Formulario con validación |
| `feature/detail-screen` | Detalle con toggle y eliminación |
| `feature/biometric-auth` | Autenticación por huella dactilar |

---

## 📝 Convención de commits

```
feat:      nueva funcionalidad
fix:       corrección de bug
chore:     configuración, dependencias
refactor:  reestructuración sin cambiar comportamiento
docs:      comentarios, README
```

---

## 🚀 Cómo correr el proyecto

```bash
# Clonar el repositorio
git clone https://github.com/tu-usuario/task-manager.git
cd task-manager

# Instalar dependencias
flutter pub get

# Correr en dispositivo conectado
flutter run

# Correr en modo release
flutter run --release
```

### Requisitos

- Flutter 3.41 o superior
- Android SDK 36
- Dispositivo Android con huella dactilar configurada (opcional)

---

## 👨‍💻 Autor

**José** — Desarrollado como proyecto de aprendizaje para consolidar:
- Clean Architecture en Flutter
- Manejo de estado con Riverpod
- Navegación con Go Router
- Persistencia local con Hive
- Autenticación biométrica con local_auth
- Conventional commits y trabajo por ramas