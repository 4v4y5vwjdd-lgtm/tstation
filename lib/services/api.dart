import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:requests/requests.dart';

import '../../config/definition.dart' as def;
import '../../utils/network.dart' as netutils;
import '../models/user.dart';

class Api {
  User user = GetIt.instance<User>();
  String host = def.appHost;

  String pathPrefix;

  Api({String? host, this.pathPrefix = ''}) {
    if (host != null) this.host = host;
  }

  /// The default header for making requests to backend
  Map<String, String> get defaultHeaders => {
        'Accept': 'application/json, application/x-www-form-urlencoded',
        'Access-Control-Allow-Origin': '*',
        'Authorization': 'Bearer ${user.token}',
        'Content-type': 'application/json',
      };

  Future<Map<String, dynamic>> get({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
  }) {
    return request(
        method: 'get', path: path, headers: headers, queries: queries);
  }

  Future<Map<String, dynamic>> post({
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

  Future<Map<String, dynamic>> put({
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

  Future<Map<String, dynamic>> delete({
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
  Future<Map<String, dynamic>> request({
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

  Map<String, dynamic> _decodeResponse(http.Response res) {
    Map<String, dynamic> details = {
      'responseDetails': {
        'status': res.statusCode,
        'contentLength': res.contentLength,
        'headers': res.headers,
      }
    };

    switch (res.contentType) {
      case 'application/json':
        return {
          ...res.json() as Map<String, dynamic>,
          ...details,
        };
      case 'application/x-www-form-urlencoded':
        res.url;
        return {
          ...Uri.splitQueryString(res.content()),
          ...details,
        };
    }
    throw UnsupportedError(
        'Unsupported response content type \'${res.contentType}\' with request: ${res.request}');
  }
}
