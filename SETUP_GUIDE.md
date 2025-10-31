# FitTrack Setup Guide 🚀

This guide will help you set up and run the FitTrack fitness tracking app.

## ✅ Prerequisites Checklist

- [ ] Flutter SDK installed (3.9.2 or higher)
- [ ] Android Studio or VS Code with Flutter extensions
- [ ] Firebase account created
- [ ] Android device or emulator ready

## 📋 Step-by-Step Setup

### Step 1: Verify Flutter Installation

```bash
flutter doctor
```

Make sure all checkmarks are green. If not, follow the instructions provided by `flutter doctor`.

### Step 2: Firebase Configuration

#### Option A: Use Existing Firebase Project (Already Configured)

The app is already connected to the Firebase project `fitntnetracker`. The `google-services.json` file has been renamed and is ready to use.

**Important:** You need to configure Firebase Console:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Open the `fitntnetracker` project
3. Enable Authentication:
   - Go to **Authentication** > **Sign-in method**
   - Enable **Email/Password**
   - Enable **Google Sign-In** (optional but recommended)
4. Enable Realtime Database:
   - Go to **Realtime Database**
   - Click **Create Database**
   - Choose a location (e.g., us-central1)
   - Start in **Test mode** (we'll add rules next)
5. Set Database Rules:
   - Go to **Realtime Database** > **Rules**
   - Replace with:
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
   - Click **Publish**

#### Option B: Create Your Own Firebase Project

If you want to use your own Firebase project:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Add an Android app:
   - Package name: `com.example.fitness_tracker_sp`
   - Download `google-services.json`
   - Replace `android/app/google-services.json` with your file
4. Update `lib/firebase_options.dart` with your project details
5. Follow the same steps as Option A to enable Authentication and Database

### Step 3: Install Dependencies

Dependencies are already installed! If you need to reinstall:

```bash
flutter pub get
```

### Step 4: Run the App

#### On Android Device/Emulator:

```bash
flutter run
```

#### On Specific Device:

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device-id>
```

### Step 5: Build for Release (Optional)

#### Android APK:

```bash
flutter build apk --release
```

The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

#### Android App Bundle (for Play Store):

```bash
flutter build appbundle --release
```

## 🧪 Testing the App

### Test User Flow:

1. **Sign Up**
   - Open the app
   - Tap "Sign Up"
   - Enter email and password
   - Complete profile setup (name, age, weight, goals)

2. **Add Activity**
   - Tap the "Add Activity" button on dashboard
   - Select activity type (e.g., Running)
   - Enter duration (e.g., 30 minutes)
   - Enter calories (e.g., 300)
   - Add optional notes
   - Tap "Save Activity"

3. **View Progress**
   - Check dashboard for updated stats
   - Navigate to "Weekly" tab for charts
   - Navigate to "History" tab to see all activities

4. **Edit Profile**
   - Go to "Profile" tab
   - Tap "Edit Profile"
   - Update your information or goals
   - Tap "Save"

## 🔧 Troubleshooting

### Issue: Firebase initialization error

**Solution:**
- Verify `google-services.json` is in `android/app/` directory
- Check that Firebase project is properly configured
- Ensure Authentication and Realtime Database are enabled

### Issue: Build fails with dependency errors

**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

### Issue: Google Sign-In not working

**Solution:**
- Ensure Google Sign-In is enabled in Firebase Console
- Add SHA-1 fingerprint to Firebase project:
  ```bash
  cd android
  ./gradlew signingReport
  ```
- Copy SHA-1 and add it in Firebase Console > Project Settings > Your apps

### Issue: Database permission denied

**Solution:**
- Check Firebase Realtime Database Rules are correctly set
- Ensure user is authenticated before accessing database
- Verify the rules allow read/write for authenticated users

### Issue: Charts not displaying

**Solution:**
- Ensure you have added activities for the past 7 days
- Check that activities have valid data (steps, calories)
- Try pulling down to refresh the dashboard

## 📱 Device Requirements

### Minimum Requirements:
- Android 5.0 (API level 21) or higher
- iOS 12.0 or higher (if building for iOS)
- Internet connection for Firebase sync

### Recommended:
- Android 8.0 (API level 26) or higher
- 2GB RAM or more
- Stable internet connection

## 🔐 Security Notes

1. **Never commit sensitive files:**
   - `google-services.json` (if using your own project)
   - API keys or credentials
   - Add them to `.gitignore`

2. **Production Database Rules:**
   - The current rules are secure (user can only access their own data)
   - For production, consider adding validation rules

3. **API Keys:**
   - Firebase API keys in `google-services.json` are safe to include
   - They are restricted by Firebase security rules

## 📊 Firebase Database Structure

Your data will be organized as:

```
Users/
  └── {userId}/
      ├── profile/
      │   ├── name: "John Doe"
      │   ├── age: 25
      │   ├── weight: 70
      │   ├── dailyStepsGoal: 10000
      │   └── dailyCaloriesGoal: 2200
      ├── activities/
      │   └── {YYYY-MM-DD}/
      │       ├── steps: 8000
      │       ├── totalCalories: 400
      │       ├── activeMinutes: 60
      │       └── workouts/
      │           └── {workoutId}/
      │               ├── type: "Running"
      │               ├── duration: 30
      │               ├── calories: 300
      │               └── timestamp: "2025-10-30T08:00:00.000Z"
      └── weeklySummary/
          └── {YYYY-MM-DD}/
              ├── totalSteps: 45000
              ├── totalCalories: 2500
              ├── totalWorkouts: 5
              └── totalActiveMinutes: 180
```

## 🎨 Customization Tips

### Change App Colors:
Edit `lib/config/theme.dart` and modify the color constants.

### Add New Activity Types:
Edit `lib/screens/activity/add_activity_screen.dart` and add to the `_workoutTypes` list.

### Modify Goals:
Users can update their goals in the Profile tab, or you can change defaults in `lib/screens/auth/profile_setup_screen.dart`.

## 📞 Support

If you encounter any issues:

1. Check this guide first
2. Review the main README.md
3. Check Firebase Console for errors
4. Run `flutter doctor` to verify setup
5. Check Flutter logs: `flutter logs`

## ✅ Final Checklist

Before running the app, ensure:

- [ ] Flutter SDK is properly installed
- [ ] Dependencies are installed (`flutter pub get` completed)
- [ ] `google-services.json` is in `android/app/` directory
- [ ] Firebase Authentication is enabled
- [ ] Firebase Realtime Database is created and rules are set
- [ ] Android device/emulator is connected
- [ ] Internet connection is available

## 🎉 You're Ready!

Run the app with:

```bash
flutter run
```

Enjoy tracking your fitness journey with FitTrack! 💪
