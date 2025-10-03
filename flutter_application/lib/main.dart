import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Importe o Riverpod
import 'package:flutter_application/firebase_options.dart';
// Mantenha por enquanto
import 'package:flutter_application/features/auth/screens/auth_wrapper.dart'; // Importe o wrapper


void main() async { // Transforme em async
  WidgetsFlutterBinding.ensureInitialized(); // Garante que os widgets foram inicializados
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    // Envolvemos nosso App com o ProviderScope do Riverpod
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elo', // Podemos usar o nome que definimos :)
      theme: ThemeData(
        // Tema básico para começar
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        brightness: Brightness.dark, // Um tema escuro para dar um ar moderno
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
         textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        )
      ),
      debugShowCheckedModeBanner: false, // Remove o banner de "Debug"
      home: const AuthWrapper(),
    );
  }
}