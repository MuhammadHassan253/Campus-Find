CAMPUSFIND — FINAL RELEASE OVERLAY
================================
Important: this is an overlay. Stop Flutter and back up the current project.
Extract into the existing campusfind directory (the folder with pubspec.yaml).
Do NOT replace the project folder. No firebase_options.dart, firebase.json,
Android/iOS/web platform files, app assets or existing user data are included.

STEP 1: DEPLOY THE UPDATED FIRESTORE RULES (required for new features)
Run from the project root in Windows PowerShell:
  firebase.cmd deploy --only firestore:rules --project campus-find-ec66e --config firebase.rules.deploy.json
If the CLI asks to reauthenticate:
  firebase.cmd login --reauth
Then rerun the deploy command. Wait for Deploy complete. The 750 KiB photo
scheme and owner-only edits/deletes are kept. This time rules DO need updating:
verified users can create reports/claims/flags; claims are private; only
trusted administrators can moderate complaints. Existing users can sign in
with old passwords and view/edit existing reports; they must verify email
before publishing new ones. If you added unrelated custom rules since the
last patch, merge these carefully before deployment. No test mode.

STEP 2: TEST LOCALLY
  flutter pub get
  flutter analyze
  flutter test test/password_policy_test.dart test/photo_codec_test.dart test/lab14_validation_test.dart test/community_validation_test.dart
  flutter run -d chrome
Register/test using an email you control. Open the verification link from your
inbox/spam, return to Profile > Account security > Check verification.
The app refreshes the Firebase ID token. No SMS or paid service is needed.
Use two test accounts to verify the ownership and claims restrictions.
Report with a photo, view its full-screen zoom, refresh, search and filter.
Create a matching opposite-type report using the second account. Check suggested
matches, submit a claim from the lost item's owner on the found-item report,
accept/reject from the found item's owner account. Mark recovered independently.
Flag the report with account B, then review it using an administrator account.

STEP 3: GRANT MODERATOR ACCESS (one-time; console only)
1. Firebase Authentication > Users: copy the UID of YOUR verified admin account.
2. Firestore > Data > Start collection:
     Collection ID: campusfind_admins
     Document ID: paste exactly your Firebase user UID
     Field: active   Type: boolean   Value: true
3. Save. Open Profile > Community > Moderation dashboard. No ordinary account
   can create or modify admin membership using the app. To revoke access,
   set active to false or delete the membership document in Firebase Console.
The dashboard handles flag review, opening reports, dismissing a complaint,
and deleting an offending report with its linked Firestore photo. It does
not have Firebase Auth user-management privileges. Legacy Cloud Storage
objects are not removed by moderator deletion; an authorized project admin
must clean those up if any exist. Private claims/complaints remain as history.
Test with non-admin account before release: dashboard inaccessible, restricted
writes denied. Do not grant admin status to ordinary users.

STEP 4: VERCEL WEB DEPLOYMENT (after local verification)
  flutter build web --release
Web output is build/web. Deploy ONLY this folder, not the source project.
  npx.cmd vercel login
  npx.cmd vercel deploy build/web --prod
At the prompts select your account, a new project or your existing CampusFind
web project, and static/Other settings with no remote Flutter build command.
Copy the actual deployment URL. Test login/signup, email links, report creation,
photos, claims, moderation and responsiveness on the live URL. In Firebase
Authentication > Settings > Authorized domains, add the final Vercel hostname
if needed for auth flows. Add only your own verified deployment hostname.
Never publish service-account keys or private credentials. Firebase client
config is intended for public client usage; rules, auth and quotas protect data.
See https://vercel.com/docs/cli/deploy

STEP 5: ANDROID APK
  flutter doctor
  flutter build apk --release
Output: build/app/outputs/flutter-apk/app-release.apk
Your current Android Firebase app registration and configuration are retained.
Build only after confirming Android toolchain setup and release signing.
The source ZIP's original Android build.gradle.kts uses debug signing for
release builds. If you have not changed it, use the APK only as a classroom
test build; set up your own secure release signing before wider distribution.
Keep the signing key private; do not share the keystore or signing passwords.
Install on a test phone first. Verify real sign-in, photos, claims, logout,
and dark theme. Share only the tested APK, not the keystore or source secrets.
See https://docs.flutter.dev/deployment/android

PUBLIC RELEASE CAUTION
Email verification confirms access to an inbox, not university membership.
Signed-in users can view report contact details and photos. Avoid exposing
personal student information; use demo data until participants have consented.
The optional contact field accepts a local 11-digit mobile number (03...), a
+92 mobile number (normalized to 03...) or an email. Existing report contact
values remain unchanged when editing unless the value is updated.
Student ID validation checks a general format, not the university's register.
Claim acceptance is not proof of ownership; verify in person and meet safely.
Matches are non-AI, heuristic suggestions and not guarantees.
No real push notifications or chat. Firestore remains subject to Spark quotas;
the small-campus data feed is not designed for very large public traffic.
The code, ZIP and imports/delimiters were checked statically. Flutter SDK and
a live Firebase environment were unavailable here. Rules have NOT been
compiled or deployed in this stage, tests have not been executed, and the web
site/APK have NOT been built or published yet. Follow the checklist before
sharing the live link or APK.
