import 'package:flutter/material.dart';
import '../data/dashboard_dummy_data.dart';
import '../screens/chicken_batches_screen.dart';
import '../screens/feed_monitor_screen.dart';
import '../screens/production_screen.dart';
import '../screens/ai_insights_screen.dart';
import '../screens/reports_screen.dart';
import '../theme/app_colors.dart';
import 'ai_insight_card.dart';
import 'dashboard_header.dart';
import 'prediction_card.dart';
import 'production_chart.dart';
import 'quick_actions.dart';
import 'recent_activity.dart';
import 'stat_card.dart';

class DashboardPageContent extends StatelessWidget {
  const DashboardPageContent({
    required this.selectedIndex,
    required this.isDesktop,
    super.key,
  });

  final int selectedIndex;
  final bool isDesktop;

  static const titles = [
    'Farm Overview',
    'Flock Health',
    'Chicken Batches',
    'Production',
    'Feed Monitor',
    'AI Insights',
    'Reports',
    'Settings',
    'Logout',
  ];

  @override
  Widget build(BuildContext context) {
    return switch (selectedIndex) {
      0 => _DashboardOverview(isDesktop: isDesktop),
      1 => const _FeaturePage(index: 0),
      2 => const _ChickenBatchesPage(),
      3 => const _ProductionPage(),
      4 => const _FeedMonitorPage(),
      5 => const _AiInsightsPage(),
      6 => const _ReportsPage(),
      7 => const _SettingsPage(),
      8 => const _LogoutPage(),
      _ => _DashboardOverview(isDesktop: isDesktop),
    };
  }
}

class _DashboardOverview extends StatelessWidget {
  const _DashboardOverview({required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const DashboardHeader(),
        const SizedBox(height: 22),
        const StatsSection(),
        const SizedBox(height: 22),
        if (isDesktop)
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: ProductionChart()),
              SizedBox(width: 20),
              Expanded(flex: 4, child: AiInsightCard()),
            ],
          )
        else
          const Column(
            children: [
              ProductionChart(),
              SizedBox(height: 20),
              AiInsightCard(),
            ],
          ),
        const SizedBox(height: 22),
        if (isDesktop)
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: QuickActions()),
              SizedBox(width: 20),
              Expanded(flex: 4, child: RecentActivity()),
            ],
          )
        else
          const Column(
            children: [QuickActions(), SizedBox(height: 20), RecentActivity()],
          ),
        const SizedBox(height: 22),
        const PredictionCard(),
      ],
    );
  }
}

class _FeaturePage extends StatelessWidget {
  const _FeaturePage({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final item = DashboardDummyData.pageSummaries[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PageHero(
          title: item.$1,
          value: item.$2,
          description: item.$3,
          icon: item.$4,
        ),
        const SizedBox(height: 20),
        _ZeroStatePanel(
          title: '${item.$1} Records',
          message:
              'No live ${item.$1.toLowerCase()} data found. This page is ready for backend integration.',
          icon: item.$4,
        ),
      ],
    );
  }
}

class _ProductionPage extends StatelessWidget {
  const _ProductionPage();

  @override
  Widget build(BuildContext context) {
    return const ProductionScreen();
  }
}

class _FeedMonitorPage extends StatelessWidget {
  const _FeedMonitorPage();

  @override
  Widget build(BuildContext context) {
    return const FeedMonitorScreen();
  }
}

class _AiInsightsPage extends StatelessWidget {
  const _AiInsightsPage();

  @override
  Widget build(BuildContext context) {
    return const AiInsightsScreen();
  }
}

class _ReportsPage extends StatelessWidget {
  const _ReportsPage();

  @override
  Widget build(BuildContext context) {
    return const ReportsScreen();
  }
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PageHero(
          title: 'Settings',
          value: 'Farm Setup',
          description:
              'Public app settings are ready. Admin-only controls stay hidden until an admin login is verified.',
          icon: Icons.settings_outlined,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: const [
            _AdminTile(
              title: 'Farm Profile',
              subtitle: 'Poultry Farm name and location',
              icon: Icons.storefront_outlined,
            ),
            _AdminTile(
              title: 'Display Preferences',
              subtitle: 'Language, units, and app appearance',
              icon: Icons.tune_rounded,
            ),
            _AdminTile(
              title: 'Admin Access',
              subtitle: 'Hidden until admin user ID is active',
              icon: Icons.lock_outline_rounded,
            ),
          ],
        ),
      ],
    );
  }
}

class _LogoutPage extends StatelessWidget {
  const _LogoutPage();

  @override
  Widget build(BuildContext context) {
    return const _ZeroStatePanel(
      title: 'Logout Connected',
      message:
          'Logout menu is active. Auth logout action can be connected when backend/login is ready.',
      icon: Icons.logout_rounded,
    );
  }
}

class _ChickenBatchesPage extends StatelessWidget {
  const _ChickenBatchesPage();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _PageHero(
          title: 'Chicken Batches',
          value: 'Manage stock',
          description:
              'View, add, edit, and delete chicken batches for production planning.',
          icon: Icons.grass_rounded,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChickenBatchesScreen()),
              );
            },
            icon: const Icon(Icons.manage_accounts_rounded),
            label: const Text('Open Chicken Batch Manager'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}

class _PageHero extends StatelessWidget {
  const _PageHero({
    required this.title,
    required this.value,
    required this.description,
    required this.icon,
  });

  final String title;
  final String value;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 27),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFFD1E2DA),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ZeroStatePanel extends StatelessWidget {
  const _ZeroStatePanel({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.secondaryGreen, size: 38),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.softGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.secondaryGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
