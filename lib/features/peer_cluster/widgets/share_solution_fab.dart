import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class ShareSolutionFab extends StatelessWidget {
  final String lang;
  final void Function(String problem, String solution, String subject) onShare;

  const ShareSolutionFab({
    super.key,
    required this.lang,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showShareDialog(context),
      backgroundColor: AppColors.amber,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      icon: const Icon(Icons.share, color: Colors.white),
      label: Text(
        Localization.translate('cluster_share_fab', lang),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  void _showShareDialog(BuildContext context) {
    final problemController = TextEditingController();
    final solutionController = TextEditingController();
    String selectedSubject = 'General';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Localization.translate('cluster_dialog_title', lang),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Localization.translate('cluster_dialog_sub', lang),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.slateMuted,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                Localization.translate('cluster_dialog_problem', lang),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: problemController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: Localization.translate(
                    'cluster_dialog_problem_ph',
                    lang,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                Localization.translate('cluster_dialog_solution', lang),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: solutionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: Localization.translate(
                    'cluster_dialog_solution_ph',
                    lang,
                  ),
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                Localization.translate('cluster_dialog_subject_lbl', lang),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      [
                        'General',
                        'Maths',
                        'English',
                        'Hindi',
                        'EVS',
                        'Science',
                      ].map((s) {
                        final selected = selectedSubject == s;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => selectedSubject = s,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.amber
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                s,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.slateMid,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(color: AppColors.slateMuted),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        Localization.translate('cluster_dialog_cancel', lang),
                        style: const TextStyle(color: AppColors.slateDeep),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onShare(
                          problemController.text,
                          solutionController.text,
                          selectedSubject,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.amber,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        Localization.translate('cluster_dialog_submit', lang),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
