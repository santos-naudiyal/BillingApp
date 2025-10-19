import 'package:billingapp/data/models/invoice_model.dart';


abstract class InvoiceState {}

class InvoiceInitial extends InvoiceState {}

class InvoiceLoading extends InvoiceState {}

class InvoiceLoaded extends InvoiceState {
  final List<InvoiceModel> invoices;
  InvoiceLoaded(this.invoices);
}

class InvoiceSuccess extends InvoiceState {
  final String message;
  InvoiceSuccess(this.message);
}

class InvoiceError extends InvoiceState {
  final String message;
  InvoiceError(this.message);
}