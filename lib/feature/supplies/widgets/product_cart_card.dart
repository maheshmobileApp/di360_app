import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/category_tag.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies/widgets/promotion_tag.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductCartCard extends StatelessWidget {
  final SupplyCarts item;
  final bool isSelected;
  final String productId;
  final String productName;
  final int quantity;
  final String? imageUrl;
  final List<ScopedPromotions>? scopedPromotions;

  final ValueChanged<bool?>? onChecked;
  final ValueChanged<String>? onMenuSelected;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final bool checkbox;
  final bool menuOptions;

  const ProductCartCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.productId,
    required this.productName,
    required this.quantity,
    this.imageUrl,
    this.scopedPromotions,
    this.onChecked,
    this.onMenuSelected,
    this.onIncrease,
    this.onDecrease,
    this.checkbox = true,
    this.menuOptions = true,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();

    final supplyPromotionId = item.supplyPromotionId ?? "";
    final suppliesDetails = item.supply;
    final variant = item.supplyVariant;
    final priceType = suppliesDetails?.priceType ?? "";
    final rawPrice = priceType == "exclusive"
        ? variant?.calaculatedPrice
        : variant?.sellingPrice;
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    final totalQty = item.quantity ?? 0;
    final appliedPromotionId = item.supplyPromotionId;

    // Resolve applied promotion directly from supplyPromotionId
    final supplyPromotion = appliedPromotionId != null
        ? suppliesDetails?.supplyPromotionItems
            ?.firstWhere(
              (p) => p.supplyPromotion?.id == appliedPromotionId,
              orElse: () => SupplyPromotionItems(),
            )
            .supplyPromotion
        : null;

    // Scoped promotion — matched by supplyPromotionId against scopedPromotions list
    final activeScopedList = (scopedPromotions ?? [])
        .where((sp) =>
            sp.isActive == true &&
            sp.suppliersId == suppliesDetails?.dentalSuppliersId &&
            (sp.categoryId == suppliesDetails?.supplyCategoryId ||
                sp.brandId == suppliesDetails?.supplyBrandId))
        .toList();
    final activeScoped = appliedPromotionId != null
        ? activeScopedList
            .where((sp) => sp.id == appliedPromotionId)
            .firstOrNull
        : activeScopedList.firstOrNull;

    final type = supplyPromotion?.type ?? "";
    final tiers = supplyPromotion?.config?.tiers ?? [];
    final matchedTier = tiers.where((t) => (t.q ?? 0) <= totalQty).fold<Tiers?>(
        null,
        (best, t) => best == null || (t.q ?? 0) > (best.q ?? 0) ? t : best);
    final matchedTierBuyXGetYPer = tiers
        .where((t) => (t.buyQty ?? 0) <= totalQty)
        .fold<Tiers?>(
            null,
            (best, t) => best == null || (t.buyQty ?? 0) > (best.buyQty ?? 0)
                ? t
                : best);
    final finalTier = type == PromotionType.buyXGetYOff.value
        ? matchedTierBuyXGetYPer
        : matchedTier;

    final int supplyDiscount = _discount(type, finalTier, supplyPromotion);
    final bool offerEligiable =
        _offerEligiable(type, finalTier, activeScoped, suppliesDetails);
    final double offerPrice =
        _offerPrice(type, price, supplyDiscount, activeScoped);
    final total = offerEligiable ? (offerPrice * totalQty) : (price * totalQty);
    //vm.addTotalSelectedCartAmount(total);

    final int quantityTag = type == PromotionType.buyXGetYOff.value
        ? finalTier?.buyQty ?? (tiers.firstOrNull?.buyQty ?? 0)
        : finalTier?.q ?? (tiers.firstOrNull?.q ?? 0);

    return Card(
      elevation: 2,
      color: AppColors.whiteColor,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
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
                    onChanged: (value) => onChecked?.call(value),
                  ),

                /// Image
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: NetworkImageWidget(
                    imageUrl: imageUrl ?? "",
                    fit: BoxFit.contain,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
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
                      Text(
                        "Product ID :  ${productId != "" ? productId : "n/A"}",
                        style: TextStyles.medium2(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Price : \$ ${offerEligiable ? offerPrice.toStringAsFixed(2) : price.toStringAsFixed(2)}",
                        style: TextStyles.medium2(color: Colors.green),
                      ),
                      if (offerEligiable)
                        Text(
                          "\$ ${price.toStringAsFixed(2)}",
                          style: TextStyles.regular1(
                            color: AppColors.primaryColor,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ),
                if (menuOptions)
                  PopupMenuButton<String>(
                    color: AppColors.whiteColor,
                    onSelected: onMenuSelected,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: "wishlist",
                        child: Row(
                          children: [
                            Icon(Icons.favorite_border),
                            SizedBox(width: 10),
                            Text("Move to Wishlist"),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: "delete",
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red),
                            SizedBox(width: 10),
                            Text("Delete"),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1),
            ),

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
                    Text("Total",
                        style: TextStyles.medium2(color: Colors.grey)),
                    Text(
                      "\$ ${total.toStringAsFixed(2)}",
                      style: TextStyles.bold3(color: AppColors.primaryColor),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

bool _offerEligiable(String type, Tiers? matchedTier, ScopedPromotions? scoped,
    Supply? suppliesDetails) {
  if (scoped?.isActive == true &&
      (suppliesDetails?.supplyCategoryId == scoped?.categoryId ||
          suppliesDetails?.supplyBrandId == scoped?.brandId)) return true;
  if (type == PromotionType.percentageDiscount.value && matchedTier != null)
    return true;
  if (type == PromotionType.fixedAmountDiscount.value) return true;
  if (type == PromotionType.bulkAndVolumeDiscount.value && matchedTier != null)
    return true;
  if (type == PromotionType.buyXGetYOff.value && matchedTier != null)
    return true;
  if (type == PromotionType.clearanceDiscount.value) return true;
  return false;
}

double _offerPrice(
    String type, double price, int discount, ScopedPromotions? scoped) {
  if (scoped?.isActive == true) {
    return price * (1 - (scoped!.config?.percentOff ?? 0) / 100);
  }
  if (type == PromotionType.percentageDiscount.value) {
    return price * (1 - discount / 100);
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return price - discount;
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return price * (1 - discount / 100);
  } else if (type == PromotionType.buyXGetYOff.value) {
    return price * (1 - discount / 100);
  } else if (type == PromotionType.clearanceDiscount.value) {
    return price * (1 - discount / 100);
  }
  return price;
}

int _discount(
  String type,
  Tiers? matchedTier,
  SupplyPromotion? supplyPromotion,
) {
  if (type == PromotionType.percentageDiscount.value) {
    return matchedTier?.d?.toInt() ?? 0;
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return supplyPromotion?.config?.amountOff ?? 0;
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return matchedTier?.d?.toInt() ?? 0;
  } else if (type == PromotionType.buyXGetYOff.value) {
    return matchedTier?.discountPct?.toInt() ?? 0;
  } else if (type == PromotionType.clearanceDiscount.value) {
    return supplyPromotion?.config?.percentOff ?? 0;
  }
  return 0;
}
