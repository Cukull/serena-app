import 'package:flutter/foundation.dart';
import 'package:serena/services/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Kesalahan auth yang pesannya sudah ramah untuk ditampilkan ke user.
class AuthError implements Exception {
  const AuthError(this.message);

  final String message;

  @override
  String toString() => message;
}

String _friendly(String? raw) {
  final m = raw?.toLowerCase() ?? '';
  if (m.contains('invalid login credentials')) {
    return 'Email atau password salah.';
  }
  if (m.contains('email not confirmed')) {
    return 'Email belum diverifikasi. Cek inbox Anda.';
  }
  if (m.contains('already registered') ||
      m.contains('already been registered')) {
    return 'Email sudah terdaftar.';
  }
  if (m.contains('password should be at least')) {
    return 'Password minimal 8 karakter.';
  }
  if (m.contains('token has expired') || m.contains('invalid otp')) {
    return 'Kode verifikasi tidak valid atau sudah kedaluwarsa.';
  }
  if (m.contains('failed host lookup') ||
      m.contains('socketexception') ||
      m.contains('clientexception') ||
      m.contains('timed out') ||
      m.contains('connection')) {
    return 'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.';
  }
  return raw ?? 'Terjadi kesalahan. Coba lagi.';
}

/// Wrapper Auth Supabase. Controller tidak menyentuh client langsung.
class AuthRepository {
  GoTrueClient get _auth => Supa.client.auth;

  static const String mobileRedirectUrl = 'serena://login-callback';
  static const String recoveryRedirectUrl = 'serena://reset-password';

  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  String? get currentUserId => _auth.currentUser?.id;

  Session? get currentSession => _auth.currentSession;

  String get _redirectUrl => kIsWeb ? 'http://localhost:5000' : mobileRedirectUrl;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      await _auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
        emailRedirectTo: _redirectUrl,
      );
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final launched = await _auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: _redirectUrl,
      );
      if (!launched) {
        throw const AuthError(
          'Login Google tidak tersedia atau dibatalkan oleh perangkat.',
        );
      }
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _redirectUrl,
      );
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    try {
      await _auth.verifyOTP(
        email: email,
        token: token,
        type: type,
      );
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? 'http://localhost:5000' : recoveryRedirectUrl,
      );
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.updateUser(UserAttributes(password: newPassword));
      final uid = currentUserId;
      if (uid != null) {
        await Supa.client.from('profiles').update({
          'password_updated_at': DateTime.now().toUtc().toIso8601String(),
        }).eq('id', uid);
      }
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> updateEmail(String newEmail) async {
    try {
      await _auth.updateUser(UserAttributes(email: newEmail));
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> deactivateAccount() async {
    final uid = currentUserId;
    if (uid == null) throw const AuthError('Sesi tidak ditemukan.');
    await Supa.client.from('profiles').update({
      'is_active': false,
      'deactivated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', uid);
  }

  Future<void> deleteAccount() async {
    await Supa.client.rpc<void>('delete_my_account');
  }

  Future<void> refreshSession() async {
    await _auth.refreshSession();
  }

  Future<void> signOutOthers() async {
    try {
      await _auth.signOut(scope: SignOutScope.others);
    } on AuthException catch (e) {
      throw AuthError(_friendly(e.message));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
