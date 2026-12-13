import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/string_resources.dart';
import '../../domain/entities/update_info.dart';
import '../../domain/usecases/check_for_update.dart';
import '../../domain/usecases/clear_pending_update.dart';
import '../../domain/usecases/download_update.dart';
import '../../domain/usecases/install_update.dart';

part 'update_event.dart';
part 'update_state.dart';

class UpdateBloc extends Bloc<UpdateEvent, UpdateState> {
  final CheckForUpdate _checkForUpdate;
  final DownloadUpdate _downloadUpdate;
  final InstallUpdate _installUpdate;
  final ClearPendingUpdate _clearPendingUpdate;
  final StringResources _strings;

  bool _hasChecked = false;

  UpdateBloc(
    this._checkForUpdate,
    this._downloadUpdate,
    this._installUpdate,
    this._clearPendingUpdate,
    this._strings,
  ) : super(const UpdateState()) {
    on<UpdateCheckRequested>(_onCheckRequested);
    on<UpdateDownloadRequested>(_onDownloadRequested);
    on<UpdateRetryRequested>(_onRetryRequested);
    on<UpdateCancelRequested>(_onCancelRequested);
    on<UpdateDeferred>(_onDeferred);
  }

  Future<void> _onCheckRequested(
    UpdateCheckRequested event,
    Emitter<UpdateState> emit,
  ) async {
    if (_hasChecked) return;
    if (state.status == UpdateStatus.checking ||
        state.status == UpdateStatus.downloading ||
        state.status == UpdateStatus.installing) {
      return;
    }
    _hasChecked = true;
    emit(const UpdateState(status: UpdateStatus.checking));
    await _check(emit);
  }

  Future<void> _check(Emitter<UpdateState> emit) async {
    try {
      final info = await _checkForUpdate();
      emit(
        info == null
            ? const UpdateState()
            : UpdateState(status: UpdateStatus.available, info: info),
      );
    } on AppException catch (error) {
      emit(UpdateState(
        status: UpdateStatus.failure,
        errorMessage: error.message,
        failureStage: UpdateFailureStage.check,
      ));
    } catch (_) {
      emit(UpdateState(
        status: UpdateStatus.failure,
        errorMessage: _strings.get('error_unexpected'),
        failureStage: UpdateFailureStage.check,
      ));
    }
  }

  Future<void> _onDownloadRequested(
    UpdateDownloadRequested event,
    Emitter<UpdateState> emit,
  ) async {
    final info = state.info;
    if (info == null ||
        state.status == UpdateStatus.downloading ||
        state.status == UpdateStatus.installing) {
      return;
    }
    await _download(emit, info);
  }

  Future<void> _download(
    Emitter<UpdateState> emit,
    UpdateInfo info,
  ) async {
    emit(UpdateState(status: UpdateStatus.downloading, info: info));

    String path;
    try {
      path = await _downloadUpdate(
        info,
        onProgress: (progress) {
          if (!isClosed) {
            emit(UpdateState(
              status: UpdateStatus.downloading,
              info: info,
              progress: progress.clamp(0, 1),
            ));
          }
        },
      );
    } on AppException catch (error) {
      emit(UpdateState(
        status: UpdateStatus.failure,
        info: info,
        errorMessage: error.message,
        failureStage: UpdateFailureStage.download,
      ));
      return;
    } catch (_) {
      emit(UpdateState(
        status: UpdateStatus.failure,
        info: info,
        errorMessage: _strings.get('error_unexpected'),
        failureStage: UpdateFailureStage.download,
      ));
      return;
    }

    await _install(emit, info, path);
  }

  Future<void> _install(
    Emitter<UpdateState> emit,
    UpdateInfo info,
    String path,
  ) async {
    emit(UpdateState(
      status: UpdateStatus.installing,
      info: info,
      progress: 1,
      downloadedPath: path,
    ));

    try {
      await _installUpdate(path);
      emit(const UpdateState());
    } on AppException catch (error) {
      emit(UpdateState(
        status: UpdateStatus.failure,
        info: info,
        errorMessage: _strings.format(
          'update_install_failed_message',
          {'error': error.message},
        ),
        failureStage: UpdateFailureStage.install,
        downloadedPath: path,
      ));
    } catch (_) {
      emit(UpdateState(
        status: UpdateStatus.failure,
        info: info,
        errorMessage: _strings.format(
          'update_install_failed_message',
          {'error': _strings.get('error_unknown')},
        ),
        failureStage: UpdateFailureStage.install,
        downloadedPath: path,
      ));
    }
  }

  Future<void> _onRetryRequested(
    UpdateRetryRequested event,
    Emitter<UpdateState> emit,
  ) async {
    final stage = state.failureStage;
    if (stage == UpdateFailureStage.check) {
      await _check(emit);
    } else if (stage == UpdateFailureStage.download) {
      final info = state.info;
      if (info != null) await _download(emit, info);
    } else if (stage == UpdateFailureStage.install) {
      final info = state.info;
      final path = state.downloadedPath;
      if (info != null && path != null) await _install(emit, info, path);
    }
  }

  Future<void> _onCancelRequested(
    UpdateCancelRequested event,
    Emitter<UpdateState> emit,
  ) async {
    await _clearPendingUpdate();
    emit(const UpdateState());
  }

  void _onDeferred(UpdateDeferred event, Emitter<UpdateState> emit) =>
      emit(const UpdateState());
}
