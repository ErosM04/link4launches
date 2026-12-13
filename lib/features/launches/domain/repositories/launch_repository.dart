import '../entities/launch_feed.dart';

abstract class LaunchRepository {
  /// Fetches the upcoming launches, reusing cached rocket data when possible.
  Future<LaunchFeed> getUpcomingLaunches({required int limit});
}
