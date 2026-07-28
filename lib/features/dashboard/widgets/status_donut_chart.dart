import 'package:flutter/material.dart';
import '../../../core/widgets/app_card.dart';

class DonutSegment {
  final String label;
  final double value;
  final Color color;
  const DonutSegment(
      {required this.label, required this.value, required this.color});
}

class StatusDonutChart extends StatefulWidget {
  final String title;
  final List<DonutSegment> segments;

  const StatusDonutChart(
      {super.key, required this.title, required this.segments});

  @override
  State<StatusDonutChart> createState() => _StatusDonutChartState();
}

class _StatusDonutChartState extends State<StatusDonutChart> {
  int? _selectedIndex;

  double get _total => widget.segments.fold(0, (sum, s) => sum + s.value);

  @override
  Widget build(BuildContext context) {
    final centerValue = _selectedIndex != null
        ? widget.segments[_selectedIndex!].value
        : _total;
    final centerLabel = _selectedIndex != null
        ? widget.segments[_selectedIndex!].label
        : 'Total';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, progress, child) {
                  return SizedBox(
                    width: 130,
                    height: 130,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size.square(130),
                          painter: _DonutPainter(
                            segments: widget.segments,
                            total: _total,
                            progress: progress,
                            selectedIndex: _selectedIndex,
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Column(
                            key: ValueKey('$centerLabel-$centerValue'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(centerValue.toInt().toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20)),
                              Text(centerLabel,
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outline)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < widget.segments.length; i++)
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(() =>
                            _selectedIndex = _selectedIndex == i ? null : i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity:
                                _selectedIndex == null || _selectedIndex == i
                                    ? 1
                                    : 0.4,
                            child: Row(
                              children: [
                                Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                        color: widget.segments[i].color,
                                        shape: BoxShape.circle)),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(widget.segments[i].label,
                                        style:
                                            const TextStyle(fontSize: 12.5))),
                                Text(
                                    widget.segments[i].value.toInt().toString(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12.5)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double total;
  final double progress;
  final int? selectedIndex;

  _DonutPainter(
      {required this.segments,
      required this.total,
      required this.progress,
      required this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final rect = Offset.zero & size;
    var startAngle = -90 * (3.14159265 / 180);

    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      final isSelected = selectedIndex == i;
      final isDimmed = selectedIndex != null && !isSelected;
      final strokeWidth = size.width * (isSelected ? 0.26 : 0.2);
      final sweep = (segment.value / total) * 2 * 3.14159265 * progress;

      final paint = Paint()
        ..color = segment.color.withOpacity(isDimmed ? 0.25 : 1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
          rect.deflate(size.width * 0.13), startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.selectedIndex != selectedIndex ||
      oldDelegate.segments != segments;
}
