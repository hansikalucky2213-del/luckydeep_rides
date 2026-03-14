import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'otp_verification_screen.dart';
import '../widgets/custom_dialogs.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final String _countryCode = '+91';
  final String _countryFlag = '🇮🇳';
  bool _isHovered = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: const Color(0xFF0A2540),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  _buildLogo(),

                  const SizedBox(height: 40),

                  // Title and subtitle
                  _buildHeader(),

                  const SizedBox(height: 32),

                  // Login card
                  _buildLoginCard(isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFFFC700),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomPaint(
        painter: DiamondPainter(),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'Mobile Number Fast Login',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your number to get a login code.',
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 16,
            fontWeight: FontWeight.normal,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mobile Number Label
          Text(
            'Mobile Number',
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          // Phone input field
          _buildPhoneInput(isDark),

          const SizedBox(height: 32),

          // Fast Login Button
          _buildLoginButton(),
        ],
      ),
    );
  }

  Widget _buildPhoneInput(bool isDark) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Country code selector
          _buildCountryCodeButton(isDark),

          // Vertical divider
          Container(
            width: 1,
            height: 32,
            color: const Color(0xFFCBD5E1),
          ),

          // Phone number input
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 16,
                fontWeight: FontWeight.normal,
              ),
              decoration: const InputDecoration(
                hintText: '9876543210',
                hintStyle: TextStyle(
                  color: Color(0xFF94A3B8),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryCodeButton(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // Country Flag
          Container(
            width: 24,
            height: 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
            ),
            child: Center(
              child: Text(_countryFlag, style: const TextStyle(fontSize: 16)),
            ),
          ),

          const SizedBox(width: 6),

          Text(
            _countryCode,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // TODO: Implement login logic
              _handleLogin();
            },
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFFFC700),
                borderRadius: BorderRadius.circular(12),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFFC700).withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : [],
              ),
              child: const Center(
                child: Text(
                  'Login',
                  style: TextStyle(
                    color: Color(0xFF0A2540),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }



  void _handleLogin() async {
    if (_phoneController.text.isEmpty) {
      await CustomDialogs.showErrorDialog(
        context: context,
        title: 'Phone Number Required',
        message: 'Please enter your mobile number to continue',
        buttonText: 'OK',
      );
      return;
    }

    if (_phoneController.text.length != 10) {
      await CustomDialogs.showErrorDialog(
        context: context,
        title: 'Invalid Phone Number',
        message: 'Please enter a valid 10-digit mobile number',
        buttonText: 'OK',
      );
      return;
    }

    // Show loading dialog
    if (!mounted) return;
    CustomDialogs.showLoadingDialog(
      context: context,
      message: 'Sending OTP...',
    );

    // TODO: Implement actual OTP sending logic
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    // Close loading dialog
    if (!mounted) return;
    Navigator.pop(context);

    // Navigate to OTP verification screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OtpVerificationScreen(
          phoneNumber: _phoneController.text,
          countryCode: _countryCode,
        ),
      ),
    );
  }
}

// Custom painter for the diamond logo
class DiamondPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0A2540)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.3;

    path.moveTo(center.dx, center.dy - radius);
    path.lineTo(center.dx + radius, center.dy);
    path.lineTo(center.dx, center.dy + radius);
    path.lineTo(center.dx - radius, center.dy);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
