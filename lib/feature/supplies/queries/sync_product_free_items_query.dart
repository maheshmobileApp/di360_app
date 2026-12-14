const String syncProductFreeItemsQuery =
    r'''mutation syncProductFreeItems($cartIds: [uuid!]!, $promotionId: uuid!, $objects: [supply_cart_free_items_insert_input!]!) {
  update_supply_carts(
    where: {id: {_in: $cartIds}}
    _set: {supply_promotion_id: $promotionId}
  ) {
    affected_rows
    __typename
  }
  delete_supply_cart_free_items(where: {supply_cart_id: {_in: $cartIds}}) {
    affected_rows
    __typename
  }
  insert_supply_cart_free_items(objects: $objects) {
    affected_rows
    __typename
  }
}''';
