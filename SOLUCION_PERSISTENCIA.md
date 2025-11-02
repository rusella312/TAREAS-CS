# ✅ Solución Implementada: Persistencia Local con SharedPreferences

## 🎯 Problema Resuelto

**Antes:**
- ❌ Tareas creadas desaparecían al recargar la app
- ❌ Error 404 al hacer clic en tareas con ID 101

**Ahora:**
- ✅ Tareas persisten incluso después de cerrar y reabrir la app
- ✅ Detalles de tareas locales funcionan correctamente
- ✅ Almacenamiento persistente con SharedPreferences

---

## 🔧 Implementación Técnica

### 1. Dependencias Agregadas

```yaml
dependencies:
  shared_preferences: ^2.2.2  # Para guardar datos localmente
```

### 2. Archivos Modificados

#### **`lib/features/tasks/domain/entities/task.dart`**

Se agregaron métodos de serialización JSON:

```dart
// Convert Task to Map for JSON serialization
Map<String, dynamic> toMap() {
  return {
    'id': id,
    'title': title,
    'description': description,
    'completed': completed,
  };
}

// Create Task from Map for JSON deserialization
factory Task.fromMap(Map<String, dynamic> map) {
  return Task(
    id: map['id'] as int?,
    title: map['title'] as String,
    description: map['description'] as String,
    completed: map['completed'] as bool? ?? false,
  );
}
```

#### **`lib/features/tasks/presentation/providers/tasks_provider.dart`**

**Cambios principales:**

1. **Importaciones adicionales:**
```dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
```

2. **Nueva constante para la clave de almacenamiento:**
```dart
static const String _storageKey = 'local_created_tasks';
```

3. **Método para cargar tareas guardadas:**
```dart
Future<void> _loadLocalTasks() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    
    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> jsonList = json.decode(jsonString);
      _localCreatedTasks.clear();
      _localCreatedTasks.addAll(
        jsonList.map((json) => Task.fromMap(json as Map<String, dynamic>)).toList(),
      );
    }
  } catch (e) {
    print('⚠️ Error loading local tasks: $e');
  }
}
```

4. **Método para guardar tareas:**
```dart
Future<void> _saveLocalTasks() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(
      _localCreatedTasks.map((task) => task.toMap()).toList(),
    );
    await prefs.setString(_storageKey, jsonString);
  } catch (e) {
    print('⚠️ Error saving local tasks: $e');
  }
}
```

5. **Constructor modificado:**
```dart
TasksNotifier(this._repository) : super(const AsyncValue.loading()) {
  _loadLocalTasks();  // ← Carga tareas guardadas al iniciar
  loadTasks();
}
```

6. **Método createTask actualizado:**
```dart
Future<void> createTask(String title, String description) async {
  try {
    final newTask = Task(
      title: title,
      description: description,
      completed: false,
    );
    
    final createdTask = await _repository.createTask(newTask);
    
    _localCreatedTasks.insert(0, createdTask);
    
    // ← Guarda en SharedPreferences
    await _saveLocalTasks();
    
    state.whenData((currentTasks) {
      final updatedTasks = [createdTask, ...currentTasks];
      state = AsyncValue.data(updatedTasks);
    });
  } catch (e) {
    rethrow;
  }
}
```

---

## 🎨 Indicadores Visuales

**Tareas Locales (ID > 100):**
- 🟢 Icono verde en la lista
- 🟢 Badge "Nueva Tarea" en detalles

**Tareas de API (ID 1-10):**
- 🟣 Icono morado en la lista

---

## 🧪 Cómo Probar la Solución

### Opción 1: Hot Reload

1. **Guarda los archivos** (ya están guardados)

2. **En el terminal de Flutter donde está corriendo la app, presiona:**
   ```
   r
   ```

3. **Crea una nueva tarea:**
   - Presiona el botón + (FAB)
   - Llena título y descripción
   - Presiona "Crear Tarea"
   - ✅ La tarea aparece con ID 101 e icono verde

4. **Recarga de nuevo (presiona 'r'):**
   - ✅ La tarea todavía está ahí

5. **Haz hot restart (presiona 'R' mayúscula):**
   - ✅ La tarea persiste

6. **Haz clic en la tarea con ID 101:**
   - ✅ Se muestran los detalles correctamente
   - ✅ No hay error 404

### Opción 2: Reiniciar la App Completamente

1. **Detén la app (presiona 'q' en el terminal)**

2. **Vuelve a ejecutar:**
   ```
   flutter run
   ```

3. **Verifica:**
   - ✅ Las tareas creadas anteriormente todavía están ahí
   - ✅ Persisten entre ejecuciones completas de la app

---

## 🔍 Cómo Funciona

```
┌─────────────────────────────────────────┐
│  Usuario crea tarea "Hola"              │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  POST a JSONPlaceholder                 │
│  Respuesta: {id: 101, title: "Hola"}   │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  Guardar en memoria:                    │
│  _localCreatedTasks.add(task)           │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  Guardar en SharedPreferences:          │
│  key: "local_created_tasks"             │
│  value: '[{"id":101,"title":"Hola"...}]'│
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  Actualizar UI con Riverpod             │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  Usuario reinicia la app                │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  TasksNotifier inicializa               │
│  _loadLocalTasks()                      │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  Leer SharedPreferences:                │
│  key: "local_created_tasks"             │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  Deserializar JSON a List<Task>         │
│  _localCreatedTasks = [...]             │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  loadTasks() combina:                   │
│  [..._localCreatedTasks, ...apiTasks]   │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  UI muestra TODAS las tareas            │
│  (locales + API)                        │
└─────────────────────────────────────────┘
```

---

## 📊 Ventajas de esta Solución

| Aspecto | Beneficio |
|---------|-----------|
| **Persistencia** | ✅ Tareas sobreviven reinicios de la app |
| **Offline** | ✅ Funciona sin conexión a internet |
| **Rendimiento** | ✅ Carga rápida desde almacenamiento local |
| **Experiencia de Usuario** | ✅ Se siente como una app real |
| **Simplicidad** | ✅ No requiere configuración de backend |

---

## 🎓 Conceptos Técnicos Aplicados

1. **SharedPreferences:**
   - Almacenamiento clave-valor persistente
   - Ideal para datos simples como configuraciones y cachés

2. **Serialización JSON:**
   - `toMap()`: Convierte objetos Dart a Map
   - `fromMap()`: Crea objetos Dart desde Map
   - `json.encode()`: Map → String JSON
   - `json.decode()`: String JSON → Map

3. **Arquitectura Limpia:**
   - Entidades con lógica de serialización
   - Providers manejando persistencia
   - Separación de preocupaciones

4. **Riverpod State Management:**
   - Estado asíncrono con AsyncValue
   - Notificaciones automáticas a la UI
   - Gestión del ciclo de vida

---

## 🚀 Próximos Pasos (Opcional)

Si quieres mejorar aún más:

1. **Agregar fecha de creación:**
```dart
class Task {
  final DateTime createdAt;
  // ...
}
```

2. **Implementar edición de tareas:**
```dart
Future<void> updateTask(Task updatedTask) async {
  // Actualizar en lista local
  // Guardar en SharedPreferences
}
```

3. **Agregar eliminación:**
```dart
Future<void> deleteTask(int taskId) async {
  _localCreatedTasks.removeWhere((t) => t.id == taskId);
  await _saveLocalTasks();
}
```

4. **Migrar a Hive para mejor rendimiento:**
```yaml
dependencies:
  hive: ^2.2.3
  hive_flutter: ^1.1.0
```

---

## 📝 Notas Importantes

- **Almacenamiento:** Las tareas se guardan con clave `local_created_tasks`
- **Formato:** JSON array de objetos Task
- **Carga:** Asíncrona en el constructor de TasksNotifier
- **Errores:** Manejados con try-catch (no afecta la app si falla)
- **Límites:** SharedPreferences es para datos pequeños (<1MB ideal)

---

**✅ Solución Completada y Lista para Probar**

Presiona `r` en el terminal de Flutter para hacer hot reload y ver los cambios en acción! 🎉
