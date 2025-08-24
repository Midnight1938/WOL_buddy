import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:wolbuddy/theme.dart';
import 'package:wolbuddy/providers/network_status_provider.dart';
import 'package:wolbuddy/providers/settings_provider.dart';
import 'package:wolbuddy/screens/home_page.dart';

// Safe platform detection that works on all platforms
bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

void main() {
  WidgetsFlutterBinding.ensureInitialized();

//  FlutterForegroundTask.initCommunicationPort();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NetworkStatusProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: _isIOS
          ? CupertinoApp(
              title: 'WOL Buddy',
              debugShowCheckedModeBanner: false,
              theme: cupertinoTheme,
              home: const HomePage(),
            )
          : MaterialApp(
              title: 'WOL Buddy',
              debugShowCheckedModeBanner: false,
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: ThemeMode.system,
              home: const HomePage(),
            ),
    );
  }
}
