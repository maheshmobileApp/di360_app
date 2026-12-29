import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductDetailCard extends StatelessWidget {
  final Supplies? suppliesDetails;

  const ProductDetailCard({
    required this.suppliesDetails,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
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
                  Text("PRODUCT INFORMATION",
                      style: TextStyles.clashSemiBold(fontSize: 18)),
                  _infoDetailColumn(suppliesDetails),
                  _priceInfoCard(suppliesDetails),
                ]),
          )),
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

_quantityCard(SuppliesViewModel vm, String supplyId) {
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text("Quantity", style: TextStyles.medium2(color: Colors.grey.shade700)),
    const SizedBox(height: 4),
    QuantityStepper(
      width: 120,
      quantity: vm.getQuantity(supplyId),
      onIncrease: () {
        vm.increaseQuantity(supplyId);
      },
      onDecrease: () {
        vm.decreaseQuantity(supplyId);
      },
    ),
    const SizedBox(height: 4),
  ]);
}

_priceInfoCard(Supplies? suppliesDetails) {
  final priceType = suppliesDetails?.priceType ?? "";
  final prices = (suppliesDetails?.supplyVariants ?? [])
      .map((v) {
        final raw =
            priceType == "exclusive" ? v.calaculatedPrice : v.sellingPrice;
        return raw is num
            ? raw.toDouble()
            : double.tryParse(raw?.toString() ?? '') ?? 0.0;
      })
      .where((p) => p > 0)
      .toList();
  if (prices.isEmpty) return const SizedBox.shrink();
  final minPrice = prices.reduce((a, b) => a < b ? a : b);
  final maxPrice = prices.reduce((a, b) => a > b ? a : b);
  final isSame = minPrice == maxPrice;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height: 6,
      ),
      Text(
        isSame ? "\$ ${minPrice.toStringAsFixed(2)}" : "\$ ${minPrice.toStringAsFixed(2)} - \$ ${maxPrice.toStringAsFixed(2)}",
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
