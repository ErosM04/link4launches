import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/core/error/app_exception.dart';
import 'package:link4launches/features/launches/domain/entities/agency.dart';
import 'package:link4launches/features/launches/domain/entities/launch.dart';
import 'package:link4launches/features/launches/domain/entities/launch_feed.dart';
import 'package:link4launches/features/launches/domain/entities/rocket.dart';
import 'package:link4launches/features/launches/domain/repositories/launch_repository.dart';
import 'package:link4launches/features/launches/domain/usecases/get_launches.dart';
import 'package:link4launches/features/launches/presentation/bloc/launches_bloc.dart';

import '../../../helpers/test_strings.dart';

const _launch = Launch(
  name: 'Test launch',
  status: 'GO',
  net: '2026-12-14T02:10:00Z',
  imageUrl: '',
  missionDescription: '',
  padMapUrl: '',
  rocket: Rocket(
    id: 'r1',
    url: 'https://example.com/r1',
    name: 'Rocket',
    fullName: 'Rocket full',
    imageUrl: '',
    description: '',
    height: 10,
    maxStages: 2,
    liftoffThrust: 100,
    liftoffMass: 200,
    leoCapacity: 300,
    gtoCapacity: 400,
    successfulLaunches: 5,
    failedLaunches: 1,
    manufacturer: Agency(
      logoUrl: '',
      name: 'Agency',
      type: 'Commercial',
      countryCode: 'US',
      administrator: '',
      description: '',
    ),
  ),
);

class _FakeRepository implements LaunchRepository {
  final LaunchFeed? feed;
  final AppException? error;

  const _FakeRepository({this.feed, this.error});

  @override
  Future<LaunchFeed> getUpcomingLaunches({required int limit}) async {
    if (error != null) throw error!;
    return feed!;
  }
}

void main() {
  blocTest<LaunchesBloc, LaunchesState>(
    'emits loading then loaded launches',
    build: () => LaunchesBloc(
      GetLaunches(
        const _FakeRepository(
          feed: LaunchFeed(launches: [_launch], messages: ['warning']),
        ),
      ),
      testStrings,
    ),
    act: (bloc) => bloc.add(const LaunchesLoadRequested(limit: 1)),
    expect: () => [
      const LaunchesState(status: LaunchesStatus.loading),
      const LaunchesState(
        status: LaunchesStatus.loaded,
        launches: [_launch],
        messages: ['warning'],
      ),
    ],
  );

  blocTest<LaunchesBloc, LaunchesState>(
    'emits loading then failure on repository error',
    build: () => LaunchesBloc(
      GetLaunches(
        const _FakeRepository(error: ApiException('offline')),
      ),
      testStrings,
    ),
    act: (bloc) => bloc.add(const LaunchesLoadRequested(limit: 1)),
    expect: () => [
      const LaunchesState(status: LaunchesStatus.loading),
      const LaunchesState(
        status: LaunchesStatus.failure,
        messages: ['offline'],
      ),
    ],
  );

  blocTest<LaunchesBloc, LaunchesState>(
    'toggles the TBD filter while keeping the loaded launches',
    build: () => LaunchesBloc(
      GetLaunches(
        const _FakeRepository(feed: LaunchFeed(launches: [_launch])),
      ),
      testStrings,
    ),
    seed: () => const LaunchesState(
      status: LaunchesStatus.loaded,
      launches: [_launch],
    ),
    act: (bloc) => bloc.add(const LaunchesTbdToggled()),
    expect: () => [
      const LaunchesState(
        status: LaunchesStatus.loaded,
        launches: [_launch],
        showTbd: false,
      ),
    ],
  );
}
