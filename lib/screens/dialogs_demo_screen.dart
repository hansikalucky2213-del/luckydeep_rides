import 'package:flutter/material.dart';
import '../widgets/custom_dialogs.dart';

class DialogsDemoScreen extends StatelessWidget {
  const DialogsDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A101C) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        title: Text(
          'Popup Dialogs Demo',
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Header
            Text(
              'Try Different Popups',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap any button to see the popup in action',
              style: TextStyle(
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 32),

            // Input Dialog
            _buildDemoCard(
              isDark: isDark,
              title: 'Input Dialog',
              description: 'Ask user for text input',
              icon: Icons.edit,
              color: const Color(0xFFFFC700),
              onTap: () async {
                final result = await CustomDialogs.showInputDialog(
                  context: context,
                  title: 'Enter Your Name',
                  label: 'Full Name',
                  hintText: 'John Doe',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Name cannot be empty';
                    }
                    return null;
                  },
                );

                if (result != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('You entered: $result')),
                  );
                }
              },
            ),

            const SizedBox(height: 16),

            // Confirmation Dialog
            _buildDemoCard(
              isDark: isDark,
              title: 'Confirmation Dialog',
              description: 'Ask user to confirm an action',
              icon: Icons.help_outline,
              color: Colors.blue,
              onTap: () async {
                final confirmed = await CustomDialogs.showConfirmDialog(
                  context: context,
                  title: 'Delete Account',
                  message: 'Are you sure you want to delete your account? This action cannot be undone.',
                  confirmText: 'Delete',
                  cancelText: 'Cancel',
                  isDangerous: true,
                  icon: Icons.warning_amber,
                );

                if (confirmed == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Action confirmed')),
                  );
                }
              },
            ),

            const SizedBox(height: 16),

            // Loading Dialog
            _buildDemoCard(
              isDark: isDark,
              title: 'Loading Dialog',
              description: 'Show loading indicator',
              icon: Icons.hourglass_empty,
              color: Colors.orange,
              onTap: () async {
                CustomDialogs.showLoadingDialog(
                  context: context,
                  message: 'Processing...',
                );

                // Simulate work
                await Future.delayed(const Duration(seconds: 3));

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Loading complete!')),
                  );
                }
              },
            ),

            const SizedBox(height: 16),

            // Success Dialog
            _buildDemoCard(
              isDark: isDark,
              title: 'Success Dialog',
              description: 'Show success message',
              icon: Icons.check_circle_outline,
              color: Colors.green,
              onTap: () {
                CustomDialogs.showSuccessDialog(
                  context: context,
                  title: 'Payment Successful!',
                  message: 'Your payment of \$25.50 has been processed successfully.',
                  buttonText: 'Great!',
                );
              },
            ),

            const SizedBox(height: 16),

            // Error Dialog
            _buildDemoCard(
              isDark: isDark,
              title: 'Error Dialog',
              description: 'Show error message',
              icon: Icons.error_outline,
              color: Colors.red,
              onTap: () {
                CustomDialogs.showErrorDialog(
                  context: context,
                  title: 'Payment Failed',
                  message: 'We couldn\'t process your payment. Please check your payment method and try again.',
                  buttonText: 'Try Again',
                );
              },
            ),

            const SizedBox(height: 16),

            // Info Dialog
            _buildDemoCard(
              isDark: isDark,
              title: 'Info Dialog',
              description: 'Show information',
              icon: Icons.info_outline,
              color: Colors.purple,
              onTap: () {
                CustomDialogs.showInfoDialog(
                  context: context,
                  title: 'App Update Available',
                  message: 'A new version of LuckyDeep Rides is available. Update now to get the latest features!',
                  icon: Icons.system_update,
                  buttonText: 'Got it',
                );
              },
            ),

            const SizedBox(height: 16),

            // Bottom Sheet Options
            _buildDemoCard(
              isDark: isDark,
              title: 'Options Bottom Sheet',
              description: 'Show multiple options',
              icon: Icons.more_vert,
              color: Colors.teal,
              onTap: () async {
                final selected = await CustomDialogs.showOptionsBottomSheet<String>(
                  context: context,
                  title: 'Choose an Action',
                  options: [
                    BottomSheetOption(
                      title: 'Edit Profile',
                      subtitle: 'Change your profile information',
                      icon: Icons.edit,
                      value: 'edit',
                    ),
                    BottomSheetOption(
                      title: 'Settings',
                      subtitle: 'Configure app settings',
                      icon: Icons.settings,
                      value: 'settings',
                    ),
                    BottomSheetOption(
                      title: 'Help & Support',
                      subtitle: 'Get help with the app',
                      icon: Icons.help,
                      value: 'help',
                    ),
                    BottomSheetOption(
                      title: 'Logout',
                      subtitle: 'Sign out of your account',
                      icon: Icons.logout,
                      value: 'logout',
                      isDestructive: true,
                    ),
                  ],
                );

                if (selected != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Selected: $selected')),
                  );
                }
              },
            ),

            const SizedBox(height: 16),

            // Multi-line Input
            _buildDemoCard(
              isDark: isDark,
              title: 'Multi-line Input',
              description: 'Ask for longer text input',
              icon: Icons.notes,
              color: Colors.indigo,
              onTap: () async {
                final feedback = await CustomDialogs.showInputDialog(
                  context: context,
                  title: 'Send Feedback',
                  label: 'Your Feedback',
                  hintText: 'Tell us what you think...',
                  confirmText: 'Submit',
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                );

                if (feedback != null && context.mounted) {
                  CustomDialogs.showSuccessDialog(
                    context: context,
                    title: 'Thank You!',
                    message: 'Your feedback has been submitted successfully.',
                  );
                }
              },
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoCard({
    required bool isDark,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B).withValues(alpha: 0.5)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

