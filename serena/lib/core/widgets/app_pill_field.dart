import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:serena/core/theme/app_colors.dart';
import 'package:serena/core/theme/app_typography.dart';

/// Input pil layar auth (radius 26, ikon kiri opsional, halo fokus biru, aksi
/// kanan & lencana valid opsional).
class AppPillField extends StatefulWidget {
  const AppPillField({
    required this.hint,
    super.key,
    this.controller,
    this.icon = LucideIcons.mail,
    this.obscure = false,
    this.showToggle = true,
    this.showValidBadge = false,
    this.fillColor,
    this.borderColor,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
  });

  final String hint;
  final TextEditingController? controller;
  final IconData? icon;

  /// Menyamarkan input kata sandi.
  final bool obscure;

  /// Menampilkan tombol mata saat [obscure] bernilai `true`.
  final bool showToggle;

  /// Menampilkan lingkaran hijau `20×20` dengan centang putih di sisi kanan.
  final bool showValidBadge;
  final Color? fillColor;
  final Color? borderColor;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPillField> createState() => _AppPillFieldState();
}

class _AppPillFieldState extends State<AppPillField> {
  final _focusNode = FocusNode();
  bool _hidden = true;
  bool _focused = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  Widget? _buildSuffix() {
    final items = <Widget>[];
    if (widget.showValidBadge) {
      items.add(
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.emerald,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            LucideIcons.check,
            size: 12,
            color: AppColors.white,
          ),
        ),
      );
    }
    if (widget.suffix != null) {
      if (items.isNotEmpty) items.add(const SizedBox(width: 6));
      items.add(widget.suffix!);
    }
    if (widget.obscure && widget.showToggle) {
      if (items.isNotEmpty) items.add(const SizedBox(width: 2));
      items.add(
        IconButton(
          onPressed: () => setState(() => _hidden = !_hidden),
          icon: Icon(
            _hidden ? LucideIcons.eye : LucideIcons.eyeOff,
            size: 19,
            color: AppColors.textMuted,
          ),
          tooltip: _hidden ? 'Tampilkan sandi' : 'Sembunyikan sandi',
        ),
      );
    }

    if (items.isEmpty) return null;

    final hasButton = widget.obscure && widget.showToggle;
    return Padding(
      padding: EdgeInsets.only(right: hasButton ? 6 : 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _errorText != null && _errorText!.isNotEmpty;
    final defaultBg = widget.fillColor ?? AppColors.white.withValues(alpha: 0.95);
    final defaultBorder =
        widget.borderColor ?? AppColors.rgbaSlateBorder90;
    final borderColor = hasError
        ? AppColors.danger
        : (_focused ? AppColors.primaryBlue : defaultBorder);

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 52,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: _focused ? AppColors.white : defaultBg,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: _focused
                  ? [
                      BoxShadow(
                        color: hasError
                            ? AppColors.rgbaDanger16
                            : AppColors.rgbaPrimaryBlue16,
                        spreadRadius: 4,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: AppColors.rgbaSlate03,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
          ),
        ),
        TextFormField(
          focusNode: _focusNode,
          controller: widget.controller,
          obscureText: widget.obscure && _hidden,
          validator: widget.validator == null
              ? null
              : (value) {
                  final err = widget.validator!(value);
                  if (err != _errorText) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) setState(() => _errorText = err);
                    });
                  }
                  return err;
                },
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          textAlignVertical: TextAlignVertical.center,
          cursorColor: AppColors.primaryBlue,
          style: AppTypography.lead.copyWith(
            fontSize: 14.5,
            color: AppColors.slate800,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTypography.lead.copyWith(
              fontSize: 14.5,
              color: AppColors.slate400,
            ),
            filled: false,
            contentPadding: EdgeInsets.fromLTRB(
              widget.icon == null ? 18 : 0,
              15,
              18,
              15,
            ),
            prefixIcon: widget.icon == null
                ? null
                : Icon(widget.icon, size: 18, color: AppColors.slate400),
            prefixIconConstraints: widget.icon == null
                ? null
                : const BoxConstraints(minWidth: 46, minHeight: 52),
            suffixIcon: _buildSuffix(),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 20,
              minHeight: 52,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            errorStyle: AppTypography.caption.copyWith(
              color: AppColors.danger,
              height: 1.35,
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
