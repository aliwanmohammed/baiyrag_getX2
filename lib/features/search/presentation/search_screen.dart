import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:kafo_hypermarket/core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/components/app_icon.dart';
import '../../../core/design_system/components/feedback/app_error_state.dart';
import '../../../core/design_system/patterns/app_responsive.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../home/widgets/home_search_bar.dart';
import '../../products/widgets/product_card.dart';
import '../controllers/product_search_controller.dart';
import '../widgets/empty_search.dart';
import '../widgets/recent_searches.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProductSearchController>(
        builder: (_) => _buildGetX0(context));
  }

  Widget _buildGetX0(BuildContext context) {
    final ProductSearchController controller =
        Get.find<ProductSearchController>();

    return Scaffold(
      appBar: AppPageHeader(title: lang.t('search')),
      body: AppConstrainedContent(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: HomeSearchBar(
                enableHero: false,
                readOnly: false,
                autofocus: true,
                controller: controller.controller,
                onChanged: controller.updateQuery,
              ),
            ),
            AnimatedSwitcher(
              duration: Duration(milliseconds: 250),
              child: controller.isLoading
                  ? LinearProgressIndicator(minHeight: 2)
                  : SizedBox(height: 2),
            ),
            Expanded(child: _SearchBody(controller: controller)),
          ],
        ),
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  final ProductSearchController controller;

  const _SearchBody({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.query.isEmpty) {
      return RecentSearches();
    }

    // Do not hide API failures behind the generic "no results" state.
    // This is especially important for diagnosing authentication/backend
    // issues while the search endpoint is being integrated.
    if (!controller.isLoading && controller.error != null) {
      return AppErrorState(
        title: lang.t('search_error'),
        message: controller.error!,
        onRetry: () => controller.search(controller.query),
      );
    }

    if (!controller.isLoading && controller.results.isEmpty) {
      return EmptySearch(query: controller.query);
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              AppIcon(
                Icons.inventory_2_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: AppIconSize.medium,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                lang.t('products_count', {'count': controller.results.length}),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = (constraints.maxWidth / 160).floor();
              if (crossAxisCount < 2) crossAxisCount = 2;

              return GridView.builder(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                physics: BouncingScrollPhysics(),
                itemCount: controller.results.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: .63,
                ),
                itemBuilder: (_, index) {
                  return ProductCard(product: controller.results[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
