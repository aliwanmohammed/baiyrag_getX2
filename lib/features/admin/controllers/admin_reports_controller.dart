import 'package:get/get.dart';

import '../../../core/services/session_events.dart';
import '../domain/repositories/admin_reports_repository.dart';
import '../models/admin_reports_model.dart';

class AdminReportsController extends GetxController {
  final AdminReportsRepository repository;

  AdminReportsController(this.repository);

  @override
  void onInit() {
    super.onInit();
    SessionEvents.addUserDataClearedListener(clearUserData);
  }

  @override
  void onClose() {
    SessionEvents.removeUserDataClearedListener(clearUserData);
    super.onClose();
  }

  /// Drops the signed-out admin's report data.
  void clearUserData() {
    isLoading = false;
    error = null;
    sales = null;
    customers = null;
    products = null;
    orders = null;
    locations = null;
    drivers = [];
    from = null;
    to = null;
    update();
  }

  bool isLoading = false;
  String? error;

  SalesReport? sales;
  CustomersReport? customers;
  ProductsReport? products;
  OrdersReport? orders;
  LocationsReport? locations;

  List<DeliveryDriverReport> drivers = [];

  String? from;
  String? to;

  Future<void> loadReports({
    String? fromDate,
    String? toDate,
  }) async {
    from = fromDate;
    to = toDate;

    isLoading = true;
    error = null;
    update();

    try {
      final results = await Future.wait([
        repository.getSales(
          from: from,
          to: to,
        ),
        repository.getCustomers(),
        repository.getProducts(),
        repository.getOrders(
          from: from,
          to: to,
        ),
        repository.getDeliveryDrivers(
          from: from,
          to: to,
        ),
        repository.getLocations(),
      ]);

      sales = results[0] as SalesReport;
      customers = results[1] as CustomersReport;
      products = results[2] as ProductsReport;
      orders = results[3] as OrdersReport;
      drivers = results[4] as List<DeliveryDriverReport>;
      locations = results[5] as LocationsReport;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<DeliveryDriverDetailsReport?> loadDriverDetails(
    int id,
  ) async {
    try {
      return await repository.getDeliveryDriver(
        id,
        from: from,
        to: to,
      );
    } catch (e) {
      error = e.toString();
      update();
      return null;
    }
  }

  Future<void> reload() {
    return loadReports(
      fromDate: from,
      toDate: to,
    );
  }
}
