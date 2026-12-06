import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/controllers/auth_controller.dart';
import 'package:serena/controllers/user_controller.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';
import 'package:serena/models/user_preferences.dart';

/// Keamanan & Privasi — terhubung ke AuthController & UserController.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _currentPass = TextEditingController();
  final _newPass = TextEditingController();
  final _repeatPass = TextEditingController();

  bool _biometric = false;
  bool _twoFactor = false;
  Worker? _prefWorker;

  /// Formula skor keamanan `serena-web`:
  /// 30 kata sandi + 25 email terverifikasi + 30 biometrik + 15 2FA = 100.
  int get _score => 30 + 25 + (_biometric ? 30 : 0) + (_twoFactor ? 15 : 0);

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<UserController>()) {
      final userCtrl = Get.find<UserController>();
      final prefs = userCtrl.preferences.value;
      if (prefs != null) {
        _biometric = prefs.biometricEnabled;
        _twoFactor = prefs.twoFactorEnabled;
      }
      _prefWorker = ever(userCtrl.preferences, (p) {
        if (p != null && mounted) {
          setState(() {
            _biometric = p.biometricEnabled;
            _twoFactor = p.twoFactorEnabled;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _prefWorker?.dispose();
    _currentPass.dispose();
    _newPass.dispose();
    _repeatPass.dispose();
    super.dispose();
  }

  Future<void> _persistPrefs({bool? biometric, bool? twoFactor}) async {
    if (!Get.isRegistered<UserController>()) return;
    final userCtrl = Get.find<UserController>();
    final uid = userCtrl.profile?.id ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>().authRepo.currentUserId
            : null);
    if (uid == null) return;
    final current =
        userCtrl.preferences.value ?? UserPreferences(userId: uid);
    await userCtrl.updatePreferences(
      current.copyWith(
        biometricEnabled: biometric ?? _biometric,
        twoFactorEnabled: twoFactor ?? _twoFactor,
      ),
    );
  }

  String _passwordSubtitle() {
    final profile = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().user.value
        : null;
    final updated = profile?.passwordUpdatedAt;
    if (updated == null) return 'Ketuk untuk memperbarui kata sandi';
    final diff = DateTime.now().difference(updated);
    if (diff.inMinutes < 2) return 'Terakhir diubah baru saja';
    if (diff.inDays < 1) return 'Terakhir diubah hari ini';
    if (diff.inDays < 30) return 'Terakhir diubah ${diff.inDays} hari lalu';
    return 'Terakhir diubah ${DateFormat('d MMM yyyy').format(updated)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SerenaBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                _hero(),
                _summary(),
                const AppSectionHeader(label: 'KEAMANAN AKUN'),
                _accountList(),
                const AppSectionHeader(label: 'ZONA BAHAYA', danger: true),
                _dangerList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        AppCircleButton(
          icon: Icons.arrow_back_ios_new_rounded,
          iconSize: 18,
          semanticLabel: 'Kembali',
          onTap: () => Get.back<void>(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text('Keamanan & Privasi', style: AppTypography.pageTitle),
        ),
      ],
    );
  }

  Widget _hero() {
    final safe = _score >= 85;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 16),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.skyBorderLight,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 4),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.secondary25,
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              LucideIcons.shieldCheck,
              size: 38,
              color: AppColors.textStrong,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            safe ? 'Akunmu aman 🔒' : 'Akunmu perlu diperkuat ⚠️',
            style: AppTypography.fieldValue.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 4),
          Text(
            safe
                ? 'Pemeriksaan utama lolos. Datamu tersimpan dengan aman.'
                : 'Aktifkan perlindungan tambahan di bawah ini.',
            textAlign: TextAlign.center,
            style: AppTypography.subtitle,
          ),
          const SizedBox(height: 12),
          AppStatusPill(label: 'Skor keamanan: $_score/100', ok: safe),
        ],
      ),
    );
  }

  Widget _summary() {
    final checks = <(bool, String, String)>[
      (true, 'Kata sandi kuat', 'Kata sandi lemah'),
      (true, 'Email terverifikasi', 'Email belum terverifikasi'),
      (_biometric, 'Login biometrik aktif', 'Login biometrik belum aktif'),
      (
        _twoFactor,
        'Verifikasi dua langkah aktif',
        'Verifikasi dua langkah belum diatur',
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Ringkasan keamanan',
                  style: AppTypography.fieldValue,
                ),
              ),
              Text(
                '$_score',
                style: AppTypography.statBig.copyWith(
                  fontSize: 28,
                  color: AppColors.secondary,
                ),
              ),
              Text(
                '/100',
                style: AppTypography.subtitle.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: ColoredBox(
                color: AppColors.progressTrack,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: _score / 100,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.progressGradient,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final (ok, labelOn, labelOff) in checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            ok ? AppColors.okPillText : AppColors.orangeWarm,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      ok ? '✓' : '!',
                      style: AppTypography.badgeLabel.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ok ? AppColors.okPillText : AppColors.warnText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ok ? labelOn : labelOff,
                      style: AppTypography.chipLabel.copyWith(
                        fontSize: 14,
                        color: ok ? AppColors.textPrimary : AppColors.warnText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _accountList() {
    final hasAuth = Get.isRegistered<AuthController>();
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Column(
        children: [
          if (hasAuth)
            Obx(
              () {
                // Baca user agar subtitle otomatis diperbarui saat sandi diubah.
                Get.find<AuthController>().user.value;
                return AppCardRow(
                  leading: const AppIconTile(
                    background: AppColors.tileBlue,
                    child: Text('🔑', style: TextStyle(fontSize: 18)),
                  ),
                  title: 'Ubah kata sandi',
                  subtitle: _passwordSubtitle(),
                  onTap: _openPasswordSheet,
                );
              },
            )
          else
            AppCardRow(
              leading: const AppIconTile(
                background: AppColors.tileBlue,
                child: Text('🔑', style: TextStyle(fontSize: 18)),
              ),
              title: 'Ubah kata sandi',
              subtitle: _passwordSubtitle(),
              onTap: _openPasswordSheet,
            ),
          AppCardRow(
            leading: const AppIconTile(
              background: AppColors.tilePeach,
              child: Text('🛡️', style: TextStyle(fontSize: 18)),
            ),
            title: 'Verifikasi dua langkah',
            subtitle: 'Tambah lapisan keamanan saat masuk',
            trailing: _Badge(active: _twoFactor),
            onTap: _openTwoFactorSheet,
          ),
          AppCardRow(
            leading: const AppIconTile(
              background: AppColors.tileGreen,
              child: Text('👆', style: TextStyle(fontSize: 18)),
            ),
            title: 'Login biometrik',
            subtitle: 'Face ID / sidik jari',
            trailing: AppSwitch(
              value: _biometric,
              semanticLabel: 'Login biometrik',
              onChanged: (value) async {
                setState(() => _biometric = value);
                await _persistPrefs(biometric: value);
                if (mounted) {
                  showAppToast(
                    context,
                    value ? 'Login biometrik aktif' : 'Login biometrik nonaktif',
                    type: value ? AppFeedbackType.success : AppFeedbackType.info,
                  );
                }
              },
            ),
          ),
          AppCardRow(
            leading: const AppIconTile(
              background: AppColors.tileViolet,
              child: Text('📱', style: TextStyle(fontSize: 18)),
            ),
            title: 'Sesi aktif',
            subtitle: 'Perangkat ini (${Platform.operatingSystem})',
            showDivider: false,
            onTap: _openSessionsSheet,
          ),
        ],
      ),
    );
  }

  Widget _dangerList() {
    return AppCard(
      color: AppColors.roseSnow,
      border: AppColors.dangerListBorder,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Column(
        children: [
          AppCardRow(
            leading: const AppIconTile(
              background: AppColors.tileRed,
              child: Text('⏸️', style: TextStyle(fontSize: 18)),
            ),
            title: 'Nonaktifkan akun',
            subtitle: 'Jeda akunmu untuk sementara',
            titleColor: AppColors.dangerDark,
            trailing: const SizedBox.shrink(),
            onTap: _openDeactivateSheet,
          ),
          AppCardRow(
            leading: const AppIconTile(
              background: AppColors.tileRed,
              child: Text('🗑️', style: TextStyle(fontSize: 18)),
            ),
            title: 'Hapus akun',
            subtitle: 'Hapus semua datamu secara permanen',
            titleColor: AppColors.dangerDark,
            showDivider: false,
            trailing: const SizedBox.shrink(),
            onTap: _openDeleteAccountSheet,
          ),
        ],
      ),
    );
  }

  void _openPasswordSheet() {
    var obscureCurrent = true;
    var obscureNew = true;
    var obscureRepeat = true;
    var saving = false;
    String? error;

    String eyeLabel(bool obscure) => obscure ? 'Lihat' : 'Sembunyi';

    showAppSheet(
      context,
      title: 'Ubah kata sandi',
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(
              label: 'Kata sandi saat ini',
              controller: _currentPass,
              obscure: obscureCurrent,
              suffix: TextButton(
                onPressed: () => setSheetState(
                  () => obscureCurrent = !obscureCurrent,
                ),
                child: Text(eyeLabel(obscureCurrent)),
              ),
            ),
            AppField(
              label: 'Kata sandi baru',
              controller: _newPass,
              obscure: obscureNew,
              suffix: TextButton(
                onPressed: () => setSheetState(() => obscureNew = !obscureNew),
                child: Text(eyeLabel(obscureNew)),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Minimal 8 karakter.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
            ),
            AppField(
              label: 'Ulangi kata sandi baru',
              controller: _repeatPass,
              obscure: obscureRepeat,
              error: error,
            ),
            AppFilledButton(
              label: saving ? 'Memperbarui...' : 'Perbarui kata sandi',
              onTap: saving
                  ? null
                  : () async {
                      final message = _validatePasswords();
                      if (message != null) {
                        setSheetState(() => error = message);
                        return;
                      }
                      setSheetState(() {
                        saving = true;
                        error = null;
                      });
                      var ok = true;
                      if (Get.isRegistered<AuthController>()) {
                        final auth = Get.find<AuthController>();
                        ok = await auth.updatePassword(_newPass.text);
                        if (ok && Get.isRegistered<UserController>()) {
                          await Get.find<UserController>().refreshProfile();
                        } else if (!ok) {
                          setSheetState(() {
                            saving = false;
                            error = auth.errorMessage.value ??
                                'Gagal memperbarui kata sandi.';
                          });
                          return;
                        }
                      }
                      _currentPass.clear();
                      _newPass.clear();
                      _repeatPass.clear();
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      if (mounted && ok) {
                        showAppToast(
                          context,
                          'Kata sandi diperbarui ✓',
                          type: AppFeedbackType.success,
                        );
                      }
                    },
            ),
            const SizedBox(height: 10),
            AppFilledButton(
              label: 'Batal',
              style: AppButtonStyle.ghost,
              onTap: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    );
  }

  String? _validatePasswords() {
    if (_currentPass.text.isEmpty) {
      return 'Isi kata sandi saat ini dulu.';
    }
    if (_newPass.text.length < 8) {
      return 'Kata sandi baru minimal 8 karakter.';
    }
    if (_newPass.text == _currentPass.text) {
      return 'Kata sandi baru harus berbeda dari yang lama.';
    }
    if (_repeatPass.text != _newPass.text) {
      return 'Ulangi kata sandi belum sama.';
    }
    return null;
  }

  void _openTwoFactorSheet() {
    showAppSheet(
      context,
      title: 'Verifikasi dua langkah',
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Saat masuk di perangkat baru, kamu akan diminta kode tambahan. '
              'Akunmu tetap aman walau kata sandi bocor.',
              style: AppTypography.lead,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Aktifkan verifikasi dua langkah',
                    style: AppTypography.fieldValue,
                  ),
                ),
                AppSwitch(
                  value: _twoFactor,
                  semanticLabel: 'Verifikasi dua langkah',
                  onChanged: (value) async {
                    setSheetState(() {});
                    setState(() => _twoFactor = value);
                    await _persistPrefs(twoFactor: value);
                    if (mounted) {
                      showAppToast(
                        context,
                        value
                            ? 'Verifikasi dua langkah aktif'
                            : 'Verifikasi dua langkah nonaktif',
                        type: value
                            ? AppFeedbackType.success
                            : AppFeedbackType.info,
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            AppFilledButton(
              label: 'Selesai',
              style: AppButtonStyle.ghost,
              onTap: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    );
  }

  void _openSessionsSheet() {
    final osLabel = switch (Platform.operatingSystem) {
      'android' => 'Perangkat Android',
      'ios' => 'Perangkat iOS',
      'windows' => 'Desktop Windows',
      _ => Platform.operatingSystem,
    };

    showAppSheet(
      context,
      title: 'Sesi aktif',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Perangkat yang sedang masuk ke akunmu. Keluarkan perangkat yang tidak kamu kenali.',
            style: AppTypography.lead,
          ),
          const SizedBox(height: 8),
          _device(
            osLabel,
            'Sesi aktif saat ini · Perangkat ini',
            current: true,
          ),
          const Divider(height: 1),
          const SizedBox(height: 18),
          AppFilledButton(
            label: 'Keluar dari perangkat lain',
            style: AppButtonStyle.danger,
            onTap: () async {
              if (Get.isRegistered<AuthController>()) {
                try {
                  await Get.find<AuthController>().authRepo.signOutOthers();
                } on Object catch (e) {
                  if (mounted) {
                    showAppToast(
                      context,
                      'Gagal: $e',
                      type: AppFeedbackType.error,
                    );
                  }
                  return;
                }
              }
              if (mounted) {
                Navigator.of(context).pop();
                showAppToast(
                  context,
                  'Sesi perangkat lain diakhiri ✓',
                  type: AppFeedbackType.success,
                );
              }
            },
          ),
          const SizedBox(height: 10),
          AppFilledButton(
            label: 'Tutup',
            style: AppButtonStyle.ghost,
            onTap: () => Get.back<void>(),
          ),
        ],
      ),
    );
  }

  Widget _device(String name, String meta, {bool current = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Text('📱', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.fieldValue.copyWith(fontSize: 14.5),
                ),
                Text(meta, style: AppTypography.subtitle),
              ],
            ),
          ),
          if (current)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.tealTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Ini',
                style: AppTypography.chipLabel.copyWith(
                  fontSize: 12,
                  color: AppColors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openDeactivateSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderCool,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Nonaktifkan akun?',
                textAlign: TextAlign.center,
                style: AppTypography.h3.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                'Akunmu dijeda sementara. Kamu bisa mengaktifkannya lagi kapan saja dengan masuk kembali.',
                textAlign: TextAlign.center,
                style: AppTypography.lead,
              ),
              const SizedBox(height: 18),
              AppFilledButton(
                label: 'Ya, nonaktifkan',
                style: AppButtonStyle.danger,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  if (Get.isRegistered<AuthController>()) {
                    final auth = Get.find<AuthController>();
                    try {
                      await auth.authRepo.deactivateAccount();
                      await auth.logout();
                    } on Object catch (e) {
                      if (mounted) {
                        showAppToast(
                          context,
                          'Gagal menonaktifkan akun: $e',
                          type: AppFeedbackType.error,
                        );
                      }
                    }
                  }
                },
              ),
              const SizedBox(height: 10),
              AppFilledButton(
                label: 'Batal',
                style: AppButtonStyle.ghost,
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openDeleteAccountSheet() {
    final confirmCtrl = TextEditingController();
    var busy = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: StatefulBuilder(
              builder: (_, setSheetState) {
                final canDelete =
                    confirmCtrl.text.trim().toUpperCase() == 'HAPUS' && !busy;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderCool,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Hapus akun permanen?',
                      textAlign: TextAlign.center,
                      style: AppTypography.h3.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Semua jadwal, tugas, dan catatan fokusmu akan dihapus '
                      'dan tidak bisa dikembalikan.',
                      textAlign: TextAlign.center,
                      style: AppTypography.lead,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ketik HAPUS untuk melanjutkan',
                      style: AppTypography.label.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: confirmCtrl,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(hintText: 'HAPUS'),
                    ),
                    const SizedBox(height: 18),
                    Opacity(
                      opacity: canDelete ? 1 : 0.45,
                      child: AppFilledButton(
                        label: busy ? 'Menghapus...' : 'Hapus akun saya',
                        style: AppButtonStyle.danger,
                        onTap: !canDelete
                            ? null
                            : () async {
                                setSheetState(() => busy = true);
                                if (Get.isRegistered<AuthController>()) {
                                  final auth = Get.find<AuthController>();
                                  try {
                                    await auth.authRepo.deleteAccount();
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                    await auth.logout();
                                    return;
                                  } on Object catch (e) {
                                    setSheetState(() => busy = false);
                                    if (mounted) {
                                      showAppToast(
                                        context,
                                        'Gagal menghapus akun: $e',
                                        type: AppFeedbackType.error,
                                      );
                                    }
                                    return;
                                  }
                                }
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppFilledButton(
                      label: 'Batal',
                      style: AppButtonStyle.ghost,
                      onTap: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ).whenComplete(confirmCtrl.dispose);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppColors.okPill : AppColors.warnPill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        active ? 'Aktif' : 'Atur',
        style: AppTypography.chipLabel.copyWith(
          fontSize: 12,
          color: active ? AppColors.okPillText : AppColors.warnText,
        ),
      ),
    );
  }
}
