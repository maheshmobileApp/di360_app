import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/widgets/appbar_title_back_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:provider/provider.dart';

class SecureOnlinePaymentView extends StatelessWidget {
  const SecureOnlinePaymentView({super.key});

  static const Color primaryColor = AppColors.primaryColor;
  static const Color textColor = Color(0xFF192235);
  static const Color greyColor = Color(0xFF7C8799);

  Future<void> _handlePayment(
    BuildContext context,
    SuppliesViewModel vm,
  ) async {
    try {
      // Step 2: Place order — claims stock, creates PaymentIntent
      await vm.checkoutPlace(context);

      if (!context.mounted) return;

      final placeRes = vm.checkoutPlaceRes;
      final clientSecret = placeRes?.payment?.clientSecret ?? '';
      final stripeAccountId = placeRes?.payment?.stripeAccountId ?? '';
      final id = placeRes?.id ?? '';

      if (clientSecret.isEmpty) {
        scaffoldMessenger('Payment session not found. Please try again.');
        return;
      }
      print("*************$clientSecret");

      // Step 3: Confirm payment with Stripe SDK
      Stripe.stripeAccountId =
          stripeAccountId.isNotEmpty ? stripeAccountId : null;

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Dental Interface 360',
          style: ThemeMode.light,
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      if (!context.mounted) return;

      // Step 4: Poll payment status until PAID
      await vm.paymentStatus(id, context);

      if (!context.mounted) return;

      if (vm.paymentStatusRes?.paymentStatus == 'PAID') {
        scaffoldMessenger('Payment completed successfully.');
        navigationService.navigateTo(RouteList.orderSuccessScreen);
      } else {
        scaffoldMessenger(
            'Payment is not confirmed yet. Please try again later.');
      }
    } on StripeException catch (e) {
      if (!context.mounted) return;
      if (e.error.code == FailureCode.Canceled) {
        scaffoldMessenger('Payment cancelled.');
      } else {
        scaffoldMessenger(e.error.localizedMessage ?? 'Payment failed.');
      }
    } catch (e) {
      if (!context.mounted) return;
      scaffoldMessenger('Something went wrong. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
    final data = vm.onlinePaymentRes;
    final totalAmount = (data?.amountCents?.toDouble() ?? 0.0) / 100.0;
    //final secretCode = data?.payment?.clientSecret ?? "";

    final formattedAmount = 'A\$${totalAmount.toStringAsFixed(2)}';

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppbarTitleBackIconWidget(
            title: 'Secure Payment',
            backAction: () {
              showAlertMessage(context);
            }),
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: _buildAmountCard(formattedAmount),
              ),
              Spacer(),
              _buildBottomButtons(context, vm, formattedAmount, ""),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFE9D9), Color(0xFFFFF7DC)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: const Text('🔒', style: TextStyle(fontSize: 25)),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure Payment',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: textColor),
                ),
                SizedBox(height: 6),
                Text(
                  'Your payment is processed securely via Stripe.',
                  style: TextStyle(fontSize: 13, color: greyColor, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard(String formattedAmount) {
    return Container(
      width: double.infinity,
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFDDC4)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text('Amount to pay',
                style: TextStyle(fontSize: 16, color: textColor)),
          ),
          Text(
            formattedAmount,
            style: const TextStyle(
                fontSize: 21, fontWeight: FontWeight.w700, color: textColor),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context, SuppliesViewModel vm,
      String formattedAmount, String secretCode) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: () async {
                showAlertMessage(context);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: textColor,
                minimumSize: const Size(82, 54),
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Back', style: TextStyle(fontSize: 15)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () => _handlePayment(context, vm),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Pay $formattedAmount',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

showAlertMessage(BuildContext context) {
  return showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
            backgroundColor: AppColors.whiteColor,
            title: Text("Leave Payment ?",
                style: TextStyles.medium3(color: AppColors.black)),
            content: Text(
                "Your payment has not been completed. Are you sure you want to leave this screen? If you leave now, you may need to restart the payment process.",
                style: TextStyles.medium3(color: AppColors.black)),
            actions: [
              TextButton(
                  onPressed: () async {
                    navigationService.goBack();
                    navigationService.goBack();
                  },
                  child: Text("Leave", style: TextStyles.medium3())),
              TextButton(
                  onPressed: () {
                    navigationService.goBack();
                  },
                  child: Text("Stay", style: TextStyles.medium3())),
            ]);
      });
}
