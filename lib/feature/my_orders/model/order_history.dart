class OrderHistoryRes {
  String? orderId;
  List<Rows>? rows;

  OrderHistoryRes({this.orderId, this.rows});

  OrderHistoryRes.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    if (json['rows'] != null) {
      rows = <Rows>[];
      json['rows'].forEach((v) {
        rows!.add(new Rows.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['order_id'] = this.orderId;
    if (this.rows != null) {
      data['rows'] = this.rows!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Rows {
  String? id;
  String? type;
  String? createdAt;
  String? statusCode;
  String? statusLabel;
  String? activityCode;
  String? activityLabel;
  String? dispatchId;
  dynamic? dispatchNumber;
  String? invoiceNumber;
  String? postalService;
  String? trackingNumber;
  Null? invoiceFile;
  bool? isDeleted;
  bool? hasVersions;
  int? itemCount;
  dynamic? sentQuantity;
  List<Null>? items;
  List<Null>? versions;

  Rows(
      {this.id,
      this.type,
      this.createdAt,
      this.statusCode,
      this.statusLabel,
      this.activityCode,
      this.activityLabel,
      this.dispatchId,
      this.dispatchNumber,
      this.invoiceNumber,
      this.postalService,
      this.trackingNumber,
      this.invoiceFile,
      this.isDeleted,
      this.hasVersions,
      this.itemCount,
      this.sentQuantity,
      this.items,
      this.versions});

  Rows.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    createdAt = json['created_at'];
    statusCode = json['status_code'];
    statusLabel = json['status_label'];
    activityCode = json['activity_code'];
    activityLabel = json['activity_label'];
    dispatchId = json['dispatch_id'];
    dispatchNumber = json['dispatch_number'];
    invoiceNumber = json['invoice_number'];
    postalService = json['postal_service'];
    trackingNumber = json['tracking_number'];
    invoiceFile = json['invoice_file'];
    isDeleted = json['is_deleted'];
    hasVersions = json['has_versions'];
    itemCount = json['item_count'];
    sentQuantity = json['sent_quantity'];
    
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['created_at'] = this.createdAt;
    data['status_code'] = this.statusCode;
    data['status_label'] = this.statusLabel;
    data['activity_code'] = this.activityCode;
    data['activity_label'] = this.activityLabel;
    data['dispatch_id'] = this.dispatchId;
    data['dispatch_number'] = this.dispatchNumber;
    data['invoice_number'] = this.invoiceNumber;
    data['postal_service'] = this.postalService;
    data['tracking_number'] = this.trackingNumber;
    data['invoice_file'] = this.invoiceFile;
    data['is_deleted'] = this.isDeleted;
    data['has_versions'] = this.hasVersions;
    data['item_count'] = this.itemCount;
    data['sent_quantity'] = this.sentQuantity;
   
    return data;
  }
}
