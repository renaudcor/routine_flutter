import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DoubleOutline extends StatelessWidget {
  const DoubleOutline({
    super.key,
    required this.visible,
    required this.child,
    this.radius = 50,
  });

  final bool visible;
  final Widget child;
  final double radius;

  static const _gap = 0.0;
  static const _widthIn = 2.0;
  static const _widthOut = 2.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: const EdgeInsets.all(_gap),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius + _gap + 2),
        border: Border.all(
          color: visible ? AppColors.outlineRetroOut : Colors.transparent,
          width: _widthOut,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: visible ? AppColors.outlineRetroIn : Colors.transparent,
            width: _widthIn,
          ),
        ),
        child: child,
      ),
    );
  }
}

class DoubleOutlineFocus extends StatefulWidget {
  const DoubleOutlineFocus({
    super.key,
    required this.child,
    this.radius = 16,
  });

  final Widget child;
  final double radius;

  @override
  State<DoubleOutlineFocus> createState() => _DoubleOutlineFocusState();
}

class _DoubleOutlineFocusState extends State<DoubleOutlineFocus> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: DoubleOutline(
        visible: _focused,
        radius: widget.radius,
        child: widget.child,
      ),
    );
  }
}

class DoubleOutlineHover extends StatefulWidget {
  const DoubleOutlineHover({
    super.key,
    required this.child,
    this.radius = 999,
  });

  final Widget child;
  final double radius;

  @override
  State<DoubleOutlineHover> createState() => _DoubleOutlineHoverState();
}

class _DoubleOutlineHoverState extends State<DoubleOutlineHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: DoubleOutline(
        visible: _hovered,
        radius: widget.radius,
        child: widget.child,
      ),
    );
  }
}
