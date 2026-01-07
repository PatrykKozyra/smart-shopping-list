import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/lists_history_screen.dart';
import 'services/database_service.dart';
import 'services/preferences_service.dart';
import 'services/notification_service.dart';
import 'providers/shopping_provider.dart';
import 'providers/lists_provider.dart';
import 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await DatabaseService.instance.init();
  await PreferencesService.instance.init();
  await NotificationService.instance.initialize();
  
  // Initialize theme provider
  final themeProvider = ThemeProvider();
  await themeProvider.initialize();
  
  runApp(ShoppingApp(themeProvider: themeProvider));
}

class ShoppingApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  
  const ShoppingApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => ListsProvider()),
        ChangeNotifierProvider(create: (_) => ShoppingProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Shopping List',
            debugShowCheckedModeBanner: false,
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const ListsHistoryScreen(),
          );
        },
      ),
    );
  }
}
