import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/constants/app_text_styles.dart';
import 'package:billingapp/core/widgets/custom_button.dart';
import 'package:billingapp/core/widgets/custom_textfield.dart';
import 'package:billingapp/data/models/customer_model.dart';
import 'package:billingapp/logic/bloc/customer/customer_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

class AddCustomerScreen extends StatelessWidget {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  AddCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Customer', style: AppTextStyles.headlineMedium),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'Name',
                controller: _nameController,
                onChanged: (_) {},
              ),
              SizedBox(height: 16),
              CustomTextField(
                label: 'Phone',
                controller: _phoneController,
                onChanged: (_) {},
              ),
              SizedBox(height: 24),
              CustomButton(
                text: 'Save Customer',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final customer = CustomerModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: _nameController.text,
                      phone: _phoneController.text,
                      credit: 0.0,
                    );
                    context.read<CustomerBloc>().add(AddCustomer(customer));
                    context.go('/customers');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}