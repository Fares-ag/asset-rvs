import 'package:flutter/material.dart';
import 'package:assetflow_core/assetflow_core.dart';
import 'admin_theme.dart';
import 'admin_login_screen.dart';
import 'admin_dashboard_tab.dart';
import 'admin_assets_tab.dart';
import 'super_admin_screen.dart' show UsersManagementScreen;
import 'create_admin_helper_screen.dart';
import 'admin_backup_restore_screen.dart';

/// Web-style admin shell: sidebar nav + main content.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  static const _navItems = [
    _NavItem(Icons.dashboard_rounded, 'Dashboard'),
    _NavItem(Icons.inventory_2_rounded, 'Assets'),
    _NavItem(Icons.people_rounded, 'Users'),
    _NavItem(Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 800;
    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Row(
        children: [
          _Sidebar(
            selectedIndex: _selectedIndex,
            onSelect: (i) => setState(() => _selectedIndex = i),
            navItems: _navItems,
            isWide: isWide,
            userEmail: FirebaseService.currentUser?.email ?? '',
            onSignOut: _signOut,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  title: _navItems[_selectedIndex].label,
                  isWide: isWide,
                ),
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return const AdminDashboardTab();
      case 1:
        return const AdminAssetsTab();
      case 2:
        return const UsersManagementScreen(embedded: true);
      case 3:
        return _SettingsTab(onSignOut: _signOut);
      default:
        return const AdminDashboardTab();
    }
  }

  Future<void> _signOut() async {
    try {
      await FirebaseService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    }
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedIndex,
    required this.onSelect,
    required this.navItems,
    required this.isWide,
    required this.userEmail,
    required this.onSignOut,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<_NavItem> navItems;
  final bool isWide;
  final String userEmail;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final sidebarWidth = isWide ? 240.0 : 72.0;
    return Container(
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: AdminTheme.sidebar,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sidebarWidth, minWidth: sidebarWidth),
        child: Column(
          children: [
          SizedBox(height: AdminTheme.spaceLg),
          // Logo / brand
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isWide ? AdminTheme.pagePaddingH : AdminTheme.spaceXs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(isWide ? 10 : 6),
                  decoration: BoxDecoration(
                    color: AdminTheme.cardElevated,
                    borderRadius: BorderRadius.circular(isWide ? 12 : 8),
                    border: Border.all(color: AdminTheme.textMuted.withOpacity(0.3)),
                  ),
                  child: Icon(Icons.inventory_2_rounded, color: AdminTheme.textPrimary, size: isWide ? 24 : 20),
                ),
                if (isWide) ...[
                  SizedBox(width: AdminTheme.spaceSm + 4),
                  const Flexible(
                    child: Text(
                      'AssetFlow',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: AdminTheme.spaceXl),
          // Nav items
          ...List.generate(navItems.length, (i) {
            final item = navItems[i];
            final selected = selectedIndex == i;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: isWide ? AdminTheme.spaceSm + 4 : AdminTheme.spaceXs, vertical: AdminTheme.spaceXs),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onSelect(i),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? AdminTheme.spaceMd : AdminTheme.spaceXs,
                      vertical: AdminTheme.spaceMd - 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AdminTheme.cardElevated : null,
                      borderRadius: BorderRadius.circular(12),
                      border: selected
                          ? Border.all(color: AdminTheme.accent.withOpacity(0.4))
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: 22,
                          color: selected ? AdminTheme.accent : AdminTheme.textSecondary,
                        ),
                        if (isWide) ...[
                          SizedBox(width: AdminTheme.spaceSm + 4),
                          Expanded(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                color: selected ? AdminTheme.accent : AdminTheme.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          // User + sign out
          Padding(
            padding: EdgeInsets.all(AdminTheme.spaceMd - 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isWide && userEmail.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(left: AdminTheme.spaceXs, bottom: AdminTheme.spaceSm),
                    child: Text(
                      userEmail,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AdminTheme.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: isWide
                      ? OutlinedButton.icon(
                          onPressed: onSignOut,
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text('Sign out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AdminTheme.liveRed,
                            side: const BorderSide(color: AdminTheme.liveRed),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        )
                      : IconButton(
                          onPressed: onSignOut,
                          icon: const Icon(Icons.logout_rounded, size: 20, color: AdminTheme.liveRed),
                          tooltip: 'Sign out',
                          style: IconButton.styleFrom(
                            foregroundColor: AdminTheme.liveRed,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.isWide});

  final String title;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final subtitle = _subtitleFor(title);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AdminTheme.topBarPaddingH,
        vertical: AdminTheme.topBarPaddingV,
      ),
      decoration: BoxDecoration(
        color: AdminTheme.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AdminTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: AdminTheme.spaceXs),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String? _subtitleFor(String title) {
    switch (title) {
      case 'Dashboard':
        return 'Asset overview, KPIs and charts';
      case 'Assets':
        return 'Search, filter and manage all assets';
      case 'Users':
        return 'User accounts and roles';
      case 'Settings':
        return 'Admin accounts and backup';
      default:
        return null;
    }
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AdminTheme.surfaceLight,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AdminTheme.pagePaddingH,
          vertical: AdminTheme.pagePaddingV,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: AdminTheme.sectionGap),
              child: Text(
                'Manage admin access and system options.',
                style: TextStyle(
                  fontSize: 14,
                  color: AdminTheme.textOnLightSecondary,
                  height: 1.4,
                ),
              ),
            ),
            _SettingsCard(
              icon: Icons.person_add_rounded,
              title: 'Create Admin Account',
              subtitle: 'Register a new administrator. They will be able to sign in and access this dashboard.',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateAdminHelperScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: AdminTheme.spaceMd),
            _SettingsCard(
              icon: Icons.backup_rounded,
              title: 'Backup & Restore',
              subtitle: 'Export assets to CSV or JSON. Restore from JSON (when available).',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminBackupRestoreScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AdminTheme.surfaceCard,
      borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.06),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
        child: Container(
          padding: EdgeInsets.all(AdminTheme.cardPadding),
          decoration: BoxDecoration(
            color: AdminTheme.surfaceCard,
            borderRadius: BorderRadius.circular(AdminTheme.radiusLg),
            border: Border.all(color: AdminTheme.textOnLightSecondary.withOpacity(0.15)),
            boxShadow: AdminTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(AdminTheme.spaceMd - 4),
                decoration: BoxDecoration(
                  color: AdminTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AdminTheme.radiusMd),
                ),
                child: Icon(icon, color: AdminTheme.accent, size: 24),
              ),
              SizedBox(width: AdminTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.textOnLight,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spaceXs),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AdminTheme.textOnLightSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AdminTheme.textOnLightSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
