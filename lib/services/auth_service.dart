import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<ChatUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential =
        await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    final user = ChatUser(uid: uid, name: name, email: email, createdAt: DateTime.now());
    await _db.collection('users').doc(uid).set(user.toMap());
    return user;
  }

  Future<ChatUser> login({required String email, required String password}) async {
    final credential =
        await _auth.signInWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) throw Exception('User profile not found.');
    return ChatUser.fromMap(uid, doc.data()!);
  }

  Future<void> logout() async => _auth.signOut();

  Future<ChatUser?> getCurrentChatUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;
    return ChatUser.fromMap(user.uid, doc.data()!);
  }
}
