# Lab 14 evidence checklist
Fill in actual results; do not submit this as proof by itself.

- [ ] Firebase Console shows your existing project and Email/Password enabled.
- [ ] Register a real user; capture Authentication Users entry (hide email if sharing broadly).
- [ ] Show a valid lost-item report and browser success feedback.
- [ ] Capture Firestore campusfind_reports document (hide contact and UID if unnecessary).
- [ ] Verify the item in Home, Browse and My Reports after refreshing Chrome.
- [ ] Capture empty-field validation or wrong-password error.
- [ ] Verify edit, recovery, delete and access control with two test users.
- [ ] Verify login, logout and session restoration.
- [ ] Test on a phone/emulator and record the complete core sequence.
- [ ] Optional: test photo upload if Storage is enabled, otherwise disclose it.
- [ ] Add group names, registration numbers and each member's real contribution to the report.
- [ ] Attach actual test screenshots/recording; list outstanding tasks.

## Viva preparation
1. Which services? Firebase Auth, Firestore; optional Storage.
2. Where is the backend logic? services/auth_service.dart and services/report_service.dart.
3. Where are listeners created? ReportFeed.initState, ItemDetailsScreen.initState, ProfileScreen.initState.
4. How does the app prevent repeated submissions? Buttons disabled while async writes/auth run; progress bars shown.
5. How are reports protected? Firestore rules match request.auth.uid to the existing report owner.
6. Why does the app avoid backend calls directly in build()? Rebuilds may occur many times; action methods and stable streams prevent repeated requests.
7. Remaining work? Live validation, security checks, optional photo storage, push/matching if required and final mobile viva.

## Classic Edition — final authentication and UI checks
- [ ] Configure the server-side password policy (10 characters, all four character classes).
- [ ] Weak passwords and mismatched confirmation are rejected; all five checklist rows react as typed.
- [ ] Password fields start masked; reveal/hide works independently.
- [ ] Use an actual inbox to receive a Firebase reset link; sign in with the new password.
- [ ] Change password from Profile with current-password reauthentication.
- [ ] Older existing credentials can still sign in if not subject to forced upgrade.
- [ ] Review desktop split-screen auth layouts, phone width, dark theme and navigation.
- [ ] Confirm report photos and ownership restrictions after refresh.

## Release checks (record actual outcomes)
- [ ] Deploy new rules and confirm successful compilation and release.
- [ ] Register, receive verification link, confirm email, refresh ID token.
- [ ] Unverified user cannot create reports/claims; existing login continues.
- [ ] Invalid 10/12-digit phone values rejected; 11-digit number or email accepted.
- [ ] Check possible match suggestions for opposite-type reports.
- [ ] Send a claim, respond as owner, verify third user cannot access it.
- [ ] Flag a report, moderate as verified admin, deny access for ordinary user.
- [ ] Delete a flagged report with Firestore photo and verify both docs removed.
- [ ] Inspect charcoal dark theme, photo zoom and mobile layout.
- [ ] Verify release web deployment and Android APK on actual devices.
