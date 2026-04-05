import 'package:flutter/material.dart';

/// Keeps primary BOH actions in the lower screen area (thumb reach on tablets).
class ThumbZone extends StatelessWidget {
  const ThumbZone({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}
