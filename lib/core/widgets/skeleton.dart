import 'package:flutter/material.dart';
import 'app_card.dart';

/// Bloc animé avec un reflet qui balaie de gauche à droite — la brique de
/// base de tous les skeletons de l'app.
class Skeleton extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool shimmer;

  const Skeleton({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.borderRadius,
    this.shimmer = true,
  });

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500))
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Couleurs très contrastées pour un effet shimmer visible
    final baseColor = scheme.surfaceContainerHighest.withOpacity(0.5);
    final highlightColor = Colors.white.withOpacity(0.7);
    final darkColor = scheme.surfaceContainerHighest.withOpacity(0.3);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (!widget.shimmer) {
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
              color: baseColor,
            ),
          );
        }

        // Position du reflet qui se déplace de gauche à droite
        final position = _controller.value;
        // On fait un mouvement plus large pour que le reflet traverse complètement
        final start = -2.0 + position * 4.0;
        final end = start + 1.5;

        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment(start, 0),
              end: Alignment(end, 0),
              colors: [
                baseColor,
                baseColor,
                highlightColor,
                highlightColor,
                highlightColor,
                baseColor,
                baseColor,
              ],
              stops: const [0.0, 0.1, 0.25, 0.45, 0.65, 0.85, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Reproduit exactement la forme d'une `StatCard` (fichier `35`) :
/// libellé + icône en haut, gros chiffre, petite ligne de footer.
class StatCardSkeleton extends StatelessWidget {
  const StatCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Skeleton(width: 70, height: 11),
              Skeleton(
                  width: 34,
                  height: 34,
                  borderRadius: BorderRadius.circular(11)),
            ],
          ),
          const SizedBox(height: 16),
          const Skeleton(width: 50, height: 26),
          const SizedBox(height: 10),
          const Skeleton(width: 60, height: 10),
        ],
      ),
    );
  }
}

/// Reproduit une ligne de liste type `AppCard` (avatar + 2 lignes de texte),
/// utilisée par Employés, Notifications, Mes dépenses, etc.
class ListCardSkeleton extends StatelessWidget {
  const ListCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Skeleton(
              width: 44,
              height: 44,
              borderRadius: BorderRadius.all(Radius.circular(22))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Skeleton(width: 160, height: 14),
                const SizedBox(height: 8),
                const Skeleton(width: 100, height: 11),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Skeleton(
              width: 60, height: 22, borderRadius: BorderRadius.circular(20)),
        ],
      ),
    );
  }
}

/// Mise en page d'un tableau de bord (bannière + grille de stat cards +
/// graphique + éventuellement une colonne latérale de listes) — utilisé par
/// les 3 tableaux de bord (Employé, CEO, Super Admin).
class DashboardSkeleton extends StatelessWidget {
  final int statCount;
  final bool hasSideColumn;

  const DashboardSkeleton({
    super.key,
    this.statCount = 4,
    this.hasSideColumn = true,
  });

  @override
  Widget build(BuildContext context) {
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Skeleton(
            height: 130, borderRadius: BorderRadius.all(Radius.circular(20))),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: statCount > 2 ? 4 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: List.generate(statCount, (_) => const StatCardSkeleton()),
        ),
        const SizedBox(height: 20),
        const Skeleton(
            height: 260, borderRadius: BorderRadius.all(Radius.circular(16))),
      ],
    );

    if (!hasSideColumn) {
      return Padding(padding: const EdgeInsets.all(28), child: main);
    }

    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Skeleton(width: 120, height: 16),
        const SizedBox(height: 14),
        for (var i = 0; i < 4; i++)
          const Padding(
              padding: EdgeInsets.only(bottom: 12), child: ListCardSkeleton()),
      ],
    );

    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 1100;
      if (isWide) {
        return Padding(
          padding: const EdgeInsets.all(28),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 7, child: main),
            const SizedBox(width: 24),
            Expanded(flex: 3, child: side),
          ]),
        );
      }
      return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [main, const SizedBox(height: 24), side]));
    });
  }
}

/// Mise en page d'une page-liste (rangée de stat cards + N lignes) — Employés,
/// Dépenses à valider, Mes dépenses, Notifications...
class ListPageSkeleton extends StatelessWidget {
  final int statCount;
  final int itemCount;

  const ListPageSkeleton({super.key, this.statCount = 3, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: statCount,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.6,
            children: List.generate(statCount, (_) => const StatCardSkeleton()),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < itemCount; i++)
            const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: ListCardSkeleton()),
        ],
      ),
    );
  }
}

/// Mise en page d'une grille de cartes (Entreprises) : bandeau d'icône +
/// lignes de texte + petits badges — reproduit `_CompanyCard`.
class CardGridSkeleton extends StatelessWidget {
  const CardGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth > 900;
      return Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Skeleton(
                width: 260,
                height: 90,
                borderRadius: BorderRadius.all(Radius.circular(16))),
            const SizedBox(height: 24),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 3 : 1,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 18,
                  childAspectRatio: isWide ? 1.05 : 1.5),
              itemCount: 6,
              itemBuilder: (context, i) => Container(
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Skeleton(height: 70, borderRadius: BorderRadius.zero),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Skeleton(width: 140, height: 14),
                          SizedBox(height: 10),
                          Skeleton(width: 100, height: 11),
                          SizedBox(height: 12),
                          Skeleton(
                              width: 80,
                              height: 18,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
