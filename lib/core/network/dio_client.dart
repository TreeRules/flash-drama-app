import 'dart:convert';

import 'package:dio/dio.dart';

import '../../utils/cache_util.dart';
import '../../utils/toast_util.dart';
import '../constants/app_constants.dart';
import 'api_exception.dart';
import 'api_response.dart';
import 'loading_service.dart';

class DioClient {
  DioClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        responseType: ResponseType.json,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.extra['showLoading'] == true) {
            LoadingService.show();
          }
          final token = CacheUtil.token;
          if (token.isNotEmpty) {
            final prefix = CacheUtil.tokenPrefix;
            options.headers[CacheUtil.tokenName] = prefix.isEmpty
                ? token
                : '$prefix $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (response.requestOptions.extra['showLoading'] == true) {
            LoadingService.hide();
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (error.requestOptions.extra['showLoading'] == true) {
            LoadingService.hide();
          }
          handler.next(error);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._();

  late final Dio _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? decoder,
    bool showLoading = false,
    bool showError = true,
  }) {
    return _request<T>(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {'showLoading': showLoading}),
      ),
      decoder: decoder,
      showError: showError,
    );
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? decoder,
    bool showLoading = false,
    bool showError = true,
  }) {
    return _request<T>(
      () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          contentType: data is FormData ? 'multipart/form-data' : null,
          extra: {'showLoading': showLoading},
        ),
      ),
      decoder: decoder,
      showError: showError,
    );
  }

  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? decoder,
    bool showLoading = false,
    bool showError = true,
  }) {
    return _request<T>(
      () => _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          contentType: data is FormData ? 'multipart/form-data' : null,
          extra: {'showLoading': showLoading},
        ),
      ),
      decoder: decoder,
      showError: showError,
    );
  }

  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic data)? decoder,
    bool showLoading = false,
    bool showError = true,
  }) {
    return _request<T>(
      () => _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(extra: {'showLoading': showLoading}),
      ),
      decoder: decoder,
      showError: showError,
    );
  }

  Future<T> _request<T>(
    Future<Response<dynamic>> Function() request, {
    T Function(dynamic data)? decoder,
    required bool showError,
  }) async {
    try {
      final response = await request();
      final responseData = _normalize(response.data);
      final apiResponse = ApiResponse<dynamic>.fromJson(responseData);
      if (!AppConstants.successCodes.contains(apiResponse.code)) {
        if (apiResponse.code == AppConstants.unauthorizedCode) {
          await CacheUtil.clearToken();
          await CacheUtil.clearUser();
        }
        throw ApiException(
          apiResponse.msg,
          code: apiResponse.code,
          raw: responseData,
        );
      }
      final decodedData = apiResponse.data ?? responseData;
      if (decoder != null) {
        return decoder(decodedData);
      }
      return decodedData as T;
    } on DioException catch (error) {
      final exception = _mapDioException(error);
      if (showError) {
        ToastUtil.show(exception.message);
      }
      throw exception;
    } on ApiException catch (error) {
      if (showError) {
        ToastUtil.show(error.message);
      }
      rethrow;
    } catch (error) {
      const exception = ApiException('数据解析失败，请检查后端返回字段');
      if (showError) {
        ToastUtil.show(exception.message);
      }
      throw exception;
    }
  }

  dynamic _normalize(dynamic data) {
    if (data is String && data.isNotEmpty) {
      return jsonDecode(data);
    }
    return data;
  }

  ApiException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 401) {
      CacheUtil.clearToken();
      CacheUtil.clearUser();
      return const ApiException('登录已过期，请重新登录', code: 401);
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('请求超时，请稍后重试');
      case DioExceptionType.badResponse:
        return ApiException('服务器响应异常 ${statusCode ?? ''}', code: statusCode);
      case DioExceptionType.cancel:
        return const ApiException('请求已取消');
      case DioExceptionType.connectionError:
        return const ApiException('网络连接失败，请检查后端地址');
      case DioExceptionType.badCertificate:
        return const ApiException('证书校验失败');
      case DioExceptionType.unknown:
        return ApiException(error.message ?? '网络请求失败');
    }
  }
}
