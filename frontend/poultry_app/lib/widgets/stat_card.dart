import 'package:flutter/material.dart';

import '../data/dashboard_dummy_data.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';
import '../theme/app_colors.dart';

class StatsSection extends StatefulWidget {
  const StatsSection({super.key});

  @override
  State<StatsSection> createState() => _StatsSectionState();
}

class _StatsSectionState extends State<StatsSection> {
  late final Future<DashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = DashboardService.fetchDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;
    return FutureBuilder<DashboardData>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            height: 210,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryGreen,
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Text(
                  'Unable to load dashboard data.',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        final data = snapshot.requireData;
        final stats = [
          StatData(
            title: 'Total Birds',
            value: data.totalBirds.toString(),
            change: '0%',
            icon: Icons.pets_rounded,
            iconColor: AppColors.positive,
            iconBackground: const Color(0xFFE0F2E8),
          ),
          StatData(
            title: 'Eggs Today',
            value: data.eggsToday.toString(),
            change: '0%',
            icon: Icons.egg_alt_rounded,
            iconColor: AppColors.warning,
            iconBackground: const Color(0xFFFFF1D6),
          ),
          StatData(
            title: 'Feed Stock',
            value: data.feedStock,
            change: '0%',
            icon: Icons.grass_rounded,
            iconColor: const Color(0xFF6D913F),
            iconBackground: const Color(0xFFE5F0D3),
          ),
          StatData(
            title: 'Farm Revenue',
            value: data.revenue,
            change: '0%',
            icon: Icons.trending_up_rounded,
            iconColor: const Color(0xFF3977A4),
            iconBackground: const Color(0xFFE1EDF7),
          ),
        ];

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isDesktop ? 4 : 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: isDesktop ? 1.42 : 1.35,
          children: stats.map((stat) => StatCard(data: stat)).toList(),
        );
      },
    );
  }
}

class StatCard extends StatefulWidget {
  const StatCard({required this.data, super.key});

  final StatData data;

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isPositive = widget.data.change.startsWith('+');
    final isNeutral = widget.data.change == '0%';
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: _hovered ? AppColors.softGreen : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGreen.withValues(
                alpha: _hovered ? .13 : .05,
              ),
              blurRadius: _hovered ? 20 : 11,
              offset: Offset(0, _hovered ? 10 : 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: widget.data.iconBackground,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    widget.data.icon,
                    color: widget.data.iconColor,
                    size: 20,
                  ),
                ),
                Text(
                  widget.data.change,
                  style: TextStyle(
                    color: isNeutral
                        ? AppColors.mutedText
                        : isPositive
                        ? AppColors.positive
                        : AppColors.danger,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.data.value,
                    style: const TextStyle(
                      color: AppColors.primaryGreen,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.data.title,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
