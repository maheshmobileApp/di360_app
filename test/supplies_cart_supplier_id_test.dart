import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolveSupplierIdForGroup returns the selected supplier UUID', () {
    final vm = SuppliesViewModel();

    vm.suppliesCartData = SupplyCartData(
      supplyCarts: [
        SupplyCarts(
          supply: Supply(
            name: 'Product 1',
            dentalSupplier: DentalSupplier(
              id: 'supplier-uuid-1',
              businessName: 'Acme Dental',
            ),
          ),
        ),
        SupplyCarts(
          supply: Supply(
            name: 'Product 2',
            dentalSupplier: DentalSupplier(
              id: 'supplier-uuid-2',
              businessName: 'Acme Dental',
            ),
          ),
        ),
      ],
    );

    expect(vm.resolveSupplierIdForGroup('Acme Dental'), 'supplier-uuid-1');
  });

  test('free item quantities are tracked independently by variant', () {
    final vm = SuppliesViewModel();

    vm.increaseFreeItemCount(
      'variant-1',
      'paid-product-1',
      supplyId: 'free-supply',
      supplyVariantId: 'variant-1',
      supplyCartId: 'cart-1',
    );
    vm.increaseFreeItemCount(
      'variant-2',
      'paid-product-1',
      supplyId: 'free-supply',
      supplyVariantId: 'variant-2',
      supplyCartId: 'cart-1',
    );

    expect(vm.getFreeItemCount('variant-1', 'paid-product-1'), 1);
    expect(vm.getFreeItemCount('variant-2', 'paid-product-1'), 1);
    expect(vm.getTotalFreeItemCountByProductId('paid-product-1'), 2);
    expect(vm.freeVariantsObject, hasLength(2));
    expect(vm.hasUnsavedFreeItemChanges('cart-1'), isTrue);
    expect(vm.hasUnsavedFreeItemChanges('cart-2'), isFalse);

    vm.decreaseFreeItemCount(
      'variant-1',
      'paid-product-1',
      supplyId: 'free-supply',
      supplyVariantId: 'variant-1',
      supplyCartId: 'cart-1',
    );

    expect(vm.getFreeItemCount('variant-1', 'paid-product-1'), 0);
    expect(vm.getFreeItemCount('variant-2', 'paid-product-1'), 1);
    expect(vm.freeVariantsObject, hasLength(1));
    expect(vm.freeVariantsObject.single['free_supply_variant_id'], 'variant-2');
    expect(vm.hasUnsavedFreeItemChanges('cart-1'), isTrue);
  });

  test('restored free variant quantity is visible and not double-counted', () {
    final vm = SuppliesViewModel();

    for (var index = 0; index < 2; index++) {
      vm.restoreFreeItemVariantSelection(
        variantId: 'free-variant-1',
        productId: 'paid-product-1',
        supplyId: 'free-supply-1',
        supplyCartId: 'cart-1',
        quantity: 2,
      );
    }

    expect(vm.getFreeItemCount('free-variant-1', 'paid-product-1'), 2);
    expect(vm.freeVariantsObject, hasLength(1));
    expect(vm.freeVariantsObject.single['quantity'], 2);
  });
}
