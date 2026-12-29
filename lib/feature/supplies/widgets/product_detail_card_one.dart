import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/app_button.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:di360_flutter/utils/share_utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ProductDetailCardOne extends StatelessWidget {
  final Supplies? suppliesDetails;

  const ProductDetailCardOne({
    required this.suppliesDetails,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
    final variantId = suppliesDetails?.supplyVariants?.firstOrNull?.id ?? "";
    final scopedPromotions = vm.scopedPromotions ?? [];
    final supplyPromotion = suppliesDetails?.supplyPromotionItems
        ?.firstWhere(
          (item) =>
              item.supplyPromotion?.config?.appliesVariantIds
                      ?.contains(variantId) ==
                  true &&
              item.supplyPromotion?.isActive == true,
          orElse: () => SupplyPromotionItems(),
        )
        .supplyPromotion;
    final basePrice = suppliesDetails?.priceType == "exclusive"
        ? suppliesDetails?.supplyVariants?.firstOrNull?.calaculatedPrice ?? 0.0
        : suppliesDetails?.supplyVariants?.firstOrNull?.sellingPrice ?? 0.0;
    final cartItems = vm.suppliesCartData?.supplyCarts ?? [];
    final match =
        cartItems.where((a) => a.supplyVariantId == variantId).firstOrNull;
    final getVariantCartQty = match?.quantity ?? 0;
    final addQty =
        vm.getQuantity(suppliesDetails?.id ?? "") + getVariantCartQty;
    final tiers = supplyPromotion?.config?.tiers ?? [];
    final matchedTier = tiers.where((t) => (t.q ?? 0) <= addQty).fold<Tiers?>(
        null,
        (best, t) => best == null || (t.q ?? 0) > (best.q ?? 0) ? t : best);
    final type = supplyPromotion?.type ?? "";
    final matchedTierBuyxGetYper = tiers
        .where((t) => (t.buyQty ?? 0) <= addQty)
        .fold<Tiers?>(
            null,
            (best, t) => best == null || (t.buyQty ?? 0) > (best.buyQty ?? 0)
                ? t
                : best);
    final finalTier = type == PromotionType.buyXGetYOff.value
        ? matchedTierBuyxGetYper
        : matchedTier;

    // Scoped promotions — all active ones matching this product's category/brand
    final activeScopedList = scopedPromotions
        .where((sp) =>
            sp.isActive == true &&
            (sp.categoryId == suppliesDetails?.supplyCategoryId ||
                sp.brandId == suppliesDetails?.supplyBrandId))
        .toList();
    final hasScopedPromotion = activeScopedList.isNotEmpty;
    final supplyTierMet =
        supplyPromotion != null && _supplyOfferEligiable(type, finalTier);
    final String? selectedPromoId = vm.getSelectedPromotion(variantId);
    final String? defaultScopedId = activeScopedList.firstOrNull?.id;
    final String? resolvedId = selectedPromoId ?? defaultScopedId;
    final bool useSupply = supplyTierMet && resolvedId == 'supply';
    final ScopedPromotions? activeScopedForPrice = useSupply
        ? null
        : activeScopedList.where((sp) => sp.id == resolvedId).firstOrNull ??
            (activeScopedList.isNotEmpty ? activeScopedList.first : null);

    final offerApplies = useSupply
        ? _supplyOfferEligiable(type, finalTier)
        : _offerEligiableWithScoped(type, finalTier, activeScopedForPrice);
    final offerPrice = offerApplies
        ? (useSupply
            ? _offerPrice(type, basePrice, finalTier, supplyPromotion)
            : _offerPriceWithScoped(type, basePrice, finalTier,
                activeScopedForPrice, supplyPromotion))
        : basePrice;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      child: Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 3), // changes position of shadow
              ),
            ],
          ),
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(suppliesDetails?.name ?? '',
                      style: TextStyles.clashSemiBold(fontSize: 18)),
                  _infoDetailColumn(suppliesDetails),
                  _priceInfoCard(basePrice, offerApplies ? offerPrice : null,
                      suppliesDetails),
                  //if (hasScopedPromotion || supplyTierMet)
                  _PromotionSelectorOne(
                    variantId: variantId,
                    resolvedId: resolvedId,
                    activeScopedList: activeScopedList,
                    supplyPromotion:
                        supplyPromotion, //supplyTierMet ? supplyPromotion : null,
                    type: type,
                    finalTier: finalTier,
                    addQty: addQty,
                    suppliesDetails: suppliesDetails,
                    vm: vm,
                  ),
                  /*if ((suppliesDetails
                              ?.supplyVariants?.firstOrNull?.availableStock ??
                          0) >
                      0)*/
                  _quantityCard(
                      vm,
                      suppliesDetails?.id ?? "",
                      suppliesDetails
                              ?.supplyVariants?.firstOrNull?.availableStock ??
                          0,
                      vm.getQuantity(suppliesDetails?.id ?? ""),
                      context),
                  SizedBox(height: 8),
                  AppButton(
                    height: 40,
                    title: "Add to Cart",
                    prefixIcon: Icons.shopping_cart,
                    onPressed: () async {
                      if ((suppliesDetails?.supplyVariants?.firstOrNull
                                  ?.availableStock ??
                              0) <
                          0) {
                        scaffoldMessenger("Out of stock");
                      } else {
                        final supplyId = suppliesDetails?.id ?? "";
                        final variantId =
                            suppliesDetails?.supplyVariants?.firstOrNull?.id ??
                                "";
                        final quantity = vm.getQuantity(supplyId);

                        final cartItem = vm.getCartItemBySupplyId(supplyId);
                        final promotionId = vm.resolvePromotionId(
                          variantId,
                          suppliesDetails,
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
                            await vm.applyPromotion(
                                cartItem.id ?? "", promotionId);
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

                        vm.resetQuantity(supplyId);
                        vm.getSuppliesCart(context);
                      }
                    },
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          height: 40,
                          padding:
                              EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                          title: "Add to Wishlist",
                          fontSize: 12,
                          prefixIcon:
                              vm.checkFavouriteKey(suppliesDetails?.id ?? "")
                                  ? Icons.favorite
                                  : Icons.favorite_outline,
                          backgroundColor: Colors.white,
                          borderColor:
                              vm.checkFavouriteKey(suppliesDetails?.id ?? "")
                                  ? AppColors.primaryColor
                                  : Colors.grey.shade300,
                          textColor:
                              vm.checkFavouriteKey(suppliesDetails?.id ?? "")
                                  ? AppColors.primaryColor
                                  : Colors.black87,
                          iconColor:
                              vm.checkFavouriteKey(suppliesDetails?.id ?? "")
                                  ? AppColors.primaryColor
                                  : Colors.black87,
                          onPressed: () {
                            vm.checkFavouriteKey(
                                    suppliesDetails?.id ?? "" ?? "")
                                ? vm.deleteFavourites(
                                    suppliesDetails?.id ?? "" ?? "",
                                    suppliesDetails?.supplyVariants?.first.id ??
                                        "",
                                    context)
                                : vm.addFavourites(
                                    suppliesDetails?.id ?? "",
                                    suppliesDetails?.supplyVariants?.first.id ??
                                        "",
                                    context);
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          height: 40,
                          title: "Save for Later",
                          fontSize: 12,
                          prefixIcon: Icons.bookmark_border,
                          backgroundColor: Colors.white,
                          borderColor: Colors.grey.shade300,
                          textColor: Colors.black87,
                          iconColor: Colors.black87,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                           vm.clearEnquiry();
                          navigationService.navigateToWithParams(
                              RouteList.sendEnquiryScreen,
                              params: {
                                "supply_id": suppliesDetails?.id ?? "",
                                "supply_variant_id": suppliesDetails?.supplyVariants?.firstOrNull?.id ?? ""
                              });
                        },
                        child:
                            _iconWithText(Icons.mail_outlined, "Send Enquiry"),
                      ),
                      SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          final RenderBox? box =
                              context.findRenderObject() as RenderBox?;
                          final Rect sharePositionOrigin = box != null
                              ? box.localToGlobal(Offset.zero) & box.size
                              : Rect.fromLTWH(0, 0, 1, 1);

                          final link = ShareUtils.getShareUrlDeepling(
                              variantId, "supplies");

                          SharePlus.instance.share(ShareParams(
                            uri: Uri.parse(link),
                            sharePositionOrigin: sharePositionOrigin,
                          ));
                        },
                        child: _iconWithText(Icons.share, "Share Product Link"),
                      )
                    ],
                  ),
                ]),
          )),
    );
  }
}

_offerDetailCard(int count, Supplies? suppliesDetails, SuppliesViewModel vm,
    int addQuantity) {
  final amount = suppliesDetails?.priceType == "exclusive"
      ? suppliesDetails?.supplyVariants?.firstOrNull?.calaculatedPrice
      : suppliesDetails?.supplyVariants?.firstOrNull?.sellingPrice;
  final variantId = suppliesDetails?.supplyVariants?.firstOrNull?.id ?? "";

  final supplyPromotion = suppliesDetails?.supplyPromotionItems
      ?.firstWhere(
        (item) =>
            item.supplyPromotion?.config?.appliesVariantIds
                    ?.contains(variantId) ==
                true &&
            item.supplyPromotion?.isActive == true,
        orElse: () => SupplyPromotionItems(),
      )
      .supplyPromotion;
  final type = supplyPromotion?.type ?? "";
  final tiers = supplyPromotion?.config?.tiers ?? [];

  final matchedTier = tiers.where((t) => (t.q ?? 0) <= count).fold<Tiers?>(
      null, (best, t) => best == null || (t.q ?? 0) > (best.q ?? 0) ? t : best);
  final nextTier = tiers.where((t) => (t.q ?? 0) > count).fold<Tiers?>(
      null, (best, t) => best == null || (t.q ?? 0) < (best.q ?? 0) ? t : best);
  final matchedTierBuyxGetYper = tiers
      .where((t) => (t.buyQty ?? 0) <= count)
      .fold<Tiers?>(
          null,
          (best, t) =>
              best == null || (t.buyQty ?? 0) > (best.buyQty ?? 0) ? t : best);
  final nextTierBuyxGetYper = tiers
      .where((t) => (t.buyQty ?? 0) > count)
      .fold<Tiers?>(
          null,
          (best, t) =>
              best == null || (t.buyQty ?? 0) < (best.buyQty ?? 0) ? t : best);

  final offerApplies = _offerEligiable(
      type,
      (type == PromotionType.buyXGetYOff.value ||
              type == PromotionType.buyXGetYFree.value)
          ? matchedTierBuyxGetYper
          : matchedTier);
  final offerPriceVal = _offerPrice(
      type,
      amount,
      (type == PromotionType.buyXGetYOff.value ||
              type == PromotionType.buyXGetYFree.value)
          ? matchedTierBuyxGetYper
          : matchedTier,
      supplyPromotion);
  final addedQty = vm.getQuantity(suppliesDetails?.id ?? "");
  final addQty = addQuantity;
  final price = (offerApplies ? offerPriceVal : amount) * addedQty;
  final needCount = ((type == PromotionType.buyXGetYOff.value ||
              type == PromotionType.buyXGetYFree.value)
          ? nextTierBuyxGetYper?.buyQty ?? 0
          : nextTier?.q ?? 0) -
      count;
  final savedAmount = (amount - offerPriceVal) * addedQty;
  final quantity = (type == PromotionType.buyXGetYOff.value ||
          type == PromotionType.buyXGetYFree.value)
      ? matchedTierBuyxGetYper?.buyQty ?? tiers.firstOrNull?.buyQty ?? 0
      : matchedTier?.q ?? tiers.firstOrNull?.q ?? 0;
  final discount = (type == PromotionType.buyXGetYOff.value ||
          type == PromotionType.buyXGetYFree.value)
      ? matchedTierBuyxGetYper?.discountPct ??
          tiers.firstOrNull?.discountPct ??
          0
      : type == PromotionType.clearanceDiscount.value
          ? supplyPromotion?.config?.percentOff ?? 0
          : matchedTier?.q ?? tiers.firstOrNull?.d ?? 0;

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.greysecond, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6.0, vertical: 2.0),
                        decoration: BoxDecoration(
                          color: offerApplies
                              ? AppColors.greenColor.withValues(alpha: 1)
                              : AppColors.greyLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                            _offerText(type, offerApplies, tiers, addQty),
                            style: TextStyles.semiBold(
                                color: offerApplies
                                    ? AppColors.whiteColor
                                    : AppColors.black))),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                          _offerTextForCard(type, offerApplies, quantity,
                              needCount, discount, tiers, addQty),
                          maxLines: 2,
                          style: TextStyles.semiBold(
                              color: offerApplies
                                  ? AppColors.greenColor
                                  : AppColors.black)),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.greyLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.greyLight, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total for $addedQty", style: TextStyles.regular2()),
                    if (offerApplies &&
                        addedQty > 0 &&
                        type != PromotionType.buyXGetYFree.value)
                      Text("\$ ${(amount * addedQty).toStringAsFixed(2)}",
                          style: TextStyles.regular1(
                            decoration: TextDecoration.lineThrough,
                          )),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("\$ ${price.toStringAsFixed(2)}",
                        style: TextStyles.bold4(color: AppColors.primaryColor)),
                    if (offerApplies &&
                        addedQty > 0 &&
                        type != PromotionType.buyXGetYFree.value)
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            color: AppColors.greenColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: AppColors.greenColor, width: 1),
                          ),
                          child: Text(
                              "You save \$ ${savedAmount.toStringAsFixed(2)}",
                              style: TextStyles.semiBold())),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

_iconWithText(IconData icon, String text) {
  return Row(
    children: [
      Icon(icon, size: 16, color: Colors.grey.shade700),
      const SizedBox(width: 4),
      Text(text, style: TextStyles.medium2(color: Colors.grey.shade700)),
    ],
  );
}

_quantityCard(SuppliesViewModel vm, String supplyId, int stock, int addQty,
    BuildContext context) {
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text("Quantity", style: TextStyles.medium2(color: Colors.grey.shade700)),
    const SizedBox(height: 4),
    QuantityStepper(
      width: 120,
      quantity: vm.getQuantity(supplyId),
      onIncrease: () async {
        await vm.getSuppliesCart(context);

        final cartItem = vm.getCartItemBySupplyId(supplyId);
        final itemCount = cartItem?.quantity ?? 0;
        if (itemCount + addQty < stock) {
          vm.increaseQuantity(supplyId);
        } else {
          scaffoldMessenger("No stock available");
        }
      },
      onDecrease: () {
        vm.decreaseQuantity(supplyId);
      },
    ),
    const SizedBox(height: 4),
  ]);
}

_priceInfoCard(
    double basePrice, double? offerPrice, Supplies? suppliesDetails) {
  final displayPrice = offerPrice ?? basePrice;
  final offerApplies = offerPrice != null;
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Price", style: TextStyles.medium2(color: Colors.grey.shade700)),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                "\$ ${displayPrice.toStringAsFixed(2)}",
                style: TextStyles.semiBold(
                    fontSize: 20, color: AppColors.primaryColor),
              ),
              if (offerApplies) ...[
                const SizedBox(width: 6),
                Text(
                  "\$ ${basePrice.toStringAsFixed(2)}",
                  style: TextStyles.regular1(
                      decoration: TextDecoration.lineThrough,
                      fontSize: 14,
                      color: AppColors.black.withOpacity(0.5)),
                ),
              ],
              Text(" / Piece",
                  style: TextStyles.medium2(color: Colors.grey.shade700)),
            ],
          ),
        ],
      ),
      Container(
        decoration: BoxDecoration(
            color:
                (suppliesDetails?.supplyVariants?.firstOrNull?.availableStock ??
                            0) <=
                        0
                    ? AppColors.redColor.withOpacity(0.1)
                    : AppColors.greenColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: (suppliesDetails
                                ?.supplyVariants?.firstOrNull?.availableStock ??
                            0) <=
                        0
                    ? AppColors.redColor
                    : AppColors.greenColor,
                width: 1)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
          child: Text(
              (suppliesDetails?.supplyVariants?.firstOrNull?.availableStock ??
                          0) <=
                      0
                  ? "Out of stock"
                  : "In Stock",
              style: TextStyles.semiBold(
                  color: (suppliesDetails?.supplyVariants?.firstOrNull
                                  ?.availableStock ??
                              0) <=
                          0
                      ? AppColors.redColor
                      : AppColors.greenColor,
                  fontSize: 12)),
        ),
      )
    ],
  );
}

_infoDetailColumn(Supplies? suppliesDetails) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _infoRow("Supplier", suppliesDetails?.dentalSupplier?.businessName ?? ''),
      _infoRow("Brand", suppliesDetails?.supplyBrand?.name ?? ''),
      _infoRow("Category", suppliesDetails?.supplyCategory?.name ?? ''),
      _infoRow("Sub Category", suppliesDetails?.supplySubCategory?.name ?? ''),
      _infoRow("Condition", suppliesDetails?.productCondition ?? ''),
    ],
  );
}

_infoRow(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyles.medium2(color: Colors.grey.shade700)),
        Text(value, style: TextStyles.bold2()),
      ],
    ),
  );
}

_varientText(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyles.medium2(color: Colors.grey.shade700)),
        Text(value, style: TextStyles.bold2()),
      ],
    ),
  );
}

class _PromotionSelectorOne extends StatelessWidget {
  final String variantId;
  final String? resolvedId;
  final List<ScopedPromotions> activeScopedList;
  final SupplyPromotion? supplyPromotion;
  final String type;
  final Tiers? finalTier;
  final int addQty;
  final Supplies? suppliesDetails;
  final SuppliesViewModel vm;

  const _PromotionSelectorOne({
    required this.variantId,
    required this.resolvedId,
    required this.activeScopedList,
    required this.supplyPromotion,
    required this.type,
    required this.finalTier,
    required this.addQty,
    required this.suppliesDetails,
    required this.vm,
  });

  @override
  Widget build(BuildContext context) {
    final hasMultiple =
        activeScopedList.length + (supplyPromotion != null ? 1 : 0) > 1;
    final supplyDiscount = type == PromotionType.buyXGetYOff.value
        ? finalTier?.discountPct ?? 0
        : finalTier?.d ?? supplyPromotion?.config?.amountOff ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasMultiple)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text("Choose Promotion",
                  style: TextStyles.medium2(color: Colors.grey.shade600)),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ...activeScopedList.map((sp) {
                final percent = sp.config?.percentOff ?? 0;
                final label = sp.type == PromotionType.brandDiscount.value
                    ? "Brand $percent% off"
                    : "Category $percent% off";
                return _promoChip(
                  label: label,
                  isSelected: resolvedId == sp.id,
                  onTap: () => vm.setSelectedPromotion(variantId, sp.id),
                );
              }),
              /*if (supplyPromotion != null)
                _promoChip(
                  label: type == PromotionType.fixedAmountDiscount.value
                      ? "\$$supplyDiscount off"
                      : (type == PromotionType.buyXGetYFree.value) ? "Buy X Get Y Free": "$supplyDiscount% off",
                  isSelected: resolvedId == 'supply',
                  onTap: () => vm.setSelectedPromotion(variantId, 'supply'),
                ),*/
            ],
          ),
          //if (supplyPromotion != null && resolvedId == 'supply')
          if (supplyPromotion != null)
            _offerDetailCard(addQty, suppliesDetails, vm, addQty),
        ],
      ),
    );
  }

  Widget _promoChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.greenColor
              : AppColors.greenColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppColors.greenColor : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check, size: 13, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyles.medium1(
                color: isSelected ? Colors.white : AppColors.greenColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool _supplyOfferEligiable(String type, Tiers? matchedTier) {
  if (type == PromotionType.percentageDiscount.value)
    return matchedTier != null;
  if (type == PromotionType.fixedAmountDiscount.value) return true;
  if (type == PromotionType.bulkAndVolumeDiscount.value)
    return matchedTier != null;
  if (type == PromotionType.buyXGetYOff.value) return matchedTier != null;
  if (type == PromotionType.clearanceDiscount.value) return true;
  return false;
}

bool _offerEligiableWithScoped(
    String type, Tiers? matchedTier, ScopedPromotions? scoped) {
  if (scoped?.isActive == true) return true;
  return _supplyOfferEligiable(type, matchedTier);
}

double _offerPriceWithScoped(String type, double price, Tiers? matchedTier,
    ScopedPromotions? scoped, SupplyPromotion? supplyPromotion) {
  if (scoped?.isActive == true) {
    return price * (1 - (scoped!.config?.percentOff ?? 0) / 100);
  }
  return _offerPrice(type, price, matchedTier, supplyPromotion);
}

bool _offerEligiable(String type, Tiers? matchedTier) {
  if (type == PromotionType.percentageDiscount.value) {
    return matchedTier != null;
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return true;
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return matchedTier != null;
  } else if (type == PromotionType.buyXGetYOff.value) {
    return matchedTier != null;
  } else if (type == PromotionType.clearanceDiscount.value) {
    return true;
  } else if (type == PromotionType.buyXGetYFree.value) {
    return matchedTier != null;
  }
  return false;
}

double _offerPrice(String type, double price, Tiers? matchedTier,
    SupplyPromotion? supplyPromotion) {
  final discount = type == PromotionType.buyXGetYOff.value
      ? matchedTier?.discountPct ?? 0
      : type == PromotionType.clearanceDiscount.value
          ? supplyPromotion?.config?.percentOff ?? 0
          : type == PromotionType.fixedAmountDiscount.value
              ? supplyPromotion?.config?.amountOff ?? 0
              : matchedTier?.d ?? 0;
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

String _offerText(
    String type, bool offerApplied, List<Tiers> tiers, int addQty) {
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
  final y = buyXGetYFreeTier?.freeQty ?? 1;
  if (type == PromotionType.percentageDiscount.value) {
    return offerApplied ? "PERCENTAGE OFF" : "OFFER";
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return offerApplied ? "FIXED AMOUNT OFF" : "";
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return offerApplied ? "BULK DISCOUNT" : "OFFER";
  } else if (type == PromotionType.buyXGetYOff.value) {
    return offerApplied ? "BUY X GET Y% OFF" : "OFFER";
  } else if (type == PromotionType.clearanceDiscount.value) {
    return "CLEARANCE";
  } else if (type == PromotionType.buyXGetYFree.value) {
    return offerApplied ? "BUY $x GET $y" : "OFFER";
  }
  return "";
}

String _offerTextForCard(String type, bool offerApplied, int quantity,
    int needCount, int discount, List<Tiers> tiers, int addQty) {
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
  final y = buyXGetYFreeTier?.freeQty ?? 1;

  if (type == PromotionType.percentageDiscount.value) {
    return offerApplied
        ? "Buy $quantity+, get $discount% off (applied)"
        : "Add $needCount more to unlock: Buy $quantity+, get $discount% off";
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return offerApplied ? "Fixed Amount Off" : "";
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return offerApplied
        ? "Buy $quantity+, get $discount% off (applied)"
        : "Add $needCount more to unlock: Buy $quantity+, get $discount% off";
  } else if (type == PromotionType.buyXGetYOff.value) {
    return offerApplied
        ? "Buy $quantity or more, get $discount% off"
        : "Buy another 1 to get $discount% off";
  } else if (type == PromotionType.clearanceDiscount.value) {
    return "$discount% off - clearance";
  } else if (type == PromotionType.buyXGetYFree.value) {
    return offerApplied
        ? "$x paid ? $y free available. Choose free variants at checkout"
        : "Add $x more to unlock: Buy $x+, get $y free";
  }
  return "";
}
