import 'package:di360_flutter/core/http_service.dart';
import 'package:di360_flutter/feature/my_orders/model/get_all_dental_suppliers_res.dart';
import 'package:di360_flutter/feature/my_orders/model/order_history.dart';
import 'package:di360_flutter/feature/my_orders/model/supplies_orders_res.dart';
import 'package:di360_flutter/feature/my_orders/model/view_order_res.dart';
import 'package:di360_flutter/feature/my_orders/queries/get_all_dental_suppliers_query.dart';
import 'package:di360_flutter/feature/my_orders/queries/supplies_orders_query.dart';
import 'package:di360_flutter/feature/my_orders/queries/view_order_query.dart';
import 'package:di360_flutter/feature/my_orders/repository/my_orders_repository.dart';

class MyOrdersRepoImpl extends MyOrdersRepository {
  final HttpService http = HttpService();

  @override
  Future<SuppliesOrdersData> getSuppliesOrders(variables) async {
    final res = await http.query(suppliesOrdersQuery, variables: variables);
    final result = SuppliesOrdersData.fromJson(res);
    return result;
  }

  @override
  Future<AllDentalSuppliersData> getAllDentalSuppliers() async {
    final res = await http.query(getAllDentalSuppliersQuery);
    final result = AllDentalSuppliersData.fromJson(res);
    return result;
  }

  @override
  Future<ViewOrderData> viewOrder(variables) async {
    final res = await http.query(viewOrderQuery, variables: variables);
    final result = ViewOrderData.fromJson(res);
    return result;
  }

  @override
  Future<OrderHistoryRes> orderHistory(String orderId) async {
    final url =
        "${HttpService.dioUrl}/api/v1/supplies-orders/${orderId}/history";
    final res = await http.get(url);
    final result = OrderHistoryRes.fromJson(res);
    return result;
  }
}
