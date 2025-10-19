import 'package:billingapp/data/models/customer_model.dart';


abstract class CustomerState {}

class CustomerInitial extends CustomerState {}

class CustomerLoading extends CustomerState {}

class CustomerLoaded extends CustomerState {
  final List<CustomerModel> customers;
  CustomerLoaded(this.customers);
}

class CustomerSuccess extends CustomerState {
  final String message;
  CustomerSuccess(this.message);
}

class CustomerError extends CustomerState {
  final String message;
  CustomerError(this.message);
}