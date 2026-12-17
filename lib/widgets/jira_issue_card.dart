import 'package:flutter/material.dart';

import '../models/jira_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class JiraIssueCard extends StatelessWidget {
  const JiraIssueCard({super.key, required this.issue, required this.onTap});

  final JiraIssue issue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: AppColors.bg.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      issue.key,
                      style: AppText.mono(
                        fontSize: 12,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  if (issue.priority.isNotEmpty)
                    Text(
                      issue.priority,
                      style: AppText.outfit(
                        fontSize: 11,
                        color: _priorityColor(issue.priority),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                issue.summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                  height: 1.25,
                ),
              ),
              if (issue.type.isNotEmpty || issue.timeSpent.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (issue.type.isNotEmpty)
                      Expanded(
                        child: Text(
                          issue.type,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.outfit(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    if (issue.timeSpent.isNotEmpty)
                      Text(
                        issue.timeSpent,
                        style: AppText.mono(
                          fontSize: 11,
                          color: AppColors.accent,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Color _priorityColor(String priority) {
  final p = priority.toLowerCase();
  if (p.contains('highest') ||
      p.contains('blocker') ||
      p.contains('critique')) {
    return AppColors.danger;
  }
  if (p.contains('high') || p.contains('haute')) return const Color(0xFFE07A5F);
  if (p.contains('low') || p.contains('basse') || p.contains('lowest')) {
    return AppColors.muted;
  }
  return AppColors.accent;
}
