class CheckoutPlaceRes {
  String? id;
  String? orderId;
  int? orderNumber;
  String? status;
  String? paymentStatus;
  int? totalCents;
  Payment? payment;

  CheckoutPlaceRes(
      {this.id,
      this.orderId,
      this.orderNumber,
      this.status,
      this.paymentStatus,
      this.totalCents,
      this.payment});

  CheckoutPlaceRes.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    orderNumber = json['order_number'];
    status = json['status'];
    paymentStatus = json['payment_status'];
    totalCents = json['total_cents'];
    payment =
        json['payment'] != null ? new Payment.fromJson(json['payment']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['order_id'] = this.orderId;
    data['order_number'] = this.orderNumber;
    data['status'] = this.status;
    data['payment_status'] = this.paymentStatus;
    data['total_cents'] = this.totalCents;
    if (this.payment != null) {
      data['payment'] = this.payment!.toJson();
    }
    return data;
  }
}

class Payment {
  String? clientSecret;
  String? stripeAccountId;
  int? amountCents;
  String? expiresAt;

  Payment(
      {this.clientSecret,
      this.stripeAccountId,
      this.amountCents,
      this.expiresAt});

  Payment.fromJson(Map<String, dynamic> json) {
    clientSecret = json['client_secret'];
    stripeAccountId = json['stripe_account_id'];
    amountCents = json['amount_cents'];
    expiresAt = json['expires_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['client_secret'] = this.clientSecret;
    data['stripe_account_id'] = this.stripeAccountId;
    data['amount_cents'] = this.amountCents;
    data['expires_at'] = this.expiresAt;
    return data;
  }
}
