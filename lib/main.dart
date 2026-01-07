import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'screens/lists_history_screen.dart';
import 'services/database_service.dart';
import 'services/preferences_service.dart';
import 'services/notification_service.dart';
import 'providers/shopping_provider.dart';
import 'providers/lists_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'providers/category_provider.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await DatabaseService.instance.init();
  await PreferencesService.instance.init();
  await NotificationService.instance.initialize();
  
  // Initialize theme provider
  final themeProvider = ThemeProvider();
  await themeProvider.initialize();
  
  // Initialize language provider
  final languageProvider = LanguageProvider();
  
  // Initialize category provider and load categories
  final categoryProvider = CategoryProvider();
  await categoryProvider.loadCategories();
  
  runApp(ShoppingApp(
    themeProvider: themeProvider,
    languageProvider: languageProvider,
    categoryProvider: categoryProvider,
  ));
}

class ShoppingApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final LanguageProvider languageProvider;
  final CategoryProvider categoryProvider;
  
  const ShoppingApp({
    super.key,
    required this.themeProvider,
    required this.languageProvider,
    required this.categoryProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider.value(value: categoryProvider),
        ChangeNotifierProvider(create: (_) => ListsProvider()),
        ChangeNotifierProvider(create: (_) => ShoppingProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            title: 'Shopping List',
            debugShowCheckedModeBanner: false,
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            locale: languageProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('pl'),
              Locale('en'),
            ],
            home: const ListsHistoryScreen(),
          );
        },
      ),
    );
  }
}
