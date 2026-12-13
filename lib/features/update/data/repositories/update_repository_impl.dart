import '../../domain/entities/update_info.dart';
import '../../domain/repositories/update_repository.dart';
import '../datasources/update_local_data_source.dart';
import '../datasources/update_remote_data_source.dart';

class UpdateRepositoryImpl implements UpdateRepository {
  final UpdateRemoteDataSource _remote;
  final UpdateLocalDataSource _local;

  const UpdateRepositoryImpl(this._remote, this._local);

  @override
  Future<UpdateInfo> getLatestRelease() async =>
      (await _remote.getLatestRelease()).toEntity();

  @override
  Future<String> downloadUpdate(
    UpdateInfo info, {
    required void Function(double progress) onProgress,
  }) async {
    final path = await _local.pendingUpdatePath();
    await _local.clearPendingUpdate();
    try {
      await _remote.downloadApk(
        info.apkUrl,
        path,
        onProgress: onProgress,
      );
      return path;
    } catch (_) {
      await _local.clearPendingUpdate();
      rethrow;
    }
  }

  @override
  Future<void> installUpdate(String path) => _local.installApk(path);

  @override
  Future<void> clearPendingUpdate() => _local.clearPendingUpdate();
}
