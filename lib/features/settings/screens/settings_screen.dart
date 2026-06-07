import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/core/constants/languages.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/onboarding/providers/onboarding_provider.dart';
import 'package:shikshak_setu/features/settings/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final teacher = ref.watch(teacherProvider);
    final lang = teacher.language;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Localization.translate('settings_title', lang),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Localization.translate('settings_sub', lang),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.slateMuted,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localization.translate('settings_teacher_id', lang),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.amber, AppColors.amberLight],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              teacher.name.isNotEmpty
                                  ? teacher.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                teacher.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slateDeep,
                                ),
                              ),
                              Text(
                                teacher.school.isEmpty
                                    ? Localization.translate(
                                        'settings_unassigned',
                                        lang,
                                      )
                                    : teacher.school,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.slateMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          teacher.languageScript,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.amber,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localization.translate('settings_language_title', lang),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: languages.map((l) {
                        final isSelected = l.name == settings.language;
                        return GestureDetector(
                          onTap: () => ref
                              .read(settingsProvider.notifier)
                              .setLanguage(l.name),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.amber
                                  : AppColors.cream,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${l.script} (${l.name})',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.slateMid,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Localization.translate(
                              'settings_offline_title',
                              lang,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slateDeep,
                            ),
                          ),
                          Text(
                            Localization.translate(
                              'settings_offline_desc',
                              lang,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.slateMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: settings.isOffline,
                      onChanged: (v) =>
                          ref.read(settingsProvider.notifier).setOffline(v),
                      activeTrackColor: AppColors.amber,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Localization.translate('settings_dev_status', lang),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.api,
                          size: 16,
                          color: settings.isOffline
                              ? AppColors.coral
                              : AppColors.leaf,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Localization.translate('settings_api_label', lang),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.slateMid,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          settings.isOffline
                              ? Localization.translate(
                                  'settings_api_mock',
                                  lang,
                                )
                              : Localization.translate(
                                  'settings_api_active',
                                  lang,
                                ),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: settings.isOffline
                                ? AppColors.coral
                                : AppColors.leaf,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      settings.isOffline
                          ? Localization.translate('settings_mock_desc', lang)
                          : Localization.translate(
                              'settings_active_desc',
                              lang,
                            ),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slateMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(onboardingProvider.notifier).reset();
                    context.go('/landing');
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.coral),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    Localization.translate('settings_reset_btn', lang),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.coral,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
