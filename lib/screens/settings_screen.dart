import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inventory_clean/config/app_theme.dart';

const _kNotificationsEnabledKey = 'settings_notifications_enabled';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool(_kNotificationsEnabledKey) ?? true;
    });
  }

  Future<void> _setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabledKey, value);
    setState(() => _notificationsEnabled = value);
  }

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
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _SettingsSection(
              title: 'App',
              children: [
                ListTile(
                  leading: Icon(Icons.notifications_outlined, color: AppTheme.primaryColor),
                  title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: const Text('Alerts and reminders', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: _setNotificationsEnabled,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.dark_mode_outlined, color: AppTheme.primaryColor),
                  title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: const Text('Coming soon', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                  trailing: Switch(value: false, onChanged: null),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SettingsSection(
              title: 'Data',
              children: [
                ListTile(
                  leading: Icon(Icons.cloud_outlined, color: AppTheme.primaryColor),
                  title: const Text('Sync', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: const Text('Data syncs automatically when online', style: TextStyle(fontSize: 12, color: AppTheme.textTertiary)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}
