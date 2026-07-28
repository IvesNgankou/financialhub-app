import 'package:flutter/material.dart';

/// Fait apparaître [child] en fondu + léger glissement vers le haut.
/// Utilisé pour animer l'entrée des cartes/listes (effet "stagger" si on
/// décale [delay] pour chaque élément d'une liste).
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 18,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _fade =
      CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.offsetY / 100),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Helper pour animer une liste entière avec un décalage progressif.
/// Exemple :
/// ```dart
/// staggeredList(items.map((e) => ExpenseCard(expense: e)).toList())
/// ```
List<Widget> staggeredList(List<Widget> children,
    {Duration step = const Duration(milliseconds: 60)}) {
  return [
    for (var i = 0; i < children.length; i++)
      FadeSlideIn(delay: step * i, child: children[i]),
  ];
}
