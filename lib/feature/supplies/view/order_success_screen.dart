import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/widgets/app_button.dart';
import 'package:di360_flutter/widgets/appbar_title_back_icon_widget.dart';
import 'package:flutter/material.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppbarTitleBackIconWidget(
          title: '',
          backAction: () {
            scaffoldMessenger("Click on Continue Shopping");
          },
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.primaryColor,
                  size: 100,
                ),
                SizedBox(height: 20),
                Text(
                  'Order placed successfully!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Thank you for choosing us. Your purchase means a lot to us.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 30),
                AppButton(
                  onTap: () async {
                    navigationService.pushNamedAndRemoveUntil(
                      RouteList.suppliesMarketPlace,
                    );
                  },
                  text: 'Continue Shopping',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
