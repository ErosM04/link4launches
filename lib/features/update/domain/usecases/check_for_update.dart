import '../entities/app_version.dart';
import '../entities/update_info.dart';
import '../repositories/update_repository.dart';
import '../../update_constants.dart';

class CheckForUpdate {
  final UpdateRepository _repository;

  const CheckForUpdate(this._repository);

  /// Returns the available update only when the local version is lower than the
  /// remote one. Drafts, equal versions and older remote versions are ignored.
  Future<UpdateInfo?> call() async {
    final release = await _repository.getLatestRelease();
    if (release.isDraft) return null;

    final local = AppVersion.tryParse(UpdateConstants.currentVersion);
    final remote = AppVersion.tryParse(release.version);
    if (local == null || remote == null || !(local < remote)) return null;
    return release;
  }
}
