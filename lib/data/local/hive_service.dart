import 'package:billingapp/data/models/customer_model.dart';
import 'package:billingapp/data/models/invoice_model.dart';
import 'package:billingapp/data/models/product_model.dart';
import 'package:hive/hive.dart';

class HiveService {
  late Box _customerBox;
  late Box _productBox;
  late Box _invoiceBox;

  /// Initialize all Hive boxes once during app startup
  Future<void> init() async {
    _customerBox = await Hive.openBox('customers');
    _productBox = await Hive.openBox('products');
    _invoiceBox = await Hive.openBox('invoices');
  }

  // ------------------ CUSTOMERS ------------------
  Future<void> addCustomer(CustomerModel customer) async {
    await _customerBox.put(customer.id, customer.toJson());
  }

  Future<void> deleteCustomer(String id) async {
    await _customerBox.delete(id);
  }

  List<CustomerModel> getCustomers() {
    return _customerBox.values
        .map((json) => CustomerModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // ------------------ PRODUCTS ------------------
  Future<void> addProduct(ProductModel product) async {
    await _productBox.put(product.id, product.toJson());
  }

  Future<void> deleteProduct(String id) async {
    await _productBox.delete(id);
  }

  List<ProductModel> getProducts() {
    return _productBox.values
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // ------------------ INVOICES ------------------
  Future<void> addInvoice(InvoiceModel invoice) async {
    await _invoiceBox.put(invoice.id, invoice.toJson());
  }

  Future<void> deleteInvoice(String id) async {
    await _invoiceBox.delete(id);
  }

  Future<void> updateInvoice(InvoiceModel invoice) async {
    await _invoiceBox.put(invoice.id, invoice.toJson());
  }

  List<InvoiceModel> getInvoices() {
    return _invoiceBox.values
        .map((json) => InvoiceModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
