class Validators {
  Validators._();

  static String? required(String? value, {String field = 'Ce champ'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field est requis';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email requis';
    final regex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return 'Email invalide';
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) return 'Mot de passe requis';
    if (value.length < minLength) {
      return 'Minimum $minLength caractères';
    }
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Montant requis';
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null) return 'Montant invalide';
    if (parsed <= 0) return 'Le montant doit être positif';
    return null;
  }
}
