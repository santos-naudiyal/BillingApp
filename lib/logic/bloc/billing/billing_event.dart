import 'package:billingapp/data/models/product_model.dart';
import 'package:billingapp/data/models/customer_model.dart';
import 'package:billingapp/data/models/invoice_model.dart';

abstract class BillingEvent {}

class SelectCustomer extends BillingEvent {
  final String customerId;
  SelectCustomer(this.customerId);
}

class AddProduct extends BillingEvent {
  final ProductModel product;
  final int quantity;
  AddProduct(this.product, {this.quantity = 1});
}

class UpdateQuantity extends BillingEvent {
  final int index;
  final int quantity;
  UpdateQuantity(this.index, this.quantity);
}

class RemoveProduct extends BillingEvent {
  final int index;
  RemoveProduct(this.index);
}

class CompleteInvoice extends BillingEvent {}