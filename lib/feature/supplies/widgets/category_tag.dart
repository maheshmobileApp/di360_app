import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';

class CategoryTag extends StatelessWidget {
  final ScopedPromotions validScopedPromotion;
  final bool offerEligiableStatus;

  const CategoryTag({
    super.key,
    required this.validScopedPromotion,
    this.offerEligiableStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    final offerEligiable = offerEligiableStatus;
    final discount = validScopedPromotion.config?.percentOff ?? 0;
    final type = validScopedPromotion.type == PromotionType.categoryDiscount.value
        ? "Category"
        : "Brand";

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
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
                      "$type Discount - $discount off | Applied",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.medium1(color: AppColors.whiteColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _getDiscountText(int discount, int quantity, String type, bool applied,
    String applyTo, List<Tiers> tiers) {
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
  }
  return false;
}
