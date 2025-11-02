# 🎯 Quick Start Guide - Smart Task Manager

## ⚡ 5-Minute Setup

### Step 1: Install Dependencies
```powershell
cd "c:\Users\kenna\Desktop\practica 10\smart_task_manager"
flutter pub get
```

### Step 2: Generate Code
```powershell
dart run build_runner build --delete-conflicting-outputs
```

### Step 3: Run the App
```powershell
flutter run
```

That's it! The app should now be running on your device/emulator.

---

## 🎮 Using the App

### Creating Your First Task

1. **Launch the app** - You'll see the task list (empty at first)
2. **Tap the "+ Create Task" button** at the bottom
3. **Fill in the form:**
   - **Title:** "Learn Flutter HTTP"
   - **Description:** "Master POST and GET requests with Dio"
4. **Tap "Create Task"**
5. **See success message** ✅
6. **View your task** in the list

### Viewing Task Details

1. **Tap any task card** in the list
2. **See detailed information:**
   - Task ID badge
   - Full title
   - Complete description
   - Status (Pending/Completed)

### Refreshing the List

- **Tap the refresh icon** in the app bar
- **Pull down** on the list to refresh

---

## 🧪 Testing Features

### Test 1: Form Validation
- Leave title empty → See error
- Enter "Hi" (< 3 chars) → See error
- Leave description empty → See error

### Test 2: Loading States
- Create a task → See spinner on button
- List refreshes → See loading indicator

### Test 3: Network Errors
**Simulate offline mode:**
1. Turn off WiFi/mobile data
2. Try creating a task
3. See error: "No internet connection"
4. Turn WiFi back on
5. Retry → Success!

### Test 4: API Exploration
**Open DevTools and see console logs:**
- 🚀 REQUEST logs show what you're sending
- ✅ RESPONSE logs show what you receive
- ❌ ERROR logs show when things fail

---

## 📂 Project Structure at a Glance

```
lib/
├── main.dart                    # App entry point
│
├── core/
│   └── network/
│       ├── dio_client.dart      # HTTP client setup
│       └── network_exceptions.dart  # Error handling
│
└── features/tasks/
    ├── domain/                  # Business logic
    │   ├── entities/task.dart
    │   ├── repositories/tasks_repository.dart
    │   └── usecases/
    │
    ├── data/                    # API integration
    │   ├── models/task_model.dart
    │   ├── datasources/tasks_remote_datasource.dart
    │   └── repositories/tasks_repository_impl.dart
    │
    └── presentation/            # UI
        ├── providers/tasks_provider.dart
        └── pages/
            ├── tasks_list_page.dart
            ├── create_task_page.dart
            └── task_details_page.dart
```

---

## 🔍 Understanding the Flow

### POST Request Flow (Create Task)

```
User Input → Form Validation → Task Entity
    ↓
TasksProvider → TasksRepository
    ↓
TasksRemoteDataSource → DioClient
    ↓
HTTP POST → JSONPlaceholder API
    ↓
Response → TaskModel → Task Entity
    ↓
Update UI → Show Success Message
```

### GET Request Flow (Fetch Tasks)

```
App Load → TasksProvider
    ↓
TasksRepository → TasksRemoteDataSource
    ↓
DioClient → HTTP GET
    ↓
JSONPlaceholder API → JSON Array
    ↓
List<TaskModel> → List<Task>
    ↓
UI renders task list
```

---

## 💡 Common Tasks

### Add a New Feature

1. **Domain Layer:**
   - Add entity if needed
   - Create use case
   - Define repository method

2. **Data Layer:**
   - Add API endpoint to `DioClient`
   - Create data source method
   - Implement in repository

3. **Presentation Layer:**
   - Add method to provider
   - Create/update UI page
   - Handle loading/error states

### Debug Network Issues

1. **Check Console Logs:**
   ```
   🚀 REQUEST[POST] => PATH: /posts
   ✅ RESPONSE[200] => DATA: {...}
   ```

2. **Verify Endpoint:**
   - Test in browser: https://jsonplaceholder.typicode.com/posts

3. **Check DioClient Configuration:**
   - `lib/core/network/dio_client.dart`
   - Verify base URL
   - Check timeout values

### Regenerate Code

If you modify `task_model.dart`:

```powershell
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

---

## 🎓 Learning Path

### Beginner (Week 1)
- ✅ Run the app
- ✅ Create tasks via UI
- ✅ Understand basic flow
- ✅ Read PROJECT_CHARTER.md

### Intermediate (Week 2)
- ✅ Trace code from UI to API
- ✅ Understand each layer's role
- ✅ Modify timeout values
- ✅ Add custom error messages

### Advanced (Week 3)
- ✅ Add DELETE functionality
- ✅ Implement PUT/PATCH
- ✅ Add local caching
- ✅ Write unit tests

---

## 🚨 Troubleshooting

### "Target of URI doesn't exist"
**Solution:**
```powershell
dart run build_runner build --delete-conflicting-outputs
```

### "DioException: Connection timeout"
**Solution:**
- Check internet connection
- Increase timeout in `dio_client.dart`:
  ```dart
  connectTimeout: const Duration(seconds: 10),
  ```

### "No tasks showing"
**Solution:**
- Check console for errors
- Tap refresh icon
- Verify API is accessible: https://jsonplaceholder.typicode.com/posts

### App won't build
**Solution:**
```powershell
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---

## 📚 Next Steps

1. **Read the Code:**
   - Start with `main.dart`
   - Follow to `tasks_list_page.dart`
   - Trace provider → repository → data source

2. **Experiment:**
   - Change UI colors
   - Modify validation rules
   - Add new form fields

3. **Extend:**
   - Add task completion toggle
   - Implement task deletion
   - Create task editing

4. **Learn More:**
   - Read [PROJECT_CHARTER.md](PROJECT_CHARTER.md)
   - Review [README.md](README.md)
   - Check official documentation

---

## 🎯 Success Checklist

- [ ] App runs successfully
- [ ] Can create tasks
- [ ] Can view task details
- [ ] Can see task list
- [ ] Understand POST vs GET
- [ ] Can trace code flow
- [ ] Read PROJECT_CHARTER.md
- [ ] Ready to extend functionality

---

**🎉 You're all set! Start exploring and learning!**

For detailed explanations, see [PROJECT_CHARTER.md](PROJECT_CHARTER.md)  
For troubleshooting, see [README.md](README.md)
