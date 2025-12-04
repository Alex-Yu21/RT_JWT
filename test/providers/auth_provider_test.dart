import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_auth/core/services/api.dart';
import 'package:test_auth/ui/providers/auth_provider.dart';

void main() {
  late MockApiService mockApi;
  late ProviderContainer container;

  setUp(() {
    mockApi = MockApiService();
    container = ProviderContainer(
      overrides: [apiServiceProvider.overrideWithValue(mockApi)],
    );
  });

  tearDown(() {
    container.dispose();
    mockApi.reset();
  });

  group('confirmCode', () {
    test('должен подтвердить код и получить userId', () async {
      mockApi.mockConfirmCode(ApiResult<void>.success(null));
      mockApi.mockGetUserId(ApiResult<String>.success('user123'));

      final notifier = container.read(authProvider.notifier);
      final result = await notifier.confirmCode('test@test.com', '123456');

      expect(result, true);
      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.userId, 'user123');
      expect(state.error, null);
      expect(state.isLoading, false);
    });

    test('должен вернуть ошибку при неверном коде', () async {
      mockApi.mockConfirmCode(ApiResult<void>.error('Неверный код'));

      final notifier = container.read(authProvider.notifier);
      final result = await notifier.confirmCode('test@test.com', 'wrong');

      expect(result, false);
      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.error, 'Неверный код');
    });

    test(
      'должен завершиться ошибкой если код подтвержден но userId не получен',
      () async {
        mockApi.mockConfirmCode(ApiResult<void>.success(null));
        mockApi.mockGetUserId(ApiResult<String>.error('User not found'));

        final notifier = container.read(authProvider.notifier);
        final result = await notifier.confirmCode('test@test.com', '123456');

        expect(result, false);
        final state = container.read(authProvider);
        expect(state.isAuthenticated, false);
        expect(state.userId, null);
        expect(state.error, 'User not found');
      },
    );
  });

  group('sendCode', () {
    test('должен отправить код', () async {
      mockApi.mockSendCode(ApiResult<void>.success(null));

      final notifier = container.read(authProvider.notifier);
      final result = await notifier.sendCode('test@test.com');

      expect(result, true);
      expect(container.read(authProvider).error, null);
      expect(container.read(authProvider).isLoading, false);
    });

    test('должен вернуть ошибку если email не найден', () async {
      mockApi.mockSendCode(ApiResult<void>.error('Email not found'));

      final notifier = container.read(authProvider.notifier);
      final result = await notifier.sendCode('wrong@test.com');

      expect(result, false);
      expect(container.read(authProvider).error, 'Email not found');
    });
  });

  group('checkAuth', () {
    test('должен отметить пользователя как авторизованного', () async {
      mockApi.mockCheckAuth(true);
      mockApi.mockGetUserId(ApiResult<String>.success('user123'));

      final notifier = container.read(authProvider.notifier);
      await notifier.checkAuth();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.userId, 'user123');
    });

    test('должен отметить что пользователь не авторизован', () async {
      mockApi.mockCheckAuth(false);

      final notifier = container.read(authProvider.notifier);
      await notifier.checkAuth();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.userId, null);
    });
  });

  group('logout', () {
    test('должен выйти из аккаунта', () async {
      mockApi.mockConfirmCode(ApiResult<void>.success(null));
      mockApi.mockGetUserId(ApiResult<String>.success('user123'));

      final notifier = container.read(authProvider.notifier);
      await notifier.confirmCode('test@test.com', '123456');
      expect(container.read(authProvider).isAuthenticated, true);

      await notifier.logout();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.userId, null);
      expect(state.error, null);
    });
  });

  group('refreshAccessToken', () {
    test('должен обновить токен', () async {
      mockApi.mockRefreshToken(true);

      final notifier = container.read(authProvider.notifier);
      final result = await notifier.refreshAccessToken();

      expect(result, true);
    });

    test('должен разлогинить если токен не обновлен', () async {
      mockApi.mockConfirmCode(ApiResult<void>.success(null));
      mockApi.mockGetUserId(ApiResult<String>.success('user123'));

      final notifier = container.read(authProvider.notifier);
      await notifier.confirmCode('test@test.com', '123456');
      expect(container.read(authProvider).isAuthenticated, true);

      mockApi.mockRefreshToken(false);
      final result = await notifier.refreshAccessToken();

      expect(result, false);
      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.userId, null);
    });
  });

  group('clearError', () {
    test('должен очистить ошибку', () async {
      mockApi.mockSendCode(ApiResult<void>.error('Test error'));
      final notifier = container.read(authProvider.notifier);
      await notifier.sendCode('test@test.com');
      expect(container.read(authProvider).error, 'Test error');

      notifier.clearError();

      expect(container.read(authProvider).error, null);
    });
  });
}

// мок api сервиса
class MockApiService implements ApiService {
  ApiResult<void>? _sendCodeResult;
  ApiResult<void>? _confirmCodeResult;
  ApiResult<String>? _getUserIdResult;
  bool _checkAuthResult = false;
  bool _refreshTokenResult = false;

  void mockSendCode(ApiResult<void> result) => _sendCodeResult = result;
  void mockConfirmCode(ApiResult<void> result) => _confirmCodeResult = result;
  void mockGetUserId(ApiResult<String> result) => _getUserIdResult = result;
  void mockCheckAuth(bool result) => _checkAuthResult = result;
  void mockRefreshToken(bool result) => _refreshTokenResult = result;

  @override
  Future<ApiResult<void>> sendCode(String email) async {
    if (_sendCodeResult == null) throw Exception('sendCode not mocked');
    return _sendCodeResult!;
  }

  @override
  Future<ApiResult<void>> confirmCode(String email, String code) async {
    if (_confirmCodeResult == null) throw Exception('confirmCode not mocked');
    return _confirmCodeResult!;
  }

  @override
  Future<ApiResult<String>> getUserId() async {
    if (_getUserIdResult == null) throw Exception('getUserId not mocked');
    return _getUserIdResult!;
  }

  @override
  Future<bool> checkAuth() async => _checkAuthResult;

  @override
  Future<bool> refreshToken() async => _refreshTokenResult;

  @override
  Future<void> logout() async {}

  void reset() {
    _sendCodeResult = null;
    _confirmCodeResult = null;
    _getUserIdResult = null;
    _checkAuthResult = false;
    _refreshTokenResult = false;
  }
}
