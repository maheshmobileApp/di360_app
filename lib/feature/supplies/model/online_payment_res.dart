class OnlinePaymentRes {
  String? stripeAccountId;
  int? amountCents;
  String? currency;

  OnlinePaymentRes({this.stripeAccountId, this.amountCents, this.currency});

  OnlinePaymentRes.fromJson(Map<String, dynamic> json) {
    stripeAccountId = json['stripe_account_id'];
    amountCents = json['amount_cents'];
    currency = json['currency'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['stripe_account_id'] = this.stripeAccountId;
    data['amount_cents'] = this.amountCents;
    data['currency'] = this.currency;
    return data;
  }
}
