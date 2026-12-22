import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/image_const.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/feature/my_orders/view_model/my_orders_view_model.dart';
import 'package:di360_flutter/feature/orders/view_model/orders_view_model.dart';
import 'package:di360_flutter/feature/orders/widgets/order_card.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/widgets/app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<OrdersViewModel>();
      if (vm.suppliesOrdersData == null) {
        vm.getIPSuppliesOrders(context);
      }
    });
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      context.read<OrdersViewModel>().getIPSuppliesOrders(
            context,
            isLoadMore: true,
          );
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrdersViewModel>();
    final myOrdersvm = context.watch<MyOrdersViewModel>();
    final orders = vm.suppliesOrdersData?.suppliesOrders ?? [];

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBarWidget(
          title: "Orders",
          notification: false,
          logo: false,
          searchWidget: false,
          filterWidget: Row(
            children: [
              GestureDetector(
                onTap: () async {
                  navigationService.navigateTo(RouteList.orderFilterView);
                },
                child:
                    SvgPicture.asset(ImageConst.filter, color: AppColors.black),
              ),
              if (vm.isFilterApplied)
                GestureDetector(
                    onTap: () async {
                      await vm.clearFilters();
                      vm.getIPSuppliesOrders(context);
                    },
                    child: Icon(Icons.close, color: AppColors.black))
            ],
          )),
      body: orders.isEmpty
          ? Center(
              child: vm.isLoading
                  ? const CircularProgressIndicator()
                  : Text("No Orders"),
            )
          : ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(8),
              itemCount: orders.length + (vm.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == orders.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final item = orders[index];
                return OrderCard(
                  item: item,
                  onMenuSelected: (value) async {
                    switch (value) {
                      case "view":
                        await vm.viewOrderDetail(context, item.id ?? "");
                        await myOrdersvm.orderHistory(context, item.id ?? "");
                        navigationService
                            .navigateTo(RouteList.supplierOrderDetailView);
                        break;
                    }
                  },
                );
              },
            ),
    );
  }
}
