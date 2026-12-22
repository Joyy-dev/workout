import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:workout/model/user_model.dart';

class UserProvider with ChangeNotifier{
  final __firestore = UpdateUser();
  final _storage = UserStorage();
  UserModel? user;
  bool isLoading = false;
  
  Future<void> loadUser(String uid) async {
    try {
      var result = await __firestore.getUser(uid);

      if (result == null) {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null && currentUser.uid == uid) {
          await createUserIfNotExists(currentUser);
          result = await __firestore.getUser(uid);
        }
      }

      if (result != null) {
        user = result;
        notifyListeners();
        return;
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null && currentUser.uid == uid) {
      user = UserModel(
        id: currentUser.uid,
        firstName: '',
        email: currentUser.email ?? '',
      );
      notifyListeners();
    } else {
      debugPrint('Firestore User Not Found');
    }
  }

  Future<void> updateProfile({
    required String firstName,
    String lastName = '',
    File? image,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    final String? uid = user?.id ?? currentUser?.uid;
    final String email = user?.email ?? currentUser?.email ?? '';

    if (uid == null) {
      throw Exception('No signed-in user');
    }

    isLoading = true;
    notifyListeners();

    try {
      String? imageUrl = user?.photoUrl;

      if (image != null) {
        imageUrl = await _storage.uploadProfileImage(uid, image);
      }

      user = UserModel(
        id: uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
        photoUrl: imageUrl,
      );

      await __firestore.updateUserData(user!);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  } 
}