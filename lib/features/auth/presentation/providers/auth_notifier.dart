import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.error,
    this.isLoading = false,
  });

  final AuthStatus status;
  final User? user;
  final String? error;
  final bool isLoading;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState(status: AuthStatus.unknown)) {
    _checkAuth();
  }

  final Ref _ref;

  Future<void> _checkAuth() async {
    final checkAuth = _ref.read(checkAuthUseCaseProvider);
    final result = await checkAuth(const NoParams());

    await result.fold(
      (_) async {
        state = const AuthState(status: AuthStatus.unauthenticated);
      },
      (isLoggedIn) async {
        if (isLoggedIn) {
          await _loadUser();
        } else {
          state = const AuthState(status: AuthStatus.unauthenticated);
        }
      },
    );
  }

  Future<void> _loadUser() async {
    final getUser = _ref.read(getCurrentUserUseCaseProvider);
    final result = await getUser(const NoParams());

    result.fold(
      (_) => state = const AuthState(status: AuthStatus.unauthenticated),
      (user) => state = AuthState(status: AuthStatus.authenticated, user: user),
    );
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final login = _ref.read(loginUseCaseProvider);
    final result = await login(LoginParams(email: email, password: password));

    return result.fold(
      (failure) {
        state = AuthState(
          status: AuthStatus.unauthenticated,
          error: failure.message,
          isLoading: false,
        );
        return false;
      },
      (authResult) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: authResult.user,
          isLoading: false,
        );
        return true;
      },
    );
  }

  Future<bool> register(String email, String password, String name) async {
    state = state.copyWith(isLoading: true, error: null);
    final register = _ref.read(registerUseCaseProvider);
    final result = await register(
      RegisterParams(email: email, password: password, name: name),
    );

    return result.fold(
      (failure) {
        state = AuthState(
          status: AuthStatus.unauthenticated,
          error: failure.message,
          isLoading: false,
        );
        return false;
      },
      (authResult) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: authResult.user,
          isLoading: false,
        );
        return true;
      },
    );
  }

  Future<void> logout() async {
    final logout = _ref.read(logoutUseCaseProvider);
    await logout(const NoParams());
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
