import '../entities/launch_feed.dart';
import '../repositories/launch_repository.dart';

class GetLaunches {
  final LaunchRepository _repository;

  const GetLaunches(this._repository);

  Future<LaunchFeed> call({required int limit}) =>
      _repository.getUpcomingLaunches(limit: limit);
}
