import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/shared/layout/bottom_nav_bar.dart';

class AppScaffold extends StatelessWidget {
  final int currentIndex;
  final String lang;
  final Widget child;
  final ValueChanged<int> onTabChange;

  const AppScaffold({
    super.key,
    required this.currentIndex,
    required this.lang,
    required this.child,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: child,
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        lang: lang,
        onTap: onTabChange,
      ),
    );
  }
}
