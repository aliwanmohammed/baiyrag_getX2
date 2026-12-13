import 'package:flutter/material.dart';

import '../tokens/app_radius.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_typography.dart';
import 'app_icon.dart';

/// Floating navigation for delivery/admin. Matches customer shell dimensions,
/// active icon treatment and neutral backdrop; no BottomNavigationBar sheet.
class AppFloatingNavigation extends StatelessWidget {
  const AppFloatingNavigation({
    super.key,
    required this.index,
    required this.onTap,
    required this.items,
  });
  final int index;
  final ValueChanged<int> onTap;
  final List<BottomNavigationBarItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppRadius.pillRadius,
        boxShadow: [BoxShadow(color: scheme.shadow.withValues(alpha: .12), blurRadius: 26, offset: const Offset(0, 8))],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(child: _FloatingItem(
              selected: index == i,
              label: items[i].label ?? '',
              icon: index == i ? items[i].activeIcon : items[i].icon,
              onTap: () => onTap(i),
            )),
        ]),
      ),
    );
  }
}

class _FloatingItem extends StatelessWidget {
  const _FloatingItem({required this.selected, required this.icon, required this.label, required this.onTap});
  final bool selected;
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.primary;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.pillRadius,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(width: 50, height: 50, child: Center(
              child: AnimatedContainer(
                duration: AppMotion.fast,
                width: selected ? 44 : 40,
                height: selected ? 44 : 40,
                decoration: BoxDecoration(
                  color: selected ? primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: selected ? Border.all(color: scheme.surface, width: 3) : null,
                  boxShadow: selected ? [BoxShadow(color: primary.withValues(alpha: .28), blurRadius: 12, spreadRadius: 1)] : null,
                ),
                child: Center(child: IconTheme(
                  data: IconThemeData(color: selected ? scheme.onPrimary : scheme.onSurface, size: 24),
                  child: selected ? _SelectedIcon(child: icon) : icon,
                )),
              ),
            )),
            const SizedBox(height: 1),
            Flexible(child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(fontSize: 10, height: 1.05, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: selected ? primary : scheme.onSurface),
            )),
          ]),
        ),
      ),
    );
  }
}

/// AppIcon resolves its own optional color; provide a themed icon otherwise.
class _SelectedIcon extends StatelessWidget {
  const _SelectedIcon({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (child is AppIcon) {
      final original = child as AppIcon;
      return AppIcon(original.icon, size: original.size, color: Theme.of(context).colorScheme.onPrimary);
    }
    return child;
  }
}
