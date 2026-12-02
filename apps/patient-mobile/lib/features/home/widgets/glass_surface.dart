import 'package:flutter/material.dart';
import '../home_tokens.dart';

class GlassSurface extends StatelessWidget {
  const GlassSurface(
      {super.key,
      required this.child,
      this.radius = HT.card,
      this.opacity = .75});
  final Widget child;
  final double radius, opacity;
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: .9)),
          boxShadow: [
            BoxShadow(
                color: HT.ink.withValues(alpha: .07),
                blurRadius: 18,
                offset: const Offset(0, 6))
          ]),
      child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: child));
}
