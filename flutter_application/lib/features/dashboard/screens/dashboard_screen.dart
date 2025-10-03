import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application/features/auth/repository/auth_repository.dart';
import 'package:flutter_application/features/dashboard/providers/user_providers.dart';
import 'package:flutter_application/features/dashboard/screens/ai_agent_screen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';


// 1. Transforme o widget em um "ConsumerWidget" para ter acesso ao "ref" do Riverpod.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  // 2. O método build agora recebe um "WidgetRef ref", que usamos para "ouvir" os providers.
  Widget build(BuildContext context, WidgetRef ref) {

    // 3. "Assista" ao provider que busca os dados do usuário atual. 
    //    A variável "userProvider" conterá o estado da busca (carregando, sucesso ou erro).
    final userProvider = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
            IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                // A lógica de logout permanece a mesma, usando o authRepositoryProvider.
                ref.read(authRepositoryProvider).signOut();
                },
            ),
            ],
        ),
        // 4. Usamos o método ".when()" para construir a UI de acordo com o estado do userProvider.
        body: userProvider.when(
            // -------------- SUCESSO --------------
            // Este bloco é executado quando os dados do Firestore chegam com sucesso.
            // A variável "user" contém nosso UserModel.
            data: (user) {
            if (user == null) {
                return const Center(child: Text("Não foi possível carregar os dados do usuário."));
            }
            // A UI principal do seu dashboard
            return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text(
                    // Usamos o nome real do usuário!
                    'Bem-vindo, ${user.name}!',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 32),
                    Card(
                    elevation: 4,
                    child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            const Text(
                            'Seu Código de Indicação',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                                // Usamos o código de indicação real!
                                user.referralCode,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2),
                            ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                            icon: const Icon(Icons.share),
                            label: const Text('COMPARTILHAR CÓDIGO'),
                            style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                backgroundColor: Colors.deepPurpleAccent,
                                foregroundColor: Colors.white),
                            onPressed: () {
                                Share.share(
                                    'Use meu código de indicação para entrar no app: ${user.referralCode} - Baixe agora! [link_do_app]'
                                );
                            },
                            )
                        ],
                      ),
                    ),
                    ),
                    const SizedBox(height: 32),
                    const Text('Suas Recompensas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Card(
                        child: ListTile(
                            leading: const Icon(Icons.star, color: Colors.amber),
                            title: Text('${user.points} Pontos'),
                            subtitle: const Text('Continue indicando para ganhar mais!'),
                        ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.people, color: Colors.green),
                        title: Text('${user.referralsCount} Amigos Convidados'),
                        subtitle: const Text('Convide mais amigos!'),
                      ),
                    ),
                    Card(
                    elevation: 4,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const AiAgentScreen()),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(Icons.smart_toy_outlined, color: Colors.deepPurpleAccent, size: 32),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Cognos AI",
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  Text("Converse com seus dados de crescimento."),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                ),
            );
            },
            // -------------- CARREGANDO --------------
            // Este bloco é executado enquanto o app está buscando os dados no Firestore.
            loading: () => const Center(child: SpinKitFadingCube(color: Colors.deepPurpleAccent)),

            // -------------- ERRO --------------
            // Este bloco é executado se a busca no Firestore falhar.
            error: (error, stackTrace) => Center(child: Text('Erro ao carregar dados: $error')),
        ),
        );
    }
}