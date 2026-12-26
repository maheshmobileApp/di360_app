import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/feature/supplies/widgets/network_image_widget.dart';
import 'package:di360_flutter/feature/supplies_enquiries/model/supplies_enquiries_details_res.dart';
import 'package:di360_flutter/feature/supplies_enquiries/widgets/full_screen_image_view.dart';
import 'package:di360_flutter/feature/supplies_enquiries/view_model/supplies_enquiries_view_model.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/user_role_enum.dart';
import 'package:di360_flutter/widgets/app_bar_widget.dart';
import 'package:di360_flutter/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SuppliesEnquiriesDetailView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesEnquiriesViewModel>();
    final data = vm.suppliesEnquiriesDetailsData?.supplyEnquiriesByPk;
    return Scaffold(
      appBar: AppBarWidget(
        title: "Supplies Enquiries Details",
        notification: false,
        logo: false,
        searchWidget: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _productDetails(data, context, vm),
          ],
        ),
      ),
    );
  }
}

Widget _productDetails(SupplyEnquiriesByPk? data, BuildContext context,
    SuppliesEnquiriesViewModel vm) {
  return Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("1. Product Details",
                style: TextStyles.clashSemiBold(fontSize: 16)),
            const SizedBox(height: 10),
            _textWidget("Product Name", data?.supply?.name ?? ""),
            _textWidget("Brand", data?.supply?.supplyBrand?.name ?? ""),
            _textWidget("Category", data?.supply?.supplyCategory?.name ?? ""),
            _textWidget(
                "Sub Category", data?.supply?.supplySubCategory?.name ?? ""),
            _textWidget("Price",
                data?.supplyVariant?.sellingPrice?.toStringAsFixed(0) ?? ""),
            _image(data?.supply?.image?.firstOrNull?.url ?? "", context)
          ],
        ),
      ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("2. Enquire Details",
                style: TextStyles.clashSemiBold(fontSize: 16)),
            const SizedBox(height: 10),
            _textWidget("Message", data?.message ?? ""),
            _textWidget("Reply", data?.reply ?? ""),
            if (data?.attachments?.length != 0 &&
                data?.attachments?.length != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Attachments",
                      style: TextStyles.clashSemiBold(fontSize: 14)),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data?.attachments?.length ?? 0,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 images per row
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      return _image(
                        data?.attachments?[index].url ?? "",
                        context,
                      );
                    },
                  ),
                ],
              ),
            const SizedBox(height: 10),
            if (data?.replyAttachments?.length != 0 &&
                data?.replyAttachments?.length != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Reply Attachments ${data?.replyAttachments?.length}",
                      style: TextStyles.clashSemiBold(fontSize: 14)),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data?.replyAttachments?.length ?? 0,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 images per row
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      return _image(
                        data?.replyAttachments?[index].url ?? "",
                        context,
                      );
                    },
                  )
                ],
              ),
            if (vm.userType == UserRole.supplier.value)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomRoundedButton(
                    text: "Send Response",
                    onPressed: () {
                      vm.clearReply();
                      navigationService.navigateToWithParams(
                          RouteList.sendReplyScreen,
                          params: {
                            "id": data?.id ?? "",
                          });
                    },
                    backgroundColor: AppColors.primaryColor,
                    textColor: AppColors.whiteColor,
                    height: 42,
                    fontSize: 14,
                  ),
                ],
              )
          ],
        ),
      )
    ],
  );
}

Widget _image(String url, BuildContext context) {
  return GestureDetector(
    onTap: () {
      if (url.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenImageView(
              imageUrl: url,
            ),
          ),
        );
      }
    },
    child: Container(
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
        imageUrl: url,
        fit: BoxFit.contain,
        borderRadius: const BorderRadius.all(
          Radius.circular(10),
        ),
      ),
    ),
  );
}

Widget _textWidget(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF828181),
            ),
          ),
        ),
        const Text(
          " : ",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF828181),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
