import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/shared/widgets/avatar_widget.dart';
import 'package:shikshak_setu/core/services/localization.dart';
import 'package:shikshak_setu/data/models/teacher_model.dart';

class AppTopBar extends StatelessWidget {
  final Teacher teacher;
  final String lang;
  final bool isOffline;

  const AppTopBar({
    super.key,
    required this.teacher,
    required this.lang,
    this.isOffline = false,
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
              AvatarWidget(name: teacher.name),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Localization.translate('dash_greetings', lang, [
                      teacher.name,
                    ]),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slateDeep,
                    ),
                  ),
                  Text(
                    teacher.school.isEmpty ? 'Default School' : teacher.school,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slateMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
          Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_outlined,
                    size: 20,
                    color: AppColors.slateDeep,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isOffline ? AppColors.slateMuted : AppColors.leaf,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
