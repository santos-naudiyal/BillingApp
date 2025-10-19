import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/utils/formatters.dart';
import 'package:billingapp/core/utils/helpers.dart';
import 'package:billingapp/core/widgets/empty_state.dart';
import 'package:billingapp/core/widgets/loading_indicator.dart';
import 'package:billingapp/logic/bloc/product/product_bloc.dart';
import 'package:billingapp/logic/bloc/product/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
    
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/add-product'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: BlocProvider(
        create: (_) => GetIt.I<ProductBloc>()..add(LoadProducts()),
        child: BlocConsumer<ProductBloc, ProductState>(
          listener: (context, state) {
            if (state is ProductSuccess) {
              Helpers.showSnackBar(context, state.message);
            } else if (state is ProductError) {
              Helpers.showSnackBar(context, state.message, isError: true);
            }
          },
          builder: (context, state) {
            if (state is ProductLoading) {
              return LoadingIndicator();
            } else if (state is ProductLoaded) {
              if (state.products.isEmpty) {
                return const EmptyState(
                    message: 'No products available', icon: Icons.inventory);
              }
              return ListView.builder(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      title: Text(
                        product.name,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      subtitle: Text(
                        'Price: ${Formatters.formatCurrency(product.price)}  |  Stock: ${product.stock}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.textSecondary),
                        onPressed: () {
                          context.read<ProductBloc>().add(DeleteProduct(product.id));
                        },
                      ),
                      onTap: () => context.go('/product-detail/${product.id}'),
                    ),
                  );
                },
              );
            }
            return const EmptyState(
                message: 'No products available', icon: Icons.inventory);
          },
        ),
      ),
    );
  }
}
