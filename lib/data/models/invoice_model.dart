import 'package:hive/hive.dart';
import 'product_model.dart';
part 'invoice_model.g.dart';

@HiveType(typeId: 2)
class InvoiceModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String customerId;
  @HiveField(2)
  final List<Map<String, dynamic>> items; // ← FIXED: Map for Firestore
  @HiveField(3)
  final double total;
  @HiveField(4)
  final DateTime date;
  @HiveField(5)
  final String paymentMethod;

  InvoiceModel({
    required this.id,
    required this.customerId,
    required this.items,
    required this.total,
    required this.date,
    required this.paymentMethod,
  });

  // Hive: Convert to ProductModel list
  List<ProductModel> get productItems => 
      items.map((item) => ProductModel.fromJson(item)).toList();

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'items': items, // Already JSON-ready!
        'total': total,
        'date': date.millisecondsSinceEpoch, // ← FIXED: milliseconds
        'paymentMethod': paymentMethod,
      };

  static InvoiceModel fromJson(Map<String, dynamic> json) => InvoiceModel(
        id: json['id'],
        customerId: json['customerId'],
        items: List<Map<String, dynamic>>.from(json['items']),
        total: json['total'].toDouble(),
        date: DateTime.fromMillisecondsSinceEpoch(json['date']),
        paymentMethod: json['paymentMethod'],
      );
}