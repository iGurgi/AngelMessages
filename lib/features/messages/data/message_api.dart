import 'dart:convert';

import 'package:dio/dio.dart';

import '../domain/message.dart';

/// Reads messages from `GET {base}/messages`.
class MessageApi {
  MessageApi(this._dio);

  /// Creates a client for [baseUrl], which has to be an HTTPS address.
  factory MessageApi.forBaseUrl(String baseUrl) {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'Must be an HTTPS address');
    }
    const timeout = Duration(seconds: 10);
    return MessageApi(
      Dio(
        BaseOptions(
          baseUrl: baseUrl.replaceFirst(RegExp(r'/+$'), ''),
          connectTimeout: timeout,
          sendTimeout: timeout,
          receiveTimeout: timeout,
        ),
      ),
    );
  }

  final Dio _dio;

  Future<List<Message>> fetchMessages() async {
    final response = await _dio.get<String>(
      '/messages',
      options: Options(responseType: ResponseType.plain),
    );
    return parseMessages(jsonDecode(response.data ?? ''));
  }
}
