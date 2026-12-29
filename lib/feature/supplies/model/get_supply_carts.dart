import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';

class GetSupplyCarts {
  SupplyCartData? data;

  GetSupplyCarts({this.data});

  GetSupplyCarts.fromJson(Map<String, dynamic> json) {
    data =
        json['data'] != null ? new SupplyCartData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data?.toJson();
    }
    return data;
  }
}

class SupplyCartData {
  List<ScopedPromotions>? scopedPromotions;
  List<SupplyCarts>? supplyCarts;

  SupplyCartData({this.supplyCarts, this.scopedPromotions});

  SupplyCartData.fromJson(Map<String, dynamic> json) {
    if (json['supply_carts'] != null) {
      supplyCarts = [];
      json['supply_carts'].forEach((v) {
        supplyCarts?.add(new SupplyCarts.fromJson(v));
      });
    }
    if (json['scoped_promotions'] != null) {
      scopedPromotions = [];
      json['scoped_promotions'].forEach((v) {
        scopedPromotions?.add(new ScopedPromotions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.supplyCarts != null) {
      data['supply_carts'] = this.supplyCarts?.map((v) => v.toJson()).toList();
    }
    if (this.scopedPromotions != null) {
      data['scoped_promotions'] =
          this.scopedPromotions?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SupplyCarts {
  String? id;
  String? createdAt;
  String? updatedAt;
  int? quantity;
  String? supplyId;
  Supply? supply;
  String? supplyVariantId;
  String? supplyPromotionId;
  List<SupplyCartFreeItems>? supplyCartFreeItems;
  SupplyVariant? supplyVariant;
  String? supplyDealId;
  int? freeQuantity;
  String? sTypename;

  SupplyCarts(
      {this.id,
      this.createdAt,
      this.updatedAt,
      this.quantity,
      this.supplyId,
      this.supply,
      this.supplyVariantId,
      this.supplyPromotionId,
      this.supplyCartFreeItems,
      this.supplyVariant,
      this.supplyDealId,
      this.freeQuantity,
      this.sTypename});

  SupplyCarts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    quantity = json['quantity'];
    supplyId = json['supply_id'];
    supply =
        json['supply'] != null ? new Supply.fromJson(json['supply']) : null;
    supplyVariantId = json['supply_variant_id'];
    supplyPromotionId = json['supply_promotion_id'];
     if (json['supply_cart_free_items'] != null) {
      supplyCartFreeItems = <SupplyCartFreeItems>[];
      json['supply_cart_free_items'].forEach((v) {
        supplyCartFreeItems!.add(new SupplyCartFreeItems.fromJson(v));
      });
    }
    supplyVariant = json['supply_variant'] != null
        ? new SupplyVariant.fromJson(json['supply_variant'])
        : null;
    supplyDealId = json['supply_deal_id'];
    freeQuantity = json['free_quantity'];
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['quantity'] = this.quantity;
    data['supply_id'] = this.supplyId;
    if (this.supply != null) {
      data['supply'] = this.supply?.toJson();
    }
    data['supply_variant_id'] = this.supplyVariantId;
    data['supply_promotion_id'] = this.supplyPromotionId;
      if (this.supplyCartFreeItems != null) {
      data['supply_cart_free_items'] =
          this.supplyCartFreeItems!.map((v) => v.toJson()).toList();
    }
    if (this.supplyVariant != null) {
      data['supply_variant'] = this.supplyVariant?.toJson();
    }
    data['supply_deal_id'] = this.supplyDealId;
    data['free_quantity'] = this.freeQuantity;
    data['__typename'] = this.sTypename;
    return data;
  }
}

class SupplyCartFreeItems {
  String? id;
  String? freeSupplyId;
  String? freeSupplyVariantId;
  int? quantity;
  String? sTypename;

  SupplyCartFreeItems(
      {this.id,
      this.freeSupplyId,
      this.freeSupplyVariantId,
      this.quantity,
      this.sTypename});

  SupplyCartFreeItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    freeSupplyId = json['free_supply_id'];
    freeSupplyVariantId = json['free_supply_variant_id'];
    quantity = json['quantity'];
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['free_supply_id'] = this.freeSupplyId;
    data['free_supply_variant_id'] = this.freeSupplyVariantId;
    data['quantity'] = this.quantity;
    data['__typename'] = this.sTypename;
    return data;
  }
}


class Supply {
  String? id;
  String? name;
  String? dentalSuppliersId;
  String? supplyCategoryId;
  String? supplyBrandId;
  List<Image>? image;
  String? priceType;
  DentalSupplier? dentalSupplier;
  List<Image>? jSupplyDealsSupplies;
  List<SupplyVariants>? supplyVariants;
  List<SupplyPromotionItems>? supplyPromotionItems;
  String? sTypename;

  Supply(
      {this.id,
      this.name,
      this.dentalSuppliersId,
      this.supplyCategoryId,
      this.supplyBrandId,
      this.image,
      this.dentalSupplier,
      this.priceType,
      this.jSupplyDealsSupplies,
      this.supplyVariants,
      this.supplyPromotionItems,
      this.sTypename});

  Supply.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    priceType = json['price_type'];
    dentalSuppliersId = json['dental_suppliers_id'];
    supplyCategoryId = json['supply_category_id'];
    supplyBrandId = json['supply_brand_id'];
    if (json['image'] != null) {
      image = [];
      json['image'].forEach((v) {
        image?.add(new Image.fromJson(v));
      });
    }
    dentalSupplier = json['dental_supplier'] != null
        ? new DentalSupplier.fromJson(json['dental_supplier'])
        : null;
    if (json['j_supply_deals_supplies'] != null) {
      jSupplyDealsSupplies = [];
      /*json['j_supply_deals_supplies'].forEach((v) {
        jSupplyDealsSupplies.add(new Null.fromJson(v));
      });*/
    }
    if (json['supply_variants'] != null) {
      supplyVariants = <SupplyVariants>[];
      json['supply_variants'].forEach((v) {
        supplyVariants!.add(new SupplyVariants.fromJson(v));
      });
    }
    if (json['supply_promotion_items'] != null) {
      supplyPromotionItems = <SupplyPromotionItems>[];
      json['supply_promotion_items'].forEach((v) {
        supplyPromotionItems!.add(new SupplyPromotionItems.fromJson(v));
      });
    }

    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['price_type'] = this.priceType;
    data['dental_suppliers_id'] = this.dentalSuppliersId;
    data['supply_category_id'] = this.supplyCategoryId;
    data['supply_brand_id'] = this.supplyBrandId;
    if (this.image != null) {
      data['image'] = this.image?.map((v) => v.toJson()).toList();
    }
    if (this.dentalSupplier != null) {
      data['dental_supplier'] = this.dentalSupplier?.toJson();
    }
    if (this.jSupplyDealsSupplies != null) {
      data['j_supply_deals_supplies'] =
          this.jSupplyDealsSupplies?.map((v) => v.toJson()).toList();
    }
    if (this.supplyVariants != null) {
      data['supply_variants'] =
          this.supplyVariants!.map((v) => v.toJson()).toList();
    }
    if (this.supplyPromotionItems != null) {
      data['supply_promotion_items'] =
          this.supplyPromotionItems!.map((v) => v.toJson()).toList();
    }

    data['__typename'] = this.sTypename;
    return data;
  }
}

class SupplyPromotionItems {
  String? itemRole;
  String? supplyId;
  String? promotionId;
  SupplyPromotion? supplyPromotion;
  String? sTypename;

  SupplyPromotionItems(
      {this.itemRole,
      this.supplyId,
      this.promotionId,
      this.supplyPromotion,
      this.sTypename});

  SupplyPromotionItems.fromJson(Map<String, dynamic> json) {
    itemRole = json['item_role'];
    supplyId = json['supply_id'];
    promotionId = json['promotion_id'];
    supplyPromotion = json['supply_promotion'] != null
        ? new SupplyPromotion.fromJson(json['supply_promotion'])
        : null;
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['item_role'] = this.itemRole;
    data['supply_id'] = this.supplyId;
    data['promotion_id'] = this.promotionId;
    if (this.supplyPromotion != null) {
      data['supply_promotion'] = this.supplyPromotion!.toJson();
    }
    data['__typename'] = this.sTypename;
    return data;
  }
}

class SupplyPromotionItemsTwo {
  String? supplyId;
  String? itemRole;
  Supply? supply;
  String? sTypename;

  SupplyPromotionItemsTwo(
      {this.supplyId, this.itemRole, this.supply, this.sTypename});

  SupplyPromotionItemsTwo.fromJson(Map<String, dynamic> json) {
    supplyId = json['supply_id'];
    itemRole = json['item_role'];
    supply =
        json['supply'] != null ? new Supply.fromJson(json['supply']) : null;
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['supply_id'] = this.supplyId;
    data['item_role'] = this.itemRole;
    if (this.supply != null) {
      data['supply'] = this.supply!.toJson();
    }
    data['__typename'] = this.sTypename;
    return data;
  }
}

class SupplyPromotion {
  String? id;
  String? type;
  bool? isActive;
  bool? stackable;
  Config? config;
  bool? appliesToAllProducts;
  Null? categoryId;
  Null? brandId;
  String? startDate;
  String? endDate;
  int? usedCount;
  List<SupplyPromotionItemsTwo>? supplyPromotionItems;
  String? sTypename;

  SupplyPromotion(
      {this.id,
      this.type,
      this.isActive,
      this.stackable,
      this.config,
      this.appliesToAllProducts,
      this.categoryId,
      this.brandId,
      this.startDate,
      this.endDate,
      this.usedCount,
      this.supplyPromotionItems,
      this.sTypename});

  SupplyPromotion.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    isActive = json['is_active'];
    stackable = json['stackable'];
    config =
        json['config'] != null ? new Config.fromJson(json['config']) : null;
    appliesToAllProducts = json['applies_to_all_products'];
    categoryId = json['category_id'];
    brandId = json['brand_id'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    usedCount = json['used_count'];
    if (json['supply_promotion_items'] != null) {
      supplyPromotionItems = <SupplyPromotionItemsTwo>[];
      json['supply_promotion_items'].forEach((v) {
        supplyPromotionItems!.add(new SupplyPromotionItemsTwo.fromJson(v));
      });
    }

    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['is_active'] = this.isActive;
    data['stackable'] = this.stackable;
    if (this.config != null) {
      data['config'] = this.config!.toJson();
    }
    data['applies_to_all_products'] = this.appliesToAllProducts;
    data['category_id'] = this.categoryId;
    data['brand_id'] = this.brandId;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    data['used_count'] = this.usedCount;
    if (this.supplyPromotionItems != null) {
      data['supply_promotion_items'] =
          this.supplyPromotionItems!.map((v) => v.toJson()).toList();
    }
    data['__typename'] = this.sTypename;
    return data;
  }
}

class Config {
  String? scope;
  List<Tiers>? tiers;
  List<dynamic>? appliesVariantIds;
  List<dynamic>? freeVariantIds;
  String? applyTo;
  int? minSpend;
  int? amountOff;
  String? freeSkuType;
  String? freeProductId;
  int? percentOff;

  Config(
      {this.scope,
      this.tiers,
      this.appliesVariantIds,
      this.freeVariantIds,
      this.applyTo,
      this.minSpend,
      this.amountOff,
      this.freeSkuType,
      this.freeProductId,
      this.percentOff});

  Config.fromJson(Map<String, dynamic> json) {
    scope = json['scope'];
    if (json['tiers'] != null) {
      tiers = <Tiers>[];
      json['tiers'].forEach((v) {
        tiers!.add(new Tiers.fromJson(v));
      });
    }
    applyTo = json['apply_to'];
    minSpend = json['min_spend'];
    amountOff = json['amount_off'];
    freeSkuType = json['free_sku_type'];
    freeProductId = json['free_product_id'];
    appliesVariantIds = json['applies_variant_ids']?.cast<String>();
    freeVariantIds = json['free_variant_ids']?.cast<String>();
    percentOff = json['percent_off'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['scope'] = this.scope;
    if (this.tiers != null) {
      data['tiers'] = this.tiers!.map((v) => v.toJson()).toList();
    }
    data['apply_to'] = this.applyTo;
    data['min_spend'] = this.minSpend;
    data['amount_off'] = this.amountOff;
    data['free_sku_type'] = this.freeSkuType;
    data['free_product_id'] = this.freeProductId;
    data['applies_variant_ids'] = this.appliesVariantIds;
    data['free_variant_ids'] = this.freeVariantIds;
    data['percent_off'] = this.percentOff;
    return data;
  }
}

class Tiers {
  dynamic? d;
  dynamic? q;
  dynamic? buyQty;
  dynamic? discountPct;
  dynamic? freeQty;

  Tiers({this.d, this.q});

  Tiers.fromJson(Map<String, dynamic> json) {
    d = json['d'];
    q = json['q'];
    buyQty = json['buyQty'];
    discountPct = json['discountPct'];
    freeQty = json['freeQty'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['d'] = this.d;
    data['q'] = this.q;
    data['buyQty'] = this.buyQty;
    data['discountPct'] = this.discountPct;
    data['freeQty'] = this.freeQty;
    return data;
  }
}

class Image {
  String? url;
  String? name;
  int? size;
  String? status;
  String? fileId;
  bool? isPublic;
  String? directory;
  String? extension;
  String? fileType;
  String? mimeType;

  Image(
      {this.url,
      this.name,
      this.size,
      this.status,
      this.fileId,
      this.isPublic,
      this.directory,
      this.extension,
      this.fileType,
      this.mimeType});

  Image.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    name = json['name'];
    size = json['size'];
    status = json['status'];
    fileId = json['file_id'];
    isPublic = json['isPublic'];
    directory = json['directory'];
    extension = json['extension'];
    fileType = json['file_type'];
    mimeType = json['mime_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['url'] = this.url;
    data['name'] = this.name;
    data['size'] = this.size;
    data['status'] = this.status;
    data['file_id'] = this.fileId;
    data['isPublic'] = this.isPublic;
    data['directory'] = this.directory;
    data['extension'] = this.extension;
    data['file_type'] = this.fileType;
    data['mime_type'] = this.mimeType;
    return data;
  }
}

class DentalSupplier {
  String? id;
  String? name;
  String? businessName;
  String? sTypename;

  DentalSupplier({this.id, this.name, this.businessName, this.sTypename});

  DentalSupplier.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    businessName = json['business_name'];
    sTypename = json['__typename'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['business_name'] = this.businessName;
    data['__typename'] = this.sTypename;
    return data;
  }
}

class SupplyVariant {
  String? id;
  String? title;
  Null? color;
  dynamic? actualPrice;
  String? skuCode;
  dynamic? sellingPrice;
  dynamic calaculatedPrice;
  Null? image;
  int? availableStock;
  String? sTypename;

  SupplyVariant(
      {this.id,
      this.title,
      this.color,
      this.actualPrice,
      this.skuCode,
      this.sellingPrice,
      this.calaculatedPrice,
      this.image,
      this.availableStock,
      this.sTypename});

  SupplyVariant.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    color = json['color'];
    actualPrice = json['actual_price'];
    skuCode = json['sku_code'];
    sellingPrice = json['selling_price'];
    image = json['image'];
    availableStock = json['available_stock'];
    sTypename = json['__typename'];
    calaculatedPrice = json['calculated_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['color'] = this.color;
    data['actual_price'] = this.actualPrice;
    data['sku_code'] = this.skuCode;
    data['selling_price'] = this.sellingPrice;
    data['image'] = this.image;
    data['available_stock'] = this.availableStock;
    data['__typename'] = this.sTypename;
    data['calculated_price'] = this.calaculatedPrice;

    return data;
  }
}
