import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FreeItemCard extends StatelessWidget {
  final SupplyVariants variant;
  final SupplyPromotionItemsTwo? promotion;
  final List<SupplyCarts> supplyCarts;
  final String promotionId;
  final String productId;
  final String supplyVariantId;
  final String supplyCartId;
  final int freeQty;
  final int selectedQty;
  final int buyQty;

  const FreeItemCard(
      {super.key,
      required this.variant,
      required this.promotion,
      required this.supplyCarts,
      required this.promotionId,
      required this.productId,
      required this.supplyVariantId,
      required this.supplyCartId,
      required this.freeQty,
      required this.selectedQty,
      required this.buyQty});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
    final freeSupplyId = promotion?.supplyId ?? promotion?.supply?.id ?? '';
    final freeVariantId =
        supplyVariantId.isNotEmpty ? supplyVariantId : variant.id ?? '';
    final freeVariantCount = supplyCarts
        .where((cart) => cart.id == supplyCartId)
        .expand((cart) => cart.supplyCartFreeItems ?? <SupplyCartFreeItems>[])
        .where((item) => item.freeSupplyVariantId == freeVariantId)
        .fold<int>(0, (total, item) => total + (item.quantity ?? 0));
    vm.restoreFreeItemVariantSelection(
      variantId: freeVariantId,
      productId: productId,
      supplyId: freeSupplyId,
      supplyCartId: supplyCartId,
      quantity: freeVariantCount,
    );
    final selectedCount = vm.getFreeItemCount(freeVariantId, productId);
    final stock = variant.availableStock ?? 0;
    final availableStock = (stock - buyQty) < 0 ? 0 : (stock - buyQty);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: NetworkImageWidget(
                imageUrl: variant.image ??
                    promotion?.supply?.image?.firstOrNull?.url ??
                    '',
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promotion?.supply?.name ?? 'Free item',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.bold2(),
                ),
                const SizedBox(height: 4),
                Text(
                  'Variant: ${variant.title?.trim().isNotEmpty == true ? variant.title : 'Standard'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.medium1(color: AppColors.geryColor),
                ),
                const SizedBox(height: 4),
                Text(
                  '$availableStock available for free',
                  style: TextStyles.medium1(color: AppColors.primaryColor),
                ),
                Text(
                  'SKU: ${variant.skuCode?.trim().isNotEmpty == true ? variant.skuCode : 'N/A'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.medium1(color: AppColors.geryColor),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    QuantityStepper(
                      width: 112,
                      height: 36,
                      quantity: selectedCount,
                      onIncrease: selectedQty < freeQty &&
                              selectedCount < availableStock
                          ? () => vm.increaseFreeItemCount(
                                freeVariantId,
                                productId,
                                supplyId: freeSupplyId,
                                supplyVariantId: freeVariantId,
                                supplyCartId: supplyCartId,
                              )
                          : null,
                      onDecrease: selectedCount > 0
                          ? () => vm.decreaseFreeItemCount(
                                freeVariantId,
                                productId,
                                supplyId: freeSupplyId,
                                supplyVariantId: freeVariantId,
                                supplyCartId: supplyCartId,
                              )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    if (vm.hasUnsavedFreeItemChanges(supplyCartId))
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: IconButton(
                          tooltip: 'Save free item selection',
                          onPressed: () => vm.syncProductFreeItems(
                            supplyCartId,
                            promotionId,
                            context,
                          ),
                          icon: const Icon(Icons.save_outlined),
                          color: AppColors.whiteColor,
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 36,
                          ),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                  ],
                ),
                if (vm.hasUnsavedFreeItemChanges(supplyCartId))
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          "Unsaved changes",
                          style: TextStyles.medium2(),
                        ),
                      )
                    ],
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        (freeQty == selectedCount)
                            ? "Free selection complete"
                            : availableStock == 0
                                ? "No free stock available"
                                : "You can still choose ${freeQty - selectedCount}  more free items",
                        style: TextStyles.medium2(
                            color: (freeQty == selectedCount)
                                ? AppColors.redColor
                                : availableStock == 0
                                    ? AppColors.redColor
                                    : AppColors.greenColor),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
