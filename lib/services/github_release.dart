import 'app_version.dart';

const githubOwner = 'renaudcor';
const githubRepo = 'routine_flutter';
const githubReleasesApi =
    'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';
const githubReleasesPage =
    'https://github.com/$githubOwner/$githubRepo/releases/latest';

class GithubRelease {
  const GithubRelease({
    required this.tag,
    required this.name,
    required this.htmlUrl,
    this.version,
    this.assetName,
    this.assetUrl,
    this.notes = '',
  });

  final String tag;
  final String name;
  final String htmlUrl;
  final AppVersion? version;
  final String? assetName;
  final String? assetUrl;
  final String notes;

  String get label => version?.toString() ?? (name.trim().isEmpty ? tag : name);
}

GithubRelease parseGithubRelease(Object? json) {
  if (json is! Map) {
    throw const FormatException('Réponse GitHub inattendue.');
  }
  final map = Map<String, dynamic>.from(json);
  final tag = (map['tag_name'] as String? ?? '').trim();
  final name = (map['name'] as String? ?? '').trim();
  final htmlUrl = (map['html_url'] as String? ?? githubReleasesPage).trim();
  final notes = (map['body'] as String? ?? '').trim();
  final assets = map['assets'];
  String? assetName;
  String? assetUrl;
  if (assets is List) {
    final zip = _pickZip(assets);
    if (zip != null) {
      assetName = (zip['name'] as String? ?? '').trim();
      assetUrl = (zip['browser_download_url'] as String? ?? '').trim();
      if (assetUrl.isEmpty) assetUrl = null;
      if (assetName.isEmpty) assetName = null;
    }
  }
  final version =
      AppVersion.tryParse(tag) ??
      AppVersion.tryParse(name) ??
      (assetName == null ? null : AppVersion.tryParse(assetName));
  return GithubRelease(
    tag: tag,
    name: name,
    htmlUrl: htmlUrl.isEmpty ? githubReleasesPage : htmlUrl,
    version: version,
    assetName: assetName,
    assetUrl: assetUrl,
    notes: notes,
  );
}

Map<String, dynamic>? _pickZip(List<dynamic> assets) {
  final zips = <Map<String, dynamic>>[];
  for (final item in assets) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = (map['name'] as String? ?? '').toLowerCase();
    if (!name.endsWith('.zip')) continue;
    zips.add(map);
  }
  if (zips.isEmpty) return null;
  for (final zip in zips) {
    final name = (zip['name'] as String? ?? '').toLowerCase();
    if (name.contains('routine') || name.contains('windows')) return zip;
  }
  return zips.first;
}
