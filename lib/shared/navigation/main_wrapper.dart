import 'package:flutter/material.dart';
import '../../core/theme/apptheme.dart'; // Disesuaikan dengan nama filemu: apptheme.dart
import '../widgets/lelequ_app_bar.dart';
import '../widgets/empty_feature_placeholder.dart';

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;

  // Menggunakan Record Dart 3 (String, IconData) agar type-safe dan bebas error dynamic
  final List<({String label, IconData icon})> _navItems = const [
    (label: 'Beranda', icon: Icons.grid_view_rounded),
    (label: 'Stok', icon: Icons.inventory_2_outlined),
    (label: 'Pesanan', icon: Icons.assignment_outlined),
    (label: 'Pendapatan', icon: Icons.account_balance_wallet_outlined),
    (label: 'Riwayat', icon: Icons.history_rounded),
  ];

  final List<Widget> _pages = const [
    EmptyFeaturePlaceholder(key: ValueKey('beranda'), pageName: 'Beranda'),
    EmptyFeaturePlaceholder(key: ValueKey('stok'), pageName: 'Stok'),
    EmptyFeaturePlaceholder(key: ValueKey('pesanan'), pageName: 'Pesanan'),
    EmptyFeaturePlaceholder(key: ValueKey('pendapatan'), pageName: 'Pendapatan'),
    EmptyFeaturePlaceholder(key: ValueKey('riwayat'), pageName: 'Riwayat'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const LeleQuAppBar(),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.0, 0.03),
            end: Offset.zero,
          ).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final isSelected = _currentIndex == index;
                final item = _navItems[index];

                return GestureDetector(
                  onTap: () {
                    if (_currentIndex != index) {
                      setState(() => _currentIndex = index);
                    }
                  },
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryLight.withValues(alpha: 0.45)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedScale(
                          scale: isSelected ? 1.08 : 1.0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            item.icon,
                            size: 22,
                            color: isSelected ? AppTheme.primaryDark : AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? AppTheme.primaryDark : AppTheme.textMuted,
                          ),
                          child: Text(item.label),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}