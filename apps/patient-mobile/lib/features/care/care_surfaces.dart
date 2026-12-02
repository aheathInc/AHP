import 'package:flutter/material.dart';
import '../home/home_tokens.dart';
import '../home/widgets/glass_surface.dart';

/// Content-sized actions keep clinical copy readable at increased text scales.
class CareAction extends StatelessWidget {
  const CareAction(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon = Icons.refresh_rounded,
      this.navy = false,
      this.busy = false,
      this.locked = false,
      this.minHeight = 48,
      this.showIcon = true});
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool navy, busy, locked, showIcon;
  final double minHeight;
  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground =
        enabled ? (navy ? Colors.white : HT.ink) : const Color(0xFF8696A6);
    return Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: enabled
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: navy
                            ? const [Color(0xFF14507A), HT.ink]
                            : const [HT.mint, Color(0xFF2DD4BF)])
                    : null,
                color: enabled ? null : const Color(0xFFE1E7ED),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                            color: (navy ? HT.ink : HT.teal.last)
                                .withValues(alpha: navy ? .35 : .45),
                            blurRadius: navy ? 20 : 14,
                            offset: const Offset(0, 6))
                      ]
                    : null),
            child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(999),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                    onTap: busy ? null : onPressed,
                    borderRadius: BorderRadius.circular(999),
                    child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: minHeight, minWidth: 48),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 12),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (busy)
                                    SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: foreground))
                                  else if (showIcon)
                                    Icon(icon, size: 20, color: foreground),
                                  if (busy || showIcon)
                                    const SizedBox(width: 8),
                                  Flexible(
                                      child: Text(label,
                                          textAlign: TextAlign.center,
                                          style: HT.text(15,
                                              medium: true,
                                              color: foreground))),
                                  if (locked) ...[
                                    const SizedBox(width: 6),
                                    Icon(Icons.lock_outline_rounded,
                                        size: 16, color: foreground)
                                  ],
                                ])))))));
  }
}

class CareGlassButton extends StatelessWidget {
  const CareGlassButton(
      {super.key,
      required this.label,
      required this.icon,
      required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: label,
      child: Tooltip(
          message: label,
          child: SizedBox.square(
              dimension: 48,
              child: GlassSurface(
                  radius: 999,
                  opacity: .8,
                  child: InkWell(
                      onTap: onPressed,
                      customBorder: const CircleBorder(),
                      child: Icon(icon, size: 21, color: HT.ink))))));
}

class CareHero extends StatelessWidget {
  const CareHero(
      {super.key,
      required this.child,
      this.watermark = Icons.medical_services_rounded,
      this.compact = false, this.showWatermark = true});
  final Widget child;
  final bool compact, showWatermark;
  final IconData watermark;
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(compact ? 22 : 28),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF14507A)
                    .withValues(alpha: compact ? .35 : .38),
                blurRadius: compact ? 24 : 28,
                offset: Offset(0, compact ? 12 : 14))
          ]),
      child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(compact ? 22 : 28),
              border: Border.all(color: Colors.white.withValues(alpha: .18)),
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: HT.recordHero,
                  stops: [0, .55, 1])),
          child: Stack(children: [
            if (!compact)
              Positioned(
                  right: -34,
                  top: -44,
                  child: IgnorePointer(
                      child: ExcludeSemantics(
                          child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                  gradient: RadialGradient(colors: [
                                HT.teal.first.withValues(alpha: .5),
                                HT.teal.first.withValues(alpha: 0)
                              ])))))),
            if (!compact && showWatermark)
              Positioned(
                  right: 10,
                  top: 46,
                  child: IgnorePointer(
                      child: ExcludeSemantics(
                          child: Transform.rotate(
                              angle: -.20944,
                              child: Icon(watermark,
                                  size: 92,
                                  color:
                                      Colors.white.withValues(alpha: .1)))))),
            Padding(
                padding: EdgeInsets.all(compact ? 14 : 16),
                child: DefaultTextStyle(
                    style: DefaultTextStyle.of(context)
                        .style
                        .copyWith(color: Colors.white),
                    child: child)),
          ])));
}
