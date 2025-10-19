import 'package:billingapp/presentations/screens/auth/login_screen.dart';
import 'package:billingapp/presentations/screens/auth/register_screen.dart';
import 'package:billingapp/presentations/screens/billing/billing_screen.dart';
import 'package:billingapp/presentations/screens/customers/add_customer_screen.dart';
import 'package:billingapp/presentations/screens/customers/customer_detail_screen.dart';
import 'package:billingapp/presentations/screens/customers/customer_list_screen.dart';
import 'package:billingapp/presentations/screens/dashboard/dashboard_screen.dart';
import 'package:billingapp/presentations/screens/dashboard/widgets/app_bar_back_button.dart';
import 'package:billingapp/presentations/screens/products/add_product_screen.dart';
import 'package:billingapp/presentations/screens/products/product_detail_screen.dart';
import 'package:billingapp/presentations/screens/products/product_list_screen.dart';
import 'package:billingapp/presentations/screens/reports/report_screen.dart';
import 'package:billingapp/presentations/screens/settings/backup_restore_screen.dart';
import 'package:billingapp/presentations/screens/settings/settings_screen.dart';
import 'package:go_router/go_router.dart';
class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => RegisterScreen()),

      // DASHBOARD
      GoRoute(path: '/dashboard', builder: (context, state) => DashboardScreen()),

      // PRODUCT ROUTES
      GoRoute(path: '/products', builder: (context, state) => AppBarBackButton(child: ProductListScreen())),
      GoRoute(path: '/add-product', builder: (context, state) => AppBarBackButton(child: AddProductScreen())),
      GoRoute(
        path: '/product-detail/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AppBarBackButton(child: ProductDetailScreen(id: id));
        },
      ),

      // CUSTOMER ROUTES
      GoRoute(path: '/customers', builder: (context, state) => AppBarBackButton(child: CustomerListScreen())),
      GoRoute(path: '/add-customer', builder: (context, state) => AppBarBackButton(child: AddCustomerScreen())),

      GoRoute(
        path: '/customer-detail/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AppBarBackButton(child: CustomerDetailScreen(id: id));
        },
      ),

      // OTHER SCREENS
      GoRoute(path: '/billing', builder: (context, state) => AppBarBackButton(child: BillingScreen())),
      GoRoute(path: '/reports', builder: (context, state) => AppBarBackButton(child: ReportScreen())),
      GoRoute(path: '/settings', builder: (context, state) => AppBarBackButton(child: SettingsScreen())),
       GoRoute(path: '/backup-restore', builder: (context, state) => AppBarBackButton(child: BackupRestoreScreen())),

    ],
  );
}
