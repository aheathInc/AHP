import 'package:flutter/material.dart';
import '../account/account_kit.dart';
export '../account/account_kit.dart';

/// Uses the established hero, with the same accessibility fallback as accounts.
class RemainingHero extends StatelessWidget {
  const RemainingHero({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => accountPlain(context)
      ? AccountPanel(child: child)
      : CareHero(showWatermark: false, child: child);
}

/// A read-only timeline. Callers supply explicit states; this widget infers none.
class StatusTracker extends StatelessWidget {
  const StatusTracker({super.key, required this.steps});
  final List<({String label, bool current, bool done})> steps;
  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ExcludeSemantics(
                    child: Icon(
                        steps[i].done
                            ? Icons.check_circle
                            : steps[i].current
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                        color: accountPlain(context)
                            ? Theme.of(context).colorScheme.primary
                            : steps[i].done
                                ? HT.tealText
                                : steps[i].current
                                    ? const Color(0xFF2F6BFF)
                                    : HT.secondary,
                        size: 24)),
                const SizedBox(width: 12),
                Expanded(
                    child: Semantics(
                        selected: steps[i].current,
                        child: Text(steps[i].label,
                            style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                fontWeight: FontWeight.w500)))),
              ])),
      ]);
}

/// Presentation-only tabs; selection and data ownership remain with the screen.
class RemainingTabs<T> extends StatelessWidget {
  const RemainingTabs(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T>? onChanged;
  @override
  Widget build(BuildContext context) => AccountPanel(
      radius: 28,
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(builder: (context, constraints) {
        final stacked = constraints.maxWidth / options.length <
            MediaQuery.textScalerOf(context).scale(100);
        return Wrap(spacing: 4, runSpacing: 4, children: [
          for (final option in options)
            SizedBox(
                width: stacked
                    ? constraints.maxWidth
                    : (constraints.maxWidth - (options.length - 1) * 4) /
                        options.length,
                child: Semantics(
                    selected: value == option.$1,
                    button: true,
                    child: Material(
                        color: value == option.$1
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                            onTap: onChanged == null
                                ? null
                                : () => onChanged!(option.$1),
                            child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(minHeight: 48),
                                child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 12),
                                    child: Text(option.$2,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: value == option.$1
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .onPrimary
                                                : accountInk(context)))))))))
        ]);
      }));
}

class NumberedSection extends StatelessWidget {
  const NumberedSection(this.number, this.label, {super.key});
  final int number;
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(children: [
        ExcludeSemantics(
            child: CircleAvatar(
                radius: 12,
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                child: Text('$number', style: const TextStyle(fontSize: 13)))),
        const SizedBox(width: 8),
        Expanded(
            child: Text(label,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)))
      ]));
}
