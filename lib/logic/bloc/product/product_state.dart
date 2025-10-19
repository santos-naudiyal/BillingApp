import 'package:billingapp/data/models/product_model.dart';


abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  ProductLoaded(this.products);
}

class ProductSuccess extends ProductState {
  final String message;
  ProductSuccess(this.message);
}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}