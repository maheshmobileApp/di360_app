import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/checkout_response.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';

class SelectedItemCard extends StatelessWidget {
  final SupplyCarts item;
  final bool isSelected;
  final String productId;
  final String productName;
  final String? imageUrl;
  final ValueChanged<bool?>? onChecked;
  final ValueChanged<String>? onMenuSelected;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final bool checkbox;
  final bool menuOptions;
  final bool embedded;
  final Lines? line;
  final ScopedPromotions? scopedPromotions;

  const SelectedItemCard(
      {super.key,
      required this.item,
      required this.isSelected,
      required this.productId,
      required this.productName,
      this.imageUrl,
      this.onChecked,
      this.onMenuSelected,
      this.onIncrease,
      this.onDecrease,
      this.checkbox = true,
      this.menuOptions = true,
      this.embedded = false,
      required this.line,
      required this.scopedPromotions});

  @override
  Widget build(BuildContext context) {
    final total = convertAmount(line?.netCents ?? 0);
    final mainPrice = convertAmount(line?.unitPriceCents ?? 0);
    final price = line?.promotionId == null
        ? convertAmount(line?.unitPriceCents ?? 0)
        : convertAmount((line?.unitPriceCents ?? 0) -
            (line?.itemDiscountCents ?? 0) / (line?.quantity ?? 0));
   

    final cartItem = item;
     final quantity = cartItem?.quantity ?? 0;
    final promotionItem = cartItem.supply?.supplyPromotionItems?.firstWhere(
      (item) => item.supplyPromotion?.isActive == true,
      orElse: () => SupplyPromotionItems(),
    );
    final promotion = promotionItem?.supplyPromotion;
    final type = promotion?.type;

    final content = Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          /// Top Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (checkbox)
                Checkbox(
                  activeColor: AppColors.primaryColor,
                  value: isSelected,
                  onChanged: (value) {
                    onChecked?.call(value);
                  },
                ),

              /// Image
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: NetworkImageWidget(
                  imageUrl: imageUrl ?? "",
                  fit: BoxFit.contain,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(10),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              /// Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.bold2(),
                    ),
                    const SizedBox(height: 6),
                    _textWidget(
                        "Product Id : ", productId == "" ? "N/A" : productId),
                    _textWidget("Price : ", "\$ ${price}",
                        mainPrice: price == mainPrice ? "" : "\$ ${mainPrice}"),
                    _textWidget("Paid QTY : ", quantity.toString()),
                    _textWidget("Total : ", "\$ ${total}"),
                  ],
                ),
              ),
              if (menuOptions)
                PopupMenuButton<String>(
                  color: AppColors.whiteColor,
                  onSelected: onMenuSelected,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: "delete",
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text("Delete"),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),

          __offerTextContainer(promotion, quantity, item, scopedPromotions),
          SizedBox(height: 4,),
           Divider(height: 1),

            /// Bottom Section
            Row(
              children: [
                SizedBox(
                  width: 120,
                  child: QuantityStepper(
                    quantity: quantity,
                    onIncrease: onIncrease,
                    onDecrease: quantity > 1 ? onDecrease : null,
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "Total",
                      style: TextStyles.medium2(
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "AUD ${total}",
                      style: TextStyles.bold3(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );

    if (embedded) return content;

    return Card(
      elevation: 2,
      color: AppColors.whiteColor,
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: content,
    );
  }

  String convertAmount(num value) {
    return (value / 100).toStringAsFixed(2);
  }

  _textWidget(String key, String value, {String mainPrice = ""}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            key,
            style: TextStyles.medium2(
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                textAlign: TextAlign.start,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.bold2(
                  color: AppColors.primaryColor,
                ),
              ),
              if (mainPrice != "")
                Text(
                  mainPrice,
                  maxLines: 2,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.regular1(
                    color: AppColors.black,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget __offerTextContainer(SupplyPromotion? promotion, int addQty,
    SupplyCarts item, ScopedPromotions? scopedPromotions) {
  final offerText = _offerTextForCard(
    promotion,
    addQty,
    item,
    scopedPromotions,
  );
  if (offerText.text.isEmpty) return const SizedBox.shrink();

  final color =
      offerText.isApplied ? AppColors.greenColor : AppColors.primaryColor;
  return Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                border: Border.all(
                  color: color.withOpacity(0.35),
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      offerText.isApplied
                          ? Icons.check_circle_outline
                          : Icons.local_offer_outlined,
                      color: color,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      offerText.text,
                      style: TextStyles.bold2(
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
}

_OfferText _offerTextForCard(SupplyPromotion? promotion, int addQty,
    SupplyCarts item, ScopedPromotions? scopedPromotions) {
  final type = promotion?.type;
  final tiers = promotion?.config?.tiers;
  final supplyId = item.supply?.id;
  final brand = item.supply?.supplyBrandId;
  final category = item.supply?.supplyCategoryId;
  final matchedTier =
      tiers?.where((tier) => (tier.q ?? 0) <= addQty).fold<Tiers?>(
            null,
            (best, tier) =>
                best == null || (tier.q ?? 0) > (best.q ?? 0) ? tier : best,
          );
  final matchedTierBuyXGetY =
      tiers?.where((tier) => (tier.buyQty ?? 0) <= addQty).fold<Tiers?>(
            null,
            (best, tier) =>
                best == null || (tier.buyQty ?? 0) > (best.buyQty ?? 0)
                    ? tier
                    : best,
          );
  final nextTier = tiers?.where((tier) => (tier.q ?? 0) > addQty).fold<Tiers?>(
        null,
        (next, tier) =>
            next == null || (tier.q ?? 0) < (next.q ?? 0) ? tier : next,
      );
  final nextBuyXGetYTier =
      tiers?.where((tier) => (tier.buyQty ?? 0) > addQty).fold<Tiers?>(
            null,
            (next, tier) =>
                next == null || (tier.buyQty ?? 0) < (next.buyQty ?? 0)
                    ? tier
                    : next,
          );
  final fixedAmount = promotion?.config?.amountOff;
  final clearence = promotion?.config?.percentOff;
  final freeItemCount = item.supplyCartFreeItems
          ?.where((freeItem) => freeItem.freeSupplyId == supplyId)
          .fold<int>(
            0,
            (total, freeItem) => total + (freeItem.quantity ?? 0),
          ) ??
      0;
  final scopedType = scopedPromotions?.type;

  if (type == PromotionType.percentageDiscount.value) {
    if (matchedTier != null) {
      return _OfferText("${matchedTier.d} % discount applied",
          isApplied: true);
    }
    if (nextTier != null) {
      final quantityNeeded = (nextTier.q as num).toInt() - addQty;
      return _OfferText("Add $quantityNeeded more to get ${nextTier.d}% off",
          isApplied: false);
    }
    return const _OfferText("", isApplied: false);
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return _OfferText("\$ ${fixedAmount} discount applied", isApplied: true);
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    if (matchedTier != null) {
      return _OfferText("${matchedTier.d} % discount applied",
          isApplied: true);
    }
    if (nextTier != null) {
      final quantityNeeded = (nextTier.q as num).toInt() - addQty;
      return _OfferText("Add $quantityNeeded more to get ${nextTier.d}% off",
          isApplied: false);
    }
    return const _OfferText("", isApplied: false);
  } else if (type == PromotionType.buyXGetYOff.value) {
    if (matchedTierBuyXGetY == null && nextBuyXGetYTier != null) {
      final quantityNeeded = (nextBuyXGetYTier.buyQty as num).toInt() - addQty;
      return _OfferText(
        "Add $quantityNeeded more to get ${nextBuyXGetYTier.discountPct}% off",
        isApplied: false,
      );
    }
    if (matchedTierBuyXGetY == null) {
      return const _OfferText("", isApplied: false);
    }
    return _OfferText(
      "${matchedTierBuyXGetY.discountPct} % off $addQty ${addQty == 1 ? "unit" : "units"}",
      isApplied: true,
    );
  } else if (type == PromotionType.clearanceDiscount.value) {
    return _OfferText("${clearence} % discount applied", isApplied: true);
  } else if (type == PromotionType.buyXGetYFree.value) {
  if (matchedTierBuyXGetY == null && nextBuyXGetYTier != null) {
      final quantityNeeded = (nextBuyXGetYTier.buyQty as num).toInt() - addQty;
      return _OfferText(
        "Buy another $quantityNeeded to get ${nextBuyXGetYTier.freeQty} free",
        isApplied: false,
      );
    }
    return _OfferText(
      "${freeItemCount} free item selected",
      isApplied: freeItemCount > 0,
    );
  } else if (scopedType == PromotionType.brandDiscount.value &&
      brand == scopedPromotions?.brandId) {
    return _OfferText(
      "${scopedPromotions?.config?.percentOff} % discount applied",
      isApplied: true,
    );
  } else if (scopedType == PromotionType.categoryDiscount.value &&
      category == scopedPromotions?.categoryId) {
    return _OfferText(
      "${scopedPromotions?.config?.percentOff} % discount applied",
      isApplied: true,
    );
  }
  return const _OfferText("", isApplied: false);
}

class _OfferText {
  final String text;
  final bool isApplied;

  const _OfferText(this.text, {required this.isApplied});
}
