import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  try {
    await FirebaseService.initialize().timeout(
      const Duration(seconds: 10),
      onTimeout: () {},
    );
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AssetFlow Admin',
      theme: AppTheme.theme,
      home: const AdminAuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}
