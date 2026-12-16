import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/checkout_response.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/free_item_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FreeItemsCard extends StatelessWidget {
  final List<SupplyCarts> supplyCarts;
  final List<Lines>? lines;

  const FreeItemsCard({
    super.key,
    required this.supplyCarts,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();

    return _headContainer(supplyCarts, lines, vm);
  }
}

Widget _headContainer(
    List<SupplyCarts> supplyCarts, List<Lines>? lines, SuppliesViewModel vm) {
  final freeItemsSelectedCount = supplyCarts.fold<int>(
    0,
    (total, item) =>
        total + (item.supplyCartFreeItems?.firstOrNull?.quantity ?? 0),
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
        _freeItemsList(supplyCarts, lines, vm),
      ],
    ),
  );
}

Widget _freeItemsList(
    List<SupplyCarts> supplyCarts, List<Lines>? lines, SuppliesViewModel vm) {
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: supplyCarts.length,
    padding: EdgeInsets.zero,
    itemBuilder: (context, index) {
      final product = supplyCarts[index];

      final matchingLines = lines
              ?.where((line) =>
                  line.supplyId == product.supplyId && line.isFree == false)
              .toList() ??
          [];

      if (matchingLines.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: matchingLines.map((line) {
          final promotionItem =
              product.supply?.supplyPromotionItems?.firstWhere(
            (a) =>
                a.supplyId == line.supplyId &&
                a.supplyPromotion?.isActive == true &&
                a.itemRole == "FREE",
            orElse: () => SupplyPromotionItems(),
          );

          final freePromotionItem = promotionItem
              ?.supplyPromotion?.supplyPromotionItems
              ?.firstWhere((item) => item.supplyId == promotionItem.supplyId);

          final freeItems = freePromotionItem?.supply?.supplyVariants;

          if (freeItems?.isEmpty == true) {
            return const SizedBox.shrink();
          }

          final quantity = product.quantity ?? 0;
          final tiers = promotionItem?.supplyPromotion?.config?.tiers;
          final matchedTier = tiers
              ?.where((t) => (t.buyQty ?? 0) <= quantity)
              .fold<Tiers?>(
                  null,
                  (best, t) =>
                      best == null || (t.buyQty ?? 0) > (best.buyQty ?? 0)
                          ? t
                          : best);
          final buyQty = matchedTier?.buyQty;
          final freeQty = matchedTier?.freeQty;
          final selectedQty =
              vm.getTotalFreeItemCountByProductId(product.supply?.id ?? "");

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buyCountContainer(
                  buyQty, freeQty, quantity, selectedQty, freeQty),
              ...?freeItems?.map(
                (item) => FreeItemCard(
                    variant: item,
                    promotion: freePromotionItem,
                    supplyCarts: supplyCarts,
                    promotionId: line.promotionId ?? "",
                    productId: product.supply?.id ?? "",
                    supplyVariantId:
                        product.supply?.supplyVariants?.firstOrNull?.id ?? "",
                    supplyCartId: product.id ?? "",
                    freeQty: freeQty,
                    selectedQty: selectedQty),
              ),
              const SizedBox(height: 12),
            ],
          );
        }).toList(),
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
