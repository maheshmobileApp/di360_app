import 'dart:io';

import 'package:di360_flutter/common/constants/local_storage_const.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/common/validations/validate_mixin.dart';
import 'package:di360_flutter/core/api_constants.dart';
import 'package:di360_flutter/core/google_places_headers.dart';
import 'package:di360_flutter/core/http_service.dart';
import 'package:di360_flutter/data/local_storage.dart';
import 'package:di360_flutter/feature/add_directors/model/get_business_type_res.dart';
import 'package:di360_flutter/feature/add_directors/repository/add_director_repository_impl.dart';
import 'package:di360_flutter/feature/add_directors/view_model/add_director_view_model.dart';
import 'package:di360_flutter/feature/view_profile/model/practice_view_profile_res.dart';
import 'package:di360_flutter/feature/view_profile/model/professional_view_profile_res.dart';
import 'package:di360_flutter/feature/view_profile/model/save_profile_res.dart';
import 'package:di360_flutter/feature/view_profile/model/view_profile_data.dart';
import 'package:di360_flutter/feature/view_profile/repository/view_profile_repo_impl.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/email_phone_visiable_enums.dart';
import 'package:di360_flutter/utils/loader.dart';
import 'package:di360_flutter/utils/date_utils.dart' as di360_date_utils;
import 'package:di360_flutter/utils/permissions_enum.dart';
import 'package:di360_flutter/utils/user_role_enum.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ViewProfileViewModel extends ChangeNotifier with ValidationMixins {
  final ViewProfileRepoImpl repo = ViewProfileRepoImpl();
  final HttpService _http = HttpService();
  AddDirectorRepositoryImpl addDirectorRepositoryImpl =
      AddDirectorRepositoryImpl();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final businessEmailController = TextEditingController();
  final websiteUrlController = TextEditingController();
  final aboutUsController = TextEditingController();
  final phoneNoController = TextEditingController();
  final businessNameController = TextEditingController();
  final abnNumberController = TextEditingController();
  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final businessPhoneNoController = TextEditingController();
  final faxNumberController = TextEditingController();
  final alternateEmailController = TextEditingController();
  final alternatePhoneNoController = TextEditingController();
  final addressController = TextEditingController();
  final addressLineOneController = TextEditingController();
  final addressLineTwoController = TextEditingController();
  final cityController = TextEditingController();
  final landmarkController = TextEditingController();
  final countryController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final aphraNumberController = TextEditingController();
  final dateOfBirthController = TextEditingController();
  final FocusNode addressFocusNode1 = FocusNode();
  final FocusNode addressFocusNode2 = FocusNode();

  String? logoUrl;
  String? userName;
  String? gender;
  String? directoryBusinessTypeId;
  String? directoryExistsId;

  DentalSuppliersByPk? supplierViewProfileData;
  DentalPracticesByPk? practiceViewProfileData;
  DentalProfessionalsByPk? professionalViewProfileData;
  File? logoFile;

  DirectoryCategories? selectedBusineestype;
  List<DirectoryBusinessTypes> directoryBusinessTypes = [];

  String _countryCode = '+61';
  String _number = '';

  SaveProfileRes? saveProfileRes;

  String get countryCode => _countryCode;
  String get number => _number;

  String get fullPhone => '$_countryCode$_number';

  // last 3 digits
  String get lastThree =>
      _number.length >= 3 ? _number.substring(_number.length - 3) : _number;

  void setCountry(String code) {
    _countryCode = code;
    notifyListeners();
  }

  void setNumber(String value) {
    _number = value;
    notifyListeners();
  }

  String? selectedPhoneCode = "AU (+61)";
  void setPhoneCode(String value) {
    selectedPhoneCode = value;
    notifyListeners();
  }

  void setDirectoryBusinessTypeId(String value) {
    directoryBusinessTypeId = value;
    notifyListeners();
  }

  void setDirectoryExists(String id) {
    directoryExistsId = id;
    notifyListeners();
  }

  String? selectedSalutation;
  String? selectedGender;
  DateTime? scheduleDate;

  void setScheduleDate(DateTime date) {
    scheduleDate = date;
    dateOfBirthController.text =
        di360_date_utils.DateFormatUtils.formatMMDDYYYY(date.toString());
    notifyListeners();
  }

  void setSelectedBusineestype(DirectoryCategories? emp) {
    print("******************$emp");
    selectedBusineestype = emp;
    notifyListeners();
  }

  Future<void> getTheViewProfileData(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final userType = await LocalStorage.getStringVal(LocalStorageConst.type);
    if (userType == UserRole.practice.value) {
      await getPracticeViewProfileData(context);
    } else if (userType == UserRole.professional.value) {
      await getProfessionalViewProfileData(context);
    } else {
      await getSuppilerViewProfileData(context);
    }
    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Future<void> getSuppilerViewProfileData(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final res = await repo.getViewProfileData();
    if (res != null) {
      supplierViewProfileData = res;
      loadSupplierViewProfileData(supplierViewProfileData);
    }
    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Future<void> getPracticeViewProfileData(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final res = await repo.getPracticeViewProfileData();
    if (res != null) {
      practiceViewProfileData = res.dentalPracticesByPk;
      loadPracticeViewProfileData(practiceViewProfileData);
    }
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  Future<void> getProfessionalViewProfileData(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final res = await repo.getProfessionalViewProfile();
    if (res != null) {
      professionalViewProfileData = res;
      loadProfessionalViewProfileData(professionalViewProfileData);
    }
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  void loadSupplierViewProfileData(DentalSuppliersByPk? viewProfile) async {
    print("********logo${viewProfile?.logo?.url}");
    setDirectoryBusinessTypeId(viewProfile?.directoryBusinessTypeId ?? "");
    setDirectoryExists((viewProfile?.directories?.isNotEmpty == true)
        ? viewProfile?.directories?.first.id ?? ""
        : "");
    nameController.text = viewProfile?.name ?? "";
    emailController.text = viewProfile?.email ?? "";
    final phone = viewProfile?.phone ?? "";
    if (phone.startsWith('+61')) {
      selectedPhoneCode = 'AU (+61)';
      phoneNoController.text = phone.substring(3);
    } else if (phone.startsWith('+64')) {
      selectedPhoneCode = 'NZ (+64)';
      phoneNoController.text = phone.substring(3);
    } else {
      selectedPhoneCode = 'AU (+61)';
      phoneNoController.text = phone.replaceAll(RegExp(r'[^0-9]'), '');
    }
    businessNameController.text = viewProfile?.businessName ?? "";
    businessEmailController.text = viewProfile?.businessEmail ?? "";
    businessPhoneNoController.text = viewProfile?.mobileNumber ?? "";
    websiteUrlController.text = viewProfile?.websiteLink ?? "";
    abnNumberController.text = viewProfile?.abnNumber ?? "";
    firstNameController.text =
        viewProfile?.firstName ?? viewProfile?.name ?? "";
    middleNameController.text = viewProfile?.middleName ?? "";
    lastNameController.text = viewProfile?.lastName ?? "";
    faxNumberController.text = viewProfile?.faxNumber ?? "";
    alternateEmailController.text = viewProfile?.altEmail ?? "";
    alternatePhoneNoController.text = viewProfile?.altPhone ?? "";
    addressController.text = viewProfile?.address ?? "";
    addressLineOneController.text = viewProfile?.addressLineOne ?? "";
    addressLineTwoController.text = viewProfile?.addressLineTwo ?? "";
    cityController.text = viewProfile?.city ?? "";
    landmarkController.text = viewProfile?.landMark ?? "";
    countryController.text = viewProfile?.country ?? "";
    stateController.text = viewProfile?.state ?? "";
    zipCodeController.text =
        (viewProfile?.zipcode != 0) ? '${viewProfile?.zipcode ?? ""}' : "";
    setBusinessType(viewProfile?.professionType?.name);
    logoUrl = viewProfile?.logo?.url ?? "";
    logoFile = null;
    userName = viewProfile?.businessName ?? "";
    await LocalStorage.setStringVal(
        LocalStorageConst.profilePic, logoUrl ?? '');
    notifyListeners();
  }

  void loadPracticeViewProfileData(DentalPracticesByPk? viewProfile) async {
    print("********practice-logo${viewProfile?.logo?.url}");

    setDirectoryBusinessTypeId(viewProfile?.directoryBusinessTypeId ?? "");
    setDirectoryExists((viewProfile?.directories?.isNotEmpty == true)
        ? viewProfile?.directories?.first.id ?? ""
        : "");
    nameController.text = viewProfile?.name ?? "";
    emailController.text = viewProfile?.email ?? "";
    final phone = viewProfile?.phone ?? "";
    if (phone.startsWith('+61')) {
      selectedPhoneCode = 'AU (+61)';
      phoneNoController.text = phone.substring(3);
    } else if (phone.startsWith('+64')) {
      selectedPhoneCode = 'NZ (+64)';
      phoneNoController.text = phone.substring(3);
    } else {
      selectedPhoneCode = 'AU (+61)';
      phoneNoController.text = phone.replaceAll(RegExp(r'[^0-9]'), '');
    }
    businessNameController.text = viewProfile?.businessName ?? "";
    businessEmailController.text = viewProfile?.businessEmail ?? "";
    businessPhoneNoController.text = viewProfile?.mobileNumber ?? "";
    websiteUrlController.text = viewProfile?.websiteLink ?? "";
    abnNumberController.text = viewProfile?.abnNumber ?? "";
    firstNameController.text =
        viewProfile?.firstName ?? viewProfile?.name ?? "";
    middleNameController.text = viewProfile?.middleName ?? "";
    lastNameController.text = viewProfile?.lastName ?? "";
    faxNumberController.text = viewProfile?.faxNumber ?? "";
    alternateEmailController.text = viewProfile?.altEmail ?? "";
    alternatePhoneNoController.text = viewProfile?.altPhone ?? "";
    addressController.text = viewProfile?.address ?? "";
    addressLineOneController.text = viewProfile?.addressLineOne ?? "";
    addressLineTwoController.text = viewProfile?.addressLineTwo ?? "";
    cityController.text = viewProfile?.city ?? "";
    landmarkController.text = viewProfile?.landMark ?? "";
    countryController.text = viewProfile?.country ?? "";
    stateController.text = viewProfile?.state ?? "";
    zipCodeController.text =
        (viewProfile?.zipcode != 0) ? '${viewProfile?.zipcode ?? ""}' : "";
    setBusinessType(viewProfile?.professionType?.name);
    logoUrl = viewProfile?.logo?.url ?? "";
    logoFile = null;
    userName = viewProfile?.businessName ?? "";
    await LocalStorage.setStringVal(
        LocalStorageConst.profilePic, logoUrl ?? '');
    notifyListeners();
  }

  void loadProfessionalViewProfileData(
      DentalProfessionalsByPk? viewProfile) async {
    print("postcode**************${viewProfile?.zipcode ?? ""}");
    setDirectoryBusinessTypeId(viewProfile?.directoryBusinessTypeId ?? "");
    setDirectoryExists((viewProfile?.directories?.isNotEmpty == true)
        ? viewProfile?.directories?.first.id ?? ""
        : "");
    nameController.text = viewProfile?.name ?? "";
    aboutUsController.text = "";
    emailController.text = viewProfile?.email ?? "";
    final phone = viewProfile?.phone ?? "";
    if (phone.startsWith('+61')) {
      _countryCode = '+61';
      phoneNoController.text = phone.substring(3);
    } else if (phone.startsWith('+64')) {
      _countryCode = '+64';
      phoneNoController.text = phone.substring(3);
    } else {
      _countryCode = '+61';
      phoneNoController.text = phone.replaceAll(RegExp(r'[^0-9]'), '');
    }
    firstNameController.text = viewProfile?.name ?? "";
    middleNameController.text = viewProfile?.middleName ?? "";
    lastNameController.text = viewProfile?.lastName ?? "";
    alternateEmailController.text = viewProfile?.altEmail ?? "";
    alternatePhoneNoController.text = viewProfile?.altPhone ?? "";
    addressController.text = viewProfile?.address ?? "";
    addressLineOneController.text = viewProfile?.addressLineOne ?? "";
    addressLineTwoController.text = viewProfile?.addressLineTwo ?? "";
    cityController.text = viewProfile?.city ?? "";
    landmarkController.text = viewProfile?.landMark ?? "";
    countryController.text = viewProfile?.country ?? "";
    stateController.text = viewProfile?.state ?? "";
    zipCodeController.text =
        (viewProfile?.zipcode != 0) ? '${viewProfile?.zipcode ?? ""}' : "";
    if (viewProfile?.dateOfBirth != null) {
      final date = DateTime.parse(viewProfile?.dateOfBirth ?? "");
      dateOfBirthController.text =
          di360_date_utils.DateFormatUtils.formatMMDDYYYY(date.toString());
    } else {
      dateOfBirthController.text = "";
    }
    selectedSalutation = viewProfile?.salutation?.isNotEmpty ?? false
        ? '${viewProfile?.salutation ?? ""}'
        : null;
    selectedGender = viewProfile?.gender?.isNotEmpty == true
        ? viewProfile!.gender![0].toUpperCase() +
            viewProfile.gender!.substring(1).toLowerCase()
        : null;
    aphraNumberController.text = viewProfile?.aphraRegistrationNumber ?? '';
    final allCategories = directoryBusinessTypes
        .expand((bt) => bt.directoryCategories ?? [])
        .toList();
    final businessType = allCategories.firstWhere(
      (cat) => cat.name == viewProfile?.professiontype?.name,
      orElse: () => null,
    );
    if (businessType != null) {
      setSelectedBusineestype(businessType);
    }
    logoUrl = viewProfile?.profileImage?.url ?? "";
    logoFile = null;
    userName = viewProfile?.name ?? "";
    gender = viewProfile?.gender ?? "";

    await LocalStorage.setStringVal(
        LocalStorageConst.profilePic, logoUrl ?? '');
    notifyListeners();
  }

  Future<void> getBusinessTypes() async {
    final result = await addDirectorRepositoryImpl.getBusinessTypes();
    if (result?.directoryBusinessTypes != null) {
      directoryBusinessTypes = result?.directoryBusinessTypes ?? [];
    }
    notifyListeners();
  }

  Future<void> pickLogoImage(ImageSource source, BuildContext context) async {
    Loaders.circularShowLoader(context);
    final pickedFile =
        await ImagePicker().pickImage(source: source, imageQuality: 85);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final id = await LocalStorage.getStringVal(LocalStorageConst.directoryId);

    if (pickedFile != null) {
      logoFile = File(pickedFile.path);
      navigationService.goBack();
      var logo = logoFile == null
          ? null
          : await addDirectorRepositoryImpl.http.uploadImage(logoFile?.path);
      /*type == UserRole.professional.value
          ? await uploadProfessLogo(context, logo)
          : await uploadBussinessLogo(context, logo);
      if (id != "") {
        await updateDirectoryLogo(context, logo);
      }*/

      logo["file_type"] = "IMAGE";

      await savePicture(context, logo);
      logoUrl = logo?['url'] ?? "";
      await LocalStorage.setStringVal(
          LocalStorageConst.profilePic, logo?['url'] ?? "");
      Loaders.circularHideLoader(context);
      notifyListeners();
    }
  }

  Future<void> uploadBussinessLogo(BuildContext context, dynamic logo) async {
    Loaders.circularShowLoader(context);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final id = await LocalStorage.getStringVal(LocalStorageConst.userId);

    final result = await repo.uploadLogo({
      "id": id,
      "userImage": {
        "logo": logo ??
            (type == UserRole.practice.value
                ? practiceViewProfileData?.logo?.toJson()
                : supplierViewProfileData?.logo?.toJson())
      }
    });
    Loaders.circularHideLoader(context);
    if (result != null) {
      // Handle success if needed
    }
    notifyListeners();
  }

  Future<void> updateDirectoryLogo(BuildContext context, dynamic logo) async {
    Loaders.circularShowLoader(context);
    final id = await LocalStorage.getStringVal(LocalStorageConst.directoryId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);

    final variables = {
      "id": id,
      "dirObj": type == UserRole.professional.value
          ? {"profile_image": logo}
          : {"logo": logo}
    };

    await repo.updateDirectoryLogo(variables);
    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Future<void> uploadProfessLogo(BuildContext context, dynamic logo) async {
    Loaders.circularShowLoader(context);
    final id = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final result = await repo.uploadLogo({
      "id": id,
      "userImage": {"profile_image": logo}
    });
    Loaders.circularHideLoader(context);
    if (result != null) {
      // Handle success if needed
    }
    notifyListeners();
  }

  Future<void> updateViewProfile(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final phoneCode = selectedPhoneCode == "AU (+61)" ? "+61" : "+64";
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final profileCompleted =
        await LocalStorage.getBoolValue(LocalStorageConst.profileCompleted);
    final subscriptionStatus = await LocalStorage.getStringVal(
      LocalStorageConst.subscriptionStatus,
    );

    final permissionsList = await LocalStorage.getStringList(
      LocalStorageConst.permissions,
    );

    var logo = logoFile == null
        ? null
        : await addDirectorRepositoryImpl.http.uploadImage(logoFile?.path);
    Map<String, dynamic> requestData = {"id": userId};
    if (type == UserRole.practice.value) {
      requestData["practiceObj"] = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "business_name": businessNameController.text,
        "mobile_number": businessPhoneNoController.text,
        "business_email": businessEmailController.text,
        "website_link": websiteUrlController.text,
        "abn_number": abnNumberController.text,
        "address": addressController.text,
        "address_line_one": addressLineOneController.text,
        "address_line_two": addressLineTwoController.text,
        "land_mark": landmarkController.text,
        "city": cityController.text,
        "state": stateController.text,
        "country": countryController.text,
        "zipcode": int.tryParse(zipCodeController.text),
        "first_name": firstNameController.text,
        "last_name": lastNameController.text,
        "middle_name": middleNameController.text,
        "fax_number": faxNumberController.text,
        "alt_email": alternateEmailController.text,
        "alt_phone": alternatePhoneNoController.text,
        'professionType': selectedBusineestype,
        "profile_completed": true,
        "directory_business_type_id": directoryBusinessTypeId,
      };
    } else if (type == UserRole.professional.value) {
      requestData["_set"] = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "address": addressController.text,
        "address_line_one": addressLineOneController.text,
        "address_line_two": addressLineTwoController.text,
        "land_mark": landmarkController.text,
        "city": cityController.text,
        "state": stateController.text,
        "country": countryController.text,
        "zipcode": int.tryParse(zipCodeController.text),
        "aphra_registration_number": aphraNumberController.text,
        "first_name": firstNameController.text,
        "last_name": lastNameController.text,
        "middle_name": middleNameController.text,
        "gender": selectedGender?.toLowerCase(),
        "date_of_birth": dateOfBirthController.text,
        "salutation": selectedSalutation,
        "profile_completed": true,
        'professionType': selectedBusineestype,
        "directory_business_type_id":
            directoryBusinessTypeId, //"75a5e018-7763-47f7-9743-dbb233917e02",
        "profile_image": logo
      };
    } else {
      requestData["supplierObj"] = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$phoneCode${phoneNoController.text}',
        "business_name": businessNameController.text,
        "mobile_number": businessPhoneNoController.text,
        "business_email": businessEmailController.text,
        "website_link": websiteUrlController.text,
        "abn_number": abnNumberController.text,
        "address": addressController.text,
        "address_line_one": addressLineOneController.text,
        "address_line_two": addressLineTwoController.text,
        "land_mark": landmarkController.text,
        "city": cityController.text,
        "state": stateController.text,
        "country": countryController.text,
        "zipcode": int.tryParse(zipCodeController.text),
        "first_name": firstNameController.text,
        "last_name": lastNameController.text,
        "middle_name": middleNameController.text,
        "fax_number": faxNumberController.text,
        "alt_email": alternateEmailController.text,
        "alt_phone": alternatePhoneNoController.text,
        "profile_completed": true,
        'professionType': selectedBusineestype,
        "directory_business_type_id": directoryBusinessTypeId,
      };
    }

    final result = await repo.updateViewProfileData(requestData);

    final responseKey = type == UserRole.practice.value
        ? 'update_dental_practices'
        : type == UserRole.professional.value
            ? 'update_dental_professionals_by_pk'
            : 'update_dental_suppliers';

    if (result[responseKey]?['id'] != null || result[responseKey] != null) {
      type == UserRole.practice.value
          ? await getPracticeViewProfileData(context)
          : type == UserRole.professional.value
              ? await getProfessionalViewProfileData(context)
              : await getSuppilerViewProfileData(context);
      //Directory Flow
      (directoryExistsId != "")
          ? await directoryUpdateRecord(directoryExistsId ?? "", logo)
          : await directoryInsertRecord(logo);

      (profileCompleted == false &&
              (subscriptionStatus != "EXPIRED" &&
                  permissionsList
                      .contains(ModulePermission.directoryModule.value)))
          ? showAlertMessage(context,
              'Great Job! 🎉\n\nYou’ve completed your profile. \n\nWant to continue and complete your directory for better visibility?',
              onBack: () {
                directorNavigationHandle(context);
              },
              onCancel: () => navigationService
                  .pushNamedAndRemoveUntil(RouteList.dashBoard),
              yes: "Yes, Let's Go",
              no: "Maybe Later")
          : navigationService.pushNamedAndRemoveUntil(RouteList.dashBoard);
      if (profileCompleted == false) await insertDirectories();

      await LocalStorage.setBoolValue(LocalStorageConst.profileCompleted, true);
      if (type == UserRole.professional.value) updateTheDirectorViewProfile();
      await updateClient();
      await updateRecord();
      await LocalStorage.setStringVal(
          LocalStorageConst.professionId, selectedBusineestype?.id ?? "");
    }
    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Future<void> updateTheDirectorViewProfile() async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final phoneCode = selectedPhoneCode == "AU (+61)" ? "+61" : "+64";
    await repo
        .updateDirectoryFromViewProfile(type == UserRole.professional.value
            ? {
                "id": professionalViewProfileData?.directories?.isEmpty == true
                    ? ''
                    : professionalViewProfileData?.directories?.first.id,
                "changes": {
                  "name": nameController.text,
                  "email": emailController.text,
                  "phone": '$phoneCode${phoneNoController.text}',
                  "address": addressController.text,
                  "professionType": selectedBusineestype,
                  "type": type,
                  "dental_professional_id": userId,
                  "profile_image":
                      professionalViewProfileData?.profileImage?.toJson(),
                }
              }
            : {
                "id": practiceViewProfileData?.directories?.isEmpty == true
                    ? ''
                    : practiceViewProfileData?.directories?.first.id,
                "changes": {
                  "name": nameController.text,
                  "email": emailController.text,
                  "business_name": businessNameController.text,
                  "business_email": businessEmailController.text,
                  "phone": '$phoneCode${phoneNoController.text}',
                  "mobile_number": businessPhoneNoController.text,
                  "professionType": selectedBusineestype,
                  "abn_acn": abnNumberController.text,
                  "address": addressController.text,
                  "type": type,
                  if (type == UserRole.practice.value)
                    "dental_practice_id": userId
                  else
                    "dental_supplier_id": userId
                }
              });
  }

  Future<void> insertDirectories() async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final phoneCode = selectedPhoneCode == "AU (+61)" ? "+61" : "+64";

    await repo.insertDirectory(type == UserRole.professional.value
        ? {
            "object": {
              "name": nameController.text,
              "email": emailController.text,
              "phone": '$phoneCode${phoneNoController.text}',
              "address": addressController.text,
              "professionType": selectedBusineestype,
              "type": type,
              "dental_professional_id": userId,
              "profile_image":
                  professionalViewProfileData?.profileImage?.toJson(),
              "phone_visibility": VisibilityType.PRIVATE.name,
              "email_visibility": VisibilityType.PRIVATE.name,
            }
          }
        : type == UserRole.supplier.value
            ? {
                "object": {
                  "name": nameController.text,
                  "email": emailController.text,
                  "business_name": businessNameController.text,
                  "business_email": businessEmailController.text.isEmpty
                      ? null
                      : businessEmailController.text,
                  "phone": '$phoneCode${phoneNoController.text}',
                  "mobile_number": businessPhoneNoController.text,
                  "professionType": selectedBusineestype,
                  "abn_acn": abnNumberController.text,
                  "address": addressController.text,
                  "type": type,
                  "dental_supplier_id": userId,
                  "logo": supplierViewProfileData?.logo?.toJson(),
                }
              }
            : {
                "object": {
                  "name": nameController.text,
                  "email": emailController.text,
                  "business_name": businessNameController.text,
                  "business_email": businessEmailController.text.isEmpty
                      ? null
                      : businessEmailController.text,
                  "phone": '$phoneCode${phoneNoController.text}',
                  "mobile_number": businessPhoneNoController.text,
                  "professionType": selectedBusineestype,
                  "abn_acn": abnNumberController.text,
                  "address": addressController.text,
                  "type": type,
                  "dental_practice_id": userId,
                  "logo": practiceViewProfileData?.logo?.toJson(),
                }
              });
  }

  directorNavigationHandle(BuildContext context) async {
    final directorComplete =
        await LocalStorage.getBoolValue(LocalStorageConst.directoryComplete);
    directorComplete == false
        ? await context
            .read<AddDirectoryViewModel>()
            .fetchTheDirectorData(context)
        : navigationService.pushNamedAndRemoveUntil(RouteList.dashBoard);
  }

  Future<bool> profileCompletedValue() async {
    final profile =
        await LocalStorage.getBoolValue(LocalStorageConst.profileCompleted);
    return profile;
  }

  Future<void> getPlaceDetails(String placeId) async {
    if (placeId.isEmpty) return;

    final response = await Dio().get(
      'https://places.googleapis.com/v1/places/${Uri.encodeComponent(placeId)}',
      options: Options(
        headers: await GooglePlacesHeaders.create(
          fieldMask: 'addressComponents',
        ),
      ),
    );
    final data = response.data as Map<String, dynamic>;
    final components = data['addressComponents'] as List<dynamic>? ?? [];

    String? city;
    String? state;
    String? country;
    String? postalCode;
    String? landmark;

    for (final value in components) {
      final component = value as Map<String, dynamic>;
      final types = component['types'] as List<dynamic>? ?? [];
      final name = component['longText'] as String?;

      if (types.contains('administrative_area_level_2')) {
        city = name;
      } else if (types.contains('administrative_area_level_1')) {
        state = name;
      } else if (types.contains('country')) {
        country = name;
      } else if (types.contains('postal_code')) {
        postalCode = name;
      } else if (types.contains('locality')) {
        landmark = name;
      }
    }

    cityController.text = city ?? '';
    stateController.text = state ?? '';
    countryController.text = country ?? '';
    zipCodeController.text = postalCode ?? '';
    landmarkController.text = landmark ?? '';
  }

  Future<void> deleteAccount(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final result = await repo.deleteAccount();
    Loaders.circularHideLoader(context);
    if (result['delete_clients'] != null) {
      navigationService.pushNamedAndRemoveUntil(RouteList.login);
      LocalStorage.clearAllData();
      scaffoldMessenger('Delete account successfully');
    } else {
      navigationService.pushNamedAndRemoveUntil(RouteList.login);
      LocalStorage.clearAllData();
      scaffoldMessenger(result.toString());
    }
    notifyListeners();
  }

  Future<void> updateClient() async {
    print("update cleint is calling");
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);

    Map<String, dynamic> requestData = {"id": userId};
    if (type == UserRole.practice.value || type == UserRole.supplier.value) {
      requestData["changes"] = {
        "type": type,
        "business_name": businessNameController.text,
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "state": stateController.text,
        "professionType": selectedBusineestype,
        "postal_code": "",
      };
    } else if (type == UserRole.professional.value) {
      requestData["changes"] = {
        "type": type,
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "state": stateController.text,
        "professionType": selectedBusineestype?.name,
        "postal_code": "",
      };
    }
    final res = await repo.updateClient(requestData);
    if (res != null) {
      print(res);
    }
  }

  Future<void> directoryUpdateRecord(
      String directoryId, dynamic profileImage) async {
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);

    Map<String, dynamic> requestData = {"id": directoryId};
    if (type == UserRole.practice.value || type == UserRole.supplier.value) {
      requestData["changes"] = {
        "type": type,
        "business_name": businessNameController.text,
        "business_email": businessEmailController.text,
        "name": nameController.text,
        "email": emailController.text,
        "abn_acn": abnNumberController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "mobile_number": businessPhoneNoController.text,
        "professionType": selectedBusineestype,
        "address": addressController.text,
        if (type == UserRole.practice.value) "dental_practice_id": userId,
        if (type == UserRole.supplier.value) "dental_supplier_id": userId
      };
    } else if (type == UserRole.professional.value) {
      requestData["changes"] = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "address": addressController.text,
        "professionType": selectedBusineestype,
        "type": type,
        "dental_professional_id": userId,
        "profile_image": profileImage
      };
    }
    final res = await repo.directoryUpdateRecord(requestData);
    if (res != null) {
      print(res);
    }
  }

  Future<void> directoryInsertRecord(dynamic profileImage) async {
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);

    Map<String, dynamic> requestData = {};
    if (type == UserRole.practice.value || type == UserRole.supplier.value) {
      requestData["object"] = {
        "type": type,
        "business_name": businessNameController.text,
        "business_email": businessEmailController.text,
        "name": nameController.text,
        "email": emailController.text,
        "abn_acn": abnNumberController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "mobile_number": businessPhoneNoController.text,
        "professionType": selectedBusineestype,
        "logo": profileImage,
        "address": addressController.text,
        if (type == UserRole.practice.value) "dental_practice_id": userId,
        if (type == UserRole.supplier.value) "dental_supplier_id": userId,
      };
    } else if (type == UserRole.professional.value) {
      requestData["object"] = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "address": addressController.text,
        "professionType": selectedBusineestype,
        "type": type,
        "dental_professional_id": userId,
        "profile_image": profileImage
      };
    }
    final res = await repo.directoryInsertRecord(requestData);
    if (res != null) {
      print(res);
    }
  }

  Future<void> updateRecord() async {
    print("update Record is calling");
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);

    final directoryId = type == UserRole.professional.value
        ? professionalViewProfileData?.directories?.firstOrNull?.id
        : type == UserRole.practice.value
            ? practiceViewProfileData?.directories?.firstOrNull?.id
            : supplierViewProfileData?.directories?.firstOrNull?.id;
    var logo = logoFile == null
        ? null
        : await addDirectorRepositoryImpl.http.uploadImage(logoFile?.path);

    if (directoryId == null || directoryId.isEmpty) {
      print("updateRecord: no directory id found, skipping");
      return;
    }

    Map<String, dynamic> requestData = {"id": directoryId};
    if (type == UserRole.practice.value) {
      requestData["changes"] = {
        "name": nameController.text,
        "email": emailController.text,
        "business_name": businessNameController.text,
        "business_email": businessEmailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "mobile_number": businessPhoneNoController.text,
        "professionType": selectedBusineestype,
        "abn_acn": abnNumberController.text,
        "address": addressController.text,
        "type": type,
        "dental_practice_id": userId,
      };
    } else if (type == UserRole.supplier.value) {
      requestData["changes"] = {
        "name": nameController.text,
        "email": emailController.text,
        "business_name": businessNameController.text,
        "business_email": businessEmailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "mobile_number": businessPhoneNoController.text,
        "professionType": selectedBusineestype,
        "abn_acn": abnNumberController.text,
        "address": addressController.text,
        "type": type,
        "dental_supplier_id": userId,
      };
    } else {
      requestData["changes"] = {
        "name": nameController.text,
        "email": emailController.text,
        "phone": '$countryCode${phoneNoController.text}',
        "address": addressController.text,
        "professionType": selectedBusineestype,
        "type": type,
        "dental_professional_id": userId,
        "profile_image": logo
      };
    }

    final res = await repo.updateRecord(requestData);
    if (res != null) {
      print(res);
    }
  }

  void setBusinessType(String? professionName) {
    final name = professionName?.trim().toLowerCase();

    if (name == null || name.isEmpty) {
      setSelectedBusineestype(null);
      return;
    }

    final allCategories = directoryBusinessTypes
        .expand((bt) => bt.directoryCategories ?? [])
        .toList();

    final matchingCategories = allCategories
        .where(
          (cat) => (cat.name ?? '').trim().toLowerCase() == name,
        )
        .toList();

    if (matchingCategories.length == 1) {
      setSelectedBusineestype(matchingCategories.first);
    } else {
      setSelectedBusineestype(null);
    }
  }

  Future<void> saveProfile(BuildContext context) async {
    final permissionsList = await LocalStorage.getStringList(
      LocalStorageConst.permissions,
    );
    Loaders.circularShowLoader(context);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final endPoint = type == UserRole.professional.value
        ? ApiConst.saveProfileProfessional
        : ApiConst.saveProfile;
    final variables = {
      "name": nameController.text,
      "phone": '$countryCode${phoneNoController.text}',
      'professionType': selectedBusineestype,
      "directoryBusinessTypeId": directoryBusinessTypeId,
      "firstName": firstNameController.text,
      "middleName": middleNameController.text,
      "lastName": lastNameController.text,
      "address": addressController.text,
      "addressLineOne": addressLineOneController.text,
      "addressLineTwo": addressLineTwoController.text,
      "landmark": landmarkController.text,
      "city": cityController.text,
      "state": stateController.text,
      "country": countryController.text,
      "postCode": int.tryParse(zipCodeController.text),
      if (type == UserRole.professional.value) ...{
        "salutation": selectedSalutation,
        "gender": selectedGender?.toLowerCase(),
        "dateOfBirth": di360_date_utils.DateFormatUtils.formatDateYear(dateOfBirthController.text),
        "aphraNumber": aphraNumberController.text,
      },
      if (type != UserRole.professional.value) ...{
        "businessName": businessNameController.text,
        "abnNumber": abnNumberController.text,
        "businessEmail": businessEmailController.text,
        "businessPhone": businessPhoneNoController.text,
        "websiteLink": websiteUrlController.text,
        "faxNumber": faxNumberController.text,
      }
    };
    final res = await repo.saveProfile(endPoint, variables);
    saveProfileRes = res;
    if (saveProfileRes?.directoryId != null) {
      scaffoldMessenger("Profile updated sucessfully");
      (saveProfileRes?.directoryCreated == false &&
              permissionsList.contains(ModulePermission.directoryModule.value))
          ? showAlertMessage(context,
              'Great Job! 🎉\n\nYou’ve completed your profile. \n\nWant to continue and complete your directory for better visibility?',
              onBack: () {
                directorNavigationHandle(context);
              },
              onCancel: () => navigationService
                  .pushNamedAndRemoveUntil(RouteList.dashBoard),
              yes: "Yes, Let's Go",
              no: "Maybe Later")
          : navigationService.pushNamedAndRemoveUntil(RouteList.dashBoard);
    } else {
      scaffoldMessenger("Profile could not be updated. Please try again.",
          color: Colors.red);
    }

    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Future<void> savePicture(BuildContext context, dynamic variables) async {
    Loaders.circularShowLoader(context);

    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final endPoint = type == UserRole.professional.value
        ? ApiConst.saveProfessionalPicture
        : ApiConst.savePicture;
    final res = await repo.savePicture(endPoint, variables);
    if (res != null) {}
  }

  Future<void> clearProfileData() async {
    nameController.clear();
    emailController.clear();
    phoneNoController.clear();
    businessNameController.clear();
    businessPhoneNoController.clear();
    businessEmailController.clear();
    websiteUrlController.clear();
    aboutUsController.clear();
    abnNumberController.clear();
    firstNameController.clear();
    middleNameController.clear();
    lastNameController.clear();
    faxNumberController.clear();
    alternateEmailController.clear();
    alternatePhoneNoController.clear();
    addressController.clear();
    addressLineOneController.clear();
    addressLineTwoController.clear();
    cityController.clear();
    landmarkController.clear();
    countryController.clear();
    stateController.clear();
    zipCodeController.clear();
    aphraNumberController.clear();
    dateOfBirthController.clear();
    logoUrl = null;
    logoFile = null;
    selectedBusineestype = null;
    selectedPhoneCode = "AU (+61)";
    selectedSalutation = null;
    selectedGender = null;
    scheduleDate = null;
    _countryCode = '+61';
    _number = '';
    notifyListeners();
  }
}
