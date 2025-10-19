import 'dart:io';
import 'dart:typed_data';
import 'package:billingapp/core/constants/app_assets.dart';
import 'package:billingapp/data/models/invoice_model.dart';
import 'package:billingapp/data/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:qr_flutter/qr_flutter.dart';

class PdfService {
  Future<File> generateInvoicePdf(InvoiceModel invoice) async {
    final pdf = pw.Document();

    // 🔥 FIXED: Generate QR directly (No Flutter rendering needed!)
    // final qrCode = pw.MemoryImage(
    //   (await QrPainter(
    //     data: 'Invoice:${invoice.id}',
    //     version: QrVersions.auto,
    //  //   color: PdfColors.black,
    //     emptyColor: PdfColors.white,
    //   )).toImageData(100, 100).buffer.asUint8List(),
    // );

    final logoBytes = await _getLogoBytes();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          pw.Header(level: 0, child: pw.Text('INVOICE', style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Invoice #${invoice.id}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 8),
                  pw.Text('Date: ${_formatDate(invoice.date)}'),
                  pw.Text('Payment: ${invoice.paymentMethod}'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Customer ID: ${invoice.customerId}', style: pw.TextStyle(fontSize: 14)),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 30),
          
          // 🔥 FIXED: Table for List<Map> items
          pw.Table(
            border: pw.TableBorder.all(),
            defaultColumnWidth: const pw.FlexColumnWidth(),
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Product', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Discount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                ],
              ),
              ...invoice.items.map((item) {
                final product = ProductModel.fromJson(item); // 🔥 FIXED: Map → ProductModel
                final discount = product.discount ?? 0;
                final unitTotal = product.price * (1 - discount / 100);
                final lineTotal = unitTotal * item['quantity'];
                
                return pw.TableRow(
                  children: [
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text(product.name)),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('₹${product.price.toStringAsFixed(2)}')),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('${item['quantity']}')),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('${discount.toStringAsFixed(1)}%')),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('₹${lineTotal.toStringAsFixed(2)}')),
                  ],
                );
              }).toList(),
            ],
          ),
          
          pw.SizedBox(height: 20),
          pw.Divider(thickness: 2),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.all(16),
                child: pw.Text(
                  'GRAND TOTAL: ₹${invoice.total.toStringAsFixed(2)}',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Thank You!', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Visit Again', style: pw.TextStyle(fontSize: 14)),
                ],
              ),
              // pw.Container(
              //   width: 100,
              //   height: 100,
              //   child: pw.Image(qrCode),
              // ),
            ],
          ),
        ],
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/invoice_${invoice.id}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // 🔥 NEW: Simple logo method
  Future<Uint8List> _getLogoBytes() async {
    try {
      // Replace with your actual logo path
      return File('assets/images/logo.png').readAsBytesSync();
    } catch (e) {
      // Default: Generate text logo
      final pdf = pw.Document();
      pdf.addPage(pw.Center(child: pw.Text('LOGO', style: pw.TextStyle(fontSize: 40))) as pw.Page);
      return await pdf.save();
    }
  }

  // 🔥 NEW: Readable date format
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}