import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_auth/core/services/api.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? userId;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.userId,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? userId,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      error: error ?? this.error,
    );
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState();
  }

  ApiService get _apiService => ref.read(apiServiceProvider);

  // проверка авторизации
  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);

    try {
      final isAuthenticated = await _apiService.checkAuth();

      if (isAuthenticated) {
        final result = await _apiService.getUserId();
        if (result.isSuccess) {
          state = state.copyWith(
            isAuthenticated: true,
            userId: result.data,
            isLoading: false,
          );
        } else {
          state = state.copyWith(isAuthenticated: false, isLoading: false);
        }
      } else {
        state = state.copyWith(isAuthenticated: false, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // отправка кода на почту
  Future<bool> sendCode(String email) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _apiService.sendCode(email);

      state = state.copyWith(
        isLoading: false,
        error: result.isSuccess ? null : result.error,
      );

      return result.isSuccess;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // подтверждение кода
  Future<bool> confirmCode(String email, String code) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _apiService.confirmCode(email, code);

      if (result.isSuccess) {
        final userIdResult = await _apiService.getUserId();

        state = state.copyWith(
          isAuthenticated: true,
          userId: userIdResult.isSuccess ? userIdResult.data : null,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false, error: result.error);
      }

      return result.isSuccess;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // логаут
  Future<void> logout() async {
    await _apiService.logout();
    state = const AuthState();
  }

  // очистка ошибки
  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
