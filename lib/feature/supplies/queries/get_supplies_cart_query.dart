const String getSuppliesCartQuery = r'''query supply_carts {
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
  supply_carts(order_by: {created_at: desc}) {
    id
    created_at
    updated_at
    quantity
    supply_id
    supply {
      id
      name
      dental_suppliers_id
      image
      gst_applicable
      price_type
      supply_brand_id
      supply_category_id
      supply_variants {
        id
        title
        sku_code
        available_stock
        selling_price
        calculated_price
        image
        __typename
      }
      dental_supplier {
        id
        name
        business_name
        __typename
      }
      supply_promotion_items {
        item_role
        supply_id
        promotion_id
        supply_promotion {
          id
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
          supply_promotion_items(where: {item_role: {_eq: "FREE"}}) {
            supply_id
            item_role
            supply {
              id
              name
              image
              supply_variants {
                id
                title
                color
                actual_price
                sku_code
                selling_price
                calculated_price
                image
                available_stock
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
      j_supply_deals_supplies(
        where: {supply_deal: {start: {_lte: "now()"}, end: {_gte: "now()"}}}
      ) {
        supply_id
        supply_deal_id
        supply_deal {
          id
          name
          image
          buy_quantity
          get_quantity
          start
          end
          type
          description
          price
          deal_on
          __typename
        }
        __typename
      }
      __typename
    }
    supply_variant_id
    supply_promotion_id
    supply_cart_free_items {
      id
      free_supply_id
      free_supply_variant_id
      quantity
      __typename
    }
    supply_variant {
      id
      title
      color
      actual_price
      sku_code
      selling_price
      calculated_price
      image
      available_stock
      __typename
    }
    supply_deal_id
    free_quantity
    __typename
  }
}''';
