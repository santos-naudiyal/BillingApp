import 'package:billingapp/core/constants/app_color.dart';
import 'package:billingapp/core/utils/formatters.dart';
import 'package:billingapp/data/models/invoice_model.dart';
import 'package:billingapp/logic/bloc/report/report_bloc.dart';
import 'package:billingapp/logic/bloc/report/report_state.dart';
import 'package:billingapp/presentations/screens/reports/chart_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<ReportBloc>()..add(LoadReports()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sales Reports'),
          backgroundColor: AppColors.primary,
          elevation: 2,
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Export All',
              onPressed: () {
                context.read<ReportBloc>().add(ExportReport([]));
              },
            ),
          ],
        ),
        body: BlocConsumer<ReportBloc, ReportState>(
          listener: (context, state) {
            if (state is ReportExported) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Report exported to ${state.filePath}'),
                  backgroundColor: AppColors.secondary,
                ),
              );
            } else if (state is ReportError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ReportLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ReportLoaded) {
              final monthlySales = _groupSalesByMonth(state.invoices);
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Monthly Sales Chart
                    const Text(
                      'Monthly Sales',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 320,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: SalesChart(data: monthlySales),
                    ),
                    const SizedBox(height: 32),
                    // Recent Invoices
                    const Text(
                      'Recent Invoices',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.invoices.length,
                      itemBuilder: (context, index) {
                        final invoice = state.invoices[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            title: Text(
                              'Invoice #${invoice.id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Customer: ${invoice.customerId}'),
                                  Text(
                                      'Total: ${Formatters.formatCurrency(invoice.total)}'),
                                  Text(
                                      'Date: ${Formatters.formatDate(invoice.date)}'),
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.picture_as_pdf),
                              tooltip: 'Export PDF',
                              onPressed: () {
                                context
                                    .read<ReportBloc>()
                                    .add(ExportReport([invoice]));
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }

            return const Center(
              child: Text(
                'No data available',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
            );
          },
        ),
      ),
    );
  }

  Map<String, double> _groupSalesByMonth(List<InvoiceModel> invoices) {
    final Map<String, double> monthlySales = {};
    for (var invoice in invoices) {
      final month = Formatters.formatDate(invoice.date);
      monthlySales[month] = (monthlySales[month] ?? 0) + invoice.total;
    }
    return monthlySales;
  }
}
