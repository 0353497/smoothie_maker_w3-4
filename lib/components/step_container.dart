import 'package:flutter/material.dart';

class StepContainer extends StatelessWidget {
  final VoidCallback onTap;
  final double height;
  final Duration duration;
  final bool isExpanded;
  final Widget? child;
  final Widget expandedChild;

  const StepContainer({
    super.key,
    required this.onTap,
    required this.height,
    this.duration = const Duration(milliseconds: 500),
    this.child,
    required this.isExpanded,
    required this.expandedChild,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        duration: duration,
        height: height,
        child: isExpanded ? expandedChild : child,
      ),
    );
  }
}
