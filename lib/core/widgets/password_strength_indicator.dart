import 'package:flutter/material.dart';

enum _Strength { empty, weak, medium, strong }

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({super.key, required this.password});

  _Strength get _strength {
    if (password.isEmpty) return _Strength.empty;
    var score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]').hasMatch(password)) score++;

    if (score <= 1) return _Strength.weak;
    if (score <= 3) return _Strength.medium;
    return _Strength.strong;
  }

  (Color, String, double) get _visuals {
    switch (_strength) {
      case _Strength.empty:
        return (Colors.transparent, '', 0);
      case _Strength.weak:
        return (const Color(0xFFEF4444), 'Faible', 0.33);
      case _Strength.medium:
        return (const Color(0xFFF59E0B), 'Moyen', 0.66);
      case _Strength.strong:
        return (const Color(0xFF10B981), 'Fort', 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final (color, label, ratio) = _visuals;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: ratio),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, child) => LinearProgressIndicator(
                  value: value,
                  minHeight: 5,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              label,
              key: ValueKey(label),
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
