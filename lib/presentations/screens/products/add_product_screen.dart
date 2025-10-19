import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/utils/helpers.dart';
import 'package:billingapp/core/utils/validators.dart';
import 'package:billingapp/core/widgets/custom_button.dart';
import 'package:billingapp/core/widgets/custom_textfield.dart';
import 'package:billingapp/data/models/product_model.dart';
import 'package:billingapp/logic/bloc/product/product_bloc.dart';
import 'package:billingapp/logic/bloc/product/product_state.dart';
import 'package:billingapp/services/barcode_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _categoryController = TextEditingController();
  final _discountController = TextEditingController();

  bool _scanning = false;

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

  Future<void> _scanBarcode() async {
    try {
      setState(() => _scanning = true);
      final barcodeService = GetIt.I<BarcodeService>();
      final barcode = await barcodeService.scanBarcode();
      if (barcode != null) {
        _barcodeController.text = barcode;
      }
    } catch (e) {
      Helpers.showSnackBar(context, "Failed to scan barcode", isError: true);
    } finally {
      setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product'),
        backgroundColor: theme.colorScheme.primary,
        elevation: 2,
      ),
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductSuccess) {
            Helpers.showSnackBar(context, state.message);
            context.go('/products');
          } else if (state is ProductError) {
            Helpers.showSnackBar(context, state.message, isError: true);
          }
        },
        builder: (context, state) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(
                  label: 'Product Name',
                  controller: _nameController,
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Price',
                  controller: _priceController,
                  validator: (value) => Validators.validateNumber(value, 'Price'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Stock',
                  controller: _stockController,
                  validator: (value) => Validators.validateNumber(value, 'Stock'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Barcode',
                  controller: _barcodeController,
                  suffixIcon: IconButton(
                    icon: _scanning
                        ? const CircularProgressIndicator()
                        : const Icon(Icons.qr_code_scanner),
                    onPressed: _scanning ? null : _scanBarcode,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Category',
                  controller: _categoryController,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Discount (%)',
                  controller: _discountController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Add Product',
                  isLoading: state is ProductLoading,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final product = ProductModel(
                        id: DateTime.now().toString(),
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
                      context.read<ProductBloc>().add(AddProduct(product));
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return CustomTextField(
      label: label,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      suffixIcon: suffixIcon,
      borderRadius: 12,
      filledColor: Colors.grey[100],
    );
  }
}
