part of 'launches_bloc.dart';

enum LaunchesStatus { initial, loading, loaded, failure }

class LaunchesState {
  final LaunchesStatus status;
  final List<Launch> launches;
  final List<String> messages;
  final bool showTbd;

  const LaunchesState({
    this.status = LaunchesStatus.initial,
    this.launches = const [],
    this.messages = const [],
    this.showTbd = true,
  });

  bool get isEmpty => launches.isEmpty;

  List<Launch> get visibleLaunches => showTbd
      ? launches
      : launches
          .where((launch) => launch.status.toUpperCase() != 'TBD')
          .toList();

  LaunchesState copyWith({
    LaunchesStatus? status,
    List<Launch>? launches,
    List<String>? messages,
    bool? showTbd,
  }) =>
      LaunchesState(
        status: status ?? this.status,
        launches: launches ?? this.launches,
        messages: messages ?? const [],
        showTbd: showTbd ?? this.showTbd,
      );

  @override
  bool operator ==(Object other) =>
      other is LaunchesState &&
      other.status == status &&
      other.showTbd == showTbd &&
      listEquals(other.launches, launches) &&
      listEquals(other.messages, messages);

  @override
  int get hashCode => Object.hash(
        status,
        showTbd,
        Object.hashAll(launches),
        Object.hashAll(messages),
      );
}
