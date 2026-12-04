import 'package:firebase_auth/firebase_auth.dart';

/// Mengelola autentikasi pengguna melalui Firebase.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Memantau perubahan status login pengguna.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Mengambil pengguna yang sedang login.
  User? get currentUser => _auth.currentUser;

  /// Registrasi akun baru.
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Login menggunakan email dan password.
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Logout pengguna.
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Mengirim tautan reset password.
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }
}
