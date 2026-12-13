import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/string_resources.dart';
import '../../../../core/network/http_client.dart';

/// Talks to Launch Library 2 and the country code service.
class LaunchRemoteDataSource {
  static const String launchLink =
      'https://ll.thespacedevs.com/2.2.0/launch/upcoming/?format=json';
  static const String countryLink = 'https://restcountries.com/v3.1/alpha/';

  final HttpClient _client;
  final StringResources _strings;

  const LaunchRemoteDataSource(this._client, this._strings);

  Future<List<Map<String, dynamic>>> getUpcomingLaunches({
    required int limit,
  }) async {
    final response = await _get(Uri.parse('$launchLink&limit=$limit'));

    final decoded = _decode(
      response.bodyBytes,
      replaceUnknownPayload: true,
    );
    final results = decoded['results'];

    if (results is! List || results.isEmpty) {
      throw ApiException(_strings.get('error_unable_load_launches'));
    }

    return results
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  /// Fetches the detailed configuration data for a rocket.
  Future<Map<String, dynamic>> getRocketConfiguration(String url) async {
    final response = await _get(Uri.parse(url));
    return _decode(response.bodyBytes);
  }

  /// Converts the cca3 country code returned by LL2 to the cca2 code used by
  /// the flag CDN. Returns an empty string when the lookup fails.
  Future<String> getCountryCode(String countryCode) async {
    if (countryCode.isEmpty) return '';
    try {
      final response = await _get(Uri.parse('$countryLink$countryCode'));
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      if (decoded is List && decoded.isNotEmpty) {
        return decoded.first['cca2']?.toString() ?? '';
      }
    } catch (_) {
      // A missing flag must never block the launch list.
    }
    return '';
  }

  Future<http.Response> _get(Uri uri) async {
    http.Response response;
    try {
      response = await _client.get(uri);
    } catch (_) {
      throw ApiException(_strings.get('error_looking_for_launches'));
    }

    if (response.statusCode != 200) {
      throw ApiException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }
    return response;
  }

  String _errorMessage(http.Response response) {
    if (response.statusCode == 429) {
      return _strings.get('error_free_requests_exhausted');
    }
    final body = response.body
        .replaceAll('{', '')
        .replaceAll('}', '')
        .replaceAll('"detail":', '')
        .replaceAll('"', '')
        .trim();
    final reason = response.reasonPhrase ?? '';
    final detail = body.isNotEmpty
        ? body
        : (reason.isNotEmpty
            ? _strings.format('error_due_to', {'reason': reason})
            : '');
    return _strings.format('error_with_code', {
      'code': response.statusCode,
      'detail': detail,
    }).trim();
  }

  Map<String, dynamic> _decode(
    Uint8List bytes, {
    bool replaceUnknownPayload = false,
  }) {
    var text = utf8.decode(bytes);
    if (replaceUnknownPayload) {
      text = text.replaceAll(' | Unknown Payload', '');
    }
    final decoded = json.decode(text);
    if (decoded is! Map) {
      throw ApiException(_strings.get('error_unexpected_api_response'));
    }
    return Map<String, dynamic>.from(decoded);
  }
}
