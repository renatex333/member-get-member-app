import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application/features/auth/repository/auth_repository.dart';
import 'package:flutter_application/features/dashboard/repository/user_repository.dart';
import 'package:flutter_application/features/auth/models/user_model.dart';

// Este provider vai nos dar os dados do usuário atualmente logado
final currentUserProvider = FutureProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  final userRepository = ref.watch(userRepositoryProvider);

  final user = authState.value;
  if (user != null) {
    return userRepository.getUserData(user.uid);
  }
  return null;
});
