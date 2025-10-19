import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/hive_service.dart';
import '../models/customer_model.dart';

abstract class CustomerRepository {
  Future<void> addCustomer(CustomerModel customer);
  Future<void> updateCustomer(CustomerModel customer);
  Future<void> deleteCustomer(String id);
  Stream<List<CustomerModel>> getCustomers();
  Stream<List<CustomerModel>> searchCustomers(String query);
}

class CustomerRepositoryImpl implements CustomerRepository {
  final HiveService _hiveService;
  final FirebaseFirestore _firestore;

  CustomerRepositoryImpl(this._hiveService, this._firestore);

  @override
  Future<void> addCustomer(CustomerModel customer) async {
    try {
      await _hiveService.addCustomer(customer);
      await _firestore.collection('customers').doc(customer.id).set(customer.toJson());
    } catch (e) {
      throw Exception('Failed to add customer: $e');
    }
  }

  @override
  Future<void> updateCustomer(CustomerModel customer) async {
    try {
      await _hiveService.addCustomer(customer); // Hive uses put for both add and update
      await _firestore.collection('customers').doc(customer.id).update(customer.toJson());
    } catch (e) {
      throw Exception('Failed to update customer: $e');
    }
  }

  @override
  Future<void> deleteCustomer(String id) async {
    try {
      await _hiveService.deleteCustomer(id);
      await _firestore.collection('customers').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete customer: $e');
    }
  }

  @override
  Stream<List<CustomerModel>> getCustomers() {
    return _firestore.collection('customers').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => CustomerModel.fromJson(doc.data()..['id'] = doc.id)).toList(),
        );
  }

  @override
  Stream<List<CustomerModel>> searchCustomers(String query) {
    return _firestore.collection('customers').snapshots().map(
          (snapshot) {
            final customers = snapshot.docs.map((doc) => CustomerModel.fromJson(doc.data()..['id'] = doc.id)).toList();
            if (query.isEmpty) return customers;
            return customers
                .where((customer) => customer.name.toLowerCase().contains(query.toLowerCase()))
                .toList();
          },
        );
  }
}