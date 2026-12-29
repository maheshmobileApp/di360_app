import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/local_storage_const.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/core/app_mixin.dart';
import 'package:di360_flutter/data/local_storage.dart';
import 'package:di360_flutter/feature/login/widgets/payment_required_popup.dart';
import 'package:di360_flutter/feature/view_profile/view/professinoal_basic_info.dart';
import 'package:di360_flutter/feature/view_profile/view/professional_contact_info.dart';
import 'package:di360_flutter/feature/view_profile/view/professional_detail_info.dart';
import 'package:di360_flutter/feature/view_profile/view/professional_personal_details.dart';
import 'package:di360_flutter/feature/view_profile/view_model/view_profile_view_model.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/widgets/app_button.dart';
import 'package:di360_flutter/widgets/appbar_title_back_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfessionalViewProfileScreen extends StatelessWidget
    with BaseContextHelpers {
  ProfessionalViewProfileScreen({super.key});
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    final provider = context.read<ViewProfileViewModel>();
    return WillPopScope(
        onWillPop: () async {
          final profileComplete = await LocalStorage.getBoolValue(
              LocalStorageConst.profileCompleted);
          if (profileComplete == true) {
            return true;
          } else {
            await viewProfileAlertPopup(context);
            return false;
          }
        },
        child: Scaffold(
            backgroundColor: AppColors.whiteColor,
            appBar: AppbarTitleBackIconWidget(
                title: 'View Profile',
                backAction: () async {
                  final profileComplete = await LocalStorage.getBoolValue(
                      LocalStorageConst.profileCompleted);
                  return profileComplete == true
                      ? navigationService.goBack()
                      : await viewProfileAlertPopup(context);
                }),
            body: SingleChildScrollView(
                child: Form(
              key: _formKey,
              child: Column(children: [
                _sectionTitle('Basic Info', const ProfessinoalBasicInfo()),
                _sectionTitle(
                    'Personal Details', const ProfessionalPersonalDetails()),
                _sectionTitle(
                    'Contact Information', const ProfessionalContactInfo()),
                _sectionTitle(
                    'Professional Details', const ProfessionalDetailInfo()),
                addVertical(20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FutureBuilder<bool>(
                        future: provider.profileCompletedValue(),
                        builder: (context, snapshot) {
                          if (snapshot.data == true) {
                            return Expanded(
                              child: AppButton(
                                  text: 'Delete My Account',
                                  height: 45,
                                  width: 180,
                                  onTap: () {
                                    showDeleteAccountDialog(context, () {
                                      provider.deleteAccount(context);
                                    });
                                  }),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                            text: 'Save & Update',
                            height: 45,
                            onTap: () async {
                              final needPayment =
                                  await LocalStorage.getBoolValue(
                                      LocalStorageConst.needPayment);
                              if (needPayment) {
                                _showPaymentPopup(context);
                                return;
                              }
                              if (_formKey.currentState!.validate()) {
                                if (provider.addressController.text.isEmpty) {
                                  scaffoldMessenger("Please enter address");
                                } else {
                                  await provider.saveProfile(context);
                                  /* await provider.updateViewProfile(context);*/
                                  await provider.getTheViewProfileData(context);
                                }
                              }
                            }),
                      ),
                    ],
                  ),
                ),
                addVertical(10)
              ]),
            ))));
  }

  void _showPaymentPopup(BuildContext context) {
    PaymentRequiredPopup.show(
      context,
    );
  }

  Widget _sectionTitle(String title, Widget? child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(title,
                style: TextStyles.medium4(color: AppColors.primaryColor)),
          ),
          Row(
            children: [
              Container(height: 2, width: 40, color: AppColors.primaryColor),
              Expanded(child: Container(height: 2, color: AppColors.geryColor))
            ],
          ),
          addVertical(10),
          Container(child: child)
        ],
      ),
    );
  }
}
