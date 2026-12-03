import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/supplies/model/checkout_response.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:flutter/material.dart';

class SelectedItemCard extends StatelessWidget {
  final SupplyCarts item;
  final bool isSelected;
  final String productId;
  final String productName;
  final String? imageUrl;

  final ValueChanged<bool?>? onChecked;
  final ValueChanged<String>? onMenuSelected;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final bool checkbox;
  final bool menuOptions;
  final bool embedded;
  final Lines? line;

  const SelectedItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.productId,
    required this.productName,
    this.imageUrl,
    this.onChecked,
    this.onMenuSelected,
    this.onIncrease,
    this.onDecrease,
    this.checkbox = true,
    this.menuOptions = true,
    this.embedded = false,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    final total = convertAmount(line?.lineTotalCents ?? 0);
    final mainPrice = convertAmount(line?.unitPriceCents ?? 0);
    final price = line?.promotionId == null
        ? convertAmount(line?.unitPriceCents ?? 0)
        : convertAmount((line?.unitPriceCents ?? 0) -
            (line?.itemDiscountCents ?? 0) / (line?.quantity ?? 0));
    final quantity = line?.quantity ?? 0;

    final content = Padding(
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
                  onChanged: (value) {
                    onChecked?.call(value);
                  },
                ),

              /// Image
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
                  imageUrl: imageUrl ?? "",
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
                      productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.bold2(),
                    ),
                    const SizedBox(height: 6),
                    _textWidget(
                        "Product Id : ", productId == "" ? "N/A" : productId),
                    _textWidget("Price : ", "\$ ${price}",),//mainPrice: mainPrice
                    _textWidget("Paid QTY : ", quantity.toString()),
                    _textWidget("Total : ", "\$ ${total}"),
                  ],
                ),
              ),
              if (menuOptions)
                PopupMenuButton<String>(
                  color: AppColors.whiteColor,
                  onSelected: onMenuSelected,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: "delete",
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text("Delete"),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),

          /* const Padding(
              padding: EdgeInsets.symmetric(
                vertical: 14,
              ),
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
                    Text(
                      "Total",
                      style: TextStyles.medium2(
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "AUD ${total.toStringAsFixed(2)}",
                      style: TextStyles.bold3(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),*/
        ],
      ),
    );

    if (embedded) return content;

    return Card(
      elevation: 2,
      color: AppColors.whiteColor,
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: content,
    );
  }

  String convertAmount(num value) {
    return (value / 100).toStringAsFixed(2);
  }

  _textWidget(String key, String value, {String mainPrice = ""}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            key,
            style: TextStyles.medium2(
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              if (mainPrice != "")
                Flexible(
                  child: Text(
                    mainPrice,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.regular1(
                      color: AppColors.greyLight,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              if (mainPrice != "") const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.bold2(
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
