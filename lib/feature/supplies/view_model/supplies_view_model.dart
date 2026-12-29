import 'dart:io';

import 'package:di360_flutter/common/constants/local_storage_const.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/core/google_places_headers.dart';
import 'package:di360_flutter/core/http_service.dart';
import 'package:di360_flutter/data/local_storage.dart';
import 'package:di360_flutter/feature/learning_hub/model_class/new_course_model.dart';
import 'package:di360_flutter/feature/supplies/model/checkout_place_res.dart';
import 'package:di360_flutter/feature/supplies/model/checkout_response.dart';
import 'package:di360_flutter/feature/supplies/model/dental_professional_address_res.dart';
import 'package:di360_flutter/feature/supplies/model/favourites_keys_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_account_towards_supplier_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_dental_suppliers.dart';
import 'package:di360_flutter/feature/supplies/model/get_promotions_for_scoped_promotions.dart';
import 'package:di360_flutter/feature/supplies/model/get_supplies_res.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_carts.dart';
import 'package:di360_flutter/feature/supplies/model/get_supply_categories.dart';
import 'package:di360_flutter/feature/supplies/model/online_payment_res.dart';
import 'package:di360_flutter/feature/supplies/model/payment_status_res.dart';
import 'package:di360_flutter/feature/supplies/model/shipping_charges_res.dart';
import 'package:di360_flutter/feature/supplies/model/supplier_account_practice.dart';
import 'package:di360_flutter/feature/supplies/model/supplier_account_res.dart';
import 'package:di360_flutter/feature/supplies/model/supply_brands_res.dart';
import 'package:di360_flutter/feature/supplies/model/sync_product_free_items_res.dart';
import 'package:di360_flutter/feature/supplies/repository/supplies_repo_impl.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/loader.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:di360_flutter/utils/user_role_enum.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class SuppliesViewModel extends ChangeNotifier {
  final SuppliesRepoImpl repo = SuppliesRepoImpl();
  final HttpService _http = HttpService();
  GetSupplyData? supplyData;
  Supplies? suppliesDetailsData;
  List<ScopedPromotions>? scopedPromotions;
  SupplyCartData? suppliesCartData;
  List<DentalProfessionalAddresses>? dentalProfessionalAddress;

  final locationController = TextEditingController();
  final otherTypeController = TextEditingController();
  final practiceNameController = TextEditingController();
  final nameController = TextEditingController();
  final addressline1Controller = TextEditingController();
  final addressline2Controller = TextEditingController();
  final landmarkController = TextEditingController();
  final cityController = TextEditingController();
  final companyNameController = TextEditingController();
  final postcodeController = TextEditingController();
  final compNameController = TextEditingController();
  final compCompanyNameController = TextEditingController();
  final accountNumberController = TextEditingController();
  final emailController = TextEditingController();
  final deliveryDateController = TextEditingController();
  final contactPersonController = TextEditingController();
  final businessPersonController = TextEditingController();
  final phoneController = TextEditingController();
  final abnController = TextEditingController();
  final billingAddressController = TextEditingController();
  final notesController = TextEditingController();
  final countryController = TextEditingController();
  final stateController = TextEditingController();
  final messageController = TextEditingController();
  double? longitude;
  double? latitude;
  final FocusNode locationFocusNode = FocusNode();

  CheckoutResponse? checkoutResponse;
  OnlinePaymentRes? onlinePaymentRes;
  CheckoutPlaceRes? checkoutPlaceRes;
  PaymentStatusRes? paymentStatusRes;

  SyncProductFreeItemsData? syncProductFreeItemsData;
  GetPromotionsForScopedPromotionsData? getPromotionsForScopedPromotionsData;

  bool isFilterApplied = false;
  bool isAccountNoAvailable = false;

  List<File>? selectedAttachments;

  void setAttachment(List<File>? value) {
    selectedAttachments = value;
    notifyListeners();
  }

  void setAccountNumberStatus(bool val) {
    isAccountNoAvailable = val;
    notifyListeners();
  }

  String paymentMode = "account";

  void setPaymentMode(String value) {
    paymentMode = value;
    notifyListeners();
  }

  void setFilterApplied(bool val) {
    isFilterApplied = val;
    notifyListeners();
  }

  FavouritesKeysData? favouritesKeysData;

  String? addressType;
  String selectedType = "";
  String accountPayType = "";
  String billingType = "NEW";

  void setAccountPayType(String value) {
    accountPayType = value;
    notifyListeners();
  }

  void setBillingType(String value) {
    billingType = value;
    notifyListeners();
  }

  String shippingMethod = "standard";

  void setShippingMethod(String value) {
    shippingMethod = value;
    notifyListeners();
  }

  void setSelectedType(String value) {
    selectedType = value;
    notifyListeners();
  }

  void setAddressType(String value) {
    addressType = value;
    notifyListeners();
  }

  int _supplyLimit = 20;
  int _supplyOffset = 0;

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMoreData = true;

  int selectedTotal = 0;

  int totalAvailableOptionPrice = 0;

  // selected promotion per variant: scopedPromotion.id | 'supply'
  final Map<String, String?> _selectedPromotion = {};

  String? getSelectedPromotion(String variantId) =>
      _selectedPromotion[variantId];

  void setSelectedPromotion(String variantId, String? value) {
    _selectedPromotion[variantId] = value;
    notifyListeners();
  }

  // Resolves the actual promotion ID to send to the API for a given variant.
  // Returns supply promotion ID if 'supply' selected, scoped promotion ID otherwise.
  String? resolvePromotionId(
    String variantId,
    Supplies? suppliesDetails,
    List<ScopedPromotions>? scopedList,
  ) {
    final selectedId = getSelectedPromotion(variantId);
    if (selectedId == 'supply') {
      return suppliesDetails?.supplyPromotionItems
          ?.firstWhere(
            (item) =>
                item.supplyPromotion?.config?.appliesVariantIds
                        ?.contains(variantId) ==
                    true &&
                item.supplyPromotion?.isActive == true,
            orElse: () => SupplyPromotionItems(),
          )
          .supplyPromotion
          ?.id;
    }
    final activeScopedList = (scopedList ?? [])
        .where((sp) =>
            sp.isActive == true &&
            sp.suppliersId == suppliesDetails?.dentalSuppliersId &&
            (sp.categoryId == suppliesDetails?.supplyCategoryId ||
                sp.brandId == suppliesDetails?.supplyBrandId))
        .toList();
    if (activeScopedList.isEmpty) {
      // fall back to supply promotion if no scoped available
      return suppliesDetails?.supplyPromotionItems
          ?.firstWhere(
            (item) =>
                item.supplyPromotion?.config?.appliesVariantIds
                        ?.contains(variantId) ==
                    true &&
                item.supplyPromotion?.isActive == true,
            orElse: () => SupplyPromotionItems(),
          )
          .supplyPromotion
          ?.id;
    }
    return activeScopedList
            .where((sp) => sp.id == selectedId)
            .firstOrNull
            ?.id ??
        activeScopedList.first.id;
  }

  //cart quantity
  final Map<String, int> _cartQuantity = {};

  int getQuantity(String productId) {
    return _cartQuantity[productId] ?? 0;
  }

  void increaseQuantity(String productId) {
    _cartQuantity[productId] = getQuantity(productId) + 1;
    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    if (getQuantity(productId) > 0) {
      _cartQuantity[productId] = getQuantity(productId) - 1;

      if (_cartQuantity[productId] == 0) {
        _cartQuantity.remove(productId);
      }

      notifyListeners();
    }
  }

  void resetQuantity(String productId) {
    _cartQuantity.remove(productId);
    notifyListeners();
  }

  void clearCartQuantity() {
    _cartQuantity.clear();
    notifyListeners();
  }

  Map<String, bool> get selectedProducts => _selectedProducts;

  final Map<String, bool> _selectedProducts = {};
  String? _selectedSupplier;

  void clearSelectedSuppliersAndProducts() {
    _selectedSupplier = null;
    _selectedProducts.clear();

    notifyListeners();
  }

  bool isProductSelected(String cartId) {
    return _selectedProducts[cartId] ?? false;
  }

  void toggleProduct(
    SupplyCarts item,
    bool value,
  ) {
    final supplier = item.supply?.dentalSupplier?.businessName ?? "";

    // Switching supplier
    if (_selectedSupplier != supplier) {
      _selectedProducts.clear();
      _selectedSupplier = supplier;
    }

    _selectedProducts[item.id!] = value;

    // If no products remain selected, clear supplier
    final hasSelected = _selectedProducts.values.any((e) => e);

    if (!hasSelected) {
      _selectedSupplier = null;
    }

    notifyListeners();
  }

  void toggleSupplier(
    String supplierName,
    bool value,
  ) {
    final carts = suppliesCartData?.supplyCarts ?? [];

    _selectedProducts.clear();

    if (value) {
      _selectedSupplier = supplierName;

      // Select all products of this supplier
      for (final item in carts) {
        if (item.supply?.dentalSupplier?.businessName == supplierName) {
          _selectedProducts[item.id!] = true;
        }
      }
    } else {
      _selectedSupplier = null;
    }

    notifyListeners();
  }

  bool isSupplierSelected(String supplierName) {
    return _selectedSupplier == supplierName &&
        _selectedProducts.values.any((e) => e);
  }

  String? resolveSupplierIdForGroup(String supplierName) {
    final carts = suppliesCartData?.supplyCarts ?? [];

    for (final item in carts) {
      final businessName = item.supply?.dentalSupplier?.businessName ?? '';
      if (businessName == supplierName) {
        final supplierId = item.supply?.dentalSupplier?.id;
        if (supplierId != null && supplierId.isNotEmpty) {
          return supplierId;
        }
      }
    }

    return null;
  }

  bool? supplierCheckboxValue(String supplierName) {
    final carts = suppliesCartData?.supplyCarts ?? [];

    final supplierItems = carts.where(
      (e) => e.supply?.dentalSupplier?.businessName == supplierName,
    );

    final total = supplierItems.length;

    final selected = supplierItems
        .where(
          (e) => _selectedProducts[e.id] ?? false,
        )
        .length;

    if (selected == 0) return false;

    if (selected == total) return true;

    return null;
  }

  Future<void> getSuppliers(
    BuildContext context, {
    bool isLoadMore = false,
  }) async {
    if (isLoading || isLoadingMore) return;
    if (isLoadMore && !hasMoreData) return;

    if (isLoadMore) {
      isLoadingMore = true;
    } else {
      isLoading = true;
      _supplyOffset = 0;
      hasMoreData = true;
      Loaders.circularShowLoader(context);
    }

    final variables = {
      "andList": [
        {
          "status": {"_eq": "APPROVED"}
        },
        {
          "product_status": {"_eq": "ACTIVE"}
        },
        {
          "name": {"_ilike": "%%"}
        },
        {
          "supply_brand": {
            "status": {"_eq": "ACTIVE"}
          }
        },
        {
          "supply_category": {
            "status": {"_eq": "ACTIVE"}
          }
        },
        {
          "supply_sub_category": {
            "status": {"_eq": "ACTIVE"}
          }
        },
        {
          "supply_variants": {
            "make_default": {"_eq": true}
          }
        }
      ],
      "limit": _supplyLimit,
      "offset": _supplyOffset,
    };

    final res = await repo.getSuppliers(variables);

    final newItems = res.supplies ?? [];

    if (isLoadMore) {
      supplyData?.supplies?.addAll(newItems);
    } else {
      supplyData = res;
    }

    if (newItems.length < _supplyLimit) {
      hasMoreData = false;
    } else {
      _supplyOffset += _supplyLimit;
    }

    if (!isLoadMore) {
      Loaders.circularHideLoader(context);
      isLoading = false;
    } else {
      isLoadingMore = false;
    }

    await getFavouriteKeys();
    await getSuppliesCart(context);

    notifyListeners();
  }

  Future<void> addToCart(BuildContext context, String supplyId,
      String supplyVariantId, int quantity,
      {String? promotionId}) async {
    Loaders.circularShowLoader(context);

    final variables = {
      "supply_carts": {
        "supply_id": supplyId,
        "supply_variant_id": supplyVariantId,
        "quantity": quantity,
        if (promotionId != null) "supply_promotion_id": promotionId,
      }
    };

    final res = await repo.addToCart(variables);
    Loaders.circularHideLoader(context);
  }

  Future<void> getSuppliesDetails(BuildContext context, String supplyId) async {
    Loaders.circularShowLoader(context);

    final variables = {"id": supplyId};

    final res = await repo.getSuppliesDetails(variables);
    suppliesDetailsData = res.supplies?.firstOrNull;
    scopedPromotions = res.scopedPromotions;
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  Future<void> getSuppliesCart(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final res = await repo.getSupplyCarts();
    suppliesCartData = res;
    _restoreFreeItemSelections();
    scopedPromotions = res.scopedPromotions;
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  Future<void> getDentalProfessionalAddress(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final res = await repo.dentalProfessionalAddress();
    dentalProfessionalAddress = res;
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  Future<bool> checkValidFields() async {
    final requiredFields = <String, String>{
      'address type': addressType ?? '',
      if (addressType == 'Other') 'other type': otherTypeController.text,
      'contact name': nameController.text,
      'email': emailController.text,
      'address line 1': addressline1Controller.text,
      'landmark': landmarkController.text,
      'city': cityController.text,
      'state': selectedState,
      'country': selectedCountry,
      'postcode': postcodeController.text,
    };

    for (final field in requiredFields.entries) {
      if (field.value.trim().isEmpty) {
        scaffoldMessenger('Please enter ${field.key}');
        return false;
      }
    }

    return true;
  }

  Future<void> addAddress(BuildContext context) async {
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);
    final isProfessional = type == UserRole.professional.value;
    if (!await checkValidFields()) return;
    Loaders.circularShowLoader(context);
    final variables = isProfessional
        ? {
            "dental_professional_addressees": {
              "type": addressType,
              "other_type_name": otherTypeController.text,
              "short_name": nameController.text,
              "line_1": addressline1Controller.text,
              "line_2": addressline2Controller.text,
              "landmark": landmarkController.text,
              "city": cityController.text,
              "state": selectedState,
              "country": selectedCountry,
              "postal_code": postcodeController.text,
              "latitude": 0,
              "longitude": 0,
              "google_place_id": "PLACE_ID123",
              "make_default": true
            }
          }
        : {
            "dental_practice_addressees": {
              "type": addressType,
              "other_type_name": otherTypeController.text,
              "practice_name": "test",
              "short_name": nameController.text,
              "line_1": addressline1Controller.text,
              "line_2": addressline2Controller.text,
              "landmark": landmarkController.text,
              "city": cityController.text,
              "state": selectedState,
              "country": selectedCountry,
              "postal_code": postcodeController.text,
              "latitude": 0,
              "longitude": 0,
              "google_place_id": "PLACE_ID123",
              "make_default": true
            }
          };

    final res = await repo.addAddress(variables);
    await getDentalProfessionalAddress(context);
    navigationService.goBack();
    clearAddressFields();
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  clearAddressFields() {
    locationController.clear();
    otherTypeController.clear();
    nameController.clear();
    addressline1Controller.clear();
    addressline2Controller.clear();
    landmarkController.clear();
    cityController.clear();
    companyNameController.clear();
    postcodeController.clear();
    compNameController.clear();
    compCompanyNameController.clear();
    accountNumberController.clear();
    emailController.clear();

    selectedState = "";
    selectedCountry = "";
  }

  SupplyCarts? getCartItemBySupplyId(String supplyId) {
    return suppliesCartData?.supplyCarts?.cast<SupplyCarts?>().firstWhere(
          (item) => item?.supplyId == supplyId,
          orElse: () => null,
        );
  }

  Future<void> increaseQuantityById(BuildContext context, String id, int amount,
      {bool showLoader = true, bool refreshCart = true}) async {
    if (showLoader) {
      Loaders.circularShowLoader(context);
    }
    final variables = {"id": id, "amount": amount};
    print("*******$variables");

    await repo.increaseQuantityById(variables);
    if (refreshCart) {
      suppliesCartData = await repo.getSupplyCarts();
      _restoreFreeItemSelections();
    }
    if (showLoader) {
      Loaders.circularHideLoader(context);
    }

    notifyListeners();
  }

  Future<void> decreaseQuantityById(BuildContext context, String id) async {
    Loaders.circularShowLoader(context);
    final variables = {"id": id};
    final res = await repo.decreaseQuantityById(variables);
    await getSuppliesCart(context);
    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Future<void> deleteCartItem(BuildContext context, String id) async {
    Loaders.circularShowLoader(context);
    final variables = {"id": id};
    print("****************$variables");

    final res = await repo.deleteCartItem(variables);
    await getSuppliesCart(context);
    navigationService.goBack();
    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  Future<void> addMultipleProductsToCart(
    BuildContext context,
    String supplyId,
    List<SupplyVariants> variants, {
    Supplies? suppliesDetails,
  }) async {
    final selectedVariants = variants.where((variant) {
      return variant.id != null &&
          variant.id!.isNotEmpty &&
          getQuantity(variant.id!) > 0;
    }).toList();

    if (supplyId.isEmpty || selectedVariants.isEmpty) {
      scaffoldMessenger("Select a quantity for at least one option");
      return;
    }

    Loaders.circularShowLoader(context);
    try {
      suppliesCartData = await repo.getSupplyCarts();
      _restoreFreeItemSelections();
      final existingCartItems = {
        for (final item in suppliesCartData?.supplyCarts ?? [])
          if (item.supplyId == supplyId &&
              item.supplyVariantId != null &&
              item.id != null)
            item.supplyVariantId!: item,
      };
      final newObjects = <Map<String, Object>>[];

      for (final variant in selectedVariants) {
        final variantId = variant.id!;
        final quantity = getQuantity(variantId);
        final existingCartItem = existingCartItems[variantId];
        final promotionId =
            resolvePromotionId(variantId, suppliesDetails, scopedPromotions);

        if (existingCartItem?.id != null) {
          await increaseQuantityById(
            context,
            existingCartItem!.id!,
            quantity,
            showLoader: false,
            refreshCart: false,
          );
          // update promotion on existing cart item if it changed
          if (promotionId != null &&
              promotionId != existingCartItem.supplyPromotionId) {
            await applyPromotion(existingCartItem?.id ?? "", promotionId);
          }
        } else {
          newObjects.add({
            "supply_id": supplyId,
            "supply_variant_id": variantId,
            "quantity": quantity,
            if (promotionId != null) "supply_promotion_id": promotionId,
          });
        }
      }

      if (newObjects.isNotEmpty) {
        print("NewObjects ******$newObjects");
        await repo.addMultipleProductsToCart({"objects": newObjects});
      }
      suppliesCartData = await repo.getSupplyCarts();
      _restoreFreeItemSelections();
      selectedVariants.forEach((variant) {
        resetQuantity(variant.id!);
      });
      navigationService.navigateTo(RouteList.suppliesCartView);
    } finally {
      Loaders.circularHideLoader(context);
    }

    notifyListeners();
  }

  /*double totalSelectedCartAmount = 0.0;

  void addTotalSelectedCartAmount(double total) {
    totalSelectedCartAmount += total;
    notifyListeners();
  }*/

  double get selectedProductsTotalPrice {
    final cartItems = suppliesCartData?.supplyCarts ?? [];

    double total = 0;

    for (final item in cartItems) {
      final isSelected = _selectedProducts[item.id] ?? false;

      if (isSelected) {
        total += _getCartItemTotalPrice(item);
      }
    }

    return total;
  }

  double _getCartItemTotalPrice(SupplyCarts item) {
    final supply = item.supply;
    final variant = item.supplyVariant;
    final rawPrice = supply?.priceType == "exclusive"
        ? variant?.calaculatedPrice
        : variant?.sellingPrice;
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;
    final quantity = item.quantity ?? 0;
    final appliedPromotionId = item.supplyPromotionId;

    final supplyPromotion = appliedPromotionId != null
        ? supply?.supplyPromotionItems
            ?.firstWhere(
              (promotionItem) =>
                  promotionItem.supplyPromotion?.id == appliedPromotionId,
              orElse: () => SupplyPromotionItems(),
            )
            .supplyPromotion
        : null;

    final activeScopedPromotions = (scopedPromotions ?? [])
        .where((promotion) =>
            promotion.isActive == true &&
            promotion.suppliersId == supply?.dentalSuppliersId &&
            (promotion.categoryId == supply?.supplyCategoryId ||
                promotion.brandId == supply?.supplyBrandId))
        .toList();
    final activeScopedPromotion = appliedPromotionId != null
        ? activeScopedPromotions
            .where((promotion) => promotion.id == appliedPromotionId)
            .firstOrNull
        : activeScopedPromotions.firstOrNull;

    final type = supplyPromotion?.type ?? "";
    final tiers = supplyPromotion?.config?.tiers ?? [];
    final matchedTier =
        tiers.where((tier) => (tier.q ?? 0) <= quantity).fold<Tiers?>(
              null,
              (best, tier) =>
                  best == null || (tier.q ?? 0) > (best.q ?? 0) ? tier : best,
            );
    final matchedBuyXGetYTier =
        tiers.where((tier) => (tier.buyQty ?? 0) <= quantity).fold<Tiers?>(
              null,
              (best, tier) =>
                  best == null || (tier.buyQty ?? 0) > (best.buyQty ?? 0)
                      ? tier
                      : best,
            );
    final finalTier = type == PromotionType.buyXGetYOff.value
        ? matchedBuyXGetYTier
        : matchedTier;

    var discount = 0;
    if (type == PromotionType.percentageDiscount.value ||
        type == PromotionType.bulkAndVolumeDiscount.value) {
      discount = finalTier?.d?.toInt() ?? 0;
    } else if (type == PromotionType.fixedAmountDiscount.value) {
      discount = supplyPromotion?.config?.amountOff ?? 0;
    } else if (type == PromotionType.buyXGetYOff.value) {
      discount = finalTier?.discountPct?.toInt() ?? 0;
    } else if (type == PromotionType.clearanceDiscount.value) {
      discount = supplyPromotion?.config?.percentOff ?? 0;
    }

    final hasMatchingScopedPromotion =
        activeScopedPromotion?.isActive == true &&
            (supply?.supplyCategoryId == activeScopedPromotion?.categoryId ||
                supply?.supplyBrandId == activeScopedPromotion?.brandId);
    final offerIsEligible = hasMatchingScopedPromotion ||
        (type == PromotionType.percentageDiscount.value && finalTier != null) ||
        type == PromotionType.fixedAmountDiscount.value ||
        (type == PromotionType.bulkAndVolumeDiscount.value &&
            finalTier != null) ||
        (type == PromotionType.buyXGetYOff.value && finalTier != null) ||
        type == PromotionType.clearanceDiscount.value;

    final offerPrice = activeScopedPromotion?.isActive == true
        ? price * (1 - (activeScopedPromotion?.config?.percentOff ?? 0) / 100)
        : type == PromotionType.percentageDiscount.value ||
                type == PromotionType.bulkAndVolumeDiscount.value ||
                type == PromotionType.buyXGetYOff.value ||
                type == PromotionType.clearanceDiscount.value
            ? price * (1 - discount / 100)
            : type == PromotionType.fixedAmountDiscount.value
                ? price - discount
                : price;

    return (offerIsEligible ? offerPrice : price) * quantity;
  }

  List<String> filterStates = [
    "Australian Capital Territory",
    "New South Wales",
    "Northern Territory",
    "Queensland",
    "South Australia",
    "Western Australia",
    "Victoria",
  ];

  List<String> filterCountry = [
    "Australia",
  ];

  String selectedState = "";
  void setSelectedState(String value) {
    selectedState = value;
    notifyListeners();
  }

  String selectedCountry = "";
  void setSelectedCountry(String value) {
    selectedCountry = value;
    notifyListeners();
  }

  String? selectedAddressId;

  DentalProfessionalAddresses? get selectedProfessionalAddress {
    final addresses = dentalProfessionalAddress;

    if (addresses == null || addresses.isEmpty) {
      return null;
    }

    if (selectedAddressId == null) {
      return addresses.first;
    }

    for (final address in addresses) {
      if (address.id == selectedAddressId) {
        return address;
      }
    }

    return addresses.first;
  }

  void setSelectedAddress(String addressId) {
    selectedAddressId = addressId;
    notifyListeners();
  }

  bool checkAddressDetails() {
    if (selectedProfessionalAddress == null) {
      scaffoldMessenger("Please select address");
      return false;
    }
    return true;
  }

  bool checkPaymentDetails() {
    return accountPayType == "yes" || billingType == "EXISTING"
        ? checkAccountPayDetails()
        : checkPaymentDetailsFields();
  }

  bool checkAccountPayDetails() {
    if (compNameController.text.trim().isEmpty ||
        compCompanyNameController.text.trim().isEmpty ||
        accountNumberController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      scaffoldMessenger("Please enter payment details");
      return false;
    }

    return true;
  }

  bool checkPaymentDetailsFields() {
    if (contactPersonController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      scaffoldMessenger("Please enter payment details");
      return false;
    }

    return true;
  }

  AccountData? accountTowardsSupplier;

  Future<void> getAccountTowardsSupplier(
      BuildContext context, String supplierId, String companyName) async {
    final email = await LocalStorage.getStringVal(LocalStorageConst.emailId);
    final name = await LocalStorage.getStringVal(LocalStorageConst.name);
    Loaders.circularShowLoader(context);
    final variables = {"supplier_id": supplierId};

    final res = await repo.getAccountTowardsSupplier(variables);
    if (res.supplierAccounts?.isEmpty == true) {
      scaffoldMessenger("No account found for this supplier");
      setBillingType("NEW");
      accountNumberController.text = "";
      Loaders.circularHideLoader(context);
    } else {
      setBillingType("EXISTING");
      accountTowardsSupplier = res;
      accountNumberController.text =
          accountTowardsSupplier?.supplierAccounts?.first.accountNumber ?? "";
      setAccountNumberStatus(false);

      Loaders.circularHideLoader(context);

      notifyListeners();
    }
    compCompanyNameController.text = companyName;
    emailController.text = email;
    compNameController.text = name;
  }

  Future<void> addFavourites(
      String supplyId, String supplyVariantId, BuildContext context) async {
    Loaders.circularShowLoader(context);

    final variables = {
      "supply_favorites": {
        "supply_id": supplyId,
        "supply_variant_id": supplyVariantId
      }
    };
    final res = await repo.addFavourite(variables);
    await getFavouriteKeys();
    Loaders.circularHideLoader(context);

    if (res != null) {
      scaffoldMessenger("Added to Favourites");
    }
  }

  ShippingChargesData? shippingChargesData;

  Future<void> getShippingCharges(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final variables = {
      "where": {
        "is_active": {"_eq": true}
      }
    };
    final res = await repo.getShippingCharges(variables);
    shippingChargesData = res;

    Loaders.circularHideLoader(context);
  }

  Future<void> deleteFavourites(
      String supplyId, String supplyVariantId, BuildContext context) async {
    Loaders.circularShowLoader(context);
    final variables = {
      "supplyId": supplyId,
      "supplyVariantId": supplyVariantId
    };
    final res = await repo.deleteFavourite(variables);
    await getFavouriteKeys();
    Loaders.circularHideLoader(context);

    if (res != null) {
      scaffoldMessenger("Removed from Favourites");
    }
  }

  Future<void> getFavouriteKeys() async {
    final variables = {};
    final res = await repo.getFavouritesKeys(variables);

    if (res != null) {
      favouritesKeysData = res;
      notifyListeners();
    }
  }

  SupplierAccountData? supplierAccountData;
  SupplierAccountPracticeData? supplierAccountPractice;

  Future<void> addSupplierAccountRequest(BuildContext context) async {
    Loaders.circularShowLoader(context);
    print("*********addSupplierAccount**********");

    final cartItem = suppliesCartData?.supplyCarts?.firstWhere(
      (item) => _selectedProducts[item.id] ?? false,
      orElse: () => SupplyCarts(),
    );
    final supplierId = cartItem?.supply?.dentalSuppliersId ?? "";
    final variables = {
      "supplier_account_request": {
        "supplier_id": supplierId,
        "practice_name": null,
        "name": contactPersonController.text,
        "email": emailController.text,
        "phone": phoneController.text,
        "abn_number": abnController.text,
        "billing_address": billingAddressController.text,
        "notes": notesController.text,
        "status": "PENDING"
      }
    };
    final res = await repo.addSupplierAccountRequest(variables);

    if (res != null) {
      supplierAccountData = res;
      Loaders.circularHideLoader(context);

      notifyListeners();
    }
  }

  Future<void> addSupplierAccount(BuildContext context) async {
    Loaders.circularShowLoader(context);
    final userId = await LocalStorage.getStringVal(LocalStorageConst.userId);
    final type = await LocalStorage.getStringVal(LocalStorageConst.type);

    final cartItem = suppliesCartData?.supplyCarts?.firstWhere(
      (item) => _selectedProducts[item.id] ?? false,
      orElse: () => SupplyCarts(),
    );
    final supplierId = cartItem?.supply?.dentalSuppliersId ?? "";
    final variables = {
      "supplier_account": {
        "supplier_id": supplierId,
        "account_number": accountNumberController.text,
      }
    };

    final res = await repo.addSupplierAccount(variables);

    if (res != null) {
      supplierAccountPractice = res;
      Loaders.circularHideLoader(context);

      notifyListeners();
    }
  }

  Future<bool> addOrder(BuildContext context) async {
    Loaders.circularShowLoader(context);
    try {
      final cartItem = suppliesCartData?.supplyCarts?.firstWhere(
        (item) => _selectedProducts[item.id] ?? false,
        orElse: () => SupplyCarts(),
      );

      final variablesTwo = {
        "supplier_id": cartItem?.supply?.dentalSuppliersId ?? "",
        "cart_item_ids": _selectedCartIds,
        "address_id": selectedAddressId,
        "shipping_method":
            shippingMethod == "standard" ? "STANDARD" : "EXPRESS",
        "payment_mode": "ACCOUNT_PAY",
        "expected_total_cents": checkoutResponse?.totalCents,
        "billing_type": (billingType == "NEW" && accountPayType == "no")
            ? "NEW"
            : "EXISTING",
        if (billingType == "NEW" && accountPayType == "no")
          "supplier_account_request_id":
              supplierAccountData?.insertSupplierAccountRequestsOne?.id ?? "",
        if (billingType == "EXISTING" || accountPayType == "yes")
          "account_pay_details": {
            "clinic_name": compNameController.text,
            "company_name": compCompanyNameController.text,
            "account_number": accountNumberController.text,
            "email": emailController.text,
          }
      };
      final res = await repo.addOrder(variablesTwo);
      if (res['message'] != null) {
        scaffoldMessenger(res['message']);
        return false;
      } else {
        return true;
      }
    } finally {
      Loaders.circularHideLoader(context);
    }
  }

  List<String?> _selectedCartIds = [];

  void setCartItemIds(List<String?> ids) {
    _selectedCartIds = ids;
    notifyListeners();
  }

  Future<void> checkoutPreview(
      BuildContext context, String supplierId, String method) async {
    Loaders.circularShowLoader(context);

    final cartItems = suppliesCartData?.supplyCarts ?? [];
    final proceedItems = cartItems.where((item) {
      return _selectedProducts[item.id!] ?? false;
    }).toList();

    final cartItemIds = proceedItems.map((item) => item.id).toList();

    setCartItemIds(cartItemIds);
    print("cartItemIds*********$cartItemIds");

    final variables = {
      "supplier_id": supplierId,
      "cart_item_ids": cartItemIds,
      "shipping_method": method
    };

    print("preview variables*********$variables");
    final res = await repo.checkoutPreview(variables);

    checkoutResponse = res;

    Loaders.circularHideLoader(context);

    notifyListeners();
  }

  bool checkFavouriteKey(String id) {
    return favouritesKeysData?.supplyFavorites
            ?.any((item) => item.supplyId?.toString() == id) ??
        false;
  }

  int getUniqueCount(List<SupplyCarts> items) {
    final uniqueIds =
        items.map((i) => i.supply?.id).where((id) => id != null).toSet();

    return uniqueIds.length;
  }

  SupplyBrandsData? supplyBrandsData;

  Future<void> getSupplyBrands(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final variables = {};
    final res = await repo.getSupplyBrands(variables);
    supplyBrandsData = res;

    Loaders.circularHideLoader(context);
  }

  SupplyCategoriesData? supplyCategoriesData;

  Future<void> getSupplyCategories(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final variables = {};
    final res = await repo.getSupplyCategories(variables);
    supplyCategoriesData = res;

    Loaders.circularHideLoader(context);
  }

  DentalSuppliersData? dentalSuppliersData;

  Future<void> getDentalSupplers(BuildContext context) async {
    Loaders.circularShowLoader(context);

    final variables = {};
    final res = await repo.getDentalSuppliers(variables);
    dentalSuppliersData = res;

    Loaders.circularHideLoader(context);
  }

  List<String> promotions = [
    "Percentage Discount",
    "Fixed Amount Discount",
    "Buy X Get Y Free",
    "Volume Discount",
    "Buy X Get Y % Off",
    "Category Discount",
    "Brand Discount",
    "Clearance %"
  ];

  static const Map<String, String> _promotionApiValues = {
    "Percentage Discount": "PERCENTAGE_DISCOUNT",
    "Fixed Amount Discount": "FIXED_AMOUNT_DISCOUNT",
    "Buy X Get Y Free": "BUY_X_GET_Y_FREE",
    "Volume Discount": "VOLUME_DISCOUNT",
    "Buy X Get Y % Off": "BUY_X_GET_Y_PERCENT",
    "Category Discount": "CATEGORY_DISCOUNT",
    "Brand Discount": "BRAND_DISCOUNT",
    "Clearance %": "CLEARANCE_PERCENTAGE",
  };

  final filterSearchController = TextEditingController();

  final Set<String> selectedBrands = {};
  final Set<String> selectedCategoryIds = {};
  final Set<String> selectedSuppliers = {};
  final Set<String> selectedPromotions = {};

  RangeValues priceRange = const RangeValues(0, 10000);
  bool priceSelected = false;

  List<String> get selectedPromotionApiValues => selectedPromotions
      .map((name) => _promotionApiValues[name])
      .whereType<String>()
      .toList();

  void toggleSelection(Set<String> set, String value) {
    if (set.contains(value)) {
      set.remove(value);
    } else {
      set.add(value);
    }
    notifyListeners();
  }

  void setSelectedCategoryIds(Set<String> ids) {
    selectedCategoryIds
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  List<String> get supplyBrandIds =>
      supplyBrandsData?.supplyBrands
          ?.where((b) => selectedBrands.contains(b.name))
          .map((b) => b.id ?? '')
          .where((id) => id.isNotEmpty)
          .toList() ??
      [];

  List<String> get supplyCategoryIds {
    final parentIds = supplyCategoriesData?.supplyCategories
            ?.map((c) => c.id ?? '')
            .toSet() ??
        {};
    return selectedCategoryIds.where((id) => parentIds.contains(id)).toList();
  }

  List<String> get supplySubCategoryIds {
    final subIds = supplyCategoriesData?.supplyCategories
            ?.expand((c) => c.supplySubCategories ?? [])
            .map((s) => s.id ?? '')
            .toSet() ??
        {};
    return selectedCategoryIds.where((id) => subIds.contains(id)).toList();
  }

  List<String> get dentalSuppliersIds =>
      dentalSuppliersData?.dentalSuppliers
          ?.where((s) => selectedSuppliers.contains(s.businessName))
          .map((s) => s.id ?? '')
          .where((id) => id.isNotEmpty)
          .toList() ??
      [];

  Future<void> applyFilters(BuildContext context) async {
    setFilterApplied(true);
    _supplyOffset = 0;
    hasMoreData = true;
    isLoading = true;
    Loaders.circularShowLoader(context);
    notifyListeners();

    final andList = [
      {
        "status": {"_eq": "APPROVED"}
      },
      {
        "product_status": {"_eq": "ACTIVE"}
      },
      {
        "name": {"_ilike": "%${filterSearchController.text.trim()}%"}
      },
      {
        "supply_brand": {
          "status": {"_eq": "ACTIVE"}
        }
      },
      {
        "supply_category": {
          "status": {"_eq": "ACTIVE"}
        }
      },
      {
        "supply_sub_category": {
          "status": {"_eq": "ACTIVE"}
        }
      },
      {
        "supply_variants": {
          "make_default": {"_eq": true}
        }
      },
      if (supplyBrandIds.isNotEmpty)
        {
          "supply_brand_id": {"_in": supplyBrandIds}
        },
      if (supplyCategoryIds.isNotEmpty)
        {
          "supply_category_id": {"_in": supplyCategoryIds}
        },
      if (supplySubCategoryIds.isNotEmpty)
        {
          "supply_sub_category_id": {"_in": supplySubCategoryIds}
        },
      if (dentalSuppliersIds.isNotEmpty)
        {
          "dental_suppliers_id": {"_in": dentalSuppliersIds}
        },
      if (priceSelected) ...[
        {
          "supply_variants": {
            "calculated_price": {"_gte": priceRange.start}
          }
        },
        {
          "supply_variants": {
            "calculated_price": {"_lte": priceRange.end}
          }
        },
      ],
      if (selectedPromotionApiValues.isNotEmpty)
        {
          "supply_promotion_items": {
            "item_role": {"_eq": "APPLIES"},
            "supply_promotion": {
              "type": {"_in": selectedPromotionApiValues},
              "is_active": {"_eq": true},
              "_and": [
                {
                  "_or": [
                    {
                      "start_date": {"_lte": "now()"}
                    },
                    {
                      "start_date": {"_is_null": true}
                    }
                  ]
                },
                {
                  "_or": [
                    {
                      "end_date": {"_gte": "now()"}
                    },
                    {
                      "end_date": {"_is_null": true}
                    }
                  ]
                }
              ]
            }
          }
        },
    ];

    final res = await repo.getSuppliers({
      "andList": andList,
      "limit": _supplyLimit,
      "offset": _supplyOffset,
    });

    supplyData = res;
    final newItems = res.supplies ?? [];
    hasMoreData = newItems.length >= _supplyLimit;
    if (hasMoreData) _supplyOffset += _supplyLimit;
    isLoading = false;
    Loaders.circularHideLoader(context);
    notifyListeners();
    navigationService.goBack();
  }

  Future<void> resetFilters() async {
    filterSearchController.clear();
    selectedBrands.clear();
    selectedCategoryIds.clear();
    selectedSuppliers.clear();
    selectedPromotions.clear();
    priceRange = const RangeValues(0, 10000);
    priceSelected = false;
    clearCartQuantity();
    setFilterApplied(false);
    notifyListeners();
  }

  Future<void> applyPromotion(String supplyId, String promotionId) async {
    final res = await repo
        .applyPromotion({"id": supplyId, "supply_promotion_id": promotionId});
  }

  Future<void> onlinePayment(BuildContext context) async {
    final checkoutData = checkoutResponse;
    Loaders.circularShowLoader(context);
    final variables = {
      "supplier_id": checkoutData?.supplierId,
      "cart_item_ids":
          checkoutData?.lines?.map((line) => line.cartItemId).toList(),
      "address_id": selectedAddressId,
      "shipping_method": shippingMethod == "standard" ? "STANDARD" : "EXPRESS",
      "payment_mode": "ONLINE",
      "expected_total_cents": checkoutData?.totalCents,
    };
    print("onlinePayment variables*********$variables");
    final res = await repo.onlinePayment(variables);
    Loaders.circularHideLoader(context);
    if (res.message != null) {
      scaffoldMessenger(res.message ?? "");
    } else {
      onlinePaymentRes = res;
      notifyListeners();
      navigationService.navigateTo(RouteList.secureOnlinePaymentView);
    }
  }

  Future<void> checkoutPlace(BuildContext context) async {
    final checkoutData = checkoutResponse;
    Loaders.circularShowLoader(context);
    final variables = {
      "supplier_id": checkoutData?.supplierId,
      "cart_item_ids":
          checkoutData?.lines?.map((line) => line.cartItemId).toList(),
      "address_id": selectedAddressId,
      "shipping_method": shippingMethod == "standard" ? "STANDARD" : "EXPRESS",
      "payment_mode": "ONLINE",
      "expected_total_cents": checkoutData?.totalCents,
    };
    print("checkoutPlace variables*********$variables");
    final res = await repo.checkoutPlace(variables);
    Loaders.circularHideLoader(context);
    if (res != null) {
      checkoutPlaceRes = res;
      notifyListeners();
    }
  }

  Future<void> paymentStatus(String id, BuildContext context) async {
    Loaders.circularShowLoader(context);
    final res = await repo.paymentStatus(id);
    paymentStatusRes = res;
    Loaders.circularHideLoader(context);
    notifyListeners();
  }

  Map<String, int> freeItemCounts = {};
  final Set<String> _restoredFreeItemRows = {};
  final Set<String> _unsavedFreeItemCartIds = {};
  final Map<String, int> _freeItemEditVersions = {};

  bool hasUnsavedFreeItemChanges(String cartId) =>
      _unsavedFreeItemCartIds.contains(cartId);

  void _markFreeItemCartChanged(String cartId) {
    _unsavedFreeItemCartIds.add(cartId);
    _freeItemEditVersions[cartId] = (_freeItemEditVersions[cartId] ?? 0) + 1;
  }

  void _restoreFreeItemSelections() {
    for (final cart in suppliesCartData?.supplyCarts ?? <SupplyCarts>[]) {
      final cartId = cart.id;
      if (cartId == null || _unsavedFreeItemCartIds.contains(cartId)) continue;

      _refreshFreeItemSelectionsForCart(cartId);
    }
  }

  void _refreshFreeItemSelectionsForCart(String cartId) {
    final cart = suppliesCartData?.supplyCarts
        ?.where((item) => item.id == cartId)
        .firstOrNull;
    final productId = cart?.supplyId;
    if (cart == null || productId == null) return;

    for (final item in freeVariantsObject
        .where((item) => item['supply_cart_id'] == cartId)
        .toList()) {
      final variantId = item['free_supply_variant_id'];
      final quantity = item['quantity'];
      if (variantId is String && quantity is int) {
        final key = freeItemKey(variantId, productId);
        final remainingCount = (freeItemCounts[key] ?? 0) - quantity;
        if (remainingCount <= 0) {
          freeItemCounts.remove(key);
        } else {
          freeItemCounts[key] = remainingCount;
        }
      }
    }

    freeVariantsObject.removeWhere((item) => item['supply_cart_id'] == cartId);
    _restoredFreeItemRows.removeWhere((key) => key.startsWith('${cartId}_'));

    for (final freeItem
        in cart.supplyCartFreeItems ?? <SupplyCartFreeItems>[]) {
      final supplyId = freeItem.freeSupplyId;
      final variantId = freeItem.freeSupplyVariantId;
      final quantity = freeItem.quantity ?? 0;
      if (supplyId == null || variantId == null || quantity <= 0) continue;

      restoreFreeItemVariantSelection(
        variantId: variantId,
        productId: productId,
        supplyId: supplyId,
        supplyCartId: cartId,
        quantity: quantity,
      );
    }
  }

  void restoreFreeItemVariantSelection({
    required String variantId,
    required String productId,
    required String supplyId,
    required String supplyCartId,
    required int quantity,
  }) {
    if (quantity <= 0 ||
        !_restoredFreeItemRows.add('${supplyCartId}_$variantId')) {
      return;
    }

    final key = freeItemKey(variantId, productId);
    freeItemCounts[key] = (freeItemCounts[key] ?? 0) + quantity;
    _updateFreeVariantsObject(supplyId, variantId, supplyCartId, quantity);
  }

  String freeItemKey(String variantId, String productId) {
    return '${variantId}_$productId';
  }

  void increaseFreeItemCount(
    String variantId,
    String productId, {
    required String supplyId,
    required String supplyVariantId,
    required String supplyCartId,
  }) {
    final key = freeItemKey(variantId, productId);

    freeItemCounts[key] = (freeItemCounts[key] ?? 0) + 1;

    _updateFreeVariantsObject(
      supplyId,
      supplyVariantId,
      supplyCartId,
      1,
    );
    _markFreeItemCartChanged(supplyCartId);

    notifyListeners();
  }

  void decreaseFreeItemCount(
    String variantId,
    String productId, {
    required String supplyId,
    required String supplyVariantId,
    required String supplyCartId,
  }) {
    final key = freeItemKey(variantId, productId);

    final count = freeItemCounts[key] ?? 0;

    if (count > 0) {
      freeItemCounts[key] = count - 1;

      _updateFreeVariantsObject(
        supplyId,
        supplyVariantId,
        supplyCartId,
        -1,
      );
      _markFreeItemCartChanged(supplyCartId);

      notifyListeners();
    }
  }

  void _updateFreeVariantsObject(
    String supplyId,
    String variantId,
    String cartId,
    int quantityChange,
  ) {
    final index = freeVariantsObject.indexWhere(
      (item) =>
          item['free_supply_id'] == supplyId &&
          item['free_supply_variant_id'] == variantId &&
          item['supply_cart_id'] == cartId,
    );

    if (index != -1) {
      final currentQty = freeVariantsObject[index]['quantity'] as int;

      final updatedQty = currentQty + quantityChange;

      if (updatedQty <= 0) {
        freeVariantsObject.removeAt(index);
      } else {
        freeVariantsObject[index]['quantity'] = updatedQty;
      }
    } else if (quantityChange > 0) {
      freeVariantsObject.add({
        "free_supply_id": supplyId,
        "free_supply_variant_id": variantId,
        "quantity": quantityChange,
        "supply_cart_id": cartId,
      });
    }
  }

  int getFreeItemCount(String variantId, String productId) {
    final key = freeItemKey(variantId, productId);
    return freeItemCounts[key] ?? 0;
  }

  int getTotalFreeItemCountByProductId(String productId) {
    return freeItemCounts.entries
        .where((entry) => entry.key.endsWith('_$productId'))
        .fold(0, (total, entry) => total + entry.value);
  }

  int get totalFreeItemCount {
    return freeItemCounts.values.fold(
      0,
      (total, count) => total + count,
    );
  }

  List<Map<String, dynamic>> freeVariantsObject = [];

  Future<void> syncProductFreeItems(
      String cartIds, String promotionId, BuildContext context) async {
    Loaders.circularShowLoader(context);

    final editVersion = _freeItemEditVersions[cartIds] ?? 0;
    final cartObjects = freeVariantsObject
        .where((item) => item['supply_cart_id'] == cartIds)
        .toList();
    final variables = {
      "cartIds": [cartIds],
      "promotionId": promotionId,
      "objects": cartObjects,
    };

    print("sync $variables");

    final res = await repo.syncProductFreeItem(variables);

    syncProductFreeItemsData = res;
    for (final item in cartObjects) {
      final variantId = item['free_supply_variant_id'];
      if (variantId is String) {
        _restoredFreeItemRows.add('${cartIds}_$variantId');
      }
    }
    await getSuppliesCart(context);
    if ((_freeItemEditVersions[cartIds] ?? 0) == editVersion) {
      _refreshFreeItemSelectionsForCart(cartIds);
      _unsavedFreeItemCartIds.remove(cartIds);
    }
    Loaders.circularHideLoader(context);

    scaffoldMessenger("Free Item Updated");
    notifyListeners();
  }

  Future<void> getPromotionsForScoped(BuildContext context) async {
    final variables = {"where": {}};
    final res = await repo.getPromotionsForScopedPromotions(variables);
    getPromotionsForScopedPromotionsData = res;
    print(
        "++++++++++++++++${getPromotionsForScopedPromotionsData?.supplyPromotions?.length}");
    notifyListeners();
  }

  List<CourseBannerImage> selectedGalleryList = [];

  Future<void> validateAttachments() async {
    print("***********attchments $selectedAttachments");

    selectedGalleryList = await uploadFiles(
      selectedAttachments,
      (file, res) => CourseBannerImage(
        name: file.path.split('/').last,
        url: res['url'],
        type: res['type'] ?? "image/jpeg",
        size: res['size'] ?? file.lengthSync(),
      ),
    );
    notifyListeners();
  }

  Future<List<T>> uploadFiles<T>(
    List<File>? files,
    T Function(File, Map<String, dynamic>) builder,
  ) async {
    if (files == null || files.isEmpty) return [];

    final List<T> uploaded = [];

    for (var file in files) {
      final response = await _http.uploadImage(file.path);

      uploaded.add(builder(file, response));
    }
    return uploaded;
  }

  Future<bool> sendEnquiry(
      BuildContext context, String supplyId, String supplyVariantId) async {
    Loaders.circularShowLoader(context);

    try {
      final type = await LocalStorage.getStringVal(LocalStorageConst.type);
      final id = await LocalStorage.getStringVal(LocalStorageConst.userId);
      await validateAttachments();

      final attachments = selectedGalleryList;

      final variables = {
        "supply_enquiries": {
          "supply_id": supplyId,
          "supply_variant_id": supplyVariantId,
          "message": messageController.text,
          "attachments": attachments,
          "status": "REQUESTED",
          "type": type,
          if (type == UserRole.professional.value) "dental_professional_id": id,
          if (type == UserRole.practice.value) "dental_practice_id": id,
        }
      };
      print("***********Enquiry$variables");
      final res = await repo.sendEnquiry(variables);
      if (res['insert_supply_enquiries_one'] == null) {
        final error = res['_error'];
        scaffoldMessenger(
          error is String ? error : 'Unable to send enquiry',
        );
        return false;
      }
    } finally {
      Loaders.circularHideLoader(context);
    }
    navigationService.goBack();

    scaffoldMessenger('Enquiry sent successfully');
    return true;
  }

  void clearEnquiry() {
    messageController.text = "";
    selectedAttachments = null;
  }

  Future<void> getPlaceDetails(String placeId) async {
    if (placeId.isEmpty) return;

    final response = await Dio().get(
      'https://places.googleapis.com/v1/places/${Uri.encodeComponent(placeId)}',
      options: Options(
        headers: await GooglePlacesHeaders.create(
          fieldMask: 'addressComponents',
        ),
      ),
    );
    final data = response.data as Map<String, dynamic>;
    final components = data['addressComponents'] as List<dynamic>? ?? [];

    String? city;
    String? state;
    String? country;
    String? postalCode;
    String? landmark;

    for (final value in components) {
      final component = value as Map<String, dynamic>;
      final types = component['types'] as List<dynamic>? ?? [];
      final name = component['longText'] as String?;

      if (types.contains('administrative_area_level_2')) {
        city = name;
      } else if (types.contains('administrative_area_level_1')) {
        state = name;
      } else if (types.contains('country')) {
        country = name;
      } else if (types.contains('postal_code')) {
        postalCode = name;
      } else if (types.contains('locality')) {
        landmark = name;
      }
    }

    cityController.text = city ?? '';
    stateController.text = state ?? '';
    countryController.text = country ?? '';
    postcodeController.text = postalCode ?? '';
    landmarkController.text = landmark ?? '';
  }
}
