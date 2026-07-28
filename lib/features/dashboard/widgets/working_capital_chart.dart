import 'package:flutter/material.dart';
import '../../../core/widgets/app_card.dart';

class ChartSeries {
  final String label;
  final Color color;
  final List<double> values;
  const ChartSeries(
      {required this.label, required this.color, required this.values});
}

class WorkingCapitalChart extends StatefulWidget {
  final String title;
  final List<String> xLabels;
  final List<ChartSeries> series;

  const WorkingCapitalChart(
      {super.key,
      required this.title,
      required this.xLabels,
      required this.series});

  @override
  State<WorkingCapitalChart> createState() => _WorkingCapitalChartState();
}

class _WorkingCapitalChartState extends State<WorkingCapitalChart> {
  late final Set<int> _hiddenSeries = {};
  int? _activeIndex;

  void _updateActiveIndex(Offset localPosition, double width) {
    final count = widget.xLabels.length;
    if (count < 2) return;
    final step = width / (count - 1);
    final index = (localPosition.dx / step).round().clamp(0, count - 1);
    setState(() => _activeIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visibleSeries = [
      for (var i = 0; i < widget.series.length; i++)
        if (!_hiddenSeries.contains(i)) widget.series[i],
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(widget.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              const Spacer(),
              for (var i = 0; i < widget.series.length; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() {
                      if (_hiddenSeries.contains(i)) {
                        _hiddenSeries.remove(i);
                      } else {
                        _hiddenSeries.add(i);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _hiddenSeries.contains(i)
                            ? Colors.transparent
                            : widget.series[i].color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _hiddenSeries.contains(i)
                                  ? scheme.outlineVariant
                                  : widget.series[i].color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.series[i].label,
                            style: TextStyle(
                              fontSize: 12,
                              color: _hiddenSeries.contains(i)
                                  ? scheme.outline
                                  : scheme.onSurface,
                              decoration: _hiddenSeries.contains(i)
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 180,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, progress, child) {
                return LayoutBuilder(builder: (context, constraints) {
                  return GestureDetector(
                    onPanDown: (d) => _updateActiveIndex(
                        d.localPosition, constraints.maxWidth),
                    onPanUpdate: (d) => _updateActiveIndex(
                        d.localPosition, constraints.maxWidth),
                    onTapDown: (d) => _updateActiveIndex(
                        d.localPosition, constraints.maxWidth),
                    child: MouseRegion(
                      onHover: (e) => _updateActiveIndex(
                          e.localPosition, constraints.maxWidth),
                      onExit: (_) => setState(() => _activeIndex = null),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _LineChartPainter(
                          series: visibleSeries,
                          progress: progress,
                          activeIndex: _activeIndex,
                          gridColor: scheme.outlineVariant.withOpacity(0.25),
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < widget.xLabels.length; i++)
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        _activeIndex == i ? FontWeight.bold : FontWeight.normal,
                    color: _activeIndex == i ? scheme.primary : scheme.outline,
                  ),
                  child: Text(widget.xLabels[i]),
                ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _activeIndex != null
                ? Padding(
                    key: ValueKey(_activeIndex),
                    padding: const EdgeInsets.only(top: 14),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final s in visibleSeries)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: s.color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${s.label} : ${s.values[_activeIndex!].toStringAsFixed(0)}',
                              style: TextStyle(
                                  color: s.color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<ChartSeries> series;
  final double progress;
  final int? activeIndex;
  final Color gridColor;

  _LineChartPainter(
      {required this.series,
      required this.progress,
      required this.activeIndex,
      required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    final maxValue = series
        .expand((s) => s.values)
        .fold<double>(1, (a, b) => a > b ? a : b)
        .clamp(1, double.infinity);

    // Lignes de grille horizontales
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height / 3 * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (final s in series) {
      final points = <Offset>[];
      final step =
          s.values.length > 1 ? size.width / (s.values.length - 1) : 0.0;
      for (var i = 0; i < s.values.length; i++) {
        final x = step * i;
        final y =
            size.height - (s.values[i] / maxValue) * size.height * progress;
        points.add(Offset(x, y));
      }

      final linePaint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 0; i < points.length - 1; i++) {
        final mid = Offset((points[i].dx + points[i + 1].dx) / 2,
            (points[i].dy + points[i + 1].dy) / 2);
        path.quadraticBezierTo(points[i].dx, points[i].dy, mid.dx, mid.dy);
      }
      path.lineTo(points.last.dx, points.last.dy);
      canvas.drawPath(path, linePaint);

      final fillPath = Path.from(path)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [s.color.withOpacity(0.16), s.color.withOpacity(0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);

      // Points
      for (final p in points) {
        canvas.drawCircle(p, 2.4, Paint()..color = s.color);
      }

      // Repère actif
      if (activeIndex != null && activeIndex! < points.length) {
        final active = points[activeIndex!];
        canvas.drawCircle(active, 5, Paint()..color = Colors.white);
        canvas.drawCircle(
            active,
            5,
            Paint()
              ..color = s.color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4);
      }
    }

    if (activeIndex != null && series.isNotEmpty) {
      final step = series.first.values.length > 1
          ? size.width / (series.first.values.length - 1)
          : 0.0;
      final x = step * activeIndex!;
      final linePaint = Paint()
        ..color = gridColor
        ..strokeWidth = 1.2;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.series != series;
}
