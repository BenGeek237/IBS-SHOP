import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/freezer_provider.dart';
import 'providers/sales_provider.dart';
import 'providers/parcel_provider.dart';
import 'providers/debt_provider.dart';
import 'services/storage_service.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  try {
    await storageService.init();
  } catch (e) {
    print("Error initializing storage: $e");
    // Handle error or restart
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        ChangeNotifierProvider(create: (_) => FreezerProvider(storageService)),
        ChangeNotifierProvider(create: (_) => SalesProvider(storageService)),
        ChangeNotifierProvider(create: (_) => ParcelProvider(storageService)),
        ChangeNotifierProvider(create: (_) => DebtProvider(storageService)),
      ],
      child: const IBSShopApp(),
    ),
  );
}

class IBSShopApp extends StatelessWidget {
  const IBSShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IBS SHOP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DashboardScreen(),
    );
  }
}
