import 'package:cloud_firestore/cloud_firestore.dart';
import '../local/hive_service.dart';
import '../models/product_model.dart';

abstract class ProductRepository {
  Future<void> addProduct(ProductModel product);
  Future<void> updateProduct(ProductModel product);
  Future<void> deleteProduct(String id);
  Stream<List<ProductModel>> getProducts();
}

class ProductRepositoryImpl implements ProductRepository {
  final HiveService _hiveService;
  final FirebaseFirestore _firestore;

  ProductRepositoryImpl(this._hiveService, this._firestore);

  @override
  Future<void> addProduct(ProductModel product) async {
    try {
      await _hiveService.addProduct(product);
      await _firestore.collection('products').doc(product.id).set(product.toJson());
      if (product.stock < 10) {
        // Optional: Send low stock notification
        print('Low stock alert for ${product.name}: ${product.stock} units');
      }
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  @override
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _hiveService.addProduct(product); // Hive uses put for both add and update
      await _firestore.collection('products').doc(product.id).update(product.toJson());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      await _hiveService.deleteProduct(id);
      await _firestore.collection('products').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  @override
  Stream<List<ProductModel>> getProducts() {
    return _firestore.collection('products').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => ProductModel.fromJson(doc.data()..['id'] = doc.id)).toList(),
        );
  }
}