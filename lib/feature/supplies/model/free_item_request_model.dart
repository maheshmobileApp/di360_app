class FreeItemRequest {
  final String freeSupplyId;
  final String freeSupplyVariantId;
  final int quantity;
  final String supplyCartId;

  FreeItemRequest({
    required this.freeSupplyId,
    required this.freeSupplyVariantId,
    required this.quantity,
    required this.supplyCartId,
  });

  Map<String, dynamic> toJson() {
    return {
      "free_supply_id": freeSupplyId,
      "free_supply_variant_id": freeSupplyVariantId,
      "quantity": quantity,
      "supply_cart_id": supplyCartId,
    };
  }
}