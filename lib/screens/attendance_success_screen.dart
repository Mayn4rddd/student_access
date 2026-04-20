import 'package:flutter/material.dart';
import '../widgets/app_widgets.dart';
import 'login_screen.dart';

class AttendanceSuccessScreen extends StatelessWidget {
  final String scanTime;

  const AttendanceSuccessScreen({super.key, required this.scanTime});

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
              // Success Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 60,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 32),
              // Title
              AppText(
                'Attendance Recorded!',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              // Subtitle
              AppText(
                'Your attendance has been successfully marked',
                color: AppColors.secondaryText,
                fontSize: 16,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              // Info Card
              AppCard(
                child: Column(
                  children: [
                    _buildInfoRow(
                      icon: Icons.access_time,
                      label: 'Time',
                      value: scanTime,
                    ),
                    const Divider(height: 24, color: AppColors.borders),
                    _buildInfoRow(
                      icon: Icons.check_circle,
                      label: 'Status',
                      value: 'Present',
                      valueColor: AppColors.success,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Scan Again',
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/qr_scanner');
                      },
                      backgroundColor: AppColors.primaryAction,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppButton(
                      text: 'Logout',
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoginScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      backgroundColor: AppColors.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 24, color: AppColors.secondaryText),
        const SizedBox(width: 16),
        Expanded(
          child: AppText(label, color: AppColors.secondaryText, fontSize: 14),
        ),
        AppText(
          value,
          color: valueColor ?? AppColors.primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}
