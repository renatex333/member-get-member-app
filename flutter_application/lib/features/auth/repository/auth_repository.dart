import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider para a instância do FirebaseAuth
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

// Provider para o Firestore
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

// Provider para o nosso repositório
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});

// Este provider de Stream é a "mágica": ele vai nos avisar sempre que o estado de auth mudar (login/logout)
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepository(this._firebaseAuth, this._firestore);

  // Stream que observa mudanças de autenticação
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Método de Login
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      // Aqui você pode tratar erros específicos (senha errada, usuário não encontrado)
      throw Exception(e.message);
    }
  }

  // Método de Cadastro
  Future<void> createUserWithEmailAndPassword({
    required String name, // Adicione o nome
    required String email,
    required String password,
  }) async {
    try {
      // 1. Cria o usuário no FirebaseAuth
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw Exception("Não foi possível criar o usuário.");
      }

      // 2. Cria o código de indicação (lógica simples por enquanto)
      final referralCode =
          '${name.toUpperCase().substring(0, 4)}${user.uid.substring(0, 4)}';

      // 3. Salva os dados no Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'referralCode': referralCode,
      });
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message);
    }
  }

  // Método de Logout
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
