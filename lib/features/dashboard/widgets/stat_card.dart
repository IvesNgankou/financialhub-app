import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/localization/app_strings.dart';

class StatCard extends ConsumerStatefulWidget {
  final String label;
  final int value;
  final String? valueText;
  final String? footer;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.label,
    this.value = 0,
    this.valueText,
    required this.icon,
    required this.color,
    this.footer,
  });

  @override
  ConsumerState<StatCard> createState() => _StatCardState();
}

class _StatCardState extends ConsumerState<StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(_hovered ? 0.32 : 0),
              blurRadius: _hovered ? 22 : 0,
              spreadRadius: _hovered ? 1 : 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.of(ref, widget.label),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.outline,
                          fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                        color: widget.color.withOpacity(_hovered ? 0.22 : 0.14),
                        borderRadius: BorderRadius.circular(11)),
                    child: Icon(widget.icon, color: widget.color, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              widget.valueText != null
                  ? Text(widget.valueText!,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis)
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: widget.value.toDouble()),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedValue, child) => Text(
                          animatedValue.round().toString(),
                          style: const TextStyle(
                              fontSize: 30, fontWeight: FontWeight.bold)),
                    ),
              if (widget.footer != null) ...[
                const SizedBox(height: 6),
                Text(AppStrings.of(ref, widget.footer!),
                    style: TextStyle(
                        color: widget.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
