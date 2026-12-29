import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/feature/my_orders/model/order_history.dart';
import 'package:di360_flutter/utils/date_utils.dart';
import 'package:flutter/material.dart';

class OrderHistoryCard extends StatelessWidget {
  final Rows? item;

  OrderHistoryCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Supplier name and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [],
          ),

          // Serial number and name
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: _buildDetail('Date & Time',
                      DateFormatUtils.formatDateTime(item?.createdAt ?? ""))),
              Expanded(
                  child: _buildDetail(
                      'Invoice Number', item?.invoiceNumber ?? "")),
            ],
          ),

          const SizedBox(height: 8),

          // Email and phone
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: _buildDetail(
                      'Postal Service', item?.postalService ?? "")),
              Expanded(
                child:
                    _buildDetail('Tracking Number', item?.trackingNumber ?? ""),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ABN and billing address
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDetail(
                    'Sent QTY',
                    item?.sentQuantity != null
                        ? item?.sentQuantity.toString() ?? ""
                        : "-"),
              ),
              Expanded(
                child:
                    _buildDetail('Status', item?.statusLabel ?? "", chip: true),
              ),
            ],
          ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                    child: _buildDetail(
                        'Activity', item?.activityLabel ?? "")),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusText(String type) {
    if (type == 'ORDER_PLACED') {
      return "Placed";
    } else if (type == 'VERIFICATION_APPROVED') {
      return "Approved";
    } else if (type == 'DISPATCH_CREATED') {
      return "Completed";
    } else if (type == "PAYMENT_CANCELLED") {
      return "Cancelled";
    } else if (type == "PAYMENT_SUCCEEDED") {
      return "Payment Succeeded";
    }
    return "";
  }

  String _activityText(String type) {
    if (type == 'ORDER_PLACED') {
      return "Order Placed";
    } else if (type == 'VERIFICATION_APPROVED') {
      return "Account Approved";
    } else if (type == 'DISPATCH_CREATED') {
      return "Fully Dispatched";
    } else if (type == "PAYMENT_CANCELLED") {
      return "Payment Cancelled";
    } else if (type == "PAYMENT_SUCCEEDED") {
      return "Payment Succeeded";
    }
    return "";
  }

  Widget chipWidget(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: _getColor(text).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyles.medium2(
          color: _getColor(text),
        ),
      ),
    );
  }

  Color _getColor(String text) {
    if (text == "Existing" || text == "ONLINE" || text == "COMPLETED") {
      return AppColors.greenColor;
    } else if (text == "CONFIRMED") {
      return AppColors.greenColor;
    } else if (text == "NEW") {
      return AppColors.blueColor;
    } else if (text == "CANCELLED" || text == "Deleted") {
      return AppColors.redColor;
    } else if (text == "Completed" || text == "Confirmed" || text == "Approved") {
      return AppColors.greenColor;
    }else {
      return AppColors.primaryColor;
    }
  }

  Widget _buildDetail(String label, String value, {bool chip = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF98A2B3),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          chip == false
              ? Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF344054),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              : chipWidget(value),
        ],
      ),
    );
  }
}
