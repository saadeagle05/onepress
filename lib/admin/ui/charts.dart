import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';

/// Chart colours: the shop's coral for the first series and one blue for
/// the second, checked for colour-blind separation and contrast in light
/// and dark mode (dataviz palette validator). Charts never use more than
/// two series; rankings use one colour.
List<Color> chartColors(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const [Color(0xFFF0705A), Color(0xFF4A9BE0)]
    : const [Color(0xFFD63A24), Color(0xFF1F78B4)];

class ChartSeries {
  const ChartSeries(this.label, this.values);
  final String label;
  final List<double> values;
}

/// A line chart over days, with a legend, recessive grid and a hover /
/// touch crosshair with a tooltip. Mirrored in right-to-left languages, so
/// time runs the way the reader reads.
class LineChart extends StatefulWidget {
  const LineChart({
    super.key,
    required this.series,
    required this.labels,
    this.height = 220,
    this.format,
    this.semanticLabel,
  });

  final List<ChartSeries> series;

  /// One label per point (dates).
  final List<String> labels;
  final double height;
  final String Function(double)? format;
  final String? semanticLabel;

  @override
  State<LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<LineChart> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final colors = chartColors(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final n = widget.labels.length;
    final fmt = widget.format ?? (v) => v.round().toString();

    final legend = widget.series.length < 2
        ? const SizedBox.shrink()
        : Wrap(
            spacing: OPSpace.lg,
            children: [
              for (var i = 0; i < widget.series.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 3,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(widget.series[i].label, style: context.text.bodySmall),
                  ],
                ),
            ],
          );

    return Semantics(
      label: widget.semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          legend,
          const SizedBox(height: OPSpace.md),
          SizedBox(
            height: widget.height,
            child: LayoutBuilder(
              builder: (context, c) {
                int? indexAt(Offset p) {
                  if (n < 2) return n == 1 ? 0 : null;
                  final plotW = c.maxWidth - _LinePainter.left;
                  var x = (p.dx - (rtl ? 0 : _LinePainter.left)) / plotW;
                  if (rtl) x = 1 - x;
                  return (x * (n - 1)).round().clamp(0, n - 1);
                }

                return MouseRegion(
                  onHover: (e) =>
                      setState(() => _hover = indexAt(e.localPosition)),
                  onExit: (_) => setState(() => _hover = null),
                  child: GestureDetector(
                    onPanDown: (d) =>
                        setState(() => _hover = indexAt(d.localPosition)),
                    onPanUpdate: (d) =>
                        setState(() => _hover = indexAt(d.localPosition)),
                    onPanEnd: (_) => setState(() => _hover = null),
                    child: Stack(
                      children: [
                        CustomPaint(
                          size: Size(c.maxWidth, widget.height),
                          painter: _LinePainter(
                            series: widget.series,
                            labels: widget.labels,
                            colors: colors,
                            grid: op.border,
                            ink: op.muted,
                            surface: op.card,
                            rtl: rtl,
                            hover: _hover,
                            format: fmt,
                            textStyle: context.text.bodySmall!.copyWith(
                              color: op.muted,
                              fontSize: OPFontSize.micro,
                            ),
                          ),
                        ),
                        if (_hover != null && _hover! < n)
                          _Tooltip(
                            title: widget.labels[_hover!],
                            rows: [
                              for (var i = 0; i < widget.series.length; i++)
                                (
                                  colors[i % colors.length],
                                  widget.series[i].label,
                                  _hover! < widget.series[i].values.length
                                      ? fmt(widget.series[i].values[_hover!])
                                      : '—',
                                ),
                            ],
                            x: _xFor(_hover!, n, c.maxWidth, rtl),
                            maxWidth: c.maxWidth,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static double _xFor(int i, int n, double width, bool rtl) {
    final plotW = width - _LinePainter.left;
    final t = n < 2 ? 0.5 : i / (n - 1);
    return rtl ? plotW * (1 - t) : _LinePainter.left + plotW * t;
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({
    required this.title,
    required this.rows,
    required this.x,
    required this.maxWidth,
  });

  final String title;
  final List<(Color, String, String)> rows;
  final double x;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    const w = 168.0;
    final left = (x + 12 + w > maxWidth ? x - 12 - w : x + 12).clamp(
      0.0,
      math.max(0.0, maxWidth - w),
    );
    return Positioned(
      left: left.toDouble(),
      top: 4,
      width: w,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.all(OPSpace.sm),
          decoration: BoxDecoration(
            color: op.card,
            borderRadius: OPRadius.smallAll,
            border: Border.all(color: op.border),
            boxShadow: OPShadows.raised,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: context.text.labelSmall),
              for (final (c, label, value) in rows)
                Row(
                  children: [
                    Container(width: 8, height: 8, color: c),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        label,
                        style: context.text.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(value, style: context.text.labelMedium),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.series,
    required this.labels,
    required this.colors,
    required this.grid,
    required this.ink,
    required this.surface,
    required this.rtl,
    required this.hover,
    required this.format,
    required this.textStyle,
  });

  /// Room for the value axis.
  static const left = 40.0;
  static const bottom = 22.0;

  final List<ChartSeries> series;
  final List<String> labels;
  final List<Color> colors;
  final Color grid, ink, surface;
  final bool rtl;
  final int? hover;
  final String Function(double) format;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    final plotW = size.width - left;
    final plotH = size.height - bottom;
    final ox = rtl ? 0.0 : left;
    var maxV = 0.0;
    for (final s in series) {
      for (final v in s.values) {
        maxV = math.max(maxV, v);
      }
    }
    final top = _niceMax(maxV);

    double xAt(int i) {
      final t = n < 2 ? 0.5 : i / (n - 1);
      return rtl ? ox + plotW * (1 - t) : ox + plotW * t;
    }

    double yAt(double v) => plotH - (top == 0 ? 0 : v / top) * plotH;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var k = 0; k <= 4; k++) {
      final v = top * k / 4;
      final y = yAt(v);
      canvas.drawLine(Offset(ox, y), Offset(ox + plotW, y), gridPaint);
      _text(
        canvas,
        format(v),
        Offset(rtl ? size.width - left + 6 : 0, y - 7),
        left - 8,
        rtl ? TextAlign.left : TextAlign.right,
      );
    }
    // A few date labels along the bottom.
    final step = math.max(1, (n / 6).ceil());
    for (var i = 0; i < n; i += step) {
      _text(
        canvas,
        labels[i],
        Offset(xAt(i) - 30, plotH + 6),
        60,
        TextAlign.center,
      );
    }

    for (var s = 0; s < series.length; s++) {
      final values = series[s].values;
      if (values.isEmpty) continue;
      final path = Path();
      for (var i = 0; i < values.length && i < n; i++) {
        final p = Offset(xAt(i), yAt(values[i]));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[s % colors.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    if (hover != null && hover! < n) {
      final x = xAt(hover!);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, plotH),
        Paint()
          ..color = ink.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
      for (var s = 0; s < series.length; s++) {
        if (hover! >= series[s].values.length) continue;
        final p = Offset(x, yAt(series[s].values[hover!]));
        canvas.drawCircle(p, 6, Paint()..color = surface);
        canvas.drawCircle(p, 4, Paint()..color = colors[s % colors.length]);
      }
    }
  }

  void _text(Canvas c, String s, Offset at, double width, TextAlign align) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: textStyle),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: width, maxWidth: width);
    tp.paint(c, at);
  }

  static double _niceMax(double v) {
    if (v <= 0) return 4;
    final exp = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final m in [1, 2, 2.5, 5, 10]) {
      if (m * exp >= v) return m * exp;
    }
    return v;
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.series != series || old.hover != hover || old.colors != colors;
}

/// A ranked list of horizontal bars in one colour: top products, countries,
/// stores. Each bar has its label and value in text, so nothing depends on
/// colour, and the list doubles as the table view.
class BarList extends StatelessWidget {
  const BarList({
    super.key,
    required this.items,
    this.format,
    this.max = 10,
    this.emptyText,
  });

  final List<(String, double)> items;
  final String Function(double)? format;
  final int max;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final color = chartColors(context).first;
    final shown = items.take(max).toList();
    if (shown.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: OPSpace.lg),
        child: Text(
          emptyText ?? '—',
          style: context.text.bodyMedium!.copyWith(color: op.muted),
        ),
      );
    }
    final top = shown.map((e) => e.$2).fold<double>(0, math.max);
    final fmt = format ?? (v) => v.round().toString();
    return Column(
      children: [
        for (final (label, value) in shown)
          Tooltip(
            message: '$label: ${fmt(value)}',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: context.text.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(fmt(value), style: context.text.labelMedium),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LayoutBuilder(
                    builder: (context, c) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        width: top == 0
                            ? 0
                            : math.max(4, c.maxWidth * value / top),
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
