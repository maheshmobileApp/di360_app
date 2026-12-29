class CheckoutResponse {
  String? supplierId;
  String? currency;
  List<Lines>? lines;
  int? subTotalCents;
  int? itemDiscountCents;
  int? orderDiscountCents;
  int? exGstCents;
  int? gstCents;
  int? deliveryCents;
  int? totalCents;
  Shipping? shipping;
  List<Null>? appliedPromotions;
  List<Null>? warnings;
  String? message;

  CheckoutResponse(
      {this.supplierId,
      this.currency,
      this.lines,
      this.subTotalCents,
      this.itemDiscountCents,
      this.orderDiscountCents,
      this.exGstCents,
      this.gstCents,
      this.deliveryCents,
      this.totalCents,
      this.shipping,
      this.appliedPromotions,
      this.warnings,
      this.message});

  CheckoutResponse.fromJson(Map<String, dynamic> json) {
    supplierId = json['supplier_id'];
    currency = json['currency'];
    if (json['lines'] != null) {
      lines = <Lines>[];
      json['lines'].forEach((v) {
        lines!.add(new Lines.fromJson(v));
      });
    }
    subTotalCents = json['sub_total_cents'];
    itemDiscountCents = json['item_discount_cents'];
    orderDiscountCents = json['order_discount_cents'];
    exGstCents = json['ex_gst_cents'];
    gstCents = json['gst_cents'];
    deliveryCents = json['delivery_cents'];
    totalCents = json['total_cents'];
    message = json['message'];
    shipping = json['shipping'] != null
        ? new Shipping.fromJson(json['shipping'])
        : null;
    /*if (json['applied_promotions'] != null) {
      appliedPromotions = <Null>[];
      json['applied_promotions'].forEach((v) {
        appliedPromotions!.add(new Null.fromJson(v));
      });
    }
    if (json['warnings'] != null) {
      warnings = <Null>[];
      json['warnings'].forEach((v) {
        warnings!.add(new Null.fromJson(v));
      });
    }*/
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['supplier_id'] = this.supplierId;
    data['currency'] = this.currency;
    if (this.lines != null) {
      data['lines'] = this.lines!.map((v) => v.toJson()).toList();
    }
    data['sub_total_cents'] = this.subTotalCents;
    data['item_discount_cents'] = this.itemDiscountCents;
    data['order_discount_cents'] = this.orderDiscountCents;
    data['ex_gst_cents'] = this.exGstCents;
    data['gst_cents'] = this.gstCents;
    data['delivery_cents'] = this.deliveryCents;
    data['total_cents'] = this.totalCents;
    data['message'] = this.message;
    if (this.shipping != null) {
      data['shipping'] = this.shipping!.toJson();
    }
    /*if (this.appliedPromotions != null) {
      data['applied_promotions'] =
          this.appliedPromotions!.map((v) => v.toJson()).toList();
    }
    if (this.warnings != null) {
      data['warnings'] = this.warnings!.map((v) => v.toJson()).toList();
    }*/
    return data;
  }
}

class Lines {
  String? cartItemId;
  String? parentCartItemId;
  bool? isFree;
  String? supplyId;
  String? variantId;
  String? name;
  int? quantity;
  int? unitPriceCents;
  int? grossCents;
  int? itemDiscountCents;
  int? netCents;
  int? orderDiscountShareCents;
  int? lineTotalCents;
  int? gstCents;
  String? promotionId;
  String? promotionType;

  Lines(
      {this.cartItemId,
      this.parentCartItemId,
      this.isFree,
      this.supplyId,
      this.variantId,
      this.name,
      this.quantity,
      this.unitPriceCents,
      this.grossCents,
      this.itemDiscountCents,
      this.netCents,
      this.orderDiscountShareCents,
      this.lineTotalCents,
      this.gstCents,
      this.promotionId,
      this.promotionType});

  Lines.fromJson(Map<String, dynamic> json) {
    cartItemId = json['cart_item_id'];
    parentCartItemId = json['parent_cart_item_id'];
    isFree = json['is_free'];
    supplyId = json['supply_id'];
    variantId = json['variant_id'];
    name = json['name'];
    quantity = json['quantity'];
    unitPriceCents = json['unit_price_cents'];
    grossCents = json['gross_cents'];
    itemDiscountCents = json['item_discount_cents'];
    netCents = json['net_cents'];
    orderDiscountShareCents = json['order_discount_share_cents'];
    lineTotalCents = json['line_total_cents'];
    gstCents = json['gst_cents'];
    promotionId = json['promotion_id'];
    promotionType = json['promotion_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cart_item_id'] = this.cartItemId;
    data['parent_cart_item_id'] = this.parentCartItemId;
    data['is_free'] = this.isFree;
    data['supply_id'] = this.supplyId;
    data['variant_id'] = this.variantId;
    data['name'] = this.name;
    data['quantity'] = this.quantity;
    data['unit_price_cents'] = this.unitPriceCents;
    data['gross_cents'] = this.grossCents;
    data['item_discount_cents'] = this.itemDiscountCents;
    data['net_cents'] = this.netCents;
    data['order_discount_share_cents'] = this.orderDiscountShareCents;
    data['line_total_cents'] = this.lineTotalCents;
    data['gst_cents'] = this.gstCents;
    data['promotion_id'] = this.promotionId;
    data['promotion_type'] = this.promotionType;
    return data;
  }
}

class Shipping {
  int? standardCents;
  bool? standardFree;
  bool? expressAvailable;
  int? expressCents;
  String? selected;
  String? reason;
  String? stdEstDelivery;
  String? expressEta;

  Shipping(
      {this.standardCents,
      this.standardFree,
      this.expressAvailable,
      this.expressCents,
      this.selected,
      this.reason,
      this.stdEstDelivery,
      this.expressEta});

  Shipping.fromJson(Map<String, dynamic> json) {
    standardCents = json['standard_cents'];
    standardFree = json['standard_free'];
    expressAvailable = json['express_available'];
    expressCents = json['express_cents'];
    selected = json['selected'];
    reason = json['reason'];
    stdEstDelivery = json['std_est_delivery'];
    expressEta = json['express_eta'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['standard_cents'] = this.standardCents;
    data['standard_free'] = this.standardFree;
    data['express_available'] = this.expressAvailable;
    data['express_cents'] = this.expressCents;
    data['selected'] = this.selected;
    data['reason'] = this.reason;
    data['std_est_delivery'] = this.stdEstDelivery;
    data['express_eta'] = this.expressEta;
    return data;
  }
}
