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

      if (!result.isSuccess) {
        // ошибка подтверждения кода
        state = state.copyWith(
          isAuthenticated: false,
          isLoading: false,
          error: result.error,
        );
        return false;
      }
      final userIdResult = await _apiService.getUserId();

      if (userIdResult.isSuccess) {
        // код подтвержден И userId получен
        state = state.copyWith(
          isAuthenticated: true,
          userId: userIdResult.data,
          isLoading: false,
        );
        return true;
      } else {
        // код подтвержден,userId не получен
        state = state.copyWith(
          isAuthenticated: false,
          userId: null,
          isLoading: false,
          error: userIdResult.error,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // обновление JWT с RT
  Future<bool> refreshAccessToken() async {
    try {
      final success = await _apiService.refreshToken();
      if (!success) {
        state = const AuthState();
      }
      return success;
    } catch (e) {
      state = const AuthState();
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
    state = AuthState(
      isLoading: state.isLoading,
      isAuthenticated: state.isAuthenticated,
      userId: state.userId,
      error: null,
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
