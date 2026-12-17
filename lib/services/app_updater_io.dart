import 'dart:convert';
import 'dart:io';

import '../l10n/app_strings.dart';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

import 'app_version.dart';
import 'github_release.dart';
import 'updater_script.dart';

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

  static bool get canInstall => !kIsWeb && Platform.isWindows;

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
        latest.version != null &&
        latest.version!.isNewerThan(current) &&
        (latest.assetUrl ?? '').isNotEmpty;
    return UpdateCheck(current: current, latest: latest, available: available);
  }

  Future<void> install(
    GithubRelease release, {
    void Function(double progress)? onProgress,
  }) async {
    if (!canInstall) {
      throw StateError(S.active.updateWindowsOnly);
    }
    final url = release.assetUrl;
    if (url == null || url.isEmpty) {
      throw StateError(S.active.noWindowsZip);
    }

    final temp = await Directory.systemTemp.createTemp('routine-update-');
    try {
      final zip = File(p.join(temp.path, release.assetName ?? 'update.zip'));
      await _download(url, zip, onProgress: onProgress);
      final extracted = Directory(p.join(temp.path, 'payload'));
      await extracted.create();
      _unzip(zip, extracted);
      final payload = _payloadRoot(extracted);
      await _launchSwap(payload);
    } catch (_) {
      try {
        await temp.delete(recursive: true);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _download(
    String url,
    File dest, {
    void Function(double progress)? onProgress,
  }) async {
    final request = http.Request('GET', Uri.parse(url));
    request.headers['User-Agent'] = 'Routine';
    final response = await _http.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(S.active.downloadFailed(response.statusCode));
    }
    final total = response.contentLength ?? 0;
    var received = 0;
    final sink = dest.openWrite();
    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) onProgress?.call((received / total).clamp(0, 1));
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    onProgress?.call(1);
  }

  void _unzip(File zip, Directory dest) {
    final archive = ZipDecoder().decodeBytes(zip.readAsBytesSync());
    final root = p.normalize(dest.path);
    for (final entry in archive) {
      final outPath = p.normalize(p.join(root, entry.name));
      if (outPath != root && !p.isWithin(root, outPath)) continue;
      if (entry.isDirectory) {
        Directory(outPath).createSync(recursive: true);
        continue;
      }
      final file = File(outPath);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(entry.content as List<int>);
    }
  }

  Directory _payloadRoot(Directory extracted) {
    final exeName = p.basename(Platform.resolvedExecutable);
    final direct = File(p.join(extracted.path, exeName));
    if (direct.existsSync()) return extracted;
    for (final entity in extracted.listSync()) {
      if (entity is Directory &&
          File(p.join(entity.path, exeName)).existsSync()) {
        return entity;
      }
    }
    throw StateError(S.active.zipMissingExe(exeName));
  }

  Future<void> _launchSwap(Directory payload) async {
    final dest = File(Platform.resolvedExecutable).parent.path;
    final exe = Platform.resolvedExecutable;
    final temp = Directory.systemTemp.path;
    final script = File(p.join(temp, 'routine-apply-update.cmd'));
    final launcher = File(p.join(temp, 'routine-apply-update.vbs'));
    script.writeAsStringSync(
      windowsUpdateBatch(
        pid: pid,
        sourceDir: payload.path,
        destDir: dest,
        exePath: exe,
      ),
      flush: true,
    );
    launcher.writeAsStringSync(
      windowsHiddenCmdLauncher(script.path),
      flush: true,
    );
    await Process.start('wscript.exe', [
      '//B',
      '//nologo',
      launcher.path,
    ], mode: ProcessStartMode.detached);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    exit(0);
  }
}
