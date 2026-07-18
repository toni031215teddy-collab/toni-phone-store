import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/main_screen.dart';
import '../../features/phones/screens/phone_list_screen.dart';
import '../../features/phones/screens/add_phone_screen.dart';
import '../../features/phones/screens/phone_detail_screen.dart';
import '../../features/phones/screens/phone_history_screen.dart';
import '../../features/sales/screens/add_sale_screen.dart';
import '../../features/sales/screens/receipt_screen.dart';
import '../../features/customers/screens/add_customer_screen.dart';
import '../../features/customers/screens/customer_detail_screen.dart';
import '../../features/dashboard/screens/all_activity_screen.dart';
import '../../features/reports/screens/reports_screen.dart';
import '../../features/reports/screens/warranty_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final isLoggedIn = auth.isLoggedIn;
      final isSplash = state.matchedLocation == '/splash';
      final isAuth = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (isSplash) return null;
      if (!isLoggedIn && !isAuth) return '/login';
      if (isLoggedIn && isAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (c, s) => const MainScreen()),
      GoRoute(path: '/phones', builder: (c, s) => const PhoneListScreen()),
      GoRoute(path: '/phones/add', builder: (c, s) => const AddPhoneScreen()),
      GoRoute(
        path: '/phones/:id',
        builder: (c, s) => PhoneDetailScreen(
          phoneId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/phones/:id/edit',
        builder: (c, s) => AddPhoneScreen(
          phoneId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/phones/:id/history',
        builder: (c, s) => PhoneHistoryScreen(
          phoneId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/phones/:id/sell',
        builder: (c, s) => AddSaleScreen(
          phoneId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/sales/:id/receipt',
        builder: (c, s) => ReceiptScreen(
          saleId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/customers/add', builder: (c, s) => const AddCustomerScreen()),
      GoRoute(
        path: '/customers/:id',
        builder: (c, s) => CustomerDetailScreen(
          customerId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/customers/:id/edit',
        builder: (c, s) => AddCustomerScreen(
          customerId: int.parse(s.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/activity', builder: (c, s) => const AllActivityScreen()),
      GoRoute(path: '/reports', builder: (c, s) => const ReportsScreen()),
      GoRoute(path: '/warranty', builder: (c, s) => const WarrantyScreen()),
    ],
  );
}
