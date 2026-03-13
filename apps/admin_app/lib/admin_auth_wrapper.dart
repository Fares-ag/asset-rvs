import 'package:flutter/material.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_login_screen.dart';
import 'admin_shell.dart';

/// For the admin app: show login if not authenticated or not admin, else Super Admin.
class AdminAuthWrapper extends StatelessWidget {
  const AdminAuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseService.auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && FirebaseService.currentUser != null) {
          return FutureBuilder<bool>(
            future: AdminService.isCurrentUserAdmin()
                .timeout(const Duration(seconds: 10), onTimeout: () => false),
            builder: (context, adminSnapshot) {
              if (adminSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (adminSnapshot.data == true) {
                return const AdminShell();
              }
              return const AdminLoginScreen();
            },
          );
        }
        return const AdminLoginScreen();
      },
    );
  }
}
