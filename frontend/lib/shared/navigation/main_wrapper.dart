import 'package:flutter/material.dart';

import '../../data/datasources/dummy_orders_store.dart';
import '../../features/dashboard/dashboard.dart';
import '../../features/stock/stock.dart';
import '../../features/orders/orders_page.dart';
import '../../features/income/income_page.dart';
import '../../features/history/history_page.dart';

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    DummyOrdersStore.instance.syncFromApi();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardPage(onNavigateToOrders: () => _onItemTapped(2)),
      const StockPage(),
      const OrdersPage(),
      IncomePage(isActive: _selectedIndex == 3),
      const HistoryPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE0EFE5), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF14452F),
          unselectedItemColor: Colors.black54,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          elevation: 0,
          items: [
            _buildNavItem(
              Icons.grid_view_outlined,
              Icons.grid_view_rounded,
              'Beranda',
              0,
            ),
            _buildNavItem(
              Icons.inventory_2_outlined,
              Icons.inventory_2,
              'Stok',
              1,
            ),
            _buildNavItem(
              Icons.assignment_outlined,
              Icons.assignment,
              'Pesanan',
              2,
            ),
            _buildNavItem(
              Icons.account_balance_wallet_outlined,
              Icons.account_balance_wallet,
              'Pendapatan',
              3,
            ),
            _buildNavItem(Icons.history_outlined, Icons.history, 'Riwayat', 4),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE6F6EC) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(isSelected ? activeIcon : icon, size: 22),
      ),
      label: label,
    );
  }
}
