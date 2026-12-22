# University of Engineering & Technology Peshawar
## Department of Computer Science — Mobile Application Development (CS-314)
### Lab 14: Semester Project Backend Integration
**Project:** CampusFind | **Semester:** 5th | **Instructor:** Moeen Ahmad

**Group members and registration numbers:** Add the actual group members here.

### 1. Problem and proposed solution
Students often lose wallets, books, keys and other personal belongings on campus. Reports scattered through informal groups make it difficult to find relevant items or verify their current status. CampusFind provides one searchable place for students to publish, find and manage lost and found reports.

### 2. Backend implementation
We extended our Lab 13 Flutter interface by replacing temporary sample items and demo authentication with Firebase Authentication and Cloud Firestore. The project's existing Firebase configuration is retained. The original UI navigation is enhanced with a navy-and-white dashboard, real report statistics, category filters and consistent loading/error feedback.

| Module | Backend implementation |
|---|---|
| Registration and login | Firebase Auth email/password, password reset and sign-out |
| Student profile | Private campusfind_profiles/{uid} document |
| Report form | campusfind_reports document created with the signed-in user's UID and server timestamps |
| Browse and dashboard | Firestore snapshot stream, search and filters |
| My Reports | Firestore query restricted to the user's UID in the client; owner-only mutations in security rules |
| Item Details | Live document listener, owner edit, recover, delete |
| Optional report photo | Firebase Storage authenticated upload; requires provisioned bucket and appropriate plan |
| Notifications | In-app activity derived from persisted user reports |

### 3. Main backend operation
When the user presses Submit report, the form validates title, description, category, location and date. _submit() calls ReportService.save() in lib/services/report_service.dart. This service writes a Firestore document using the authenticated UID. A loading indicator disables repeated submissions and a success message is shown only after the operation returns. The Home, Browse and My Reports screens update through snapshot listeners. Failure messages are shown for errors, including permission denial and unavailable network.

### 4. Security and error handling
Authentication is required before accessing reports; only owners may modify or delete their reports. User profiles are keyed by UID and are readable and writable only by their owner. No administrator keys or passwords are included in the source. Contact details and photos are optional; the interface warns users that authenticated users can view them.

### 5. Test evidence — complete after running the app
| Test | Expected result | Actual result |
|---|---|---|
| Real registration or login | Account authenticates and Home appears | Pending — attach screenshot |
| Valid lost/found submission | Firestore stores report and list updates | Pending — attach screenshot |
| Refresh app | Previously saved report is still present | Pending |
| Empty report form | Required-field errors, no submission | Pending — attach screenshot |
| Incorrect password | User-friendly authentication error | Pending — attach screenshot |
| Edit / recover / delete | Firestore reflects action by owner | Pending |
| Second account | No edit or delete controls for another user's report | Pending |
| Optional photo | Preview and uploaded image visible if Storage configured | Pending / not configured |

### 6. Week 15 remaining tasks
Run the complete live flow and record actual evidence on a device/emulator as required by the lab. Confirm Firebase rules with two different accounts. Test slow/offline network behavior and UI at mobile screen sizes. If required by the approved project, enable optional Storage, implement push notifications/automatic matching, and add student membership verification, pagination and moderation.

### 7. Conclusion
The update implements a real authenticated lost/found reporting workflow, replacing the Lab 13 demo data. The final checkpoint is to configure the existing Firebase Console services and rules, execute the tests above, and attach evidence before submission. Do not claim a test passed until it has been performed.

**References:** Lab Task 14: Semester Project Backend Integration, UET Peshawar, pp. 1–4; Firebase Flutter Auth documentation (https://firebase.google.com/docs/auth/flutter/start); Firestore quickstart (https://firebase.google.com/docs/firestore/quickstart); Firebase Storage Flutter setup (https://firebase.google.com/docs/storage/flutter/start).

## Classic Edition addendum
The updated UI uses a forest-green, ivory and warm brass palette with
responsive authentication panels, revised navigation, report-action cards and
account-security controls. Password registration and change validation require
10 characters with an uppercase letter, lowercase letter, number and approved
symbol; the interface shows each rule as it is satisfied. The Firebase console
must enforce the matching password policy. Password visibility toggles show
only local input. Password recovery uses Firebase's password-reset email and
password changes require current-credential reauthentication. The separate
750 KiB Firestore JPEG document and bounded thumbnail are retained. Write actual
observations from your live tests into the report before submission.

## Release addendum
The final overlay adds Firebase email verification, optional phone/email
validation, rule-based matching, signed-in private claim workflows, and a
moderation queue available only to console-provisioned verified administrators.
The Firestore security rules require verified email for creating reports,
claims and flags, enforce claim participant privacy and prohibit client role
assignment. Claim acceptance is a user decision, separate from marking the
report recovered. Photos are still compressed and stored in Firestore; the
detail screen supports full-screen interactive viewing. Dark mode uses
charcoal surfaces, sage controls and brass accents. The new rules, real
workflow, Vercel deployment, and APK must be verified on the actual project.
