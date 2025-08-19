import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/get_started.dart';
import 'providers/transaction_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/spill_bill_provider.dart';
import 'screens/main_screen.dart';
import 'package:projectuas/providers/user_settings_provider.dart';
import 'providers/wallet_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => SpillBillProvider()),
        ChangeNotifierProvider(create: (_) => UserSettingsProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()), //
      ],
      child: MaterialApp(
        title: 'Catatan Keuangan',
        theme: ThemeData(
          primaryColor: Colors.green[400], // Warna utama hijau
          scaffoldBackgroundColor: Colors.green[50],
          fontFamily: 'ComicNeue',
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.green, // AppBar selalu hijau
            foregroundColor: Colors.white, // Ikon dan teks di AppBar putih
            elevation: 0,
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.black87),
            bodyMedium: TextStyle(color: Colors.black54),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[400],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
        home: const OpeningPage(),
      ),
    );
  }
}
