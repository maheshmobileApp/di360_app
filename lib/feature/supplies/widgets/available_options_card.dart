import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies/widgets/promotion_tag.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:di360_flutter/feature/supplies/widgets/stock_widget.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:provider/provider.dart';

class AvailableOptionsCard extends StatelessWidget {
  final Supplies? suppliesDetails;

  const AvailableOptionsCard({
    required this.suppliesDetails,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final images = suppliesDetails?.image ?? [];
    final variants = suppliesDetails?.supplyVariants ?? <SupplyVariants>[];
    final vm = context.watch<SuppliesViewModel>();
    final total = variants.fold<double>(0, (sum, variant) {
      final priceType = suppliesDetails?.priceType ?? "";
      final rawPrice = priceType == "exclusive"
          ? variant.calaculatedPrice
          : variant.sellingPrice;
      final price = rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;
      final qty = vm.getQuantity(variant.id ?? '');
      final cartQty = (vm.suppliesCartData?.supplyCarts ?? [])
              .where((a) => a.supplyVariantId == variant.id)
              .firstOrNull
              ?.quantity ??
          0;
      final addQty = qty + cartQty;
      final promotion = suppliesDetails?.supplyPromotionItems
          ?.firstWhere(
            (item) =>
                item.supplyPromotion?.config?.appliesVariantIds
                        ?.contains(variant.id) ==
                    true &&
                item.supplyPromotion?.isActive == true,
            orElse: () => SupplyPromotionItems(),
          )
          .supplyPromotion;
      final tiers = promotion?.config?.tiers ?? [];
      final matchedTier = tiers.where((t) => (t.q ?? 0) <= addQty).fold<Tiers?>(
          null,
          (best, t) => best == null || (t.q ?? 0) > (best.q ?? 0) ? t : best);

      // Buy x get y offer
      final matchedTierBuyXgetYPer = tiers
          .where((t) => (t.buyQty ?? 0) <= addQty)
          .fold<Tiers?>(
              null,
              (best, t) => best == null || (t.buyQty ?? 0) > (best.buyQty ?? 0)
                  ? t
                  : best);
      final type = promotion?.type ?? "";
      final scopedList = (vm.scopedPromotions ?? [])
          .where((sp) =>
              sp.isActive == true &&
              (sp.categoryId == suppliesDetails?.supplyCategoryId ||
                  sp.brandId == suppliesDetails?.supplyBrandId))
          .toList();
      final finalTier = (type == PromotionType.buyXGetYOff.value ||
              type == PromotionType.buyXGetYFree.value)
          ? matchedTierBuyXgetYPer
          : matchedTier;
      final supplyTierMet =
          promotion != null && _offerEligiable(type, finalTier, null);
      final variantId = variant.id ?? '';
      final selectedPromoId = vm.getSelectedPromotion(variantId);
      final defaultScopedId = scopedList.firstOrNull?.id;
      final resolvedId = selectedPromoId ?? defaultScopedId;
      final useSupply = supplyTierMet && resolvedId == 'supply';
      final activeScopedForPrice = useSupply
          ? null
          : scopedList.where((sp) => sp.id == resolvedId).firstOrNull ??
              (scopedList.isNotEmpty ? scopedList.first : null);
      final effectivePrice = useSupply
          ? _offerPrice(
              type, price, _discount(type, finalTier, promotion), null)
          : _offerEligiable(type, finalTier, activeScopedForPrice)
              ? _offerPrice(type, price, _discount(type, finalTier, promotion),
                  activeScopedForPrice)
              : price;
      return sum + effectivePrice * qty;
    });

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
                  Text("AVAILABLE OPTIONS",
                      style: TextStyles.clashSemiBold(fontSize: 18)),
                  const SizedBox(height: 8),
                  if (variants.isEmpty)
                    Text(
                      "No options available",
                      style: TextStyles.medium2(color: Colors.grey.shade700),
                    )
                  else
                    ...variants.map((variant) {
                      final imageUrl = variant.image?.isNotEmpty == true
                          ? variant.image!
                          : images.isNotEmpty
                              ? images.first.url ?? ""
                              : "";
                      return _VariantCard(
                        variant: variant,
                        url: imageUrl,
                        vm: vm,
                        suppliesDetails: suppliesDetails,
                      );
                    }),
                  _totalWidget(total.toStringAsFixed(2), () async {
                    await vm.getSuppliesCart(context);
                    vm.addMultipleProductsToCart(
                      context,
                      suppliesDetails?.id ?? "",
                      variants,
                      suppliesDetails: suppliesDetails,
                    );
                  })
                ]),
          )),
    );
  }
}

class _VariantCard extends StatelessWidget {
  final SupplyVariants variant;
  final String url;
  final SuppliesViewModel vm;
  final Supplies? suppliesDetails;

  const _VariantCard({
    required this.variant,
    required this.url,
    required this.vm,
    required this.suppliesDetails,
  });

  @override
  Widget build(BuildContext context) {
    final priceType = suppliesDetails?.priceType ?? "";
    final rawPrice = priceType == "exclusive"
        ? variant.calaculatedPrice
        : variant.sellingPrice;
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0;
    final variantName = variant.title ?? "-";
    final stock = variant.availableStock ?? 0;
    final variantId = variant.id ?? "";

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

    final activeScopedList = (vm.scopedPromotions ?? [])
        .where((sp) =>
            sp.isActive == true &&
            (sp.categoryId == suppliesDetails?.supplyCategoryId ||
                sp.brandId == suppliesDetails?.supplyBrandId))
        .toList();
    final hasScopedPromotion = activeScopedList.isNotEmpty;

    final cartItems = vm.suppliesCartData?.supplyCarts ?? [];
    final match =
        cartItems.where((a) => a.supplyVariantId == variantId).firstOrNull;
    final getVariantCartQty = match?.quantity ?? 0;
    final int addQty = vm.getQuantity(variantId) + getVariantCartQty;

    final tiers = supplyPromotion?.config?.tiers ?? [];
    final matchedTier = tiers.where((t) => (t.q ?? 0) <= addQty).fold<Tiers?>(
        null,
        (best, t) => best == null || (t.q ?? 0) > (best.q ?? 0) ? t : best);
    final matchedTierBuyXgetYPer = tiers
        .where((t) => (t.buyQty ?? 0) <= addQty)
        .fold<Tiers?>(
            null,
            (best, t) => best == null || (t.buyQty ?? 0) > (best.buyQty ?? 0)
                ? t
                : best);
    final finalMatchedTier = (type == PromotionType.buyXGetYOff.value ||
            type == PromotionType.buyXGetYFree.value)
        ? matchedTierBuyXgetYPer
        : matchedTier;

    final nextTier = tiers.where((t) => (t.q ?? 0) > addQty).fold<Tiers?>(null,
        (next, t) => next == null || (t.q ?? 0) < (next.q ?? 0) ? t : next);
    final nextTierBuyXgetYPer = tiers
        .where((t) => (t.buyQty ?? 0) > addQty)
        .fold<Tiers?>(
            null,
            (next, t) => next == null || (t.buyQty ?? 0) < (next.buyQty ?? 0)
                ? t
                : next);
    final finalNextTier = (type == PromotionType.buyXGetYOff.value ||
            type == PromotionType.buyXGetYFree.value)
        ? nextTierBuyXgetYPer
        : nextTier;

    final int quantity = (type == PromotionType.buyXGetYOff.value ||
            type == PromotionType.buyXGetYFree.value)
        ? finalMatchedTier?.buyQty ?? (tiers.firstOrNull?.buyQty ?? 0)
        : finalMatchedTier?.q ?? (tiers.firstOrNull?.q ?? 0);
    final int supplyDiscount =
        _discount(type, finalMatchedTier, supplyPromotion);

    // supply promotion tier is met
    final bool supplyTierMet = supplyPromotion != null &&
        _offerEligiable(type, finalMatchedTier, null);

    // resolve selected promotion
    final String? selectedPromoId = vm.getSelectedPromotion(variantId);
    final String? defaultScopedId = activeScopedList.firstOrNull?.id;
    final String? resolvedId = selectedPromoId ?? defaultScopedId;
    final bool useSupply = supplyTierMet && resolvedId == 'supply';
    final ScopedPromotions? activeScopedForPrice = useSupply
        ? null
        : activeScopedList.where((sp) => sp.id == resolvedId).firstOrNull ??
            (activeScopedList.isNotEmpty ? activeScopedList.first : null);

    final bool offerEligiable = useSupply
        ? _offerEligiable(type, finalMatchedTier, null)
        : _offerEligiable(type, finalMatchedTier, activeScopedForPrice);
    final double offerPrice = useSupply
        ? _offerPrice(type, price, supplyDiscount, null)
        : _offerPrice(type, price, supplyDiscount, activeScopedForPrice);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.greysecond),
      ),
      child: Stack(children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetworkImageWidget(
              imageUrl: url,
              fit: BoxFit.contain,
              width: 76,
              height: 76,
              borderRadius: const BorderRadius.all(Radius.circular(6)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Show selector when any promotions are available
                  //if (hasScopedPromotion || supplyTierMet)
                  _PromotionSelector(
                    variantId: variantId,
                    resolvedId: resolvedId,
                    activeScopedList: activeScopedList,
                    supplyPromotion: supplyPromotion,
                    supplyDiscount: supplyDiscount,
                    type: type,
                    vm: vm,
                    quantity: quantity,
                    addQty: addQty,
                    nextTier: finalNextTier,
                  ),
                  _varientText("Code", ""),
                  _varientText("Variant", variantName),
                  _varientText(
                    "Price",
                    "\$ ${offerEligiable ? offerPrice.toStringAsFixed(2) : price.toStringAsFixed(2)}",
                    price: (offerEligiable &&
                            type != PromotionType.buyXGetYFree.value)
                        ? price
                        : 0.0,
                  ),
                  _varientText(
                    "Total",
                    "\$ ${((offerEligiable ? offerPrice : price) * vm.getQuantity(variantId)).toStringAsFixed(2)}",
                  ),
                  _quantityCard(vm, variant, context),
                ],
              ),
            ),
          ],
        ),
        Positioned(bottom: 0, left: 0, child: StockStatusWidget(stock: stock)),
      ]),
    );
  }
}

class _PromotionSelector extends StatelessWidget {
  final String variantId;
  final String? resolvedId;
  final List<ScopedPromotions> activeScopedList;
  final SupplyPromotion? supplyPromotion;
  final int supplyDiscount;
  final String type;
  final SuppliesViewModel vm;
  final int quantity;
  final int addQty;
  final Tiers? nextTier;

  const _PromotionSelector({
    required this.variantId,
    required this.resolvedId,
    required this.activeScopedList,
    required this.supplyPromotion,
    required this.supplyDiscount,
    required this.type,
    required this.vm,
    required this.quantity,
    required this.addQty,
    required this.nextTier,
  });

  @override
  Widget build(BuildContext context) {
    final hasMultiple =
        activeScopedList.length + (supplyPromotion != null ? 1 : 0) > 1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
          if (supplyPromotion != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: PromotionTag(
                supplyPromotion: supplyPromotion,
                quantity: quantity,
                type: type,
                discount: supplyDiscount,
                addQty: addQty,
                nextTier: nextTier,
              ),
            ),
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

_iconWithText(IconData icon, String text) {
  return Row(
    children: [
      Icon(icon, size: 16, color: Colors.grey.shade700),
      const SizedBox(width: 4),
      Text(text, style: TextStyles.medium2(color: Colors.grey.shade700)),
    ],
  );
}

_totalWidget(String total, VoidCallback onTap) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        "Total : \$ ${total}",
        style: TextStyles.bold2(),
      ),
      GestureDetector(
        onTap: onTap,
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
                  Icons.shopping_cart,
                  color: AppColors.whiteColor,
                ),
                SizedBox(
                  width: 4,
                ),
                Text("Add selected to cart",
                    style: TextStyles.medium2(color: AppColors.whiteColor))
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

_quantityCard(
    SuppliesViewModel vm, SupplyVariants variant, BuildContext context) {
  final supplyId = variant.id ?? "";
  final stock = variant.availableStock ?? 0;
  final addQty = vm.getQuantity(supplyId);
  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text("Quantity", style: TextStyles.medium2(color: Colors.grey.shade700)),
    const SizedBox(width: 10),
    QuantityStepper(
      width: 120,
      quantity: vm.getQuantity(supplyId),
      onIncrease: () async {
        await vm.getSuppliesCart(context);

        final cartItem = vm.getCartItemBySupplyId(supplyId);
        final itemCount = cartItem?.quantity ?? 0;
        print("++++++++++++++++$itemCount $addQty $stock");
        if (itemCount + addQty >= stock) {
          scaffoldMessenger("No stock available");
          return;
        }
        vm.increaseQuantity(supplyId);
      },
      onDecrease: () {
        vm.decreaseQuantity(supplyId);
      },
    ),
  ]);
}

_priceInfoCard(Supplies? suppliesDetails) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height: 6,
      ),
      Text(
        "\$ ${suppliesDetails?.supplyVariants?.first.sellingPrice} - \$ ${suppliesDetails?.supplyVariants?.last.sellingPrice}",
        style: TextStyles.semiBold(fontSize: 20, color: AppColors.primaryColor),
      ),
      Text("Price varies by selected size",
          style: TextStyles.medium2(color: Colors.grey.shade700)),
    ],
  );
}

_infoDetailColumn(Supplies? suppliesDetails) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _infoRow("Product ID", "N/A"),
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

_varientText(String title, String value, {double price = 0.0}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 76,
          child: Text(title,
              style: TextStyles.medium2(color: Colors.grey.shade700)),
        ),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.bold2(),
                ),
              ),
              if (price != 0.0)
                Flexible(
                  child: Text(
                    " \$ ${price.toStringAsFixed(2)}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.regular1(
                        color: AppColors.primaryColor,
                        decoration: TextDecoration.lineThrough),
                  ),
                )
            ],
          ),
        ),
      ],
    ),
  );
}

bool _offerEligiable(
    String type, Tiers? matchedTier, ScopedPromotions? categoryType) {
  if (categoryType?.type == PromotionType.categoryDiscount.value ||
      categoryType?.type == PromotionType.brandDiscount.value) {
    return true;
  } else {
    if (type == PromotionType.percentageDiscount.value && matchedTier != null)
      return true;
    if (type == PromotionType.bulkAndVolumeDiscount.value &&
        matchedTier != null) return true;
    if (type == PromotionType.fixedAmountDiscount.value) return true;
    if (type == PromotionType.buyXGetYOff.value && matchedTier != null)
      return true;
    if (type == PromotionType.buyXGetYFree.value && matchedTier != null)
      return true;
    if (type == PromotionType.clearanceDiscount.value) return true;
    return false;
  }
}

double _offerPrice(
    String type, double price, int discount, ScopedPromotions? categoryType) {
  if (categoryType?.type == PromotionType.categoryDiscount.value ||
      categoryType?.type == PromotionType.brandDiscount.value) {
    return price * (1 - (categoryType?.config?.percentOff ?? 0) / 100);
  } else {
    if (type == PromotionType.percentageDiscount.value) {
      return price * (1 - discount / 100);
    } else if (type == PromotionType.fixedAmountDiscount.value) {
      return price - discount;
    } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
      return price * (1 - discount / 100);
    } else if (type == PromotionType.buyXGetYOff.value) {
      return price * (1 - discount / 100);
    } else if (type == PromotionType.clearanceDiscount.value) {
      return price * (1 - (discount / 100));
    }
    return price;
  }
}

int _discount(
    String type, Tiers? matchedTier, SupplyPromotion? supplyPromotion) {
  if (type == PromotionType.percentageDiscount.value) {
    return matchedTier?.d ?? 0;
  } else if (type == PromotionType.fixedAmountDiscount.value) {
    return supplyPromotion?.config?.amountOff ?? 0;
  } else if (type == PromotionType.bulkAndVolumeDiscount.value) {
    return matchedTier?.d ?? 0;
  } else if (type == PromotionType.buyXGetYOff.value) {
    return matchedTier?.discountPct ?? 0;
  } else if (type == PromotionType.clearanceDiscount.value) {
    return supplyPromotion?.config?.percentOff ?? 0;
  }
  return 0;
}
