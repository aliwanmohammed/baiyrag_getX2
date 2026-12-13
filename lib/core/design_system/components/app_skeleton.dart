import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';

/// Lightweight skeleton primitives for network-heavy surfaces.
/// Uses only Flutter primitives so it works offline and in release builds.
class AppSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double? radius;
  final EdgeInsetsGeometry? margin;

  const AppSkeleton({
    super.key,
    this.width,
    required this.height,
    this.radius,
    this.margin,
  });

  const AppSkeleton.line({
    super.key,
    this.width,
    this.height = 14,
    this.radius,
    this.margin,
  });

  const AppSkeleton.box({
    super.key,
    this.width,
    this.height = 120,
    this.radius,
    this.margin,
  });

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final highlight = Theme.of(context).colorScheme.surface;
    final radius = widget.radius ?? AppRadius.sm;

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment(-1.2 + t * 2.4, 0),
                end: Alignment(-.2 + t * 2.4, 0),
                colors: [base, highlight, base],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AppProductSkeleton extends StatelessWidget {
  final bool compact;
  const AppProductSkeleton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final width = compact ? 132.0 : 170.0;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSkeleton.box(height: 150),
          const SizedBox(height: 10),
          const AppSkeleton.line(width: 110),
          const SizedBox(height: 7),
          const AppSkeleton.line(width: 76, height: 12),
          const SizedBox(height: 12),
          const AppSkeleton.line(width: 92, height: 28),
        ],
      ),
    );
  }
}
