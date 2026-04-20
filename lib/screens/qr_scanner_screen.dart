import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import '../widgets/app_widgets.dart';
import '../services/api_service.dart';
import 'attendance_success_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  QrScannerScreenState createState() => QrScannerScreenState();
}

class QrScannerScreenState extends State<QrScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool _isProcessing = false;

  Widget _buildScannerOverlay() {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: MobileScanner(controller: cameraController, onDetect: _onDetect),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Simple Card Container
              AppCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    // Camera View
                    _buildScannerOverlay(),
                    const SizedBox(height: 24),
                    // Text
                    AppText(
                      'Position the QR code within the frame',
                      color: AppColors.secondaryText,
                      fontSize: 16,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // Button
                    if (_isProcessing)
                      const CircularProgressIndicator()
                    else
                      AppButton(
                        text: 'Stop Scanning',
                        onPressed: () => cameraController.stop(),
                        isFullWidth: true,
                        backgroundColor: AppColors.error,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String code = barcodes.first.rawValue ?? '';
      if (code.isNotEmpty) {
        setState(() {
          _isProcessing = true;
        });

        try {
          await ApiService.scanAttendance(code);
          if (mounted) {
            // Generate Philippine time
            final tz.Location manila = tz.getLocation('Asia/Manila');
            final tz.TZDateTime now = tz.TZDateTime.now(manila);
            final String formattedTime = DateFormat(
              'MMMM d, yyyy - hh:mm a',
            ).format(now);

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AttendanceSuccessScreen(scanTime: formattedTime),
              ),
            );
          }
        } catch (e) {
          // Show error snackbar
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Scan failed: ${e.toString().replaceFirst('Exception: ', '')}',
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
          setState(() {
            _isProcessing = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}
