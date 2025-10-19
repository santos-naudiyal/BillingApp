import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../local/hive_service.dart';
import '../models/invoice_model.dart';

abstract class ReportRepository {
  Stream<List<InvoiceModel>> getInvoices();
  Future<String> exportToCsv(List<InvoiceModel> invoices);
}

class ReportRepositoryImpl implements ReportRepository {
  final HiveService _hiveService;
  final FirebaseFirestore _firestore;

  ReportRepositoryImpl(this._hiveService, this._firestore);

  @override
  Stream<List<InvoiceModel>> getInvoices() {
    return _firestore.collection('invoices').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => InvoiceModel.fromJson(doc.data()..['id'] = doc.id)).toList(),
        );
  }

  @override
  Future<String> exportToCsv(List<InvoiceModel> invoices) async {
    try {
      final List<List<dynamic>> rows = [
        ['ID', 'Customer', 'Total', 'Date', 'Payment Method'],
        ...invoices.map((invoice) => [
              invoice.id,
              invoice.customerId,
              invoice.total,
              invoice.date.toIso8601String(),
              invoice.paymentMethod ?? 'Cash',
            ]),
      ];
      String csv = const ListToCsvConverter().convert(rows);
      final path = (await getTemporaryDirectory()).path;
      final file = File('$path/sales_report_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);
      return file.path;
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }
}