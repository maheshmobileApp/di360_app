import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/checkout_response.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrderSummaryCard extends StatelessWidget {
  final String supplier;
  final int itemsCount;
  final int uniqueCount;
  final String subTotal;
  final String total;
  final String gst;
  final String estimatedTotal;
  final int minProducts;
  final List<SupplyCarts> supplyCarts;

  const OrderSummaryCard({
    required this.supplier,
    required this.itemsCount,
    required this.uniqueCount,
    required this.subTotal,
    required this.total,
    required this.gst,
    required this.estimatedTotal,
    required this.minProducts,
    required this.supplyCarts,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
    final shipping = vm.checkoutResponse;
    final double shippingCost = vm.shippingMethod == "express"
        ? (vm.shippingChargesData?.freightRanges?.isNotEmpty == true
            ? (vm.shippingChargesData!.freightRanges!.first.expressPostCost ??
                    25)
                .toDouble()
            : 25.00)
        : (minProducts - uniqueCount == 0)
            ? 0.0
            : (vm.shippingChargesData?.freightRanges?.isNotEmpty == true
                ? (vm.shippingChargesData!.freightRanges!.first.shippingCost ??
                        25)
                    .toDouble()
                : 25.00);
    final totalPrice =
        ((double.tryParse(total) ?? 0) + shippingCost).toStringAsFixed(2);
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
                  Text('Order Summary',
                      style: TextStyles.clashSemiBold(fontSize: 18)),
                  _infoDetailColumn(
                      supplier,
                      itemsCount,
                      uniqueCount,
                      subTotal,
                      gst,
                      shippingCost.toStringAsFixed(2),
                      estimatedTotal,
                      vm,
                      totalPrice,
                      minProducts,
                      shipping,
                      context,
                      supplyCarts)
                ]),
          )),
    );
  }
}

_infoDetailColumn(
    String? supplier,
    int itemsCount,
    int uniqueCount,
    String? subtotal,
    String? gst,
    dynamic shippingCost,
    String estimatedTotal,
    SuppliesViewModel vm,
    String total,
    int minProducts,
    CheckoutResponse? shipping,
    BuildContext context,
    List<SupplyCarts> supplyCarts) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _infoRow("Supplier", supplier ?? ''),
      _infoRow("Total Selected Items", itemsCount.toString()),
      _appliedPromotions(shipping?.lines ?? [], supplyCarts),
      Divider(),
      _shippingMethod(vm, (minProducts - uniqueCount), shipping, context),
      Divider(),
      _infoRow("Items (Inc GST)",
          "\$ ${convertAmount(shipping?.subTotalCents ?? 0)}"),
      if (shipping?.orderDiscountCents != 0 &&
          shipping?.orderDiscountCents != null)
        Column(
          children: [
            _infoRow("Spend & Save discount)",
                "- \$ ${convertAmount(shipping?.orderDiscountCents ?? 0)}"),
            _spendAndSaveContainer(shipping?.orderDiscountCents ?? 0),
          ],
        ),
      _infoRow(
          "Shipping Cost",
          shipping?.deliveryCents != 0
              ? "\$ ${convertAmount(shipping?.deliveryCents ?? 0)}"
              : "Free"),
      Divider(),
      _infoRow2(
          "Total (Inc GST)", "\$ ${convertAmount(shipping?.totalCents ?? 0)}"),
      _infoRow("GST included in total",
          "\$ ${convertAmount(shipping?.gstCents ?? 0)}"),
    ],
  );
}

_appliedPromotions(List<Lines>? lines, List<SupplyCarts> supplyCarts) {
  final listOfPromotions = lines
          ?.where((line) =>
              line.promotionId != null &&
              line.isFree != true &&
              line.promotionType != PromotionType.buyXGetYFree.value)
          .toList() ??
      [];
  final freeItemsSummary = _getFreeItemsSummary(supplyCarts);
  if (listOfPromotions.isEmpty &&
      (freeItemsSummary == null || freeItemsSummary.eligible == 0)) {
    return const SizedBox.shrink();
  }

  return Container(
    decoration: BoxDecoration(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.greenColor.withOpacity(0.3)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.local_offer, color: AppColors.greenColor, size: 20),
              Text(
                "Applied Promotions", // (${listOfPromotions.length})",
                style: TextStyles.semiBold(color: AppColors.greenColor),
              ),
            ],
          ),
          SizedBox(
            height: 4,
          ),
          ...listOfPromotions.map((line) {
            final discountType = line.promotionType ?? '';
            final isFree = line.isFree ?? false;
            final discountText = _discountText(
                discountType, line.itemDiscountCents ?? 0,
                quantity: line.quantity ?? 1,
                grossCents: line.grossCents,
                isFree: isFree);

            return Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  discountText,
                  style: TextStyles.medium2(color: AppColors.black),
                ),
              ],
            );
          }),
          if (freeItemsSummary != null && freeItemsSummary.eligible != 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${freeItemsSummary.selected} free items selected ",
                  style: TextStyles.medium2(color: AppColors.black),
                ),
                Text(
                  "${freeItemsSummary.selected}/${freeItemsSummary.eligible} free",
                  style: TextStyles.bold2(color: AppColors.greenColor),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

_FreeItemsSummary? _getFreeItemsSummary(List<SupplyCarts> supplyCarts) {
  var hasFreePromotion = false;
  var selectedCount = 0;
  var eligibleCount = 0;

  for (final cart in supplyCarts) {
    final promotionItems = cart.supply?.supplyPromotionItems ?? [];
    final promotionId = cart.supplyPromotionId;
    final promotionItem = promotionId != null && promotionId.isNotEmpty
        ? promotionItems
            .where((item) => item.supplyPromotion?.id == promotionId)
            .firstOrNull
        : promotionItems
            .where((item) =>
                item.supplyPromotion?.isActive == true &&
                item.supplyPromotion?.type == PromotionType.buyXGetYFree.value)
            .firstOrNull;
    final promotion = promotionItem?.supplyPromotion;
    if (promotion?.isActive != true ||
        promotion?.type != PromotionType.buyXGetYFree.value) {
      continue;
    }

    hasFreePromotion = true;
    selectedCount += (cart.supplyCartFreeItems ?? []).fold<int>(
      0,
      (total, freeItem) => total + (freeItem.quantity ?? 0),
    );

    final quantity = cart.quantity ?? 0;
    final matchedTier = (promotion?.config?.tiers ?? [])
        .where((tier) => ((tier.buyQty as num?)?.toInt() ?? 0) <= quantity)
        .fold<Tiers?>(
      null,
      (best, tier) {
        final tierBuyQty = (tier.buyQty as num?)?.toInt() ?? 0;
        final bestBuyQty = (best?.buyQty as num?)?.toInt() ?? 0;
        return best == null || tierBuyQty > bestBuyQty ? tier : best;
      },
    );
    final buyQty = (matchedTier?.buyQty as num?)?.toInt() ?? 0;
    final freeQty = (matchedTier?.freeQty as num?)?.toInt() ?? 0;
    if (buyQty > 0) {
      eligibleCount += (quantity ~/ buyQty) * freeQty;
    }
  }

  if (!hasFreePromotion) return null;
  return _FreeItemsSummary(
    selected: selectedCount,
    eligible: eligibleCount,
  );
}

class _FreeItemsSummary {
  final int selected;
  final int eligible;

  const _FreeItemsSummary({
    required this.selected,
    required this.eligible,
  });
}

String _discountText(
  String discountType,
  int discountCents, {
  int quantity = 1,
  int? grossCents,
  bool isFree = false,
}) {
  if (discountType == PromotionType.percentageDiscount.value) {
    if (grossCents == null || grossCents == 0) return "";

    final percentage = (discountCents / grossCents) * 100;
    return "${percentage.toStringAsFixed(0)}% discount applied";
  } else if (discountType == PromotionType.fixedAmountDiscount.value) {
    final perUnitDiscount = discountCents ~/ quantity;
    return "\$${convertAmount(perUnitDiscount)} discount applied";
  } else if (discountType == PromotionType.bulkAndVolumeDiscount.value) {
    if (grossCents == null || grossCents == 0) return "";

    final percentage = (discountCents / grossCents) * 100;
    return "${percentage.toStringAsFixed(0)}% volume discount applied";
  } else if (discountType == PromotionType.buyXGetYOff.value) {
    if (grossCents == null || grossCents == 0) return "";

    final percentage = (discountCents / grossCents) * 100;
    return "${percentage.toStringAsFixed(0)}% off $quantity units";
  } else if (discountType == PromotionType.categoryDiscount.value ||
      discountType == PromotionType.brandDiscount.value) {
    if (grossCents == null || grossCents == 0) return "";

    final percentage = (discountCents / grossCents) * 100;
    return "${percentage.toStringAsFixed(0)}% discount applied";
  } else if (discountType == PromotionType.clearanceDiscount.value) {
    if (grossCents == null || grossCents == 0) return "";

    final percentage = (discountCents / grossCents) * 100;
    return "${percentage.toStringAsFixed(0)}% discount applied";
  } else if (discountType == PromotionType.buyXGetYFree.value && isFree) {
    return "Free Promotion";
  }

  return "";
}

_shippingMethod(SuppliesViewModel vm, int itemsCount,
    CheckoutResponse? shipping, BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Shipping Method', style: TextStyles.clashSemiBold(fontSize: 14)),
      SizedBox(
        height: 8,
      ),
      _methodCard(() async {
        vm.setShippingMethod("standard");
        await vm.checkoutPreview(
            context, shipping?.supplierId ?? "", "STANDARD");
      },
          "Standard delivery",
          shipping?.shipping?.standardCents != 0
              ? "\$ ${convertAmount(shipping?.shipping?.standardCents ?? 0)}"
              : "Free",
          shipping?.shipping?.stdEstDelivery ?? "",
          Icons.local_shipping,
          shipping?.shipping,
          "Estimated",
          type: vm.shippingMethod == "standard",
          info: shipping?.shipping?.reason ?? ""),
      SizedBox(
        height: 8,
      ),
      _methodCard(() async {
        if (shipping?.shipping?.expressAvailable == true) {
          vm.setShippingMethod("express");
          await vm.checkoutPreview(
              context, shipping?.supplierId ?? "", "EXPRESS");
        } else {
          scaffoldMessenger("This supplier doesn't offer express post.");
        }
      },
          "Express Post",
          shipping?.shipping?.expressCents != 0
              ? "\$ ${convertAmount(shipping?.shipping?.expressCents ?? 0)}"
              : "Unavailable",
          shipping?.shipping?.expressEta ?? "",
          Icons.bolt,
          shipping?.shipping,
          "This supplier doesn't offer express post.",
          type: vm.shippingMethod == "express")
    ],
  );
}

String convertAmount(num value) {
  return (value / 100).toStringAsFixed(2);
}

Widget _methodCard(VoidCallback onTap, String title, String cost, String time,
    IconData? icon, Shipping? shipping, String msg,
    {required bool type, String? info = ""}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
          color: type
              ? AppColors.primaryColor.withOpacity(0.1)
              : AppColors.whiteColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
              color: type ? AppColors.primaryColor : AppColors.greysecond)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: type ? AppColors.primaryColor : const Color(0xFFF5F6F8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: type ? AppColors.whiteColor : Color(0xFF7A8290),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        cost,
                        style: TextStyle(
                          color: cost == "Free"
                              ? AppColors.greenColor
                              : AppColors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  if (time != "")
                    Text(
                      "Estimated $time",
                      style: TextStyle(
                        color: AppColors.geryColor,
                        fontSize: 14,
                      ),
                    ),
                  if (msg != "")
                    Text(
                      msg,
                      style: TextStyle(
                        color: AppColors.geryColor,
                        fontSize: 14,
                      ),
                    ),
                  if (info != null && info.isNotEmpty)
                    Text(
                      info,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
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

_spendAndSaveContainer(int discountCents) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.greenColor.withOpacity(0.1),
        border: Border.all(color: AppColors.greenColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Spend & Save ",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.greenColor,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.greenColor.withOpacity(0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "\$ ${convertAmount(discountCents)} off",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

_infoRow2(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyles.bold2(color: Colors.grey.shade700)),
        Text(value, style: TextStyles.bold3(color: AppColors.primaryColor)),
      ],
    ),
  );
}
