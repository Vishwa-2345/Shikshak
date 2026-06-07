import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/shared/widgets/subject_pill.dart';

class RecentModulesRow extends StatelessWidget {
  final String lang;
  final List<Module> modules;
  final ValueChanged<String> onComplete;

  const RecentModulesRow({
    super.key,
    required this.lang,
    required this.modules,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                Localization.translate('dash_recent_modules', lang),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateMuted,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: modules.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) => _ModuleCard(
              module: modules[index],
              lang: lang,
              onComplete: () => onComplete(modules[index].id),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModuleCard extends StatefulWidget {
  final Module module;
  final String lang;
  final VoidCallback onComplete;
  const _ModuleCard({
    required this.module,
    required this.lang,
    required this.onComplete,
  });

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    return Card(
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 260,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SubjectPill(subject: m.subject),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberTint,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              size: 10,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              m.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.amber,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Localization.localizedModuleTitle(
                      m.title,
                      m.titleEn,
                      widget.lang,
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slateDeep,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '⏳ ${Localization.translate('dash_duration', widget.lang, [m.duration.replaceAll(' mins', '').replaceAll(' min', '').trim()])}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slateMuted,
                    ),
                  ),
                  if (_done || m.isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.leafTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        Localization.translate(
                          'dash_module_completed',
                          widget.lang,
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.leaf,
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 30,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _done = true);
                          widget.onComplete();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.amber,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          widget.lang == 'English' ? 'Play' : 'सुरू करा',
                          style: const TextStyle(
                            fontSize: 11,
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
        ),
      ),
    );
  }
}
