import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class UploadZone extends StatelessWidget {
  final String? selectedImage;
  final String lang;
  final ValueChanged<String> onSelect;

  const UploadZone({
    super.key,
    this.selectedImage,
    required this.lang,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelect('mock_photo_path.jpg'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.creamDark,
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          children: [
            Icon(
              selectedImage != null
                  ? Icons.check_circle
                  : Icons.camera_alt_outlined,
              size: 40,
              color: selectedImage != null
                  ? AppColors.leaf
                  : AppColors.slateMuted,
            ),
            const SizedBox(height: 8),
            Text(
              selectedImage != null
                  ? Localization.translate('mirror_photo_selected', lang)
                  : Localization.translate('mirror_upload_prompt', lang),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: selectedImage != null
                    ? AppColors.leaf
                    : AppColors.slateDeep,
              ),
            ),
            if (selectedImage == null) ...[
              const SizedBox(height: 4),
              Text(
                Localization.translate('mirror_photo_desc', lang),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.slateMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
