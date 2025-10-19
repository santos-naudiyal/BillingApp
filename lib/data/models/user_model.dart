import 'package:hive/hive.dart';
part 'user_model.g.dart';

@HiveType(typeId: 3)
class UserModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String? businessName;
  @HiveField(3)
  final String? logoUrl;

  UserModel({
    required this.id,
    required this.email,
    this.businessName,
    this.logoUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'businessName': businessName,
        'logoUrl': logoUrl,
      };

  static UserModel fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        email: json['email'],
        businessName: json['businessName'],
        logoUrl: json['logoUrl'],
      );
}