import 'package:flutter/material.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/utils/formatters.dart';

/// Carte de statistique compacte — même look que la carte d'origine
/// (fond blanc/surface, icône dans un badge teinté), en plus petit :
/// paddings et polices réduits pour une carte nettement plus compacte.
class BubbleStatCard extends StatefulWidget {
  final String label;
  final int count;
  final double amount;
  final IconData icon;
  final Color color;

  const BubbleStatCard({
    super.key,
    required this.label,
    required this.count,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  State<BubbleStatCard> createState() => _BubbleStatCardState();
}

class _BubbleStatCardState extends State<BubbleStatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = widget.color;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: c.withOpacity(_hovered ? 0.28 : 0),
              blurRadius: _hovered ? 18 : 0,
              spreadRadius: _hovered ? 1 : 0,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(color: scheme.outline, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: c.withOpacity(_hovered ? 0.22 : 0.14),
                        borderRadius: BorderRadius.circular(9)),
                    child: Icon(widget.icon, color: c, size: 15),
                  ),
                ],
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: widget.count.toDouble()),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Text(
                  value.round().toString(),
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.bold, height: 1),
                ),
              ),
              // Montant, en pastille, ancré au coin inférieur droit
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    Formatters.currency(widget.amount),
                    style: TextStyle(
                      color: c,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
