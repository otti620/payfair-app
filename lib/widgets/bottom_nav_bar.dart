import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../utils/haptics.dart';

class PayfairBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const PayfairBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.qr_code_scanner_rounded, label: 'Scan'),
    _NavItem(icon: Icons.send_rounded, label: 'Send'),
    _NavItem(icon: Icons.receipt_long_rounded, label: 'Bills'),
    _NavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated.withOpacity(0.95),
          borderRadius: BorderRadius.circular(36),
          border: Border.all(
            color: AppColors.primaryCyan.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: AppColors.primaryCyan.withOpacity(0.06),
              blurRadius: 20,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (i) {
            final isActive = i == currentIndex;
            return GestureDetector(
              onTap: () {
                HapticsHelper.selection();
                onTap(i);
              },
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 64,
                height: 72,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 44,
                      height: 36,
                      decoration: isActive
                          ? BoxDecoration(
                              color: AppColors.primaryCyan.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryCyan.withOpacity(
                                    0.25,
                                  ),
                                  blurRadius: 12,
                                  spreadRadius: 0,
                                ),
                              ],
                            )
                          : null,
                      child: Icon(
                        _items[i].icon,
                        color: isActive
                            ? AppColors.primaryCyan
                            : AppColors.textHint,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isActive
                            ? AppColors.primaryCyan
                            : AppColors.textHint,
                      ),
                      child: Text(_items[i].label),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ).animate().slideY(begin: 1, duration: 500.ms, curve: Curves.easeOut),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
