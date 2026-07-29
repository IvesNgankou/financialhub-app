import 'package:flutter/material.dart';
import '../../../app/colors.dart';
import '../../../core/utils/formatters.dart';

/// Item de statut affiché dans [ExpenseStatusSummary].
class ExpenseStatusData {
  final String label;
  final int count;
  final double amount;
  final IconData icon;
  final Color color;

  const ExpenseStatusData({
    required this.label,
    required this.count,
    required this.amount,
    required this.icon,
    required this.color,
  });
}

/// Carte de synthèse "répartition des dépenses" : affiche, pour chaque
/// statut (en attente / validées / rejetées), le nombre et le montant total,
/// avec une barre de répartition proportionnelle en bas de carte pour
/// visualiser en un coup d'œil le poids relatif de chaque catégorie.
class ExpenseStatusSummary extends StatelessWidget {
  final List<ExpenseStatusData> items;
  final String title;

  const ExpenseStatusSummary({
    super.key,
    required this.items,
    this.title = 'Répartition de vos dépenses',
  });

  double get _total => items.fold(0, (sum, i) => sum + i.amount);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 700;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outline.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              Text(
                Formatters.currency(_total),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          isWide
              ? Row(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) _Divider(color: scheme.outline),
                      Expanded(
                          child: _StatusTile(data: items[i], total: _total)),
                    ],
                  ],
                )
              : Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      _StatusTile(data: items[i], total: _total),
                    ],
                  ],
                ),
          const SizedBox(height: 22),
          _ProportionBar(items: items, total: _total),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final Color color;
  const _Divider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 78,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: color.withOpacity(0.1),
    );
  }
}

class _StatusTile extends StatefulWidget {
  final ExpenseStatusData data;
  final double total;
  const _StatusTile({required this.data, required this.total});

  @override
  State<_StatusTile> createState() => _StatusTileState();
}

class _StatusTileState extends State<_StatusTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final share = widget.total > 0 ? widget.data.amount / widget.total : 0.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: _hovered
              ? widget.data.color.withOpacity(0.06)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        widget.data.color.withOpacity(0.18),
                        widget.data.color.withOpacity(0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.data.icon,
                      color: widget.data.color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.data.label,
                    style: TextStyle(
                      color: scheme.outline,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.total > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.data.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(share * 100).round()}%',
                      style: TextStyle(
                        color: widget.data.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: widget.data.count.toDouble()),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Text(
                value.round().toString(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              Formatters.currency(widget.data.amount),
              style: TextStyle(
                color: widget.data.color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barre horizontale segmentée montrant le poids proportionnel de chaque
/// statut dans le montant total des dépenses.
class _ProportionBar extends StatelessWidget {
  final List<ExpenseStatusData> items;
  final double total;
  const _ProportionBar({required this.items, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (total <= 0) {
      return Container(
        height: 8,
        decoration: BoxDecoration(
          color: scheme.outline.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            for (final item in items)
              if (item.amount > 0)
                Expanded(
                  flex: (item.amount * 1000 / total).round().clamp(1, 100000),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Container(color: item.color),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
