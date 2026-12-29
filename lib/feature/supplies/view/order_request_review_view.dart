import 'package:di360_flutter/common/constants/app_colors.dart';
import 'package:di360_flutter/common/constants/txt_styles.dart';
import 'package:di360_flutter/common/routes/route_list.dart';
import 'package:di360_flutter/feature/supplies/model/get_promotions_for_scoped_promotions.dart';
import 'package:di360_flutter/feature/supplies/view_model/supplies_view_model.dart';
import 'package:di360_flutter/feature/supplies/widgets/app_button.dart';
import 'package:di360_flutter/feature/supplies/widgets/delivery_and_notes_card.dart';
import 'package:di360_flutter/feature/supplies/widgets/free_items_card.dart';
import 'package:di360_flutter/feature/supplies/widgets/order_summary_card.dart';
import 'package:di360_flutter/feature/supplies/widgets/payment_mode_card.dart';
import 'package:di360_flutter/feature/supplies/widgets/selected_item_card.dart';
import 'package:di360_flutter/services/navigation_services.dart';
import 'package:di360_flutter/utils/alert_diaglog.dart';
import 'package:di360_flutter/utils/promotion_type_enum.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrderRequestReviewView extends StatefulWidget {
  final Map<String, bool> selectedProducts;
  const OrderRequestReviewView({super.key, required this.selectedProducts});

  @override
  State<OrderRequestReviewView> createState() => _OrderRequestReviewViewState();
}

class _OrderRequestReviewViewState extends State<OrderRequestReviewView> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuppliesViewModel>();
    final cartItems = vm.suppliesCartData?.supplyCarts ?? [];
    final scopedPromotions = vm.suppliesCartData?.scopedPromotions
        ?.where((promotion) => promotion.isActive == true)
        .firstOrNull;

    final proceedItems = cartItems.where((item) {
      return widget.selectedProducts[item.id!] ?? false;
    }).toList();

    final lines = vm.checkoutResponse?.lines;
    final promotions =
        vm.getPromotionsForScopedPromotionsData?.supplyPromotions ?? [];

    final hasFreePromotion = proceedItems.any((product) {
      final appliedPromotionId = product.supplyPromotionId ??
          promotions
              .firstWhere(
                (promotion) =>
                    promotion.suppliersId ==
                        product.supply?.dentalSuppliersId &&
                    promotion.isActive == true,
                orElse: () => SupplyPromotions(),
              )
              .id;

      if (appliedPromotionId == null || appliedPromotionId.isEmpty) {
        return false;
      }

      final promotionItem = product.supply?.supplyPromotionItems?.where((item) {
        final promotion = item.supplyPromotion;
        return (item.promotionId == appliedPromotionId ||
                promotion?.id == appliedPromotionId) &&
            promotion?.isActive == true &&
            promotion?.type == PromotionType.buyXGetYFree.value;
      }).firstOrNull;
      final quantity = product.quantity ?? 0;

      return promotionItem?.supplyPromotion?.config?.tiers?.any((tier) {
            final buyQty = (tier.buyQty as num?)?.toInt() ?? 0;
            final freeQty = (tier.freeQty as num?)?.toInt() ?? 0;
            return buyQty > 0 && quantity >= buyQty && freeQty > 0;
          }) ??
          false;
    });
    final supplier = proceedItems.isNotEmpty
        ? proceedItems.first.supply?.dentalSupplier?.businessName ?? ""
        : "";
    final itemsCount = proceedItems.length ?? 0;
    final uniqueProductItemCount = vm.getUniqueCount(proceedItems);
    final minProducts = vm.shippingChargesData?.freightRanges?.isEmpty == false
        ? vm.shippingChargesData?.freightRanges?.first.minNoProducts ?? 3
        : 3;
    final subTotal = proceedItems.fold<double>(
      0,
      (sum, item) =>
          sum +
          ((item.supply?.priceType == "inclusive"
                  ? item.supplyVariant?.sellingPrice ?? 0
                  : item.supplyVariant?.calaculatedPrice ?? 0) *
              (item.quantity ?? 0)),
    );

    final total = convertAmount(vm.checkoutResponse?.subTotalCents ?? 0);

    return Scaffold(
        backgroundColor: AppColors.whiteColor,
        appBar: AppBar(
            backgroundColor: AppColors.whiteColor,
            leading: IconButton(
                onPressed: () {
                  navigationService.goBack();
                },
                icon: Icon(Icons.arrow_back_ios)),
            title: Text(
              "Order Request Review",
              style: TextStyles.bold3(),
            )),
        body: proceedItems.length != 0
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ListView(children: [
                  Container(
                    decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderColor),
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Selected Items :", style: TextStyles.bold3()),
                          Card(
                            elevation: 2,
                            color: AppColors.whiteColor,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                for (var index = 0;
                                    index < proceedItems.length;
                                    index++) ...[
                                  if (index > 0)
                                    const Divider(
                                        height: 1, indent: 12, endIndent: 12),
                                  Builder(
                                    builder: (context) {
                                      final item = proceedItems[index];
                                      final line = lines!.firstWhere(
                                        (a) => a.name == item.supply?.name,
                                      );
                                      return SelectedItemCard(
                                        scopedPromotions: scopedPromotions,
                                        line: line,
                                        checkbox: false,
                                        embedded: true,
                                        item: item,
                                        isSelected:
                                            vm.isProductSelected(item.id!),
                                        imageUrl: item.supply?.image
                                                    ?.isNotEmpty ==
                                                true
                                            ? item.supply!.image!.first.url ??
                                                ""
                                            : "",
                                        productId:
                                            item.supplyVariant?.skuCode ?? "",
                                        productName: item.supply?.name ?? "",
                                        onChecked: (value) {
                                          vm.toggleProduct(
                                              item, value ?? false);
                                        },
                                        menuOptions: true,
                                        onMenuSelected: (value) {
                                          switch (value) {
                                            case 'delete':
                                              showAlertMessage(context,
                                                  "Are you really want to delete this cart item ?",
                                                  no: "No",
                                                  yes: "Yes", onBack: () async {
                                                await vm.deleteCartItem(
                                                    context, item.id ?? "");
                                              });

                                              break;
                                          }
                                        },
                                        onDecrease: () async {
                                          await vm.decreaseQuantityById(
                                              context, item.id ?? "");
                                          await vm.checkoutPreview(
                                            context,
                                            item.supply?.dentalSuppliersId ??
                                                "",
                                            "STANDARD",
                                          );
                                        },
                                        onIncrease: () async {
                                          await vm.getSuppliesCart(context);

                                          final cartItem =
                                              vm.getCartItemBySupplyId(
                                                  item.id ?? "");
                                          final itemCount =
                                              cartItem?.quantity ?? 0;
                                          final stock = item.supplyVariant
                                                  ?.availableStock ??
                                              0;
                                          final addQty = item.quantity ?? 0;
                                          if (itemCount + addQty < stock) {
                                            await vm.increaseQuantityById(
                                              context,
                                              item.id ?? "",
                                              1,
                                              showLoader: false,
                                            );
                                            await vm.checkoutPreview(
                                              context,
                                              item.supply?.dentalSuppliersId ??
                                                  "",
                                              "STANDARD",
                                            );
                                          } else {
                                            scaffoldMessenger(
                                                "No stock available");
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text("Selected Total : \$ $total",
                                  style: TextStyles.bold2()),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  if (hasFreePromotion)
                    FreeItemsCard(supplyCarts: proceedItems),
                  DeliveryAndNotesCard(),
                  PaymentModeCard(),
                  OrderSummaryCard(
                    supplyCarts: proceedItems,
                    supplier: supplier,
                    subTotal: (subTotal).toStringAsFixed(2),
                    gst: (subTotal * 10 / 110).toStringAsFixed(2),
                    itemsCount: itemsCount,
                    uniqueCount: uniqueProductItemCount,
                    estimatedTotal: subTotal.toString(),
                    total: subTotal.toString(),
                    minProducts: minProducts,
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  AppButton(
                      height: 50,
                      title: vm.paymentMode == "online"
                          ? "Pay Securely Online"
                          : "Submit Order Request",
                      onPressed: () async {
                        if (vm.checkoutResponse?.totalCents != null) {
                          if (!vm.checkAddressDetails()) return;

                          if (vm.paymentMode == "online") {
                            if (vm.selectedAddressId != "") {
                              await vm.onlinePayment(context);
                            } else {
                              scaffoldMessenger(
                                  "Please select delivery address");
                            }
                          } else {
                            if (!vm.checkPaymentDetails()) return;

                            if (vm.accountPayType == "yes") {
                              await vm.addSupplierAccount(context);
                            } else if (vm.accountPayType == "no") {
                              await vm.addSupplierAccountRequest(context);
                            }

                            final orderCreated = await vm.addOrder(context);

                            if (orderCreated && context.mounted) {
                              showOrderSuccessPopup(context, vm);
                            }
                          }
                        }
                      }),
                  SizedBox(
                    height: 10,
                  ),
                ]))
            : Center(child: Text("No Products")));
  }
}

String convertAmount(num value) {
  return (value / 100).toStringAsFixed(2);
}

void showOrderSuccessPopup(BuildContext context, SuppliesViewModel vm) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.35),
    builder: (context) {
      return PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 40),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 35, 24, 40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Success Icon
                    Container(
                      height: 95,
                      width: 95,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFCE2D5),
                          width: 6,
                        ),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 58,
                        color: Color(0xFFED6A2C),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Title
                    const Text(
                      "Order placed successfully !",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF222222),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Subtitle
                    const Text(
                      "You can Track Order on My Orders",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFFB5B5BE),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Continue Shopping Button
                    SizedBox(
                      height: 50,
                      width: 240,
                      child: ElevatedButton(
                        onPressed: () async {
                          navigationService.pushNamedAndRemoveUntil(
                            RouteList.suppliesMarketPlace,
                          );
                          await vm.getSuppliesCart(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFED6A00),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "Continue Shopping",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Close Button
                /*Positioned(
                right: -5,
                top: -12,
                child: IconButton(
                  onPressed: () {
                    navigationService.goBack();
                    navigationService.replaceWith(
                          RouteList.suppliesMarketPlace,
                        );
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFFE91E63),
                    size: 22,
                  ),
                ),
              ),*/
              ],
            ),
          ),
        ),
      );
    },
  );
}
