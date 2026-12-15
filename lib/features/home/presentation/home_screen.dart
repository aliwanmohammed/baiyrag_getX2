import 'package:kafo_hypermarket/core/design_system/tokens/app_layout.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_visual_tokens.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/features/ads/controllers/ads_controller.dart';
import 'package:kafo_hypermarket/features/categories/widgets/categories_pinned.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import 'package:kafo_hypermarket/core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/components/app_button.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/components/feedback/app_empty_state.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/components/feedback/app_loading.dart';
import '../../../core/design_system/patterns/app_responsive.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_banner.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../../products/widgets/products_grid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _refreshHome() => Get.find<HomeController>().refreshHome();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdsController>(builder: (_) => _buildGetX0(context));
  }

  Widget _buildGetX0(BuildContext context) {
    final adsController = Get.find<AdsController>();
    final hasAds = adsController.ads.isNotEmpty;
    final statusBarH = MediaQuery.of(context).padding.top;
    final surface = Theme.of(context).colorScheme.surface;

    // The banner is part of the same scrollable surface now.  This is
    // important: horizontal swipes/taps on the banner must reach PageView,
    // while the white sheet can naturally glide over it during vertical scroll.
    final bannerHeight = statusBarH + 255.0;
    const overlapAmount = 20.0;
    final sheetTop = hasAds ? bannerHeight - overlapAmount : statusBarH + 80.0;

    return Scaffold(
      backgroundColor: surface,
      body: AppConstrainedContent(
        addHorizontalPadding: false,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.depth == 0 &&
                notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 500) {
              final controller = Get.find<HomeController>();
              if (controller.hasNextPage && !controller.isFetchingMore) {
                controller.loadMore();
              }
            }
            return false;
          },
          child: RefreshIndicator(
            displacement: 50,
            onRefresh: _refreshHome,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                if (hasAds)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: sheetTop,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: double.infinity,
                          height: bannerHeight,
                          child: const HomeBanner(),
                        ),
                      ),
                    ),
                  )
                else
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: sheetTop,
                      child: SafeArea(
                        // Only the top (status bar) inset is already part of
                        // `sheetTop`. Keeping the bottom inset here stole ~24dp
                        // and made the greeting overflow (log: max height 40).
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            8,
                            AppSpacing.lg,
                            8,
                          ),
                          child: const HomeHeader(isOverlay: false),
                        ),
                      ),
                    ),
                  ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _HomeStickyHeaderDelegate(
                    height: _HomeStickyHeaderDelegate.totalHeight,
                  ),
                ),
                const _HomeContentSliver(),
                // Scrollable end clearance: floating navigation overlays the page,
                // without a separate painted layer beneath it.
                const SliverToBoxAdapter(child: SizedBox(height: AppLayout.floatingNavClearance)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeContentSliver extends StatelessWidget {
  const _HomeContentSliver();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) => _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, HomeController controller) {
    final surface = Theme.of(context).colorScheme.surface;

    if (controller.state == HomeLoadState.loading ||
        controller.state == HomeLoadState.initial) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ColoredBox(
          color: surface,
          child: AppLoading.fullPage(message: lang.t('loading_products')),
        ),
      );
    }

    if (controller.state == HomeLoadState.error &&
        controller.products.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ColoredBox(
          color: surface,
          child: AppErrorState(
            title: lang.t('products_load_error_title'),
            message: controller.error ?? lang.t('network_retry'),
            onRetry: () => controller.loadProducts(),
          ),
        ),
      );
    }

    if (controller.state == HomeLoadState.empty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ColoredBox(
          color: surface,
          child: AppEmptyState(
            icon: Icons.inventory_2_outlined,
            title: lang.t('no_products'),
            subtitle: lang.t('products_coming_soon'),
          ),
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        if (controller.state == HomeLoadState.error)
          SliverToBoxAdapter(
            child: Container(
              color: AppMaterialColors.orangeShade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  AppIcon(
                    Icons.warning_amber_rounded,
                    color: AppMaterialColors.orange,
                    size: AppIconSize.small,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lang.t('products_refresh_stale'),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppMaterialColors.orange,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 70,
                    child: AppButton(
                      variant: AppButtonVariant.text,
                      size: AppButtonSize.small,
                      text: lang.t('refresh'),
                      onPressed: controller.reload,
                    ),
                  ),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppVisualRadii.n20)),
            child: ColoredBox(
              // White product sheet prevents the banner from showing through
              // the side gutters while scrolling.
              color: surface,
              child: Padding(
                padding:
                    EdgeInsets.fromLTRB(6, AppSpacing.sm, 6, AppSpacing.xxl),
                child: ProductsGrid(
                  products: controller.products,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                ),
              ),
            ),
          ),
        ),
        if (controller.isFetchingMore)
          SliverToBoxAdapter(
            child: ColoredBox(
              color: surface,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: AppLoading(size: 28),
                  ),
                ),
              ),
            ),
          ),
        if (!controller.hasNextPage && controller.products.isNotEmpty)
          SliverToBoxAdapter(
            child: ColoredBox(
              color: surface,
              child: SizedBox(height: AppSpacing.xl),
            ),
          ),
      ],
    );
  }
}

class _HomeStickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  static const double searchHeight = 72;
  static const double categoriesHeight = 78;
  static const double totalHeight = searchHeight + categoriesHeight;

  final double height;

  const _HomeStickyHeaderDelegate({required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final surface = Theme.of(context).colorScheme.surface;

    return Material(
      color: AppMaterialColors.transparent,
      elevation: overlapsContent ? 2 : 0,
      shadowColor: AppMaterialColors.black.withValues(alpha: .08),
      clipBehavior: Clip.none,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppVisualRadii.n20),
            topRight: const Radius.circular(AppVisualRadii.n20),
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: searchHeight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: HomeSearchBar(
                  enableHero: true,
                  hint: lang.t('search_product_hint'),
                ),
              ),
            ),
            const SizedBox(
              height: categoriesHeight,
              child: CategoriesPinned(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HomeStickyHeaderDelegate oldDelegate) =>
      oldDelegate.height != height;
}
