class PaymentStatusRes {
  String? orderId;
  String? orderNumber;
  String? status;
  String? paymentStatus;
  String? paymentExpiresAt;
  bool? canRetryPayment;

  PaymentStatusRes(
      {this.orderId,
      this.orderNumber,
      this.status,
      this.paymentStatus,
      this.paymentExpiresAt,
      this.canRetryPayment});

  PaymentStatusRes.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    orderNumber = json['order_number'];
    status = json['status'];
    paymentStatus = json['payment_status'];
    paymentExpiresAt = json['payment_expires_at'];
    canRetryPayment = json['can_retry_payment'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['order_id'] = this.orderId;
    data['order_number'] = this.orderNumber;
    data['status'] = this.status;
    data['payment_status'] = this.paymentStatus;
    data['payment_expires_at'] = this.paymentExpiresAt;
    data['can_retry_payment'] = this.canRetryPayment;
    return data;
  }
}
