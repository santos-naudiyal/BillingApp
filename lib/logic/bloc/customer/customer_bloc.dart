import 'package:billingapp/data/models/customer_model.dart';
import 'package:billingapp/data/repositries/customer_repository.dart';
import 'package:billingapp/logic/bloc/customer/customer_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerRepository _customerRepository;

  CustomerBloc(this._customerRepository) : super(CustomerInitial()) {
    on<LoadCustomers>(_onLoadCustomers);
    on<AddCustomer>(_onAddCustomer);
    on<UpdateCustomer>(_onUpdateCustomer);
    on<DeleteCustomer>(_onDeleteCustomer);
    on<SearchCustomers>(_onSearchCustomers);
  }

  Future<void> _onLoadCustomers(LoadCustomers event, Emitter<CustomerState> emit) async {
    emit(CustomerLoading());
    try {
      final stream = _customerRepository.getCustomers();
      await for (final customers in stream) {
        emit(CustomerLoaded(customers));
      }
    } catch (e) {
      emit(CustomerError('Failed to load customers: $e'));
    }
  }

  Future<void> _onAddCustomer(AddCustomer event, Emitter<CustomerState> emit) async {
    emit(CustomerLoading());
    try {
      await _customerRepository.addCustomer(event.customer);
      emit(CustomerSuccess('Customer added successfully'));
    } catch (e) {
      emit(CustomerError('Failed to add customer: $e'));
    }
  }

  Future<void> _onUpdateCustomer(UpdateCustomer event, Emitter<CustomerState> emit) async {
    emit(CustomerLoading());
    try {
      await _customerRepository.updateCustomer(event.customer);
      emit(CustomerSuccess('Customer updated successfully'));
    } catch (e) {
      emit(CustomerError('Failed to update customer: $e'));
    }
  }

  Future<void> _onDeleteCustomer(DeleteCustomer event, Emitter<CustomerState> emit) async {
    emit(CustomerLoading());
    try {
      await _customerRepository.deleteCustomer(event.id);
      emit(CustomerSuccess('Customer deleted successfully'));
    } catch (e) {
      emit(CustomerError('Failed to delete customer: $e'));
    }
  }

  Future<void> _onSearchCustomers(SearchCustomers event, Emitter<CustomerState> emit) async {
    emit(CustomerLoading());
    try {
      final stream = _customerRepository.searchCustomers(event.query);
      await for (final customers in stream) {
        emit(CustomerLoaded(customers));
      }
    } catch (e) {
      emit(CustomerError('Failed to search customers: $e'));
    }
  }
}

class CustomerEvent {}

class LoadCustomers extends CustomerEvent {}

class AddCustomer extends CustomerEvent {
  final CustomerModel customer;
  AddCustomer(this.customer);
}

class UpdateCustomer extends CustomerEvent {
  final CustomerModel customer;
  UpdateCustomer(this.customer);
}

class DeleteCustomer extends CustomerEvent {
  final String id;
  DeleteCustomer(this.id);
}

class SearchCustomers extends CustomerEvent {
  final String query;
  SearchCustomers(this.query);
}