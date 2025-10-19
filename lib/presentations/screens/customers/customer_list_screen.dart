import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/constants/app_text_styles.dart';
import 'package:billingapp/core/utils/formatters.dart';
import 'package:billingapp/core/utils/helpers.dart';
import 'package:billingapp/core/widgets/custom_textfield.dart';
import 'package:billingapp/core/widgets/empty_state.dart';
import 'package:billingapp/core/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:billingapp/logic/bloc/customer/customer_bloc.dart';
import 'package:billingapp/logic/bloc/customer/customer_state.dart';

class CustomerListScreen extends StatelessWidget {
  final _searchController = TextEditingController();

  CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Customers', style: AppTextStyles.headlineMedium),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppColors.primary),
            onPressed: () => context.go('/add-customer'),
          ),
        ],
      ),
      body: BlocProvider(
        create: (_) => GetIt.I<CustomerBloc>()..add(LoadCustomers()), // ✅ Use GetIt
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: CustomTextField(
                label: 'Search Customers',
                controller: _searchController,
                suffixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                onChanged: (value) {
                  context.read<CustomerBloc>().add(SearchCustomers(value));
                },
              ),
            ),
            Expanded(
              child: BlocConsumer<CustomerBloc, CustomerState>(
                listener: (context, state) {
                  if (state is CustomerSuccess) {
                    Helpers.showSnackBar(context, state.message);
                  } else if (state is CustomerError) {
                    Helpers.showSnackBar(context, state.message, isError: true);
                  }
                },
                builder: (context, state) {
                  if (state is CustomerLoading) {
                    return  LoadingIndicator();
                  } else if (state is CustomerLoaded) {
                    if (state.customers.isEmpty) {
                      return const EmptyState(
                        message: 'No customers found',
                        icon: Icons.people,
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(AppConstants.defaultPadding),
                      itemCount: state.customers.length,
                      itemBuilder: (context, index) {
                        final customer = state.customers[index];
                        return Card(
                          elevation: 2,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary,
                              child: Text(
                                customer.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(customer.name, style: AppTextStyles.bodyLarge),
                            subtitle: Text(
                              'Phone: ${customer.phone}\nCredit: ${Formatters.formatCurrency(customer.credit)}',
                              style: AppTextStyles.bodyMedium,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                context.read<CustomerBloc>().add(DeleteCustomer(customer.id));
                              },
                            ),
                            onTap: () => context.go('/customer-detail/${customer.id}'),
                          ),
                        );
                      },
                    );
                  }
                  return const EmptyState(
                    message: 'No customers available',
                    icon: Icons.people,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
