# FitTrack - Flutter Fitness Tracking App 🏃‍♂️

A complete Flutter fitness tracking application with Firebase Realtime Database backend. Track your daily activities, monitor progress, and achieve your fitness goals with a clean, modern UI inspired by Fitbit and Strava.

## ✨ Features

### 🔐 User Authentication
- Email/Password authentication
- Google Sign-In integration
- Secure user profile management

### 📊 Dashboard
- Real-time activity tracking
- Progress ring showing daily steps goal
- Today's stats: steps, calories, workouts, active time
- 7-day activity chart
- Quick access to add activities

### 📝 Activity Logging
- Manual workout logging with multiple activity types (Running, Cycling, Yoga, Walking, Swimming, Gym, etc.)
- Track duration, calories burned, and notes
- Automatic daily totals calculation

### 📈 Weekly Summary
- View weekly statistics (steps, calories, workouts, active minutes)
- Interactive charts for daily steps and calories
- Week navigation to view historical data

### 📜 Activity History
- 30-day activity history
- Grouped by date with daily summaries
- Edit and delete workouts
- Detailed workout information

### 👤 Profile Management
- Update personal information (name, age, weight)
- Customize daily goals (steps, calories)
- View and edit fitness targets

### 🎨 Modern UI/UX
- Material 3 design system
- Light and dark theme support
- Smooth animations and transitions
- Responsive layout for all screen sizes
- Clean, minimal interface

### 📴 Offline Support
- Local database caching with SQLite
- Automatic sync when connection restored
- Connectivity monitoring

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code
- Firebase account

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd fitness_tracker_sp
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   
   The project already includes Firebase configuration files, but you need to:
   
   - Rename `android/app/google-services (3).json` to `android/app/google-services.json`
   - Or replace it with your own Firebase configuration file
   
   To set up your own Firebase project:
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project
   - Add an Android app with package name: `com.example.fitness_tracker_sp`
   - Download `google-services.json` and place it in `android/app/`
   - Enable Firebase Authentication (Email/Password and Google Sign-In)
   - Enable Firebase Realtime Database

4. **Configure Firebase Realtime Database Rules**
   
   In Firebase Console, go to Realtime Database > Rules and paste:
   ```json
   {
     "rules": {
       "Users": {
         "$uid": {
           ".read": "$uid === auth.uid",
           ".write": "$uid === auth.uid"
         }
       }
     }
   }
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── config/
│   └── theme.dart                 # App theme configuration
├── models/
│   ├── user_profile.dart          # User profile model
│   ├── workout.dart               # Workout model
│   ├── daily_activity.dart        # Daily activity model
│   └── weekly_summary.dart        # Weekly summary model
├── services/
│   ├── auth_service.dart          # Authentication service
│   ├── database_service.dart      # Firebase Realtime Database service
│   ├── local_database_service.dart # SQLite local storage
│   └── connectivity_service.dart  # Network connectivity monitoring
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart      # Login screen
│   │   ├── signup_screen.dart     # Sign up screen
│   │   └── profile_setup_screen.dart # Initial profile setup
│   ├── home/
│   │   ├── home_screen.dart       # Main navigation
│   │   ├── dashboard_tab.dart     # Dashboard with stats
│   │   ├── weekly_summary_tab.dart # Weekly charts
│   │   ├── history_tab.dart       # Activity history
│   │   └── profile_tab.dart       # User profile
│   └── activity/
│       └── add_activity_screen.dart # Add workout screen
├── widgets/
│   ├── stat_card.dart             # Stat display card
│   └── progress_ring.dart         # Circular progress indicator
├── firebase_options.dart          # Firebase configuration
└── main.dart                      # App entry point
```

## 🔥 Firebase Data Structure

```json
{
  "Users": {
    "userId123": {
      "profile": {
        "name": "John Doe",
        "age": 25,
        "weight": 70,
        "dailyStepsGoal": 10000,
        "dailyCaloriesGoal": 2200
      },
      "activities": {
        "2025-10-30": {
          "steps": 8000,
          "workouts": [
            {
              "id": "1698765432000",
              "type": "Running",
              "duration": 30,
              "calories": 300,
              "timestamp": "2025-10-30T08:00:00.000Z"
            }
          ],
          "totalCalories": 300,
          "activeMinutes": 30
        }
      },
      "weeklySummary": {
        "2025-10-27": {
          "totalSteps": 45000,
          "totalCalories": 2500,
          "totalWorkouts": 5,
          "totalActiveMinutes": 180
        }
      }
    }
  }
}
```

## 📦 Dependencies

- **firebase_core** - Firebase initialization
- **firebase_auth** - User authentication
- **firebase_database** - Realtime Database
- **google_sign_in** - Google authentication
- **fl_chart** - Beautiful charts
- **sqflite** - Local database
- **provider** - State management
- **connectivity_plus** - Network monitoring
- **intl** - Date formatting

## 🎯 Usage

1. **Sign Up / Login**
   - Create an account with email/password or use Google Sign-In
   - Complete your profile setup with personal details and goals

2. **Track Activities**
   - Tap the "Add Activity" button on the dashboard
   - Select activity type, enter duration and calories
   - Add optional notes about your workout

3. **Monitor Progress**
   - View daily progress on the dashboard
   - Check weekly summaries with charts
   - Review your activity history

4. **Update Goals**
   - Go to Profile tab
   - Tap "Edit Profile" to update your information and goals

## 🔒 Security

- User data is secured with Firebase Authentication
- Database rules ensure users can only access their own data
- No sensitive information is stored locally without encryption

## 🎨 Customization

### Change Theme Colors
Edit `lib/config/theme.dart` to customize the app's color scheme.

### Add New Activity Types
Modify the `_workoutTypes` list in `lib/screens/activity/add_activity_screen.dart`.

## 🐛 Troubleshooting

**Firebase initialization error:**
- Ensure `google-services.json` is in the correct location
- Verify Firebase project configuration

**Build errors:**
- Run `flutter clean` and `flutter pub get`
- Check that all dependencies are compatible

**Sync issues:**
- Check internet connectivity
- Verify Firebase Realtime Database rules

## 📝 License

This project is open source and available under the MIT License.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

## 📧 Contact

For questions or support, please open an issue in the repository.

---

**Built with ❤️ using Flutter and Firebase**
