import 'package:di360_flutter/feature/login/model_class/get_supplier_community_owner_res.dart';
import 'package:di360_flutter/feature/login/model_class/get_supplier_model.dart';

abstract class LoginRepository {
  Future<GetSupplierData> getSuppliers(String id);
  Future<GetSupplierCommunityOwnerData> getSupplierCommunityOwner(String id);
  Future<dynamic> updateDeviceToken(dynamic variables);
  Future<dynamic> getDirectory();
  Future<dynamic> login(dynamic _variables);
  Future<dynamic> getMyCommunityData(String userId);
  Future<dynamic> googleSignIn(dynamic variables);
  Future<dynamic> nonce(dynamic variables);
}
