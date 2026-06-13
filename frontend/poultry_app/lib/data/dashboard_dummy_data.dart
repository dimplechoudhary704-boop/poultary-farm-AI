import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StatData {
  const StatData({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String title;
  final String value;
  final String change;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
}

class ActivityData {
  const ActivityData({
    required this.title,
    required this.time,
    required this.icon,
  });

  final String title;
  final String time;
  final IconData icon;
}

abstract final class DashboardDummyData {
  static const birdCount = '12480';
  static const eggCount = '8642';
  static const feedStock = '2.8 Ton';
  static const revenue = '\$12420';

  static const stats = [
    StatData(
      title: 'Total Birds',
      value: birdCount,
      change: '+3%',
      icon: Icons.pets_rounded,
      iconColor: AppColors.positive,
      iconBackground: Color(0xFFE0F2E8),
    ),
    StatData(
      title: 'Eggs Today',
      value: eggCount,
      change: '+5%',
      icon: Icons.egg_alt_rounded,
      iconColor: AppColors.warning,
      iconBackground: Color(0xFFFFF1D6),
    ),
    StatData(
      title: 'Feed Stock',
      value: feedStock,
      change: '-1%',
      icon: Icons.grass_rounded,
      iconColor: Color(0xFF6D913F),
      iconBackground: Color(0xFFE5F0D3),
    ),
    StatData(
      title: 'Farm Revenue',
      value: revenue,
      change: '+8%',
      icon: Icons.trending_up_rounded,
      iconColor: Color(0xFF3977A4),
      iconBackground: Color(0xFFE1EDF7),
    ),
  ];

  static const chartDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const eggProduction = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];

  static const aiHealthScore = 88;
  static const aiInsights = [
    'Flock temperature is stable',
    'No disease indicators detected',
  ];

  static const recentActivities = <ActivityData>[
    ActivityData(
      title: 'Morning egg collection completed',
      time: '2h ago',
      icon: Icons.egg_alt_rounded,
    ),
    ActivityData(
      title: 'Feed restocked in Barn 3',
      time: '4h ago',
      icon: Icons.grass_rounded,
    ),
    ActivityData(
      title: 'Health check passed for flock A',
      time: '6h ago',
      icon: Icons.favorite_outline_rounded,
    ),
  ];

  static const pageSummaries = [
    (
      'Flock Health',
      '98% healthy',
      'Flock condition is stable and live health monitoring is active.',
      Icons.favorite_outline_rounded,
    ),
    (
      'Production',
      '0 eggs',
      'Daily and weekly production records are empty.',
      Icons.egg_alt_outlined,
    ),
    (
      'Feed Monitor',
      '0 kg',
      'Feed inventory and usage data are pending.',
      Icons.grass_rounded,
    ),
    (
      'AI Insights',
      '0%',
      'AI model insights will activate after live data arrives.',
      Icons.auto_awesome_rounded,
    ),
    (
      'Reports',
      '0 reports',
      'No generated reports yet.',
      Icons.bar_chart_rounded,
    ),
    (
      'Settings',
      'Farm Setup',
      'Configure farm profile and app preferences.',
      Icons.settings_outlined,
    ),
    (
      'Logout',
      'Ready',
      'Logout action placeholder is connected for auth integration.',
      Icons.logout_rounded,
    ),
  ];
}
