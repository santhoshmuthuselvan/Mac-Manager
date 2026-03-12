import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/colors.dart';

enum ButtonActionType { install, uninstall, update, danger, generic }

class MicroAnimatedButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final ButtonActionType type;
  final bool fullWidth;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const MicroAnimatedButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.type = ButtonActionType.generic,
    this.fullWidth = true,
    this.height = 48,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  State<MicroAnimatedButton> createState() => _MicroAnimatedButtonState();
}

class _MicroAnimatedButtonState extends State<MicroAnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: 400.ms);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePress() {
    if (widget.onPressed == null) return;
    
    // Trigger the micro-animation
    _controller.forward(from: 0).then((_) => _controller.reverse());
    
    // Execute the callback
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final style = _getButtonStyle();
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: _handlePress,
        child: AnimatedScale(
          scale: _isHovering ? 1.02 : 1.0,
          duration: 200.ms,
          curve: Curves.easeOutCubic,
          child: Container(
            height: widget.height,
            width: widget.fullWidth ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: widget.onPressed == null 
                  ? AppColors.textSecondary.withAlpha(20) 
                  : (widget.backgroundColor ?? style.backgroundColor),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (_isHovering && widget.onPressed != null)
                  BoxShadow(
                    color: (widget.backgroundColor ?? style.backgroundColor).withAlpha(100),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  _buildAnimatedIcon(style.foregroundColor),
                  const SizedBox(width: 10),
                ],
                Text(
                  widget.label,
                  style: GoogleFonts.inter(
                    color: widget.onPressed == null 
                        ? AppColors.textSecondary 
                        : (widget.foregroundColor ?? style.foregroundColor),
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ).animate(controller: _controller, autoPlay: false)
            .shimmer(duration: 400.ms, color: Colors.white.withAlpha(50))
            .shake(duration: 400.ms, hz: 4),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(Color color) {
    var iconWidget = Icon(
      widget.icon, 
      size: 20, 
      color: widget.onPressed == null ? AppColors.textSecondary : (widget.foregroundColor ?? color)
    );

    switch (widget.type) {
      case ButtonActionType.install:
        return iconWidget.animate(controller: _controller, autoPlay: false)
            .scale(begin: const Offset(1, 1), end: const Offset(1.3, 1.3), duration: 200.ms)
            .then()
            .scale(begin: const Offset(1.3, 1.3), end: const Offset(1, 1), duration: 200.ms);
      case ButtonActionType.uninstall:
      case ButtonActionType.danger:
        return iconWidget.animate(controller: _controller, autoPlay: false)
            .shake(hz: 8, duration: 400.ms);
      case ButtonActionType.update:
        return iconWidget.animate(controller: _controller, autoPlay: false)
            .rotate(duration: 400.ms);
      case ButtonActionType.generic:
        return iconWidget.animate(controller: _controller, autoPlay: false)
            .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: 200.ms)
            .then()
            .scale(begin: const Offset(1.2, 1.2), end: const Offset(1, 1), duration: 200.ms);
    }
  }

  _ButtonStyle _getButtonStyle() {
    switch (widget.type) {
      case ButtonActionType.install:
        return _ButtonStyle(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        );
      case ButtonActionType.uninstall:
      case ButtonActionType.danger:
        return _ButtonStyle(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
        );
      case ButtonActionType.update:
        return _ButtonStyle(
          backgroundColor: AppColors.warning,
          foregroundColor: Colors.white,
        );
      case ButtonActionType.generic:
        return _ButtonStyle(
          backgroundColor: AppColors.surfaceHighlight,
          foregroundColor: AppColors.textPrimary,
        );
    }
  }
}

class _ButtonStyle {
  final Color backgroundColor;
  final Color foregroundColor;

  _ButtonStyle({required this.backgroundColor, required this.foregroundColor});
}
