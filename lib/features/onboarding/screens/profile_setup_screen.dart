import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/data/models/teacher_model.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';
import 'package:shikshak_setu/features/onboarding/providers/onboarding_provider.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: 'Meena Deshpande');
  final _schoolCtrl = TextEditingController(
    text: 'Zilla Parishad Primary School No. 14',
  );
  final _districtCtrl = TextEditingController(text: 'Nagpur');
  final _stateCtrl = TextEditingController(text: 'Maharashtra');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _schoolCtrl.dispose();
    _districtCtrl.dispose();
    _stateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(onboardingProvider).selectedLanguageName;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                Localization.translate('profile_title', lang),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 24),
                child: Text(
                  Localization.translate('profile_sub', lang),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.slateMuted,
                  ),
                ),
              ),
              _buildField(
                Localization.translate('profile_name', lang),
                _nameCtrl,
              ),
              const SizedBox(height: 16),
              _buildField(
                Localization.translate('profile_school', lang),
                _schoolCtrl,
                icon: Icons.school,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      Localization.translate('profile_district', lang),
                      _districtCtrl,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildField(
                      Localization.translate('profile_state', lang),
                      _stateCtrl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.amberTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.language,
                          color: AppColors.amber,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Localization.translate('profile_chosen_lang', lang),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.slateMuted,
                            ),
                          ),
                          Text(
                            lang,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slateDeep,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  ref.read(teacherProvider.notifier).state = Teacher(
                    name: _nameCtrl.text,
                    school: _schoolCtrl.text,
                    district: _districtCtrl.text,
                    state: _stateCtrl.text,
                    language: lang,
                    languageScript: lang == 'English' ? 'English' : 'मराठी',
                    cpdCompleted: 28,
                    cpdTarget: 50,
                    cluster: 'Nagpur CRC Cluster',
                    clusterSize: 24,
                    badgesEarned: 3,
                  );
                  ref.read(onboardingProvider.notifier).completeOnboarding();
                  context.go('/home');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  Localization.translate('profile_complete_btn', lang),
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

  Widget _buildField(
    String label,
    TextEditingController ctrl, {
    IconData? icon,
  }) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: icon != null ? Icon(icon, color: AppColors.amber) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.creamDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.creamDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.amber, width: 2),
        ),
      ),
    );
  }
}
