import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/classroom_mirror/providers/mirror_provider.dart';
import 'package:shikshak_setu/features/classroom_mirror/widgets/upload_zone.dart';
import 'package:shikshak_setu/features/classroom_mirror/widgets/activity_type_selector.dart';
import 'package:shikshak_setu/features/classroom_mirror/widgets/poa_status_stepper.dart';
import 'package:shikshak_setu/features/classroom_mirror/widgets/previous_submissions.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';

class MirrorScreen extends ConsumerWidget {
  const MirrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mirrorProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;
    final descController = TextEditingController(text: state.description);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Localization.translate('mirror_title', lang),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Localization.translate('mirror_sub', lang),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.slateMuted,
                ),
              ),
              const SizedBox(height: 16),
              UploadZone(
                selectedImage: state.selectedImage,
                lang: lang,
                onSelect: (p) => ref.read(mirrorProvider.notifier).setImage(p),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localization.translate('mirror_form_header', lang),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ActivityTypeSelector(
                      selected: state.activityType,
                      lang: lang,
                      onSelect: (t) =>
                          ref.read(mirrorProvider.notifier).setActivityType(t),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Localization.translate('mirror_form_subject', lang),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _SubjectGradeChips(
                      items: ['Maths', 'Hindi', 'EVS', 'English', 'Science'],
                      selected: state.subject,
                      onSelect: (s) =>
                          ref.read(mirrorProvider.notifier).setSubject(s),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Localization.translate('mirror_form_grade', lang),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _SubjectGradeChips(
                      items: [
                        'Grade 1',
                        'Grade 2',
                        'Grade 3',
                        'Grade 4',
                        'Grade 5',
                        'Grade 6',
                        'Grade 7',
                        'Grade 8',
                      ],
                      selected: state.grade,
                      onSelect: (g) =>
                          ref.read(mirrorProvider.notifier).setGrade(g),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Localization.translate('mirror_form_description', lang),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descController,
                      onChanged: (v) =>
                          ref.read(mirrorProvider.notifier).setDescription(v),
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: Localization.translate(
                          'mirror_form_desc_ph',
                          lang,
                        ),
                        filled: true,
                        fillColor: AppColors.cream,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: state.isLoading
                            ? null
                            : () =>
                                  ref.read(mirrorProvider.notifier).submitPoA(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.amber,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: state.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                Localization.translate(
                                  'mirror_form_submit_btn',
                                  lang,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.activeSubmission != null) ...[
                const SizedBox(height: 16),
                PoaStatusStepper(
                  submission: state.activeSubmission!,
                  lang: lang,
                ),
              ],
              const SizedBox(height: 16),
              PreviousSubmissions(submissions: state.submissions, lang: lang),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectGradeChips extends StatelessWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelect;

  const _SubjectGradeChips({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = item == selected;
        return GestureDetector(
          onTap: () => onSelect(item),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.amber : AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.slateMid,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
