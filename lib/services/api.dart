import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:requests/requests.dart';

import '../../config/definition.dart';
import '../models/user.dart';

Logger _logger = GetIt.instance.get<Logger>();

class Api {
  Api({String? host, this.pathPrefix = ''}) {
    if (host != null) this.host = host;
  }

  /// Default header for making requests to the backend
  Map<String, String> get defaultHeaders => {
        'Accept': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Authorization': 'Bearer ${user.token}',
        'Content-type': 'application/json',
      };

  final String pathPrefix;

  User user = GetIt.instance<User>();
  String host = AppConnectivity.appHost;

  Future<ApiResponse> get({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
  }) {
    return request(
        method: 'get', path: path, headers: headers, queries: queries);
  }

  Future<ApiResponse> post({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) {
    return request(
        method: 'post',
        path: path,
        headers: headers,
        queries: queries,
        payload: payload);
  }

  Future<ApiResponse> put({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) {
    return request(
        method: 'put',
        path: path,
        headers: headers,
        queries: queries,
        payload: payload);
  }

  Future<ApiResponse> delete({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) {
    return request(
        method: 'delete',
        path: path,
        headers: headers,
        queries: queries,
        payload: payload);
  }

  /// Make a **JSON [method] request** to `/[path]?[queries]`.
  /// The default `content-type` header is `application/json`.
  ///
  /// For more fine-grained control over the request, use [requests] or  [http] module instead.
  ///
  /// Supported [method]: `get`, `post`, `put`, `delete`
  Future<ApiResponse> request({
    required String method,
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) async {
    path = pathPrefix + path;
    late Future<http.Response> request;

    switch (method.toLowerCase()) {
      case 'get':
        request = http.get(
          Uri.https(host, path, queries),
          headers: headers ?? defaultHeaders,
        );
        break;
      case 'post':
        request = Requests.post(
          Uri.https(host, path, queries).toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
        );
        break;
      case 'put':
        request = Requests.put(
          Uri.https(host, path, queries).toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
        );
        break;
      case 'delete':
        request = Requests.delete(
          Uri.https(host, path, queries).toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
        );
        break;
      default:
        UnsupportedError(
            'Unsupported request method: ${method.toLowerCase()}.');
    }

    return request.then(
      (response) {
        if (response.contentType != null &&
            response.contentType!.contains('application/json')) {
          return ApiResponse.fromJson(
            response.json() as Map<String, dynamic>,
            ApiResponseDetails.fromResponse(response),
          );
        }

        throw UnsupportedError(
            'Unsupported response content type \'${response.contentType}\' with the request: ${response.request}');
      },
    ).onError((error, stackTrace) {
      _logger.e('Failed to make a request.', error, stackTrace);
      throw error as Exception;
    });
  }
}

class ApiResponse {
  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    required this.responseDetails,
  });

  ApiResponse.fromJson(Map<String, dynamic> json, ApiResponseDetails details) {
    success = json['success'];
    message = json['message'];
    data = json['data'];
    responseDetails = details;
  }

  late bool success;
  late String message;
  Map<String, dynamic>? data = {};
  late ApiResponseDetails responseDetails;

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': json.encode(data),
      'responseDetails': responseDetails.toJson()
    };
  }
}

class ApiResponseDetails {
  ApiResponseDetails({
    this.status,
    this.contentLength,
    this.headers,
  });

  ApiResponseDetails.fromResponse(http.Response res) {
    status = res.statusCode;
    contentLength = res.contentLength;
    headers = res.headers;
  }

  late int? status;
  late int? contentLength;
  late Map<String, String>? headers;

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'contentLength': contentLength,
      'headers': headers
    };
  }
}
