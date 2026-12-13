import 'dart:io';

import 'package:link4launches/core/error/app_exception.dart';
import 'package:link4launches/core/localization/string_resources.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../update_constants.dart';

/// Manages the update file inside the app directory and opens it for install.
class UpdateLocalDataSource {
  final StringResources _strings;

  const UpdateLocalDataSource(this._strings);

  Future<String> pendingUpdatePath() async {
    final directory = await getApplicationSupportDirectory();
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return '${directory.path}/${UpdateConstants.apkFileName}';
  }

  /// Deletes any update file left by a previous run. Missing plugins or
  /// directories are ignored: cleanup must never block startup.
  Future<void> clearPendingUpdate() async {
    try {
      final file = File(await pendingUpdatePath());
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  Future<void> installApk(String path) async {
    try {
      final result = await OpenFilex.open(path);
      if (result.type != ResultType.done) {
        throw AppException(
          result.message.isNotEmpty
              ? result.message
              : _strings.get('update_unknown_error'),
        );
      }
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException(error.toString());
    }
  }
}
