import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/utils/helpers.dart';
import 'package:billingapp/core/utils/validators.dart';
import 'package:billingapp/core/widgets/custom_button.dart';
import 'package:billingapp/core/widgets/custom_textfield.dart';
import 'package:billingapp/core/widgets/loading_indicator.dart';
import 'package:billingapp/data/models/product_model.dart';
import 'package:billingapp/logic/bloc/product/product_bloc.dart';
import 'package:billingapp/logic/bloc/product/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProductDetailScreen extends StatefulWidget {
  final String id;
  const ProductDetailScreen({super.key, required this.id});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _barcodeController;
  late TextEditingController _categoryController;
  late TextEditingController _discountController;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _barcodeController.dispose();
    _categoryController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _initControllers(ProductModel product) {
    _nameController = TextEditingController(text: product.name);
    _priceController = TextEditingController(text: product.price.toString());
    _stockController = TextEditingController(text: product.stock.toString());
    _barcodeController = TextEditingController(text: product.barcode ?? '');
    _categoryController = TextEditingController(text: product.category ?? '');
    _discountController =
        TextEditingController(text: product.discount?.toString() ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state is ProductLoaded) {
            final product = state.products.firstWhere(
              (p) => p.id == widget.id,
              orElse: () => ProductModel(id: '', name: '', price: 0, stock: 0),
            );
            _initControllers(product);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      label: 'Product Name',
                      controller: _nameController,
                      validator: Validators.validateName,
                      filledColor: Colors.grey[100],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Price',
                      controller: _priceController,
                      validator: (value) => Validators.validateNumber(value, 'Price'),
                      keyboardType: TextInputType.number,
                      filledColor: Colors.grey[100],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Stock',
                      controller: _stockController,
                      validator: (value) => Validators.validateNumber(value, 'Stock'),
                      keyboardType: TextInputType.number,
                      filledColor: Colors.grey[100],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Barcode',
                      controller: _barcodeController,
                      filledColor: Colors.grey[100],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Category',
                      controller: _categoryController,
                      filledColor: Colors.grey[100],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Discount (%)',
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      filledColor: Colors.grey[100],
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      text: 'Update Product',
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final updatedProduct = ProductModel(
                            id: product.id,
                            name: _nameController.text,
                            price: double.parse(_priceController.text),
                            stock: int.parse(_stockController.text),
                            barcode: _barcodeController.text.isNotEmpty
                                ? _barcodeController.text
                                : null,
                            category: _categoryController.text.isNotEmpty
                                ? _categoryController.text
                                : null,
                            discount: _discountController.text.isNotEmpty
                                ? double.parse(_discountController.text)
                                : null,
                          );

                          context.read<ProductBloc>().add(UpdateProduct(updatedProduct));
                          Helpers.showSnackBar(context, 'Product updated');
                          context.go('/products');
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return  LoadingIndicator();
        },
      ),
    );
  }
}
