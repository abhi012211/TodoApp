# To-Do App

A comprehensive Flutter To-Do application with Firebase authentication and real-time task management.

## Features

### 🔐 User Authentication
- **Email/Password Authentication**: Secure sign up and login with Firebase Auth
- **Google Sign-In**: Optional OAuth authentication
- **Password Reset**: Forgot password functionality
- **Session Management**: Persistent login state

### 📝 Task Management
- **View Tasks**: Clean, organized task list with animations
- **Add Tasks**: Quick task creation with templates
- **Edit Tasks**: Update task details and descriptions
- **Mark Complete**: Toggle task completion status
- **Delete Tasks**: Remove unwanted tasks
- **Search**: Find tasks by title or description
- **Filter**: View all, completed, or pending tasks
- **Sort**: Organize tasks by date or title

### 📱 Responsive Design
- **Mobile**: Optimized for phones with bottom navigation
- **Tablet**: Navigation rail for medium screens
- **Desktop**: Side navigation for larger screens
- **Adaptive Layout**: UI adjusts to screen size

### ⚡ State Management
- **Provider Pattern**: Efficient state management
- **Real-time Updates**: Live sync with Firebase
- **Offline Support**: Basic caching capabilities

### 🔗 Database Integration
- **Firebase Realtime Database**: REST API integration
- **User-specific Data**: Isolated task storage per user
- **Real-time Sync**: Instant updates across devices

## Tech Stack

- **Flutter**: Cross-platform UI framework
- **Firebase**: Authentication and Realtime Database
- **Provider**: State management
- **HTTP**: REST API calls
- **Google Sign-In**: OAuth authentication

## Setup Instructions

### 1. Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication:
   - Go to Authentication → Sign-in method
   - Enable Email/Password
   - Enable Google (optional)
3. Set up Realtime Database:
   - Go to Realtime Database
   - Create a new database
   - Choose "Start in test mode" for development
4. Get your Firebase configuration:
   - Project Settings → General → Your apps
   - Download `google-services.json` for Android
   - Download `GoogleService-Info.plist` for iOS

### 2. Project Configuration

#### Android Setup
1. Replace `android/app/google-services.json` with your Firebase config file
2. Update `android/app/build.gradle.kts` with your package name
3. Update `android/build.gradle.kts` if needed

#### iOS Setup
1. Replace `ios/Runner/GoogleService-Info.plist` with your Firebase config file
2. Update Bundle ID in Xcode to match your Firebase project

#### Database Service Configuration
1. Open `lib/services/database_service.dart`
2. Replace `YOUR_PROJECT_ID` with your actual Firebase project ID:
   ```dart
   final String _baseUrl = 'https://your-actual-project-id-default-rtdb.firebaseio.com';
   ```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── task.dart           # Task data model
├── providers/
│   ├── auth_provider.dart   # Authentication state management
│   └── task_provider.dart  # Task state management
├── services/
│   ├── auth_service.dart    # Firebase Auth service
│   └── database_service.dart # Firebase Database service
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   └── home/
│       ├── home_screen.dart
│       ├── task_list_screen.dart
│       ├── add_task_screen.dart
│       └── edit_task_screen.dart
└── widgets/
    └── responsive_layout.dart # Responsive UI utilities
```

## Usage

1. **Sign Up**: Create a new account with email/password
2. **Login**: Access your existing account
3. **Add Tasks**: Create new tasks with title and description
4. **Manage Tasks**: Edit, complete, or delete tasks
5. **Search & Filter**: Find specific tasks quickly
6. **Responsive**: Use on any device size

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please create an issue in the repository.
