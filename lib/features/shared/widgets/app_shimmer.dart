import 'package:flutter/material.dart';

class AppShimmer extends StatefulWidget {

  const AppShimmer({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.radius = 8,
  });
  final double width;
  final double height;
  final double radius;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _animation = Tween<double>(begin: -2, end: 2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat();
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: [
                isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey.shade100, // ✅
                isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,   // ✅
                isDark ? Colors.white.withValues(alpha: 0.04) : Colors.grey.shade100, // ✅
              ],
            ),
          ),
        );
      },
    );
  }
}