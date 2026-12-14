import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies/widgets/quantity_stepper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FreeItemCard extends StatelessWidget {
  final SupplyPromotionItemsTwo? item;
  final List<SupplyCarts> supplyCarts;
  final String promotionId;
  final String productId;
  final String supplyVariantId;
  final String supplyCartId;
  final int freeQty;
  final int selectedQty;

  const FreeItemCard({
    super.key,
    required this.item,
    required this.supplyCarts,
    required this.promotionId,
    required this.productId,
    required this.supplyVariantId,
    required this.supplyCartId,
  required this.freeQty,
  required this.selectedQty});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
    final cartIds = supplyCartId;

    return Padding(
        padding: const EdgeInsets.all(8),
        child: Column(children: [
          /// Top Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  imageUrl: item?.supply?.image?.firstOrNull?.url ?? "",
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
                        item?.supply?.name ?? "",
                        style: TextStyles.bold2(),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                          "Variant: ${item?.supply?.supplyVariants?.firstOrNull?.title ?? "Standard"} ",
                          style:
                              TextStyles.medium2(color: AppColors.geryColor)),
                      Text(
                        "${item?.supply?.supplyVariants?.firstOrNull?.availableStock} available for free",
                        style:
                            TextStyles.medium2(color: AppColors.primaryColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "${item?.supply?.supplyVariants?.firstOrNull?.skuCode}",
                        style: TextStyles.bold2(),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          QuantityStepper(
                            width: 100,
                            height: 30,
                            quantity: vm.getFreeItemCount(
                                item?.supplyId ?? "", productId),
                            onIncrease: () async {
                              if (freeQty > selectedQty)
                              vm.increaseFreeItemCount(
                                  item?.supplyId ?? "", productId,
                                  supplyVariantId: supplyVariantId,
                                  supplyCartId: supplyCartId);
                            },
                            onDecrease: () async {
                              vm.decreaseFreeItemCount(
                                  item?.supplyId ?? "", productId,
                                  supplyVariantId: supplyVariantId,
                                  supplyCartId: supplyCartId);
                            },
                          ),
                          SizedBox(width: 10),
                          if (vm.getFreeItemCount(
                                  item?.supplyId ?? "", productId) >
                              0)
                            GestureDetector(
                                onTap: () async {
                                  await vm.syncProductFreeItems(
                                    cartIds,
                                    promotionId,
                                  );
                                },
                                child: Container(child: Icon(Icons.save)))
                        ],
                      ),
                    ]),
              )
            ],
          )
        ]));
  }
}
