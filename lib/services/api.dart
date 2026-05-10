import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:requests/requests.dart';

import '../../../utils/toast.dart';
import '../../config/definition.dart';
import '../exceptions/no_internet_exception.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/user.dart';

class Api {
  final Logger _logger = GetIt.instance.get<Logger>();
  final Logger _msgLogger = GetIt.instance.get<Logger>(instanceName: 'msgLogger');
  bool isTiming = false;
  int _activeRequests = 0;
  bool _hasShownToast = false;
  Timer? _slowTimer;

  static final Api _instance = Api._internal();
  factory Api() => _instance;
  Api._internal();

  void init({
    required String host,
    String pathPrefix = '',
  }) {
    this.host = host;
    this.pathPrefix = pathPrefix;
  }

  /// Default header for making requests to the backend
  Map<String, String> get defaultHeaders => {
        'Accept': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Authorization': 'Bearer ${user.token}',
        'X-App-Id': 'com.jiebujie.app',
        'Content-type': 'application/json',
        'Accept-Language': (AppLocalization.currentLocale?.locale).toString(),
      };

   String pathPrefix ='';

  User user = GetIt.instance.get<User>();
  String host = AppConnectivity.appHost;

  Future<DealResponse>? get({
    required String path,
    Map<String, String>? headers,
    Map<String, String?>? queries,
  }) {
    try {
      return request(
        method: 'get',
        path: path,
        headers: headers,
        queries: queries,
      );
    } catch (_) {
      return null;
    }
  }

  Future<DealResponse>? post({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) {
    try {
      return request(
        method: 'post',
        path: path,
        headers: headers,
        queries: queries,
        payload: payload,
      );
    } catch (_) {
      return null;
    }
  }

  Future<DealResponse>? put({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) {
    try {
      return request(
        method: 'put',
        path: path,
        headers: headers,
        queries: queries,
        payload: payload,
      );
    } catch (_) {
      return null;
    }
  }

  Future<DealResponse>? delete({
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) {
    try {
      return request(
        method: 'delete',
        path: path,
        headers: headers,
        queries: queries,
        payload: payload,
      );
    } catch (_) {
      return null;
    }
  }

  /// Make a **JSON [method] request** to `/[path]?[queries]`.
  /// The default `content-type` header is `application/json`.
  ///
  /// For more fine-grained control over the request, use [requests] or  [http] module instead.
  ///
  /// Supported [method]: `get`, `post`, `put`, `delete`
  Future<DealResponse> request({
    required String method,
    required String path,
    Map<String, String>? headers,
    Map<String, dynamic>? queries,
    Map<String, dynamic>? payload,
  }) async {
    List<ConnectivityResult> status = await Connectivity().checkConnectivity();
    if (status.contains(ConnectivityResult.none)) {
      throw InternetConnectionException();
    }
    var uri = Uri.https(host, pathPrefix + path, queries);
    late Future<http.Response> request;
    // Timer? timer;

    /*if (!isTiming) {
      isTiming = true;
      timer = Timer.periodic(const Duration(seconds: 10), (timer) {
        AppToast.alert(L10n.of(navigatorKey.currentContext!)!.slowNetwork);
      });
    }*/
    _activeRequests++;
    _startSlowNetworkMonitor();
    switch (method.toLowerCase()) {
      case 'get':
        request = Requests.get(
          uri.toString(),
          headers: headers ?? defaultHeaders,
          bodyEncoding: RequestBodyEncoding.JSON,
          timeoutSeconds: 300,
        );
        break;
      case 'post':
        request = Requests.post(
          uri.toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
          timeoutSeconds: 300,
        );
        break;
      case 'put':
        request = Requests.put(
          uri.toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
          timeoutSeconds: 300,
        );
        break;
      case 'delete':
        request = Requests.delete(
          uri.toString(),
          body: payload,
          bodyEncoding: RequestBodyEncoding.JSON,
          headers: headers ?? defaultHeaders,
          timeoutSeconds: 300,
        );
        break;
      default:
        throw UnsupportedError('Request method is not supported: ${method.toLowerCase()}.');
    }

    return request.then(
      (response) {
        if (response.contentType != null && response.contentType!.contains('application/json')) {
          // timer?.cancel();
          _endRequest();
          isTiming = false;
          // _logger.d('Response JSON:  ${response.json()}, ${uri.toString()}');
          var dealResponse = DealResponse.fromJson(
            response.json() as Map<String, dynamic>,
            ResponseInfo.fromResponse(response),
          );

          if (!dealResponse.success) {
            _logger.d('Unsuccess \'$method\' request to \'${uri.toString()}\'.\n'
                'Query: ${queries.toString()}\n'
                'Payload: ${payload.toString()}');
            if (dealResponse.data?['errors'] != null) {
              final validationErrors = dealResponse.validationErrors();
              final errorMessages = validationErrors.values
                  .map(
                    (errorList) => errorList.join(', '),
                  )
                  .join(
                    '\n>\t',
                  );
              final errorMessage = 'Validation Error:\n>\t$errorMessages';
              _msgLogger.d(errorMessage);
            }
            _logger.w('Failed request: ${dealResponse.message}');
          }
          return dealResponse;
        }

        throw UnsupportedError('Response content type \'${response.contentType}\' is not supported'
            'with the request: ${response.request}');
      },
    ).onError((error, stackTrace) {
      _endRequest();
      _logger.e('Failed to make the request.', error: error, stackTrace: stackTrace);
      throw error as Exception;
    });
  }

  void _startSlowNetworkMonitor() {
    if (_slowTimer != null || _hasShownToast) return;

    _hasShownToast = false;

    _slowTimer = Timer(const Duration(seconds: 10), () {
      if (_activeRequests > 0 && !_hasShownToast) {
        _hasShownToast = true;

        AppToast.alert(
          L10n.of(navigatorKey.currentContext!)!.slowNetwork,
        );
      }
    });
  }

  void _endRequest() {
    _activeRequests--;

    if (_activeRequests <= 0) {
      _activeRequests = 0;
      _slowTimer?.cancel();
      _slowTimer = null;
      _hasShownToast = false;
    }
  }
}

class DealResponse {
  DealResponse({
    required this.success,
    required this.message,
    this.data,
    required this.details,
  });

  DealResponse.fromJson(Map<String, dynamic> json, this.details) {
    // GetIt.instance.get<Logger>().d(json);
    success = json['success'];
    message = json['message'];
    data = json['data'];
  }

  late bool success;
  late String message;
  Map<String, dynamic>? data = {};
  late ResponseInfo details;

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': json.encode(data),
      'responseDetails': details.toJson(),
    };
  }

  Map<String, dynamic> validationErrors() {
    return data?['errors'] ?? {};
  }

  @override
  String toString() {
    return toJson().toString();
  }
}

class ResponseInfo {
  ResponseInfo({
    this.status,
    this.contentLength,
    this.headers,
  });

  static ResponseInfo fromResponse(http.Response res) {
    return ResponseInfo(
      status: res.statusCode,
      contentLength: res.contentLength,
      headers: res.headers,
    );
  }

  final int? status;
  final int? contentLength;
  final Map<String, String>? headers;

  Map<String, dynamic> toJson() {
    return {'status': status, 'contentLength': contentLength, 'headers': headers};
  }

  @override
  String toString() {
    return toJson().toString();
  }
}
