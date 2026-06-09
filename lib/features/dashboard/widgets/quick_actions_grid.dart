import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class QuickActionsGrid extends StatelessWidget {
  final String lang;
  final ValueChanged<String> onNavigate;

  const QuickActionsGrid({
    super.key,
    required this.lang,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionData(
        Localization.translate('dash_action_diagnostics', lang),
        Icons.assignment_outlined,
        AppColors.amber,
        '/home/diagnostics',
      ),
      _ActionData(
        Localization.translate('dash_action_gaps', lang),
        Icons.warning_amber_outlined,
        AppColors.coral,
        '/home/gaps',
      ),
      _ActionData(
        Localization.translate('dash_action_confirmation', lang),
        Icons.fact_check_outlined,
        AppColors.leaf,
        '/home/confirmation',
      ),
      _ActionData(
        Localization.translate('dash_action_remediation', lang),
        Icons.auto_stories,
        AppColors.slateMid,
        '/home/remediation',
      ),
      _ActionData(
        Localization.translate('dash_action_ask', lang),
        Icons.mic,
        AppColors.amber,
        '/home/ask',
      ),
      _ActionData(
        Localization.translate('dash_action_mirror', lang),
        Icons.camera_alt,
        AppColors.slateMid,
        '/home/mirror',
      ),
      _ActionData(
        Localization.translate('dash_action_cluster', lang),
        Icons.group,
        AppColors.leaf,
        '/home/cluster',
      ),
      _ActionData(
        Localization.translate('dash_action_progress', lang),
        Icons.bar_chart,
        AppColors.coral,
        '/home/progress',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Localization.translate('dash_quick_actions', lang),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.slateMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < actions.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionItem(
                      data: actions[i],
                      onTap: () => onNavigate(actions[i].route),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ActionItem(
                      data: actions[i + 1],
                      onTap: () => onNavigate(actions[i + 1].route),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionData {
  final String title;
  final IconData icon;
  final Color color;
  final String route;
  const _ActionData(this.title, this.icon, this.color, this.route);
}

class _ActionItem extends StatelessWidget {
  final _ActionData data;
  final VoidCallback onTap;
  const _ActionItem({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(data.icon, color: data.color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                data.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
