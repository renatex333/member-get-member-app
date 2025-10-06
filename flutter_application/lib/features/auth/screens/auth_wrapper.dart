import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application/features/auth/repository/auth_repository.dart';
import 'package:flutter_application/features/auth/screens/login_screen.dart';
import 'package:flutter_application/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // "Ouvindo" o provider que nos diz se o estado de auth mudou
    final authState = ref.watch(authStateChangesProvider);

    // O AsyncValue nos ajuda a lidar com os estados de carregando, erro e sucesso
    return authState.when(
      data: (user) {
        if (user != null) {
          // Se o usuário não for nulo (está logado), mostre o Dashboard
          return const DashboardScreen();
        }
        // Se for nulo (deslogado), mostre a tela de Login
        return const LoginScreen();
      },
      // Enquanto o estado está carregando (verificando o token), mostre um loading
      loading: () => const Scaffold(
        body: Center(child: SpinKitFadingCube(color: Colors.deepPurpleAccent)),
      ),
      // Se der algum erro na verificação, mostre uma tela de erro
      error: (err, stack) =>
          Scaffold(body: Center(child: Text(err.toString()))),
    );
  }
}
