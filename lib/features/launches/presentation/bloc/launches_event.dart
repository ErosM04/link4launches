part of 'launches_bloc.dart';

sealed class LaunchesEvent {
  const LaunchesEvent();
}

class LaunchesLoadRequested extends LaunchesEvent {
  final int limit;

  const LaunchesLoadRequested({required this.limit});
}

class LaunchesRefreshRequested extends LaunchesEvent {
  final int limit;

  const LaunchesRefreshRequested({required this.limit});
}

class LaunchesTbdToggled extends LaunchesEvent {
  const LaunchesTbdToggled();
}
