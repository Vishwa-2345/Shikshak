import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/shared/widgets/subject_pill.dart';
import 'package:shikshak_setu/shared/widgets/grade_pill.dart';

class TodaysChallengeCard extends StatefulWidget {
  final String lang;
  final List<Module> modules;
  final ValueChanged<String> onComplete;

  const TodaysChallengeCard({
    super.key,
    required this.lang,
    required this.modules,
    required this.onComplete,
  });

  @override
  State<TodaysChallengeCard> createState() => _TodaysChallengeCardState();
}

class _TodaysChallengeCardState extends State<TodaysChallengeCard> {
  bool _isDone = false;

  @override
  Widget build(BuildContext context) {
    final module =
        widget.modules.where((m) => !m.isCompleted).firstOrNull ??
        widget.modules.first;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Card(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Localization.translate(
                          'dash_todays_challenge',
                          widget.lang,
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.amber,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.leafTint,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      module.duration
                          .replaceAll(' mins', '')
                          .replaceAll(' min', '')
                          .trim(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.leaf,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                Localization.translate('dash_todays_challenge', widget.lang) ==
                        'TODAY\'S EDUCATION CHALLENGE'
                    ? module.titleEn
                    : module.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SubjectPill(subject: module.subject),
                  const SizedBox(width: 8),
                  GradePill(grade: module.grade),
                ],
              ),
              const SizedBox(height: 16),
              if (!_isDone && !module.isCompleted)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => _isDone = true);
                      widget.onComplete(module.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slateDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      Localization.translate(
                        'dash_complete_module_btn',
                        widget.lang,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.leafTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check, color: AppColors.leaf, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        Localization.translate(
                          'dash_module_completed',
                          widget.lang,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.leaf,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
