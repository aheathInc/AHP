import 'package:flutter/material.dart';
import '../home/home_tokens.dart';
import '../home/widgets/glass_surface.dart';
import '../home/widgets/home_tap.dart';

class ServiceIconChip extends StatelessWidget {
  const ServiceIconChip(
      {super.key,
      required this.icon,
      required this.colors,
      this.size = 38,
      this.foreground = Colors.white,
      this.glass = false,
      this.glassOpacity = .35,
      this.radius = HT.serviceIcon,
      this.iconSize = 21});
  final IconData icon;
  final List<Color> colors;
  final double size, glassOpacity, radius, iconSize;
  final Color foreground;
  final bool glass;
  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: .55)),
          color: glass ? Colors.white.withValues(alpha: glassOpacity) : null,
          gradient: glass
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors)),
      child: Stack(alignment: Alignment.center, children: [
        Positioned(
            top: 1,
            left: 9,
            right: 9,
            child: IgnorePointer(
                child: ExcludeSemantics(
                    child: Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: .55))))),
        Icon(icon, size: iconSize, color: foreground),
      ]));
}

class ServiceGridTile extends StatelessWidget {
  const ServiceGridTile(
      {super.key,
      required this.label,
      required this.icon,
      required this.colors,
      required this.onTap,
      this.disabled = false});
  final String label;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
  final bool disabled;
  @override
  Widget build(BuildContext context) => Opacity(
      opacity: disabled ? .55 : 1,
      child: GlassSurface(
          radius: HT.serviceTile,
          opacity: .78,
          child: Semantics(
              enabled: !disabled,
              child: IgnorePointer(
                  ignoring: disabled,
                  child: HomeTap(
                      label: label,
                      onTap: onTap,
                      radius: HT.serviceTile,
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 64),
                          child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(children: [
                                ServiceIconChip(icon: icon, colors: colors),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(label,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: HT.text(13.5, medium: true)))
                              ]))))))));
}
