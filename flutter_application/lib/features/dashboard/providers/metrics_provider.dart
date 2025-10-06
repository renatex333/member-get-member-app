import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Este provider vai chamar nossa nova Cloud Function
final dashboardMetricsProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable(
    'getDashboardMetrics',
  );
  final result = await callable.call();
  return Map<String, dynamic>.from(result.data);
});

// Este provider vai ler o documento de métricas em tempo real
final leaderboardProvider = StreamProvider<DocumentSnapshot>((ref) {
  return FirebaseFirestore.instance
      .collection('metrics')
      .doc('leaderboard')
      .snapshots();
});
