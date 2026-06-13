import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DashboardTopBar extends StatelessWidget {
  const DashboardTopBar({
    required this.showMenuButton,
    required this.title,
    required this.onSearchTap,
    required this.onNotificationsTap,
    required this.onProfileTap,
    this.showUserProfile = true,
    this.profileLabel = 'U',
    super.key,
  });

  final bool showMenuButton;
  final String title;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;
  final bool showUserProfile;
  final String profileLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (showMenuButton)
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded),
              ),
            ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Live Farm Dashboard',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.mutedText, fontSize: 11),
                ),
              ],
            ),
          ),
          const Spacer(),
          _HeaderIcon(
            icon: Icons.search_rounded,
            label: 'Search',
            onTap: onSearchTap,
          ),
          const SizedBox(width: 8),
          _HeaderIcon(
            icon: Icons.notifications_none_rounded,
            label: 'Notifications',
            onTap: onNotificationsTap,
          ),
          if (showUserProfile) ...[
            const SizedBox(width: 8),
            Material(
              color: AppColors.softGreen,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Profile',
                onPressed: onProfileTap,
                icon: Text(
                  profileLabel,
                  style: const TextStyle(
                    color: AppColors.secondaryGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 230,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        image: const DecorationImage(
          image: AssetImage('assets/images/poultry-bg.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xE60B3D2E), Color(0xA60B3D2E), Colors.transparent],
            stops: [0, .58, 1],
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HealthyBadge(),
            SizedBox(height: 16),
            Text(
              'Good Morning.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 31,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 9),
            Text(
              "Here's your Poultry Farm overview today.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: AppColors.iconBackground,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: AppColors.primaryGreen, size: 20),
          ),
        ),
      ),
    );
  }
}

class _HealthyBadge extends StatelessWidget {
  const _HealthyBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white24),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: Color(0xFF79D399), size: 8),
          SizedBox(width: 7),
          Text(
            'ALL SYSTEMS HEALTHY',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: .7,
            ),
          ),
        ],
      ),
    );
  }
}
