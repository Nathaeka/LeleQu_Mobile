import { AppShell } from './components/layout/AppShell';
import { DashboardScreen } from './components/screens/DashboardScreen';
import { HistoryScreen } from './components/screens/HistoryScreen';
import { LoginScreen } from './components/screens/LoginScreen';
import { MonitoringScreen } from './components/screens/MonitoringScreen';
import { MoreMenuScreen } from './components/screens/MoreMenuScreen';
import { OrdersScreen } from './components/screens/OrdersScreen';
import { ProfileScreen } from './components/screens/ProfileScreen';
import { RevenueScreen } from './components/screens/RevenueScreen';
import { StockScreen } from './components/screens/StockScreen';
import { UsersScreen } from './components/screens/UsersScreen';
import { LeleQuProvider, useLeleQu } from './context/LeleQuContext';
import { canAccessModule } from './utils/rbac';

function LeleQuRouter() {
  const { currentUser, activeModule } = useLeleQu();

  if (!currentUser) {
    return <LoginScreen />;
  }

  // Enforce role-based route protection on page level
  const safeModule = canAccessModule(currentUser.role, activeModule)
    ? activeModule
    : 'dashboard';

  const renderScreen = () => {
    switch (safeModule) {
      case 'dashboard':
        return <DashboardScreen />;
      case 'ponds':
      case 'monitoring':
        return <MonitoringScreen />;
      case 'stock':
        return <StockScreen />;
      case 'orders':
        return <OrdersScreen />;
      case 'more':
        return <MoreMenuScreen />;
      case 'profile':
        return <ProfileScreen />;
      case 'revenue':
        return <RevenueScreen />;
      case 'history':
        return <HistoryScreen />;
      case 'users':
        return <UsersScreen />;
    }
  };

  return <AppShell>{renderScreen()}</AppShell>;
}

export default function App() {
  return (
    <LeleQuProvider>
      <LeleQuRouter />
    </LeleQuProvider>
  );
}
