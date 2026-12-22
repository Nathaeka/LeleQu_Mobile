import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/auth/models/user_model.dart';

enum AppRouteId {
  dashboard,
  ponds,
  harvest,
  stock,
  orders,
  more,
  profile,
}

class NavDestinationItem {
  final AppRouteId id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final List<UserRole> allowedRoles;

  const NavDestinationItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.allowedRoles,
  });
}

class RoleGuard {
  RoleGuard._();

  static const List<NavDestinationItem> managerDestinations = [
    NavDestinationItem(
      id: AppRouteId.dashboard,
      label: 'Beranda',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      allowedRoles: [UserRole.manager],
    ),
    NavDestinationItem(
      id: AppRouteId.ponds,
      label: 'Kolam',
      icon: Icons.water_outlined,
      selectedIcon: Icons.water_rounded,
      allowedRoles: [UserRole.manager],
    ),
    NavDestinationItem(
      id: AppRouteId.stock,
      label: 'Stok',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
      allowedRoles: [UserRole.manager],
    ),
    NavDestinationItem(
      id: AppRouteId.orders,
      label: 'Pesanan',
      icon: Icons.shopping_bag_outlined,
      selectedIcon: Icons.shopping_bag_rounded,
      allowedRoles: [UserRole.manager],
    ),
    NavDestinationItem(
      id: AppRouteId.more,
      label: 'Lainnya',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
      allowedRoles: [UserRole.manager],
    ),
  ];

  static const List<NavDestinationItem> employeeDestinations = [
    NavDestinationItem(
      id: AppRouteId.dashboard,
      label: 'Beranda',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      allowedRoles: [UserRole.employee],
    ),
    NavDestinationItem(
      id: AppRouteId.ponds,
      label: 'Kolam',
      icon: Icons.water_outlined,
      selectedIcon: Icons.water_rounded,
      allowedRoles: [UserRole.employee],
    ),
    NavDestinationItem(
      id: AppRouteId.harvest,
      label: 'Panen',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
      allowedRoles: [UserRole.employee],
    ),
    NavDestinationItem(
      id: AppRouteId.orders,
      label: 'Pesanan',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
      allowedRoles: [UserRole.employee],
    ),
    NavDestinationItem(
      id: AppRouteId.profile,
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      allowedRoles: [UserRole.employee],
    ),
  ];

  static List<NavDestinationItem> destinationsForRole(UserRole role) {
    return role == UserRole.manager ? managerDestinations : employeeDestinations;
  }

  static bool canAccess(UserRole role, AppRouteId routeId) {
    if (role == UserRole.manager) {
      return routeId == AppRouteId.dashboard ||
          routeId == AppRouteId.ponds ||
          routeId == AppRouteId.stock ||
          routeId == AppRouteId.orders ||
          routeId == AppRouteId.more ||
          routeId == AppRouteId.profile;
    }
    return routeId == AppRouteId.dashboard ||
        routeId == AppRouteId.ponds ||
        routeId == AppRouteId.harvest ||
        routeId == AppRouteId.orders ||
        routeId == AppRouteId.profile;
  }
}

class RoleProtectedPage extends StatelessWidget {
  final UserRole currentRole;
  final AppRouteId routeId;
  final Widget child;
  final VoidCallback onReturnHome;

  const RoleProtectedPage({
    super.key,
    required this.currentRole,
    required this.routeId,
    required this.child,
    required this.onReturnHome,
  });

  @override
  Widget build(BuildContext context) {
    if (RoleGuard.canAccess(currentRole, routeId)) {
      return child;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.errorBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.errorText,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Akses Dibatasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Halaman ini khusus untuk Admin / Manager dan tidak dapat diakses dengan akun Pegawai.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onReturnHome,
                child: const Text('Kembali ke Beranda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
