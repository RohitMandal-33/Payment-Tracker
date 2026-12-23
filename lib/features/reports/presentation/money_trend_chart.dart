import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/ledger_style.dart';
import '../../../core/utils/formatters.dart';

/// Money in and out on one day.
class TrendDay {
  const TrendDay({required this.day, required this.incoming, required this.outgoing});

  final DateTime day;
  final int incoming;
  final int outgoing;
}

/// Money in rises above the line and money out hangs below it, both on the
/// same scale, so direction reads without colour. Touch a day, or slide
/// across, to read its amounts above the chart.
class MoneyTrendChart extends StatefulWidget {
  const MoneyTrendChart({super.key, required this.days});

  final List<TrendDay> days;

  @override
  State<MoneyTrendChart> createState() => _MoneyTrendChartState();
}

class _MoneyTrendChartState extends State<MoneyTrendChart> {
  static const _height = 168.0;
  int? _selected;

  void _select(double x, double width) {
    if (widget.days.isEmpty || width <= 0) return;
    final i = (x / width * widget.days.length).floor().clamp(0, widget.days.length - 1);
    if (i != _selected) setState(() => _selected = i);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final style = LedgerStyle.of(context);
    final days = widget.days;
    final picked = _selected == null ? null : days[_selected!];
    final totalIn = days.fold<int>(0, (a, d) => a + d.incoming);
    final totalOut = days.fold<int>(0, (a, d) => a + d.outgoing);
    final labelStyle = theme.textTheme.bodySmall!;

    Widget key(Color color, String label, int amount, {required bool incoming}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          picked == null ? label : f.signedMoney(amount, incoming: incoming),
          style: picked == null ? theme.textTheme.labelMedium : AppText.amountRow.copyWith(fontSize: 15),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(picked == null ? l.trendHint : f.weekdayDate(picked.day), style: labelStyle),
        const SizedBox(height: 4),
        // A fixed height, so the chart stays put when a day is chosen.
        SizedBox(
          height: 28,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              children: [
                key(AppColors.inMarker, l.moneyCameIn, picked?.incoming ?? 0, incoming: true),
                const SizedBox(width: 16),
                key(AppColors.outMarker, l.moneyWentOut, picked?.outgoing ?? 0, incoming: false),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: '${l.moneyInAndOut}. ${l.moneyCameIn}: ${f.money(totalIn)}. ${l.moneyWentOut}: ${f.money(totalOut)}.',
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              key: const ValueKey('trend-plot'),
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _select(d.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (d) => _select(d.localPosition.dx, box.maxWidth),
              child: CustomPaint(
                size: Size(box.maxWidth, _height),
                painter: _TrendPainter(
                  days: days,
                  selected: _selected,
                  rule: style.rule,
                  axis: style.secondaryText,
                  highlight: AppColors.neutralWash,
                  labelStyle: labelStyle,
                  dayLabel: (d) => f.dayNumber(d.day),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.days,
    required this.selected,
    required this.rule,
    required this.axis,
    required this.highlight,
    required this.labelStyle,
    required this.dayLabel,
    required this.textDirection,
    required this.textScaler,
  });

  final List<TrendDay> days;
  final int? selected;
  final Color rule;
  final Color axis;
  final Color highlight;
  final TextStyle labelStyle;
  final String Function(TrendDay) dayLabel;
  final TextDirection textDirection;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final labelHeight = textScaler.scale(labelStyle.fontSize ?? 13) * 1.6;
    final plot = size.height - labelHeight;
    final maxIn = days.fold<int>(0, (m, d) => math.max(m, d.incoming));
    final maxOut = days.fold<int>(0, (m, d) => math.max(m, d.outgoing));
    // One scale for both directions; the line sits where both sides fit.
    final span = maxIn + maxOut;
    const pad = 6.0;
    final unit = span == 0 ? 0.0 : (plot - 2 * pad) / span;
    final zero = span == 0 ? plot / 2 : pad + maxIn * unit;
    final slot = size.width / days.length;
    final bar = math.max(2.0, math.min(20.0, slot - 2));

    if (selected != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(selected! * slot, 0, slot, size.height), const Radius.circular(4)),
        Paint()..color = highlight,
      );
    }

    // At least 2px, so a small amount beside a large one still shows.
    double length(int amount) => amount == 0 ? 0.0 : math.max<double>(2, amount * unit);
    final radius = Radius.circular(math.min(4.0, bar / 2));
    for (var i = 0; i < days.length; i++) {
      final left = i * slot + (slot - bar) / 2;
      final up = length(days[i].incoming);
      final down = length(days[i].outgoing);
      if (up > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(left, zero - 1 - up, left + bar, zero - 1),
            topLeft: radius,
            topRight: radius,
          ),
          Paint()..color = AppColors.inMarker,
        );
      }
      if (down > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(left, zero + 1, left + bar, zero + 1 + down),
            bottomLeft: radius,
            bottomRight: radius,
          ),
          Paint()..color = AppColors.outMarker,
        );
      }
    }
    canvas.drawLine(
      Offset(0, zero),
      Offset(size.width, zero),
      Paint()
        ..color = axis
        ..strokeWidth = 1,
    );

    // Every day of a week; every fifth day of a month.
    final step = days.length <= 10 ? 1 : 5;
    for (var i = 0; i < days.length; i += step) {
      final text = TextPainter(
        text: TextSpan(text: dayLabel(days[i]), style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      final double x = (i * slot + (slot - text.width) / 2).clamp(0.0, math.max(0.0, size.width - text.width));
      text.paint(canvas, Offset(x, size.height - text.height));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.days != days || old.selected != selected || old.labelStyle != labelStyle || old.axis != axis;
}
