import 'launch.dart';

/// Result of a launches request: the launches plus non-fatal messages that the
/// presentation layer should surface to the user.
class LaunchFeed {
  final List<Launch> launches;
  final List<String> messages;

  const LaunchFeed({required this.launches, this.messages = const []});
}
