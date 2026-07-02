class ChatUser {
  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;

  ChatUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'emailLower': email.toLowerCase(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ChatUser.fromMap(String uid, Map<String, dynamic> map) {
    return ChatUser(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
