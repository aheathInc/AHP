import '../../core/theme.dart';
import 'package:flutter/material.dart';
import '../../core/app_preferences.dart';

import '../home/home_tokens.dart';
import '../home/widgets/glass_surface.dart';
import '../home/widgets/home_backdrop.dart';
import '../home/widgets/home_tap.dart';
import '../services/service_grid_tile.dart';

export '../home/home_tokens.dart';
export '../care/care_surfaces.dart';
export '../services/service_grid_tile.dart';

bool accountPlain(BuildContext context) =>
    MediaQuery.highContrastOf(context) ||
    AppPreferences.instance.solidSurfaces ||
    Theme.of(context).brightness == Brightness.dark ||
    AppPreferences.instance.colorVision != ColorVisionMode.standard;
Color accountInk(BuildContext context) =>
    accountPlain(context) ? AppPalette.of(context).ink : HT.ink;

class _AccountPalette extends InheritedWidget {
  const _AccountPalette({required this.active, required super.child});
  final bool active;
  static bool enabled(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AccountPalette>()?.active ??
      false;
  @override
  bool updateShouldNotify(_AccountPalette oldWidget) =>
      active != oldWidget.active;
}

bool _mappedPalette(BuildContext context) =>
    _AccountPalette.enabled(context) && accountPlain(context);

/// Scoped presentation only: inherited controls retain their state and callbacks.
class AccountScaffold extends StatelessWidget {
  const AccountScaffold(
      {super.key,
      required this.appBar,
      required this.body,
      this.violet = false,
      this.paletteAware = false,
      this.backdrop});
  final AppBar appBar;
  final Widget body;
  final bool violet, paletteAware;
  final Widget? backdrop;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: AppPreferences.instance,
      builder: (context, _) {
        final plain = accountPlain(context);
        final ink = accountInk(context);
        final mapped = paletteAware && plain;
        final p = AppPalette.of(context);
        final theme = Theme.of(context);
        final fieldBorder = OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
                color: mapped ? p.line : const Color(0xFFE3E8EE), width: 1.5));
        return _AccountPalette(
            active: paletteAware,
            child: Theme(
                data: theme.copyWith(
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    fillColor: plain
                        ? theme.colorScheme.surface
                        : const Color(0xFFF7FAFC),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 18),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    labelStyle: TextStyle(
                        fontFamily: 'OpenSans',
                        fontSize: 15,
                        color: plain
                            ? theme.colorScheme.onSurfaceVariant
                            : HT.secondary),
                    helperStyle: TextStyle(
                        fontFamily: 'OpenSans', fontSize: 12, color: ink),
                    helperMaxLines: 12,
                    errorMaxLines: 12,
                    counterStyle: TextStyle(
                        fontFamily: 'OpenSans', fontSize: 12, color: ink),
                    border: fieldBorder,
                    enabledBorder: fieldBorder,
                    focusedBorder: fieldBorder.copyWith(
                        borderSide: BorderSide(
                            color: mapped ? p.action : const Color(0xFF2DD4BF),
                            width: 1.5)),
                    errorBorder: fieldBorder.copyWith(
                        borderSide: const BorderSide(
                            color: Color(0xFFF0384A), width: 1.5)),
                  ),
                  textTheme: theme.textTheme
                      .apply(bodyColor: ink, displayColor: ink)
                      .copyWith(
                        bodyMedium: TextStyle(
                            fontFamily: 'OpenSans',
                            fontSize: 13.5,
                            height: 1.5,
                            color: ink),
                        titleMedium: TextStyle(
                            fontFamily: 'OpenSans',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: ink),
                        headlineSmall: TextStyle(
                            fontFamily: 'OpenSans',
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: ink),
                      ),
                  listTileTheme: ListTileThemeData(
                      textColor: ink,
                      iconColor: mapped ? p.action : HT.tealText,
                      minVerticalPadding: 12,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4)),
                  switchTheme: SwitchThemeData(
                      trackOutlineColor:
                          const WidgetStatePropertyAll(Colors.transparent),
                      thumbColor: WidgetStatePropertyAll(
                          mapped ? p.onAction : Colors.white),
                      trackColor: WidgetStateProperty.resolveWith((s) =>
                          s.contains(WidgetState.selected)
                              ? (mapped ? p.action : HT.deep)
                              : (mapped ? p.line : const Color(0xFFD3DCE5)))),
                  radioTheme: RadioThemeData(
                      fillColor: WidgetStatePropertyAll(
                          mapped ? p.action : HT.tealText)),
                  checkboxTheme: CheckboxThemeData(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      fillColor: WidgetStateProperty.resolveWith((s) =>
                          s.contains(WidgetState.selected)
                              ? (mapped ? p.action : HT.tealText)
                              : Colors.transparent)),
                  outlinedButtonTheme: OutlinedButtonThemeData(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 54),
                          foregroundColor:
                              plain ? theme.colorScheme.primary : HT.tealText,
                          side: BorderSide(
                              color: mapped ? p.action : HT.tealText,
                              width: 1.5),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                              fontFamily: 'OpenSans',
                              fontSize: 15,
                              fontWeight: FontWeight.w500))),
                  textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor:
                              plain ? theme.colorScheme.primary : HT.tealText)),
                ),
                child: Stack(children: [
                  Positioned.fill(
                      child: plain
                          ? ColoredBox(color: theme.scaffoldBackgroundColor)
                          : backdrop ??
                              HomeBackdrop(
                                  consultation: !violet, medicines: violet)),
                  Scaffold(
                      backgroundColor: Colors.transparent,
                      appBar: AppBar(
                          titleTextStyle: TextStyle(
                              fontFamily: 'OpenSans',
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: ink),
                          backgroundColor: Colors.transparent,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          toolbarHeight: appBar.toolbarHeight ??
                              MediaQuery.textScalerOf(context).scale(18) * 2.5 +
                                  12,
                          leadingWidth: 64,
                          leading: Navigator.of(context).canPop()
                              ? Center(
                                  child: AccountCircle(
                                      icon: Icons.arrow_back_rounded,
                                      label: MaterialLocalizations.of(context)
                                          .backButtonTooltip,
                                      onPressed: () =>
                                          Navigator.of(context).maybePop()))
                              : null,
                          title: DefaultTextStyle(
                              style: HT
                                  .text(18, medium: true, color: ink)
                                  .copyWith(fontFamily: 'OpenSans'),
                              child: appBar.title ?? const SizedBox.shrink()),
                          actions: appBar.actions
                              ?.map((action) => action is IconButton
                                  ? Padding(padding: const EdgeInsets.only(right: 10), child: Center(child: AccountCircle(icon: action.icon is Icon ? (action.icon as Icon).icon! : Icons.refresh_rounded, label: action.tooltip ?? MaterialLocalizations.of(context).refreshIndicatorSemanticLabel, onPressed: action.onPressed)))
                                  : action)
                              .toList()),
                      body: SafeArea(top: false, child: body)),
                ])));
      });
}

class AccountCircle extends StatelessWidget {
  const AccountCircle(
      {super.key,
      required this.icon,
      required this.label,
      required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: SizedBox.square(
          dimension: 48,
          child: AccountPanel(
              radius: 999,
              padding: EdgeInsets.zero,
              child: IconButton(
                  tooltip: label,
                  onPressed: onPressed,
                  icon: Icon(icon, size: 21),
                  color: accountInk(context)))));
}

class AccountPanel extends StatelessWidget {
  const AccountPanel(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(14),
      this.radius = 24,
      this.onTap,
      this.accent,
      this.semanticsLabel = ''});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? accent;
  final String semanticsLabel;
  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final inner = onTap == null
        ? content
        : HomeTap(
            label: semanticsLabel,
            onTap: onTap!,
            radius: radius,
            child: content);
    if (accountPlain(context)) {
      return Material(
          color: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(
                  color: _mappedPalette(context) &&
                          (MediaQuery.highContrastOf(context) ||
                              AppPreferences.instance.colorVision ==
                                  ColorVisionMode.highContrast)
                      ? AppPalette.of(context).ink
                      : Theme.of(context).dividerColor,
                  width: _mappedPalette(context) &&
                          (MediaQuery.highContrastOf(context) ||
                              AppPreferences.instance.colorVision ==
                                  ColorVisionMode.highContrast)
                      ? 2
                      : 1)),
          clipBehavior: Clip.antiAlias,
          child: inner);
    }
    return GlassSurface(radius: radius, opacity: .8, child: inner);
  }
}

class AccountNotice extends StatelessWidget {
  const AccountNotice(this.text,
      {super.key,
      this.warning = false,
      this.danger = false,
      this.action,
      this.actionLabel,
      this.icon});
  final String text;
  final bool warning, danger;
  final VoidCallback? action;
  final String? actionLabel;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = accountPlain(context)
        ? p.ink
        : danger
            ? const Color(0xFF7A2E33)
            : warning
                ? const Color(0xFF5C3A00)
                : const Color(0xFF1F4A5A);
    final colors = danger
        ? const [Color(0xFFFFE9EA), Color(0xFFFFE9EA)]
        : warning
            ? const [Color(0xFFFFF1D6), Color(0xFFFFE6C2)]
            : const [Color(0xFFE3F4F2), Color(0xFFEAF2FF)];
    final textRow =
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(
          icon ??
              (warning
                  ? Icons.warning_amber_rounded
                  : Icons.info_outline_rounded),
          size: 20,
          color: color),
      const SizedBox(width: 10),
      Expanded(
          child: Text(text,
              style: TextStyle(
                  fontFamily: 'OpenSans',
                  fontSize: 12.5,
                  height: 1.45,
                  color: color)))
    ]);
    final button = action == null
        ? null
        : FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: _mappedPalette(context) ? p.action : HT.ink,
                foregroundColor:
                    _mappedPalette(context) ? p.onAction : Colors.white,
                minimumSize: const Size(48, 48)),
            onPressed: action,
            child: Text(actionLabel!,
                style: const TextStyle(
                    fontFamily: 'OpenSans',
                    fontSize: 13,
                    fontWeight: FontWeight.w500)));
    return Semantics(
        liveRegion: true,
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: accountPlain(context) ? p.surface : null,
                gradient: accountPlain(context)
                    ? null
                    : LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: accountPlain(context)
                        ? p.line
                        : danger
                            ? const Color(0xFFFFD0D3)
                            : warning
                                ? const Color(0xFFFFD8A0)
                                : const Color(0xFFC9E6E1))),
            child: LayoutBuilder(
                builder: (context, c) => button == null
                    ? textRow
                    : c.maxWidth < 420
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                                textRow,
                                const SizedBox(height: 8),
                                Align(
                                    alignment: Alignment.centerRight,
                                    child: button)
                              ])
                        : Row(children: [
                            Expanded(child: textRow),
                            const SizedBox(width: 12),
                            button
                          ]))));
  }
}

class AccountEmpty extends StatelessWidget {
  const AccountEmpty(this.text, {super.key, this.icon = Icons.inbox_rounded});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext context) => AccountPanel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      child: Column(children: [
        if (_mappedPalette(context))
          Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                  color: AppPalette.of(context).action,
                  borderRadius: BorderRadius.circular(22)),
              child:
                  Icon(icon, size: 30, color: AppPalette.of(context).onAction))
        else
          ServiceIconChip(
              icon: icon,
              colors: const [HT.mint, HT.deep],
              size: 64,
              radius: 22,
              iconSize: 30),
        const SizedBox(height: 12),
        Text(text,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: 'OpenSans',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: accountInk(context)))
      ]));
}

class AccountLoading extends StatelessWidget {
  const AccountLoading({super.key});
  @override
  Widget build(BuildContext context) => AccountPanel(
      padding: const EdgeInsets.all(28),
      child: Center(
          child: SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: _mappedPalette(context)
                      ? AppPalette.of(context).action
                      : HT.deep))));
}

class AccountSection extends StatelessWidget {
  const AccountSection(this.text, {super.key, this.color = HT.deep});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: .2), spreadRadius: 4)
                ])),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: TextStyle(
                    fontFamily: 'OpenSans',
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: accountInk(context))))
      ]));
}

class AccountRow extends StatelessWidget {
  const AccountRow(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      required this.colors,
      required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: '$title. $subtitle',
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    ServiceIconChip(
                        icon: icon, colors: colors, size: 40, iconSize: 21),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(title,
                              style: TextStyle(
                                  fontFamily: 'OpenSans',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: accountInk(context))),
                          Text(subtitle,
                              style: TextStyle(
                                  fontFamily: 'OpenSans',
                                  fontSize: 12,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white70
                                      : HT.secondary))
                        ])),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right_rounded,
                        size: 20, color: HT.secondary)
                  ])))));
}

class AccountForm extends StatelessWidget {
  const AccountForm(
      {super.key,
      required this.child,
      this.title,
      this.icon = Icons.lock_rounded,
      this.colors = HT.violet});
  final Widget child;
  final String? title;
  final IconData icon;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => AccountPanel(
      radius: 26,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null) ...[
          Row(children: [
            ServiceIconChip(icon: icon, colors: colors),
            const SizedBox(width: 12),
            Expanded(
                child: Text(title!,
                    style: TextStyle(
                        fontFamily: 'OpenSans',
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: accountInk(context))))
          ]),
          const SizedBox(height: 14)
        ],
        child
      ]));
}

class AccountButton extends StatelessWidget {
  const AccountButton(
      {super.key,
      required this.onPressed,
      required this.child,
      this.navy = true});
  factory AccountButton.icon(
          {Key? key,
          required VoidCallback? onPressed,
          required Widget icon,
          required Widget label,
          bool navy = true}) =>
      AccountButton(
          key: key,
          onPressed: onPressed,
          navy: navy,
          child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 8),
                Flexible(child: label)
              ]));
  final VoidCallback? onPressed;
  final Widget child;
  final bool navy;
  @override
  Widget build(BuildContext context) => Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: onPressed == null || accountPlain(context)
              ? null
              : LinearGradient(
                  colors: navy
                      ? const [Color(0xFF14507A), HT.ink]
                      : const [HT.mint, Color(0xFF2DD4BF)]),
          color: onPressed == null
              ? const Color(0xFFE1E7ED)
              : accountPlain(context)
                  ? (_mappedPalette(context)
                      ? AppPalette.of(context).action
                      : (navy ? HT.ink : HT.mint))
                  : null,
          boxShadow: onPressed == null || accountPlain(context)
              ? null
              : [
                  BoxShadow(
                      color: (navy ? HT.ink : HT.deep).withValues(alpha: .35),
                      blurRadius: 16,
                      offset: const Offset(0, 8))
                ]),
      child: FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              foregroundColor: _mappedPalette(context)
                  ? AppPalette.of(context).onAction
                  : (navy ? Colors.white : HT.ink),
              disabledForegroundColor: const Color(0xFF8696A6),
              minimumSize: const Size(double.infinity, 54),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              textStyle: const TextStyle(
                  fontFamily: 'OpenSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
          onPressed: onPressed,
          child: child));
}

class AccountStatus extends StatelessWidget {
  const AccountStatus(this.status, {super.key, this.label});
  final String status;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final success = [
      'succeeded',
      'completed',
      'paid',
      'active',
      'granted',
      'resolved'
    ].contains(status);
    final warning = [
      'pending',
      'processing',
      'requires_action',
      'due',
      'received',
      'in_review',
      'escalated'
    ].contains(status);
    final error = ['failed', 'rejected', 'revoked', 'expired'].contains(status);
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: _mappedPalette(context)
                ? Border.all(color: AppPalette.of(context).ink, width: 2)
                : null,
            color: _mappedPalette(context)
                ? AppPalette.of(context).surface
                : success
                    ? const Color(0xFFD9F5E3)
                    : warning
                        ? const Color(0xFFFFF1D6)
                        : error
                            ? const Color(0xFFFFDDE0)
                            : const Color(0xFFE2E8F0)),
        child: Text(label ?? status,
            style: TextStyle(
                fontFamily: 'OpenSans',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _mappedPalette(context)
                    ? AppPalette.of(context).ink
                    : success
                        ? const Color(0xFF146B3A)
                        : warning
                            ? const Color(0xFF7A4B00)
                            : error
                                ? const Color(0xFFB3202F)
                                : const Color(0xFF334155))));
  }
}
