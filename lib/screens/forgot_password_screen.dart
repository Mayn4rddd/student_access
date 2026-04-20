import 'package:flutter/material.dart';
import '../widgets/app_widgets.dart';
import '../services/api_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ForgotPasswordScreenState createState() => ForgotPasswordScreenState();
}

class ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _identifierController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';
  String _successMessage = '';

  Future<void> _resetPassword() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _successMessage = '';
    });

    try {
      await ApiService.forgotPassword(_identifierController.text);

      setState(() {
        _successMessage =
            'Password reset link has been sent! Check your email or SMS.';
        _isLoading = false;
      });

      // Redirect to login after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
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
              // Header
              AppText(
                'Reset Password',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              AppText(
                'Enter your username or student ID to reset your password',
                color: AppColors.secondaryText,
                fontSize: 14,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              // Reset Form Card
              AppCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _identifierController,
                      decoration: InputDecoration(
                        labelText: 'Username or Student ID',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'e.g., john_doe or STU001',
                      ),
                    ),
                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      AppText(
                        _errorMessage,
                        color: AppColors.error,
                        fontSize: 14,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (_successMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      AppText(
                        _successMessage,
                        color: AppColors.success,
                        fontSize: 14,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 24),
                    _isLoading
                        ? const CircularProgressIndicator()
                        : AppButton(
                            text: 'Reset Password',
                            onPressed: _resetPassword,
                            isFullWidth: true,
                          ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: AppText(
                        'Back to Login',
                        color: AppColors.primaryAction,
                        fontSize: 14,
                      ),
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

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }
}
