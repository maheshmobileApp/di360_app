import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';

class PromotionTag extends StatelessWidget {
  final SupplyPromotion? supplyPromotion;
  final int discount;
  final int quantity;
  final String type;
  final int addQty;
  final Tiers? nextTier;

  const PromotionTag({
    super.key,
    required this.supplyPromotion,
    required this.quantity,
    required this.type,
    required this.discount,
    required this.addQty,
    this.nextTier,
  });

  @override
  Widget build(BuildContext context) {
    final bool offerEligiable = _offerEligiable(type, addQty, quantity);
    final applyTo = supplyPromotion?.config?.applyTo ?? "";
    final tiers = supplyPromotion?.config?.tiers ?? [];
    final isThisBuyXGetYOff = type == PromotionType.buyXGetYOff.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Current applied tier tag
        Container(
          decoration: BoxDecoration(
            color: offerEligiable ? AppColors.greenColor : AppColors.geryColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  offerEligiable ? Icons.check : Icons.local_offer,
                  color: Colors.white,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    _getDiscountText(discount, quantity, type, offerEligiable,
                        applyTo, tiers, addQty),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.medium1(color: AppColors.whiteColor),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Next tier hint
        if (nextTier != null && type != PromotionType.buyXGetYFree.value) ...[
          const SizedBox(height: 4),
          Text(
            "Add ${(isThisBuyXGetYOff ? nextTier?.buyQty ?? 0 : nextTier?.q ?? 0) - addQty} more for ${isThisBuyXGetYOff ? nextTier?.discountPct ?? 0 : nextTier?.d ?? 0}% off",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyles.medium1(color: AppColors.primaryColor),
          ),
        ],
        // All tiers summary (only when multiple tiers)
        if (tiers.length > 1 && type != PromotionType.buyXGetYFree.value) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: tiers.map((tier) {
              final isActive = addQty >=
                  (isThisBuyXGetYOff ? tier.buyQty ?? 0 : tier.q ?? 0);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.greenColor.withOpacity(0.15)
                      : AppColors.geryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color:
                        isActive ? AppColors.greenColor : AppColors.geryColor,
                  ),
                ),
                child: Text(
                  "${isThisBuyXGetYOff ? tier.buyQty ?? 0 : tier.q ?? 0}+ → ${isThisBuyXGetYOff ? tier.discountPct ?? 0 : tier.d ?? 0}% off",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.medium1(
                      color: isActive
                          ? AppColors.greenColor
                          : AppColors.geryColor),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

String _getDiscountText(int discount, int quantity, String type, bool applied,
    String applyTo, List<Tiers> tiers, int addQty) {
  // When not yet applied, show the lowest tier as the entry-level unlock hint
  final lowestTier = tiers.isNotEmpty
      ? tiers.reduce((a, b) => (a.q ?? 0) < (b.q ?? 0) ? a : b)
      : null;
  final lowestTierBuyXGetY = tiers.isNotEmpty
      ? tiers.reduce((a, b) => (a.buyQty ?? 0) < (b.buyQty ?? 0) ? a : b)
      : null;
  final finalTier = (PromotionType.buyXGetYOff.value == type)
      ? lowestTierBuyXGetY
      : lowestTier;
  final hintQty = (PromotionType.buyXGetYOff.value == type)
      ? finalTier?.buyQty
      : finalTier?.q ?? quantity;
  final hintDiscount = (PromotionType.buyXGetYOff.value == type)
      ? finalTier?.discountPct
      : finalTier?.d ?? discount;

  final matchedBuyXGetYFreeTier =
      tiers.where((tier) => (tier.buyQty ?? 0) <= addQty).fold<Tiers?>(
            null,
            (best, tier) =>
                best == null || (tier.buyQty ?? 0) > (best.buyQty ?? 0)
                    ? tier
                    : best,
          );
  final lowestBuyXGetYFreeTier = tiers.isNotEmpty
      ? tiers.reduce((a, b) => (a.buyQty ?? 0) < (b.buyQty ?? 0) ? a : b)
      : null;
  final buyXGetYFreeTier = matchedBuyXGetYFreeTier ?? lowestBuyXGetYFreeTier;
  final x = buyXGetYFreeTier?.buyQty ?? 1;
  final y = buyXGetYFreeTier?.freeQty ?? 2;

  if (type == PromotionType.percentageDiscount.value ||
      type == PromotionType.bulkAndVolumeDiscount.value) {
    return applied
        ? "$discount% off applied"
        : "Buy $hintQty+ get $hintDiscount% off";
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return "\$$discount off $applyTo, Applied";
  } else if (type == PromotionType.buyXGetYOff.value) {
    return applied
        ? "$discount% off applied"
        : "Buy $hintQty+ get $hintDiscount% off";
  } else if (type == PromotionType.clearanceDiscount.value) {
    return "Clearence - $discount% off";
  } else if (type == PromotionType.buyXGetYFree.value) {
    return "Buy $x get $y Free";
  }
  return "";
}

bool _offerEligiable(String type, int addQty, int quantity) {
  if (type == PromotionType.percentageDiscount.value) {
    return addQty >= quantity;
  }
  if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return addQty >= quantity;
  }
  if (type == PromotionType.fixedAmountDiscount.value) {
    return true;
  } else if (type == PromotionType.buyXGetYOff.value) {
    return addQty >= quantity;
  } else if (type == PromotionType.clearanceDiscount.value) {
    return true;
  } else if (type == PromotionType.buyXGetYFree.value) {
    return addQty >= quantity;
  }
  return false;
}
