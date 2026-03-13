import 'package:flutter/material.dart';
import 'package:inventory_clean/config/app_theme.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Help & Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HelpCard(
                icon: Icons.qr_code_scanner,
                title: 'Scanning items',
                body: 'Use the center scan button on the home screen to scan a QR code. If the item is in your inventory, you\'ll go straight to its details.',
              ),
              const SizedBox(height: 16),
              _HelpCard(
                icon: Icons.add_circle_outline,
                title: 'Adding items',
                body: 'From the Items tab, tap "Add" or open the add-item sheet. Fill in name, category, and optional barcode/serial. Add an image if you like.',
              ),
              const SizedBox(height: 16),
              _HelpCard(
                icon: Icons.warning_amber_outlined,
                title: 'Alerts',
                body: 'The Alerts tab shows high-priority issues, maintenance due, and untagged items. Tap an item to open it and resolve the issue.',
              ),
              const SizedBox(height: 16),
              _HelpCard(
                icon: Icons.lock_reset,
                title: 'Forgot password',
                body: 'On the login screen, tap "Forgot password?" and enter your email. You\'ll receive a link to reset your password.',
              ),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  'Need more help? Contact your administrator.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textTertiary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _HelpCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppTheme.primaryColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
