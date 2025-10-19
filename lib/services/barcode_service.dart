import 'dart:async';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeService {
  final MobileScannerController _controller = MobileScannerController(
    formats: [BarcodeFormat.all], // Support all barcode formats
    autoStart: false, // We'll start the scanner manually
  );

  Future<String?> scanBarcode() async {
    final completer = Completer<String?>();

    try {
      // Start the scanner
      await _controller.start();

      // Set up the barcode detection callback
      _controller.barcodes.listen((BarcodeCapture capture) {
        final barcode = capture.barcodes.firstOrNull?.rawValue;
        if (barcode != null && !completer.isCompleted) {
          completer.complete(barcode);
        }
      }, onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(Exception('Barcode scan failed: $error'));
        }
      });

      // Return the scanned barcode or null if the scan is cancelled
      return await completer.future.timeout(Duration(seconds: 30), onTimeout: () {
        if (!completer.isCompleted) {
          completer.complete(null);
        }
        return null;
      });
    } catch (e) {
      if (!completer.isCompleted) {
        completer.completeError(Exception('Failed to start scanner: $e'));
      }
      return completer.future;
    } finally {
      // Stop the scanner after capturing or timing out
      await _controller.stop();
    }
  }

  void dispose() {
    _controller.dispose();
  }
}