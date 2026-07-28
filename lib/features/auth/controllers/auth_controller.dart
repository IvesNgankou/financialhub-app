import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({this.user, this.isLoading = false, this.errorMessage});

  AuthState copyWith(
      {UserModel? user,
      bool? isLoading,
      String? errorMessage,
      bool clearError = false}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(const AuthState());

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.login(email: email, password: password);
      state = AuthState(user: user);
    } catch (e) {
      state =
          AuthState(errorMessage: e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.loginWithGoogle();
      state = AuthState(user: user);
    } catch (e) {
      state =
          AuthState(errorMessage: e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<bool> signUpCompanyAdmin({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String position,
    required String companyName,
    required String companyIdentifier,
    required String location,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.signUpCompanyAdmin(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        position: position,
        companyName: companyName,
        companyIdentifier: companyIdentifier,
        location: location,
      );
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state =
          AuthState(errorMessage: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  Future<bool> completeFirstLogin(
      {required String newEmail, required String newPassword}) async {
    if (state.user == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.completeFirstLogin(
        userId: state.user!.id,
        newEmail: newEmail,
        newPassword: newPassword,
      );
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateProfile({required String fullName}) async {
    if (state.user == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.updateProfile(
          userId: state.user!.id, fullName: fullName);
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateCredentials({String? email, String? password}) async {
    if (state.user == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.updateCredentials(
          userId: state.user!.id, email: email, password: password);
      state = AuthState(user: user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState();
  }
}
