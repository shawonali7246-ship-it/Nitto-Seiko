import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirebaseService {
  // ignore: prefer_typing_uninitialized_variables
  var settingsData;

  Future<Map<String, dynamic>?> getUserData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          return doc.data() as Map<String, dynamic>;
        } else {
          debugPrint("No user data found.");
          return null;
        }
      } else {
        debugPrint("No user signed in.");
        return null;
      }
    } catch (e) {
      debugPrint("Error getting user data: $e");
      return null;
    }
  }
}