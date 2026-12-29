import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:flutter/material.dart';

class StockStatusWidget extends StatelessWidget {
  final int stock;

  const StockStatusWidget({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          
          decoration: BoxDecoration(
            color: stock == 0 ? AppColors.redColor: AppColors.greenColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            stock == 0 ? Icons.close: Icons.check,
            color: Colors.white,
            size: 14,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          stock == 0 ? "Out of stock": "In Stock",
          style: TextStyles.medium1(color: stock == 0 ? AppColors.redColor: AppColors.greenColor),
        ),
      ],
    );
  }
}


