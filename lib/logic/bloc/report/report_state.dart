import 'package:billingapp/data/models/invoice_model.dart';


abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportLoaded extends ReportState {
  final List<InvoiceModel> invoices;
  ReportLoaded(this.invoices);
}

class ReportExported extends ReportState {
  final String filePath;
  ReportExported(this.filePath);
}

class ReportError extends ReportState {
  final String message;
  ReportError(this.message);
}