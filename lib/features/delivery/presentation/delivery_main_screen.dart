import '../../../core/design_system/components/app_floating_navigation.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'delivery_home_screen.dart';
import 'delivery_history_screen.dart';
import 'delivery_profile_screen.dart';
import '../../../core/design_system/components/app_icon.dart';

class DeliveryMainScreen extends StatefulWidget {
  const DeliveryMainScreen({super.key});
  @override
  State<DeliveryMainScreen> createState() => _DeliveryMainScreenState();
}

class _DeliveryMainScreenState extends State<DeliveryMainScreen> {
  int _index = 0;

  final _screens = [
    DeliveryHomeScreen(),
    DeliveryHistoryScreen(),
    DeliveryProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(children: [
        IndexedStack(index: _index, children: _screens),
        Positioned(
          left: 14,
          right: 14,
          bottom: MediaQuery.of(context).viewPadding.bottom + 12,
          child: AppFloatingNavigation(
            index: _index,
            onTap: (i) => setState(() => _index = i),
            items: [
              BottomNavigationBarItem(
                icon:
                    const AppIcon(Icons.home_rounded, size: AppIconSize.medium),
                activeIcon: const AppIcon(Icons.home_outlined,
                    size: AppIconSize.medium),
                label: lang.t('home'),
              ),
              BottomNavigationBarItem(
                icon: const AppIcon(Icons.history_rounded,
                    size: AppIconSize.medium),
                activeIcon: const AppIcon(Icons.history_outlined,
                    size: AppIconSize.medium),
                label: lang.t('history'),
              ),
              BottomNavigationBarItem(
                icon: const AppIcon(Icons.person_rounded,
                    size: AppIconSize.medium),
                activeIcon: const AppIcon(Icons.person_outline_rounded,
                    size: AppIconSize.medium),
                label: lang.t('profile'),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
