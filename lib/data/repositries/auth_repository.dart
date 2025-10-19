import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

abstract class AuthRepository {
  Future<void> login(String email, String password);
  Future<void> register(String email, String password, String businessName);
  Future<void> logout();
  Stream<UserModel?> getUser();
}

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl(this._auth, this._firestore);

  @override
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> register(String email, String password, String businessName) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = UserModel(
      id: userCredential.user!.uid,
      email: email,
      businessName: businessName,
    );
    await _firestore.collection('users').doc(user.id).set(user.toJson());
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Stream<UserModel?> getUser() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    });
  }
}