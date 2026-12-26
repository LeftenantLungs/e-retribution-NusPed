import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'app_icon.dart';

/// Tourist 5-tab bottom navigation (`Home · Explore · Book · Tickets · Profile`)
/// matching Figma redesign (Crowd Forecast completely removed).
class TouristBottomNav extends StatelessWidget {
  const TouristBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _tabs = [
    ('home', 'Home'),
    ('explore', 'Explore'),
    ('book', 'Book'),
    ('tickets', 'Tickets'),
    ('profile', 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 28,
                          height: 3,
                          decoration: BoxDecoration(
                            color: currentIndex == i
                                ? AppColors.marineSlate
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppSvgIcon(
                          _tabs[i].$1,
                          size: 21,
                          color: currentIndex == i
                              ? AppColors.marineSlate
                              : AppColors.textSubtle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tabs[i].$2,
                          style: AppText.body(
                            10,
                            weight: currentIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: currentIndex == i
                                ? AppColors.marineSlate
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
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

/// Dark Field Officer 2-tab bottom navigation (`Scanner · Scan Activity`).
class OfficerBottomNav extends StatelessWidget {
  const OfficerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _tabs = [
    ('qr_scan', 'Scanner'),
    ('list', 'Scan Activity'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.inkAbyss,
        border: Border(top: BorderSide(color: AppColors.harborStripBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 40,
                          height: 3,
                          decoration: BoxDecoration(
                            color: currentIndex == i
                                ? AppColors.heroText
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppSvgIcon(
                          _tabs[i].$1,
                          size: 21,
                          color: currentIndex == i
                              ? AppColors.white
                              : AppColors.textMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tabs[i].$2,
                          style: AppText.body(
                            11,
                            weight: currentIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: currentIndex == i
                                ? AppColors.white
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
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

/// Admin 5-tab bottom navigation (`Summary · Forecast · Manage · Logs · Users`).
class AdminBottomNav extends StatelessWidget {
  const AdminBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _tabs = [
    ('home', 'Summary'),
    ('calendar', 'Forecast'),
    ('book', 'Manage'),
    ('qr_scan', 'Logs'),
    ('profile', 'Users'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 28,
                          height: 3,
                          decoration: BoxDecoration(
                            color: currentIndex == i
                                ? AppColors.marineSlate
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppSvgIcon(
                          _tabs[i].$1,
                          size: 20,
                          color: currentIndex == i
                              ? AppColors.marineSlate
                              : AppColors.textSubtle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tabs[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            10,
                            weight: currentIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: currentIndex == i
                                ? AppColors.marineSlate
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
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
