import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
// REMOVED: import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:inventory_clean/widgets/items_screen.dart';
import 'package:inventory_clean/widgets/dashboard_screen.dart';
import 'package:inventory_clean/widgets/items_detail.dart'; // ADDED for QRScannerPage
import 'package:inventory_clean/widgets/menu_screen.dart';
import 'package:inventory_clean/widgets/alerts_screen.dart';
import 'package:inventory_clean/models/item_model.dart';
import 'package:inventory_clean/services/item_service.dart';
import 'package:inventory_clean/config/app_theme.dart';
import 'package:inventory_clean/providers/app_state_provider.dart';
import 'package:inventory_clean/providers/item_provider.dart';
import 'package:inventory_clean/services/firebase_service.dart';
import 'package:inventory_clean/widgets/common/offline_banner.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  Future<void> _updateItem(ItemModel updatedItem) async {
    try {
      final itemProvider = Provider.of<ItemProvider>(context, listen: false);
      await itemProvider.updateItem(updatedItem);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update item: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // UPDATED: Scan function now uses Firestore to find items
  void _handleScan() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QRScannerPage(
          onScan: (scannedCode) async {
            try {
              final foundItem = await ItemService.getItemByQrCode(scannedCode);
              if (foundItem != null && mounted) {
                _navigateToItemDetails(foundItem);
              } else if (mounted) {
                _showScannedDialog(scannedCode);
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error searching for item: ${e.toString()}'),
                    backgroundColor: AppTheme.errorColor,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
        ),
      ),
    );
  }

  void _showScannedDialog(String barcode) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('QR Code Scanned'),
          content: Text(
              'The scanned QR code is: $barcode. It is not yet tagged to an item.'),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _navigateToItemDetails(ItemModel item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ItemDetailsScreen(
          item: item,
          onUpdateItem: _updateItem,
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('Exit app?'),
        content: const Text('Are you sure you want to exit AssetFlow Pro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return exit == true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await _onWillPop();
        if (shouldExit && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
      body: Consumer2<AppStateProvider, ItemProvider>(
        builder: (context, appState, itemProvider, child) {
          // Show loading indicator on initial load
          if (appState.isLoading && appState.items.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Handle errors
          if (appState.error != null && appState.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Error loading data',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appState.error!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => appState.refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final user = FirebaseService.currentUser;
          final showEmailBanner = user != null && !user.emailVerified;
          return Column(
            children: [
              const OfflineBanner(),
              if (showEmailBanner) _EmailVerificationBanner(),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    DashboardScreen(
                      allItems: appState.items,
                      recentHistory: appState.recentHistory.take(10).toList(),
                      openIssues: appState.openIssues,
                      onNavigateToItems: () => _onItemTapped(1),
                      onRefresh: () => appState.refresh(),
                    ),
                    ItemsScreen(
                      items: appState.items,
                      onUpdateItem: _updateItem,
                      navigateToItemDetails: _navigateToItemDetails,
                      onRefresh: () => appState.refresh(),
                    ),
                    const AlertsScreen(),
                    const MenuScreen(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Semantics(
          button: true,
          label: 'Scan QR code to find an item',
          child: FloatingActionButton(
            backgroundColor: Colors.transparent,
            elevation: 0,
            onPressed: () {
              HapticFeedback.lightImpact();
              _handleScan();
            },
            child:
                const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomAppBar(
          color: Colors.transparent,
          elevation: 0,
          shape: const CircularNotchedRectangle(),
          notchMargin: 6.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, 'Dashboard', Icons.dashboard_outlined),
              _buildNavItem(1, 'Items', Icons.inventory_2_outlined),
              const SizedBox(width: 48), // The space for the FAB
              _buildNavItem(2, 'Alerts', Icons.warning_outlined),
              _buildNavItem(3, 'Menu', Icons.menu),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildNavItem(int index, String label, IconData icon) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryColor.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 20,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmailVerificationBanner extends StatefulWidget {
  @override
  State<_EmailVerificationBanner> createState() => _EmailVerificationBannerState();
}

class _EmailVerificationBannerState extends State<_EmailVerificationBanner> {
  bool _sending = false;
  bool _sent = false;

  Future<void> _sendVerificationEmail() async {
    final user = FirebaseService.currentUser;
    if (user == null || _sending) return;
    setState(() => _sending = true);
    try {
      await user.sendEmailVerification();
      if (mounted) {
        setState(() { _sending = false; _sent = true; });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification email sent to ${user.email}'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send: $e'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.warningColor.withOpacity(0.15),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.mark_email_unread_outlined, color: AppTheme.warningColor, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _sent ? 'Verification email sent. Check your inbox.' : 'Verify your email to secure your account.',
                  style: TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                ),
              ),
              TextButton(
                onPressed: _sending ? null : _sendVerificationEmail,
                child: _sending
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_sent ? 'Resend' : 'Send link'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
