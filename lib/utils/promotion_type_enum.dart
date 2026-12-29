
enum PromotionType {
  percentageDiscount('PERCENTAGE_DISCOUNT'),
  fixedAmountDiscount('FIXED_AMOUNT_DISCOUNT'),
  buyXGetYFree('BUY_X_GET_Y_FREE'),
  bulkAndVolumeDiscount('VOLUME_DISCOUNT'),
  buyXGetYOff('BUY_X_GET_Y_PERCENT'),
  spendAndSave('SPEND_AND_SAVE'),
  categoryDiscount('CATEGORY_DISCOUNT'),
  brandDiscount('BRAND_DISCOUNT'),
  clearanceDiscount('CLEARANCE_PERCENTAGE');

  const PromotionType(this.value);

  final String value;

  static PromotionType? fromValue(String? value) {
    if (value == null) return null;

    for (final type in PromotionType.values) {
      if (type.value == value) {
        return type;
      }
    }

    return null;
  }
}
