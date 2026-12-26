import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_promotions_for_scoped_promotions.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/free_item_card.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FreeItemsCard extends StatelessWidget {
  final List<SupplyCarts> supplyCarts;

  const FreeItemsCard({
    super.key,
    required this.supplyCarts,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();

    return _headContainer(supplyCarts, vm);
  }
}

Widget _headContainer(List<SupplyCarts> supplyCarts, SuppliesViewModel vm) {
  final freeItemsSelectedCount = supplyCarts.fold<int>(
    0,
    (total, cart) =>
        total +
        (cart.supplyCartFreeItems?.fold<int>(
              0,
              (cartTotal, item) => cartTotal + (item.quantity ?? 0),
            ) ??
            0),
  );
  return Container(
    decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              _iconWidget(),
              const SizedBox(width: 10),
              const Text(
                "Your Free Bonus Items",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacer(),
              _selectedCountContainer(freeItemsSelectedCount)
            ],
          ),
        ),
        _freeItemsList(supplyCarts, vm),
      ],
    ),
  );
}

Widget _freeItemsList(List<SupplyCarts> supplyCarts, SuppliesViewModel vm) {
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: supplyCarts.length,
    padding: EdgeInsets.zero,
    itemBuilder: (context, index) {
      final product = supplyCarts[index];

      final promotions =
          vm.getPromotionsForScopedPromotionsData?.supplyPromotions ?? [];
      final appliedPromotionId = product.supplyPromotionId ?? promotions
          .firstWhere(
            (promotion) =>
                promotion.suppliersId == product.supply?.dentalSuppliersId &&
                promotion.isActive == true,
            orElse: () => SupplyPromotions(),
          )
          .id;
      final promotionItem = product.supply?.supplyPromotionItems?.firstWhere(
        (item) =>
            appliedPromotionId != null &&
            (item.promotionId == appliedPromotionId ||
                item.supplyPromotion?.id == appliedPromotionId) &&
            item.supplyPromotion?.isActive == true &&
            item.supplyPromotion?.type == PromotionType.buyXGetYFree.value,
        orElse: () => SupplyPromotionItems(),
      );
      final promotion = promotionItem?.supplyPromotion;
      final isDifferentProductType =
          promotion?.config?.freeSkuType == "Different product";

      if (promotion?.type != PromotionType.buyXGetYFree.value) {
        return const SizedBox.shrink();
      }

      final freePromotionItems = isDifferentProductType
          ? (promotion?.supplyPromotionItems ?? [])
              .where((item) => item.itemRole == 'FREE')
              .toList()
          : (promotion?.supplyPromotionItems ?? [])
              .where((item) =>
                  item.itemRole == 'FREE' &&
                  item.supplyId == promotionItem?.supplyId &&
                  item.supply?.id == promotionItem?.supplyId)
              .toList();
      if (freePromotionItems.isEmpty) {
        return const SizedBox.shrink();
      }

      final quantity = product.quantity ?? 0;
      final tiers = promotion?.config?.tiers ?? [];
      final matchedTier = tiers
          .where((tier) => (tier.buyQty ?? 0) <= quantity)
          .fold<Tiers?>(
              null,
              (best, tier) =>
                  best == null || (tier.buyQty ?? 0) > (best.buyQty ?? 0)
                      ? tier
                      : best);
      final buyQty = (matchedTier?.buyQty as num?)?.toInt() ?? 0;
      final freeQty = (matchedTier?.freeQty as num?)?.toInt() ?? 0;
      final tierFreeQty = (matchedTier?.freeQty as num?)?.toInt() ?? 0;
      final finalFreeQty = buyQty > 0 ? (quantity ~/ buyQty) * tierFreeQty : 0;
      final productId = product.supplyId ?? product.supply?.id ?? "";
      final selectedQty = vm.getTotalFreeItemCountByProductId(productId);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buyCountContainer(
              buyQty, freeQty, quantity, selectedQty, finalFreeQty),
          for (final freePromotionItem in freePromotionItems)
            ...?freePromotionItem.supply?.supplyVariants?.map(
              (variant) => FreeItemCard(
                buyQty: isDifferentProductType ? 0 : quantity,
                variant: variant,
                promotion: freePromotionItem,
                supplyCarts: supplyCarts,
                promotionId: appliedPromotionId ?? "",
                productId: productId,
                supplyVariantId: variant.id ?? "",
                supplyCartId: product.id ?? "",
                freeQty: finalFreeQty,
                selectedQty: selectedQty,
              ),
            ),
          const SizedBox(height: 12),
        ],
      );
    },
  );
}

Widget _iconWidget() {
  return Container(
    height: 36,
    width: 36,
    decoration: BoxDecoration(
      color: AppColors.greenColor.withOpacity(0.15),
      borderRadius: BorderRadius.circular(25),
    ),
    child: Icon(
      Icons.card_giftcard,
      color: AppColors.greenColor,
      size: 20,
    ),
  );
}

Widget _selectedCountContainer(int count) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.greenColor,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text("$count selected",
        style: TextStyles.semiBold(color: AppColors.whiteColor)),
  );
}

Widget _buyCountContainer(
    int buyQty, int freeQty, int paidQty, int selectedQty, int freeItemsQty) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.yellowColor,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("Buy $buyQty get $freeQty free", style: TextStyles.semiBold()),
        Text("Paid $paidQty - selected $selectedQty / $freeItemsQty",
            style: TextStyles.semiBold()),
      ],
    ),
  );
}
