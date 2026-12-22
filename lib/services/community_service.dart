import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/item.dart';

class CommunityService {
  CommunityService._();
  static final instance = CommunityService._();
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  User get user {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Please sign in again.');
    return user;
  }
  CollectionReference<Map<String, dynamic>> get _claims => _db.collection('campusfind_claims');
  CollectionReference<Map<String, dynamic>> get _flags => _db.collection('campusfind_flags');
  Stream<bool> watchAdmin() => _db.collection('campusfind_admins').doc(user.uid).snapshots()
    .map((doc) => doc.data()?['active'] == true);
  Future<bool> isAdmin() async => (await _db.collection('campusfind_admins').doc(user.uid).get()).data()?['active'] == true && user.emailVerified;

  String _key(Item item) => '${item.id}_${user.uid}';
  String get _displayName {
    final name = (user.displayName ?? 'Student').trim();
    return name.isEmpty ? 'Student' : name.length > 100 ? name.substring(0,100) : name;
  }

  Future<void> claim(Item item, String proof) async {
    if (!user.emailVerified) throw StateError('Verify your email first.');
    if (item.recovered || item.ownerId == user.uid || item.type != ItemType.found) {
      throw StateError('Only another student’s active found report can be claimed.');
    }
    final ref = _claims.doc(_key(item));
    await ref.set({
        'reportId': item.id, 'reportTitle': item.title, 'ownerId': item.ownerId,
        'claimantId': user.uid, 'claimantName': _displayName, 'proof': proof.trim(),
        'status': 'Pending', 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchClaims({required bool received}) =>
    _claims.where(received ? 'ownerId' : 'claimantId', isEqualTo: user.uid).snapshots();

  Future<void> respond(String claimId, bool accept) => _claims.doc(claimId).update({
    'status': accept ? 'Accepted' : 'Rejected', 'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> flag(Item item, String reason) async {
    if (!user.emailVerified) throw StateError('Verify your email first.');
    if (item.ownerId == user.uid) throw StateError('Use Edit or Delete for your own report.');
    final ref = _flags.doc(_key(item));
    // The single document per reporter and report prevents repeated flags.
    // Its content is not readable by other ordinary users.
    await ref.set({
        'reportId': item.id, 'reportTitle': item.title, 'reporterId': user.uid,
        'reason': reason.trim(), 'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(), 'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  Stream<QuerySnapshot<Map<String, dynamic>>> watchFlags() => _flags
    .where('status', isEqualTo: 'Pending').snapshots();
  Future<void> dismissFlag(String id) => _flags.doc(id).update({
    'status': 'Dismissed', 'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> removeFlaggedReport(String flagId, String reportId) async {
    if (!await isAdmin()) throw StateError('Administrator access required.');
    final report = _db.collection('campusfind_reports').doc(reportId);
    final photo = _db.collection('campusfind_report_photos').doc(reportId);
    final flag = _flags.doc(flagId);
    final snapshot = await report.get();
    final batch = _db.batch();
    if (snapshot.exists) {
      batch.delete(report);
      if (snapshot.data()?['hasFullPhoto'] == true) batch.delete(photo);
    }
    batch.update(flag, {'status': 'Removed', 'updatedAt': FieldValue.serverTimestamp()});
    await batch.commit();
  }
}
