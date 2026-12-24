import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_promotions_for_scoped_promotions.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/model/product_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:di360_flutter/utils/share_utils.dart';
import 'package:di360_flutter/widgets/share_widget.dart';
import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onFavorite;
  final VoidCallback? onAddToCart;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final VoidCallback? onDetailView;
  final bool viewOption;
  final bool isFavourited;
  final List<SupplyPromotionItems>? promotion;
  final List<String?> variantIds;
  final Supplies? supply;
  final List<SupplyPromotions> getAllPromotions;

  const ProductCard(
      {super.key,
      required this.product,
      this.onFavorite,
      this.onAddToCart,
      this.onIncrease,
      this.onDecrease,
      this.onDetailView,
      this.viewOption = false,
      this.isFavourited = false,
      required this.promotion,
      required this.variantIds,
      required this.supply,
      required this.getAllPromotions});

  @override
  Widget build(BuildContext context) {
    final productBrandId = supply?.supplyBrandId ?? "";
    final productCategoryId = supply?.supplyCategoryId ?? "";
    final dentalSupplierId = supply?.dentalSuppliersId ?? "";

    final SupplyPromotions? scopePromotion = getAllPromotions
        .cast<SupplyPromotions?>()
        .firstWhere(
            (item) =>
                item!.suppliersId == dentalSupplierId &&
                item.isActive == true &&
                (item.brandId == productBrandId ||
                    item.categoryId == productCategoryId),
            orElse: () => null);

    final offer = promotion
        ?.firstWhere(
          (item) =>
              item.supplyPromotion?.config?.appliesVariantIds
                      ?.any((id) => variantIds.contains(id)) ==
                  true &&
              item.supplyPromotion?.isActive == true,
          orElse: () => SupplyPromotionItems(),
        )
        .supplyPromotion;

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Card(
        color: AppColors.whiteColor,
        surfaceTintColor: AppColors.whiteColor,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.greyLight),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: onDetailView,
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio:
                            1.5, // or another value matching your image's aspect ratio
                        child: NetworkImageWidget(
                          imageUrl: product.image ?? '',
                          fit: BoxFit.contain,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      /* Text(
                        product.brand,
                        style:
                            TextStyles.medium2(color: AppColors.primaryColor),
                      ),*/
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.medium2(
                                  color: AppColors.primaryColor),
                            ),
                            Row(
                              children: [
                                Text(
                                  "by ",
                                  style: TextStyles.medium1(
                                      color: AppColors.geryColor),
                                ),
                                Expanded(
                                  child: Text(
                                    product.brand,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyles.medium2(),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                if (viewOption)
                                  Text(
                                    "From ",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyles.medium1(fontSize: 10),
                                  ),
                                Expanded(
                                  child: Text(
                                    "\$ ${product.price} ",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyles.regular4(
                                        color: const Color.fromARGB(
                                            255, 251, 14, 1)),
                                  ),
                                ),
                                Text(
                                  " INC GST",
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyles.medium1(fontSize: 10),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                //Icon(Icons.fork_right),
                                Text(
                                  product.inStock
                                      ? product.lowStock
                                          ? "Low Stock"
                                          : "In Stock"
                                      : "Out of Stock",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: product.inStock
                                        ? product.lowStock
                                            ? Colors.amber
                                            : Colors.green
                                        : Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                viewOption
                    ? GestureDetector(
                        onTap: onDetailView,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            color: AppColors.primaryColor,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.visibility,
                                  color: AppColors.whiteColor,
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Text("View Options",
                                    style: TextStyles.medium2(
                                        color: AppColors.whiteColor))
                              ],
                            ),
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                              child: QuantityStepper(
                            quantity: product.quantity,
                            onIncrease: product.inStock ? onIncrease : null,
                            onDecrease: product.inStock ? onDecrease : null,
                          )),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: product.quantity == 0
                                ? () {
                                    scaffoldMessenger("Please Add A Quantity");
                                  }
                                : onAddToCart,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                color: product.quantity == 0
                                    ? const Color.fromARGB(255, 235, 184, 145)
                                    : AppColors.primaryColor,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(
                                  Icons.shopping_cart,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
              ],
            ),
          ),
          Positioned(
              top: 0,
              left: 0,
              child: Container(
                decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius:
                        BorderRadius.only(topLeft: Radius.circular(10))),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    product.supplyBrand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.bold1(
                        color: AppColors.whiteColor, fontSize: 10),
                  ),
                ),
              )),
          if (scopePromotion != null)
            Positioned(
                top: 90,
                left: 4,
                right: 4,
                child: Container(
                    decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 236, 5, 71),
                        borderRadius: BorderRadius.all(Radius.circular(4))),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.local_offer,
                              color: AppColors.whiteColor, size: 14),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _scopePromoText(scopePromotion),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.bold1(
                                  color: AppColors.whiteColor, fontSize: 8),
                            ),
                          ),
                        ],
                      ),
                    ))),
          if (offer != null && offer.type == PromotionType.buyXGetYFree.value)
            Positioned(
                top: offer.type == PromotionType.buyXGetYFree.value ? 70 : 100,
                left: 4,
                child: Container(
                  width: 65,
                  height: 65,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: Color.fromARGB(255, 236, 5, 71),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.yellowColor)),
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _promoText(offer),
                      textAlign: TextAlign.center,
                      style: TextStyles.bold1(
                        color: AppColors.whiteColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                )),
          if (offer != null && offer.type != PromotionType.buyXGetYFree.value)
            Positioned(
                top: 90,
                left: 4,
                right: 4,
                child: Container(
                  decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 236, 5, 71),
                      borderRadius: BorderRadius.all(Radius.circular(4))),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.local_offer,
                            color: AppColors.whiteColor, size: 16),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _promoText(offer),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.bold1(
                                color: AppColors.whiteColor, fontSize: 8),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          Positioned(
              top: 10,
              right: 10,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: onFavorite,
                    child: Icon(
                      isFavourited ? Icons.favorite : Icons.favorite_border,
                      color: isFavourited
                          ? AppColors.primaryColor
                          : AppColors.black,
                      size: 22,
                    ),
                  ),
                  SizedBox(height: 6),
                  ShareWidget(
                                category: "supplies",
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 4),
                                size: 18,
                                feedId: product.id),
                ],
              )),
        ]),
      ),
    );
  }
}

String _promoText(SupplyPromotion? offerDetails) {
  final offer = offerDetails?.type;
  final discount = _getDiscount(offerDetails);
  final count = _getTagCount(offerDetails);
  final (buyCount, freeCount) = _freePromoCounts(offerDetails);

  if (offer == PromotionType.fixedAmountDiscount.value) {
    return "FLAT \$ $discount OFF";
  } else if (offer == PromotionType.percentageDiscount.value) {
    return "UP TO $discount % OFF";
  } else if (offer == PromotionType.bulkAndVolumeDiscount.value) {
    return "BULK BUY - UP TO $discount % OFF";
  } else if (offer == PromotionType.buyXGetYOff.value) {
    return "BUY $count GET $discount% OFF";
  } else if (offer == PromotionType.buyXGetYFree.value) {
    return "BUY $buyCount\nGET $freeCount\nFREE!";
  } else if (offer == PromotionType.clearanceDiscount.value) {
    return "CLEARANCE SALE - $discount % OFF";
  }
  return "";
}

String _scopePromoText(SupplyPromotions promo) {
  final offer = promo.type;
  final off = promo.config?.percentOff ?? 0;

  if (offer == PromotionType.brandDiscount.value) {
    return "$off % OFF - BRAND DISCOUNT";
  } else if (offer == PromotionType.categoryDiscount.value) {
    return "$off % OFF - CATEGORY DISCOUNT";
  }
  return "";
}

int _getDiscount(SupplyPromotion? offerDetails) {
  if (offerDetails == null) return 0;

  final type = offerDetails.type;
  final config = offerDetails.config;

  if (type == PromotionType.fixedAmountDiscount.value) {
    return config?.amountOff ?? 0;
  }

  if (type == PromotionType.percentageDiscount.value ||
      type == PromotionType.bulkAndVolumeDiscount.value) {
    return config?.tiers
            ?.map((tier) => tier.d ?? 0)
            .fold<int>(0, (max, value) => value > max ? value : max) ??
        0;
  }

  if (type == PromotionType.buyXGetYOff.value) {
    return config?.tiers
            ?.map((tier) => tier.discountPct ?? 0)
            .fold<int>(0, (max, value) => value > max ? value : max) ??
        0;
  }

  if (type == PromotionType.clearanceDiscount.value) {
    return config?.percentOff ?? 0;
  }

  return 0;
}

int _getTagCount(SupplyPromotion? offerDetails) {
  if (offerDetails == null) return 0;

  final type = offerDetails.type;
  final config = offerDetails.config;

  if (type == PromotionType.buyXGetYOff.value) {
    return config?.tiers
            ?.map((tier) => tier.buyQty ?? 0)
            .fold<int>(0, (max, value) => value > max ? value : max) ??
        0;
  }

  return 0;
}

(int buyQty, int freeQty) _freePromoCounts(SupplyPromotion? offerDetails) {
  if (offerDetails == null) return (0, 0);

  final type = offerDetails.type;
  final config = offerDetails.config;

  if (type == PromotionType.buyXGetYFree.value) {
    final tiers = config?.tiers;
    if (tiers == null || tiers.isEmpty) return (0, 0);

    final tier = tiers.reduce(
      (a, b) => (a.buyQty ?? 0) < (b.buyQty ?? 0) ? a : b,
    );

    return (tier.buyQty ?? 0, tier.freeQty ?? 0);
  }

  return (0, 0);
}
