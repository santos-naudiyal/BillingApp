import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../local/hive_service.dart';
import '../models/invoice_model.dart';

abstract class InvoiceRepository {
  Future<void> addInvoice(InvoiceModel invoice);
  Stream<List<InvoiceModel>> getInvoices();
  Future<void> updateInvoice(InvoiceModel invoice);
  Future<void> deleteInvoice(String id);
}

class InvoiceRepositoryImpl implements InvoiceRepository {
  final HiveService _hiveService;
  final FirebaseFirestore _firestore;

  InvoiceRepositoryImpl(this._hiveService, this._firestore);

  @override
  Future<void> addInvoice(InvoiceModel invoice) async {
    try {
      // Save to Hive (Offline)
      await _hiveService.addInvoice(invoice);
      
      // Save to Firestore (Online)
      await _firestore.collection('invoices').doc(invoice.id).set(
        invoice.toJson(),
        SetOptions(merge: true), // Merge if exists
      );
    } catch (e) {
      // If Firestore fails, keep Hive data
      print('Firestore sync failed, using offline: $e');
    }
  }

  @override
  Stream<List<InvoiceModel>> getInvoices() {
    // Primary: Firestore (Online)
    final onlineStream = _firestore.collection('invoices').orderBy('date', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => InvoiceModel.fromJson(doc.data())).toList(),
    );

    // Fallback: Hive (Offline)
    return onlineStream.handleError((error) {
      print('Firestore unavailable, using offline data');
      final offlineInvoices = _hiveService.getInvoices();
      return Stream.value(offlineInvoices);
    });
  }

  @override
  Future<void> updateInvoice(InvoiceModel invoice) async {
    try {
      // Update Hive
      await _hiveService.updateInvoice(invoice);
      
      // Update Firestore
      await _firestore.collection('invoices').doc(invoice.id).update(invoice.toJson());
    } catch (e) {
      print('Update failed: $e');
    }
  }

  @override
  Future<void> deleteInvoice(String id) async {
    try {
      // Delete from Hive
      await _hiveService.deleteInvoice(id);
      
      // Delete from Firestore
      await _firestore.collection('invoices').doc(id).delete();
    } catch (e) {
      print('Delete failed: $e');
    }
  }
}