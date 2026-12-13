import '../entities/update_info.dart';
import '../repositories/update_repository.dart';

class DownloadUpdate {
  final UpdateRepository _repository;

  const DownloadUpdate(this._repository);

  Future<String> call(
    UpdateInfo info, {
    required void Function(double progress) onProgress,
  }) =>
      _repository.downloadUpdate(info, onProgress: onProgress);
}
