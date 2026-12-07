import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';

/// Jenis umpan balik semantik untuk dialog & snackbar Serena.
enum AppFeedbackType { info, success, warning, error }

class _FeedbackPalette {
  const _FeedbackPalette({
    required this.icon,
    required this.accent,
    required this.iconBg,
    required this.border,
  });

  final IconData icon;
  final Color accent;
  final Color iconBg;
  final Color border;
}

_FeedbackPalette _resolveFeedbackPalette(AppFeedbackType type) => switch (type) {
      AppFeedbackType.info => const _FeedbackPalette(
          icon: LucideIcons.info,
          accent: AppColors.heroBlue,
          iconBg: AppColors.tileBlue,
          border: AppColors.skyBorderLight,
        ),
      AppFeedbackType.success => const _FeedbackPalette(
          icon: LucideIcons.checkCircle2,
          accent: AppColors.emeraldDark,
          iconBg: AppColors.emerald100,
          border: AppColors.emerald200,
        ),
      AppFeedbackType.warning => const _FeedbackPalette(
          icon: Icons.warning_amber_rounded,
          accent: AppColors.amber700,
          iconBg: AppColors.amber100,
          border: AppColors.warnPillBorder,
        ),
      AppFeedbackType.error => const _FeedbackPalette(
          icon: LucideIcons.xCircle,
          accent: AppColors.red600,
          iconBg: AppColors.red100,
          border: AppColors.red300,
        ),
    };

/// Dialog konfirmasi atau informasi bergaya Serena yang konsisten di seluruh
/// aplikasi.
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    required this.title,
    this.message,
    this.content,
    this.confirmLabel = 'OK',
    this.cancelLabel,
    this.type = AppFeedbackType.info,
    this.icon,
    this.isDestructive = false,
    this.onConfirm,
    this.onCancel,
    super.key,
  });

  final String title;
  final String? message;
  final Widget? content;
  final String confirmLabel;
  final String? cancelLabel;
  final AppFeedbackType type;
  final IconData? icon;
  final bool isDestructive;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final effectiveType = isDestructive && type == AppFeedbackType.info
        ? AppFeedbackType.error
        : type;
    final palette = _resolveFeedbackPalette(effectiveType);

    return Dialog(
      backgroundColor: AppColors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.divider),
            boxShadow: const [
              BoxShadow(
                color: AppColors.rgbaPeriwinkle18,
                blurRadius: 32,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.iconBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border),
                  ),
                  child: Icon(
                    icon ?? palette.icon,
                    size: 24,
                    color: palette.accent,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.h3.copyWith(
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              if (message != null && message!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    fontSize: 13.5,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
              if (content != null) ...[
                const SizedBox(height: 14),
                content!,
              ],
              const SizedBox(height: 20),
              if (cancelLabel != null)
                Row(
                  children: [
                    Expanded(
                      child: _DialogButton(
                        label: cancelLabel!,
                        background: AppColors.slate100,
                        foreground: AppColors.slate700,
                        onTap:
                            onCancel ?? () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DialogButton(
                        label: confirmLabel,
                        gradient: isDestructive
                            ? null
                            : AppColors.primaryGradient,
                        background: isDestructive ? AppColors.danger : null,
                        foreground: AppColors.white,
                        shadowColor: isDestructive
                            ? AppColors.rgbaDanger16
                            : AppColors.rgbaPrimary38,
                        onTap:
                            onConfirm ?? () => Navigator.of(context).pop(true),
                      ),
                    ),
                  ],
                )
              else
                _DialogButton(
                  label: confirmLabel,
                  gradient:
                      isDestructive ? null : AppColors.primaryGradient,
                  background: isDestructive ? AppColors.danger : null,
                  foreground: AppColors.white,
                  shadowColor: isDestructive
                      ? AppColors.rgbaDanger16
                      : AppColors.rgbaPrimary38,
                  onTap: onConfirm ?? () => Navigator.of(context).pop(true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.foreground,
    required this.onTap,
    this.background,
    this.gradient,
    this.shadowColor,
  });

  final String label;
  final Color foreground;
  final VoidCallback onTap;
  final Color? background;
  final Gradient? gradient;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: gradient == null ? background : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: shadowColor == null
              ? null
              : [
                  BoxShadow(
                    color: shadowColor!,
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.button.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

/// Menampilkan dialog konfirmasi dua tombol (`cancelLabel` & `confirmLabel`).
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  AppFeedbackType type = AppFeedbackType.warning,
  IconData? icon,
  bool isDestructive = false,
  bool barrierDismissible = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: AppColors.ink45,
    builder: (ctx) => AppAlertDialog(
      title: title,
      message: message,
      content: content,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      type: type,
      icon: icon,
      isDestructive: isDestructive,
      onCancel: () => Navigator.of(ctx).pop(false),
      onConfirm: () => Navigator.of(ctx).pop(true),
    ),
  );
  return result ?? false;
}

/// Menampilkan dialog informasi satu tombol bergaya Serena.
Future<void> showAppAlertDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? content,
  String confirmLabel = 'Mengerti',
  AppFeedbackType type = AppFeedbackType.info,
  IconData? icon,
  bool isDestructive = false,
}) async {
  await showDialog<void>(
    context: context,
    barrierColor: AppColors.ink45,
    builder: (ctx) => AppAlertDialog(
      title: title,
      message: message,
      content: content,
      confirmLabel: confirmLabel,
      type: type,
      icon: icon,
      isDestructive: isDestructive,
      onConfirm: () => Navigator.of(ctx).pop(),
    ),
  );
}

/// Kartu snackbar mengambang bergaya Serena dengan ikon semantik dan judul opsional.
class AppSnackbarCard extends StatelessWidget {
  const AppSnackbarCard({
    required this.message,
    this.title,
    this.type = AppFeedbackType.info,
    this.icon,
    super.key,
  });

  final String message;
  final String? title;
  final AppFeedbackType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = _resolveFeedbackPalette(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon ?? palette.icon,
              size: 18,
              color: palette.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.trim().isNotEmpty) ...[
                  Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: title != null && title!.trim().isNotEmpty
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Utilitas tunggal untuk menampilkan snackbar/toast konsisten di seluruh app.
abstract final class AppSnackbar {
  static void show({
    required String message,
    String? title,
    AppFeedbackType type = AppFeedbackType.info,
    BuildContext? context,
    IconData? icon,
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    final card = AppSnackbarCard(
      title: title,
      message: message,
      type: type,
      icon: icon,
    );

    final ctx = context ?? Get.context;
    if (ctx != null) {
      final messenger = ScaffoldMessenger.maybeOf(ctx);
      if (messenger != null) {
        messenger
          ..hideCurrentSnackBar()
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.transparent,
              elevation: 0,
              behavior: SnackBarBehavior.floating,
              padding: EdgeInsets.zero,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              duration: duration,
              content: card,
            ),
          );
        return;
      }
    }

    if (Get.overlayContext != null) {
      Get.showSnackbar(
        GetSnackBar(
          backgroundColor: AppColors.transparent,
          boxShadows: const [],
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          borderRadius: 18,
          snackPosition: SnackPosition.TOP,
          duration: duration,
          messageText: card,
        ),
      );
    }
  }

  static void success(
    String message, {
    String? title,
    BuildContext? context,
  }) =>
      show(
        message: message,
        title: title,
        type: AppFeedbackType.success,
        context: context,
      );

  static void error(
    String message, {
    String? title,
    BuildContext? context,
  }) =>
      show(
        message: message,
        title: title,
        type: AppFeedbackType.error,
        context: context,
      );

  static void warning(
    String message, {
    String? title,
    BuildContext? context,
  }) =>
      show(
        message: message,
        title: title,
        type: AppFeedbackType.warning,
        context: context,
      );

  static void info(
    String message, {
    String? title,
    BuildContext? context,
  }) =>
      show(
        message: message,
        title: title,
        context: context,
      );
}
