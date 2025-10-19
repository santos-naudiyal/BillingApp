import 'package:billingapp/data/models/customer_model.dart';
import 'package:billingapp/data/models/product_model.dart';

class BillingState {
  final CustomerModel? selectedCustomer;
  final List<BillingItem> items;
  final double total;
  final bool isLoading;

  BillingState({
    this.selectedCustomer,
    this.items = const [],
    this.total = 0.0,
    this.isLoading = false,
  });

  BillingState copyWith({
    CustomerModel? selectedCustomer,
    List<BillingItem>? items,
    double? total,
    bool? isLoading,
  }) {
    return BillingState(
      selectedCustomer: selectedCustomer ?? this.selectedCustomer,
      items: items ?? this.items,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class BillingItem {
  final ProductModel product;
  final int quantity;
  final double subtotal;

  BillingItem({
    required this.product,
    required this.quantity,
    required this.subtotal,
  });

  double get unitPrice => product.price;
}