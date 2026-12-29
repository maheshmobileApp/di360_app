import 'package:di360_flutter/common/constants/local_storage_const.dart';
import 'package:di360_flutter/core/api_constants.dart';
import 'package:di360_flutter/core/base_api_cilent.dart';
import 'package:di360_flutter/core/http_service.dart';
import 'package:di360_flutter/data/local_storage.dart';
import 'package:di360_flutter/feature/view_profile/model/practice_view_profile_res.dart';
import 'package:di360_flutter/feature/view_profile/model/professional_view_profile_res.dart';
import 'package:di360_flutter/feature/view_profile/model/save_profile_res.dart';
import 'package:di360_flutter/feature/view_profile/model/view_profile_data.dart';
import 'package:di360_flutter/feature/view_profile/query/delete_account_querys.dart';
import 'package:di360_flutter/feature/view_profile/query/directory_insert_record.dart';
import 'package:di360_flutter/feature/view_profile/query/directory_update_record.dart';
import 'package:di360_flutter/feature/view_profile/query/insert_directors_querys.dart';
import 'package:di360_flutter/feature/view_profile/query/pratice_view_profile_query.dart';
import 'package:di360_flutter/feature/view_profile/query/professional_view_profile_query.dart';
import 'package:di360_flutter/feature/view_profile/query/update_client.dart';
import 'package:di360_flutter/feature/view_profile/query/update_director_to_view_profile_query.dart';
import 'package:di360_flutter/feature/view_profile/query/update_directory_logo.dart';
import 'package:di360_flutter/feature/view_profile/query/update_profile_logo.dart';
import 'package:di360_flutter/feature/view_profile/query/update_profile_query.dart';
import 'package:di360_flutter/feature/view_profile/query/update_record_query.dart';
import 'package:di360_flutter/feature/view_profile/query/view_profile_query.dart';
import 'package:di360_flutter/feature/view_profile/repository/view_profile_repository.dart';
import 'package:di360_flutter/utils/user_role_enum.dart';
import 'package:dio/dio.dart';

class ViewProfileRepoImpl extends ViewProfileRepository {
  final HttpService http = HttpService();
  final BaseApiClient baseApi = BaseApiClient();

  @override
  Future<DentalSuppliersByPk?> getViewProfileData() async {
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final variables = {"id": userId};
    final res = await http.query(viewProfileQuery, variables: variables);
    final parsed = profileViewData.fromJson(res);
    return parsed.dentalSuppliersByPk;
  }

  @override
  Future<dynamic> updateViewProfileData(Map<String, dynamic> data) async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final res = await http.mutation(
        type == UserRole.practice.value
            ? updatePracticeViewProfileDataQuery
            : type == UserRole.professional.value
                ? updateProfessionalProfileDataQuery
                : updateViewProfileDataQuery,
        data);
    return res;
  }

  @override
  Future uploadLogo(Map<String, dynamic> data) async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final res = await http.mutation(
        type == 'PRACTICE'
            ? updatePracticeProfileLogoQuery
            : type == 'PROFESSIONAL'
                ? updateProfessProfileLogoQuery
                : updateProfileLogoQuery,
        data);
    return res;
  }

  @override
  Future updateDirectoryLogo(dynamic variables) async {
    final res = await http.mutation(updateDirectoryLogoQuery, variables);
    return res;
  }

  @override
  Future<PracticeProfileData?> getPracticeViewProfileData() async {
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final variables = {"id": userId};
    final res =
        await http.query(practiceViewProfileQuery, variables: variables);
    final parsed = PracticeProfileData.fromJson(res);
    return parsed;
  }

  @override
  Future<DentalProfessionalsByPk?> getProfessionalViewProfile() async {
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final variables = {"id": userId};
    final res =
        await http.query(professionalViewProfileQuery, variables: variables);
    final parsed = ProfessionalData.fromJson(res);
    return parsed.dentalProfessionalsByPk;
  }

  @override
  Future<dynamic> deleteAccount() async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final res = await http.mutation(
        type == UserRole.practice.value
            ? deletePracticeAccountQuery
            : type == UserRole.professional.value
                ? deleteProfessionalAccountQuery
                : deleteSupplierAccountQuery,
        {"id": userId});
    return res;
  }

  @override
  Future<dynamic> insertDirectory(dynamic variables) async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final res = await http.mutation(
        type == UserRole.practice.value
            ? practiceInsertDirectory
            : type == UserRole.professional.value
                ? professionalInsertDirectory
                : supplierInsertDirectory,
        variables);
    return res;
  }

  @override
  Future<dynamic> updateDirectoryFromViewProfile(variable) async {
    final res = await http.mutation(updateDirectorToViewProfile, variable);
    return res;
  }

  @override
  Future<dynamic> updateClient(variables) async {
    final res = await http.mutation(updateClientQuery, variables);
    return res;
  }

  @override
  Future<dynamic> updateRecord(variables) async {
    print("*********************$variables");
    final res = await http.mutation(updateRecordQuery, variables);
    return res;
  }

  @override
  Future<dynamic> directoryInsertRecord(variables) async {
    final res = await http.mutation(directoryInsertRecordQuery, variables);
    return res;
  }

  @override
  Future<dynamic> directoryUpdateRecord(variables) async {
    final res = await http.mutation(directoryUpdateRecordQuery, variables);
    return res;
  }

  @override
  Future<SaveProfileRes> saveProfile(endPoint, variables) async {
    final url = endPoint;
    final res = await baseApi.putCall(url, payload: variables);
    if (res is DioException) throw res;
    if (res is! Map) {
      throw const FormatException('Unexpected response while saving profile.');
    }

    return SaveProfileRes.fromJson(Map<String, dynamic>.from(res));
  }

  @override
  Future<dynamic> savePicture(endPoint, variables) async {
    final url = endPoint;
    final res = await baseApi.putCall(url, payload: {'image': variables});
    return res;
  }
}
