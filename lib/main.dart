import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/auth_service.dart';
import 'services/transaction_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'models/transaction.dart';
import 'models/category.dart';
import 'models/user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBvOkBwJ1XqY8Q2K3L4M5N6O7P8Q9R0S1T",
      authDomain: "expense-tracker-1054975061782.firebaseapp.com",
      projectId: "expense-tracker-1054975061782",
      storageBucket: "expense-tracker-1054975061782.appspot.com",
      messagingSenderId: "1054975061782",
      appId: "1:1054975061782:web:abcdef1234567890abcdef",
    ),
  );
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters
  Hive.registerAdapter(TransactionTypeAdapter());
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(AppUserAdapter());
  
  final authService = AuthService();
  await authService.initialize();
  final transactionService = TransactionService();
  await transactionService.initialize();
  
  // Ensure data is saved before app closes
  runApp(MoneyTrackerApp(transactionService: transactionService));
}

class MoneyTrackerApp extends StatelessWidget {
  final TransactionService transactionService;
  
  const MoneyTrackerApp({super.key, required this.transactionService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: transactionService),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'MoneyTracker Pro',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isSignedIn) {
          return const MainScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}