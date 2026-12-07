/// Validator terpusat untuk form Serena. Satu sumber kebenaran,
/// jangan tulis regex validasi di tiap screen.
abstract class AppValidators {
  static String? required(String? v, [String message = 'Wajib diisi']) =>
      (v == null || v.trim().isEmpty) ? message : null;

  static String? email(String? v) {
    final requiredError = required(v, 'Email wajib diisi');
    if (requiredError != null) return requiredError;
    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return re.hasMatch(v!.trim()) ? null : 'Format email tidak valid';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 8) return 'Password minimal 8 karakter';
    return null;
  }

  static String? loginPassword(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static String? Function(String?) confirmPassword(String? Function() other) =>
      (v) {
        if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
        return v == other() ? null : 'Password tidak cocok';
      };

  static String? phone(String? v) {
    final raw = v?.trim() ?? '';
    if (raw.isEmpty) return null;
    final cleaned = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final re = RegExp(r'^(\+62|62|0)8[1-9][0-9]{6,11}$');
    return re.hasMatch(cleaned) ? null : 'Format nomor telepon tidak valid';
  }
}
