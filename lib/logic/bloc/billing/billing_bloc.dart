import 'package:billingapp/data/models/product_model.dart';
import 'package:billingapp/data/repositries/invoice_repository.dart';
import 'package:billingapp/data/models/invoice_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'billing_event.dart';
import 'billing_state.dart';

class BillingBloc extends Bloc<BillingEvent, BillingState> {
  final InvoiceRepository _invoiceRepository;

  BillingBloc(this._invoiceRepository) : super(BillingState()) {
    on<SelectCustomer>(_onSelectCustomer);
    on<AddProduct>(_onAddProduct);
    on<UpdateQuantity>(_onUpdateQuantity);
    on<RemoveProduct>(_onRemoveProduct);
    on<CompleteInvoice>(_onCompleteInvoice);
  }

  void _onSelectCustomer(SelectCustomer event, Emitter<BillingState> emit) {
    // Get customer from repo or pass CustomerModel directly
    emit(state.copyWith(selectedCustomer: null)); // TODO: Fetch customer
  }

  void _onAddProduct(AddProduct event, Emitter<BillingState> emit) {
    final newItems = List<BillingItem>.from(state.items);
    final existingIndex = newItems.indexWhere((item) => item.product.id == event.product.id);
    
    final subtotal = event.product.price * event.quantity;
    
    if (existingIndex >= 0) {
      // Update quantity
      final updatedItem = newItems[existingIndex].copyWith(
        quantity: newItems[existingIndex].quantity + event.quantity,
        subtotal: newItems[existingIndex].subtotal + subtotal,
      );
      newItems[existingIndex] = updatedItem;
    } else {
      // Add new item
      newItems.add(BillingItem(
        product: event.product,
        quantity: event.quantity,
        subtotal: subtotal,
      ));
    }
    
    final total = newItems.fold<double>(0, (sum, item) => sum + item.subtotal);
    emit(state.copyWith(items: newItems, total: total));
  }

  void _onUpdateQuantity(UpdateQuantity event, Emitter<BillingState> emit) {
    if (event.index >= state.items.length) return;
    
    final newItems = List<BillingItem>.from(state.items);
    final item = newItems[event.index];
    final subtotal = item.unitPrice * event.quantity;
    
    newItems[event.index] = BillingItem(
      product: item.product,
      quantity: event.quantity,
      subtotal: subtotal,
    );
    
    final total = newItems.fold<double>(0, (sum, item) => sum + item.subtotal);
    emit(state.copyWith(items: newItems, total: total));
  }

  void _onRemoveProduct(RemoveProduct event, Emitter<BillingState> emit) {
    if (event.index >= state.items.length) return;
    
    final newItems = List<BillingItem>.from(state.items)..removeAt(event.index);
    final total = newItems.fold<double>(0, (sum, item) => sum + item.subtotal);
    emit(state.copyWith(items: newItems, total: total));
  }

 Future<void> _onCompleteInvoice(CompleteInvoice event, Emitter<BillingState> emit) async {
  if (state.items.isEmpty) return;
  
  emit(state.copyWith(isLoading: true));
  try {
    final invoice = InvoiceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      customerId: 'walkin_${DateTime.now().millisecondsSinceEpoch}',
      items: state.items.map((item) => {  // ← FIXED: Direct Map!
        'productId': item.product.id,
        'productName': item.product.name,
        'quantity': item.quantity,
        'price': item.product.price,
        'subtotal': item.subtotal,
      }).toList(),
      total: state.total,
      date: DateTime.now(),
      paymentMethod: 'Cash', // ← Added!
    );
    
    await _invoiceRepository.addInvoice(invoice);
    emit(BillingState());
    // Add context for SnackBar (pass context to bloc or use navigator key)
  } catch (e) {
    emit(state.copyWith(isLoading: false));
  }
 }}

// Extension for BillingItem copyWith
extension BillingItemExtension on BillingItem {
  BillingItem copyWith({
    ProductModel? product,
    int? quantity,
    double? subtotal,
  }) {
    return BillingItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      subtotal: subtotal ?? this.subtotal,
    );
  }
}