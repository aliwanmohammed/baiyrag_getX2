import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/lang.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/widgets/app_cached_image.dart';
import '../../../core/design_system/components/feedback/app_empty_state.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/components/feedback/app_loading.dart';
import '../../../core/design_system/patterns/app_responsive.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/models/category_model.dart';
import '../../../core/widgets/app_page_header.dart';
import '../controllers/category_controller.dart';
import '../widgets/category_icon_resolver.dart';

/// Category browser: a master-detail side rail, with actual subcategories
/// from parentId. Never creates imaginary subcategories or changes routing.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _selectedId;
  String _query = '';

  void _open(BuildContext context, CategoryModel category) {
    context.push('${AppRoutes.categories}/${category.id}?name=${Uri.encodeComponent(category.name)}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GetBuilder<CategoryController>(builder: (controller) {
      if (controller.isLoading && controller.categories.isEmpty) {
        return Scaffold(appBar: AppPageHeader(title: lang.t('categories'), showBack: false), body: AppLoading.fullPage(message: lang.t('loading_categories')));
      }
      if (controller.error != null && controller.categories.isEmpty) {
        return Scaffold(
          appBar: AppPageHeader(title: lang.t('categories'), showBack: false),
          body: AppErrorState(title: lang.t('categories_load_error'), message: controller.error!, onRetry: controller.reload),
        );
      }

      final roots = controller.mainCategories;
      final selected = roots.isEmpty ? null : roots.firstWhere(
        (category) => category.id == _selectedId,
        orElse: () => roots.first,
      );
      final children = selected == null ? <CategoryModel>[] : controller.categories
          .where((category) => category.parentId == selected.id).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      final query = _query.trim().toLowerCase();
      final visibleRoots = roots;
      final visibleChildren = query.isEmpty ? children : controller.categories.where((c) =>
        c.nameAr.toLowerCase().contains(query) || c.nameEn.toLowerCase().contains(query)).toList();

      return Scaffold(
        backgroundColor: scheme.surface,
        appBar: AppPageHeader(title: lang.t('categories'), showBack: false),
        body: AppConstrainedContent(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: lang.t('search_product'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(borderRadius: AppRadius.mdRadius, borderSide: BorderSide.none),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
              child: Material(
                color: scheme.primary,
                borderRadius: AppRadius.mdRadius,
                child: InkWell(
                  borderRadius: AppRadius.mdRadius,
                  onTap: () => _open(context, CategoryModel(
                    id: 'special_offers', nameAr: lang.t('offers'), nameEn: 'Offers', image: '', sortOrder: 0,
                  )),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                    child: Row(children: [
                      Icon(Icons.local_offer_rounded, color: scheme.onPrimary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(lang.t('offers'), style: AppTypography.titleMedium.copyWith(
                        color: scheme.onPrimary, fontWeight: FontWeight.w800))),
                      Icon(Icons.arrow_forward_ios_rounded, color: scheme.onPrimary, size: 17),
                    ]),
                  ),
                ),
              ),
            ),
            Expanded(
              child: roots.isEmpty
                    ? RefreshIndicator(
                        onRefresh: controller.reload,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [SizedBox(height: 300, child: AppEmptyState(icon: Icons.category_outlined, title: lang.t('no_categories'), subtitle: lang.t('categories_coming_soon')))],
                        ),
                      )
                    : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        SizedBox(
                          width: MediaQuery.sizeOf(context).width < 380 ? 108 : 122,
                          child: ColoredBox(
                            color: scheme.surfaceContainerLowest,
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 124, top: AppSpacing.xs),
                              itemCount: visibleRoots.length,
                              itemBuilder: (context, index) {
                                final category = visibleRoots[index];
                                final active = category.id == selected?.id;
                                return _CategoryRailItem(
                                  category: category,
                                  selected: active,
                                  onTap: () => setState(() => _selectedId = category.id),
                                );
                              },
                            ),
                          ),
                        ),
                        VerticalDivider(width: 1, thickness: 1, color: scheme.outlineVariant.withValues(alpha: .45)),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: controller.reload,
                            child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, 132),
                            children: [
                              if (selected != null) ...[
                                Text(query.isEmpty ? selected.name : lang.t('search'), style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w800)),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              if (visibleChildren.isNotEmpty)
                                LayoutBuilder(builder: (context, constraints) {
                                  final columns = constraints.maxWidth >= 520 ? 4 : constraints.maxWidth >= 310 ? 3 : 2;
                                  return GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: visibleChildren.length,
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: AppSpacing.md,
                                      crossAxisSpacing: AppSpacing.sm,
                                      mainAxisExtent: 150,
                                    ),
                                    itemBuilder: (ctx, i) => _CategoryTile(category: visibleChildren[i], onTap: () => _open(context, visibleChildren[i])),
                                  );
                                })
                              else if (selected != null && query.isEmpty) ...[
                                _CategoryLanding(category: selected, onTap: () => _open(context, selected)),
                                const SizedBox(height: AppSpacing.xl),
                                Text(lang.t('categories'), style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800)),
                                const SizedBox(height: AppSpacing.md),
                                LayoutBuilder(builder: (context, constraints) => GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: roots.length,
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: constraints.maxWidth >= 310 ? 3 : 2,
                                    mainAxisSpacing: AppSpacing.sm,
                                    crossAxisSpacing: AppSpacing.sm,
                                    mainAxisExtent: 135,
                                  ),
                                  itemBuilder: (ctx, index) => _CategoryTile(
                                    category: roots[index],
                                    onTap: () => _open(context, roots[index]),
                                  ),
                                )),
                              ]
                              else if (query.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                                  child: Text(lang.t('no_categories'), style: AppTypography.bodyMedium, textAlign: TextAlign.center),
                                ),
                            ],
                            ),
                          ),
                        ),
                      ]),
            ),
          ]),
        ),
      );
    });
  }
}

class _CategoryRailItem extends StatelessWidget {
  const _CategoryRailItem({required this.category, required this.selected, required this.onTap});
  final CategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true, selected: selected, label: category.name,
      child: Material(
        color: selected ? scheme.primary.withValues(alpha: .09) : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 96),
            decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(width: selected ? 3 : 0, color: scheme.primary))),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              _CategoryImage(category: category, size: 48),
              const SizedBox(height: AppSpacing.xs),
              Text(category.name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(color: selected ? scheme.primary : scheme.onSurface, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});
  final CategoryModel category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true, label: category.name,
      child: Material(
        color: scheme.surface,
        elevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: .10),
        borderRadius: AppRadius.mdRadius,
        child: InkWell(
          borderRadius: AppRadius.mdRadius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(children: [
              Expanded(child: Center(child: _CategoryImage(category: category, size: 90))),
              const SizedBox(height: AppSpacing.xs),
              Text(category.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center, style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface)),
              const SizedBox(height: AppSpacing.sm),
            ]),
          ),
        ),
      ),
    );
  }
}

class _CategoryLanding extends StatelessWidget {
  const _CategoryLanding({required this.category, required this.onTap});
  final CategoryModel category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Material(
        color: scheme.primary.withValues(alpha: .065),
        borderRadius: AppRadius.lgRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl, horizontal: AppSpacing.md),
            child: Column(children: [
              _CategoryImage(category: category, size: 96),
              const SizedBox(height: AppSpacing.lg),
              Text(category.name, textAlign: TextAlign.center, maxLines: 2, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpacing.md),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(lang.t('products'), style: AppTypography.labelMedium.copyWith(color: scheme.primary, fontWeight: FontWeight.w700)),
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.arrow_forward_rounded, color: scheme.primary, size: 18),
              ]),
            ]),
          ),
        ),
      ),
    ]);
  }
}

class _CategoryImage extends StatelessWidget {
  const _CategoryImage({required this.category, required this.size});
  final CategoryModel category;
  final double size;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size, height: size,
      child: category.imageUrl.isNotEmpty
          ? AppCachedImage(imageUrl: category.imageUrl, fit: BoxFit.contain, radius: 0)
          : DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary.withValues(alpha: .08)),
              child: Icon(CategoryIconResolver.resolve(category.name), color: scheme.primary, size: size * .42),
            ),
    );
  }
}
