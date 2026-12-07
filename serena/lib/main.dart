import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:serena/app/app.dart';
import 'package:serena/app/app_routes.dart';
import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/services/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await initializeDateFormatting('id');
  await GetStorage.init();
  try {
    await dotenv.load();
  } on Object catch (e) {
    debugPrint('dotenv.load() error: $e');
  }

  final url = _readEnv(
    'SUPABASE_URL',
    const String.fromEnvironment('SUPABASE_URL'),
  );
  final anonKey = _readEnv(
    'SUPABASE_ANON_KEY',
    const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  if (url.isEmpty || anonKey.isEmpty) {
    runApp(const _MissingConfigApp());
    return;
  }

  final store = GetStorage();
  final seenOnboarding = store.read<bool>('onboarding_seen') ?? false;

  await initSupabase(url: url, anonKey: anonKey);

  var session = Supa.client.auth.currentSession;
  if (session != null) {
    try {
      await Supa.client.auth.getUser();
    } on AuthException {
      await Supa.client.auth.signOut();
      session = null;
    } on Object {
      // Abaikan kegagalan jaringan saat validasi sesi lokal.
    }
  }

  final String initialRoute;
  if (session == null) {
    initialRoute = seenOnboarding ? Routes.login : Routes.landing;
  } else {
    final onboarded = await _isOnboarded(session.user.id);
    AuthController.bootLoggedIn = true;
    AuthController.bootOnboarded = onboarded;
    initialRoute = onboarded ? Routes.main : Routes.onboarding;
  }

  ErrorWidget.builder = (FlutterErrorDetails details) {
    debugPrint('FLUTTER_ERROR_CAUGHT: ${details.exception}');
    final isLoggedIn = Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().isLoggedIn.value;
    return Material(
      color: AppColors.slate50,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 48,
                color: AppColors.indigo500,
              ),
              const SizedBox(height: 12),
              const Text(
                'Terjadi kendala tampilan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '${details.exception}',
                style: const TextStyle(fontSize: 12, color: AppColors.webSlate),
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Get.offAllNamed<void>(
                  isLoggedIn ? Routes.main : Routes.login,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.indigo500,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      ),
    );
  };

  runApp(SerenaApp(initialRoute: initialRoute));
}

String _readEnv(String key, String defineFallback) {
  final val = dotenv.isInitialized ? dotenv.env[key]?.trim() : null;
  if (val != null && val.isNotEmpty) return val;
  return defineFallback.trim();
}

Future<bool> _isOnboarded(String userId) async {
  final store = GetStorage();
  final local = store.read<bool>('onboarding_completed_$userId');
  if (local != null) return local;

  try {
    final row = await Supa.client
        .from('profiles')
        .select('onboarding_completed')
        .eq('id', userId)
        .maybeSingle()
        .timeout(const Duration(seconds: 3));
    final val = (row?['onboarding_completed'] as bool?) ?? false;
    await store.write('onboarding_completed_$userId', val);
    return val;
  } on Object {
    return false;
  }
}

class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.creamPageTop,
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.settings_suggest_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
                SizedBox(height: 16),
                Text(
                  'Konfigurasi Lingkungan Belum Lengkap',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Pastikan SUPABASE_URL dan SUPABASE_ANON_KEY tersedia di '
                  'file .env atau --dart-define sebelum menjalankan aplikasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
