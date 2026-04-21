import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/diagnostics_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/main_screen.dart';
import 'services/history_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final historyService = await HistoryService.init();
  final settingsProvider = SettingsProvider();
  await settingsProvider.init();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  final diagnosticsProvider = DiagnosticsProvider();
  await diagnosticsProvider.initHistory(historyService);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: diagnosticsProvider),
      ],
      child: NetScanApp(historyService: historyService),
    ),
  );
}

class NetScanApp extends StatelessWidget {
  final HistoryService historyService;

  const NetScanApp({super.key, required this.historyService});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'NetScan — Speed & Signal',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: _buildTheme(false),
          darkTheme: _buildTheme(true),
          themeAnimationDuration: const Duration(milliseconds: 300),
          home: SplashScreen(historyService: historyService),
        );
      },
    );
  }

  ThemeData _buildTheme(bool isDark) {
    final bgColor = isDark ? AppTheme.bgDark : AppTheme.bgLight;
    final cardColor = isDark ? AppTheme.cardDark : AppTheme.cardLight;
    final textColor = isDark ? AppTheme.textLight : AppTheme.textDark;
    final mutedColor = isDark ? AppTheme.mutedDark : AppTheme.mutedLight;
    
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bgColor,
      primaryColor: AppTheme.primaryCyan,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppTheme.primaryCyan,
        brightness: isDark ? Brightness.dark : Brightness.light,
        surface: bgColor,
        primary: AppTheme.primaryCyan,
      ),
      cardColor: cardColor,
      textTheme: GoogleFonts.outfitTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        elevation: 0,
        systemOverlayStyle: isDark 
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: textColor),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
      useMaterial3: true,
    );
  }
}