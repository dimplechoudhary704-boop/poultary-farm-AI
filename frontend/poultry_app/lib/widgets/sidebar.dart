import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const menuItems = [
      ('Dashboard', Icons.grid_view_rounded),
      ('Flock Health', Icons.favorite_outline_rounded),
      ('Chicken Batches', Icons.grass_rounded),
      ('Production', Icons.egg_alt_outlined),
      ('Feed Monitor', Icons.grass_rounded),
      ('AI Insights', Icons.auto_awesome_rounded),
      ('Reports', Icons.bar_chart_rounded),
      ('Settings', Icons.settings_outlined),
      ('Logout', Icons.logout_rounded),
    ];

    return ColoredBox(
      color: AppColors.primaryGreen,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SidebarBrand(),
              const SizedBox(height: 42),
              const Padding(
                padding: EdgeInsets.only(left: 12, bottom: 10),
                child: Text(
                  'MAIN MENU',
                  style: TextStyle(
                    color: Color(0xFF7FA495),
                    fontSize: 10,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
              ...List.generate(menuItems.length, (index) {
                final isSelected = selectedIndex == index;
                final item = menuItems[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    onTap: () => onSelected(index),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF276F52)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.$2,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFA4BEB4),
                            size: 19,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            item.$1,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFFC0D0CA),
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.secondaryGreen,
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(Icons.egg_alt_rounded, color: Colors.white, size: 24),
          ),
        ),
        SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'POULTRY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
              ),
            ),
            Text(
              'FARM',
              style: TextStyle(
                color: Color(0xFF8DB59F),
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
