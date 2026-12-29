import 'package:di360_flutter/common/validations/validate_mixin.dart';
import 'package:di360_flutter/core/app_mixin.dart';
import 'package:di360_flutter/feature/view_profile/view_model/view_profile_view_model.dart';
import 'package:di360_flutter/widgets/address_auto_fill_widget.dart';
import 'package:di360_flutter/widgets/input_text_feild.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class ContactInfo extends StatelessWidget
    with BaseContextHelpers, ValidationMixins {
  @override
  Widget build(BuildContext context) {
    final viewProfileVM = Provider.of<ViewProfileViewModel>(context);

    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          InputTextField(
              controller: viewProfileVM.firstNameController,
              hintText: "First Name",
              isRequired: true,
              title: "First Name",
              validator: validateFirstName),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.middleNameController,
              hintText: "Middle Name",
              title: "Middle Name"),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.lastNameController,
              hintText: "Last Name",
              isRequired: true,
              title: "Last Name",
              validator: validateLastName),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.faxNumberController,
              hintText: "Fax Number",
              maxLength: 30,
              title: "Fax Number"),
          /*  addVertical(10),
          InputTextField(
              controller: viewProfileVM.alternateEmailController,
              hintText: "Alternate Email",
              title: "Alternate Email"),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.alternatePhoneNoController,
              hintText: "Alternate Phone Number",
              title: "Alternate Phone Number",
              maxLength: 9,
              keyboardType: TextInputType.number,
              validator: validateOptionalPhoneNumber),*/
          addVertical(10),
          AddressAutoFillWidget(
              controller: viewProfileVM.addressController,
              focusNode: viewProfileVM.addressFocusNode1,
              itemClick: (val) async =>
                  await viewProfileVM.getPlaceDetails(val.placeId)),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.addressLineOneController,
              hintText: "Address Line 1",
              title: "Address Line 1"),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.addressLineTwoController,
              hintText: "Address Line 2",
              title: "Address Line 2"),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.landmarkController,
              hintText: "Landmark",
              title: "Landmark"),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.cityController,
              hintText: "City",
              title: "City",
              isRequired: true,
              validator: validateCity),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.stateController,
              hintText: "State",
              title: "State",
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]'))
              ],
              keyboardType: TextInputType.text),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.countryController,
              hintText: "Country",
              title: "Country"),
          addVertical(10),
          InputTextField(
              controller: viewProfileVM.zipCodeController,
              hintText: "Enter post code",
              title: "Post Code"),
          addVertical(10)
        ]));
  }
}
