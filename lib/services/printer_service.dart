import 'package:printing/printing.dart';
import 'dart:io';

class PrinterService {
  Future<void> printPdf(File file) async {
    await Printing.layoutPdf(onLayout: (_) => file.readAsBytes());
  }
}