import 'dart:io';

import 'package:di360_flutter/common/constants/local_storage_const.dart';
import 'package:di360_flutter/core/http_service.dart';
import 'package:di360_flutter/data/local_storage.dart';
import 'package:di360_flutter/feature/learning_hub/model_class/new_course_model.dart';
import 'package:di360_flutter/feature/supplies_enquiries/model/supplies_enquiries_details_res.dart';
import 'package:di360_flutter/feature/supplies_enquiries/model/supplies_enquiries_res.dart';
import 'package:di360_flutter/feature/supplies_enquiries/repository/supplies_enquiries_repo_impl.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/loader.dart';
import 'package:di360_flutter/utils/user_role_enum.dart';
import 'package:flutter/material.dart';

class SuppliesEnquiriesViewModel extends ChangeNotifier {
  final SuppliesEnquiriesRepoImpl repo = SuppliesEnquiriesRepoImpl();
  final HttpService _http = HttpService();

  SuppliesEnquiriesData? suppliesEnquiriesData;
  SuppliesEnquiriesDetailsData? suppliesEnquiriesDetailsData;
  final replyController = TextEditingController();

  List<File>? selectedAttachments;

  void setAttachment(List<File>? value) {
    selectedAttachments = value;
    notifyListeners();
  }

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMoreData = true;
  bool isFilterApplied = false;

  static const int _enquiriesLimit = 20;
  int _enquiriesOffset = 0;

  Future<void> getSuppliesEnquiries(BuildContext context,
      {bool isLoadMore = false}) async {
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    if (isLoading || isLoadingMore) return;
    if (isLoadMore && !hasMoreData) return;

    if (!isLoadMore) {
      Loaders.circularShowLoader(context);
    }

    if (isLoadMore) {
      isLoadingMore = true;
    } else {
      isLoading = true;
      _enquiriesOffset = 0;
      hasMoreData = true;
    }
    notifyListeners();

    try {
      final variables = {
        "sort": [
          {"created_at": "desc"}
        ],
        "andList": [
          {
            "supply": {
              "dental_suppliers_id": {"_eq": userId}
            }
          },
          {
            "supply": {
              "name": {"_ilike": "%t%"}
            }
          }
        ],
        "limit": _enquiriesLimit,
        "offset": _enquiriesOffset
      };

      final variablesTwo = {
        "userId": userId,
        "search": "%%",
        "sort": [
          {"created_at": "desc"}
        ],
        "limit": _enquiriesLimit,
        "offset": _enquiriesOffset
      };
      final res = await repo.getSuppliesEnquiries(
          type == UserRole.supplier.value ? variables : variablesTwo);
      final newEnquiries = res.supplyEnquiries ?? [];

      if (isLoadMore) {
        final existingEnquiries = suppliesEnquiriesData?.supplyEnquiries ?? [];
        suppliesEnquiriesData = SuppliesEnquiriesData(
          supplyEnquiries: [...existingEnquiries, ...newEnquiries],
        );
      } else {
        suppliesEnquiriesData = res;
      }

      _enquiriesOffset += newEnquiries.length;
      hasMoreData = newEnquiries.length == _enquiriesLimit;
    } finally {
      isLoading = false;
      isLoadingMore = false;
      if (!isLoadMore) {
        Loaders.circularHideLoader(context);
      }
      notifyListeners();
    }
  }

  String userType = "";
  void setUserType(String val) {
    userType = val;
    notifyListeners();
  }

  Future<void> suppliesEnquiryDetails(BuildContext context, String id) async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    setUserType(type);
    Loaders.circularShowLoader(context);

    final variables = {"id": id};
    final res = await repo.getSuppliesEnquiriesDetails(variables);
    suppliesEnquiriesDetailsData = res;
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  Future<List<T>> uploadFiles<T>(
    List<File>? files,
    T Function(File, Map<String, dynamic>) builder,
  ) async {
    if (files == null || files.isEmpty) return [];

    final List<T> uploaded = [];

    for (var file in files) {
      final response = await _http.uploadImage(file.path);

      uploaded.add(builder(file, response));
    }
    return uploaded;
  }

  Future<void> validateAttachments() async {
    print("***********attchments $selectedAttachments");

    selectedGalleryList = await uploadFiles(
      selectedAttachments,
      (file, res) => CourseBannerImage(
        name: file.path.split('/').last,
        url: res['url'],
        type: res['type'] ?? "image/jpeg",
        size: res['size'] ?? file.lengthSync(),
      ),
    );
    notifyListeners();
  }

  List<CourseBannerImage> selectedGalleryList = [];

  Future<bool> sendReply(BuildContext context, String id) async {
    Loaders.circularShowLoader(context);

    try {
      await validateAttachments();

      final attachments = selectedGalleryList;

      final variables = {
        "id": id,
        "supply_enquiries": {
          "reply": replyController.text,
          "reply_attachments": attachments,
          "status": "REPLIED"
        }
      };
      final res = await repo.sendReply(variables);
      if (res['update_supply_enquiries_by_pk'] == null) {
        final error = res['_error'];
        scaffoldMessenger(
          error is String ? error : 'Unable to send reply',
        );
        return false;
      }
    } finally {
      suppliesEnquiryDetails(context, id);
      Loaders.circularHideLoader(context);
    }
    navigationService.goBack();

    scaffoldMessenger('Reply sent successfully');
    return true;
  }

  void clearReply() {
    replyController.text = "";
    selectedAttachments = null;
  }
}
