# Smart Task Manager - Project Charter

## 🎯 Project Overview

**Project Name:** Smart Task Manager  
**Organization:** com.javerage  
**Description:** A Flutter application demonstrating HTTP request management with POST and GET operations using clean architecture principles.

## 📋 What We're Building

A production-ready task management application that demonstrates:
- Creating tasks via POST requests to a REST API
- Retrieving task details via GET requests
- Listing all tasks with modern UI
- Proper error handling and loading states
- Professional feature-first clean architecture

**API Provider:** JSONPlaceholder (https://jsonplaceholder.typicode.com)

## 🏗️ Architectural Decisions

### 1. Feature-First Clean Architecture

**Why this approach?**
- **Scalability:** All related code for a feature lives together
- **Maintainability:** Easy to understand and modify feature-specific code
- **Testability:** Clear separation of concerns enables isolated testing
- **Team Collaboration:** Multiple developers can work on different features without conflicts

**Layer Structure:**

```
features/tasks/
├── domain/        # Business logic & interfaces (What the app does)
├── data/          # API calls & data models (How we get/store data)
└── presentation/  # UI & state management (What users see)
```

### 2. State Management: Flutter Riverpod

**Why Riverpod over Bloc?**
- More concise and less boilerplate
- Compile-time safety
- Better testability with dependency injection
- Excellent for learning reactive programming

### 3. HTTP Client: Dio

**Why Dio over http package?**
- Interceptors for logging and authentication
- Better error handling
- Request/response transformation
- Timeout configuration
- Automatic retry logic (future enhancement)

### 4. Code Generation: Freezed & json_serializable

**Why code generation?**
- Eliminates boilerplate for immutable classes
- Type-safe JSON serialization
- Reduces human error
- Industry-standard approach

## 🎓 Learning Goals

### Primary Objectives

1. **Understand HTTP Lifecycle**
   - Request → Network → Response → Parsing → UI Update
   - What happens when network fails at each step?
   - How to communicate states to users effectively

2. **Master Error Handling**
   - Network timeouts
   - Server errors (4xx, 5xx)
   - Offline mode
   - User-friendly error messages

3. **Clean Architecture Benefits**
   - Why separate data sources from repositories?
   - How does this help when switching from JSONPlaceholder to a real API?
   - What happens if we want to add local caching?

4. **State Management Patterns**
   - How does Riverpod manage app state?
   - When to use StateNotifier vs Provider?
   - Managing loading, success, and error states

### Secondary Objectives

- Modern UI/UX design principles
- Form validation best practices
- Navigation patterns in Flutter
- Code organization and file structure
- Using AI tools (Gemini CLI) effectively

## 🔄 HTTP Operations Implemented

### POST - Create Task
- **Endpoint:** `/posts`
- **Purpose:** Create a new task
- **Learning Focus:** 
  - Request body construction
  - Success response handling
  - Optimistic vs pessimistic UI updates

### GET - Fetch Task Details
- **Endpoint:** `/posts/{id}`
- **Purpose:** Retrieve specific task information
- **Learning Focus:**
  - Path parameters
  - 404 handling
  - Data transformation (Model → Entity)

### GET - Fetch All Tasks
- **Endpoint:** `/posts`
- **Purpose:** List all available tasks
- **Learning Focus:**
  - Handling list responses
  - Pagination considerations (future)
  - Loading states for lists

## 🎨 Design Philosophy

### Gen Z Aesthetic Principles

1. **Minimalism:** Clean layouts with generous white space
2. **Soft Shadows:** Depth without harsh borders
3. **Rounded Corners:** 16px radius for modern feel
4. **Limited Color Palette:** Primary color (#667eea) with neutrals
5. **Typography Hierarchy:** Bold titles, readable body text
6. **Micro-interactions:** Loading states, smooth transitions

### User Experience Priorities

- **Feedback:** Every action gets visual feedback
- **Error Recovery:** Clear error messages with retry options
- **Loading States:** Users always know when something is processing
- **Accessibility:** High contrast, readable fonts, proper semantics

## 🚀 Future Enhancement Ideas

Once core functionality is mastered:

1. **DELETE Operation** - Remove tasks
2. **PUT Operation** - Update existing tasks
3. **Local Caching** - Offline support with Hive/Drift
4. **Retry Logic** - Automatic retry for failed requests
5. **Pagination** - Load tasks in batches
6. **Search & Filter** - Find tasks quickly
7. **Authentication** - User login/logout
8. **Dark Mode** - Theme switching

## 📊 Success Metrics

### Technical Understanding (Self-Assessment)

Rate your understanding 1-5 after completion:

- [ ] I can create a POST request without AI assistance
- [ ] I can explain why we use repositories
- [ ] I understand when to use async/await
- [ ] I can debug network errors independently
- [ ] I can explain the data flow from API to UI
- [ ] I understand Riverpod provider patterns
- [ ] I can implement form validation
- [ ] I can handle loading/error states

### Practical Skills

- [ ] Built a working app with POST/GET operations
- [ ] Implemented proper error handling
- [ ] Created modern, user-friendly UI
- [ ] Wrote clean, organized code
- [ ] Used code generation tools
- [ ] Managed app state effectively
- [ ] Debugged network issues

## 🤖 Gemini CLI Strategy

### Effective Prompting Rules

1. **Provide Context:** Share what you've already implemented
2. **Be Specific:** Ask about particular concepts, not general solutions
3. **Show Learning Intent:** Ask "why" and "how," not just "what"
4. **Request Explanations:** Don't just copy code—understand it

### Example Good Prompt

```
I'm implementing error handling in my TasksRepository. 
I've created a NetworkException class that handles Dio errors.
Should I rethrow NetworkExceptions or wrap them in a new exception?
What's the best practice for repository-level error handling?
```

### Example Bad Prompt

```
Give me code for repository error handling
```

## 📝 Daily Development Log

Use this section to track your progress:

### Day 1: Setup & Core Layer
- [ ] Dependencies installed
- [ ] DioClient implemented
- [ ] NetworkException created
- [ ] Understanding: _____________

### Day 2: Domain & Data Layers
- [ ] Entities defined
- [ ] Repository interfaces created
- [ ] Models with Freezed
- [ ] Understanding: _____________

### Day 3: Presentation Layer
- [ ] Riverpod providers
- [ ] Task list page
- [ ] Create task page
- [ ] Understanding: _____________

### Day 4: Polish & Testing
- [ ] Task details page
- [ ] Error handling refined
- [ ] UI improvements
- [ ] Understanding: _____________

## 🎯 Definition of Done

The project is complete when:

1. ✅ All three HTTP operations work reliably
2. ✅ Error handling covers all major scenarios
3. ✅ UI is modern and user-friendly
4. ✅ Code is well-organized following clean architecture
5. ✅ You can explain every architectural decision
6. ✅ You can debug issues independently
7. ✅ You feel confident building similar features

## 📚 Key Resources

- [Dio Documentation](https://pub.dev/packages/dio)
- [Riverpod Documentation](https://riverpod.dev/)
- [JSONPlaceholder API](https://jsonplaceholder.typicode.com/)
- [Freezed Package](https://pub.dev/packages/freezed)
- [Flutter Clean Architecture Guide](https://resocoder.com/flutter-clean-architecture-tdd/)

---

**Remember:** The goal isn't just to build a working app—it's to understand *why* it works and *how* to apply these patterns to future projects.
