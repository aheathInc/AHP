import 'package:flutter/material.dart';

/// One semantic action and one clipped ripple for the complete touch target.
class HomeTap extends StatelessWidget {
  const HomeTap(
      {super.key,
      required this.label,
      required this.onTap,
      required this.child,
      this.radius = 24,
      this.selected});
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final double radius;
  final bool? selected;
  @override
  Widget build(BuildContext context) => Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(radius),
              child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                  child: child))));
}
