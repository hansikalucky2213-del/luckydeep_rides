import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'main_screen.dart';
import '../widgets/custom_dialogs.dart';
import '../services/auth_service.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String countryCode;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    4,
    (index) => FocusNode(),
  );

  int _resendTimer = 30;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() {
      _resendTimer = 30;
      _canResend = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_resendTimer > 0) {
          _resendTimer--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  void _resendOtp() async {
    if (_canResend) {
      // Show confirmation dialog
      final confirmed = await CustomDialogs.showConfirmDialog(
        context: context,
        title: 'Resend OTP?',
        message: 'We will send a new verification code to ${widget.countryCode} ${widget.phoneNumber}',
        confirmText: 'Resend',
        cancelText: 'Cancel',
        icon: Icons.message,
      );

      if (confirmed != true || !mounted) return;

      // Show loading dialog
      CustomDialogs.showLoadingDialog(
        context: context,
        message: 'Sending OTP...',
      );

      // TODO: Implement actual OTP resend logic
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Close loading dialog
      if (!mounted) return;
      Navigator.pop(context);

      // Show success dialog
      await CustomDialogs.showSuccessDialog(
        context: context,
        title: 'OTP Sent!',
        message: 'A new 4-digit verification code has been sent to ${widget.countryCode} ${widget.phoneNumber}',
        buttonText: 'OK',
      );

      // Restart timer
      _startResendTimer();
    }
  }

  void _verifyOtp() async {
    final otp = _otpControllers.map((c) => c.text).join();

    if (otp.length != 4) {
      await CustomDialogs.showErrorDialog(
        context: context,
        title: 'Incomplete OTP',
        message: 'Please enter the complete 4-digit verification code',
        buttonText: 'OK',
      );
      return;
    }

    // Show loading dialog
    if (!mounted) return;
    CustomDialogs.showLoadingDialog(
      context: context,
      message: 'Verifying OTP...',
    );

    // TODO: Implement actual OTP verification logic
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    // Save login state
    await AuthService.login(
      phoneNumber: '${widget.countryCode}${widget.phoneNumber}',
    );

    // Close loading dialog
    if (!mounted) return;
    Navigator.pop(context);

    // Show success dialog
    await CustomDialogs.showSuccessDialog(
      context: context,
      title: 'Verification Successful!',
      message: 'Your phone number has been verified successfully',
      buttonText: 'Continue',
    );

    // Navigate to main screen with bottom navigation
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const MainScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF18181B) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF18181B) : const Color(0xFFF8F9FA),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? const Color(0xFFF8F9FA) : const Color(0xFF212529),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'OTP Verification',
          style: TextStyle(
            color: isDark ? const Color(0xFFF8F9FA) : const Color(0xFF212529),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // Header
              _buildHeader(isDark),

              const SizedBox(height: 40),

              // OTP Input Fields
              _buildOtpInputs(isDark),

              const SizedBox(height: 32),

              // Resend OTP
              _buildResendSection(isDark),

              const Spacer(),

              // Verify Button
              _buildVerifyButton(isDark),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        Text(
          'Enter Code',
          style: TextStyle(
            color: isDark ? const Color(0xFFF8F9FA) : const Color(0xFF212529),
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'A 4-digit code has been sent to\n${widget.countryCode} ${widget.phoneNumber}',
          style: TextStyle(
            color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF6C757D),
            fontSize: 16,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildOtpInputs(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return Padding(
          padding: EdgeInsets.only(
            left: index == 0 ? 0 : 8,
            right: index == 3 ? 0 : 8,
          ),
          child: _buildOtpBox(index, isDark),
        );
      }),
    );
  }

  Widget _buildOtpBox(int index, bool isDark) {
    return Container(
      width: 56,
      height: 64,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF27272A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _focusNodes[index].hasFocus
              ? const Color(0xFFFFC107)
              : isDark
                  ? const Color(0xFF3F3F46)
                  : const Color(0xFFCBD5E1),
          width: 2,
        ),
      ),
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: TextStyle(
          color: isDark ? const Color(0xFFF8F9FA) : const Color(0xFF212529),
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            // Move to next field
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            // Move to previous field
            _focusNodes[index - 1].requestFocus();
          }

          // Auto-verify when all fields are filled
          if (index == 3 && value.isNotEmpty) {
            final allFilled = _otpControllers.every((c) => c.text.isNotEmpty);
            if (allFilled) {
              _focusNodes[index].unfocus();
            }
          }

          setState(() {});
        },
      ),
    );
  }

  Widget _buildResendSection(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Didn't receive a code?",
          style: TextStyle(
            color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF6C757D),
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: _canResend ? _resendOtp : null,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            _canResend ? 'Resend' : 'Resend in 0:${_resendTimer.toString().padLeft(2, '0')}s',
            style: TextStyle(
              color: _canResend ? const Color(0xFF007AFF) : const Color(0xFFA1A1AA),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyButton(bool isDark) {
    final allFilled = _otpControllers.every((c) => c.text.isNotEmpty);

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: allFilled ? _verifyOtp : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFC107),
          foregroundColor: const Color(0xFF212529),
          disabledBackgroundColor: isDark
              ? const Color(0xFF3F3F46)
              : const Color(0xFFE2E8F0),
          disabledForegroundColor: isDark
              ? const Color(0xFF71717A)
              : const Color(0xFF94A3B8),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: const Text(
          'Verify',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

