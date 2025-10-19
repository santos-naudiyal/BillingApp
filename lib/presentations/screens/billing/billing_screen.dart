import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/utils/formatters.dart';
import 'package:billingapp/data/models/product_model.dart';
import 'package:billingapp/logic/bloc/billing/billing_bloc.dart';
import 'package:billingapp/logic/bloc/billing/billing_event.dart';
import 'package:billingapp/logic/bloc/billing/billing_state.dart';
import 'package:billingapp/logic/bloc/product/product_bloc.dart' hide AddProduct;
import 'package:billingapp/logic/bloc/product/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class BillingScreen extends StatelessWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetIt.I<ProductBloc>()..add(LoadProducts())),
        BlocProvider(create: (_) => GetIt.I<BillingBloc>()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('NEW INVOICE', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppColors.primary,
        ),
        body: Column(
          children: [
            // 🔥 1. CUSTOMER (TEMP)
            Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Icon(Icons.person, color: AppColors.primary),
                  SizedBox(width: 12),
                  Text('WALK-IN CUSTOMER', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            
            // 🔥 2. PRODUCTS TO ADD
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('SELECT PRODUCTS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(height: 8),
                  Expanded(
                    child: BlocBuilder<ProductBloc, ProductState>(
                      builder: (context, state) {
                        if (state is ProductLoading) return Center(child: CircularProgressIndicator());
                        if (state is ProductLoaded) {
                          return ListView.builder(
                            padding: EdgeInsets.all(16),
                            itemCount: state.products.length,
                            itemBuilder: (context, index) {
                              final product = state.products[index];
                              return Card(
                                margin: EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(product.name, style: TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('₹${product.price} | Stock: ${product.stock}'),
                                  trailing: ElevatedButton(
                                    onPressed: () => context.read<BillingBloc>().add(AddProduct(product)),
                                    child: Text('ADD', style: TextStyle(fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                  ),
                                ),
                              );
                            },
                          );
                        }
                        return Center(child: Text('NO PRODUCTS'));
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            // 🔥 3. CART SUMMARY (BOTTOM)
            BlocBuilder<BillingBloc, BillingState>(
              builder: (context, state) {
                return Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.items.isNotEmpty) ...[
                        // 🔥 SHOW ADDED ITEMS
                        ...state.items.asMap().entries.map((entry) {
                          final item = entry.value;
                          return ListTile(
                            title: Text(item.product.name),
                            subtitle: Text('${item.quantity} x ₹${item.unitPrice}'),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => context.read<BillingBloc>().add(RemoveProduct(entry.key)),
                            ),
                          );
                        }),
                        Divider(),
                      ],
                      // 🔥 TOTAL
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('TOTAL:', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          Text('₹${Formatters.formatCurrency(state.total)}', 
                               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                      SizedBox(height: 16),
                      // 🔥 BIG PAY BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: state.items.isEmpty || state.isLoading 
                              ? null 
                              : () => context.read<BillingBloc>().add(CompleteInvoice()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: state.isLoading
                              ? CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  'PAY ₹${state.total.toStringAsFixed(2)}', 
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}