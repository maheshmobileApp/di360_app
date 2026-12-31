import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:di360_flutter/common/constants/local_storage_const.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/core/http_service.dart';
import 'package:di360_flutter/data/local_storage.dart';
import 'package:di360_flutter/feature/add_directors/view_model/add_director_view_model.dart';
import 'package:di360_flutter/feature/dash_board/dash_board_view_model.dart';
import 'package:di360_flutter/feature/login/model_class/get_supplier_community_owner_res.dart';
import 'package:di360_flutter/feature/login/model_class/get_supplier_model.dart';
import 'package:di360_flutter/feature/login/model_class/my_community_data_response.dart';
import 'package:di360_flutter/feature/login/query/login_querys.dart';
import 'package:di360_flutter/feature/login/repository/login_repo_impl.dart';
import 'package:di360_flutter/feature/login/model_class/login_res.dart';
import 'package:di360_flutter/feature/view_profile/view_model/view_profile_view_model.dart';
import 'package:di360_flutter/services/deep_link_service.dart';
import 'package:di360_flutter/services/google_auth_service.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/loader.dart';
import 'package:di360_flutter/utils/user_role_enum.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginViewModel extends ChangeNotifier {
  final LoginRepoImpl repo = LoginRepoImpl();
  final HttpService _http = HttpService();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool get isPasswordVisible => _isPasswordVisible;

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  List<Modules>? modulePermissions = [];
  List<CommunityMembers> communityMembers = [];

  Future<void> submit(BuildContext context) async {
    if (emailController.text.isEmpty || passController.text.isEmpty) {
      scaffoldMessenger("Please fill all the details");
      return;
    }

    Loaders.circularShowLoader(context);

    try {
      final variables = {
        "email": emailController.text.toLowerCase(),
        "password": passController.text
      };
      final res = await repo.login(variables);

      if (res.isNotEmpty && res.containsKey('_error')) {
        Loaders.circularHideLoader(context);

        final err =
            res['_error']?.toString() ?? "Login failed. Please try again.";
        if (err == "field 'professiontype' not found in type: 'LoginOutput'") {
          scaffoldMessenger(
              "Login Failed. your account is invactive now. Please contact support team.");
          return;
        }

        scaffoldMessenger(
          err == "HasuraRequestError: Invalid credentials"
              ? "Invalid credentials"
              : err,
        );
        return;
      }

      if (res.isNotEmpty) {
        final result = LoginApi.fromJson(res);
        final loginData = result;

        if (loginData.status == 'ACTIVE' ||
            loginData.status == 'UNBLOCKED' ||
            loginData.status == 'VERIFIED') {
          final userId = loginData.id ?? '';
          final ownerId = loginData.ownerId ?? '';
          final isSupplier = loginData.type == UserRole.supplier.value;
          _http.setToken(loginData.accessToken ?? '');
          //_modulePermissions(loginData?.subscriptionPermissions?.modules ?? []);

          // Set dashboard index
          Provider.of<DashBoardViewModel>(context, listen: false)
              .setIndex(0, context);

          Loaders.circularHideLoader(context);

          await LocalStorage.setStringVal(
              LocalStorageConst.type, loginData.type ?? '');
          await LocalStorage.setStringVal(
              LocalStorageConst.token, loginData.accessToken ?? '');

          final newPermission = "SUPPORT_MARKETPLACE";

          await LocalStorage.setStringList(
            LocalStorageConst.permissions,
            [
              ...(loginData.navigation?.permissions ?? []),
              newPermission,
            ],
          );

          /*await LocalStorage.setStringList(LocalStorageConst.permissions,
              loginData.navigation?.permissions ?? []);*/
          await LocalStorage.setStringVal(LocalStorageConst.subscriptionStatus,
              loginData.subscription?.status ?? "");
          await LocalStorage.setBoolValue(LocalStorageConst.isAuth, true);
          await LocalStorage.setBoolValue(LocalStorageConst.profileCompleted,
              loginData.profileCompleted ?? false);
          final needsPayment =
              loginData.payment?.initialPaymentRequired == true &&
                  loginData.payment?.amount != null &&
                  loginData.payment?.billingType != null;
          await LocalStorage.setBoolValue(
              LocalStorageConst.needPayment, needsPayment);
          await LocalStorage.setStringVal(LocalStorageConst.userId, userId);

          if (loginData.profileCompleted == true) {
            await homeNavigation(context);
          } else {
            await viewProfileHandle(context);
          }

          // Background tasks (parallel)
          Future(() async {
            try {
              await Future.wait([
                // APIs
                if (isSupplier) getSuppliers(ownerId),
                if (isSupplier) getSupplierCommunityOwner(userId),
                getMyCommunityData(userId),
                updateDevieToken(userId, loginData.type ?? ''),

                // Local Storage
                LocalStorage.setStringVal(
                    LocalStorageConst.name, loginData.name ?? ''),
                LocalStorage.setStringVal(LocalStorageConst.businessName,
                    loginData.businessName ?? ''),

                LocalStorage.setStringVal(
                    LocalStorageConst.emailId, loginData.email ?? ''),
                LocalStorage.setStringVal(
                    LocalStorageConst.type, loginData.type ?? ''),

                LocalStorage.setStringVal(LocalStorageConst.professionType,
                    loginData.professiontype?.name ?? ''),
                LocalStorage.setStringVal(LocalStorageConst.professionId,
                    loginData.professiontype?.id ?? ''),
                LocalStorage.setStringVal(
                    LocalStorageConst.subType, loginData.subType ?? ''),
                LocalStorage.setStringVal(LocalStorageConst.subscriptionId,
                    loginData.subscriptionId ?? ''),
                LocalStorage.setStringVal(LocalStorageConst.profilePic,
                    loginData.logo?.url ?? loginData.profileImage?.url ?? ''),
                LocalStorage.setStringVal(LocalStorageConst.refreshToken,
                    loginData.refreshToken ?? ''),
              ]);
            } catch (e) {
              debugPrint("Post login error: $e");
            }
          });
        } else {
          Loaders.circularHideLoader(context);
          scaffoldMessenger('${loginData.message}');
        }
      } else {
        Loaders.circularHideLoader(context);
        scaffoldMessenger('Login failed. Please try again.');
      }
    } catch (e) {
      Loaders.circularHideLoader(context);
      scaffoldMessenger('Login failed. Please try again.');
    }
  }

  homeNavigation(BuildContext context) async {
    await LocalStorage.setBoolValue(
        LocalStorageConst.firstNavigationDirectory, true);
    await LocalStorage.setBoolValue(LocalStorageConst.directoryComplete, true);

    navigationService.pushNamedAndRemoveUntil(RouteList.dashBoard);

    if (DeepLinkService.hasPendingLink) {
      print('LoginViewModel: pending deep link found after login, consuming');
      await DeepLinkService.consumePendingLink();
    }
  }

  viewProfileHandle(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    await context.read<ViewProfileViewModel>().getBusinessTypes();
    await context.read<ViewProfileViewModel>().getTheViewProfileData(context);
    await LocalStorage.setBoolValue(
        LocalStorageConst.firstNavigationDirectory, true);
    Loaders.circularHideLoader(context);
    type == UserRole.professional.value
        ? await navigationService
            .navigateTo(RouteList.professionalViewProfileScreen)
        : await navigationService.navigateTo(RouteList.viewProfileScreen);
  }

  Future<void> directoryHandling(BuildContext context) async {
    final res = await repo.getDirectory();
    if (res['directories'] == null || (res['directories'] as List).isEmpty) {
      await LocalStorage.setBoolValue(
          LocalStorageConst.firstNavigationDirectory, true);
      await context.read<AddDirectoryViewModel>().fetchTheDirectorData(context);
    } else {
      await LocalStorage.setBoolValue(
          LocalStorageConst.directoryComplete, true);
      navigationService.pushNamedAndRemoveUntil(RouteList.dashBoard);
    }
    notifyListeners();
  }

  Future<void> updateDevieToken(String userId, String type) async {
    if (Firebase.apps.isEmpty) return;
    final deviceId = await getDeviceId();
    final fcmToken = await FirebaseMessaging.instance.getToken();

    String platform = Platform.isAndroid
        ? 'android'
        : Platform.isIOS
            ? 'ios'
            : 'unknown';

    final variables = {
      "user_id": userId,
      "type": type,
      "device_id": deviceId,
      "fcm_token": fcmToken,
      "platform": platform
    };
    await repo.updateDeviceToken(variables);
  }

  getUserDetails() async {
    // Check connectivity first
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return;
    }

    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    var res = await _http.query(
        type == UserRole.supplier.value
            ? getSupplier
            : type == UserRole.practice.value
                ? getPractice
                : type == UserRole.professional.value
                    ? getProfessional
                    : '',
        variables: {"id": userId});
    if (res != null) {
      await LocalStorage.setStringVal(
          LocalStorageConst.profilePic,
          type == UserRole.supplier.value
              ? res['dental_suppliers_by_pk']['profile_image']
              : type == UserRole.practice.value
                  ? res['dental_practices_by_pk']['profile_image']
                  : type == UserRole.professional.value
                      ? res['dental_professionals_by_pk']['profile_image']
                      : '');
    } else {}
    notifyListeners();
  }

  GetSupplierData? supplerData;
  String? businessName;
  GetSupplierCommunityOwnerData? supplerCommunityOwner;

  Future<void> getSuppliers(String id) async {
    final res = await repo.getSuppliers(id);
    supplerData = res;
    businessName = supplerData?.dentalSuppliersByPk?.businessName ?? "";
    await LocalStorage.setStringVal(
        LocalStorageConst.businessName, businessName ?? "");
    notifyListeners();
  }

  Future<void> getSupplierCommunityOwner(String id) async {
    final res = await repo.getSupplierCommunityOwner(id);
    supplerCommunityOwner = res;

    final supplier = supplerCommunityOwner?.dentalSuppliers?.first;

    if (supplier?.communityStatus == "YES") {
      await LocalStorage.setStringVal(
          LocalStorageConst.communityName, supplier?.businessName ?? '');
      await LocalStorage.setStringVal(
          LocalStorageConst.communityId, supplier?.communityId ?? '');

      await LocalStorage.setStringVal(
          LocalStorageConst.communityStatus, 'true');
      await LocalStorage.setStringVal(
          LocalStorageConst.businessName, supplier?.businessName ?? "");
    } else {
      await LocalStorage.setStringVal(
          LocalStorageConst.communityStatus, 'false');
      await LocalStorage.setStringVal(
          LocalStorageConst.communityId, supplier?.communityId ?? '');
      await LocalStorage.setStringVal(
          LocalStorageConst.communityName, supplier?.businessName ?? '');
      await LocalStorage.setStringVal(
          LocalStorageConst.businessName, supplier?.businessName ?? "");
    }
  }

  Future<void> getMyCommunityData(String userId) async {
    final res = await repo.getMyCommunityData(userId);
    if (res['community_members'] != null) {
      final data = CommunityData.fromJson(res);
      communityMembers = data.communityMembers ?? [];
      List<String> communityIds =
          communityMembers.map((e) => e.communityId ?? '').toList();
      await LocalStorage.setStringList(
          LocalStorageConst.myCommunityIds, communityIds);
    }
  }

  Future<void> googleSignIn(String idToken, String nonce) async {
    final variables = {
      "idToken": idToken,
      "nonce": nonce,
    };
    print("*****$nonce");
    final res = await repo.googleSignIn(variables);
    if (res['message'] != null) {
      scaffoldMessenger(res['message']);
    } else {}
  }

  Future<String> fetchNonce() async {
    final res = await repo.nonce({});
    final value = res['nonce'];

    if (value is! String || value.isEmpty) {
      throw StateError('Nonce response was missing a valid nonce');
    }

    return value;
  }

  final GoogleAuthService googleAuthService = GoogleAuthService();

  Future<void> handleGoogleSignIn() async {
    await googleAuthService.signOut();
    final nonceForAttempt = await fetchNonce();
    final String? token = await googleAuthService.signInWithGoogle();

    if (token != null) {
      print("Token $token");
      print('Google Sign-In Successful');
      await googleSignIn(token, nonceForAttempt);
    } else {
      print('Google Sign-In Cancelled or Failed');
    }
  }
}

Future<String> getDeviceId() async {
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.id;
  }

  if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    return iosInfo.identifierForVendor ?? '';
  }

  return '';
}

_modulePermissions(List<Modules> modules) async {
  if (modules.isEmpty) {
    return;
  }
  for (var module in modules) {
    switch (module.name) {
      case 'directory_minimal_permission':
        await LocalStorage.setBoolValue(
            LocalStorageConst.directoryMinimalPermission,
            module.permission ?? false);
        break;
      case 'directory_full_access_permission':
        await LocalStorage.setBoolValue(
            LocalStorageConst.directoryFullAccessPermission,
            module.permission ?? false);
        break;
      case 'learning_hub_modules_permission':
        await LocalStorage.setBoolValue(LocalStorageConst.learninghubPermission,
            module.permission ?? false);
        break;
      case 'catalogues_modules_permission':
        await LocalStorage.setBoolValue(
            LocalStorageConst.cataloguePermission, module.permission ?? false);
        break;
      case 'job_seek_modules_permission':
        await LocalStorage.setBoolValue(
            LocalStorageConst.jobseekPermission, module.permission ?? false);
        break;
      case 'news_feed_modules_permission':
        await LocalStorage.setBoolValue(
            LocalStorageConst.newsfeedPermission, module.permission ?? false);
        break;
      case 'banner_modules_permission':
        await LocalStorage.setBoolValue(
            LocalStorageConst.bannerPermission, module.permission ?? false);
        break;
      default:
        break;
    }
  }
}
