import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/app_strings.dart';
import 'app_card.dart';

class MiniStatChip extends ConsumerWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const MiniStatChip(
      {super.key,
      required this.icon,
      required this.color,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(AppStrings.of(ref, label),
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.outline,
                      fontSize: 11.5)),
            ],
          ),
        ],
      ),
    );
  }
}
