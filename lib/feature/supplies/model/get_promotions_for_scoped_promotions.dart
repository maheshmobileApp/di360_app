import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';

class GetPromotionsForScopedPromotions {
  GetPromotionsForScopedPromotionsData? data;

  GetPromotionsForScopedPromotions({this.data});

  GetPromotionsForScopedPromotions.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new GetPromotionsForScopedPromotionsData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class GetPromotionsForScopedPromotionsData {
  List<SupplyPromotions>? supplyPromotions;

  GetPromotionsForScopedPromotionsData({this.supplyPromotions});

  GetPromotionsForScopedPromotionsData.fromJson(Map<String, dynamic> json) {
    if (json['supply_promotions'] != null) {
      supplyPromotions = <SupplyPromotions>[];
      json['supply_promotions'].forEach((v) {
        supplyPromotions!.add(new SupplyPromotions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.supplyPromotions != null) {
      data['supply_promotions'] =
          this.supplyPromotions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SupplyPromotions {
  String? id;
  String? name;
  String? type;
  String? suppliersId;
  String? scope;
  String? status;
  bool? isActive;
  String? startDate;
  String? endDate;
  bool? stackable;
  bool? requiresCode;
  Null? usageLimitPerUser;
  String? categoryId;
  String? brandId;
  bool? appliesToAllProducts;
  Config? config;
  List<SupplyPromotionItems>? supplyPromotionItems;
  String? createdAt;
  String? sTypename;

  SupplyPromotions(
      {this.id,
      this.name,
      this.type,
      this.suppliersId,
      this.scope,
      this.status,
      this.isActive,
      this.startDate,
      this.endDate,
      this.stackable,
      this.requiresCode,
      this.usageLimitPerUser,
      this.categoryId,
      this.brandId,
      this.appliesToAllProducts,
      this.config,
      this.supplyPromotionItems,
      this.createdAt,
      this.sTypename});

  SupplyPromotions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
    suppliersId = json['suppliers_id'];
    scope = json['scope'];
    status = json['status'];
    isActive = json['is_active'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    stackable = json['stackable'];
    requiresCode = json['requires_code'];
    usageLimitPerUser = json['usage_limit_per_user'];
    categoryId = json['category_id'];
    brandId = json['brand_id'];
    appliesToAllProducts = json['applies_to_all_products'];
    config =
        json['config'] != null ? new Config.fromJson(json['config']) : null;
    if (json['supply_promotion_items'] != null) {
      supplyPromotionItems = <SupplyPromotionItems>[];
      json['supply_promotion_items'].forEach((v) {
        supplyPromotionItems!.add(new SupplyPromotionItems.fromJson(v));
      });
    }
    createdAt = json['created_at'];
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['type'] = this.type;
    data['suppliers_id'] = this.suppliersId;
    data['scope'] = this.scope;
    data['status'] = this.status;
    data['is_active'] = this.isActive;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    data['stackable'] = this.stackable;
    data['requires_code'] = this.requiresCode;
    data['usage_limit_per_user'] = this.usageLimitPerUser;
    data['category_id'] = this.categoryId;
    data['brand_id'] = this.brandId;
    data['applies_to_all_products'] = this.appliesToAllProducts;
    if (this.config != null) {
      data['config'] = this.config!.toJson();
    }
    if (this.supplyPromotionItems != null) {
      data['supply_promotion_items'] =
          this.supplyPromotionItems!.map((v) => v.toJson()).toList();
    }
    data['created_at'] = this.createdAt;
    data['__typename'] = this.sTypename;
    return data;
  }
}

class Config {
  String? brand;
  int? percentOff;
  String? category;
  List<Tiers>? tiers;
  String? freeSkuType;
  List<dynamic>? freeVariantIds;
  List<dynamic>? appliesVariantIds;
  String? scope;
  String? applyTo;
  int? minSpend;
  int? amountOff;
  Null? freeProductId;

  Config(
      {this.brand,
      this.percentOff,
      this.category,
      this.tiers,
      this.freeSkuType,
      this.freeVariantIds,
      this.appliesVariantIds,
      this.scope,
      this.applyTo,
      this.minSpend,
      this.amountOff,
      this.freeProductId});

  Config.fromJson(Map<String, dynamic> json) {
    brand = json['brand'];
    percentOff = json['percent_off'];
    category = json['category'];
    if (json['tiers'] != null) {
      tiers = <Tiers>[];
      json['tiers'].forEach((v) {
        tiers!.add(new Tiers.fromJson(v));
      });
    }
    freeSkuType = json['free_sku_type'];
    freeVariantIds = json['free_variant_ids'];
    appliesVariantIds = json['applies_variant_ids'];
    scope = json['scope'];
    applyTo = json['apply_to'];
    minSpend = json['min_spend'];
    amountOff = json['amount_off'];
    freeProductId = json['free_product_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['brand'] = this.brand;
    data['percent_off'] = this.percentOff;
    data['category'] = this.category;
    if (this.tiers != null) {
      data['tiers'] = this.tiers!.map((v) => v.toJson()).toList();
    }
    data['free_sku_type'] = this.freeSkuType;
    data['free_variant_ids'] = this.freeVariantIds;
    data['applies_variant_ids'] = this.appliesVariantIds;
    data['scope'] = this.scope;
    data['apply_to'] = this.applyTo;
    data['min_spend'] = this.minSpend;
    data['amount_off'] = this.amountOff;
    data['free_product_id'] = this.freeProductId;
    return data;
  }
}

/*class Tiers {
  dynamic? buyQty;
  dynamic? freeQty;
  dynamic? save;
  dynamic? spend;
  dynamic? d;
  dynamic? q;
  dynamic? discountPct;

  Tiers(
      {this.buyQty,
      this.freeQty,
      this.save,
      this.spend,
      this.d,
      this.q,
      this.discountPct});

  Tiers.fromJson(Map<String, dynamic> json) {
    buyQty = json['buyQty'];
    freeQty = json['freeQty'];
    save = json['save'];
    spend = json['spend'];
    d = json['d'];
    q = json['q'];
    discountPct = json['discountPct'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['buyQty'] = this.buyQty;
    data['freeQty'] = this.freeQty;
    data['save'] = this.save;
    data['spend'] = this.spend;
    data['d'] = this.d;
    data['q'] = this.q;
    data['discountPct'] = this.discountPct;
    return data;
  }
}*/



class Supply {
  String? name;
  List<SupplyVariants>? supplyVariants;
  String? sTypename;

  Supply({this.name, this.supplyVariants, this.sTypename});

  Supply.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    if (json['supply_variants'] != null) {
      supplyVariants = <SupplyVariants>[];
      json['supply_variants'].forEach((v) {
        supplyVariants!.add(new SupplyVariants.fromJson(v));
      });
    }
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    if (this.supplyVariants != null) {
      data['supply_variants'] =
          this.supplyVariants!.map((v) => v.toJson()).toList();
    }
    data['__typename'] = this.sTypename;
    return data;
  }
}

