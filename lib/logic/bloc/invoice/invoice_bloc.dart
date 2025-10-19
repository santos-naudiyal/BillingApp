import 'package:billingapp/data/models/invoice_model.dart';
import 'package:billingapp/data/repositries/invoice_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'invoice_state.dart';

class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  final InvoiceRepository _invoiceRepository;

  InvoiceBloc(this._invoiceRepository) : super(InvoiceInitial()) {
    on<LoadInvoices>(_onLoadInvoices);
    on<AddInvoice>(_onAddInvoice);
  }

  Future<void> _onLoadInvoices(LoadInvoices event, Emitter<InvoiceState> emit) async {
    emit(InvoiceLoading());
    try {
      final stream = _invoiceRepository.getInvoices();
      await for (final invoices in stream) {
        emit(InvoiceLoaded(invoices));
      }
    } catch (e) {
      emit(InvoiceError(e.toString()));
    }
  }

  Future<void> _onAddInvoice(AddInvoice event, Emitter<InvoiceState> emit) async {
    try {
      await _invoiceRepository.addInvoice(event.invoice);
      emit(InvoiceSuccess('Invoice created successfully'));
    } catch (e) {
      emit(InvoiceError(e.toString()));
    }
  }
}

class InvoiceEvent {}

class LoadInvoices extends InvoiceEvent {}

class AddInvoice extends InvoiceEvent {
  final InvoiceModel invoice;
  AddInvoice(this.invoice);
}