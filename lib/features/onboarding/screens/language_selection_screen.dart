import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/core/constants/languages.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/onboarding/providers/onboarding_provider.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final selected = onboarding.selectedLanguageScript;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              const Text(
                'आपली भाषा निवडा',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 4, bottom: 24),
                child: Text(
                  'Choose Your Language',
                  style: TextStyle(fontSize: 18, color: AppColors.slateMuted),
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  final config = languages[index];
                  final isSelected = selected == config.script;
                  return GestureDetector(
                    onTap: () => ref
                        .read(onboardingProvider.notifier)
                        .selectLanguage(config),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.amberTint
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.amber
                              : AppColors.creamDark,
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  config.script,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? AppColors.amber
                                        : AppColors.slateDeep,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  config.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.slateMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Icon(
                                Icons.check_circle,
                                size: 16,
                                color: AppColors.amber,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: selected.isEmpty
                    ? null
                    : () => context.go('/onboarding/profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  disabledBackgroundColor: AppColors.creamDark,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  selected.isEmpty
                      ? 'Continue'
                      : Localization.translate(
                          'lang_continue',
                          onboarding.selectedLanguageName,
                        ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.white,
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
