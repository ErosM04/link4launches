/// Semantic version with ordering by major, minor and patch.
///
/// Versions may be written as `1`, `1.2`, `1.2.3` or `v1.2.3`; a trailing
/// prerelease/build suffix is ignored.
class AppVersion implements Comparable<AppVersion> {
  final int major;
  final int minor;
  final int patch;

  const AppVersion(this.major, this.minor, this.patch);

  factory AppVersion.parse(String value) {
    final match =
        RegExp(r'^[vV]?(\d+)(?:\.(\d+))?(?:\.(\d+))?').firstMatch(value.trim());
    if (match == null) {
      throw FormatException('Invalid version: $value');
    }
    return AppVersion(
      int.parse(match.group(1)!),
      int.parse(match.group(2) ?? '0'),
      int.parse(match.group(3) ?? '0'),
    );
  }

  static AppVersion? tryParse(String value) {
    try {
      return AppVersion.parse(value);
    } on FormatException {
      return null;
    }
  }

  bool operator ==(Object other) =>
      other is AppVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  bool operator <(AppVersion other) => compareTo(other) < 0;

  bool operator >(AppVersion other) => compareTo(other) > 0;

  bool operator <=(AppVersion other) => compareTo(other) <= 0;

  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
