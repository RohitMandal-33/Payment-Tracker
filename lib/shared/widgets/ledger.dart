import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/ledger_style.dart';
import '../../app/theme/ledger_tokens.dart';
import '../../core/utils/formatters.dart';

/// The faint lifted shadow under cards and list rows.
final softShadow = [
  BoxShadow(
    color: LedgerTokens.ledgerInk.withValues(alpha: 0.08),
    blurRadius: 20,
    spreadRadius: -6,
    offset: const Offset(0, 6),
  ),
];

/// A soft white surface with rounded corners and a faint lifted shadow.
/// In sun mode the shadow gives way to a ruled edge.
BoxDecoration softSurface(BuildContext context, {double radius = 20}) {
  final style = LedgerStyle.of(context);
  return BoxDecoration(
    color: style.surface,
    borderRadius: BorderRadius.all(Radius.circular(radius)),
    border: style.sun ? Border.all(color: style.rule) : null,
    boxShadow: style.sun ? null : softShadow,
  );
}

/// Which way money moved. Decides the marker colour, the ink of the amount,
/// its sign and its icon, so meaning never rests on colour alone.
enum MoneyDirection {
  /// Confirmed money in: cash, bank, cleared cheque. "+", ↓, green.
  incoming,

  /// Money out: person payments, expenses. "−", ↑, terracotta.
  outgoing,

  /// Value that is not money yet: sales value, pending cheques. Gold, no sign.
  value,

  /// Cancelled, voided or plain figures.
  neutral,
}

extension MoneyDirectionStyle on MoneyDirection {
  Color get marker => switch (this) {
    MoneyDirection.incoming => AppColors.inMarker,
    MoneyDirection.outgoing => AppColors.outMarker,
    MoneyDirection.value => AppColors.valueMarker,
    MoneyDirection.neutral => AppColors.border,
  };

  Color get ink => switch (this) {
    MoneyDirection.incoming => AppColors.inInk,
    MoneyDirection.outgoing => AppColors.outInk,
    MoneyDirection.value => AppColors.valueInk,
    MoneyDirection.neutral => AppColors.text,
  };

  IconData? get icon => switch (this) {
    MoneyDirection.incoming => Icons.arrow_downward_rounded,
    MoneyDirection.outgoing => Icons.arrow_upward_rounded,
    _ => null,
  };
}

/// An amount in tabular figures, coloured by its direction, with a sign for
/// money in and out. A long amount switches to the condensed face before it
/// wraps; it is never truncated.
class AmountText extends StatelessWidget {
  const AmountText(
    this.paisa, {
    super.key,
    this.direction = MoneyDirection.neutral,
    this.signed = false,
    this.style,
    this.color,
    this.textAlign = TextAlign.end,
    this.maxWidthFraction = 0.55,
    this.struck = false,
    this.showIcon = false,
  });

  final int paisa;
  final MoneyDirection direction;

  /// Prefix "+" (incoming) or "−" (outgoing). Zero is never signed.
  final bool signed;

  /// Defaults to [AppText.amountRow].
  final TextStyle? style;

  /// Overrides the direction's ink.
  final Color? color;
  final TextAlign textAlign;

  /// The widest the amount may grow, as a share of the screen width.
  final double maxWidthFraction;

  /// Voided records: struck through and excluded from totals.
  final bool struck;

  /// Show ↓ / ↑ before the amount.
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final f = context.fmt;
    // Zero has no direction, so it carries no sign.
    final text = switch ((signed && paisa != 0, direction)) {
      (true, MoneyDirection.incoming) => f.signedMoney(paisa, incoming: true),
      (true, MoneyDirection.outgoing) => f.signedMoney(paisa, incoming: false),
      _ => f.money(paisa),
    };
    final ink = struck ? LedgerStyle.of(context).secondaryText : (color ?? direction.ink);
    var resolved = (style ?? AppText.amountRow).copyWith(
      color: ink,
      decoration: struck ? TextDecoration.lineThrough : null,
      decorationColor: ink,
    );
    final maxWidth = MediaQuery.sizeOf(context).width * maxWidthFraction;
    final painter = TextPainter(
      text: TextSpan(text: text, style: resolved),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final iconSize = (resolved.fontSize ?? 17) * 0.95;
    final iconWidth = showIcon && direction.icon != null ? iconSize + 2 : 0;
    if (painter.width + iconWidth > maxWidth) {
      resolved = resolved.copyWith(fontFamily: AppFonts.sansCondensed, fontWeight: FontWeight.w600);
    }
    painter.dispose();

    final label = Text(text, style: resolved, textAlign: textAlign);
    final icon = direction.icon;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: !showIcon || icon == null
          ? label
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: iconSize, color: ink),
                const SizedBox(width: 2),
                Flexible(child: label),
              ],
            ),
    );
  }
}

/// One row of a ruled ledger page: a marker bar on the leading edge in the
/// direction's base colour and a rule underneath. Rows stack without gaps.
class LedgerRow extends StatelessWidget {
  const LedgerRow({
    super.key,
    required this.child,
    this.marker,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(14, 14, 14, 14),
  });

  final Widget child;

  /// Base colour of the marker bar; none for rows without a direction.
  final Color? marker;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final style = LedgerStyle.of(context);
    final marked = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: marker ?? Colors.transparent, width: style.markerWidth),
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    // Inside a statement group the row is a flat line; the group draws the
    // card and the dividers.
    if (_InGroup.of(context)) {
      return Material(
        color: style.surface,
        child: InkWell(onTap: onTap, child: marked),
      );
    }
    const r = BorderRadius.all(Radius.circular(16));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: r, boxShadow: style.sun ? null : softShadow),
        child: Material(
          color: style.surface,
          shape: RoundedRectangleBorder(
            borderRadius: r,
            side: style.sun ? BorderSide(color: style.rule) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: marker ?? Colors.transparent, width: style.markerWidth + 1),
                ),
              ),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// The look of a [StatusChip].
enum ChipLook { wash, outline }

/// A small labelled status: an icon and a word, never colour alone.
///
/// Pending = gold wash, deposited = gold outline, cleared = green wash,
/// bounced = terracotta wash, cancelled = neutral and struck through,
/// partly paid = terracotta outline.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.ink,
    this.wash,
    this.outline,
    this.icon,
    this.struck = false,
  });

  const StatusChip.pending(this.label, {super.key, this.icon = Icons.hourglass_top_rounded})
    : ink = AppColors.valueInk,
      wash = AppColors.valueWash,
      outline = null,
      struck = false;

  const StatusChip.deposited(this.label, {super.key, this.icon = Icons.account_balance_outlined})
    : ink = AppColors.valueInk,
      wash = null,
      outline = AppColors.valueMarker,
      struck = false;

  const StatusChip.confirmed(this.label, {super.key, this.icon = Icons.check_rounded})
    : ink = AppColors.inInk,
      wash = AppColors.inWash,
      outline = null,
      struck = false;

  const StatusChip.attention(this.label, {super.key, this.icon = Icons.priority_high_rounded})
    : ink = AppColors.outInk,
      wash = AppColors.outWash,
      outline = null,
      struck = false;

  const StatusChip.owed(this.label, {super.key, this.icon})
    : ink = AppColors.outInk,
      wash = null,
      outline = AppColors.outMarker,
      struck = false;

  const StatusChip.neutral(this.label, {super.key, this.icon, this.struck = false})
    : ink = AppColors.textMuted,
      wash = AppColors.neutralWash,
      outline = null;

  final String label;
  final Color ink;
  final Color? wash;
  final Color? outline;
  final IconData? icon;
  final bool struck;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: ink,
      fontWeight: FontWeight.w600,
      height: 1.35,
      decoration: struck ? TextDecoration.lineThrough : null,
      decorationColor: ink,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: wash,
        border: outline == null ? null : Border.all(color: outline!),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 15, color: ink), const SizedBox(width: 4)],
          Flexible(child: Text(label, style: style)),
        ],
      ),
    );
  }
}

/// "In words: One lakh twenty-five thousand rupees", shown under amount
/// inputs so a missing or extra zero is easy to catch.
class AmountInWords extends StatelessWidget {
  const AmountInWords(this.paisa, {super.key});

  final int? paisa;

  @override
  Widget build(BuildContext context) {
    final p = paisa;
    if (p == null || p <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
      child: Text(
        context.l10n.inWords(context.fmt.words(p)),
        key: const ValueKey('amount-in-words'),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.normal),
      ),
    );
  }
}

/// Marks rows drawn inside a [LedgerGroup].
class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;

  @override
  bool updateShouldNotify(_InGroup oldWidget) => false;
}

/// [LedgerGroup] for long lists, inside a [CustomScrollView]: the same
/// rounded card with hairlines, but only the rows on screen are built.
class SliverLedgerGroup extends StatelessWidget {
  const SliverLedgerGroup({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.margin = const EdgeInsets.fromLTRB(16, 4, 16, 6),
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    if (itemCount == 0) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final style = LedgerStyle.of(context);
    const corner = Radius.circular(18);
    return SliverPadding(
      padding: margin,
      sliver: DecoratedSliver(
        decoration: softSurface(context, radius: 18),
        sliver: SliverList.separated(
          itemCount: itemCount,
          separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: style.rule),
          itemBuilder: (context, i) {
            final row = _InGroup(child: itemBuilder(context, i));
            final first = i == 0;
            final last = i == itemCount - 1;
            if (!first && !last) return row;
            // Keep the first and last rows' tap ripple inside the card's corners.
            return ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: first ? corner : Radius.zero,
                bottom: last ? corner : Radius.zero,
              ),
              child: row,
            );
          },
        ),
      ),
    );
  }
}

/// Ledger rows on one rounded white card, divided by hairlines, the way a
/// statement lists its lines: easy to scan, with room between taps.
class LedgerGroup extends StatelessWidget {
  const LedgerGroup({super.key, required this.children, this.margin = const EdgeInsets.fromLTRB(16, 4, 16, 6)});

  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final style = LedgerStyle.of(context);
    const r = BorderRadius.all(Radius.circular(18));
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: softSurface(context, radius: 18),
        child: ClipRRect(
          borderRadius: r,
          child: _InGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: style.rule),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
