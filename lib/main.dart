import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/services/auth_provider.dart';
import 'features/auth/screens/auth_wrapper.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const PitchBookApp());
}

class PitchBookApp extends StatelessWidget {
  const PitchBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // AuthProvider is available to every widget in the app
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'PitchBook',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // AuthWrapper decides which screen to show
        home: const AuthWrapper(),
      ),
    );
  }
}