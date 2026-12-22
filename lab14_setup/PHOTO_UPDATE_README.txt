CAMPUSFIND — FREE HIGH-CAPACITY PHOTO UPDATE
Use this ZIP instead of CampusFind_Free_Photo_Update.zip.
It is compatible with CampusFind_Lab14_Final_Update.zip and with the earlier
160 KiB free-photo patch. Back up your existing project before extracting.

1. Stop Flutter. Extract the contents directly into your existing campusfind
   project folder (the folder containing pubspec.yaml), replacing the files.
   Your existing firebase_options.dart, firebase.json, google-services.json,
   platform files, accounts, collections and data are not replaced.
2. Open lab14_setup/firestore.rules in VS Code and copy the ENTIRE file.
3. In Firebase Console > Campus Find > Firestore > Rules, review and replace the
   previous CampusFind rules with these updated rules. If you independently
   customized rules for other collections, merge carefully to preserve them.
   Publish, wait for propagation, then restart the app.
4. In VS Code terminal:
       flutter pub get
       flutter run -d chrome
5. Sign in, select a report photo, complete the required fields and submit.
   Test the thumbnail in Home/Browse/My Reports; open Item Details to display
   its larger image. Refresh Chrome and confirm the photo persists.
   Firestore > campusfind_reports shows a thumbnailBytes field, and the full
   JPEG is in campusfind_report_photos with the matching document ID.
   Confirm that you can mark the report recovered and delete it. Deletion
   removes both its report document and separate image document in one batch.
   Test sign-in, ownership restrictions and a second account for final viva.
6. Optional compression test: flutter test test/photo_codec_test.dart

PHOTO POLICY
- Source photo: up to 10 MiB after picker handling. JPG/PNG/WebP accepted.
- JPEG: maximum 1600 px on the longest edge. The encoder targets 300 KiB where
  possible, with 750 KiB as the hard ceiling for detailed images.
- Small preview: at most 24 KiB and 240 px long edge.
- The source/original is not stored. New photos are stored in a separate
  Firestore collection, loaded only when viewing item details. This reduces
  repeated transfer of full-size images when students browse the report lists.
- Existing text-only reports, older 160 KiB inline photos, and legacy Storage
  URL reports still display. Old photos are not migrated or enlarged.
- Security rules enforce the size limits and authenticated access, keep image
  documents linked to their owner report, and prevent arbitrary edits/deletion.
- Firebase Spark has 1 GiB free stored data and 10 GiB/mo outbound transfer
  plus operations limits. These are service quotas, not unlimited capacity.
  Total capacity varies by actual encoded size, previews, metadata and indexes.
  If required, exempt unqueried binary fields photoBytes (both collections) and
  thumbnailBytes (reports) from single-field indexing in the console; these
  fields are never queried or sorted. Review existing indexes before changing.
  For widespread production use, add pagination, moderation, explicit retention
  policy and dedicated object storage. No automatic deletion policy was added.
- No Blaze upgrade or new Firebase project is needed for the Firestore approach.

LAB REPORT ADDENDUM
CampusFind stores compressed JPEG previews in report documents and the larger
JPEG in a separate Firestore photo document, linked by report ID. Creation and
deletion use a batch. Report photo uploads do not use Cloud Storage. Use actual
live test screenshots/recording as evidence; code and rules have only been
statically checked in the supplied update, not tested against your Firebase project.
