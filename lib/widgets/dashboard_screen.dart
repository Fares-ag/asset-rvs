import 'package:flutter/material.dart';
import 'package:inventory_clean/models/item_model.dart';
import 'package:inventory_clean/models/history_entry_model.dart';
import 'package:inventory_clean/models/issue_model.dart';
import 'package:inventory_clean/config/app_theme.dart';
import 'package:inventory_clean/widgets/common/stat_card.dart';
import 'package:inventory_clean/widgets/common/history_entry_card.dart';
import 'package:inventory_clean/widgets/common/issue_card.dart';
import 'package:inventory_clean/widgets/common/section_header.dart';

/// Dashboard screen that provides a high-level overview of inventory statistics
class DashboardScreen extends StatelessWidget {
  final List<ItemModel> allItems;
  final List<HistoryEntry> recentHistory;
  final List<Issue> openIssues;
  final VoidCallback onNavigateToItems;
  final Future<void> Function()? onRefresh;

  const DashboardScreen({
    super.key,
    required this.allItems,
    required this.recentHistory,
    required this.openIssues,
    required this.onNavigateToItems,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate dashboard metrics
    final int totalItems = allItems.length;
    final int taggedItems = allItems.where((item) => item.isTagged).length;
    final int writtenOffItems =
        allItems.where((item) => item.isWrittenOff).length;
    final int issueCount = openIssues.length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
          child: const Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh ?? () async {},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stat Cards
                Row(
                  children: [
                    StatCard(
                    title: 'Total Items',
                    value: totalItems.toString(),
                    icon: Icons.inventory_2,
                    gradient: AppTheme.primaryGradient,
                  ),
                  const SizedBox(width: 16),
                  StatCard(
                    title: 'Tagged Items',
                    value: taggedItems.toString(),
                    icon: Icons.label,
                    gradient: AppTheme.accentGradient,
                  ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    StatCard(
                    title: 'Open Issues',
                    value: issueCount.toString(),
                    icon: Icons.warning,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.errorColor,
                        AppTheme.errorColor.withOpacity(0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  const SizedBox(width: 16),
                  StatCard(
                    title: 'Written Off',
                    value: writtenOffItems.toString(),
                    icon: Icons.delete_forever,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.textTertiary,
                        AppTheme.textTertiary.withOpacity(0.8)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  ],
                ),
                const SizedBox(height: 40),
                // Recent Activity
                const SectionHeader(title: 'Recent Activity'),
                const SizedBox(height: 20),
                if (recentHistory.isEmpty)
                  _EmptyStateCard(
                    icon: Icons.history,
                    message: 'No recent activity yet.',
                    actionLabel: allItems.isEmpty ? 'Add your first item' : null,
                    onAction: onNavigateToItems,
                  )
                else
                  Column(
                    children: recentHistory
                        .take(3)
                        .map((entry) => HistoryEntryCard(entry: entry))
                        .toList(),
                  ),
                const SizedBox(height: 40),
                // Open Issues
                const SectionHeader(title: 'Open Issues'),
                const SizedBox(height: 20),
                if (openIssues.isEmpty)
                  _EmptyStateCard(
                    icon: Icons.check_circle_outline,
                    message: 'No open issues.',
                  )
                else
                  Column(
                    children: openIssues
                        .map((issue) => IssueCard(issue: issue))
                        .toList(),
                  ),
                if (allItems.isEmpty) ...[
                  const SizedBox(height: 32),
                  _EmptyStateCard(
                    icon: Icons.inventory_2_outlined,
                    message: 'Get started by adding your first item.',
                    actionLabel: 'Add item',
                    onAction: onNavigateToItems,
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyStateCard({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppTheme.textTertiary),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add, size: 20),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
