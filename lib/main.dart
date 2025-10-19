import 'package:billingapp/logic/bloc/auth/auth_bloc.dart';
import 'package:billingapp/logic/bloc/billing/billing_bloc.dart';
import 'package:billingapp/logic/bloc/customer/customer_bloc.dart';
import 'package:billingapp/logic/bloc/product/product_bloc.dart';
import 'package:billingapp/logic/bloc/report/report_bloc.dart';
import 'package:billingapp/logic/cubit/settings_cubit.dart';
import 'package:billingapp/logic/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'injection.dart' as di;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await di.init(); // Dependency injection initialization
  runApp(const BillingApp());
}

class BillingApp extends StatelessWidget {
  const BillingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetIt.I<AuthBloc>()..add(AuthCheckRequested())),
        BlocProvider(create: (_) => GetIt.I<ThemeCubit>()),
        BlocProvider(create: (_) => GetIt.I<CustomerBloc>()..add(LoadCustomers())),
        BlocProvider(create: (_) => GetIt.I<ProductBloc>()..add(LoadProducts())),
        BlocProvider(create: (_) => GetIt.I<BillingBloc>()),
        BlocProvider(create: (_) => GetIt.I<ReportBloc>()..add(LoadReports())),
         BlocProvider(create: (_) => GetIt.I<SettingsCubit>()), // ✅ ADD THIS


      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'Billing System',
            theme: AppTheme.lightTheme,
           
            themeMode: themeMode,
            routerConfig: AppRoutes.router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}