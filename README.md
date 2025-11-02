# 🚀 Smart Task Manager

A production-ready Flutter application demonstrating HTTP request management with clean architecture principles, built as a learning project for mastering API integration, state management, and modern Flutter development practices.

## 📱 Features

- ✅ **Create Tasks** - POST requests to create new tasks
- ✅ **View Task Details** - GET requests to fetch specific task information
- ✅ **List All Tasks** - Display tasks in a beautiful, scrollable list
- ✅ **Modern UI** - Clean, minimalist design with smooth animations
- ✅ **Error Handling** - Comprehensive error handling with user-friendly messages
- ✅ **Loading States** - Visual feedback for all async operations
- ✅ **State Management** - Riverpod for reactive state management

## 🏗️ Architecture

This project follows **Feature-First Clean Architecture** with three distinct layers:

```
lib/
├── core/
│   └── network/           # Shared networking utilities
│       ├── dio_client.dart
│       └── network_exceptions.dart
│
└── features/
    └── tasks/
        ├── domain/        # Business logic & entities
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        │
        ├── data/          # Data sources & models
        │   ├── models/
        │   ├── datasources/
        │   └── repositories/
        │
        └── presentation/  # UI & state management
            ├── pages/
            ├── widgets/
            └── providers/
```

### Why This Architecture?

- **Separation of Concerns**: Each layer has a single responsibility
- **Testability**: Easy to unit test each layer independently
- **Scalability**: Adding new features doesn't affect existing code
- **Maintainability**: Changes in one layer don't cascade to others

## 🛠️ Tech Stack

| Technology | Purpose | Why We Use It |
|------------|---------|---------------|
| **Flutter** | UI Framework | Cross-platform mobile development |
| **Dio** | HTTP Client | Advanced features like interceptors, timeouts |
| **Riverpod** | State Management | Compile-time safety, easy dependency injection |
| **Freezed** | Code Generation | Immutable data classes with less boilerplate |
| **json_serializable** | JSON Parsing | Type-safe JSON serialization |
| **JSONPlaceholder** | Mock API | Free, realistic REST API for testing |

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code
- An emulator or physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd smart_task_manager
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run code generation** (for Freezed models)
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Running on Specific Platforms

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

**Web:**
```bash
flutter run -d chrome
```

**Windows:**
```bash
flutter run -d windows
```

## 📖 How It Works

### 1. Creating a Task (POST Request)

```dart
// User fills form → Validates → Creates Task entity
final task = Task(
  title: 'Complete Flutter assignment',
  description: 'Build HTTP request app',
);

// Calls repository which converts to TaskModel
await repository.createTask(task);

// DioClient sends POST to /posts endpoint
// Server responds with task + ID
// UI updates with success message
```

### 2. Fetching Task Details (GET Request)

```dart
// User taps on a task
// Repository calls data source with task ID
final task = await repository.getTaskDetails(taskId);

// DioClient sends GET to /posts/{id}
// Server responds with task data
// Converts TaskModel to Task entity
// UI displays task details
```

### 3. Listing All Tasks (GET Request)

```dart
// App loads → Riverpod provider triggers
final tasks = await repository.getAllTasks();

// DioClient sends GET to /posts
// Server responds with array of tasks
// Each JSON object → TaskModel → Task entity
// UI renders list of tasks
```

## 🔧 Configuration

### API Endpoint

The app uses JSONPlaceholder API. To change the base URL:

**File:** `lib/core/network/dio_client.dart`

```dart
DioClient() {
  _dio = Dio(
    BaseOptions(
      baseUrl: 'https://your-api-endpoint.com', // Change this
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ),
  );
}
```

### Timeouts

Adjust connection timeouts if needed:

```dart
connectTimeout: const Duration(seconds: 10),  // Wait longer for connection
receiveTimeout: const Duration(seconds: 5),   // Wait longer for response
```

## 🧪 Testing Error Scenarios

### Test Network Errors

1. **Connection Timeout**
   - Set `connectTimeout` to 1 millisecond
   - Expected: "Connection timed out" message

2. **Offline Mode**
   - Turn off WiFi/mobile data
   - Expected: "No internet connection" message

3. **404 Not Found**
   - Request task with ID 999999
   - Expected: "Resource not found" message

### Test Validation

1. **Empty Form**
   - Try submitting without filling fields
   - Expected: Validation errors appear

2. **Short Title**
   - Enter title with < 3 characters
   - Expected: "Title must be at least 3 characters"

## 🎓 Learning Resources

### Documentation
- [PROJECT_CHARTER.md](PROJECT_CHARTER.md) - Project goals and learning objectives
- [Flutter Docs](https://docs.flutter.dev/)
- [Dio Package](https://pub.dev/packages/dio)
- [Riverpod Guide](https://riverpod.dev/)

### Concepts Covered

1. **Clean Architecture**
   - Separation of concerns
   - Dependency inversion
   - Repository pattern

2. **HTTP Operations**
   - POST requests
   - GET requests
   - Error handling
   - Request/response transformation

3. **State Management**
   - Riverpod providers
   - StateNotifier
   - AsyncValue for loading states

4. **Code Generation**
   - Freezed for immutable classes
   - json_serializable for JSON parsing

## 🐛 Troubleshooting

### Build Runner Issues

If you encounter freezed/json_serializable errors:

```bash
# Clean previous builds
flutter clean

# Re-install dependencies
flutter pub get

# Run build runner with clean flag
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

### Network Issues

If API calls fail:

1. Check internet connection
2. Verify JSONPlaceholder API is accessible: https://jsonplaceholder.typicode.com
3. Check Dio logs in console (🚀 REQUEST, ✅ RESPONSE, ❌ ERROR)
4. Increase timeout values if on slow network

### Import Errors

If you see "Target of URI doesn't exist" errors:

1. Run build_runner: `dart run build_runner build`
2. Restart your IDE/editor
3. Run `flutter clean && flutter pub get`

## 🔄 Extending the Project

### Add DELETE Functionality

1. Add method to `DioClient`:
   ```dart
   Future<Response> delete(String path) async {
     return await _dio.delete(path);
   }
   ```

2. Add to repository interface and implementation
3. Create a use case: `DeleteTask`
4. Add delete button in UI

### Add Local Caching

1. Add Hive dependency
2. Create local data source
3. Update repository to check cache first
4. Implement cache invalidation strategy

### Add Pagination

1. Modify `getAllTasks` to accept page parameter
2. Implement infinite scroll in list view
3. Add loading indicator at bottom
4. Cache loaded pages

## 📄 License

This project is created for educational purposes.

## 🤝 Contributing

This is a learning project, but feedback and suggestions are welcome! Feel free to:

- Open issues for bugs or questions
- Submit pull requests for improvements
- Share your own implementations

## 📞 Support

If you encounter issues:

1. Check [PROJECT_CHARTER.md](PROJECT_CHARTER.md) for detailed explanations
2. Review code comments for inline documentation
3. Check the troubleshooting section above

## 🎯 Next Steps

After completing this project, try:

1. ✅ Implement PUT/PATCH for updating tasks
2. ✅ Add DELETE operation
3. ✅ Implement search and filter
4. ✅ Add authentication
5. ✅ Implement dark mode
6. ✅ Add unit tests
7. ✅ Set up CI/CD

---

**Built with ❤️ for learning Flutter and Clean Architecture**

*Remember: The goal is understanding, not just completion!*

