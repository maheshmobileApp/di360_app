const String getPromotionsQuery =
    r'''query getPromotions($where: supply_promotions_bool_exp!) {
  supply_promotions(where: $where, order_by: {created_at: desc}) {
    id
    name
    type
    suppliers_id
    scope
    status
    is_active
    start_date
    end_date
    stackable
    requires_code
    usage_limit_per_user
    category_id
    brand_id
    applies_to_all_products
    config
    supply_promotion_items {
      supply_id
      item_role
      supply {
        name
        supply_variants {
          id
          sku_code
          __typename
        }
        __typename
      }
      __typename
    }
    created_at
    __typename
  }
}''';
