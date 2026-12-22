import 'package:flutter/material.dart';
import 'package:taskly/screen/login.dart';
import 'package:taskly/screen/splash.dart';
import 'package:taskly/screen/tasks.dart';
import 'package:taskly/theme/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TasklyApp());
}

class TasklyApp extends StatelessWidget {
  const TasklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taskly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/tasks': (_) => const TasksScreen(),
      },
    );
  }
}