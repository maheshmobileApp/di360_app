const String getSuppliesListQuery =
    r'''query supplies($supplierId: uuid, $excludeIds: [uuid!], $limit: Int) {
  scoped_promotions: supply_promotions(
    where: {is_active: {_eq: true}, type: {_in: ["CATEGORY_DISCOUNT", "BRAND_DISCOUNT"]}}
  ) {
    id
    name
    type
    is_active
    stackable
    config
    applies_to_all_products
    category_id
    brand_id
    start_date
    end_date
    used_count
    suppliers_id
    __typename
  }
  supplies(
    where: {dental_suppliers_id: {_eq: $supplierId}, product_status: {_eq: "ACTIVE"}}
    limit: $limit
    order_by: {created_at: desc}
  ) {
    id
    name
    image
    min_stock
    supply_category_id
    supply_brand_id
    price_type
    gst_rate
    dental_supplier {
      id
      business_name
      __typename
    }
    supply_brand {
      id
      name
      __typename
    }
    supply_variants(order_by: {make_default: desc}) {
      id
      selling_price
      calculated_price
      actual_price
      available_stock
      supply_reviews_aggregate {
        aggregate {
          count
          sum {
            rating
            __typename
          }
          __typename
        }
        __typename
      }
      __typename
    }
    __typename
  }
}''';
