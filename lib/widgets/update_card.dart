import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_updater.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class UpdateCard extends StatefulWidget {
  const UpdateCard({super.key});

  @override
  State<UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<UpdateCard> {
  final _updater = AppUpdater();
  String _current = '…';
  String? _status;
  var _busy = false;
  double? _progress;
  UpdateCheck? _check;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    try {
      final version = await _updater.installedVersion();
      if (!mounted) return;
      setState(() => _current = version.toString());
    } catch (_) {
      if (!mounted) return;
      setState(() => _current = '?');
    }
  }

  Future<void> _checkForUpdate() async {
    setState(() {
      _busy = true;
      _status = null;
      _progress = null;
    });
    try {
      final result = await _updater.check();
      if (!mounted) return;
      setState(() {
        _check = result;
        _current = result.current.toString();
        _busy = false;
        if (result.available) {
          _status = S.of(context).versionAvailable(result.latest.label);
        } else {
          _status = S.of(context).upToDate('${result.current}');
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = '$e';
      });
    }
  }

  Future<void> _install() async {
    final check = _check;
    if (check == null || !check.available) return;
    if (AppUpdater.canInstall) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) {
          final t = S.of(context);
          return AlertDialog(
            backgroundColor: AppColors.card,
            title: Text(
              t.installTitle(check.latest.label),
              style: AppText.outfit(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              t.installBody,
              style: AppText.outfit(color: AppColors.muted, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(t.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.accentInk,
                ),
                child: Text(t.update),
              ),
            ],
          );
        },
      );
      if (ok != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _progress = AppUpdater.canInstall ? 0 : null;
      _status = AppUpdater.canInstall
          ? 'Téléchargement…'
          : 'Ouverture de GitHub…';
    });
    try {
      await _updater.install(
        check.latest,
        onProgress: (value) {
          if (!mounted) return;
          setState(() => _progress = value);
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _progress = null;
        _status = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = S.of(context);
    final check = _check;
    return Container(
      width: 560,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.updateTitle,
            style: AppText.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.installedVersion(_current),
            style: AppText.outfit(fontSize: 13, color: AppColors.muted),
          ),
          if (_status != null) ...[
            const SizedBox(height: 10),
            Text(
              _status!,
              style: AppText.outfit(fontSize: 13, color: AppColors.ink),
            ),
          ],
          if (check != null && check.available && !AppUpdater.canInstall) ...[
            const SizedBox(height: 8),
            SelectableText(
              check.latest.htmlUrl,
              style: AppText.mono(fontSize: 12, color: AppColors.logInk),
            ),
          ],
          if (_progress != null) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: _progress,
              color: AppColors.accent,
              backgroundColor: AppColors.line,
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: _busy ? null : _checkForUpdate,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.accentInk,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  _busy && _progress == null ? t.checking : t.checkUpdates,
                ),
              ),
              if (check != null && check.available && AppUpdater.canInstall)
                OutlinedButton(
                  onPressed: _busy ? null : _install,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.line),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(t.updateTo(check.latest.label)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
