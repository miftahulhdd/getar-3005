import 'package:firebase_auth/firebase_auth.dart';

// Error login/daftar yang pesannya sudah dalam bahasa pengguna.
class AuthGagal implements Exception {
  final String pesan;

  AuthGagal(this.pesan);

  @override
  String toString() => pesan;
}

// Mengubah kode error Firebase menjadi kalimat yang dimengerti pengguna.
String pesanErrorAuth(String kode) {
  switch (kode) {
    case 'invalid-email':
      return 'Format email kamu ga valid, ganti.';
    // Firebase versi baru memakai invalid-credential untuk email yang tidak
    // terdaftar maupun password yang salah (supaya penyerang tidak bisa
    // menebak email mana yang terdaftar).
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'Email atau password kamu salah, cek lagi ya.';
    case 'user-disabled':
      return 'Akun ini udah dinonaktifin.';
    case 'email-already-in-use':
      return 'Email ini udah kedaftar. Login aja ya.';
    case 'weak-password':
      return 'Password kamu terlalu lemah, minimal 6 karakter.';
    case 'too-many-requests':
      return 'Requestnya banyak banget:( Tunggu sebentar ya, baru dicoba lagi.';
    case 'network-request-failed':
      return 'Ga ada koneksi internet.';
    case 'operation-not-allowed':
      return 'Login email/password belum diaktifin atmin di Firebase.';
    default:
      return 'Ada yang salah, coba lagi ya.';
  }
}

// Semua urusan Firebase Authentication ada di sini.
// Halaman cukup memanggil masuk/daftar/keluar tanpa tahu detail Firebase.
class AuthService {
  final FirebaseAuth _auth;

  // auth boleh diganti saat test, kalau kosong pakai FirebaseAuth asli.
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  // Stream yang mengirim User saat login dan null saat logout.
  Stream<User?> perubahanLogin() => _auth.authStateChanges();

  User? get penggunaSekarang => _auth.currentUser;

  Future<void> masuk(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthGagal(pesanErrorAuth(e.code));
    }
  }

  Future<void> daftar(String email, String password) async {
    try {
      // Setelah akun dibuat, Firebase otomatis membuat pengguna itu login.
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthGagal(pesanErrorAuth(e.code));
    }
  }

  Future<void> keluar() => _auth.signOut();
}
