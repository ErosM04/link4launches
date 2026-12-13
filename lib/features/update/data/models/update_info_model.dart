import '../../domain/entities/update_info.dart';
import '../../update_constants.dart';

class UpdateInfoModel {
  final String version;
  final String changes;
  final bool isDraft;
  final bool isPrerelease;

  const UpdateInfoModel({
    required this.version,
    required this.changes,
    required this.isDraft,
    required this.isPrerelease,
  });

  factory UpdateInfoModel.fromJson(Map<String, dynamic> json) =>
      UpdateInfoModel(
        version:
            (json['tag_name'] ?? '').toString().replaceFirst(RegExp(r'^v'), ''),
        changes: (json['body'] ?? '').toString(),
        isDraft: json['draft'] == true,
        isPrerelease: json['prerelease'] == true,
      );

  UpdateInfo toEntity() => UpdateInfo(
        version: version,
        changes: changes,
        isDraft: isDraft,
        isPrerelease: isPrerelease,
        apkUrl: UpdateConstants.apkDownloadUrl,
        releasePageUrl: UpdateConstants.releasePageUrl,
      );
}
