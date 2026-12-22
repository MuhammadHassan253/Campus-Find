import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/item.dart';
import 'photo_codec.dart';

class ReportService {
  ReportService._();
  static final instance = ReportService._();
  CollectionReference<Map<String, dynamic>> get _reports =>
      FirebaseFirestore.instance.collection('campusfind_reports');
  CollectionReference<Map<String, dynamic>> get _photos =>
      FirebaseFirestore.instance.collection('campusfind_report_photos');

  Future<Uint8List?> fetchPhoto(String reportId) async {
    final snapshot = await _photos.doc(reportId).get();
    final data = snapshot.data()?['photoBytes'];
    return data is Blob ? data.bytes : null;
  }

  User get user {
    final value = FirebaseAuth.instance.currentUser;
    if (value == null) throw StateError('Please sign in again.');
    return value;
  }

  Stream<List<Item>> watchRecent() => _reports
      .orderBy('createdAt', descending: true).snapshots()
      .map((snapshot) => snapshot.docs.map(Item.fromDoc).toList());

  Stream<List<Item>> watchMine() => _reports
      .where('ownerId', isEqualTo: user.uid).snapshots()
      .map((snapshot) => snapshot.docs.map(Item.fromDoc).toList()
        ..sort((a,b) => b.createdAt.compareTo(a.createdAt)));

  Stream<Item?> watchItem(String id) => _reports.doc(id).snapshots()
      .map((doc) => doc.exists ? Item.fromDoc(doc) : null);

  Future<void> save({
    Item? existing, required ItemType type, required String title,
    required String description, required String category,
    required String location, required String date, required String contact,
    Uint8List? photo,
  }) async {
    final owner = user;
    if (existing == null && !owner.emailVerified) throw StateError('Verify your email before publishing a report.');
    if (existing != null && existing.ownerId != owner.uid) {
      throw StateError('Only the owner can edit this report.');
    }
    final name = (owner.displayName ?? '').trim();
    final postedBy = name.isEmpty ? 'Student' : (name.length > 100 ? name.substring(0, 100) : name);
    final ref = existing == null ? _reports.doc() : _reports.doc(existing.id);
    final fields = <String, dynamic>{
      'title': title.trim(), 'description': description.trim(),
      'type': type.name, 'category': category, 'location': location.trim(),
      'date': date, 'contact': contact.trim(),
    };
    if (existing != null) {
      await ref.update({...fields, 'updatedAt': FieldValue.serverTimestamp()});
      return;
    }
    if (photo != null && (photo.isEmpty || photo.length > maxReportPhotoBytes)) {
      throw StateError('Photo is too large. Select it again to compress it.');
    }
    // Store a tiny preview with item metadata and the larger JPEG separately.
    // A batch publishes both together, keeping the list payload small.
    final thumbnail = photo == null ? null : makeReportThumbnail(photo);
    final batch = FirebaseFirestore.instance.batch();
    batch.set(ref, {...fields,
      'ownerId': owner.uid,
      'postedBy': postedBy,
      'status': 'Active', 'photoUrl': '', 'photoPath': '',
      if (thumbnail != null) 'hasFullPhoto': true,
      if (thumbnail != null) 'thumbnailBytes': Blob(thumbnail),
      'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp(),
    });
    if (photo != null) {
      batch.set(_photos.doc(ref.id), {
        'ownerId': owner.uid,
        'photoBytes': Blob(photo),
      });
    }
    await batch.commit();
  }

  Future<void> recover(Item item) async {
    if (item.ownerId != user.uid) throw StateError('Only the owner can update this report.');
    await _reports.doc(item.id).update({
      'status': 'Recovered', 'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(Item item) async {
    if (item.ownerId != user.uid) throw StateError('Only the owner can delete this report.');
    final batch = FirebaseFirestore.instance.batch();
    batch.delete(_reports.doc(item.id));
    if (item.hasFullPhoto) batch.delete(_photos.doc(item.id));
    await batch.commit();
    if (item.photoPath.isNotEmpty) {
      try { await FirebaseStorage.instance.ref(item.photoPath).delete(); }
      catch (_) { throw StateError('Report deleted, but its photo could not be removed. Ask the project admin to clean it up.'); }
    }
  }

  static String message(Object error) {
    if (error is StateError) return error.message.toString();
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
        case 'unauthorized': return 'Access denied. Check your Firebase security rules.';
        case 'unavailable':
        case 'network-request-failed': return 'Network unavailable. Check your connection and try again.';
        case 'bucket-not-found':
        case 'object-not-found':
        case 'quota-exceeded':
        case 'resource-exhausted': return 'Firebase usage limit reached. Try again later.';
        case 'failed-precondition': return 'Database setup is incomplete. Check Firestore in Firebase Console.';
      }
    }
    return 'Could not complete the request. Please try again.';
  }
}
