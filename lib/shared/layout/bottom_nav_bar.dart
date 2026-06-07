import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final String lang;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.creamDark, width: 1)),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: AppColors.amberTint,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        ),
        child: NavigationBar(
          backgroundColor: AppColors.white,
          selectedIndex: currentIndex,
          onDestinationSelected: onTap,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: Localization.translate('nav_home', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.mic_none),
              selectedIcon: const Icon(Icons.mic),
              label: Localization.translate('nav_ask_ai', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.group_outlined),
              selectedIcon: const Icon(Icons.group),
              label: Localization.translate('nav_cluster', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.camera_alt_outlined),
              selectedIcon: const Icon(Icons.camera_alt),
              label: Localization.translate('nav_mirror', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart),
              label: Localization.translate('nav_progress', lang),
            ),
          ],
        ),
      ),
    );
  }
}
