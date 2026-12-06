import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:serena/core/theme/app_theme.dart';
import 'package:serena/core/widgets/app_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);

  for (final size in const [Size(360, 800), Size(320, 640)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets(
        'showAppConfirmDialog returns cancel/confirm values without overflow ($tag)',
        (tester) async {
      final errors = <FlutterErrorDetails>[];
      final prevOnError = FlutterError.onError;
      FlutterError.onError = errors.add;

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      bool? cancelResult;
      bool? confirmResult;

      try {
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          cancelResult = await showAppConfirmDialog(
                            context,
                            title: 'Perubahan belum disimpan',
                            message:
                                'Seluruh perubahan pada jadwal ini akan hilang jika kamu keluar sekarang.',
                            cancelLabel: 'Batal',
                            confirmLabel: 'Keluar & Batalkan',
                            isDestructive: true,
                          );
                        },
                        child: const Text('Buka Destructive'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          confirmResult = await showAppConfirmDialog(
                            context,
                            title: 'Sesi Lain Sedang Berjalan',
                            message:
                                'Mode Pomodoro sedang aktif. Ganti dengan sesi Deep Focus baru?',
                            cancelLabel: 'Tetap Fokus',
                            confirmLabel: 'Ganti Sesi',
                            type: AppFeedbackType.warning,
                          );
                        },
                        child: const Text('Buka Warning'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Buka Destructive'));
        await tester.pumpAndSettle();

        expect(find.byType(AppAlertDialog), findsOneWidget);
        expect(find.text('Perubahan belum disimpan'), findsOneWidget);

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(cancelResult, isFalse);

        await tester.tap(find.text('Buka Warning'));
        await tester.pumpAndSettle();

        expect(find.byType(AppAlertDialog), findsOneWidget);
        await tester.tap(find.text('Ganti Sesi'));
        await tester.pumpAndSettle();
        expect(confirmResult, isTrue);
      } finally {
        FlutterError.onError = prevOnError;
        tester.view.reset();
      }

      expect(errors, isEmpty);
    });

    testWidgets(
        'AppSnackbar & showAppToast render semantic cards without overflow ($tag)',
        (tester) async {
      final errors = <FlutterErrorDetails>[];
      final prevOnError = FlutterError.onError;
      FlutterError.onError = errors.add;

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      try {
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () => AppSnackbar.success(
                          'Kode verifikasi baru dikirim ke mahasiswa.produktif@student.ac.id.',
                          title: 'Terkirim',
                          context: context,
                        ),
                        child: const Text('Show Success'),
                      ),
                      ElevatedButton(
                        onPressed: () => AppSnackbar.error(
                          'Gagal memperbarui kata sandi karena sesi verifikasi sudah kedaluwarsa.',
                          title: 'Gagal memperbarui sandi',
                          context: context,
                        ),
                        child: const Text('Show Error'),
                      ),
                      ElevatedButton(
                        onPressed: () => AppSnackbar.warning(
                          'Masukkan 6 digit kode verifikasi terlebih dahulu.',
                          title: 'Kode belum lengkap',
                          context: context,
                        ),
                        child: const Text('Show Warning'),
                      ),
                      ElevatedButton(
                        onPressed: () => showAppToast(
                          context,
                          'Preferensi notifikasi disimpan ✓',
                          type: AppFeedbackType.info,
                        ),
                        child: const Text('Show Toast'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        for (final pair in const [
          ('Show Success', 'Terkirim'),
          ('Show Error', 'Gagal memperbarui sandi'),
          ('Show Warning', 'Kode belum lengkap'),
          ('Show Toast', 'Preferensi notifikasi disimpan ✓'),
        ]) {
          await tester.tap(find.text(pair.$1));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(find.byType(AppSnackbarCard), findsOneWidget);
          expect(find.text(pair.$2), findsOneWidget);
          ScaffoldMessenger.of(
            tester.element(find.byType(Scaffold)),
          ).removeCurrentSnackBar();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
        }
      } finally {
        FlutterError.onError = prevOnError;
        tester.view.reset();
      }

      expect(errors, isEmpty);
    });
  }
}
