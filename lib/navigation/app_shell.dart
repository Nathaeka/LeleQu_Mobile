import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/lelequ_logo.dart';
import '../models/user_model.dart';
import '../features/dashboard/employee_dashboard_page.dart';
import '../features/dashboard/manager_dashboard_page.dart';
import '../features/more/more_menu_page.dart';
import '../features/orders/orders_page.dart';
import '../features/ponds/monitoring_form_sheet.dart';
import '../features/ponds/pond_list_page.dart';
import '../features/ponds/pond_state.dart';
import '../features/profile/profile_page.dart';
import '../features/stock/stock_page.dart';
import 'role_guard.dart';

class AppShell extends StatefulWidget {
  final UserModel currentUser;
  final VoidCallback onLogout;

  const AppShell({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppRouteId _currentRoute = AppRouteId.dashboard;
  late final PondMonitoringController _pondController;

  @override
  void initState() {
    super.initState();
    _pondController = PondMonitoringController();
  }

  @override
  void dispose() {
    _pondController.dispose();
    super.dispose();
  }

  void _navigateTo(AppRouteId targetRoute) {
    if (!RoleGuard.canAccess(widget.currentUser.role, targetRoute)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akses ditolak: Halaman ini khusus untuk Admin / Manager.',
          ),
          backgroundColor: AppColors.errorText,
        ),
      );
      setState(() {
        _currentRoute = AppRouteId.dashboard;
      });
      return;
    }

    setState(() {
      _currentRoute = targetRoute;
    });
  }

  Widget _buildPageForRoute(AppRouteId routeId) {
    switch (routeId) {
      case AppRouteId.dashboard:
        return widget.currentUser.role == UserRole.manager
            ? ManagerDashboardPage(
                user: widget.currentUser,
                controller: _pondController,
                onNavigate: _navigateTo,
              )
            : EmployeeDashboardPage(
                user: widget.currentUser,
                controller: _pondController,
                onNavigate: _navigateTo,
              );
      case AppRouteId.ponds:
        return PondListPage(
          currentUser: widget.currentUser,
          controller: _pondController,
        );
      case AppRouteId.monitoring:
        return PondListPage(
          currentUser: widget.currentUser,
          controller: _pondController,
        );
      case AppRouteId.stock:
        return RoleProtectedPage(
          currentRole: widget.currentUser.role,
          routeId: AppRouteId.stock,
          onReturnHome: () => _navigateTo(AppRouteId.dashboard),
          child: StockPage(
            currentUser: widget.currentUser,
            controller: _pondController,
          ),
        );
      case AppRouteId.orders:
        return RoleProtectedPage(
          currentRole: widget.currentUser.role,
          routeId: AppRouteId.orders,
          onReturnHome: () => _navigateTo(AppRouteId.dashboard),
          child: OrdersPage(
            currentUser: widget.currentUser,
            controller: _pondController,
          ),
        );
      case AppRouteId.more:
        return RoleProtectedPage(
          currentRole: widget.currentUser.role,
          routeId: AppRouteId.more,
          onReturnHome: () => _navigateTo(AppRouteId.dashboard),
          child: MoreMenuPage(
            user: widget.currentUser,
            controller: _pondController,
            onLogout: widget.onLogout,
          ),
        );
      case AppRouteId.profile:
        return ProfilePage(
          user: widget.currentUser,
          onLogout: widget.onLogout,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations =
        RoleGuard.destinationsForRole(widget.currentUser.role);

    final selectedIndex = destinations.indexWhere((d) => d.id == _currentRoute);
    final safeIndex = selectedIndex >= 0 ? selectedIndex : 0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const LeleQuLogo(size: 32),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.borderSoft),
        ),
        actions: [
          if (_currentRoute == AppRouteId.monitoring)
            IconButton(
              tooltip: 'Tambah Monitoring',
              onPressed: () {
                showMonitoringFormSheet(
                  context: context,
                  currentUser: widget.currentUser,
                  controller: _pondController,
                );
              },
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.primaryDarkGreen,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(
                Icons.logout_rounded,
                size: 18,
                color: AppColors.primaryDarkGreen,
              ),
              label: const Text(
                'Keluar',
                style: TextStyle(
                  color: AppColors.primaryDarkGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RoleProtectedPage(
          currentRole: widget.currentUser.role,
          routeId: _currentRoute,
          onReturnHome: () => _navigateTo(AppRouteId.dashboard),
          child: _buildPageForRoute(_currentRoute),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.borderSoft)),
        ),
        child: NavigationBar(
          selectedIndex: safeIndex,
          onDestinationSelected: (index) {
            _navigateTo(destinations[index].id);
          },
          destinations: destinations
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(
                    item.selectedIcon,
                    color: AppColors.primaryDarkGreen,
                  ),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
