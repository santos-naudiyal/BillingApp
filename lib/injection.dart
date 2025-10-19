import 'package:billingapp/data/local/hive_service.dart';
import 'package:billingapp/data/models/invoice_model.dart';
import 'package:billingapp/data/models/product_model.dart';
import 'package:billingapp/data/repositries/auth_repository.dart';
import 'package:billingapp/data/repositries/customer_repository.dart';
import 'package:billingapp/data/repositries/product_repository.dart';
import 'package:billingapp/data/repositries/report_repository.dart';
import 'package:billingapp/logic/bloc/auth/auth_bloc.dart';
import 'package:billingapp/logic/bloc/billing/billing_bloc.dart';
import 'package:billingapp/logic/bloc/customer/customer_bloc.dart';
import 'package:billingapp/logic/bloc/product/product_bloc.dart';
import 'package:billingapp/logic/bloc/report/report_bloc.dart';
import 'package:billingapp/logic/cubit/settings_cubit.dart';
import 'package:billingapp/logic/cubit/theme_cubit.dart';
import 'package:billingapp/services/pdf_service.dart';
import 'package:billingapp/services/barcode_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../data/repositries/invoice_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> init() async {
  // -------------------- Initialize Hive --------------------
  final appDir = await getApplicationDocumentsDirectory();
  Hive.init(appDir.path);

  // Register Hive Adapters
  Hive.registerAdapter(ProductModelAdapter());
  Hive.registerAdapter(InvoiceModelAdapter());

  // Initialize HiveService and open boxes once
  final hiveService = HiveService();
  await hiveService.init();
  getIt.registerSingleton<HiveService>(hiveService);

  // -------------------- Firebase Services --------------------
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  getIt.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);

  // -------------------- Repositories --------------------
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(getIt<FirebaseAuth>(), getIt<FirebaseFirestore>()),
  );
  getIt.registerSingleton<CustomerRepository>(
    CustomerRepositoryImpl(getIt<HiveService>(), getIt<FirebaseFirestore>()),
  );
  getIt.registerSingleton<ProductRepository>(
    ProductRepositoryImpl(getIt<HiveService>(), getIt<FirebaseFirestore>()),
  );
  getIt.registerSingleton<ReportRepository>(
    ReportRepositoryImpl(getIt<HiveService>(), getIt<FirebaseFirestore>()),
  );
  getIt.registerSingleton<InvoiceRepository>(
    InvoiceRepositoryImpl(getIt<HiveService>(), getIt<FirebaseFirestore>()),
  );

  // -------------------- Services --------------------
  getIt.registerSingleton<PdfService>(PdfService());
  getIt.registerSingleton<BarcodeService>(BarcodeService());

  // -------------------- Blocs & Cubits --------------------
  getIt.registerFactory<AuthBloc>(() => AuthBloc(getIt<AuthRepository>()));
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit());
  getIt.registerFactory<CustomerBloc>(() => CustomerBloc(getIt<CustomerRepository>()));
  getIt.registerFactory<ProductBloc>(() => ProductBloc(getIt<ProductRepository>()));
  getIt.registerFactory<ReportBloc>(() => ReportBloc(getIt<ReportRepository>(), getIt<PdfService>()));
  getIt.registerLazySingleton<BillingBloc>(() => BillingBloc(getIt<InvoiceRepository>()));
  GetIt.I.registerSingleton<SettingsCubit>(SettingsCubit());

}
