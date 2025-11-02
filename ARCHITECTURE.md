# 🗺️ Architecture Cheat Sheet

## 📊 Layer Responsibilities

### 🎯 Domain Layer (Business Logic)
**Location:** `lib/features/tasks/domain/`

| Component | Purpose | Example |
|-----------|---------|---------|
| **Entities** | Business objects | `Task` class |
| **Repositories** | Interfaces (contracts) | `TasksRepository` interface |
| **Use Cases** | Single business operations | `CreateTask`, `GetTaskDetails` |

**Key Rule:** No dependencies on outer layers (no Flutter, no HTTP, no UI)

**Example Entity:**
```dart
class Task {
  final int? id;
  final String title;
  final String description;
  final bool completed;
}
```

---

### 📦 Data Layer (Data Management)
**Location:** `lib/features/tasks/data/`

| Component | Purpose | Example |
|-----------|---------|---------|
| **Models** | JSON serializable classes | `TaskModel` (with Freezed) |
| **Data Sources** | API calls | `TasksRemoteDataSource` |
| **Repository Impl** | Implements domain interface | `TasksRepositoryImpl` |

**Key Rule:** Converts between Models and Entities

**Example Model:**
```dart
@freezed
class TaskModel with _$TaskModel {
  const factory TaskModel({
    int? id,
    required String title,
    @JsonKey(name: 'body') required String description,
  }) = _TaskModel;
  
  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);
}
```

---

### 🎨 Presentation Layer (UI & State)
**Location:** `lib/features/tasks/presentation/`

| Component | Purpose | Example |
|-----------|---------|---------|
| **Pages** | Full screen views | `CreateTaskPage`, `TasksListPage` |
| **Widgets** | Reusable UI components | `TaskCard`, `TaskForm` |
| **Providers** | State management | `TasksProvider` (Riverpod) |

**Key Rule:** Only talks to domain layer, never directly to data layer

**Example Provider:**
```dart
final tasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(ref.watch(tasksRepositoryProvider));
});
```

---

## 🔄 Data Flow Diagrams

### POST Request (Create Task)

```
┌──────────────┐
│    UI Form   │ User fills form
└──────┬───────┘
       │ _submitTask()
       ▼
┌──────────────┐
│   Provider   │ createTask(title, desc)
└──────┬───────┘
       │ Creates Task entity
       ▼
┌──────────────┐
│  Repository  │ createTask(Task)
└──────┬───────┘
       │ Converts Task → TaskModel
       ▼
┌──────────────┐
│ Data Source  │ createTask(TaskModel)
└──────┬───────┘
       │ task.toJson()
       ▼
┌──────────────┐
│  DioClient   │ POST /posts
└──────┬───────┘
       │ HTTP request
       ▼
┌──────────────┐
│ JSONPlace-   │ Returns JSON with ID
│   holder     │
└──────┬───────┘
       │ Response
       ▼
┌──────────────┐
│  DioClient   │ Response object
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ Data Source  │ TaskModel.fromJson()
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Repository  │ Converts TaskModel → Task
└──────┬───────┘
       │ Returns Task
       ▼
┌──────────────┐
│   Provider   │ Updates state
└──────┬───────┘
       │
       ▼
┌──────────────┐
│      UI      │ Shows success, navigates back
└──────────────┘
```

### GET Request (Fetch Tasks)

```
┌──────────────┐
│      UI      │ App loads / User refreshes
└──────┬───────┘
       │ ref.watch(tasksProvider)
       ▼
┌──────────────┐
│   Provider   │ loadTasks()
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Repository  │ getAllTasks()
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ Data Source  │ getAllTasks()
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  DioClient   │ GET /posts
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ JSONPlace-   │ Returns JSON array
│   holder     │
└──────┬───────┘
       │ [{ }, { }, ...]
       ▼
┌──────────────┐
│ Data Source  │ List<TaskModel>.fromJson()
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Repository  │ Converts to List<Task>
└──────┬───────┘
       │
       ▼
┌──────────────┐
│   Provider   │ AsyncValue.data(tasks)
└──────┬───────┘
       │
       ▼
┌──────────────┐
│      UI      │ Renders ListView
└──────────────┘
```

---

## 🎯 Dependency Rule

**The Golden Rule:** Dependencies point INWARD

```
Presentation ──depends on──> Domain <──implements── Data
     │                           │              │
     └───────────────────────────┴──────────────┘
                      Core Network
```

**What this means:**
- Presentation knows about Domain
- Data knows about Domain
- Domain knows nothing about Presentation or Data
- Everyone can use Core utilities

---

## 🔑 Key Files & Their Roles

| File | Layer | Purpose |
|------|-------|---------|
| `dio_client.dart` | Core | HTTP configuration, interceptors |
| `network_exceptions.dart` | Core | Error handling logic |
| `task.dart` | Domain | Business entity |
| `tasks_repository.dart` | Domain | Repository contract |
| `create_task.dart` | Domain | Use case for creation |
| `task_model.dart` | Data | JSON serializable model |
| `tasks_remote_datasource.dart` | Data | API calls |
| `tasks_repository_impl.dart` | Data | Repository implementation |
| `tasks_provider.dart` | Presentation | Riverpod state |
| `tasks_list_page.dart` | Presentation | UI list view |
| `create_task_page.dart` | Presentation | UI form |
| `main.dart` | App | Entry point, ProviderScope |

---

## 🛠️ Common Patterns

### Creating a New Feature

**1. Domain First:**
```dart
// Entity
class NewFeature { ... }

// Repository Interface
abstract class NewFeatureRepository {
  Future<NewFeature> doSomething();
}

// Use Case
class DoSomething {
  final NewFeatureRepository repository;
  Future<NewFeature> call() => repository.doSomething();
}
```

**2. Data Layer:**
```dart
// Model
@freezed
class NewFeatureModel { ... }

// Data Source
class NewFeatureRemoteDataSource {
  Future<NewFeatureModel> fetchFromApi() { ... }
}

// Repository Implementation
class NewFeatureRepositoryImpl implements NewFeatureRepository {
  @override
  Future<NewFeature> doSomething() {
    final model = await dataSource.fetchFromApi();
    return convertToEntity(model);
  }
}
```

**3. Presentation:**
```dart
// Provider
final newFeatureProvider = StateNotifierProvider<...>((ref) {
  return NewFeatureNotifier(ref.watch(newFeatureRepositoryProvider));
});

// Page
class NewFeaturePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(newFeatureProvider);
    // Build UI
  }
}
```

---

## 🧩 Riverpod Provider Types

| Provider Type | When to Use | Example |
|--------------|-------------|---------|
| `Provider` | Singleton, no state change | `DioClient`, repositories |
| `StateNotifier` | Complex state with actions | Task list management |
| `FutureProvider` | One-time async data | Initial app config |
| `StreamProvider` | Real-time data | WebSocket updates |

---

## 🔍 Debugging Checklist

### Network Issue?
1. Check `DioClient` logs (🚀, ✅, ❌)
2. Verify base URL
3. Test endpoint in browser
4. Check timeout values

### State Not Updating?
1. Using `ref.watch()` not `ref.read()`?
2. Provider notifying listeners?
3. Check `AsyncValue` states (loading, error, data)

### Build Error?
1. Run `dart run build_runner build`
2. Check import statements
3. Verify Freezed models have `part` files

### Data Not Showing?
1. Check JSON field names match model
2. Verify API response format
3. Look for conversion errors in console

---

## 💡 Best Practices

### ✅ DO
- Keep entities simple (no logic)
- Use repositories for all data access
- Handle errors at every layer
- Use proper typing (avoid `dynamic`)
- Write meaningful error messages
- Log requests/responses during development

### ❌ DON'T
- Call data sources directly from UI
- Put business logic in widgets
- Ignore error handling
- Use `print()` in production (use logger)
- Mix layers (UI calling data sources)
- Hardcode values (use constants)

---

## 📚 Quick Reference

### Add HTTP Method to DioClient

```dart
// In dio_client.dart
Future<Response> put(String path, {required Map<String, dynamic> data}) async {
  try {
    final response = await _dio.put(path, data: data);
    return response;
  } on DioException catch (e) {
    throw NetworkException.fromDioError(e);
  }
}
```

### Add New Repository Method

```dart
// 1. Domain repository interface
abstract class TasksRepository {
  Future<void> deleteTask(int id);
}

// 2. Data repository implementation
class TasksRepositoryImpl implements TasksRepository {
  @override
  Future<void> deleteTask(int id) async {
    await _remoteDataSource.deleteTask(id);
  }
}

// 3. Data source
class TasksRemoteDataSource {
  Future<void> deleteTask(int id) async {
    await _dioClient.delete('/posts/$id');
  }
}
```

### Handle Loading States

```dart
ref.watch(tasksProvider).when(
  loading: () => CircularProgressIndicator(),
  error: (error, stack) => Text('Error: $error'),
  data: (tasks) => ListView.builder(...),
);
```

---

**🎓 Keep this cheat sheet handy while coding!**

For more details, see [PROJECT_CHARTER.md](PROJECT_CHARTER.md)
