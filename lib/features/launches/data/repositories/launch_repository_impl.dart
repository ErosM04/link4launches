import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/string_resources.dart';
import '../../domain/entities/launch_feed.dart';
import '../../domain/repositories/launch_repository.dart';
import '../datasources/launch_local_data_source.dart';
import '../datasources/launch_remote_data_source.dart';
import '../models/launch_model.dart';

class LaunchRepositoryImpl implements LaunchRepository {
  static const int _maxRequests = 15;

  final LaunchRemoteDataSource _remote;
  final LaunchLocalDataSource _local;
  final StringResources _strings;

  const LaunchRepositoryImpl(this._remote, this._local, this._strings);

  @override
  Future<LaunchFeed> getUpcomingLaunches({required int limit}) async {
    final messages = <String>[];
    List<Map<String, dynamic>> rawLaunches;

    try {
      rawLaunches = await _remote.getUpcomingLaunches(limit: limit);
    } on AppException catch (error) {
      final cached = await _local.readCachedLaunches();
      if (cached.isEmpty) rethrow;
      messages.add(error.message);
      return LaunchFeed(
        launches: cached.map((model) => model.toEntity()).toList(),
        messages: messages,
      );
    }

    final rocketCache = await _local.readRocketCache();
    final models = <LaunchModel>[];
    var remainingRequests =
        _maxRequests - 1; // the main request already used one

    for (final rawLaunch in rawLaunches) {
      final launch = LaunchModel.fromJson(rawLaunch);
      final rocketId = launch.rocket.id;
      var rocketData = rocketCache[rocketId];

      if (rocketData == null) {
        if (remainingRequests <= 0) break;
        try {
          rocketData = await _remote.getRocketConfiguration(launch.rocket.url);
          remainingRequests--;
          rocketData = _withCountryCode(
            rocketData,
            await _remote
                .getCountryCode(launch.rocket.manufacturer.countryCode),
          );
          rocketCache[rocketId] = rocketData;
        } on ApiException catch (error) {
          if (error.statusCode == 429) {
            remainingRequests = 0;
          } else {
            messages.add(_strings.format('error_for_launch', {
              'error': error.message,
              'name': launch.rocket.fullName,
            }));
          }
          break;
        }
      }

      models.add(LaunchModel.fromJson(
        _withRocketData(rawLaunch, rocketData),
      ));
    }

    if (models.isEmpty) {
      throw ApiException(_strings.get('error_unable_load_launches'));
    }

    try {
      await _local.writeRocketCache(rocketCache);
      await _local.writeCachedLaunches(models);
    } catch (_) {
      messages.add(_strings.get('error_cannot_save_data'));
    }

    return LaunchFeed(
      launches: models.map((model) => model.toEntity()).toList(),
      messages: messages,
    );
  }

  Map<String, dynamic> _withRocketData(
    Map<String, dynamic> launch,
    Map<String, dynamic> rocketData,
  ) {
    final rocket = Map<String, dynamic>.from(launch['rocket'] as Map? ?? {});
    final configuration =
        Map<String, dynamic>.from(rocket['configuration'] as Map? ?? {});
    configuration['data'] = rocketData;
    rocket['configuration'] = configuration;
    return {...launch, 'rocket': rocket};
  }

  Map<String, dynamic> _withCountryCode(
    Map<String, dynamic> rocketData,
    String countryCode,
  ) {
    if (countryCode.isEmpty) return rocketData;
    final manufacturer =
        Map<String, dynamic>.from(rocketData['manufacturer'] as Map? ?? {});
    if (manufacturer.isEmpty) return rocketData;
    manufacturer['country_code'] = countryCode;
    return {...rocketData, 'manufacturer': manufacturer};
  }
}
