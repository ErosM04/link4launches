import 'dart:convert';

import '../../../../core/storage/json_file_store.dart';
import '../models/launch_model.dart';

/// Persists the last successful launch list and the rocket data cache so that
/// the limited free API requests are not wasted.
class LaunchLocalDataSource {
  final JsonFileStore _launchesFile;
  final JsonFileStore _rocketsFile;

  const LaunchLocalDataSource(
    this._launchesFile,
    this._rocketsFile,
  );

  Future<List<LaunchModel>> readCachedLaunches() async {
    try {
      if (!await _launchesFile.exists()) return [];
      final decoded = json.decode(await _launchesFile.read());
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => LaunchModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeCachedLaunches(List<LaunchModel> launches) => _launchesFile
      .write(json.encode(launches.map((l) => l.toJson()).toList()));

  Future<Map<String, Map<String, dynamic>>> readRocketCache() async {
    try {
      if (!await _rocketsFile.exists()) return {};
      final decoded = json.decode(await _rocketsFile.read());
      if (decoded is! Map) return {};
      return decoded.map(
        (key, value) => MapEntry(
          key.toString(),
          value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{},
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> writeRocketCache(Map<String, Map<String, dynamic>> rockets) =>
      _rocketsFile.write(json.encode(rockets));
}
