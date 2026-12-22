import 'package:flutter/material.dart';
import 'package:lelequ/data/datasources/dummy_orders_store.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/home/screens/employee_dashboard_page.dart';
import 'package:lelequ/features/harvest/screens/employee_harvest_page.dart';
import 'package:lelequ/features/ponds/screens/employee_ponds_monitoring_page.dart';
import 'package:lelequ/features/ponds/screens/pond_list_page.dart';
import 'package:lelequ/features/orders/orders_page.dart';
import 'package:lelequ/features/profile/screens/profile_page.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/widgets/lelequ_logo.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';
import 'package:lelequ/features/monitoring/widgets/monitoring_form_sheet.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/core/routes/role_guard.dart';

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
  int _employeePondsSubTab = 0;
  String? _employeeMonitoringPondId;
  int _employeeHarvestSubTab = 0;
  late final PondMonitoringController _pondController;

  @override
  void initState() {
    super.initState();
    _pondController = PondMonitoringController();
    _pondController.syncFromApi();
    DummyOrdersStore.instance.syncFromApi(
      includeAdminReports: widget.currentUser.role == UserRole.manager,
    );
  }

  @override
  void dispose() {
    _pondController.dispose();
    super.dispose();
  }

  void _navigateTo(
    AppRouteId targetRoute, {
    int? employeePondsTab,
    String? monitoringPondId,
    int? harvestTab,
  }) {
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
      if (employeePondsTab != null) {
        _employeePondsSubTab = employeePondsTab;
      } else if (targetRoute == AppRouteId.ponds) {
        _employeePondsSubTab = 0;
      }
      if (monitoringPondId != null) {
        _employeeMonitoringPondId = monitoringPondId;
      }
      if (harvestTab != null) {
        _employeeHarvestSubTab = harvestTab;
      } else if (targetRoute == AppRouteId.harvest) {
        _employeeHarvestSubTab = 0;
      }
      _currentRoute = targetRoute;
    });

    if (targetRoute == AppRouteId.orders) {
      DummyOrdersStore.instance.syncFromApi(
        includeAdminReports: widget.currentUser.role == UserRole.manager,
      );
    }
  }

  void _openMonitoringForPond(String pondId) {
    _navigateTo(
      AppRouteId.ponds,
      employeePondsTab: 1,
      monitoringPondId: pondId,
    );
  }

  Widget _buildPageForRoute(AppRouteId routeId) {
    final isManager = widget.currentUser.role == UserRole.manager;

    switch (routeId) {
      case AppRouteId.dashboard:
        return EmployeeDashboardPage(
          user: widget.currentUser,
          controller: _pondController,
          onNavigate: _navigateTo,
          onOpenMonitoringForm: () =>
              _navigateTo(AppRouteId.ponds, employeePondsTab: 1),
          onOpenMonitoringHistory: () =>
              _navigateTo(AppRouteId.ponds, employeePondsTab: 2),
          onOpenMonitoringForPond: _openMonitoringForPond,
          onOpenHarvestStatus: () =>
              _navigateTo(AppRouteId.harvest, harvestTab: 1),
        );
      case AppRouteId.ponds:
        return isManager
            ? PondListPage(
                currentUser: widget.currentUser,
                controller: _pondController,
              )
            : EmployeePondsMonitoringPage(
                currentUser: widget.currentUser,
                controller: _pondController,
                initialTabIndex: _employeePondsSubTab,
                initialPondId: _employeeMonitoringPondId,
                onOpenHarvestStatus: () =>
                    _navigateTo(AppRouteId.harvest, harvestTab: 1),
              );
      case AppRouteId.harvest:
        return EmployeeHarvestPage(
          currentUser: widget.currentUser,
          controller: _pondController,
          initialTabIndex: _employeeHarvestSubTab,
          onOpenMonitoringForPond: _openMonitoringForPond,
        );
      case AppRouteId.orders:
        return isManager
            ? RoleProtectedPage(
                currentRole: widget.currentUser.role,
                routeId: routeId,
                onReturnHome: () => _navigateTo(AppRouteId.dashboard),
                child: const SizedBox.shrink(),
              )
            : const OrdersPage(isEmployee: true);
      case AppRouteId.stock:
      case AppRouteId.more:
        return RoleProtectedPage(
          currentRole: widget.currentUser.role,
          routeId: routeId,
          onReturnHome: () => _navigateTo(AppRouteId.dashboard),
          child: const SizedBox.shrink(),
        );
      case AppRouteId.profile:
        return ProfilePage(
          user: widget.currentUser,
          controller: _pondController,
          onLogout: widget.onLogout,
          onOpenMonitoringForPond: _openMonitoringForPond,
          onOpenHarvestStatus: () =>
              _navigateTo(AppRouteId.harvest, harvestTab: 1),
        );
    }
  }

  LeleQuIconType _employeeIconFor(AppRouteId routeId) {
    switch (routeId) {
      case AppRouteId.dashboard:
        return LeleQuIconType.home;
      case AppRouteId.ponds:
        return LeleQuIconType.pond;
      case AppRouteId.harvest:
        return LeleQuIconType.harvest;
      case AppRouteId.profile:
        return LeleQuIconType.profile;
      default:
        return LeleQuIconType.home;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isManager = widget.currentUser.role == UserRole.manager;
    final destinations =
        RoleGuard.destinationsForRole(widget.currentUser.role);
    final selectedIndex = destinations.indexWhere((d) => d.id == _currentRoute);
    final safeIndex = selectedIndex >= 0 ? selectedIndex : 0;

    return Scaffold(
      backgroundColor: AppColors.softGreenBackground,
      appBar: isManager
          ? AppBar(
              titleSpacing: 16,
              title: const LeleQuLogo(size: 32),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: AppColors.borderSoft),
              ),
              actions: [
                if (_currentRoute == AppRouteId.ponds)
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
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            if (!isManager)
              ListenableBuilder(
                listenable: DummyOrdersStore.instance,
                builder: (context, _) {
                  final newCount = DummyOrdersStore.instance.newOrdersCount;
                  if (newCount == 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Material(
                      color: const Color(0xFFFEF08A),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          _navigateTo(AppRouteId.orders);
                          DummyOrdersStore.instance.markAllSeen();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFF59E0B),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF59E0B),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_active_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$newCount Pesanan Baru Masuk!',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF78350F),
                                      ),
                                    ),
                                    const Text(
                                      'Dari WhatsApp (dicatat Admin) · Ketuk untuk lihat',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF92400E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: Color(0xFF92400E),
                                ),
                                onPressed: () =>
                                    DummyOrdersStore.instance.markAllSeen(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            Expanded(
              child: RoleProtectedPage(
                currentRole: widget.currentUser.role,
                routeId: _currentRoute,
                onReturnHome: () => _navigateTo(AppRouteId.dashboard),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.025),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey('${_currentRoute.name}-${isManager ? 'm' : 'e'}'),
                    child: _buildPageForRoute(_currentRoute),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([_pondController, DummyOrdersStore.instance]),
        builder: (context, _) {
          final pendingHarvestCount = !isManager
              ? _pondController.pendingHarvestsFor(widget.currentUser).length
              : 0;
          final newOrderCount =
              !isManager ? DummyOrdersStore.instance.newOrdersCount : 0;

          if (isManager) {
            return Container(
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
            );
          }

          // Exact Prototype 4-Tab Employee Bottom Navigation Bar
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.borderSoft)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0D064E3B),
                  blurRadius: 16,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Row(
                  children: List.generate(destinations.length, (index) {
                    final item = destinations[index];
                    final isSelected = index == safeIndex;
                    final showHarvestBadge =
                        item.id == AppRouteId.harvest && pendingHarvestCount > 0;
                    final showOrderBadge =
                        item.id == AppRouteId.orders && newOrderCount > 0;
                    final showBadge = showHarvestBadge || showOrderBadge;
                    final badgeCount =
                        showOrderBadge ? newOrderCount : pendingHarvestCount;
                    return Expanded(
                      child: LeleQuTapScale(
                        pressedScale: 0.92,
                        onTap: () => _navigateTo(item.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutCubic,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.mintSurface
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: item.id == AppRouteId.orders
                                        ? Icon(
                                            isSelected
                                                ? item.selectedIcon
                                                : item.icon,
                                            size: 20,
                                            color: isSelected
                                                ? AppColors.primaryDarkGreen
                                                : AppColors.textSecondary,
                                          )
                                        : LeleQuIcon(
                                            _employeeIconFor(item.id),
                                            size: 20,
                                            color: isSelected
                                                ? AppColors.primaryDarkGreen
                                                : AppColors.textSecondary,
                                            strokeWidth: isSelected ? 2.2 : 1.9,
                                          ),
                                  ),
                                  if (showBadge)
                                    Positioned(
                                      top: -2,
                                      right: 4,
                                      child: Container(
                                        width: 17,
                                        height: 17,
                                        decoration: const BoxDecoration(
                                          color: AppColors.warningAccent,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '$badgeCount',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primaryDarkGreen
                                      : AppColors.textSecondary,
                                ),
                                child: Text(item.label),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
