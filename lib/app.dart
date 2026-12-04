import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/constants.dart';
import 'providers/journal_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/trade_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/root_shell.dart';
import 'services/auth_service.dart';

/// Root aplikasi dan pengelola status autentikasi.
class ForexJournalApp extends StatelessWidget {
  const ForexJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // Menunggu Firebase memeriksa status login.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            title: AppInfo.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            home: const _AuthLoadingScreen(),
          );
        }

        final user = snapshot.data;

        // Belum login: tampilkan halaman autentikasi.
        if (user == null) {
          return MaterialApp(
            title: AppInfo.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            home: const AuthScreen(),
          );
        }

        // Sudah login: buat provider khusus untuk UID pengguna.
        return MultiProvider(
          key: ValueKey(user.uid),
          providers: [
            ChangeNotifierProvider(
              create: (_) => SettingsProvider()..load(),
            ),
            ChangeNotifierProvider(
              create: (_) => TradeProvider()..load(),
            ),
            ChangeNotifierProvider(
              create: (_) => JournalProvider()..load(),
            ),
          ],
          child: Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return MaterialApp(
                title: AppInfo.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: settings.themeMode,
                home: const RootShell(),
              );
            },
          ),
        );
      },
    );
  }
}

/// Tampilan sementara ketika Firebase memeriksa status login.
class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
