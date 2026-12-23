import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:taskly/screen/login.dart';
import 'package:taskly/screen/splash.dart';
import 'package:taskly/screen/tasks.dart';
import 'package:taskly/theme/theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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