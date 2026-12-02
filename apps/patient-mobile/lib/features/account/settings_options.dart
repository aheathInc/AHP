import 'package:flutter/material.dart';
import '../../core/app_preferences.dart';
import '../../core/theme.dart';
import 'account_kit.dart';

class SettingsRadioCard extends StatelessWidget {
  const SettingsRadioCard(
      {super.key,
      required this.title,
      required this.selected,
      required this.onChanged,
      this.code,
      this.icon,
      this.colors = HT.blue});
  final String title;
  final bool selected;
  final VoidCallback? onChanged;
  final String? code;
  final IconData? icon;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onChanged != null,
      label: title,
      onTap: onChanged,
      excludeSemantics: true,
      child: _OptionShell(
          selected: selected,
          onTap: onChanged,
          child: Row(children: [
            if (code != null || icon != null) ...[
              _OptionChip(code: code, icon: icon, colors: colors),
              const SizedBox(width: 12)
            ],
            Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppPalette.of(context).ink))),
            const SizedBox(width: 12),
            Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? (_accessible(context)
                            ? AppPalette.of(context).action
                            : HT.deep)
                        : Colors.transparent,
                    border: Border.all(
                        width: 2,
                        color: selected
                            ? (_accessible(context)
                                ? AppPalette.of(context).action
                                : HT.deep)
                            : AppPalette.of(context).inkSoft)),
                child: selected
                    ? Icon(Icons.check,
                        size: 14,
                        color: _accessible(context)
                            ? AppPalette.of(context).onAction
                            : Colors.white)
                    : null)
          ])));
}

bool _accessible(BuildContext context) =>
    AppPreferences.instance.colorVision != ColorVisionMode.standard ||
    MediaQuery.highContrastOf(context);
bool _high(BuildContext context) =>
    AppPreferences.instance.colorVision == ColorVisionMode.highContrast ||
    MediaQuery.highContrastOf(context);

class _OptionChip extends StatelessWidget {
  const _OptionChip({this.code, this.icon, required this.colors});
  final String? code;
  final IconData? icon;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final solid = AppPreferences.instance.solidSurfaces || _accessible(context);
    final color = _accessible(context)
        ? (colors == HT.slate
            ? p.inkSoft
            : colors == HT.violet
                ? p.clay
                : colors == HT.blue
                    ? p.action
                    : p.amber)
        : colors.last;
    final foreground =
        color.computeLuminance() > .179 ? Colors.black : Colors.white;
    return Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            color: solid ? color : null,
            gradient: solid ? null : LinearGradient(colors: colors),
            border: Border.all(color: Colors.white.withValues(alpha: .55))),
        child: code != null
            ? Text(code!,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: solid ? foreground : HT.ink))
            : Icon(icon, size: 19, color: solid ? foreground : Colors.white));
  }
}

class _OptionShell extends StatelessWidget {
  const _OptionShell(
      {required this.child, required this.selected, required this.onTap});
  final Widget child;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final plain = AppPreferences.instance.solidSurfaces || _accessible(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
            decoration: BoxDecoration(
                color: dark || plain
                    ? p.surface
                    : Colors.white.withValues(alpha: selected ? 1 : .8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _high(context)
                        ? p.ink
                        : plain
                            ? p.line
                            : selected
                                ? const Color(0xFF2DD4BF)
                                : Colors.white,
                    width: _high(context)
                        ? 2
                        : selected
                            ? 1.5
                            : 1),
                boxShadow: plain
                    ? null
                    : [
                        BoxShadow(
                            color: (selected ? HT.deep : HT.ink)
                                .withValues(alpha: selected ? .28 : .06),
                            blurRadius: selected ? 22 : 18,
                            offset: Offset(0, selected ? 10 : 6))
                      ]),
            child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                    onTap: onTap,
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            child: child))))));
  }
}

class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow(
      {super.key,
      required this.title,
      required this.description,
      required this.value,
      required this.onChanged});
  final String title, description;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final reduced = AppPreferences.instance.reduceMotion ||
        MediaQuery.disableAnimationsOf(context);
    return Semantics(
        toggled: value,
        label: '$title. $description',
        onTap:onChanged==null?null:()=>onChanged!(!value),
        enabled: onChanged != null,
        excludeSemantics: true,
        child: _OptionShell(
            selected: false,
            onTap: onChanged == null ? null : () => onChanged!(!value),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: p.ink)),
                    const SizedBox(height: 2),
                    Text(description,
                        style: TextStyle(
                            fontSize: 12.5, height: 1.45, color: p.inkSoft))
                  ])),
              const SizedBox(width: 12),
              MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: reduced),
                  child: Switch(key:reduced?ValueKey(value):null,
                      value: value,
                      onChanged: onChanged,
                      activeTrackColor:
                          _accessible(context) ? p.action : HT.deep,
                      inactiveTrackColor: _accessible(context)
                          ? p.line
                          : const Color(0xFFD3DCE5),
                      thumbColor: WidgetStatePropertyAll(
                          _accessible(context) ? p.onAction : Colors.white),
                      trackOutlineColor:
                          const WidgetStatePropertyAll(Colors.transparent)))
            ])));
  }
}
