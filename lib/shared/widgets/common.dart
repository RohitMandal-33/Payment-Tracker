import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/ledger_tokens.dart';

/// Friendly placeholder for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: LedgerTokens.mutedInk),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ),
        ?trailing,
      ],
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.error_outline,
    title: context.l10n.errorGeneric,
    action: onRetry == null ? null : OutlinedButton(onPressed: onRetry, child: Text(context.l10n.retry)),
  );
}

/// Small labelled chip such as "ADVANCE" or "Driver". [color] is the text
/// ink; [background] the wash. Long text wraps inside the chip.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.color, required this.background, this.icon});

  final String text;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: background, borderRadius: AppRadius.pillAll),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 15, color: color), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600, height: 1.35),
          ),
        ),
      ],
    ),
  );
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
    this.color = AppColors.warning,
    this.background = AppColors.warningBg,
    this.action,
    this.onTap,
  });

  final String message;
  final IconData icon;
  final Color color;
  final Color background;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: AppRadius.controlAll,
    child: InkWell(
      borderRadius: AppRadius.controlAll,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
              ),
            ),
            ?action,
          ],
        ),
      ),
    ),
  );
}

/// Round avatar with a name's initial: cream on Forest Green. Devanagari
/// names show their first letter with its vowel sign ("रा" for राम).
class InitialAvatar extends StatelessWidget {
  const InitialAvatar({super.key, required this.name, this.color, this.background, this.size = 48});

  final String name;

  /// Initial colour; defaults to white, which reads on every palette colour.
  final Color? color;

  /// Circle colour; defaults to a colour picked from the name, so the same
  /// person always gets the same colour and different people look different.
  final Color? background;
  final double size;

  /// Distinct colours in the spirit of contact avatars. Each one keeps white
  /// initials at a contrast of at least 4.5:1.
  static const palette = <Color>[
    Color(0xFF1A73E8), // blue
    Color(0xFFD93025), // red
    Color(0xFF188038), // green
    Color(0xFF8430CE), // purple
    Color(0xFF007B83), // teal
    Color(0xFFB06000), // amber
    Color(0xFFC2185B), // pink
    Color(0xFF3949AB), // indigo
    Color(0xFF795548), // brown
    Color(0xFFBF360C), // deep orange
  ];

  /// Picks a palette colour from the name. Uses its own hash, because
  /// [String.hashCode] is not guaranteed to stay the same between runs.
  static Color colorFor(String name) {
    final key = name.trim().toLowerCase();
    if (key.isEmpty) return palette.first;
    var hash = 0;
    for (final unit in key.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return palette[hash % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.characters.first;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: background ?? colorFor(trimmed),
        child: Text(
          initial.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color ?? Colors.white,
            fontSize: size * 0.4,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// The screen's main action as a solid deep-teal pill with a round icon,
/// used in place of an extended floating action button.
/// The screen's main action: an amber pill with the action's [icon] and the
/// word "Add", the same size and colour on every screen. [label] names the
/// full action for screen readers and the long-press tooltip, such as
/// "Add Payment".
class SolidFab extends StatelessWidget {
  const SolidFab({super.key, required this.onPressed, required this.icon, required this.label});

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  static const _radius = AppRadius.pillAll;
  static const _ink = LedgerTokens.ledgerInk;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: _ink.withValues(alpha: 0.22),
              blurRadius: 14,
              spreadRadius: -4,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: LedgerTokens.actionGold,
          shape: const RoundedRectangleBorder(borderRadius: _radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56, minWidth: 120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 22, 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: _ink.withValues(alpha: 0.12), shape: BoxShape.circle),
                      child: Icon(icon, color: _ink, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      context.l10n.add,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge!.copyWith(color: _ink, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A small round icon button with its name beneath, for a short row of
/// actions such as Call, Message and Statement.
class RoundAction extends StatelessWidget {
  const RoundAction({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: AppRadius.controlAll,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.softCream,
            child: Icon(icon, size: 22, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.text)),
            ),
          ),
        ],
      ),
    ),
  );
}
