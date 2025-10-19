import 'package:hive/hive.dart';
part 'customer_model.g.dart';

@HiveType(typeId: 1)
class CustomerModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String phone;
  @HiveField(3)
  final double credit;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.credit = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'credit': credit,
      };

  static CustomerModel fromJson(Map<String, dynamic> json) => CustomerModel(
        id: json['id'],
        name: json['name'],
        phone: json['phone'],
        credit: json['credit']?.toDouble() ?? 0.0,
      );
}