import '../entities/update_info.dart';
import '../repositories/update_repository.dart';
import '../../update_constants.dart';

class CheckForUpdate {
  final UpdateRepository _repository;

  const CheckForUpdate(this._repository);

  /// Returns the available update, or `null` when the app is up to date or the
  /// latest release is a draft.
  Future<UpdateInfo?> call() async {
    final release = await _repository.getLatestRelease();
    if (release.isDraft || release.version == UpdateConstants.currentVersion) {
      return null;
    }
    return release;
  }
}
