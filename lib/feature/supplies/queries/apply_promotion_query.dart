const String applyPromotionQuery =
    r'''mutation applyPromotion($id: uuid!, $supply_promotion_id: uuid) {
  update_supply_carts_by_pk(
    pk_columns: {id: $id}
    _set: {supply_promotion_id: $supply_promotion_id}
  ) {
    id
    __typename
  }
}''';
