import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ─── Register ──────────────────────────────────────────────────────────────
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String role = 'passenger',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = AppUser(
      uid: cred.user!.uid,
      name: name,
      email: email,
      role: role,
    );
    await _db.collection('users').doc(user.uid).set(user.toMap());
    return user;
  }

  // ─── Login ─────────────────────────────────────────────────────────────────
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await _db.collection('users').doc(cred.user!.uid).get();
    return AppUser.fromMap(doc.data()!);
  }

  // ─── Get current app user ──────────────────────────────────────────────────
  Future<AppUser?> getCurrentAppUser() async {
    final fireUser = _auth.currentUser;
    if (fireUser == null) return null;
    final doc = await _db.collection('users').doc(fireUser.uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.data()!);
  }

  // ─── Sign Out ──────────────────────────────────────────────────────────────
  Future<void> signOut() => _auth.signOut();
}