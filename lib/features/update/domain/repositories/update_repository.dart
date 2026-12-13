import '../entities/update_info.dart';

abstract class UpdateRepository {
  /// Returns the data of the latest GitHub release.
  Future<UpdateInfo> getLatestRelease();

  /// Downloads the APK into the app directory and returns its path.
  /// [onProgress] receives a value between 0 and 1.
  Future<String> downloadUpdate(
    UpdateInfo info, {
    required void Function(double progress) onProgress,
  });

  /// Opens the downloaded APK so Android can install it.
  Future<void> installUpdate(String path);

  /// Removes any update file left in the app directory.
  Future<void> clearPendingUpdate();
}
