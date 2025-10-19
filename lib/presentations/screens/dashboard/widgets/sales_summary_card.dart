import 'package:billingapp/core/constants/app_constants.dart';
import 'package:billingapp/core/utils/formatters.dart';
import 'package:billingapp/core/widgets/loading_indicator.dart';
import 'package:billingapp/logic/bloc/report/report_bloc.dart';
import 'package:billingapp/logic/bloc/report/report_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class SalesSummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(AppConstants.defaultPadding),
        child: BlocBuilder<ReportBloc, ReportState>(
          builder: (context, state) {
            if (state is ReportLoading) {
              return LoadingIndicator();
            } else if (state is ReportLoaded) {
              final todaySales = state.invoices
                  .where((invoice) => invoice.date.day == DateTime.now().day)
                  .fold(0.0, (sum, invoice) => sum + invoice.total);
              final monthSales = state.invoices
                  .where((invoice) => invoice.date.month == DateTime.now().month)
                  .fold(0.0, (sum, invoice) => sum + invoice.total);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sales Summary', style: Theme.of(context).textTheme.headlineMedium),
                  SizedBox(height: 10),
                  Text('Today: ${Formatters.formatCurrency(todaySales)}',
                      style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: 8),
                  Text('This Month: ${Formatters.formatCurrency(monthSales)}',
                      style: Theme.of(context).textTheme.bodyLarge),
                ],
              );
            }
            return Text('No sales data available', style: Theme.of(context).textTheme.bodyLarge);
          },
        ),
      ),
    );
  }
}