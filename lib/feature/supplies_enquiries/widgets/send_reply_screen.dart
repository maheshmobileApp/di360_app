import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/feature/supplies/widgets/app_button.dart';
import 'package:di360_flutter/feature/supplies_enquiries/view_model/supplies_enquiries_view_model.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/widgets/appbar_title_back_icon_widget.dart';
import 'package:di360_flutter/widgets/custom_button.dart';
import 'package:di360_flutter/widgets/image_picker_field.dart';
import 'package:di360_flutter/widgets/input_text_feild.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SendReplyScreen extends StatelessWidget {
  final String id;
 
  const SendReplyScreen(
      {super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesEnquiriesViewModel>();

    return PopScope(
      canPop: true,
      child: Scaffold(
        appBar: AppbarTitleBackIconWidget(
          title: 'Send Reply',
         
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InputTextField(
                  controller: vm.replyController,
                  hintText: "Enter your reply",
                  title: "Reply",
                  maxLength: 100,
                  isRequired: true,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter reply'
                      : null,
                ),
                const SizedBox(height: 10),
                ImagePickerField(
                  title: "Attachments",
                  allowMultiple: true,
                  showPreview: true,
                  selectedFiles: vm.selectedAttachments,
                  onFilesPicked: (file) => vm.setAttachment(file),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: CustomRoundedButton(
                      text: 'Cancel',
                      height: 40,
                      backgroundColor: AppColors.timeBgColor,
                      textColor: AppColors.primaryColor,
                      onPressed: () {
                        navigationService.goBack();
                        vm.clearReply();
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: AppButton(
                        borderRadius: 30,
                        height: 40,
                        title: "Send",
                        onPressed: () async {
                          if (vm.replyController.text != "") {
                            vm.sendReply(context,id );
                          } else {
                            scaffoldMessenger("Please type your message");
                          }
                        }),
                  ),
                ])
              ],
            ),
          ),
        ),
      ),
    );
  }
}
