import 'dart:convert';
import 'dart:typed_data';

import 'package:cvmatch_app/core/constants/end_point_url_constant.dart';
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Replaces the backend: answers with the JSON registered for each request
class FakeBackend implements HttpClientAdapter {
  final Map<String, Object> answers = {};
  final Map<String, ({int status, String message})> errors = {};
  final List<String> requests = [];

  /// The JSON sent by the app, for each request
  final Map<String, dynamic> bodies = {};

  static FakeBackend install() {
    final backend = FakeBackend();
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token'});
    DioClient.dio.httpClientAdapter = backend;
    return backend;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path.replaceFirst(EndPointUrlConstant.baseUrl, '');
    final request = '${options.method} $path';
    requests.add(request);
    bodies[request] = options.data;

    final answer = answers[request];
    final error = errors[request];

    return ResponseBody.fromString(
      jsonEncode(answer ?? {'message': error?.message ?? 'error'}),
      answer == null ? error?.status ?? 500 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
