/// A GitHub release that may contain a newer app version.
class UpdateInfo {
  final String version;
  final String changes;
  final bool isDraft;
  final bool isPrerelease;
  final String apkUrl;
  final String releasePageUrl;

  const UpdateInfo({
    required this.version,
    required this.changes,
    required this.isDraft,
    required this.isPrerelease,
    required this.apkUrl,
    required this.releasePageUrl,
  });

  @override
  bool operator ==(Object other) =>
      other is UpdateInfo &&
      other.version == version &&
      other.changes == changes &&
      other.isDraft == isDraft &&
      other.isPrerelease == isPrerelease &&
      other.apkUrl == apkUrl &&
      other.releasePageUrl == releasePageUrl;

  @override
  int get hashCode => Object.hash(
        version,
        changes,
        isDraft,
        isPrerelease,
        apkUrl,
        releasePageUrl,
      );
}
