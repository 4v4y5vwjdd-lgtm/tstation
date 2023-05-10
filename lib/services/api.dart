import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:requests/requests.dart';

import '../../config/definition.dart';
import '../../utils/network.dart' as netutils;
import '../models/user.dart';

class Api {
  User user = GetIt.instance<User>();
  String host = AppConnectivity.appHost;

  String pathPrefix;

  Api({String? host, this.pathPrefix = ''}) {
    if (host != null) this.host = host;
  }

  /// The default header for making requests to backend
  Map<String, String> get defaultHeaders => {
        'Accept': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Authorization': 'Bearer ${user.token}',
        'Content-type': 'application/json',
      };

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
    late Future<http.Response> res;

    switch (method.toLowerCase()) {
      case 'get':
        res = http.get(
          Uri.https(host, path, queries),
          headers: headers ?? defaultHeaders,
        );
        break;
      case 'post':
        res = Requests.post(
          Uri.https(host, path, queries).toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
        );
        break;
      case 'put':
        res = Requests.put(
          Uri.https(host, path, queries).toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
        );
        break;
      case 'delete':
        res = Requests.delete(
          Uri.https(host, path, queries).toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
        );
        break;
      default:
        UnsupportedError('unsupported request method: ${method.toLowerCase()}');
    }

    return _decodeResponse(await res);
  }

  ApiResponse _decodeResponse(http.Response res) {
    if (res.contentType != null &&
        res.contentType!.contains('application/json')) {
      return ApiResponse.fromJson(
        res.json() as Map<String, dynamic>,
        ApiResponseDetails.fromResponse(res),
      );
    }

    throw UnsupportedError(
        'Unsupported response content type \'${res.contentType}\' with the request: ${res.request}');
  }
}

class ApiResponse {
  late bool success;
  late String message;
  Map<String, dynamic>? data = {};
  late ApiResponseDetails responseDetails;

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
  late int status;
  int? contentLength;
  late Map<String, String> headers;

  ApiResponseDetails({
    required this.status,
    this.contentLength,
    required this.headers,
  });

  ApiResponseDetails.fromResponse(http.Response res) {
    status = res.statusCode;
    contentLength = res.contentLength;
    headers = res.headers;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'contentLength': contentLength,
      'headers': headers
    };
  }
}
