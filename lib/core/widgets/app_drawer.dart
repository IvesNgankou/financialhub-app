import 'package:flutter/material.dart';

Future<T?> showAppDrawer<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = 480,
  double rightInset = 0,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer',
    barrierColor: Colors.black.withOpacity(0.34),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, animation, secondaryAnimation) =>
        const SizedBox.shrink(),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      final screenWidth = MediaQuery.of(context).size.width;
      final effectiveWidth = width.clamp(0, screenWidth * 0.94).toDouble();

      return Padding(
        padding: EdgeInsets.only(right: rightInset),
        child: Align(
          alignment: Alignment.centerRight,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(curved),
            child: FadeTransition(
              opacity: curved,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: ClipRRect(
                  borderRadius:
                      const BorderRadius.horizontal(left: Radius.circular(24)),
                  child: Material(
                    elevation: 28,
                    shadowColor: Colors.black.withOpacity(0.35),
                    color: Theme.of(context).colorScheme.surface,
                    child: SizedBox(
                      width: effectiveWidth,
                      height: double.infinity,
                      child: SafeArea(child: Builder(builder: builder)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Future<T?> showNestedDrawer<T>(BuildContext context,
    {required WidgetBuilder builder, double width = 360}) {
  return showAppDrawer<T>(context,
      builder: builder, width: width, rightInset: 56);
}

class AppDrawerHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Color? accentColor;

  const AppDrawerHeader(
      {super.key,
      required this.icon,
      required this.title,
      this.subtitle,
      this.actions,
      this.accentColor});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = accentColor ?? scheme.primary;
    return Column(
      children: [
        Container(
            height: 4,
            decoration: BoxDecoration(
                gradient:
                    LinearGradient(colors: [color, color.withOpacity(0.4)]))),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 18, 12, 18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            border: Border(
                bottom:
                    BorderSide(color: scheme.outlineVariant.withOpacity(0.4))),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 17)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!,
                          style:
                              TextStyle(color: scheme.outline, fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
              ...?actions,
              IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ],
    );
  }
}

class AppDrawerFooter extends StatelessWidget {
  final Widget cancelButton;
  final Widget actionButton;

  const AppDrawerFooter(
      {super.key, required this.cancelButton, required this.actionButton});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          border: Border(
              top: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withOpacity(0.4)))),
      child: Row(
        children: [
          Expanded(child: cancelButton),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: actionButton),
        ],
      ),
    );
  }
}
