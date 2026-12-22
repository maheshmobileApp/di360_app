import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/image_const.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/feature/supplies/model/product_model.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/product_card.dart';
import 'package:di360_flutter/feature/supplies/view/product_filter_result_widget.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class SuppliesMarketplaceView extends StatefulWidget {
  const SuppliesMarketplaceView({super.key});

  @override
  State<SuppliesMarketplaceView> createState() =>
      _SuppliesMarketplaceViewState();
}

class _SuppliesMarketplaceViewState extends State<SuppliesMarketplaceView> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SuppliesViewModel>().getSuppliers(context);
    });

    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      context.read<SuppliesViewModel>().getSuppliers(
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
    final vm = context.watch<SuppliesViewModel>();

    final supplies = vm.supplyData?.supplies ?? [];
    final getAllPromotions =
        vm.getPromotionsForScopedPromotionsData?.supplyPromotions ?? [];

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
          backgroundColor: AppColors.whiteColor,
          leading: IconButton(
              onPressed: () {
                navigationService.pushNamedAndRemoveUntil(RouteList.dashBoard);
              },
              icon: Icon(Icons.arrow_back_ios)),
          actions: [
            GestureDetector(
              onTap: () async {
                await vm.getSupplyBrands(context);
                await vm.getSupplyCategories(context);
                await vm.getDentalSupplers(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductFilterScreen(
                      onApply: (result) {},
                    ),
                  ),
                );
              },
              child:
                  SvgPicture.asset(ImageConst.filter, color: AppColors.black),
            ),
            if (vm.isFilterApplied)
              GestureDetector(
                  onTap: () async {
                    await vm.resetFilters();
                    vm.getSuppliers(context);
                  },
                  child: Icon(Icons.close, color: AppColors.black)),
            IconButton(
              onPressed: () async {
                await vm.getSuppliesCart(context);
                vm.clearSelectedSuppliersAndProducts();
                navigationService.navigateTo(RouteList.suppliesCartView);
              },
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart),
                  Positioned(
                    right: -6,
                    top: -6,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: AppColors.primaryColor,
                      child: Text(
                        '${vm.suppliesCartData?.supplyCarts?.length ?? 0}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
          title: Text(
            "All Products",
            style: TextStyles.bold3(),
          )),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: GridView.builder(
          controller: scrollController,
          itemCount: supplies.length + (vm.isLoadingMore ? 1 : 0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.60,
          ),
          itemBuilder: (context, index) {
            if (index == supplies.length) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final supply = supplies[index];

            return ProductCard(
                supply: supply,
                promotion: supply.supplyPromotionItems ?? [],
                getAllPromotions: getAllPromotions,
                variantIds:
                    supply.supplyVariants?.map((a) => a.id).toList() ?? [],
                product: Product(
                  id: supply.id ?? "",
                  image: supply.image?.firstOrNull?.url ?? "",
                  name: supply.name ?? "",
                  brand: supply.dentalSupplier?.businessName ?? "",
                  price: supply.priceType == "exclusive"
                      ? supply.supplyVariants?.firstOrNull?.calaculatedPrice
                              ?.toStringAsFixed(2) ??
                          ""
                      : supply.supplyVariants?.firstOrNull?.sellingPrice
                              ?.toStringAsFixed(2) ??
                          "",
                  inStock:
                      (supply.supplyVariants?.firstOrNull?.availableStock ??
                              0) >
                          0,
                  lowStock:
                      (supply.supplyVariants?.firstOrNull?.availableStock ??
                              0) <
                          (supply.minStock ?? 0),
                  quantity: vm.getQuantity(supply.id ?? ""),
                  isSpotOn: true,
                  supplyBrand: supply.supplyBrand?.name ?? "",
                ),
                viewOption: (supply.supplyVariants?.length ?? 0) > 1,
                onFavorite: () {
                  vm.checkFavouriteKey(supply.id ?? "")
                      ? vm.deleteFavourites(supply.id ?? "",
                          supply.supplyVariants?.first.id ?? "", context)
                      : vm.addFavourites(supply.id ?? "",
                          supply.supplyVariants?.first.id ?? "", context);
                },
                isFavourited: vm.checkFavouriteKey(supply.id ?? ""),
                onIncrease: () async {
                  await vm.getSuppliesCart(context);

                  final cartItem = vm.getCartItemBySupplyId(supply.id ?? "");
                  final itemCount = cartItem?.quantity ?? 0;
                  final stock =
                      supply.supplyVariants?.firstOrNull?.availableStock ?? 0;
                  final addQty = vm.getQuantity(supply.id ?? "");
                  if (itemCount + addQty < stock) {
                    vm.increaseQuantity(supply.id ?? "");
                  } else {
                    scaffoldMessenger("No stock available");
                  }
                },
                onDecrease: () {
                  vm.decreaseQuantity(supply.id ?? "");
                },
                onAddToCart: () async {
                  final supplyId = supply.id ?? "";
                  final variantId =
                      supply.supplyVariants?.firstOrNull?.id ?? "";
                  final quantity = vm.getQuantity(supplyId);
                  await vm.getSuppliesCart(context);

                  final cartItem = vm.getCartItemBySupplyId(supplyId);

                  await vm.getSuppliesDetails(context, supplyId);
                  final promotionId = vm.resolvePromotionId(
                    variantId,
                    vm.suppliesDetailsData,
                    vm.scopedPromotions,
                  );

                  if (cartItem != null) {
                    await vm.increaseQuantityById(
                      context,
                      cartItem.id ?? "",
                      quantity,
                    );
                    if (promotionId != null &&
                        promotionId != cartItem.supplyPromotionId) {
                      await vm.applyPromotion(cartItem.id ?? "", promotionId);
                    }
                  } else {
                    await vm.addToCart(
                      context,
                      supplyId,
                      variantId,
                      quantity,
                      promotionId: promotionId,
                    );
                  }

                  scaffoldMessenger("Added to cart successfully");

                  vm.resetQuantity(supplyId);
                  vm.getSuppliesCart(context);
                },
                onDetailView: () async {
                  print(
                      "Navigating to details view for supply ID: ${supply.id}");
                  await vm.getSuppliesCart(context);
                  await vm.getSuppliesDetails(context, supply.id ?? "");
                  (supply.supplyVariants?.length ?? 0) > 1
                      ? navigationService
                          .navigateTo(RouteList.suppliesViewOptionsDetailsView)
                      : navigationService
                          .navigateTo(RouteList.suppliesDetailsView);
                });
          },
        ),
      ),
    );
  }
}
