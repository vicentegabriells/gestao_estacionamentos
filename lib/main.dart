import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart'; 
import 'home_screen.dart'; 
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider();

    return ChangeNotifierProvider.value(
      value: themeProvider,
      child: MaterialApp(
        title: 'Gestão de Estacionamentos',
        debugShowCheckedModeBanner: false,
        theme: themeProvider.getLightTheme(),
        darkTheme: themeProvider.getDarkTheme(),
        themeMode: themeProvider.themeMode,
        builder: (context, child) {
          if (child == null) return const SizedBox.shrink();

          return ColoredBox(
            color: Colors.black,
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double targetWidth = constraints.maxHeight * (9.0 / 19.5);
                  final double maxWidth = constraints.maxWidth <= 450
                      ? constraints.maxWidth
                      : targetWidth.clamp(360.0, 480.0);

                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth,
                    ),
                    child: ClipRect(child: child),
                  );
                },
              ),
            ),
          );
        },
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: true);

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return const HomeScreen(); 
        }
        return const LoginScreen(); 
      },
    );
  }
}