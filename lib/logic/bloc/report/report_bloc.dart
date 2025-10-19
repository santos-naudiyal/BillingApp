import 'package:billingapp/data/models/invoice_model.dart';
import 'package:billingapp/data/repositries/report_repository.dart';
import 'package:billingapp/services/pdf_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository _reportRepository;

  ReportBloc(this._reportRepository, PdfService pdfService) : super(ReportInitial()) {
    on<LoadReports>(_onLoadReports);
    on<ExportReport>(_onExportReport);
  }

  Future<void> _onLoadReports(LoadReports event, Emitter<ReportState> emit) async {
    emit(ReportLoading());
    try {
      final stream = _reportRepository.getInvoices();
      await for (final invoices in stream) {
        emit(ReportLoaded(invoices));
      }
    } catch (e) {
      emit(ReportError(e.toString()));
    }
  }

  Future<void> _onExportReport(ExportReport event, Emitter<ReportState> emit) async {
    try {
      final path = await _reportRepository.exportToCsv(event.invoices);
      emit(ReportExported(path));
    } catch (e) {
      emit(ReportError(e.toString()));
    }
  }
}

class ReportEvent {}

class LoadReports extends ReportEvent {}

class ExportReport extends ReportEvent {
  final List<InvoiceModel> invoices;
  ExportReport(this.invoices);
}