import 'package:hive/hive.dart';
part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final double price;
  @HiveField(3)
  final int stock;
  @HiveField(4)
  final String? barcode;
  @HiveField(5)
  final String? category;
  @HiveField(6)
  final double? discount;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.barcode,
    this.category,
    this.discount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'stock': stock,
        'barcode': barcode,
        'category': category,
        'discount': discount,
      };

  static ProductModel fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'],
        name: json['name'],
        price: json['price'].toDouble(),
        stock: json['stock'],
        barcode: json['barcode'],
        category: json['category'],
        discount: json['discount']?.toDouble(),
      );
}