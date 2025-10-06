import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application/features/auth/repository/auth_repository.dart';
import 'package:flutter_application/features/dashboard/providers/user_providers.dart';
import 'package:flutter_application/features/dashboard/screens/ai_agent_screen.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_application/features/dashboard/providers/metrics_provider.dart';
import 'package:flutter/services.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A variável "userProvider" conterá o estado da busca (carregando, sucesso ou erro).
    final userProvider = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authRepositoryProvider).signOut();
            },
          ),
        ],
      ),
      body: userProvider.when(
        data: (user) {
          final metricsProvider = ref.watch(dashboardMetricsProvider);
          final leaderboardStream = ref.watch(leaderboardProvider);
          if (user == null) {
            return const Center(
              child: Text("Não foi possível carregar os dados do usuário."),
            );
          }
          // A UI principal do seu dashboard
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bem-vindo, ${user.name}!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  leaderboardStream.when(
                    data: (snapshot) {
                      if (snapshot.exists) {
                        final threshold =
                            snapshot.data() as Map<String, dynamic>;
                        final top1Percent =
                            threshold['top1PercentThreshold'] ?? 0;
                        // Condição: ter mais indicações que o limiar E ter pelo menos 1 indicação
                        if (user.referralsCount >= top1Percent &&
                            user.referralsCount > 0) {
                          return Card(
                            color: Colors.amber,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.military_tech,
                                    color: Colors.black87,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Você é um Super-Indicador!",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (err, stack) => const SizedBox.shrink(),
                  ),
                  metricsProvider.when(
                    data: (metrics) {
                      final myReferrals = user.referralsCount.toDouble();
                      final totalReferrals = (metrics['totalReferrals'] as int)
                          .toDouble();
                      final otherReferrals = totalReferrals - myReferrals;

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Text(
                                "Minha Contribuição",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 150,
                                child: PieChart(
                                  PieChartData(
                                    sections: [
                                      PieChartSectionData(
                                        color: Colors.deepPurpleAccent,
                                        value: myReferrals,
                                        title: '${myReferrals.toInt()}',
                                        radius: 50,
                                        titleStyle: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      PieChartSectionData(
                                        color: Colors.grey.shade800,
                                        value: otherReferrals > 0
                                            ? otherReferrals
                                            : 0.1, // Evita erro se for 0
                                        title: '',
                                        radius: 50,
                                      ),
                                    ],
                                    centerSpaceRadius: 40,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Indicator(
                                    color: Colors.deepPurpleAccent,
                                    text: 'Minhas Indicações',
                                  ),
                                  const SizedBox(width: 16),
                                  Indicator(
                                    color: Colors.grey.shade800,
                                    text: 'Outras Indicações',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => const SizedBox(),
                  ),
                  const SizedBox(height: 16),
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
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              user.referralCode,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.content_copy),
                            label: const Text('COMPARTILHAR CÓDIGO'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              backgroundColor: Colors.deepPurpleAccent,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text:
                                      'Use meu código de indicação para entrar no app: ${user.referralCode} - Baixe agora! [link_do_app]',
                                ),
                              );

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Código copiado para a área de transferência!',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Suas Recompensas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.star, color: Colors.amber),
                      title: Text('${user.points} Pontos'),
                      subtitle: const Text(
                        'Continue indicando para ganhar mais!',
                      ),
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
                          MaterialPageRoute(
                            builder: (context) => const AiAgentScreen(),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.smart_toy_outlined,
                              color: Colors.deepPurpleAccent,
                              size: 32,
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Cognos AI",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Converse com seus dados de crescimento.",
                                  ),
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
            ),
          );
        },
        // Este bloco é executado enquanto o app está buscando os dados no Firestore.
        loading: () => const Center(
          child: SpinKitFadingCube(color: Colors.deepPurpleAccent),
        ),

        // Este bloco é executado se a busca no Firestore falhar.
        error: (error, stackTrace) =>
            Center(child: Text('Erro ao carregar dados: $error')),
      ),
    );
  }
}

// Widget auxiliar para a legenda do gráfico
class Indicator extends StatelessWidget {
  const Indicator({super.key, required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}
