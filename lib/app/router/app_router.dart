import 'package:kafo_hypermarket/features/admin/presentation/admin_main_screen.dart';
import 'package:flutter/material.dart';
import 'package:kafo_hypermarket/app/localization/lang.dart';
import 'package:kafo_hypermarket/core/design_system/components/feedback/app_empty_state.dart';
import 'package:kafo_hypermarket/core/widgets/app_page_header.dart';
import '../../features/ads/presentation/ads_screen.dart';
import '../../features/ads/presentation/ad_details_screen.dart';
import '../../features/ads/models/ad_model.dart';
import '../../features/points/presentation/points_screen.dart';
import 'package:kafo_hypermarket/features/orders/models/order_model.dart';
import 'package:go_router/go_router.dart';
import '../../features/orders/presentation/order_details_screen.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/address/presentation/address_management_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/products/presentation/category_products_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/delivery/presentation/delivery_main_screen.dart';
import '../../features/info/presentation/static_info_screen.dart';
import '../../features/navigation/presentation/main_navigation_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/orders/presentation/order_success_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/scanner/presentation/barcode_scanner_screen.dart';
import 'route_guards.dart';
import 'app_routes.dart';
// import '../../features/admin/presentation/admin_reports_screen.dart';

import 'app_navigator.dart' show rootNavigatorKey;

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthController authController) => GoRouter(
        navigatorKey: rootNavigatorKey,
        debugLogDiagnostics: false,
        initialLocation: AppRoutes.splash,
        refreshListenable: authController,
        redirect: (context, state) {
          return RouteGuards.redirect(authController, state.matchedLocation);
        },
        routes: [
          GoRoute(path: AppRoutes.splash, builder: (_, __) => SplashScreen()),
          GoRoute(
            path: AppRoutes.onboarding,
            builder: (_, __) => OnboardingScreen(),
          ),
          GoRoute(
            path: AppRoutes.login,
            builder: (_, state) =>
                LoginScreen(redirectTo: state.uri.queryParameters['redirect']),
          ),
          GoRoute(
            path: AppRoutes.register,
            builder: (_, __) => RegisterScreen(),
          ),
          GoRoute(
            path: AppRoutes.home,
            builder: (_, state) {
              final tabStr = state.uri.queryParameters['tab'];
              return MainNavigationScreen(
                initialTab: tabStr != null ? int.tryParse(tabStr) : null,
              );
            },
          ),
          GoRoute(path: AppRoutes.search, builder: (_, __) => SearchScreen()),
          GoRoute(
            path: '${AppRoutes.categories}/:categoryId',
            builder: (_, state) => CategoryProductsScreen(
              categoryId: state.pathParameters['categoryId']!,
              categoryName: state.uri.queryParameters['name'],
            ),
          ),
          GoRoute(path: AppRoutes.orders, builder: (_, __) => OrdersScreen()),
          GoRoute(
            path: AppRoutes.checkout,
            builder: (_, __) => CheckoutScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, __) => NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, __) => ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.addresses,
            builder: (context, state) {
              final fromCheckout = state.extra == true;

              return AddressManagementScreen(fromCheckout: fromCheckout);
            },
          ),
          GoRoute(
            path: AppRoutes.favorites,
            builder: (_, __) => FavoritesScreen(),
          ),
          GoRoute(
            path: AppRoutes.scanner,
            builder: (_, __) => BarcodeScannerScreen(),
          ),
          GoRoute(
            path: AppRoutes.points,
            builder: (_, __) => PointsScreen(),
          ),
          GoRoute(
            path: AppRoutes.ads,
            builder: (_, __) => AdsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adDetails,
            builder: (_, state) {
              final extra = state.extra;
              if (extra is AdModel) {
                return AdDetailsScreen(ad: extra);
              }
              return AdsScreen();
            },
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (_, __) => SettingsScreen(),
          ),
          GoRoute(
            path: AppRoutes.orderSuccess,
            builder: (_, state) {
              final extra = state.extra;
              return OrderSuccessScreen(
                orderNumber: extra is String ? extra : '',
              );
            },
          ),
          GoRoute(
            path: AppRoutes.aboutUs,
            builder: (_, __) => StaticInfoScreen(
              type: InfoPageType.aboutUs,
            ),
          ),
          GoRoute(
            path: AppRoutes.contactUs,
            builder: (_, __) => StaticInfoScreen(
              type: InfoPageType.contactUs,
            ),
          ),
          GoRoute(
            path: AppRoutes.faq,
            builder: (_, __) => StaticInfoScreen(
              type: InfoPageType.faq,
            ),
          ),
          GoRoute(
            path: AppRoutes.privacyPolicy,
            builder: (_, __) => StaticInfoScreen(
              type: InfoPageType.privacyPolicy,
            ),
          ),
          GoRoute(
            path: AppRoutes.termsOfUse,
            builder: (_, __) => Scaffold(
              appBar: AppPageHeader(
                  title: lang.isArabic ? 'شروط الاستخدام' : 'Terms of Use'),
              body: AppEmptyState(
                icon: Icons.article_outlined,
                title: lang.isArabic
                    ? 'شروط الاستخدام غير متاحة حاليًا'
                    : 'Terms are not available yet',
                subtitle: lang.isArabic
                    ? 'سيتم نشر الشروط المعتمدة قبل إطلاق التطبيق.'
                    : 'The approved terms will be published before launch.',
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.deliveryHome,
            builder: (_, __) => DeliveryMainScreen(),
          ),
          GoRoute(
            path: AppRoutes.orderDetails,
            builder: (_, state) {
              final extra = state.extra;
              if (extra is OrderModel) {
                return OrderDetailsScreen(order: extra);
              }
              return OrdersScreen();
            },
          ),
          GoRoute(
            path: AppRoutes.adminProfile,
            builder: (_, __) => const AdminMainScreen(initialIndex: 1),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (_, __) => const AdminMainScreen(),
          ),
        ],
      );
}
