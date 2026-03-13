import 'package:flutter/material.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';
import 'admin_shell.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginAsAdmin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final email = _emailController.text.trim().toLowerCase();
      final password = _passwordController.text;
      // Sign in first; admin check must run while authenticated (Firestore rules require auth to read admins).
      await FirebaseService.signInWithEmailAndPassword(email: email, password: password);
      final isAdmin = await AdminService.isCurrentUserAdmin();
      if (!isAdmin) {
        await FirebaseService.signOut();
        setState(() {
          _errorMessage = 'Access denied. This account is not an admin.';
          _isLoading = false;
        });
        return;
      }
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AdminShell()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Login failed: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AdminTheme.pagePaddingV),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: EdgeInsets.all(AdminTheme.spaceXl),
              decoration: BoxDecoration(
                color: AdminTheme.card,
                borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
                boxShadow: AdminTheme.cardShadow,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.all(AdminTheme.cardPadding),
                      decoration: BoxDecoration(
                        color: AdminTheme.accent.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.admin_panel_settings_rounded, color: AdminTheme.accent, size: 56),
                    ),
                    SizedBox(height: AdminTheme.spaceLg),
                    const Text(
                      'AssetFlow Admin',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
                    ),
                    SizedBox(height: AdminTheme.spaceSm),
                    const Text(
                      'Sign in with an account that has admin access.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AdminTheme.textSecondary),
                    ),
                    SizedBox(height: AdminTheme.spaceXl - 4),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AdminTheme.liveRed.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AdminTheme.liveRed.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: AdminTheme.liveRed, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_errorMessage!, style: const TextStyle(color: AdminTheme.liveRed, fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: AdminTheme.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Admin Email',
                        labelStyle: const TextStyle(color: AdminTheme.textSecondary),
                        hintText: 'admin@example.com',
                        hintStyle: const TextStyle(color: AdminTheme.textMuted),
                        prefixIcon: const Icon(Icons.email_outlined, color: AdminTheme.textSecondary),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AdminTheme.textMuted.withOpacity(0.3)),
                        ),
                        filled: true,
                        fillColor: AdminTheme.cardElevated,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please enter your email';
                        if (!v.contains('@')) return 'Please enter a valid email';
                        return null;
                      },
                    ),
                    SizedBox(height: AdminTheme.spaceMd + 4),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      style: const TextStyle(color: AdminTheme.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: const TextStyle(color: AdminTheme.textSecondary),
                        hintText: 'Enter your password',
                        hintStyle: const TextStyle(color: AdminTheme.textMuted),
                        prefixIcon: const Icon(Icons.lock_outlined, color: AdminTheme.textSecondary),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AdminTheme.textMuted.withOpacity(0.3)),
                        ),
                        filled: true,
                        fillColor: AdminTheme.cardElevated,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please enter your password';
                        return null;
                      },
                    ),
                    SizedBox(height: AdminTheme.spaceXl - 4),
                    FilledButton(
                      onPressed: _isLoading ? null : _loginAsAdmin,
                      style: FilledButton.styleFrom(
                        backgroundColor: AdminTheme.accent,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: AdminTheme.spaceMd),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMd)),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                            )
                          : const Text('Login as Admin', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
