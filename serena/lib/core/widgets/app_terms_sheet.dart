import 'package:flutter/material.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';
import 'package:serena/core/widgets/app_ui.dart';

/// Bottom sheet ringkas Syarat Layanan & Kebijakan Privasi Serena.
Future<void> showTermsPrivacySheet(
  BuildContext context, {
  String title = 'Syarat & Kebijakan Privasi',
}) {
  return showAppSheet(
    context,
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Section(
          heading: '1. Penggunaan Layanan',
          body: 'Serena membantu mahasiswa mengatur jadwal kuliah, tugas, dan '
              'sesi fokus belajar. Gunakan akun pribadimu secara bertanggung '
              'jawab.',
        ),
        const SizedBox(height: 12),
        const _Section(
          heading: '2. Perlindungan Data',
          body: 'Data profil, tugas, dan sesi fokusmu disimpan terenkripsi di '
              'Supabase dengan Row Level Security sehingga hanya akunmu yang '
              'dapat mengaksesnya.',
        ),
        const SizedBox(height: 12),
        const _Section(
          heading: '3. Kontrol Penuh Pengguna',
          body: 'Kamu dapat mengubah informasi pribadi, mengekspor, '
              'menonaktifkan, atau menghapus akun secara permanen kapan saja '
              'melalui menu Keamanan & Privasi.',
        ),
        const SizedBox(height: 18),
        AppFilledButton(
          label: 'Saya Mengerti',
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.heading, required this.body});

  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: AppTypography.label),
          const SizedBox(height: 4),
          Text(
            body,
            style: AppTypography.body.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
