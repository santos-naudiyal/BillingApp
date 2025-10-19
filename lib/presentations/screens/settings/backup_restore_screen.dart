import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/constants/app_text_styles.dart';
import 'package:billingapp/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';


class BackupRestoreScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Backup & Restore', style: AppTextStyles.headlineMedium),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            CustomButton(
              text: 'Backup Data',
              onPressed: () {
                // Implement backup logic
              },
            ),
            SizedBox(height: 16),
            CustomButton(
              text: 'Restore Data',
              onPressed: () {
                // Implement restore logic
              },
            ),
          ],
        ),
      ),
    );
  }
}