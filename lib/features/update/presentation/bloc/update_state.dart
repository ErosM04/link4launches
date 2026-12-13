part of 'update_bloc.dart';

enum UpdateStatus {
  idle,
  checking,
  available,
  downloading,
  installing,
  failure,
}

enum UpdateFailureStage { check, download, install }

class UpdateState {
  final UpdateStatus status;
  final UpdateInfo? info;
  final double progress;
  final String? errorMessage;
  final UpdateFailureStage? failureStage;
  final String? downloadedPath;

  const UpdateState({
    this.status = UpdateStatus.idle,
    this.info,
    this.progress = 0,
    this.errorMessage,
    this.failureStage,
    this.downloadedPath,
  });

  @override
  bool operator ==(Object other) =>
      other is UpdateState &&
      other.status == status &&
      other.info == info &&
      other.progress == progress &&
      other.errorMessage == errorMessage &&
      other.failureStage == failureStage &&
      other.downloadedPath == downloadedPath;

  @override
  int get hashCode => Object.hash(
        status,
        info,
        progress,
        errorMessage,
        failureStage,
        downloadedPath,
      );
}
