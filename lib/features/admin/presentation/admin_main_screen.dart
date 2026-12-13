import 'package:flutter/material.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/core/design_system/components/app_floating_navigation.dart';
import 'package:kafo_hypermarket/core/design_system/components/app_icon.dart';
import 'admin_reports_screen.dart';
import 'admin_profile_screen.dart';

/// Role-specific admin shell. No background sheet below the floating bar.
class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  late int _index;
  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex == 1 ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(children: [
        IndexedStack(
            index: _index,
            children: const [AdminReportsScreen(), AdminProfileScreen()]),
        Positioned(
          left: 14,
          right: 14,
          bottom: MediaQuery.of(context).viewPadding.bottom + 12,
          child: AppFloatingNavigation(
            index: _index,
            onTap: (value) => setState(() => _index = value),
            items: [
              BottomNavigationBarItem(
                icon: const AppIcon(Icons.insert_chart_rounded),
                activeIcon: const AppIcon(Icons.insert_chart_outlined),
                label: lang.t('reports'),
              ),
              BottomNavigationBarItem(
                icon: const AppIcon(Icons.person_rounded),
                activeIcon: const AppIcon(Icons.person_outline_rounded),
                label: lang.t('profile'),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
