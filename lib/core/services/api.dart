import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? _accessToken;

  bool _isRefreshing = false;
  Completer<bool>? _refreshCompleter;

  static const String _baseUrl =
      'https://d5dsstfjsletfcftjn3b.apigw.yandexcloud.net';
  static const String _accessTokenKey = 'jwt';
  static const String _refreshTokenKey = 'refreshToken';

  ApiService._internal() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // JWT
          if (_accessToken != null &&
              !options.path.contains('/login') &&
              !options.path.contains('/confirm_code') &&
              !options.path.contains('/refresh_token')) {
            options.headers['Auth'] = 'Bearer $_accessToken';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // истечение токена
          if (error.response?.statusCode == 401) {
            final hasRefreshToken = await _storage.containsKey(
              key: _refreshTokenKey,
            );
            if (hasRefreshToken && await refreshToken()) {
              // повторяем запрос с новым токеном
              return handler.resolve(await _retry(error.requestOptions));
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  // попытка запроса после обновления токена
  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: requestOptions.headers,
      ),
    );
  }

  // отправка кода на почту
  Future<ApiResult<void>> sendCode(String email) async {
    try {
      final response = await _dio.post('/login', data: {'email': email});

      if (response.statusCode == 200) {
        return ApiResult.success(null);
      }
      return ApiResult.error('Неизвестная ошибка');
    } on DioException catch (e) {
      return ApiResult.error(_handleError(e));
    }
  }

  // подтверждение кода и получение токенов
  Future<ApiResult<void>> confirmCode(String email, String code) async {
    try {
      final parsedCode = int.tryParse(code);
      if (parsedCode == null) {
        return ApiResult.error('Код должен содержать только цифры');
      }
      final response = await _dio.post(
        '/confirm_code',
        data: {'email': email, 'code': parsedCode},
      );
      if (response.statusCode == 200 && response.data != null) {
        await _saveTokens(response.data);
        return ApiResult.success(null);
      }
      return ApiResult.error('Неверный код');
    } on DioException catch (e) {
      return ApiResult.error(_handleError(e));
    }
  }

  // обновление токенов
  Future<bool> refreshToken() async {
    if (_isRefreshing) {
      return _refreshCompleter!.future;
    }

    _isRefreshing = true;
    _refreshCompleter = Completer<bool>();

    try {
      final refreshToken = await _storage.read(key: _refreshTokenKey);

      if (refreshToken == null) {
        _refreshCompleter!.complete(false);
        return false;
      }

      final response = await _dio.post(
        '/refresh_token',
        data: {'token': refreshToken},
        options: Options(receiveTimeout: const Duration(seconds: 7)),
      );

      if (response.statusCode == 200 && response.data != null) {
        await _saveTokens(response.data);
        _refreshCompleter!.complete(true);
        return true;
      }

      await logout();
      _refreshCompleter!.complete(false);
      return false;
    } on DioException catch (_) {
      await logout();
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _isRefreshing = false;
      _refreshCompleter = null;
    }
  }

  // получение ID
  Future<ApiResult<String>> getUserId() async {
    try {
      final response = await _dio.get('/auth');

      if (response.statusCode == 200 && response.data != null) {
        final userId = response.data['user_id']?.toString();
        if (userId != null) {
          return ApiResult.success(userId);
        }
      }
      return ApiResult.error('Не удалось получить ID пользователя');
    } on DioException catch (e) {
      return ApiResult.error(_handleError(e));
    }
  }

  // проверка авторизации при запуске приложения
  Future<bool> checkAuth() async {
    final jwt = await _storage.read(key: _accessTokenKey);
    final refreshToken = await _storage.read(key: _refreshTokenKey);
    if (jwt == null || refreshToken == null) {
      return false;
    }
    _accessToken = jwt;
    final result = await getUserId();
    if (result.isSuccess) {
      return true;
    }
    return await this.refreshToken();
  }

  // логаут
  Future<void> logout() async {
    _accessToken = null;
    await _storage.deleteAll();
  }

  // сохранение токенов в хранилище
  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final jwt = data['jwt'];
    final refreshToken = data['refresh_token'] ?? data['token'];

    if (jwt == null || refreshToken == null) {
      throw Exception('неполные данные токенов');
    }

    _accessToken = jwt;
    await _storage.write(key: _accessTokenKey, value: jwt);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  // ошибки API
  String _handleError(DioException error) {
    if (error.response?.data != null) {
      final data = error.response!.data;
      if (data is Map<String, dynamic>) {
        final message =
            data['message'] ?? data['error'] ?? data['detail'] ?? data['msg'];
        if (message != null) {
          return message.toString();
        }
      } else if (data is String) {
        return data;
      }
    }
    if (error.response?.statusCode != null) {
      return 'Ошибка ${error.response!.statusCode}';
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Превышено время ожидания';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Ошибка подключения к серверу';
    }
    return 'Неизвестная ошибка';
  }
}

// результат API запроса
class ApiResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ApiResult.success(this.data) : error = null, isSuccess = true;

  ApiResult.error(this.error) : data = null, isSuccess = false;
}
