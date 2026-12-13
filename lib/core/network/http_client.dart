import 'package:http/http.dart' as http;

/// Thin wrapper around [http.Client] so data sources depend on an injectable
/// boundary instead of the global `http` functions.
class HttpClient {
  final http.Client _client;

  HttpClient([http.Client? client]) : _client = client ?? http.Client();

  Future<http.Response> get(Uri uri) => _client.get(uri);

  void close() => _client.close();
}
