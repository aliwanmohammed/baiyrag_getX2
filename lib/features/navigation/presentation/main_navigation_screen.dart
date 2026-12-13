import 'package:kafo_hypermarket/core/design_system/tokens/app_layout.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/router/app_routes.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_colors.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../auth/utils/auth_gate.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../scanner/presentation/barcode_scanner_screen.dart';
import '../../points/presentation/points_screen.dart';
import '../controllers/navigation_controller.dart';

class MainNavigationScreen extends StatefulWidget {
  final int? initialTab;

  const MainNavigationScreen({
    super.key,
    this.initialTab,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // 0 = Home
  // 1 = Categories
  // 2 = Barcode Scanner
  // 3 = Points
  // 4 = Cart
  // 5 = Profile
  static const int _tabCount = NavigationController.tabCount;

  late final List<Widget?> _tabs;

  @override
  void initState() {
    super.initState();

    _tabs = List<Widget?>.filled(
      _tabCount,
      null,
      growable: false,
    );

    // Home is always the default tab on a fresh navigation shell.
    _ensureTabCreated(0);

    final initialTab = widget.initialTab;

    if (initialTab != null && initialTab >= 0 && initialTab < _tabCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _ensureTabCreated(initialTab);
        Get.find<NavigationController>().changeTab(initialTab);
      });
    }
  }

  Widget _createTab(int index) {
    switch (index) {
      case 0:
        return HomeScreen();
      case 1:
        return CategoriesScreen();
      case 2:
        return BarcodeScannerScreen();
      case 3:
        return PointsScreen();
      case 4:
        return CartScreen();
      case 5:
        return ProfileScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  void _ensureTabCreated(int index) {
    if (index < 0 || index >= _tabCount) return;

    if (_tabs[index] == null) {
      _tabs[index] = _createTab(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NavigationController>(
      builder: (navigation) => _build(context, navigation),
    );
  }

  Widget _build(BuildContext context, NavigationController navigation) {
    _ensureTabCreated(navigation.index);

    final mediaQuery = MediaQuery.of(context);
    final safeBottom = mediaQuery.viewPadding.bottom;
    const navHorizontal = 14.0;
    final navBottom = safeBottom + AppLayout.floatingNavBottomMargin;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: navigation.index,
            children: [
              for (var i = 0; i < _tabCount; i++)
                HeroMode(
                  enabled: i == navigation.index,
                  child: _tabs[i] ?? const SizedBox.shrink(),
                ),
            ],
          ),
          Positioned(
            left: navHorizontal,
            right: navHorizontal,
            bottom: navBottom,
            child: _NavigationBar(
              currentIndex: navigation.index,
              onTap: (index) => _go(context, index),
            ),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, int index) {
    // Only Profile requires authentication, matching the existing behavior.
    if (index == 5) {
      AuthGate.check(
        context,
        destination: '${AppRoutes.home}?tab=$index',
        onAuthenticated: () {
          _ensureTabCreated(index);
          Get.find<NavigationController>().changeTab(index);
        },
      );
      return;
    }

    _ensureTabCreated(index);
    Get.find<NavigationController>().changeTab(index);
  }
}

class _NavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NavigationBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: AppLayout.floatingNavHeight,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.pillRadius,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: .12),
            blurRadius: 26,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Directionality(
        // Keep index 0 visually on the right in Arabic/RTL.
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            Expanded(
              child: _NavItem(
                filledIcon: Icons.home_rounded,
                outlinedIcon: Icons.home_outlined,
                label: lang.t('home'),
                index: 0,
                current: currentIndex,
                onTap: onTap,
              ),
            ),
            Expanded(
              child: _NavItem(
                filledIcon: Icons.grid_view_rounded,
                outlinedIcon: Icons.grid_view_outlined,
                label: lang.t('categories'),
                index: 1,
                current: currentIndex,
                onTap: onTap,
              ),
            ),
            Expanded(
              child: _NavItem(
                filledIcon: Icons.qr_code_scanner_rounded,
                outlinedIcon: Icons.qr_code_scanner_outlined,
                label: lang.t('scan_barcode'),
                index: 2,
                current: currentIndex,
                onTap: onTap,
              ),
            ),
            Expanded(
              child: _NavItem(
                filledIcon: Icons.diamond_rounded,
                outlinedIcon: Icons.diamond_outlined,
                label: lang.t('points'),
                index: 3,
                current: currentIndex,
                onTap: onTap,
              ),
            ),
            Expanded(
              child: Obx(() {
                final cart = Get.find<CartController>();
                cart.revision.value;
                return _CartNavItem(
                  count: cart.itemsCount,
                  index: 4,
                  current: currentIndex,
                  onTap: onTap,
                );
              }),
            ),
            Expanded(
              child: _NavItem(
                filledIcon: Icons.person_rounded,
                outlinedIcon: Icons.person_outline_rounded,
                label: lang.t('profile'),
                index: 5,
                current: currentIndex,
                onTap: onTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData filledIcon;
  final IconData outlinedIcon;
  final String label;
  final int index;
  final int current;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.filledIcon,
    required this.outlinedIcon,
    required this.label,
    required this.index,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = index == current;
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = AppColors.primary;
    final iconColor =
        selected ? AppMaterialColors.white : colorScheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: AppMaterialColors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          borderRadius: AppRadius.pillRadius,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(
                width: 50,
                height: 50,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (selected)
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: activeColor.withValues(alpha: .28),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      width: selected ? 44 : 40,
                      height: selected ? 44 : 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? activeColor
                            : AppMaterialColors.transparent,
                        border: selected
                            ? Border.all(
                                color: AppMaterialColors.white, width: 3)
                            : null,
                      ),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 160),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: AppIcon(
                            selected ? outlinedIcon : filledIcon,
                            key: ValueKey(selected),
                            size: AppIconSize.medium,
                            color: iconColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: AppVisualFontSizes.n10,
                    height: 1.05,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? activeColor : colorScheme.onSurface,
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

class _CartNavItem extends StatelessWidget {
  final int count;
  final int index;
  final int current;
  final ValueChanged<int> onTap;

  const _CartNavItem({
    required this.count,
    required this.index,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = index == current;
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = AppColors.primary;
    final iconColor =
        selected ? AppMaterialColors.white : colorScheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: lang.t('cart'),
      child: Material(
        color: AppMaterialColors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          borderRadius: AppRadius.pillRadius,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(
                width: 50,
                height: 50,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (selected)
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: activeColor.withValues(alpha: .28),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      width: selected ? 44 : 40,
                      height: selected ? 44 : 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? activeColor
                            : AppMaterialColors.transparent,
                        border: selected
                            ? Border.all(
                                color: AppMaterialColors.white, width: 3)
                            : null,
                      ),
                      child: Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 160),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                scale: animation,
                                child: child,
                              ),
                              child: AppIcon(
                                selected
                                    ? Icons.shopping_cart_outlined
                                    : Icons.shopping_cart_rounded,
                                key: ValueKey(selected),
                                size: AppIconSize.medium,
                                color: iconColor,
                              ),
                            ),
                            if (count > 0)
                              PositionedDirectional(
                                top: -7,
                                end: -9,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 17,
                                    minHeight: 17,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.error,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Center(
                                    child: Text(
                                      count > 99 ? '99+' : '$count',
                                      style: AppTypography.labelSmall.copyWith(
                                        color: colorScheme.onError,
                                        fontSize: AppVisualFontSizes.n9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),
              Flexible(
                child: Text(
                  lang.t('cart'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: AppVisualFontSizes.n10,
                    height: 1.05,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? activeColor : colorScheme.onSurface,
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
