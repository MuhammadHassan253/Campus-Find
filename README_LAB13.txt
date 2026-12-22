CAMPUSFIND — LAB 13 UI UPDATE (FIREBASE PRESERVED)

IMPORTANT
- This update DOES NOT remove Firebase initialization.
- It initializes Firebase using your existing lib/firebase_options.dart.
- Keep your existing Firebase project configuration files and Android google-services.json.
- Do not delete firebase_options.dart or change your Firebase project settings.
- Login and registration in these Lab 13 UI screens currently use local demo navigation
  after validating the fields. They do not create or authenticate Firebase users yet.
  Connect Firebase Authentication in the next backend integration step (Lab 14), if it
  is not already implemented in your original project.
- Lost/found reports are stored in temporary in-memory sample data for the UI demo.
  They are not written to Firestore by this update.

HOW TO APPLY
1. Make a backup of your current campusfind project.
2. Extract this ZIP directly into your existing campusfind project folder.
3. Choose "Replace the files in the destination" if prompted.
4. Confirm that your original lib/firebase_options.dart and android/app/google-services.json
   are still present.
5. Open the project folder in VS Code and run:
      flutter pub get
      flutter run -d chrome

DEMO FLOW
Splash -> Login/Register -> Home -> Report Lost/Found -> Submit empty form to show
validation -> Complete form -> Browse/My Reports -> Item Details -> Profile -> Logout.

LAB 14 BACKEND REQUIREMENTS
1. Firebase Authentication: user registration, login, logout and session restoration.
2. Cloud Firestore: student profiles, lost/found reports, browse/home feeds and each
   student's own reports.
3. Firebase Storage: item photo upload and download URLs.
4. Notifications: store and retrieve notifications for each student.
5. Security rules: authenticated users can manage their own profile/reports and browse
   active public reports according to project requirements.

NOTE
Firebase Core initialization is preserved in main.dart. The demo UI data is temporary.
