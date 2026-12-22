import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'password_policy.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();
  FirebaseAuth get _auth => FirebaseAuth.instance;
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authChanges => _auth.authStateChanges();
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }
  Future<User?> register({required String name, required String email, required String password}) async {
    final problem = PasswordPolicy.validate(password);
    if (problem != null) throw FirebaseAuthException(code: 'weak-password', message: problem);
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    // Account creation and profile updates are separate operations.
    // The registration screen saves the profile, and can recover if that write fails.
    try { await cred.user?.updateDisplayName(name.trim()); } catch (_) {}
    return cred.user;
  }
  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email.trim());
  Future<void> changePassword(String oldPassword, String newPassword) async {
    final user = currentUser;
    if (user == null || user.email == null) throw FirebaseAuthException(code: 'requires-recent-login');
    final problem = PasswordPolicy.validate(newPassword);
    if (problem != null) throw FirebaseAuthException(code: 'weak-password', message: problem);
    await user.reauthenticateWithCredential(EmailAuthProvider.credential(
      email: user.email!, password: oldPassword));
    await user.updatePassword(newPassword);
  }
  Future<void> sendVerification() async {
    final user = currentUser;
    if (user == null) throw StateError('Please sign in again.');
    if (!user.emailVerified) await user.sendEmailVerification();
  }
  Future<bool> refreshVerification() async {
    await currentUser?.reload();
    final user = currentUser;
    if (user == null) return false;
    await user.getIdToken(true);
    return user.emailVerified;
  }
  Future<void> signOut() => _auth.signOut();
  DocumentReference<Map<String, dynamic>> get _profile {
    final user = currentUser;
    if (user == null) throw StateError('Please sign in again.');
    return FirebaseFirestore.instance.collection('campusfind_profiles').doc(user.uid);
  }
  Stream<Map<String, dynamic>> watchProfile() =>
      _profile.snapshots().map((doc) => doc.data() ?? <String,dynamic>{});
  Future<void> saveProfile(String name, String studentId) async {
    final user = currentUser;
    if (user == null) throw StateError('Please sign in again.');
    await _profile.set({
      'name': name.trim(), 'studentId': studentId.trim(),
      'email': user.email ?? '', 'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await user.updateDisplayName(name.trim());
  }
  static String messageFor(FirebaseAuthException e) => switch(e.code) {
    'invalid-email' => 'Enter a valid email address.',
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
    'user-disabled' => 'This account has been disabled.',
    'email-already-in-use' => 'An account already exists for this email. Please log in.',
    'weak-password' || 'password-does-not-meet-requirements' => 'Choose at least 10 characters, including uppercase, lowercase, a number and a symbol.',
    'requires-recent-login' => 'Sign out and sign in again before changing your password.',
    'too-many-requests' => 'Too many attempts. Try again later.',
    'network-request-failed' => 'No internet connection. Please try again.',
    'operation-not-allowed' => 'Enable Email/Password in Firebase Authentication.',
    _ => 'Authentication failed. Please try again.',
  };
}
