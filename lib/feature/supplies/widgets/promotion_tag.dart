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

  const PromotionTag({
    super.key,
    required this.supplyPromotion,
    required this.quantity,
    required this.type,
    required this.discount,
    required this.addQty,
  });

  @override
  Widget build(BuildContext context) {
    final bool offerEligiable = type == PromotionType.percentageDiscount.value
        ? addQty >= quantity
        : type == PromotionType.fixedAmountDiscount.value
            ? true
            : false;
    final applyTo = supplyPromotion?.config?.applyTo ?? "";
    return Container(
      decoration: BoxDecoration(
        color: offerEligiable ? AppColors.greenColor : AppColors.geryColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              offerEligiable ? Icons.check : Icons.local_offer,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              _getDiscountText(
                  discount, quantity, type, offerEligiable, applyTo),
              style: TextStyles.medium1(color: AppColors.whiteColor),
            ),
          ],
        ),
      ),
    );
  }
}

String _getDiscountText(
    int discount, int quantity, String type, bool applied, String applyTo) {
  if (type == PromotionType.percentageDiscount.value) {
    return "Buy $quantity+ , get $discount% off ${applied ? ",Applied" : ""}";
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return "\$$discount off $applyTo, Applied";
  }
  return "";
}
