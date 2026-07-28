import '../../models/user_model.dart';

/// Service d'authentification.
/// Implémentation actuelle : simulation en mémoire.
/// Implémentation future : Supabase Auth (signInWithPassword, signOut, etc.)
class AuthService {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<UserModel?> signIn({
    required String email,
    required String password,
    required List<UserModel> demoUsers,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final user = demoUsers.where((u) => u.email == email).firstOrNull;
    if (user == null) {
      throw Exception('Aucun compte associé à cet email.');
    }
    // Mot de passe non vérifié réellement en mode simulation (voir AuthRepository).
    _currentUser = user;
    return user;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
