import 'package:flutter/material.dart';
import '../../core/utils/formatters.dart';
import 'app_card.dart';

class RankingEntry {
  final String label;
  final double value;
  const RankingEntry({required this.label, required this.value});
}

class RankingBarChart extends StatelessWidget {
  final String title;
  final List<RankingEntry> entries;
  final Color color;

  const RankingBarChart(
      {super.key,
      required this.title,
      required this.entries,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = entries.isEmpty
        ? 1.0
        : entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 18),
          if (entries.isEmpty)
            Text('Pas encore de données.',
                style: TextStyle(color: scheme.outline, fontSize: 12.5))
          else
            for (var i = 0; i < entries.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entries[i].label,
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w600)),
                        Text(Formatters.currency(entries[i].value),
                            style: TextStyle(
                                fontSize: 11.5, color: scheme.outline)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                            begin: 0,
                            end: (entries[i].value / maxValue)
                                .clamp(0, 1)
                                .toDouble()),
                        duration: Duration(milliseconds: 700 + (i * 100)),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) =>
                            LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
