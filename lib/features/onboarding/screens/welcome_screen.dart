import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/features/onboarding/providers/onboarding_provider.dart';

class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final lang = onboarding.selectedLanguageName.isEmpty
        ? 'English'
        : onboarding.selectedLanguageName;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(
                lang: lang,
                onboarding: onboarding,
                onSignIn: () => context.go('/signin'),
                onDashboard: () => context.go('/home'),
              ),
              const SizedBox(height: 20),
              _HeroSection(
                lang: lang,
                onboarding: onboarding,
                onSignIn: () => context.go('/signin'),
                onRegister: () => context.go('/onboarding/language'),
                onDashboard: () => context.go('/home'),
              ),
              const SizedBox(height: 12),
              _ChallengeCard(lang: lang),
              const SizedBox(height: 12),
              _PillarsSection(lang: lang),
              const SizedBox(height: 12),
              _ExploreSection(lang: lang),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String lang;
  final dynamic onboarding;
  final VoidCallback onSignIn;
  final VoidCallback onDashboard;
  const _Header({
    required this.lang,
    required this.onboarding,
    required this.onSignIn,
    required this.onDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.school, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Localization.translate('app_title', lang),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slateDeep,
                    ),
                  ),
                  const Text(
                    'Shikshak-Setu',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.amber,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (onboarding.isOnboardingCompleted)
            ElevatedButton(
              onPressed: onDashboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.slateDeep,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                Localization.translate('landing_dash_btn', lang),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          else
            ElevatedButton(
              onPressed: onSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                Localization.translate('landing_login', lang),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final String lang;
  final dynamic onboarding;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onDashboard;
  const _HeroSection({
    required this.lang,
    required this.onboarding,
    required this.onSignIn,
    required this.onRegister,
    required this.onDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          CustomPaint(
            size: const Size(140, 100),
            painter: _BridgeGlowPainter(),
          ),
          Text(
            Localization.translate('landing_hero', lang),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.slateDeep,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            Localization.translate('landing_sub', lang),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.slateMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          if (onboarding.isOnboardingCompleted) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.leafTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                Localization.translate('landing_welcome_back', lang, [
                  onboarding.selectedLanguageName,
                ]),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.leaf,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onDashboard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  Localization.translate('landing_dash_btn', lang),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: onSignIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.amber,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        Localization.translate('landing_sign_in', lang),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: onRegister,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(color: AppColors.slateDeep),
                      ),
                      child: Text(
                        Localization.translate('landing_register', lang),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.slateDeep,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BridgeGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.amber
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.25,
        size.width * 0.85,
        size.height * 0.75,
      )
      ..moveTo(size.width * 0.05, size.height * 0.7)
      ..lineTo(size.width * 0.95, size.height * 0.7);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      size.width * 0.5,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                AppColors.amberLight.withValues(alpha: 0.2),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.5, size.height * 0.5),
                radius: size.width * 0.5,
              ),
            ),
    );
    canvas.drawPath(path, paint);
    canvas.drawLine(
      Offset(size.width * 0.3, size.height * 0.52),
      Offset(size.width * 0.3, size.height * 0.7),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.7, size.height * 0.52),
      Offset(size.width * 0.7, size.height * 0.7),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ChallengeCard extends StatelessWidget {
  final String lang;
  const _ChallengeCard({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Card(
        color: AppColors.coralTint,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info, color: AppColors.coral, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    Localization.translate('landing_challenge_title', lang),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.coral,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                Localization.translate('landing_challenge_text', lang),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                Localization.translate('landing_challenge_desc', lang),
                style: const TextStyle(fontSize: 13, color: AppColors.slateMid),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatItem(
                    '₹3,200 Cr+',
                    Localization.translate('landing_govt_spend', lang),
                    AppColors.coral,
                  ),
                  _StatItem(
                    '< 12%',
                    Localization.translate('landing_cpd_completion', lang),
                    AppColors.coral,
                  ),
                  _StatItem(
                    'NEP 2020',
                    Localization.translate('landing_nep_compliant', lang),
                    AppColors.leaf,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatItem(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.slateMuted),
        ),
      ],
    );
  }
}

class _PillarsSection extends StatelessWidget {
  final String lang;
  const _PillarsSection({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Localization.translate('landing_three_pillars', lang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.slateDeep,
            ),
          ),
          Text(
            Localization.translate('landing_three_pillars_sub', lang),
            style: const TextStyle(fontSize: 13, color: AppColors.slateMuted),
          ),
          const SizedBox(height: 14),
          _PillarCard(
            title: Localization.translate('landing_pillar1_title', lang),
            desc: Localization.translate('landing_pillar1_desc', lang),
            icon: Icons.translate,
            color: AppColors.amber,
            bg: AppColors.amberTint,
          ),
          const SizedBox(height: 14),
          _PillarCard(
            title: Localization.translate('landing_pillar2_title', lang),
            desc: Localization.translate('landing_pillar2_desc', lang),
            icon: Icons.location_on,
            color: AppColors.leaf,
            bg: AppColors.leafTint,
          ),
          const SizedBox(height: 14),
          _PillarCard(
            title: Localization.translate('landing_pillar3_title', lang),
            desc: Localization.translate('landing_pillar3_desc', lang),
            icon: Icons.check_circle,
            color: AppColors.coral,
            bg: AppColors.coralTint,
          ),
        ],
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color color;
  final Color bg;
  const _PillarCard({
    required this.title,
    required this.desc,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slateDeep,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.slateMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreSection extends StatelessWidget {
  final String lang;
  const _ExploreSection({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Localization.translate('landing_explore_title', lang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.slateDeep,
            ),
          ),
          Text(
            Localization.translate('landing_explore_sub', lang),
            style: const TextStyle(fontSize: 13, color: AppColors.slateMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _ExploreItem(
                title: Localization.translate('landing_explore_skills', lang),
                desc: Localization.translate(
                  'landing_explore_skills_desc',
                  lang,
                ),
              ),
              const SizedBox(width: 12),
              _ExploreItem(
                title: Localization.translate(
                  'landing_explore_resources',
                  lang,
                ),
                desc: Localization.translate(
                  'landing_explore_resources_desc',
                  lang,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ExploreItem(
                title: Localization.translate(
                  'landing_explore_community',
                  lang,
                ),
                desc: Localization.translate(
                  'landing_explore_community_desc',
                  lang,
                ),
              ),
              const SizedBox(width: 12),
              _ExploreItem(
                title: Localization.translate('landing_explore_archive', lang),
                desc: Localization.translate(
                  'landing_explore_archive_desc',
                  lang,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExploreItem extends StatelessWidget {
  final String title;
  final String desc;
  const _ExploreItem({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.slateMuted,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
