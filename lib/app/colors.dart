import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Couleur de marque principale
  static const Color primary = Color.fromARGB(255, 59, 99, 136);
  static const Color primaryDark = Color.fromARGB(255, 52, 78, 102);

  // Couleur secondaire (utilisée par endroits comme accent)
  static const Color secondary = Color.fromARGB(255, 52, 78, 102);

  // Dégradé "hero" (bannières de dashboard, splash screen, panneau de login)
  static const List<Color> heroGradient = [
    Color.fromARGB(255, 59, 99, 136),
    Color.fromARGB(255, 52, 78, 102)
  ];

  // Dégradé des cartes "wallet" façon carte bancaire (sombre, neutre)
  static const List<Color> walletGradientDark = [
    Color(0xFF23262F),
    Color(0xFF14161D)
  ];
  static const List<Color> walletGradientAccent = [primary, primaryDark];

  // Couleurs de statut (utilisées aussi par ExpenseStatus, BudgetProgress...)
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF2563EB);

  // Fonds
  static const Color backgroundLight = Color(0xFFF7F7FB);
  static const Color backgroundDark = Color(0xFF121016);

  /// Renvoie un dégradé linéaire prêt à l'emploi (topLeft → bottomRight).
  static LinearGradient gradient(List<Color> colors) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      );
}
