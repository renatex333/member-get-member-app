class UserModel {
  final String uid;
  final String name;
  final String email;
  final String referralCode;
  final int points;
  final int referralsCount;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.referralCode,
    this.points = 0,
    this.referralsCount = 0,
  });

  // Método para converter os dados do Firestore (Map) para nosso objeto UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      referralCode: map['referralCode'] ?? '',
      points: map['points'] ?? 0,
      referralsCount: map['referralsCount'] ?? 0,
    );
  }

  // Método para converter nosso objeto UserModel para um Map para salvar no Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'referralCode': referralCode,
      'points': points,
      'referralsCount': referralsCount,
    };
  }
}
