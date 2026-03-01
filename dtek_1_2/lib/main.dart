import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'services/desktop_service.dart';
import 'package:local_notifier/local_notifier.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Инициализируем уведомления
    localNotifier.setup(
      appName: 'DTEK 3.2 Tracker',
    ).catchError((e) => debugPrint("LocalNotifier error: $e"));

    // Запускаем инициализацию окна, но не ждем её вечно для отрисовки интерфейса
    DesktopService.init(); 

  } catch (e) {
    debugPrint("Main init error: $e");
  }

  runApp(
    const ProviderScope(
      child: DtekApp(),
    ),
  );
}

class DtekApp extends StatelessWidget {
  const DtekApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DTEK 3.2 Recovery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
