import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/core/error/app_exception.dart';
import 'package:link4launches/core/network/http_client.dart';
import 'package:link4launches/core/storage/json_file_store.dart';
import 'package:link4launches/features/launches/data/datasources/launch_local_data_source.dart';
import 'package:link4launches/features/launches/data/datasources/launch_remote_data_source.dart';
import 'package:link4launches/features/launches/data/models/launch_model.dart';
import 'package:link4launches/features/launches/data/repositories/launch_repository_impl.dart';

import '../../../helpers/test_strings.dart';

class _FakeRemote extends LaunchRemoteDataSource {
  _FakeRemote(this.launches) : super(HttpClient(), testStrings);

  final List<Map<String, dynamic>> launches;
  final List<String> configurationCalls = [];

  @override
  Future<List<Map<String, dynamic>>> getUpcomingLaunches({
    required int limit,
  }) async =>
      launches;

  @override
  Future<Map<String, dynamic>> getRocketConfiguration(String url) async {
    configurationCalls.add(url);
    final id = url.split('/').last;
    return {
      'id': id,
      'name': 'Rocket $id',
      'full_name': 'Rocket $id full',
      'image_url': '',
      'description': 'desc',
      'length': 10,
      'max_stage': 2,
      'to_thrust': 100,
      'launch_mass': 200,
      'leo_capacity': 300,
      'gto_capacity': 400,
      'successful_launches': 5,
      'failed_launches': 1,
      'manufacturer': {
        'logo_url': '',
        'name': 'Agency',
        'type': 'Commercial',
        'country_code': 'USA',
        'administrator': '',
        'description': '',
      },
    };
  }

  @override
  Future<String> getCountryCode(String countryCode) async => 'US';
}

class _FakeLocal extends LaunchLocalDataSource {
  _FakeLocal()
      : super(
          const JsonFileStore('test-launches.json'),
          const JsonFileStore('test-rockets.json'),
        );

  List<LaunchModel> launches = [];
  Map<String, Map<String, dynamic>> rockets = {};

  @override
  Future<List<LaunchModel>> readCachedLaunches() async => launches;

  @override
  Future<void> writeCachedLaunches(List<LaunchModel> value) async {
    launches = value;
  }

  @override
  Future<Map<String, Map<String, dynamic>>> readRocketCache() async => rockets;

  @override
  Future<void> writeRocketCache(
    Map<String, Map<String, dynamic>> value,
  ) async {
    rockets = value;
  }
}

Map<String, dynamic> _launchJson(String name, String rocketId) => {
      'name': name,
      'status': {'abbrev': 'GO'},
      'net': '2026-12-14T02:10:00Z',
      'image': '',
      'mission': {'description': 'mission'},
      'pad': {'map_url': ''},
      'rocket': {
        'configuration': {
          'id': rocketId,
          'url': 'https://example.com/config/$rocketId',
          'name': 'Rocket $rocketId',
          'full_name': 'Rocket $rocketId full',
        },
      },
    };

void main() {
  test('reuses rocket data when multiple launches use the same rocket',
      () async {
    final remote = _FakeRemote([
      _launchJson('A', 'r1'),
      _launchJson('B', 'r1'),
    ]);
    final local = _FakeLocal();
    final repository = LaunchRepositoryImpl(remote, local, testStrings);

    final feed = await repository.getUpcomingLaunches(limit: 2);

    expect(feed.launches, hasLength(2));
    expect(remote.configurationCalls, ['https://example.com/config/r1']);
    expect(feed.launches.first.rocket.height, 10);
    expect(feed.launches.first.rocket.manufacturer.countryCode, 'US');
    expect(local.rockets.keys, ['r1']);
  });

  test('stops after the 14 rocket requests allowed by the free tier', () async {
    final remote = _FakeRemote([
      for (var i = 0; i < 20; i++) _launchJson('L$i', 'r$i'),
    ]);
    final repository = LaunchRepositoryImpl(remote, _FakeLocal(), testStrings);

    final feed = await repository.getUpcomingLaunches(limit: 20);

    expect(feed.launches, hasLength(14));
    expect(remote.configurationCalls, hasLength(14));
  });

  test('does not request cached rockets again on the next refresh', () async {
    final remote = _FakeRemote([
      for (var i = 0; i < 20; i++) _launchJson('L$i', 'r$i'),
    ]);
    final local = _FakeLocal();
    final repository = LaunchRepositoryImpl(remote, local, testStrings);
    await repository.getUpcomingLaunches(limit: 20);
    remote.configurationCalls.clear();

    await repository.getUpcomingLaunches(limit: 20);

    expect(
      remote.configurationCalls,
      [
        'https://example.com/config/r14',
        'https://example.com/config/r15',
        'https://example.com/config/r16',
        'https://example.com/config/r17',
        'https://example.com/config/r18',
        'https://example.com/config/r19',
      ],
    );
  });

  test('falls back to cached launches when the main request fails', () async {
    final remote = _FakeRemote([_launchJson('A', 'r1')]);
    final local = _FakeLocal();
    final repository = LaunchRepositoryImpl(remote, local, testStrings);
    await repository.getUpcomingLaunches(limit: 1);

    final failingRemote = _FailingRemote();
    final fallbackRepository =
        LaunchRepositoryImpl(failingRemote, local, testStrings);
    final feed = await fallbackRepository.getUpcomingLaunches(limit: 1);

    expect(feed.launches, hasLength(1));
    expect(feed.messages, ['offline']);
  });
}

class _FailingRemote extends LaunchRemoteDataSource {
  _FailingRemote() : super(HttpClient(), testStrings);

  @override
  Future<List<Map<String, dynamic>>> getUpcomingLaunches({
    required int limit,
  }) async =>
      throw const ApiException('offline');
}
