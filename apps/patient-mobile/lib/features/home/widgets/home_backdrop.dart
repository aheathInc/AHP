import 'package:flutter/material.dart';
import '../home_tokens.dart';

class HomeBackdrop extends StatelessWidget {
  const HomeBackdrop(
      {super.key,
      this.bottomGlow,
      this.services = false,
      this.records = false,
      this.messages = false,
      this.consultation = false,
      this.medicines = false,
      this.chat = false,
      this.family = false,
      this.packages = false,
      this.emergency = false});
  final Color? bottomGlow;
  final bool services,
      records,
      messages,
      consultation,
      medicines,
      emergency,
      chat,
      family,
      packages;
  @override
  Widget build(BuildContext context) => RepaintBoundary(child: ExcludeSemantics(
          child: IgnorePointer(child: LayoutBuilder(builder: (context, c) {
        Widget glow(Color color, double size) => SizedBox(
            width: size,
            height: size,
            child: DecoratedBox(
                decoration: BoxDecoration(
                    gradient: RadialGradient(
                        colors: [color, color.withValues(alpha: 0)]))));
        return ColoredBox(
            color: emergency ? const Color(0xFFF1F4F8) : HT.base,
            child: Stack(children: [
              Positioned(
                  left: -c.maxWidth * .45,
                  top: -c.maxWidth * .35,
                  child: glow(
                      family
                          ? const Color(0xFFFFE3D3)
                          : emergency
                              ? const Color(0xFFFFD9DC)
                              : (medicines || packages)
                                  ? const Color(0xFFE3D9FF)
                                  : const Color(0xFFC9F4EC),
                      c.maxWidth * 1.8)),
              Positioned(
                  right: -c.maxWidth * .45,
                  top: c.maxHeight *
                          ((emergency || packages)
                              ? .45
                              : (records || consultation || chat || family)
                                  ? .4
                                  : (services ||
                                          messages ||
                                          medicines ||
                                          emergency)
                                      ? .35
                                      : .3) -
                      c.maxWidth * .4,
                  child: glow(
                      (medicines || packages)
                          ? const Color(0xFFC9F4EC)
                          : const Color(0xFFE3D9FF),
                      c.maxWidth * 1.6)),
              Positioned(
                  left: -c.maxWidth * .5,
                  top: c.maxHeight *
                          (packages
                              ? .92
                              : emergency
                                  ? .88
                                  : (consultation || chat || family)
                                      ? .9
                                      : (records ||
                                              messages ||
                                              medicines ||
                                              emergency)
                                          ? .85
                                          : services
                                              ? .8
                                              : .75) -
                      c.maxWidth * .4,
                  child: glow(
                      bottomGlow ??
                          (family
                              ? const Color(0xFFC9F4EC)
                              : (packages ||
                                      services ||
                                      records ||
                                      consultation ||
                                      medicines ||
                                      emergency)
                                  ? const Color(0xFFDCEBFF)
                                  : const Color(0xFFFFE3D3)),
                      c.maxWidth * 1.6)),
            ]));
      }))));
}
