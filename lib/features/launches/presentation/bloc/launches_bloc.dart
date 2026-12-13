import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/string_resources.dart';
import '../../domain/entities/launch.dart';
import '../../domain/usecases/get_launches.dart';

part 'launches_event.dart';
part 'launches_state.dart';

class LaunchesBloc extends Bloc<LaunchesEvent, LaunchesState> {
  final GetLaunches _getLaunches;
  final StringResources _strings;

  LaunchesBloc(this._getLaunches, this._strings)
      : super(const LaunchesState()) {
    on<LaunchesLoadRequested>(_onLoadRequested);
    on<LaunchesRefreshRequested>(_onRefreshRequested);
    on<LaunchesTbdToggled>(_onTbdToggled);
  }

  Future<void> _onLoadRequested(
    LaunchesLoadRequested event,
    Emitter<LaunchesState> emit,
  ) async {
    if (state.status == LaunchesStatus.loading) return;
    emit(state.copyWith(status: LaunchesStatus.loading, messages: const []));
    await _fetch(event.limit, emit);
  }

  Future<void> _onRefreshRequested(
    LaunchesRefreshRequested event,
    Emitter<LaunchesState> emit,
  ) async {
    if (state.status == LaunchesStatus.loading) return;
    emit(state.copyWith(status: LaunchesStatus.loading, messages: const []));
    await _fetch(event.limit, emit);
  }

  void _onTbdToggled(
    LaunchesTbdToggled event,
    Emitter<LaunchesState> emit,
  ) =>
      emit(state.copyWith(showTbd: !state.showTbd));

  Future<void> _fetch(int limit, Emitter<LaunchesState> emit) async {
    try {
      final feed = await _getLaunches(limit: limit);
      emit(state.copyWith(
        status: LaunchesStatus.loaded,
        launches: feed.launches,
        messages: feed.messages,
      ));
    } on AppException catch (error) {
      emit(state.copyWith(
        status: LaunchesStatus.failure,
        messages: [error.message],
      ));
    } catch (_) {
      emit(state.copyWith(
        status: LaunchesStatus.failure,
        messages: [_strings.get('error_unexpected')],
      ));
    }
  }
}
