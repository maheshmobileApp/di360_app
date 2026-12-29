class SyncProductFreeItemsRes {
  SyncProductFreeItemsData? data;

  SyncProductFreeItemsRes({this.data});

  SyncProductFreeItemsRes.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new SyncProductFreeItemsData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class SyncProductFreeItemsData {
  UpdateSupplyCarts? updateSupplyCarts;
  UpdateSupplyCarts? deleteSupplyCartFreeItems;
  UpdateSupplyCarts? insertSupplyCartFreeItems;

  SyncProductFreeItemsData(
      {this.updateSupplyCarts,
      this.deleteSupplyCartFreeItems,
      this.insertSupplyCartFreeItems});

  SyncProductFreeItemsData.fromJson(Map<String, dynamic> json) {
    updateSupplyCarts = json['update_supply_carts'] != null
        ? new UpdateSupplyCarts.fromJson(json['update_supply_carts'])
        : null;
    deleteSupplyCartFreeItems = json['delete_supply_cart_free_items'] != null
        ? new UpdateSupplyCarts.fromJson(json['delete_supply_cart_free_items'])
        : null;
    insertSupplyCartFreeItems = json['insert_supply_cart_free_items'] != null
        ? new UpdateSupplyCarts.fromJson(json['insert_supply_cart_free_items'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.updateSupplyCarts != null) {
      data['update_supply_carts'] = this.updateSupplyCarts!.toJson();
    }
    if (this.deleteSupplyCartFreeItems != null) {
      data['delete_supply_cart_free_items'] =
          this.deleteSupplyCartFreeItems!.toJson();
    }
    if (this.insertSupplyCartFreeItems != null) {
      data['insert_supply_cart_free_items'] =
          this.insertSupplyCartFreeItems!.toJson();
    }
    return data;
  }
}

class UpdateSupplyCarts {
  int? affectedRows;
  String? sTypename;

  UpdateSupplyCarts({this.affectedRows, this.sTypename});

  UpdateSupplyCarts.fromJson(Map<String, dynamic> json) {
    affectedRows = json['affected_rows'];
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['affected_rows'] = this.affectedRows;
    data['__typename'] = this.sTypename;
    return data;
  }
}
