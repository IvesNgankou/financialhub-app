import 'package:uuid/uuid.dart';
import '../../../models/user_model.dart';
import '../../../models/user_role.dart';
import '../../company/repositories/company_repository.dart';

/// Repository d'authentification — 100% simulé en mémoire.
/// À remplacer par de vrais appels Supabase plus tard (voir fichier `14`
/// quand tu seras prêt à brancher le backend).
class AuthRepository {
  static final List<UserModel> demoUsers = [
    UserModel(
      id: 'u-super-admin',
      fullName: 'Alice Fotso',
      email: 'superadmin@financialhub.com',
      role: UserRole.superAdmin,
      mustChangePassword: true,
      createdAt: DateTime(2024, 1, 10),
    ),
    UserModel(
      id: 'u-ceo-1',
      fullName: 'Jean Mballa',
      email: 'ceo@financialhub.com',
      role: UserRole.admin,
      companyId: 'company-1',
      createdAt: DateTime(2024, 2, 1),
    ),
    UserModel(
      id: 'u-employee-1',
      fullName: 'Sarah Nguemo',
      email: 'employe@financialhub.com',
      role: UserRole.employee,
      companyId: 'company-1',
      createdAt: DateTime(2024, 3, 5),
    ),
  ];

  static final Map<String, String> _demoPasswords = {
    'superadmin@financialhub.com': 'admin123',
    'ceo@financialhub.com': 'ceo123',
    'employe@financialhub.com': 'employe123',
  };

  final _uuid = const Uuid();
  Future<UserModel> createCeoAccountFromRequest({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String position,
    required String companyName,
    required String companyIdentifier,
    required String location,
    required String rccm,
    required String niu,
    required String legalForm,
    required String sector,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final normalizedEmail = email.trim().toLowerCase();
    if (_demoPasswords.containsKey(normalizedEmail)) {
      throw Exception('Un compte existe déjà avec cet email.');
    }

    final newUserId = _uuid.v4();
    final company = await CompanyRepository().create(
      name: companyName,
      identifier: companyIdentifier,
      location: location,
      adminId: newUserId,
      rccm: rccm,
      niu: niu,
      legalForm: legalForm,
      sector: sector,
    );

    final newUser = UserModel(
      id: newUserId,
      fullName: fullName,
      email: normalizedEmail,
      role: UserRole.admin,
      companyId: company.id,
      phone: phone,
      position: position,
      createdAt: DateTime.now(),
    );

    demoUsers.add(newUser);
    _demoPasswords[normalizedEmail] = password;
    return newUser;
  }

  Future<UserModel> login(
      {required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final normalizedEmail = email.trim().toLowerCase();
    final expectedPassword = _demoPasswords[normalizedEmail];

    if (expectedPassword == null) throw Exception('Identifiants incorrects.');
    if (expectedPassword != password)
      throw Exception('Identifiants incorrects.');

    return demoUsers.firstWhere((u) => u.email == normalizedEmail);
  }

  /// Simule une connexion Google réussie (placeholder — le vrai flow OAuth
  /// arrivera avec Supabase). Se connecte instantanément avec un compte
  /// de démonstration.
  Future<UserModel> loginWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 700));
    const googleEmail = 'google.demo@financialhub.com';
    var user = demoUsers.where((u) => u.email == googleEmail).firstOrNull;
    if (user == null) {
      user = UserModel(
        id: _uuid.v4(),
        fullName: 'Compte Google',
        email: googleEmail,
        role: UserRole.employee,
        companyId: 'company-1',
        createdAt: DateTime.now(),
      );
      demoUsers.add(user);
    }
    return user;
  }

  /// Inscription complète (compte + entreprise), alimentée par ton `RegisterScreen`.
  Future<UserModel> signUpCompanyAdmin({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String position,
    required String companyName,
    required String companyIdentifier,
    required String location,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final normalizedEmail = email.trim().toLowerCase();
    if (_demoPasswords.containsKey(normalizedEmail)) {
      throw Exception('Un compte existe déjà avec cet email.');
    }

    final newUserId = _uuid.v4();
    final company = await CompanyRepository().create(
      name: companyName,
      identifier: companyIdentifier,
      location: location,
      adminId: newUserId,
    );

    final newUser = UserModel(
      id: newUserId,
      fullName: fullName,
      email: normalizedEmail,
      role: UserRole.admin,
      companyId: company.id,
      phone: phone,
      position: position,
      createdAt: DateTime.now(),
    );

    demoUsers.add(newUser);
    _demoPasswords[normalizedEmail] = password;

    return newUser;
  }

  /// Modifie le nom affiché (et éventuellement le poste) de l'utilisateur courant.
  Future<UserModel> updateProfile(
      {required String userId, required String fullName}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = demoUsers.indexWhere((u) => u.id == userId);
    if (index == -1) throw Exception('Utilisateur introuvable.');
    final updated = demoUsers[index].copyWith(fullName: fullName);
    demoUsers[index] = updated;
    return updated;
  }

  /// Change le mot de passe lors de la première connexion et lève le drapeau
  /// `mustChangePassword`.
  Future<UserModel> completeFirstLogin({
    required String userId,
    required String newEmail,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = demoUsers.indexWhere((u) => u.id == userId);
    if (index == -1) throw Exception('Utilisateur introuvable.');

    final oldEmail = demoUsers[index].email;
    _demoPasswords.remove(oldEmail);
    _demoPasswords[newEmail] = newPassword;

    final updated =
        demoUsers[index].copyWith(email: newEmail, mustChangePassword: false);
    demoUsers[index] = updated;
    return updated;
  }

  /// Modifie l'email et/ou le mot de passe de l'utilisateur courant.
  Future<UserModel> updateCredentials(
      {required String userId, String? email, String? password}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = demoUsers.indexWhere((u) => u.id == userId);
    if (index == -1) throw Exception('Utilisateur introuvable.');

    final currentEmail = demoUsers[index].email;
    final newEmail = email?.trim().isNotEmpty == true
        ? email!.trim().toLowerCase()
        : currentEmail;

    if (newEmail != currentEmail) {
      final oldPassword = _demoPasswords.remove(currentEmail);
      _demoPasswords[newEmail] = password ?? oldPassword ?? '';
    } else if (password != null && password.isNotEmpty) {
      _demoPasswords[currentEmail] = password;
    }

    final updated = demoUsers[index].copyWith(email: newEmail);
    demoUsers[index] = updated;
    return updated;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
