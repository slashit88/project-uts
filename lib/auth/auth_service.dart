import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream untuk memantau status login
  Stream<User?> get user => _auth.authStateChanges();

  // Registrasi
  Future<String?> register(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Simpan profil ke Firestore
  Future<void> saveProfile(
    String uid,
    String name,
    String nim,
    String major,
    String phone,
  ) async {
    await _firestore.collection('profiles').doc(uid).set({
      'name': name,
      'nim': nim,
      'major': major,
      'phone': phone,
    });
  }

  // Ambil profil
  Stream<DocumentSnapshot> getProfile(String uid) {
    return _firestore.collection('profiles').doc(uid).snapshots();
  }

  // Update profil
  Future<void> updateProfile(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('profiles').doc(uid).update(data);
  }

  // Hapus profil + akun
  Future<void> deleteAccount(String uid) async {
    await _firestore.collection('profiles').doc(uid).delete();
    await _auth.currentUser!.delete();
  }
}
