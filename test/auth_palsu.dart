import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:getar_3005/services/auth_services.dart';

// Pengguna palsu: hanya punya email, cukup untuk test.
class PenggunaPalsu implements User {
  PenggunaPalsu(this.email);

  @override
  final String? email;

  // Anggota User lain tidak dipakai di test.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Pengganti AuthService untuk test: tidak memanggil Firebase asli,
// akun disimpan di Map biasa.
class AuthPalsu implements AuthService {
  AuthPalsu({Map<String, String>? akun}) : akun = akun ?? {};

  // email -> password
  final Map<String, String> akun;
  final _perubahan = StreamController<User?>.broadcast();
  User? _pengguna;

  @override
  Stream<User?> perubahanLogin() async* {
    // Sama seperti Firebase: kirim status sekarang dulu, lalu perubahannya.
    yield _pengguna;
    yield* _perubahan.stream;
  }

  @override
  User? get penggunaSekarang => _pengguna;

  @override
  Future<void> masuk(String email, String password) async {
    if (akun[email] != password) {
      throw AuthGagal(pesanErrorAuth('invalid-credential'));
    }
    _pengguna = PenggunaPalsu(email);
    _perubahan.add(_pengguna);
  }

  @override
  Future<void> daftar(String email, String password) async {
    if (akun.containsKey(email)) {
      throw AuthGagal(pesanErrorAuth('email-already-in-use'));
    }
    akun[email] = password;
    await masuk(email, password);
  }

  @override
  Future<void> keluar() async {
    _pengguna = null;
    _perubahan.add(null);
  }
}
