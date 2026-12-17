class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch, [this.build = 0]);

  final int major;
  final int minor;
  final int patch;
  final int build;

  static AppVersion? tryParse(String raw) {
    final dotted = RegExp(r'(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?').firstMatch(raw);
    if (dotted != null) {
      return AppVersion(
        int.parse(dotted.group(1)!),
        int.parse(dotted.group(2)!),
        int.parse(dotted.group(3)!),
        int.tryParse(dotted.group(4) ?? '') ?? 0,
      );
    }
    final underscored = RegExp(r'(\d+)_(\d+)_(\d+)').firstMatch(raw);
    if (underscored != null) {
      return AppVersion(
        int.parse(underscored.group(1)!),
        int.parse(underscored.group(2)!),
        int.parse(underscored.group(3)!),
      );
    }
    return null;
  }

  /// Compare les numéros publics X.Y.Z, sans le +build du pubspec.
  bool isNewerThan(AppVersion other) {
    if (major != other.major) return major > other.major;
    if (minor != other.minor) return minor > other.minor;
    return patch > other.patch;
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);
    return build.compareTo(other.build);
  }

  @override
  String toString() =>
      build > 0 ? '$major.$minor.$patch+$build' : '$major.$minor.$patch';
}
