import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';

class CustomerDetailScreen extends StatelessWidget {
  final String id;

  const CustomerDetailScreen({required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Customer Details', style: AppTextStyles.headlineMedium),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Center(
        child: Text('Customer ID: $id', style: AppTextStyles.bodyLarge),
      ),
    );
  }
}