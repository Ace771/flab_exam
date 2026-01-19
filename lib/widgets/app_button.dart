import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'scale_tap.dart';

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isSecondary;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isSecondary = false,
    this.icon,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: ScaleTap(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: widget.isSecondary ? null : AppColors.brandGradient(1),
            color: widget.isSecondary
                ? (isDark ? const Color(0xFF1B2040) : const Color(0xFFF2F4FF))
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(hover ? 0.16 : 0.10),
                blurRadius: hover ? 24 : 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon,
                    size: 18,
                    color: widget.isSecondary
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white),
                const SizedBox(width: 10),
              ],
              Text(
                widget.text,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: widget.isSecondary
                      ? Theme.of(context).colorScheme.primary
                      : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
