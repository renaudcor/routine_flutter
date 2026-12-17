import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/app_strings.dart';
import 'app_version.dart';
import 'github_release.dart';

class UpdateCheck {
  const UpdateCheck({
    required this.current,
    required this.latest,
    required this.available,
  });

  final AppVersion current;
  final GithubRelease latest;
  final bool available;
}

class AppUpdater {
  AppUpdater({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  static bool get canInstall => false;

  Future<AppVersion> installedVersion() async {
    final info = await PackageInfo.fromPlatform();
    return AppVersion.tryParse('${info.version}+${info.buildNumber}') ??
        AppVersion.tryParse(info.version) ??
        const AppVersion(0, 0, 0);
  }

  Future<UpdateCheck> check() async {
    final current = await installedVersion();
    final res = await _http.get(
      Uri.parse(githubReleasesApi),
      headers: const {
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'Routine',
        'X-GitHub-Api-Version': '2022-11-28',
      },
    );
    if (res.statusCode == 404) {
      throw StateError(S.active.noGithubRelease);
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError(S.active.githubStatus(res.statusCode));
    }
    final latest = parseGithubRelease(jsonDecode(res.body));
    final available =
        latest.version != null && latest.version!.isNewerThan(current);
    return UpdateCheck(current: current, latest: latest, available: available);
  }

  Future<void> install(
    GithubRelease release, {
    void Function(double progress)? onProgress,
  }) async {
    throw StateError(S.active.installFromExe);
  }
}
